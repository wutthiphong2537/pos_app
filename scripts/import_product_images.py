#!/usr/bin/env python3
"""Download Pospos product images and map to Firestore products.

- Match existing products by barcode, then sku (code).
- If no Firestore product exists, create one from docs/product_data.json.
- Upload to Storage: stores/{storeId}/products/{productId}/image.{ext}
- Patch Firestore: imageStoragePath, imageUrl, imageUpdatedAt
- Save local copies under docs/templates/images/{barcode}.{ext}
- Track progress in docs/product_image_import_progress.json

Usage:
  python3 scripts/import_product_images.py --limit 50
  python3 scripts/import_product_images.py --append --limit 300
  python3 scripts/import_product_images.py --retry-no-match
  python3 scripts/import_product_images.py --verify-uploaded
"""

from __future__ import annotations

import argparse
import hashlib
import re
import json
import mimetypes
import ssl
import sys
import time
import urllib.parse
import urllib.request
import uuid
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PRODUCT_DATA_PATH = ROOT / "docs" / "product_data.json"
PROGRESS_PATH = ROOT / "docs" / "product_image_import_progress.json"
IMAGES_DIR = ROOT / "docs" / "templates" / "images"
GOOGLE_SERVICES = ROOT / "android" / "app" / "src" / "dev" / "google-services.json"

PROJECT = "pos-app-3f0c4"
BUCKET = "pos-app-3f0c4.firebasestorage.app"
STORE = "default"
IMAGE_BASE_URL = "https://go.pospos.co/api/v1/images/1698461439180/product/"

CTX = ssl.create_default_context()


def http_json(
    method: str,
    url: str,
    *,
    data: dict | None = None,
    raw: bytes | None = None,
    headers: dict | None = None,
) -> dict:
    h = {"User-Agent": "pos-app-image-import/1.0"}
    if headers:
        h.update(headers)
    body: bytes | None = None
    if raw is not None:
        body = raw
    elif data is not None:
        body = json.dumps(data).encode()
        h.setdefault("Content-Type", "application/json")
    req = urllib.request.Request(url, data=body, headers=h, method=method)
    with urllib.request.urlopen(req, context=CTX, timeout=120) as resp:
        content = resp.read()
        return json.loads(content) if content else {}


def api_key() -> str:
    return json.loads(GOOGLE_SERVICES.read_text())["client"][0]["api_key"][0][
        "current_key"
    ]


def sign_in_anon() -> str:
    result = http_json(
        "POST",
        f"https://identitytoolkit.googleapis.com/v1/accounts:signUp?key={api_key()}",
        data={"returnSecureToken": True},
    )
    return result["idToken"]


def firestore_path(collection: str, doc_id: str) -> str:
    return (
        f"https://firestore.googleapis.com/v1/projects/{PROJECT}/"
        f"databases/(default)/documents/stores/{STORE}/{collection}/{doc_id}"
    )


def list_collection(id_token: str, collection: str) -> list[dict]:
    base = (
        f"https://firestore.googleapis.com/v1/projects/{PROJECT}/"
        f"databases/(default)/documents/stores/{STORE}/{collection}"
    )
    page_token: str | None = None
    docs: list[dict] = []
    while True:
        url = base + "?pageSize=300"
        if page_token:
            url += "&pageToken=" + urllib.parse.quote(page_token)
        data = http_json(
            "GET", url, headers={"Authorization": f"Bearer {id_token}"}
        )
        docs.extend(data.get("documents", []))
        page_token = data.get("nextPageToken")
        if not page_token:
            break
    return docs


def field_string(fields: dict, key: str) -> str | None:
    v = fields.get(key, {})
    return v.get("stringValue")


def parse_products(docs: list[dict]) -> list[dict]:
    products = []
    for doc in docs:
        fields = doc.get("fields", {})
        doc_id = doc["name"].rsplit("/", 1)[-1]
        products.append(
            {
                "id": field_string(fields, "id") or doc_id,
                "barcode": field_string(fields, "barcode"),
                "sku": field_string(fields, "sku"),
                "name": field_string(fields, "name"),
                "firestore_path": doc["name"],
            }
        )
    return products


def parse_categories(docs: list[dict]) -> dict[str, dict]:
    by_name: dict[str, dict] = {}
    for doc in docs:
        fields = doc.get("fields", {})
        doc_id = doc["name"].rsplit("/", 1)[-1]
        name = field_string(fields, "name") or ""
        entry = {
            "id": field_string(fields, "id") or doc_id,
            "name": name,
            "firestore_path": doc["name"],
        }
        by_name[name.strip().casefold()] = entry
    return by_name


def load_product_data_by_barcode() -> dict[str, dict]:
    payload = json.loads(PRODUCT_DATA_PATH.read_text(encoding="utf-8"))
    by_barcode: dict[str, dict] = {}
    for row in payload.get("data", []):
        bc = str(row.get("barcode_code") or "").strip()
        if bc:
            by_barcode[bc] = row
    return by_barcode


def download_image(url: str, dest: Path) -> None:
    req = urllib.request.Request(url, headers={"User-Agent": "pos-app-image-import/1.0"})
    with urllib.request.urlopen(req, context=CTX, timeout=60) as resp:
        dest.write_bytes(resp.read())


def upload_image(id_token: str, product_id: str, local_path: Path) -> tuple[str, str]:
    ext = local_path.suffix.lower() or ".jpg"
    storage_path = f"stores/{STORE}/products/{product_id}/image{ext}"
    content_type = mimetypes.guess_type(str(local_path))[0] or "image/jpeg"
    name_q = urllib.parse.quote(storage_path, safe="")
    url = (
        f"https://firebasestorage.googleapis.com/v0/b/{BUCKET}/o"
        f"?uploadType=media&name={name_q}"
    )
    meta = http_json(
        "POST",
        url,
        raw=local_path.read_bytes(),
        headers={
            "Authorization": f"Bearer {id_token}",
            "Content-Type": content_type,
        },
    )
    token = meta.get("downloadTokens")
    if not token:
        raise RuntimeError(f"Storage upload missing downloadTokens: {meta}")
    download_url = (
        f"https://firebasestorage.googleapis.com/v0/b/{BUCKET}/o/{name_q}"
        f"?alt=media&token={token}"
    )
    return storage_path, download_url


def patch_product_image(
    id_token: str,
    product_id: str,
    storage_path: str,
    download_url: str,
) -> None:
    now = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
    url = (
        firestore_path("products", product_id)
        + "?updateMask.fieldPaths=imageStoragePath"
        + "&updateMask.fieldPaths=imageUrl"
        + "&updateMask.fieldPaths=imageUpdatedAt"
    )
    http_json(
        "PATCH",
        url,
        data={
            "fields": {
                "imageStoragePath": {"stringValue": storage_path},
                "imageUrl": {"stringValue": download_url},
                "imageUpdatedAt": {"timestampValue": now},
            }
        },
        headers={"Authorization": f"Bearer {id_token}"},
    )


def create_category(id_token: str, name: str, categories: dict[str, dict]) -> dict:
    key = name.strip().casefold()
    if key in categories:
        return categories[key]

    category_id = str(uuid.uuid4())
    now = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
    url = firestore_path("categories", category_id)
    http_json(
        "PATCH",
        url,
        data={
            "fields": {
                "id": {"stringValue": category_id},
                "name": {"stringValue": name.strip()},
                "createdAt": {"timestampValue": now},
                "updatedAt": {"timestampValue": now},
            }
        },
        headers={"Authorization": f"Bearer {id_token}"},
    )
    entry = {
        "id": category_id,
        "name": name.strip(),
        "firestore_path": f"projects/{PROJECT}/databases/(default)/documents/stores/{STORE}/categories/{category_id}",
    }
    categories[key] = entry
    return entry


def create_product(
    id_token: str,
    source: dict,
    categories: dict[str, dict],
) -> dict:
    product_id = str(uuid.uuid4())
    now = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
    category_name = (source.get("category") or {}).get("name") or "ทั่วไป"
    category = create_category(id_token, category_name, categories)
    unit_name = (source.get("unit") or {}).get("name") or "ชิ้น"
    barcode = str(source.get("barcode_code") or "").strip()
    sku = str(source.get("code") or "").strip() or None
    stock = int(source.get("stock") or 0)
    if stock < 0:
        stock = 0

    fields: dict = {
        "id": {"stringValue": product_id},
        "barcode": {"stringValue": barcode} if barcode else {"nullValue": None},
        "sku": {"stringValue": sku} if sku else {"nullValue": None},
        "name": {"stringValue": str(source.get("name") or "").strip()},
        "categoryId": {"stringValue": category["id"]},
        "unit": {"stringValue": unit_name},
        "price": {"doubleValue": float(source.get("price") or 0)},
        "cost": {"doubleValue": float(source.get("cost") or 0)},
        "stock": {"integerValue": str(stock)},
        "isActive": {"booleanValue": not source.get("delete", False)},
        "isQuickKey": {"booleanValue": bool(source.get("quick_sale_status", False))},
        "imageStoragePath": {"nullValue": None},
        "imageUrl": {"nullValue": None},
        "imageUpdatedAt": {"nullValue": None},
        "createdAt": {"timestampValue": now},
        "updatedAt": {"timestampValue": now},
    }

    url = firestore_path("products", product_id)
    http_json(
        "PATCH",
        url,
        data={"fields": fields},
        headers={"Authorization": f"Bearer {id_token}"},
    )
    return {
        "id": product_id,
        "barcode": barcode,
        "sku": sku,
        "name": fields["name"]["stringValue"],
        "firestore_path": f"projects/{PROJECT}/databases/(default)/documents/stores/{STORE}/products/{product_id}",
        "created": True,
    }


def find_match(
    item: dict,
    by_barcode: dict[str, dict],
    by_sku: dict[str, dict],
) -> dict | None:
    bc = item.get("barcode")
    if bc and bc in by_barcode:
        return by_barcode[bc]
    sku = item.get("sku_code")
    if sku and sku in by_sku:
        return by_sku[sku]
    return None


def local_image_key(item: dict) -> str:
    barcode = str(item.get("barcode") or "").strip()
    if barcode and not re.search(r'[:/?#\\]', barcode) and not barcode.startswith(
        ("http://", "https://", "fb://")
    ):
        return barcode

    sku = str(item.get("sku_code") or "").strip()
    if sku:
        return sku

    source_id = str(item.get("source_id") or "").strip()
    if source_id:
        return source_id

    return hashlib.sha1(barcode.encode("utf-8")).hexdigest()[:16]


def ensure_local_image(item: dict) -> Path | None:
    local = item.get("local_path")
    if local:
        path = ROOT / local if not Path(local).is_absolute() else Path(local)
        if path.exists():
            return path

    image_name = item.get("image_name")
    if not image_name:
        return None

    ext = Path(image_name).suffix or ".jpg"
    dest = IMAGES_DIR / f"{local_image_key(item)}{ext}"
    IMAGES_DIR.mkdir(parents=True, exist_ok=True)
    url = item.get("source_url") or (IMAGE_BASE_URL + image_name)
    try:
        download_image(url, dest)
        item["local_path"] = str(dest.relative_to(ROOT))
        item["download_status"] = "ok"
        item["bytes"] = dest.stat().st_size
        return dest
    except OSError as error:
        item["download_status"] = "error"
        item["download_error"] = str(error)
        return None


def process_item(
    item: dict,
    *,
    id_token: str,
    by_barcode: dict[str, dict],
    by_sku: dict[str, dict],
    product_data: dict[str, dict],
    categories: dict[str, dict],
    create_missing: bool,
) -> None:
    local_path = ensure_local_image(item)
    if local_path is None:
        item["firebase_upload"] = "skipped_no_local"
        return

    match = find_match(item, by_barcode, by_sku)
    created = False
    if match is None and create_missing:
        source = product_data.get(item.get("barcode", ""))
        if source is None:
            item["firebase_upload"] = "no_match"
            item["match_note"] = "barcode not in product_data.json or Firestore"
            return
        match = create_product(id_token, source, categories)
        created = True
        by_barcode[match["barcode"] or ""] = match
        if match.get("sku"):
            by_sku[match["sku"]] = match

    if match is None:
        item["firebase_upload"] = "no_match"
        item["matched_product_id"] = None
        item["match_note"] = "barcode/sku not found in Firestore"
        return

    product_id = match["id"]
    item["matched_product_id"] = product_id
    item["matched_name"] = match.get("name")
    item["matched_sku"] = match.get("sku")
    item["firestore_doc_path"] = match.get("firestore_path") or (
        f"stores/{STORE}/products/{product_id}"
    )
    if created:
        item["firestore_product_created"] = True

    storage_path, download_url = upload_image(id_token, product_id, local_path)
    patch_product_image(id_token, product_id, storage_path, download_url)

    item["firebase_upload"] = "uploaded"
    item["image_storage_path"] = storage_path
    item["image_url"] = download_url
    item["uploaded_at"] = datetime.now(timezone.utc).isoformat()
    item.pop("firebase_error", None)
    item.pop("match_note", None)


def build_progress_items(limit: int, *, skip_barcodes: set[str] | None = None) -> list[dict]:
    payload = json.loads(PRODUCT_DATA_PATH.read_text(encoding="utf-8"))
    skip = skip_barcodes or set()
    items: list[dict] = []
    seen: set[str] = set()
    for row in payload.get("data", []):
        if not row.get("image"):
            continue
        bc = str(row.get("barcode_code") or "").strip()
        if not bc or bc in seen or bc in skip:
            continue
        seen.add(bc)
        image_name = row["image"]
        items.append(
            {
                "source_id": row.get("_id"),
                "barcode": bc,
                "sku_code": row.get("code"),
                "name": row.get("name"),
                "image_name": image_name,
                "source_url": IMAGE_BASE_URL + image_name,
                "local_path": None,
                "download_status": "pending",
                "firebase_upload": "pending",
            }
        )
        if len(items) >= limit:
            break
    return items


def main() -> int:
    parser = argparse.ArgumentParser(description="Import Pospos images to Firebase")
    parser.add_argument("--limit", type=int, default=50)
    parser.add_argument(
        "--append",
        action="store_true",
        help="Append next N items from product_data (skip barcodes already in progress)",
    )
    parser.add_argument(
        "--retry-no-match",
        action="store_true",
        help="Re-process items marked no_match (create Firestore product if needed)",
    )
    parser.add_argument(
        "--verify-uploaded",
        action="store_true",
        help="Only add firestore_doc_path to uploaded items",
    )
    parser.add_argument(
        "--retry-skipped",
        action="store_true",
        help="Re-process items marked skipped_no_local",
    )
    parser.add_argument(
        "--create-missing",
        action="store_true",
        default=True,
        help="Create Firestore product from product_data when no match (default on)",
    )
    args = parser.parse_args()

    if PROGRESS_PATH.exists():
        progress = json.loads(PROGRESS_PATH.read_text(encoding="utf-8"))
    else:
        progress = {
            "limit": args.limit,
            "match_key": "barcode",
            "image_base_url": IMAGE_BASE_URL,
            "items": build_progress_items(args.limit),
        }

    if args.append:
        existing = progress.get("items") or []
        done_barcodes = {
            str(item.get("barcode") or "").strip()
            for item in existing
            if item.get("barcode")
        }
        new_items = build_progress_items(args.limit, skip_barcodes=done_barcodes)
        progress["items"] = [*existing, *new_items]
        progress["limit"] = len(progress["items"])
        progress["batch_appended_at"] = datetime.now(timezone.utc).isoformat()
        progress["last_batch_size"] = len(new_items)
        print(f"Appended {len(new_items)} new items (total {len(progress['items'])})")
        if not new_items:
            print("No new items to append.")
            return 0

    print("Signing in anonymously…")
    id_token = sign_in_anon()

    products = parse_products(list_collection(id_token, "products"))
    categories = parse_categories(list_collection(id_token, "categories"))
    by_barcode = {p["barcode"]: p for p in products if p.get("barcode")}
    by_sku = {p["sku"]: p for p in products if p.get("sku")}
    product_data = load_product_data_by_barcode()

    if args.verify_uploaded:
        for item in progress["items"]:
            if item.get("firebase_upload") != "uploaded":
                continue
            match = find_match(item, by_barcode, by_sku)
            if match:
                item["firestore_doc_path"] = match.get("firestore_path")
        progress["verified_at"] = datetime.now(timezone.utc).isoformat()
        PROGRESS_PATH.write_text(
            json.dumps(progress, ensure_ascii=False, indent=2), encoding="utf-8"
        )
        print("Verified uploaded mappings in progress file.")
        return 0

    to_process = progress["items"]
    if args.retry_no_match:
        to_process = [i for i in to_process if i.get("firebase_upload") == "no_match"]
    elif args.retry_skipped:
        to_process = [
            i for i in to_process if i.get("firebase_upload") == "skipped_no_local"
        ]
    elif args.append:
        to_process = [
            i
            for i in to_process
            if i.get("firebase_upload") not in ("uploaded",)
        ]
    elif not PROGRESS_PATH.exists():
        to_process = progress["items"]

    summary = {"uploaded": 0, "no_match": 0, "failed": 0, "skipped": 0, "created": 0}

    for index, item in enumerate(to_process, 1):
        if item.get("firebase_upload") == "uploaded" and not args.retry_no_match:
            continue
        label = f"{item.get('barcode')} {str(item.get('name',''))[:28]}"
        try:
            process_item(
                item,
                id_token=id_token,
                by_barcode=by_barcode,
                by_sku=by_sku,
                product_data=product_data,
                categories=categories,
                create_missing=args.create_missing or args.retry_no_match,
            )
            status = item.get("firebase_upload", "unknown")
            if status == "uploaded":
                summary["uploaded"] += 1
                if item.get("firestore_product_created"):
                    summary["created"] += 1
                print(f"[{index}] UPLOADED + MAPPED {label}")
            elif status == "no_match":
                summary["no_match"] += 1
                print(f"[{index}] NO_MATCH {label}")
            else:
                summary["skipped"] += 1
                print(f"[{index}] SKIPPED {label} ({status})")
            time.sleep(0.05)
        except OSError as error:
            item["firebase_upload"] = "error"
            item["firebase_error"] = str(error)
            summary["failed"] += 1
            print(f"[{index}] ERROR {label}: {error}", file=sys.stderr)

    progress["summary"] = summary
    progress["firestore_product_count"] = len(by_barcode)
    progress["completed_at"] = datetime.now(timezone.utc).isoformat()
    PROGRESS_PATH.write_text(
        json.dumps(progress, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print("Summary:", summary)
    print("Wrote", PROGRESS_PATH.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

# Firebase Security Rules (Firestore + Storage)

แอป sync ข้อมูลผ่าน path `stores/{storeId}/…` (default `storeId = default` จาก `AppConfig`).

ถ้าเจอ error:

```
PERMISSION_DENIED: Missing or insufficient permissions
```

แปลว่า **ยังไม่ได้ตั้ง Security Rules** ใน Firebase Console (default = ปฏิเสธทุก request)

## ไฟล์ rules ใน repo

| ไฟล์ | ใช้กับ |
|------|--------|
| [`firebase/firestore.rules`](../firebase/firestore.rules) | Firestore (`stores/{storeId}/products`, `categories`, `sales`) |
| [`firebase/storage.rules`](../firebase/storage.rules) | Storage (`stores/{storeId}/products/{id}/image.*`) |

**MVP:** rules เปิด read/write ชั่วคราว (`if true`) เพราะยังไม่มี Firebase Auth ใน sync flow  
**Phase 2:** เปลี่ยนเป็น `request.auth != null` + จำกัดตาม `storeId`

## วิธีที่ 1 — Deploy ผ่าน Firebase CLI (แนะนำ)

```bash
cd /path/to/pos_app
firebase use pos-app-3f0c4
firebase deploy --only firestore:rules,storage
```

## วิธีที่ 2 — วางใน Firebase Console

### Firestore

1. เปิด [Firebase Console](https://console.firebase.google.com/) → project **pos-app-3f0c4**
2. **Build** → **Firestore Database** → แท็บ **Rules**
3. วางเนื้อหาจาก `firebase/firestore.rules` แล้วกด **Publish**

### Storage

1. **Build** → **Storage** → แท็บ **Rules**
2. วางเนื้อหาจาก `firebase/storage.rules` แล้วกด **Publish**

> ถ้ายังไม่ได้เปิด Storage ให้กด **Get started** ก่อน (เลือก location เดียวกับ Firestore)

## ตรวจว่าใช้งานได้

1. รันแอป flavor `dev` พร้อมเน็ต
2. สร้าง/แก้สินค้าหรือหมวดในแอป
3. ดู sync indicator เปลี่ยนเป็น synced
4. ใน Console → Firestore → ควรเห็น `stores/default/categories` และ `products`

## หมายเหตุด้านความปลอดภัย

Rules แบบ `if true` **ใช้ได้แค่ dev/stg** — ห้ามใช้ production  
เมื่อทำ Login (Phase 2) ให้เปลี่ยนเป็น auth-based rules เช่น:

```javascript
match /stores/{storeId}/{document=**} {
  allow read, write: if request.auth != null
    && request.auth.token.storeId == storeId;
}
```

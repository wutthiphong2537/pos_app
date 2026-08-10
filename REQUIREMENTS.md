# POS Mini Mart — Requirements

> เอกสารเก็บ requirement ก่อนเริ่มพัฒนา `pos_app`  
> อัปเดตล่าสุด: 2026-08-10 (หน้าซิงค์ต่อชนิดข้อมูล `/sync`)

---

## 1. ภาพรวมโปรเจกต์

ระบบ **POS สำหรับมินิมาร์ท** ใช้งานหน้าร้าน (Point of Sale) รองรับการขายสินค้า จัดการสต็อก รายงานยอดขาย และอุปกรณ์ต่อพ่วง (สแกนเนอร์, เครื่องพิมพ์)

**อ้างอิงสถาปัตยกรรม:** [`ldd-zoning-officer`](../ldd-zoning-officer) — Flutter monorepo (Melos + Clean Architecture)

---

## 2. Platform & Device

| รายการ | รายละเอียด |
|--------|------------|
| **อุปกรณ์หลัก** | Tablet / iPad (tablet-first) |
| **Orientation** | Landscape เป็นหลัก |
| **iOS** | iPadOS — ไม่เน้น iPhone layout |
| **Android** | Tablet (`smallestWidthDp` ≥ 600) |
| **Phone** | Fallback ได้ แต่ไม่ใช่เป้าหมายหลัก |

### Layout หลัก (หน้าขาย)

```
┌─────────────────────────────────────────────────────┐
│  [ค้นหา/สแกน]  [หมวดหมู่]  [สินค้าขายดี]            │
├──────────────────────┬──────────────────────────────┤
│                      │  ตะกร้า (รายการ)             │
│  Grid สินค้า          │  ─────────────────           │
│  หรือ Quick keys      │  รวม: ฿xxx                  │
│                      │  [เงินสด] [QR] [บัตร]        │
└──────────────────────┴──────────────────────────────┘
```

### Design guidelines

- Design size อ้างอิง: `1024×768` (iPad landscape) หรือ `834×1194` (portrait)
- Touch target ขั้นต่ำ ~48–56dp
- ตัวเลขยอดเงิน/ราคาอ่านง่ายจากระยะยืนหน้าเคาน์เตอร์
- Navigation: sidebar หรือ top bar (ไม่ใช้ bottom nav แบบมือถือ)

---

## 3. Design System & Theme

**อ้างอิง Figma:** [Mobile Apps – Prototyping Kit (Community)](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv/Mobile-Apps-%E2%80%93-Prototyping-Kit--Community-?node-id=261-8659)

> Kit นี้ออกแบบมาสำหรับ mobile — สำหรับ POS tablet ใช้ **token เดิม** แต่ scale ขนาดปุ่ม/spacing ให้ใหญ่ขึ้นตาม §2 (touch target 48–56dp)

### 3.1 สี (Color)

#### Highlight — Primary brand (น้ำเงิน)

| Token | Hex | ใช้เมื่อ |
|-------|-----|----------|
| `highlightDarkest` | `#006FFD` | Primary button, link, accent หลัก |
| `highlightDark` | `#2897FF` | Hover / pressed |
| `highlightMedium` | `#6FBAFF` | — |
| `highlightLight` | `#B4DBFF` | — |
| `highlightLightest` | `#EAF2FF` | Background tint โทน primary |

#### Neutral — Light (พื้นหลัง / เส้น / border)

| Token | Hex | ใช้เมื่อ |
|-------|-----|----------|
| `neutralLightDarkest` | `#C5C6CC` | Border, divider |
| `neutralLightDark` | `#D4D6DD` | — |
| `neutralLightMedium` | `#E8E9F1` | Surface secondary, icon bg |
| `neutralLightLight` | `#F8F9FE` | Page background |
| `neutralLightLightest` | `#FFFFFF` | Card, modal |

#### Neutral — Dark (ข้อความ)

| Token | Hex | ใช้เมื่อ |
|-------|-----|----------|
| `neutralDarkDarkest` | `#1F2024` | Heading, ข้อความหลัก |
| `neutralDarkDark` | `#2F3036` | — |
| `neutralDarkMedium` | `#494A50` | — |
| `neutralDarkLight` | `#71727A` | Body secondary, label |
| `neutralDarkLightest` | `#8F9098` | Caption, placeholder |

#### Support — Semantic

| กลุ่ม | Dark | Medium | Light (background) |
|-------|------|--------|---------------------|
| **Success** | `#298267` | `#3AC0A0` | `#E7F4E8` |
| **Warning** | `#E86339` | `#FFB37C` | `#FFF4E4` |
| **Error** | `#ED3241` | `#FF616D` | `#FFE2E5` |

### 3.2 Typography

**Font family:** `Inter` (โหลดเป็น asset ใน `app_design_system`)

| Token | Font | Size | Weight | Line height | ใช้เมื่อ |
|-------|------|------|--------|-------------|----------|
| `headingH4` | Inter | 14 | Bold (700) | 100% | Section title |
| `bodyM` | Inter | 14 | Regular (400) | 20px | ข้อความทั่วไป |
| `actionM` | Inter | 12 | Semi Bold (600) | 100% | ปุ่ม, CTA |
| `captionM` | Inter | 10 | Semi Bold (600) | 100%, tracking +5% | Label เล็ก, badge |
| `displayTitle` | Inter | 24 | Black (900) | — | หัวข้อหน้า (จาก Figma header) |

**POS tablet overrides (draft):**

| Token | Size | หมายเหตุ |
|-------|------|----------|
| ราคา / ยอดรวม | 28–36 | ตัวเลขใหญ่ชัดบนหน้าขาย |
| `actionM` (tablet) | 14–16 | ปุ่มชำระเงิน, quick key |

### 3.3 Spacing & Radius

| Token | ค่า (จาก Figma) | ใช้เมื่อ |
|-------|----------------|----------|
| `spaceXs` | 4 | Gap เล็ก |
| `spaceSm` | 8 | Gap ใน button, icon |
| `spaceMd` | 16 | Padding มาตรฐาน |
| `spaceLg` | 24 | Gap ระหว่าง section |
| `spaceXl` | 32 | Page padding |
| `radiusSm` | 8 | Tertiary button |
| `radiusMd` | 12 | Primary / Secondary button |
| `radiusLg` | 16 | Card, color swatch, icon container |

### 3.4 Components (อ้างอิง Figma)

#### Button Primary (`node 6:786`)

- Background: `#006FFD`
- Text: white, `actionM` (12sp)
- Height: 40 (kit) → **48–56 บน tablet POS**
- Padding: horizontal 16, vertical 12
- Border radius: 12
- Gap icon–text: 8

#### Button Secondary (`node 6:883`)

- Border: 1.5px `#006FFD`
- Text: `#006FFD`
- พื้นหลัง: transparent / white
- ขนาด/radius เหมือน Primary

#### Button Tertiary (`node 6:968`)

- ไม่มี border / background
- Text: `#006FFD`
- Border radius: 8

#### Components อื่นใน kit (implement ทีหลัง)

Navigation, Input, Badge, Card, Search, Tag, Dialog — ดูหน้า `❖ Components` ในไฟล์ Figma เดียวกัน

### 3.5 Theme (Flutter — `app_design_system`)

```dart
// โครงสร้างเป้าหมาย (ยังไม่ implement)
AppColors       // จาก §3.1
AppTypography   // จาก §3.2
AppSpacing      // จาก §3.3
AppRadius       // จาก §3.3
DesignSystemTheme.light()  // Material ThemeData + extensions
```

- ใช้ `flutter_screenutil` หรือ scale จาก design size tablet `1024×768`
- Semantic colors map ไป `ColorScheme` ของ Material 3:
  - `primary` → `highlightDarkest`
  - `onPrimary` → white
  - `surface` → `neutralLightLightest`
  - `background` → `neutralLightLight`
  - `error` → `errorDark`

### 3.6 Figma links สำหรับอ้างอิงเพิ่ม

| หัวข้อ | Node | Link |
|--------|------|------|
| Color | `261:8659` | [เปิด](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv?node-id=261-8659) |
| Button | `248:4131` | [เปิด](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv?node-id=248-4131) |
| Components ทั้งหมด | `6:757` | [เปิด](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv?node-id=6-757) |

---

## 4. Features

### 4.1 Core — ขายหน้าร้าน (MVP ต้องมี)

- [ ] สแกน/ค้นหาสินค้า (บาร์โค้ด, ชื่อ, รหัส)
- [ ] ปุ่มสินค้าขายดี (Quick keys)
- [ ] ตะกร้าสินค้า — เพิ่ม/ลดจำนวน, ลบรายการ
- [ ] ชำระเงินเงินสด + คำนวณเงินทอน
- [ ] พิมพ์ใบเสร็จ (thermal printer)
- [ ] จัดการสินค้าพื้นฐาน (ชื่อ, บาร์โค้ด, ราคา, หมวดหมู่, รูปภาพ) — ดู §4.1.1, §4.1.2
- [ ] จัดการหมวดหมู่พื้นฐาน (เลือก/สร้างหมวดตอนเพิ่มสินค้า) — ดู §4.2.2
- [ ] ตัดสต็อกอัตโนมัติเมื่อขาย (local DB ก่อน — sync ไป Firebase ทีหลัง); **อนุญาตขายแม้สต็อก 0/ติดลบ** (แจ้งเตือน “หมด” บน UI แต่ไม่บล็อก)
- [ ] เก็บข้อมูลทุก transaction ลง local database ก่อนเสมอ (ขายได้แม้ offline)

### 4.1.1 Products — จัดการสินค้า (MVP)

หน้าจัดการสินค้าในแท็บ **Products** — อ่าน/เขียนผ่าน local DB (`app_database` + package `products`)

- [x] รายการสินค้า (stream จาก Drift) + ค้นหาชื่อ / บาร์โค้ด / SKU
- [x] เพิ่ม / แก้ไขสินค้า (ชื่อ, บาร์โค้ด, SKU, หมวด, หน่วย, ราคา, ต้นทุน, สต็อก)
- [ ] **รูปภาพสินค้า** — เลือก/ถ่าย/ลบรูปในฟอร์ม; เก็บไฟล์บน **Firebase Storage** — ดู §4.1.2
- [x] ปิดการขายสินค้า (soft delete — `is_active = false`)
- [ ] แสดง thumbnail รูปในรายการสินค้า + grid หน้าขาย (fallback placeholder ถ้าไม่มีรูป)
- [ ] กรองตามหมวดหมู่บนหน้ารายการ
- [ ] แสดงสินค้าที่ปิดการขาย (toggle แสดง inactive)
- [ ] **Export สินค้า** — ดู §4.2.1
- [ ] **Import สินค้า** — ดู §4.2.1
- [ ] **ดาวน์โหลด Template Excel** — ดู §4.2.3

### 4.1.2 Products — รูปภาพสินค้า (Firebase Storage)

สินค้า 1 รายการมีรูปได้ **สูงสุด 1 รูป** (optional) — ใช้แสดงในรายการสินค้า, ฟอร์มแก้ไข และ grid หน้าขาย

#### ฟีเจอร์

- [ ] ฟอร์มสินค้า — เลือกรูปจาก **แกลเลอรี** หรือ **กล้อง** (tablet)
- [ ] แสดง preview รูปก่อนบันทึก; ปุ่ม **ลบรูป** (ลบทั้ง local cache และไฟล์บน Storage เมื่อ sync สำเร็จ)
- [ ] รายการสินค้า — thumbnail ขนาดเล็ก (placeholder icon ถ้าไม่มีรูป)
- [ ] Grid หน้าขาย — แสดงรูปสินค้า (โหลดจาก cache ก่อนเมื่อ offline)
- [ ] บีบอัด/resize ก่อนอัปโหลด (เช่น สูงสุด 1024px, JPEG quality ~80%) — ลดขนาดไฟล์และเวลา sync

#### ที่เก็บข้อมูล

| ชั้น | เก็บอะไร | หมายเหตุ |
|------|----------|----------|
| **Firebase Storage** | ไฟล์รูปจริง (binary) | source of truth สำหรับรูป — ดู path ด้านล่าง |
| **Local DB** (`products`) | `image_storage_path`, `image_url` | path ใน Storage + download URL (cache metadata) |
| **Local disk** | thumbnail / ไฟล์ชั่วคราว | cache สำหรับแสดง offline; ลบได้เมื่อเต็ม |

#### Path บน Firebase Storage (draft)

```
stores/{storeId}/products/{productId}/image.{ext}
```

- `{storeId}` — รหัสร้าน/สาขา (multi-branch — Phase 3)
- `{productId}` — UUID สินค้า (local = remote id เดียวกัน)
- `{ext}` — `jpg` / `png` / `webp` ตามไฟล์ที่อัปโหลด
- อัปโหลดใหม่ทับไฟล์เดิม (same path) — ไม่สะสมเวอร์ชันเก่าใน MVP

#### ฟิลด์ใน local DB (เพิ่มในตาราง `products`)

| ฟิลด์ | ประเภท | หมายเหตุ |
|-------|--------|----------|
| `image_storage_path` | text, nullable | path ใน Firebase Storage |
| `image_url` | text, nullable | download URL ล่าสุด (อัปเดตหลังอัปโหลดสำเร็จ) |
| `image_updated_at` | datetime, nullable | ใช้เปรียบเทียบ sync / cache invalidation |

#### Flow บันทึกรูป (local-first)

1. ผู้ใช้เลือกรูปในฟอร์ม → บันทึกไฟล์ชั่วคราว + thumbnail ลง **local disk**
2. บันทึกสินค้าลง **local DB** ก่อน (มี `image_storage_path` แต่ `image_url` อาจยัง null)
3. **Enqueue** งานอัปโหลดรูปใน outbox (`app_sync`) — ไม่ block UI — **ทำแล้ว** (`entityType: product_image`)
4. เมื่อมีเน็ต → อัปโหลดไป Firebase Storage → อัปเดต `image_url` ใน local DB + metadata บน Firestore — **ทำแล้ว** (`FirebaseSyncService`)
5. ลบรูป → ลบ cache local ทันที + enqueue ลบไฟล์บน Storage

#### กฎและข้อจำกัด

| รายการ | ค่า |
|--------|-----|
| รูปแบบที่รองรับ | JPEG, PNG, WebP |
| ขนาดไฟล์สูงสุด (หลังบีบอัด) | 2 MB |
| จำนวนรูปต่อสินค้า | 1 |
| Offline | แสดงจาก local cache ได้; อัปโหลดรอเมื่อมีเน็ต |
| สิทธิ์ Storage | ผูกกับ Firebase Auth + rules ตาม `storeId` (Phase 2) |

#### Technical (draft)

| รายการ | แนวทาง |
|--------|--------|
| Package | `products` (domain + data + presentation) |
| Storage SDK | `firebase_storage` |
| เลือกรูป | `image_picker` |
| Cache รูป | `cached_network_image` + local file path สำหรับ offline |
| Upload | ผ่าน `app_sync` outbox แยกจาก sync ข้อมูลสินค้า (หรือรวมใน transaction เดียว — ตัดสินใจทีหลัง) |
| Security rules | อ่าน/เขียนเฉพาะ authenticated user ของร้านนั้น |

#### Import / Export Excel

- รูปภาพ **ไม่ embed** ในไฟล์ Excel (MVP)
- Import Excel ไม่สร้างรูป — ต้องเพิ่มรูปทีละรายการในแอป
- Export Excel อาจมีคอลัมน์ `image_url` (optional, read-only) ใน Phase 2 — ไม่ใช่ MVP

### 4.2 Phase 2

- [x] ยกเลิกบิล / คืนสินค้า (ต้องมีสิทธิ์ผู้จัดการ) — `VoidSaleUseCase` + บิลล่าสุดใน Settings
- [x] Login พนักงาน (PIN) — local Drift `staff` + `authentication` package
- [x] Role-based access (แคชเชียร์ vs ผู้จัดการ) — `StaffPermissions`; ซ่อน Inventory / Excel / หมวดหมู่ CRUD สำหรับแคชเชียร์
- [x] รายงานพื้นฐาน — ยอดขายรายวัน, สินค้าขายดี (`reports` package)
- [x] รับสินค้าเข้า / นับสต็อก / ปรับยอด — `inventory` package + `SaleDao.recordStockMovement`
- [x] **จัดการหมวดหมู่** (CRUD + sync outbox บน insert/update/delete) — ดู §4.2.2
- [x] **Import / Export สินค้าผ่าน Excel** — ดู §4.2.1, §4.2.3
- [x] Sync ข้อมูลไป Firebase (บิล, สต็อก, สินค้า, หมวดหมู่) — `FirebaseSyncService` + outbox; background + retry (สูงสุด 5 ครั้ง)
- [x] อัปโหลด/ลบรูปสินค้าไป **Firebase Storage** ผ่าน outbox — ดู §4.1.2

### 4.2.1 Products — Import / Export Excel

ใช้สำหรับนำเข้าสินค้าจำนวนมากตอนเปิดร้าน / อัปเดตราคาเป็นชุด และส่งออกเพื่อแก้ไขนอกแอป

**สิทธิ์:** ต้องมีสิทธิ์ **ผู้จัดการ** (เมื่อถึง Phase 2 — role-based)

#### Export สินค้า

- [ ] Export รายการสินค้าทั้งหมด (หรือตาม filter หมวดหมู่ / สถานะ active) เป็นไฟล์ **`.xlsx`**
- [ ] รองรับเลือกคอลัมน์ที่ต้องการ export (optional)
- [ ] รูปแบบ export:
  - **ข้อมูลสินค้า** — ตามโครงสร้าง §4.2.3 (default)
  - **Template ว่าง** — header + แถวตัวอย่าง 1 แถว (ดู §4.2.3)
- [ ] แชร์ / บันทึกไฟล์ผ่าน system share sheet (tablet)
- [ ] ชื่อไฟล์มี timestamp เช่น `products_20260701_1430.xlsx` / `products_template_20260701.xlsx`
- [ ] Export จากหน้า Products — ปุ่ม **ส่งออก Excel** และ **ดาวน์โหลด Template**

#### Import สินค้า

- [ ] เลือกไฟล์ `.xlsx` / `.xls` / `.csv` จากเครื่อง (file picker)
  - CSV: UTF-8 (รองรับ BOM), คั่นด้วย `,` / `;` / tab; header แถวแรกเหมือน Excel
- [ ] อ่านและ validate ก่อน import — แสดง **preview** + รายการ error ต่อแถว (ไม่ import จนกว่าจะ confirm)
- [ ] โหมด import:
  - **เพิ่มใหม่** — สินค้าที่ไม่มีในระบบ
  - **อัปเดต** — match ด้วย `barcode` หรือ `sku` แล้วอัปเดตฟิลด์ที่ระบุ
  - **เพิ่ม + อัปเดต** (upsert) — **default**
- [ ] หมวดหมู่ในไฟล์: สร้างหมวดใหม่อัตโนมัติถ้ายังไม่มี (match ชื่อหมวด — case-insensitive)
- [ ] บันทึกลง **local DB ก่อน** — ไม่ block UI (batch + progress bar)
- [ ] หลัง import สำเร็จ enqueue sync ไป Firebase (เมื่อถึง Phase sync)
- [ ] Import จากหน้า Products — ปุ่ม **นำเข้า Excel**

#### Validation & UX (Import)

- [ ] แถวซ้ำ `barcode` / `sku` ในไฟล์เดียวกัน → แจ้ง error
- [ ] `barcode` / `sku` ซ้ำกับข้อมูลในระบบ (โหมดเพิ่มใหม่) → แจ้ง error
- [ ] ราคา / ต้นทุน / สต็อก ต้องเป็นตัวเลข ≥ 0
- [ ] `is_active` รับ `true`/`false`, `1`/`0`, `ใช่`/`ไม่` (map อัตโนมัติ)
- [ ] แสดงสรุปหลัง import: **เพิ่ม X**, **อัปเดต Y**, **ข้าม Z**, **ล้มเหลว W**
- [ ] แถวที่ล้มเหลว export เป็นไฟล์ error log (optional — `.xlsx` หรือแสดงในหน้า)

#### Technical (draft)

| รายการ | แนวทาง |
|--------|--------|
| Package | `products` |
| Library | `excel` หรือ `syncfusion_flutter_xlsio` (ตัดสินใจทีหลัง) |
| ไฟล์ชั่วคราว | app documents dir — ลบหลัง import/export เสร็จ |
| ขนาดไฟล์ | แจ้งเตือนถ้าเกิน limit (เช่น 5 MB / 10,000 แถว) |
| Background | ใช้ `compute` / isolate สำหรับ parse ไฟล์ใหญ่ (ถ้าจำเป็น) |

### 4.2.2 Categories — จัดการหมวดหมู่

หมวดหมู่ใช้ร่วมกับสินค้าและหน้าขาย (filter / quick key ตามหมวด — ทีหลัง)

**สิทธิ์:** ผู้จัดการเท่านั้น (Phase 2 — role-based); MVP อนุญาตทุกคนที่เข้าหน้า Products

#### ฟีเจอร์

- [ ] หน้ารายการหมวดหมู่ — ชื่อ, จำนวนสินค้าในหมวด, วันที่สร้าง
- [ ] เพิ่มหมวดหมู่ (ชื่อไม่ซ้ำ — trim + case-insensitive)
- [ ] แก้ไขชื่อหมวดหมู่
- [ ] ลบหมวดหมู่ — ได้เฉพาะเมื่อ **ไม่มีสินค้าผูกอยู่** (หรือบังคับย้ายสินค้าไปหมวดอื่นก่อนลบ)
- [ ] ค้นหาหมวดหมู่
- [ ] เรียงลำดับหมวด (manual sort order — optional, เก็บ `sort_order` ใน DB)
- [ ] เลือกหมวดจาก **dropdown / searchable list** ในฟอร์มสินค้า (แทนการพิมพ์ชื่ออย่างเดียว)

#### ข้อมูล (local DB — ตาราง `categories`)

| ฟิลด์ | ประเภท | หมายเหตุ |
|-------|--------|----------|
| `id` | UUID | primary key |
| `name` | text | unique (case-insensitive) |
| `sort_order` | int | optional — สำหรับเรียงบน UI |
| `created_at` | datetime | |
| `updated_at` | datetime | |

#### UX

- [ ] เข้าจากหน้า Products — ปุ่ม **จัดการหมวดหมู่**
- [ ] ยืนยันก่อนลบ (`CommonDialog.showConfirm`)
- [ ] แสดงจำนวนสินค้าในหมวดก่อนลบ

#### Technical (draft)

| รายการ | แนวทาง |
|--------|--------|
| Package | `products` (vertical slice เดียวกับสินค้า) |
| DAO | `CategoryDao` ใน `app_database` (มีแล้ว) |
| Domain | `CategoryEntity`, `CategoryRepository`, use cases CRUD |

### 4.2.3 Products — โครงสร้างไฟล์ Excel

ไฟล์ Excel สำหรับ **import**, **export** และ **template** ใช้โครงสร้างเดียวกัน

#### Sheet

| รายการ | ค่า |
|--------|-----|
| ชื่อ sheet | `products` (หรือ `สินค้า`) |
| แถวที่ 1 | Header (ชื่อคอลัมน์) |
| แถวที่ 2+ | ข้อมูลสินค้า (template มีแถวตัวอย่าง 1 แถว) |

#### คอลัมน์ (ลำดับมาตรฐาน)

| # | คอลัมน์ (EN) | Header ไทย (รองรับ) | บังคับ | ประเภท | ตัวอย่าง | หมายเหตุ |
|---|--------------|---------------------|--------|--------|----------|----------|
| A | `barcode` | `บาร์โค้ด` | ใช่* | text | `8850999123456` | *บังคับถ้าไม่มี `sku` |
| B | `sku` | `รหัสสินค้า` / `SKU` | ใช่* | text | `SKU-001` | *บังคับถ้าไม่มี `barcode` |
| C | `name` | `ชื่อสินค้า` / `ชื่อ` | ใช่ | text | `น้ำดื่ม 600ml` | |
| D | `category` | `หมวดหมู่` / `หมวด` | ไม่ | text | `เครื่องดื่ม` | สร้างหมวดใหม่ถ้ายังไม่มี |
| E | `unit` | `หน่วย` | ไม่ | text | `ขวด` | default `ชิ้น` |
| F | `price` | `ราคาขาย` / `ราคา` | ใช่ | number | `15.00` | ≥ 0 |
| G | `cost` | `ต้นทุน` | ไม่ | number | `10.50` | ≥ 0 |
| H | `stock` | `สต็อก` / `คงเหลือ` | ไม่ | integer | `100` | ≥ 0; upsert อัปเดตยอด |
| I | `is_active` | `เปิดขาย` / `ใช้งาน` | ไม่ | boolean | `true` | default `true` |

> **รูปภาพ:** ไม่มีคอลัมน์รูปใน Excel (MVP) — จัดการรูปในแอปเท่านั้น; ดู §4.1.2. คอลัมน์ `image_url` (read-only) อาจเพิ่มใน Phase 2 สำหรับ export เท่านั้น

#### Header mapping (อัตโนมัติ)

ระบบ map header จากชื่อคอลัมน์ — ไม่สนลำดับคอลัมน์ (อ่านจากแถวแรก):

| ฟิลด์ | รับชื่อ header (case-insensitive) |
|-------|-----------------------------------|
| `barcode` | `barcode`, `บาร์โค้ด`, `bar code` |
| `sku` | `sku`, `รหัสสินค้า`, `รหัส` |
| `name` | `name`, `ชื่อ`, `ชื่อสินค้า`, `product name` |
| `category` | `category`, `หมวด`, `หมวดหมู่` |
| `unit` | `unit`, `หน่วย` |
| `price` | `price`, `ราคา`, `ราคาขาย` |
| `cost` | `cost`, `ต้นทุน` |
| `stock` | `stock`, `สต็อก`, `คงเหลือ` |
| `is_active` | `is_active`, `active`, `เปิดขาย`, `ใช้งาน` |

#### ตัวอย่างไฟล์ Template

```
| barcode       | sku     | name            | category   | unit | price | cost  | stock | is_active |
|---------------|---------|-----------------|------------|------|-------|-------|-------|-----------|
| 8850999123456 | SKU-001 | น้ำดื่ม 600ml   | เครื่องดื่ม | ขวด  | 15    | 10.5  | 100   | true      |
```

#### ตัวอย่างไฟล์ Export (หลายแถว)

- Export ทุกคอลัมน์ตามตารางด้านบน
- คอลัมน์ `category` = **ชื่อหมวด** (ไม่ใช่ UUID)
- สินค้าที่ `is_active = false` ยัง export ได้ (ถ้าเลือก export รวม inactive)

#### กฎ Import (สรุป)

1. ข้ามแถวว่าง (ไม่มี `name` และไม่มี `barcode`/`sku`)
2. Match upsert: `barcode` ก่อน → ถ้าไม่มี ใช้ `sku` → ถ้าไม่มีทั้งคู่ = แถวใหม่
3. ฟิลด์ว่างในโหมดอัปเดต = **ไม่ทับ** ค่าเดิม (ยกเว้น `stock` ถ้าเลือกโหมด "ปรับยอดสต็อก" — ตัดสินใจทีหลัง)
4. หมวดหมู่: สร้างใหม่หรือผูกกับหมวดที่ชื่อตรงกัน

- [ ] มี **template Excel ว่าง** ให้ดาวน์โหลดจากหน้า Products
- [ ] รองรับ header ภาษาไทยและอังกฤษ (map คอลัมน์อัตโนมัติตามตารางด้านบน)

### 4.3 Phase 3

- [ ] ชำระเงินหลายช่องทาง — โอน, QR PromptPay, บัตร
- [ ] โปรโมชัน & ส่วนลด (รายการ/ทั้งบิล, ซื้อ X แถม Y)
- [ ] สมาชิก / สะสมแต้ม
- [ ] Pull ข้อมูลจาก Firebase (สินค้า/ราคา/โปรโมชันจากส่วนกลาง)
- [ ] แจ้งเตือนสินค้าใกล้หมด / หมดอายุ
- [ ] Multi-branch (หลายสาขา)

### 4.4 มินิมาร์ทเฉพาะ (Optional)

- [ ] สินค้าชั่งน้ำหนัก (ผัก/ผลไม้ ราคาต่อ กก.)
- [ ] บริการเติมเงิน / จ่ายบิล
- [ ] Supplier management

---

## 5. Hardware

| อุปกรณ์ | รายละเอียด |
|---------|------------|
| Barcode scanner | Bluetooth / USB HID |
| Thermal printer | 58mm / 80mm, ESC/POS |
| Cash drawer | ผ่าน printer (optional) |

---

## 6. Data Strategy — Local-first + Firebase Sync

### หลักการ

| หลักการ | รายละเอียด |
|---------|------------|
| **Local-first** | อ่าน/เขียนข้อมูลผ่าน **local database** เป็นหลัก — UI และ business logic ไม่รอ network |
| **Offline ได้** | ขาย, ตัดสต็อก, พิมพ์ใบเสร็จ ทำงานได้ครบเมื่อไม่มีเน็ต |
| **Asset offline** | ฟอนต์ Inter **bundle ลงแอป** (`app_design_system/assets/fonts/`) — ไม่ดึงจาก network ตอน runtime (เลิกใช้ `google_fonts`) |
| **Firebase = remote** | ใช้ **Firebase** เป็นที่เก็บข้อมูลกลาง + sync ขึ้น/ลงตามเวลาที่เหมาะสม |
| **ไม่ block UX** | Sync ทำ background — ไม่ block หน้าขาย |

### ข้อมูลที่เก็บ local (source of truth ขณะใช้งานหน้าร้าน)

- สินค้า, หมวดหมู่, ราคา, **metadata รูปสินค้า** (`image_storage_path`, `image_url`)
- **Cache รูปสินค้า** (thumbnail บนเครื่อง) — แสดง offline ได้
- สต็อกคงเหลือ
- บิลขาย / รายการในบิล
- คิว sync (outbox) — รายการที่ยังไม่ได้ push ไป Firebase
- การตั้งค่าร้าน / เครื่องพิมพ์ (local config)

### ข้อมูลบน Firebase (remote)

- บิลที่ sync แล้ว (สำรอง + รายงานส่วนกลาง)
- สต็อก / สินค้า (master หรือ replica ตามสาขา) — metadata ใน Firestore
- **รูปสินค้า** — ไฟล์ใน **Firebase Storage** (`stores/{storeId}/products/{productId}/…`) — ดู §4.1.2
- ผู้ใช้ / สิทธิ์ (ถ้าใช้ Firebase Auth)
- รายงานรวม / multi-branch (Phase 3)

### เวลาที่ sync (timing)

| เหตุการณ์ | ทิศทาง | หมายเหตุ |
|-----------|--------|----------|
| หลังชำระเงินสำเร็จ | Local → Firebase | enqueue ทันที, push เมื่อมีเน็ต |
| หลังแก้สต็อก / รับของเข้า | Local → Firebase | batch ได้ถ้าหลายรายการ |
| หลังบันทึก/แก้ไขรูปสินค้า | Local → **Firebase Storage** | enqueue อัปโหลด/ลบ; อัปเดต `image_url` หลังสำเร็จ |
| เปิดแอป / กลับมา foreground | สองทาง | pull สินค้า/ราคาล่าสุด + push outbox + flush คิวรูป |
| มีเน็ตกลับมาหลัง offline | Local → Firebase | flush outbox ทั้งหมด (retry with backoff) |
| Periodic background | สองทาง | ช่วงเวลาที่เหมาะสม (เช่น ทุก 5–15 นาที เมื่อแอปเปิดอยู่) |
| Manual refresh | Pull | ผู้จัดการดึงข้อมูลล่าสุดจาก Firebase |

### Sync flow (สรุป) — implemented

```
[UI / BLoC]
    ↓ read/write
[Repository]
    ↓
[Local DB]  ←── source of truth ขณะขาย
    ↓ enqueue (sync_outbox)
[FirebaseSyncService] ──เมื่อมีเน็ต──→ [Firestore + Storage]
    ↑ pull products/categories ────┘
```

- Package: `app_sync` — `FirebaseSyncService` (แทน stub)
- Outbox types: `sale`, `sale_void`, `product`, `product_image`, `category`
- Firestore path: `stores/{storeId}/…` (`storeId` จาก `AppConfig`, default `default`)
- Security rules: `firebase/firestore.rules` + `firebase/storage.rules` (MVP เปิด read/write; Phase 2 ผูก Auth) — ดู `docs/firebase-rules.md`
- Trigger: เปิดแอป, connectivity กลับมา, ทุก 5 นาที
- UI:
  - `SyncStatusIndicator` ที่ NavigationRail — กดเปิดหน้า `/sync` + badge จำนวนค้าง (ไม่ sync ทันที)
  - หน้า `SyncPage` (`packages/app_shell`) — การ์ดต่อชนิด (สินค้า / หมวด / บิล=`sale`+`sale_void` / รูป) แสดงจำนวนค้าง + ปุ่มซิงค์ต่อชนิด; ปุ่ม **ซิงค์ทั้งหมด** = push outbox ทุกชนิด + pull; ข้อความ error/offline อ่านง่าย
  - API: `SyncService.overviewStream` / `syncAll` / `syncEntityTypes`

### กฎ sync

- ทุก write สำคัญต้อง **commit local ก่อน** แล้วค่อย mark `pending_sync`
- Push ใช้ **idempotent key** (เช่น `saleId` UUID) ป้องกันบิลซ้ำ
- Retry: exponential backoff เมื่อ Firebase ล้มเหลว
- แสดงสถานะ sync ใน UI — ไอคอน rail + หน้า `/sync` แยกการ์ดต่อชนิด; ไม่รบกวนการขาย
  - เมื่อ error/offline แสดงคำแนะนำว่าขายได้ตามปกติ และจะส่งเมื่อมีเน็ต
- Conflict: หน้าร้าน (local sale) ชนะสำหรับบิลที่ขายแล้ว; master สินค้า/ราคา ใช้ `updatedAt` ล่าสุด (รายละเอียดตัดสินใจทีหลัง)

### Tech (draft)

| ชั้น | เทคโนโลยี |
|------|-----------|
| Local DB | **Drift** (`app_database`) |
| Remote | **Firebase** — Firestore และ/หรือ Realtime DB + **Firebase Storage** (รูปสินค้า) + Firebase Auth |
| Sync layer | package `app_sync` — outbox, scheduler, conflict handler, **image upload queue** |

---

## 7. สถาปัตยกรรม (อ้างอิง ldd-zoning-officer)

### Tech stack

| หมวด | เทคโนโลยี |
|------|-----------|
| Monorepo | Melos 8 + Dart `workspace:` |
| Flutter | FVM (อ้างอิง `3.44.2` จาก ldd-zoning-officer) |
| Architecture | Clean Architecture (domain / data / presentation) |
| State | `flutter_bloc` |
| DI | `get_it` + `injectable` |
| Routing | `go_router` |
| Local DB | **Drift** — **local-first** (`app_database`) |
| Remote / Sync | **Firebase** (Firestore, **Storage**, Auth) + sync service |
| Image picker / cache | `image_picker`, `cached_network_image` |
| Network | `dio` + `retrofit` (ถ้ามี REST เสริมนอก Firebase) |
| i18n | `slang` |
| Assets | `flutter_gen` |
| Flavors | `dev` / `stg` / `prd` |

### โครงสร้าง package (draft)

```
pos_app/
├── lib/                         # main, app, flavors
├── packages/
│   ├── app_config
│   ├── common                    # + local DB helpers, sync status
│   ├── app_sync                  # outbox, Firebase sync, scheduler
│   ├── app_session
│   ├── app_event_bus
│   ├── app_di
│   ├── app_router
│   ├── app_design_system        # tablet-first design tokens
│   ├── app_shell                # POS shell (sidebar / top bar)
│   ├── splash
│   ├── authentication
│   ├── sales                    # ตะกร้า + ชำระเงิน
│   ├── products                 # จัดการสินค้า
│   ├── inventory                # สต็อก
│   ├── reports                  # รายงาน
│   └── settings                 # printer, ร้าน, profile
└── REQUIREMENTS.md
```

### กฎสำคัญ

- `presentation` → `domain` ← `data` (ห้าม presentation import data โดยตรง)
- BLoC inject use case เท่านั้น — ไม่ inject repository/datasource
- 1 feature = 1 package (vertical slice)
- Shared entity → `app_session` หรือ package ร่วม

### สิ่งที่ POS ต้องเพิ่มนอกเหนือจาก ldd-zoning-officer

- **Local database first** — ทุก feature อ่าน/เขียนผ่าน local ก่อน
- **`app_sync`** — queue + push/pull Firebase ตาม timing ในหัวข้อ 6
- Hardware integration (printer, scanner)

### Data layer ใน feature package

```
Repository (interface — domain)
  └── RepositoryImpl (data)
        ├── LocalDataSource   ← อ่าน/เขียนหลัก
        └── RemoteDataSource  ← Firebase (ผ่าน app_sync หรือ inject โดยตรง)
```

---

## 8. ลำดับพัฒนา (Roadmap)

| Phase | ขอบเขต |
|-------|--------|
| **MVP** | Local DB + ขาย + สินค้า (CRUD) + หมวดพื้นฐาน + **รูปสินค้า (UI + local cache)** + เงินสด + ใบเสร็จ + สต็อก (offline ได้) |
| **Phase 2** | Firebase sync + **อัปโหลดรูปสินค้า Storage**, รายงาน, สิทธิ์, คืนสินค้า, **จัดการหมวดหมู่**, **Import/Export สินค้า Excel** |
| **Phase 3** | Pull master จาก Firebase, โปรโมชัน, ชำระหลายช่องทาง, multi-branch, สมาชิก |

---

## 9. สถานะ

- [x] รวบรวม requirement เบื้องต้น
- [x] กำหนด Design System อ้างอิง Figma
- [x] Scaffold โครง monorepo
- [ ] พัฒนา MVP

---

## 10. บันทึก / คำถามเปิด

### ตัดสินใจแล้ว

- [x] **Design System** — Mobile Apps Prototyping Kit (Figma Community)
- [x] **Local database first** — เก็บและทำงานบนเครื่องก่อนเสมอ
- [x] **Remote = Firebase** — sync ขึ้น/ลงตามเวลาที่เหมาะสม (ไม่ block UX)
- [x] **Local database = Drift** — package `app_database`
- [x] **รูปสินค้า = Firebase Storage** — metadata (`image_storage_path`, `image_url`) ใน local DB + Firestore; ไฟล์รูปใน Storage (§4.1.2)
- [x] **ไม่ทำระบบ Shift** — ตัดเปิด/ปิดกะออกจาก scope; ขายได้โดยไม่ต้องเปิดกะ; บิล sync ตาม outbox ปกติ

### ยังไม่ตัดสินใจ

- Firebase: Firestore vs Realtime Database (หรือใช้ร่วมกัน)
- รูปสินค้า: อัปโหลดใน MVP (พร้อม UI) หรือรอ Phase 2 sync — default: UI + local cache ใน MVP, อัปโหลด Storage เมื่อเปิด sync
- รองรับ phone fallback ระดับไหน
- Font ภาษาไทย: ใช้ Inter อย่างเดียวหรือเพิ่ม Kanit/Sarabun

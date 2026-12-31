# POS Mini Mart — Requirements

> เอกสารเก็บ requirement ก่อนเริ่มพัฒนา `pos_app`  
> อัปเดตล่าสุด: 2026-12-31 (คงของรางวัลบัตรประทับตราเมื่อเลือกสมาชิกคนเดิมซ้ำ)

---

## 1. ภาพรวมโปรเจกต์

ระบบ **POS สำหรับมินิมาร์ท** ใช้งานหน้าร้าน (Point of Sale) รองรับการขายสินค้า จัดการสต็อก รายงานยอดขาย และอุปกรณ์ต่อพ่วง (สแกนเนอร์, เครื่องพิมพ์)

**อ้างอิงสถาปัตยกรรม:** [`ldd-zoning-officer`](../ldd-zoning-officer) — Flutter monorepo (Melos + Clean Architecture)

---

## 2. Platform & Device

| รายการ          | รายละเอียด                         |
| --------------- | ---------------------------------- |
| **อุปกรณ์หลัก** | Tablet / iPad (tablet-first)       |
| **Orientation** | Landscape เป็นหลัก                 |
| **iOS**         | iPadOS — ไม่เน้น iPhone layout     |
| **Android**     | Tablet เป็นหลัก (iMin 8" / 10.1" / 15.6", Android 11 ทั้ง 32-bit และ 64-bit ติดตั้งได้) |
| **Phone**       | Fallback ได้ แต่ไม่ใช่เป้าหมายหลัก |

### Layout หลัก (หน้าขาย)

```
┌─────────────────────────────────────────────────────┐
│  [ค้นหา/สแกน]  [หมวดหมู่]  [สินค้าลัดในกริด↑]       │
├──────────────────────┬──────────────────────────────┤
│  Grid สินค้า          │  รวม / ส่วนลดรวม / VAT        │
│  (การ์ดพื้นเข้ม        │  รวมสุทธิ ฿xxx               │
│   + แถบราคา)         │  [ชำระเงิน F12] โอน/QR/บัตร │
│                      │  รายการ +/- ลบ แก้จำนวน      │
└──────────────────────┴──────────────────────────────┘
```

- UI ใกล้ POSPOS: การ์ดสินค้าพื้นเข้ม + แถบราคา; กริด **5 คอลัมน์**; แผงตะกร้าแสดงส่วนลดโปรจริง (VAT ยังเป็น `0`); โมดัลเงินสดเป็น keypad + ปุ่มทางลัด
- สวิตช์ **แสดงรูปในตะกร้า** (ค่าเริ่มต้นเปิด) — สลับได้ที่แผงตะกร้าหรือตั้งค่าด่วน; บันทึกใน SharedPreferences

### Design guidelines

- Design size อ้างอิง: `1024×768` (iPad landscape) หรือ `834×1194` (portrait)
- Touch target ขั้นต่ำ ~48–56dp
- ตัวเลขยอดเงิน/ราคาอ่านง่ายจากระยะยืนหน้าเคาน์เตอร์
- Navigation: sidebar ซ้ายแบบ DreamsPOS (collapse ≈72 / expanded ≈252) — ไอคอน+ป้ายเมื่อขยาย, ไอคอนอย่างเดียวเมื่อย่อ; ไม่ใช้ bottom nav แบบมือถือ; เมนู **Members** เปิดแดชบอร์ดและจัดการสมาชิก
- **ชั่วคราว:** ซ่อนเมนู **คลังสินค้า (Inventory)** และ **รายงาน (Reports)** จาก sidebar แท็บเล็ต (route/branch ยังอยู่ — เปิดเมนูกลับได้ภายหลัง)

---

## 3. Design System & Theme

**อ้างอิง Figma:** [Mobile Apps – Prototyping Kit (Community)](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv/Mobile-Apps-%E2%80%93-Prototyping-Kit--Community-?node-id=261-8659)

> Kit นี้ออกแบบมาสำหรับ mobile — สำหรับ POS tablet ใช้ **token เดิม** แต่ scale ขนาดปุ่ม/spacing ให้ใหญ่ขึ้นตาม §2 (touch target 48–56dp)

### 3.1 สี (Color)

อ้างอิงสไตล์ [DreamsPOS Figma](https://www.figma.com/design/yrJ1In3HGiRdAkG0nAY4AW) — ปรับ token/มุมโค้ง/เงาเท่านั้น **ไม่ย้ายตำแหน่ง UI**

#### Highlight — Brand (ส้ม / เขียวน้ำทะเล)

| Token               | Hex       | ใช้เมื่อ                                      |
| ------------------- | --------- | --------------------------------------------- |
| `highlightDarkest` / `brand` | `#FE9F43` | Accent, ขอบรายการที่เลือก, secondary CTA      |
| `highlightDark` / `primaryButton` | `#0E9384` | ปุ่มชำระเงิน / ยืนยัน (Grand Total โทน teal) |
| `highlightMedium`   | `#FFB874` | Hover / accent อ่อน                           |
| `highlightLight`    | `#FFD7B0` | Disabled fill                                 |
| `highlightLightest` / `selectedSurface` | `#FFF6EE` | พื้นเมนู/แถวที่เลือก                          |

#### Neutral — Light (พื้นหลัง / เส้น / border)

| Token                  | Hex       | ใช้เมื่อ                   |
| ---------------------- | --------- | -------------------------- |
| `neutralLightDarkest`  | `#A6AAAF` | Placeholder อ่อน           |
| `neutralLightDark`     | `#D0D4D9` | —                          |
| `neutralLightMedium` / `outline` | `#E6EAED` | Border, divider            |
| `neutralLightLight` / `background` | `#F9FAFB` | Page background            |
| `neutralLightLightest` / `surface` | `#FFFFFF` | Card, modal, input         |

#### Neutral — Dark (ข้อความ)

| Token                 | Hex       | ใช้เมื่อ              |
| --------------------- | --------- | --------------------- |
| `neutralDarkDarkest` / `onSurface` | `#212B36` | Heading, ข้อความหลัก  |
| `neutralDarkDark`     | `#092C4C` | Brand secondary navy  |
| `neutralDarkMedium`   | `#646B72` | Grey 600              |
| `neutralDarkLight` / `onSurfaceVariant` | `#5B6670` | Body secondary        |
| `neutralDarkLightest` | `#A6AAAF` | Caption, placeholder  |

#### Support — Semantic (สถานะ — ใช้คู่กับข้อความกำกับ)

| กลุ่ม       | Dark      | Medium    | Light (background) | ความหมาย        |
| ----------- | --------- | --------- | ------------------ | --------------- |
| **Success** | `#3EB780` | `#5CC994` | `#E9F5F4`          | ชำระสำเร็จ      |
| **Warning** | `#E04F16` | `#FE9F43` | `#FFF6EE`          | รอดำเนินการ     |
| **Error**   | `#FF0000` | `#FF616D` | `#FFE2E5`          | ข้อผิดพลาด      |

### 3.2 Typography

**Font family:** `Inter` (โหลดเป็น asset ใน `app_design_system`)

| Token          | Font  | Size | Weight          | Line height        | ใช้เมื่อ                      |
| -------------- | ----- | ---- | --------------- | ------------------ | ----------------------------- |
| `headingH4`    | Inter | 14   | Bold (700)      | 100%               | Section title                 |
| `bodyM`        | Inter | 14   | Regular (400)   | 20px               | ข้อความทั่วไป                 |
| `actionM`      | Inter | 12   | Semi Bold (600) | 100%               | ปุ่ม, CTA                     |
| `captionM`     | Inter | 10   | Semi Bold (600) | 100%, tracking +5% | Label เล็ก, badge             |
| `displayTitle` | Inter | 24   | Black (900)     | —                  | หัวข้อหน้า (จาก Figma header) |

**POS tablet overrides (draft):**

| Token              | Size  | หมายเหตุ                |
| ------------------ | ----- | ----------------------- |
| ราคา / ยอดรวม      | 28–36 | ตัวเลขใหญ่ชัดบนหน้าขาย  |
| `actionM` (tablet) | 14–16 | ปุ่มชำระเงิน, quick key |

### 3.3 Spacing & Radius

| Token      | ค่า (จาก Figma) | ใช้เมื่อ                           |
| ---------- | --------------- | ---------------------------------- |
| `spaceXs`  | 4               | Gap เล็ก                           |
| `spaceSm`  | 8               | Gap ใน button, icon                |
| `spaceMd`  | 16              | Padding มาตรฐาน                    |
| `spaceLg`  | 24              | Gap ระหว่าง section                |
| `spaceXl`  | 32              | Page padding                       |
| `radiusSm` | 8               | Tertiary button                    |
| `radiusMd` | 12              | Primary / Secondary button         |
| `radiusLg` | 16              | Card, color swatch, icon container |

### 3.4 Components (อ้างอิง Figma)

#### Button Primary (`node 6:786`)

- Background: `#0E9384` (`primaryButton` / teal)
- Text: white, `actionM` (12sp)
- Height: 40 (kit) → **48–56 บน tablet POS**
- Padding: horizontal 16, vertical 12
- Border radius: 16 (`AppRadius.lg`)
- Gap icon–text: 8

#### Button Secondary (`node 6:883`)

- Border: 1.5px `#FE9F43` (`brand`)
- Text: `#FE9F43`
- พื้นหลัง: `#FFF6EE` (`selectedSurface`)
- ขนาด/radius เหมือน Primary

#### Button Tertiary (`node 6:968`)

- ไม่มี border / background
- Text: `#FE9F43` (`brand`)
- Border radius: 12

#### Components อื่นใน kit (implement ทีหลัง)

Navigation, Input, Badge, Card, Search, Tag, Dialog — ดูหน้า `❖ Components` ในไฟล์ Figma เดียวกัน

### 3.5 Theme (Flutter — `app_design_system`)

```dart
// โครงสร้างใน `app_design_system` — implement แล้ว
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

| หัวข้อ             | Node       | Link                                                                         |
| ------------------ | ---------- | ---------------------------------------------------------------------------- |
| Color              | `261:8659` | [เปิด](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv?node-id=261-8659) |
| Button             | `248:4131` | [เปิด](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv?node-id=248-4131) |
| Components ทั้งหมด | `6:757`    | [เปิด](https://www.figma.com/design/1G4Fb954IHM5AvTAOF8mgv?node-id=6-757)    |

---

## 4. Features

### 4.1 Core — ขายหน้าร้าน (MVP ต้องมี)

- [x] สแกนขายสินค้า (USB HID) — เฉพาะหน้าขาย; ไม่โฟกัสช่องกรอกก็ค้นหาแล้ว **เพิ่มตะกร้าทันที**; ถ้าโฟกัสช่องกรอกใด ๆ ให้วางรหัสลงช่องนั้น; debounce ค้นหา + pin สินค้าในตะกร้าไว้ในกริดไม่ให้ถูก filter ซ่อนระหว่างสแกน; Ctrl+F โฟกัสช่องค้นหาเมื่อพิมพ์ชื่อ
- [x] สินค้าลัดหน้าขาย (Quick keys) — สินค้า `isQuickKey` แสดง**รวมใน product grid** ด้านบนสุด (เรียงตามลำดับที่ตั้ง); เปิด/ปิดที่ฟอร์มสินค้า; ปุ่มบน toolbar เปิด dialog **จัดเรียง** (ลากเรียง + ลบออก; ลำดับเก็บใน SharedPreferences); แบดจ์ ⚡ บนการ์ดสินค้าลัด
- [x] ตะกร้าสินค้า — เพิ่ม/ลดจำนวน, ลบรายการ (`CartBloc`)
- [x] ชำระเงินเงินสด + คำนวณเงินทอน — เปิดลิ้นชัก RJ11 ของเครื่อง iMin เมื่อรับเงินสด
- [x] ชำระหลายช่องทาง — **เงินสด / โอน / QR PromptPay / บัตร** (หน้าขาย; F12 = เงินสด)
- [x] พิมพ์ใบเสร็จ — เครื่องในตัว iMin ใช้ **`printText` Unicode** (ภาษาไทยผ่านฟอนต์เครื่อง; ESC/POS CP874 บน D4 เพี้ยนเป็นอักษรแปลก); buffer `enter`/`commit`/`exit`; Bluetooth ยังใช้ ESC/POS CP874; **fix 2026-12-09:** แก้ plugin raw no-op บน SDK 1.x + สลับ built-in จาก raw เป็น printText; กระดาษ 80 mm ถ้ายังไม่ได้ตั้งค่า; เนื้อหาจาก `StoreSettings` + `ReceiptLayout` ตามบล็อกที่เว็บออกแบบ รวมพนักงาน ชื่อ/รหัสสมาชิกเมื่อบิลมีสมาชิก รหัสสินค้า หน่วย และ QR กึ่งกลาง
- [x] **Settings hub** — หน้าหลักมี **บัญชี** + **อัปเดตแอป** ตรงๆ; submenu 3 หมวด (**ร้านค้า** / **การขายและการชำระ** / **พิมพ์และเอกสาร**); Bloc ของหมวดย่อยโหลดเมื่อเปิดหน้า
- [x] **ตั้งค่าใบเสร็จ** — ออกแบบได้ที่เว็บ `/app/settings/receipt` เท่านั้น (แท็บ **บิลขาย** / **เติมเงิน** / **โอนเงิน**); แท็บเล็ต Settings › พิมพ์และเอกสาร › **รูปแบบใบเสร็จ** ดูพรีวิวอย่างเดียว โดยเรนเดอร์บรรทัดพิมพ์จริง (จัดตำแหน่ง ขนาดตัวอักษร ตัวหนา บาร์โค้ด QR) ไม่บันทึกและไม่ push `settings/receipt`; แท็บเล็ต live-pull เมื่อเอกสารถูกแก้; แท็บเล็ตพิมพ์ topup→moneyService, โอน/ฝาก/ถอน/จ่ายบิล→transfer
- [x] **ข้อมูลร้าน** — Settings › ร้านค้า › ชื่อ/สาขา/ที่อยู่/เบอร์/เลขผู้เสียภาษี (`StoreSettings`) ใช้บนใบเสร็จและป้าย; ผู้จัดการตั้งวงเงินลดมือได้ในหน้าเดียวกัน (`settings/manual_discount`); แท็บเล็ตใส่ส่วนลดเกินวงเงินไม่ได้ทุกระดับผู้ใช้
- [x] **ป้ายราคา** — Settings › พิมพ์และเอกสาร › โปรไฟล์เลย์เอาต์ PDF A4 + พรีวิวสด (การ์ดป้าย + ตาราง A4); พิมพ์จากหน้า Products (รายการที่แสดง) ผ่าน `printing.sharePdf` ใช้ฟอนต์ Prompt
- [x] **ป้ายชั้นวาง** — ออกแบบได้ที่เว็บ `/app/settings/shelf-labels` เท่านั้น: หลายโปรไฟล์ (สูงสุด 20) มีแบบหลัก 1 แบบ, ขนาดป้าย/ขอบกระดาษ/ช่องไฟเป็น มม., ลากวางและปรับขนาดแต่ละรายการ ตั้งขนาดตัวอักษร จัดชิด ตัวหนา พื้นดำตัวขาว กรอบ ขีดฆ่า ข้อความนำหน้า/ต่อท้าย; ข้อมูล: ชื่อ ราคา หน่วย บาร์โค้ด SKU หมวด ตำแหน่งจัดเก็บหลัก ชื่อร้าน วันที่พิมพ์ ข้อความ เส้น; ราคาสมาชิกจากโปร `group_price` ที่ใช้ได้ ณ เวลาพิมพ์ (ราคาต่ำสุดทุกกลุ่มหรือกลุ่มที่เลือก) และกำหนดให้รายการแสดงเฉพาะเมื่อมี/ไม่มีโปร; เก็บทุกโปรไฟล์ใน `stores/default/settings/shelf_label` (`activeProfileId`, `profiles[]`) แท็บเล็ต live-pull (pull-only, cache SharedPreferences) และดูพรีวิวอย่างเดียวใน Settings; หน้า Products เปิดหน้าต่างเลือกสินค้า (ค้นหา/สแกน) กำหนดจำนวน 1–99 ต่อรายการ (รวมไม่เกิน 400 ดวง) และเลือกโปรไฟล์ แล้วพิมพ์หรือแชร์ PDF A4 ตามขนาดจริง; วาดป้ายด้วย `ShelfLabelPainter` (`packages/products/lib/core/labels/`) ตัวเดียวกับพรีวิวแล้วฝังเป็นรูป ~300 dpi เพื่อให้สระและวรรณยุกต์ไทยถูกต้อง; ถ้าเว็บยังไม่เคยบันทึกจะใช้แบบมาตรฐาน 70×40 มม.
- [x] **พิมพ์ป้ายชั้นวางบนเว็บ** — `/app/shelf-labels/print` (เมนูสินค้าและคลัง) ใช้โปรไฟล์ชุดเดียวกับแท็บเล็ต; เปิดจากเมนู ปุ่ม "พิมพ์ป้าย" ในหน้าสินค้า (พาคำค้นและหมวดหมู่ไปด้วย) ไอคอนพิมพ์รายสินค้า หรือปุ่ม "ไปหน้าพิมพ์" ในหน้าออกแบบ (ถามให้บันทึกก่อนถ้ามีการแก้ไขค้าง); เลือกได้เฉพาะสินค้าที่เปิดใช้งาน ค้นหา/สแกนบาร์โค้ด กรองตามหมวด ตำแหน่งจัดเก็บ เฉพาะที่มีโปร และเฉพาะที่เลือก; จำนวน 1–99 ต่อรายการ รวมไม่เกิน 400 ดวง; พรีวิวทีละแผ่น A4 และคลิกช่องบนแผ่นแรกเพื่อเลือกจุดเริ่มพิมพ์; พิมพ์หรือบันทึก PDF ผ่านหน้าต่างพิมพ์ของเบราว์เซอร์ (ขนาดจริง 100%); ถ้าแบบป้ายมีชื่อร้านที่ไม่ได้กำหนดข้อความไว้ ต้องกรอกชื่อร้านในหน้าพิมพ์; รายการที่เลือก โปรไฟล์ จุดเริ่มพิมพ์ และชื่อร้านจำไว้ใน `localStorage` ของเบราว์เซอร์; ไม่เก็บประวัติการพิมพ์
- [x] จัดการสินค้าพื้นฐาน (ชื่อ, บาร์โค้ด, ราคา, หมวดหมู่, รูปภาพ) — ดู §4.1.1, §4.1.2
- [x] จัดการหมวดหมู่พื้นฐาน (เลือก/สร้างหมวดตอนเพิ่มสินค้า) — ดู §4.2.2
- [x] ตัดสต็อกอัตโนมัติเมื่อขาย (local DB ก่อน — sync ไป Firebase ทีหลัง); **อนุญาตขายแม้สต็อก 0/ติดลบ** (แบดจ์ “หมด” บน UI แต่ไม่บล็อกตะกร้า)
- [x] เก็บข้อมูลทุก transaction ลง local database ก่อนเสมอ (ขายได้แม้ offline)

### 4.1.1 Products — จัดการสินค้า (MVP)

หน้าจัดการสินค้าในแท็บ **Products** — อ่าน/เขียนผ่าน local DB (`app_database` + package `products`)

- [x] รายการสินค้า (stream จาก Drift) + ค้นหาชื่อ / บาร์โค้ด / SKU
- [x] เพิ่ม / แก้ไขสินค้า (ชื่อ, บาร์โค้ด, SKU, หมวด, หน่วย, ราคา, ต้นทุน, สต็อก) — **บันทึกแล้วซิงค์ขึ้น Firebase ทันทีอัตโนมัติ** (รวมรูปภาพ; ถ้าออฟไลน์จะค้างใน outbox ไว้ซิงค์ภายหลัง); **SKU ตอนเพิ่มใหม่** เติมอัตโนมัติตามรูปแบบ `PDyy######` (เลข 6 หลักต่อจากค่าสูงสุดในระบบ; `yy` = ปี พ.ศ. ปัจจุบัน) — แก้ก่อนบันทึกได้
- [x] **รูปภาพสินค้า** — เลือก/ลบรูปในฟอร์ม + sync Storage — ดู §4.1.2
- [x] **ติดตามวันหมดอายุ** (optional ต่อ SKU) — ดู §4.1.3
- [x] ปิดการขายสินค้า (soft delete — `is_active = false`)
- [x] **ลบถาวรจากเว็บ** (`deleteDoc` + ลบรูปใน Storage) — ได้เมื่อ **สต็อก = 0**; แท็บเล็ต pull สินค้าแล้วลบแถว local ที่ไม่มีในคลาวด์ (ยกเว้น `pending`)
- [x] แสดง thumbnail รูปในรายการสินค้า + grid หน้าขาย (fallback placeholder ถ้าไม่มีรูป)
- [x] กรองตามหมวดหมู่บนหน้ารายการ (รวมตัวเลือก **ไม่มีหมวดหมู่**)
- [x] กรองสถานะ **สถานะทั้งหมด / เปิดขาย / ปิดขาย** (dropdown — สอดคล้องเว็บ)
- [x] **UI รายการแบบตาราง** ใกล้เคียงหน้า Products บนเว็บ — คอลัมน์ SKU, ชื่อ+รูป+บาร์โค้ด, หมวด, ราคา, หน่วย, สต็อก, ไอคอนสถานะอ่านอย่างเดียว (เปิดขาย / ปุ่มลัด / VAT / วันหมดอายุ), ปุ่มดู/แก้ไข
- [x] แถบเครื่องมือ: ส่งออก / Template / หมวดหมู่ (ไอคอน) + **เพิ่มสินค้า** (ส้ม) + **นำเข้า Excel** (navy)
- [x] **Export สินค้า** — ดู §4.2.1
- [x] **Import สินค้า** — ดู §4.2.1
- [x] **ดาวน์โหลด Template Excel** — ดู §4.2.3

### 4.1.2 Products — รูปภาพสินค้า (Firebase Storage)

สินค้า 1 รายการมีรูปได้ **สูงสุด 1 รูป** (optional) — ใช้แสดงในรายการสินค้า, ฟอร์มแก้ไข และ grid หน้าขาย

#### ฟีเจอร์

- [x] ฟอร์มสินค้า — เลือกรูปจาก **แกลเลอรี** (`ProductImagePicker`)
- [x] ฟอร์มสินค้า — ถ่ายจาก **กล้อง** (tablet) — ปุ่ม "ถ่ายรูป" (`ImageSource.camera`, กล้องหลัง)
- [x] แสดง preview รูปก่อนบันทึก; ปุ่ม **ลบรูป** (ลบ local + enqueue ลบ Storage ผ่าน outbox)
- [x] รายการสินค้า — thumbnail ขนาดเล็ก (placeholder icon ถ้าไม่มีรูป)
- [x] Grid หน้าขาย — แสดงรูปสินค้า (ไฟล์ local ถ้ามี; ถ้าไม่มีให้โหลดจาก `imageUrl` เมื่อมีเน็ต)
- [x] บีบอัด/resize ก่อนเลือกไฟล์ (`maxWidth: 1024`, `imageQuality: 80` ผ่าน `image_picker`)

#### ที่เก็บข้อมูล

| ชั้น                      | เก็บอะไร                          | หมายเหตุ                                        |
| ------------------------- | --------------------------------- | ----------------------------------------------- |
| **Firebase Storage**      | ไฟล์รูปจริง (binary)              | source of truth สำหรับรูป — ดู path ด้านล่าง    |
| **Local DB** (`products`) | `image_storage_path`, `image_url` | path ใน Storage + download URL (cache metadata) |
| **Local disk**            | thumbnail / ไฟล์ชั่วคราว          | cache สำหรับแสดง offline; ลบได้เมื่อเต็ม        |

#### Path บน Firebase Storage (draft)

```
stores/{storeId}/products/{productId}/image.{ext}
```

- `{storeId}` — รหัสร้าน/สาขา (multi-branch — Phase 3)
- `{productId}` — UUID สินค้า (local = remote id เดียวกัน)
- `{ext}` — `jpg` / `png` / `webp` ตามไฟล์ที่อัปโหลด
- อัปโหลดใหม่ทับไฟล์เดิม (same path) — ไม่สะสมเวอร์ชันเก่าใน MVP

#### ฟิลด์ใน local DB (เพิ่มในตาราง `products`)

| ฟิลด์                | ประเภท             | หมายเหตุ                                      |
| -------------------- | ------------------ | --------------------------------------------- |
| `image_storage_path` | text, nullable     | path ใน Firebase Storage                      |
| `image_url`          | text, nullable     | download URL ล่าสุด (อัปเดตหลังอัปโหลดสำเร็จ) |
| `image_updated_at`   | datetime, nullable | ใช้เปรียบเทียบ sync / cache invalidation      |

#### Flow บันทึกรูป (local-first)

1. ผู้ใช้เลือกรูปในฟอร์ม → บันทึกไฟล์ชั่วคราว + thumbnail ลง **local disk**
2. บันทึกสินค้าลง **local DB** ก่อน (มี `image_storage_path` แต่ `image_url` อาจยัง null)
3. **Enqueue** งานอัปโหลดรูปใน outbox (`app_sync`) — ไม่ block UI — **ทำแล้ว** (`entityType: product_image`)
4. เมื่อมีเน็ต → อัปโหลดไป Firebase Storage → อัปเดต `image_url` ใน local DB + metadata บน Firestore — **ทำแล้ว** (`FirebaseSyncService`)
5. **ซิงค์「รูปสินค้า」** — **push only** (อัปโหลด/ลบจาก outbox) ไม่ pull และไม่ download รูปลงเครื่อง
6. ตอนซิงค์สินค้า (product pull) ดึงแค่ metadata (`image_storage_path`, `image_url`, `image_updated_at`) — **ไม่ดาวน์โหลดไฟล์รูป**; UI ใช้ `imageUrl` เมื่อไม่มีไฟล์ local; ถ้ารูปบนคลาวด์เปลี่ยน/ถูกลบ จะล้างไฟล์ local เดิม; เทียบ `updatedAt` / `imageUpdatedAt` ระดับวินาที เพราะ SQLite ไม่เก็บเศษวินาที และ pull รูปไม่ขยับ `products.updatedAt`
7. ลบรูป → ลบ cache local ทันที + enqueue ลบไฟล์บน Storage

#### กฎและข้อจำกัด

| รายการ                      | ค่า                                                                                 |
| --------------------------- | ----------------------------------------------------------------------------------- |
| รูปแบบที่รองรับ             | JPEG, PNG, WebP                                                                     |
| ขนาดไฟล์สูงสุด (หลังบีบอัด) | 2 MB                                                                                |
| จำนวนรูปต่อสินค้า           | 1                                                                                   |
| Offline                     | แสดงจาก local cache ได้; อัปโหลดรอเมื่อมีเน็ต                                       |
| สิทธิ์ Storage              | บัญชีผู้จัดการ (Email/Password) + rules ใต้ `stores/{storeId}/…`; custom claims ต่อร้าน TBD |

#### Technical (draft)

| รายการ         | แนวทาง                                                                                         |
| -------------- | ---------------------------------------------------------------------------------------------- |
| Package        | `products` (domain + data + presentation)                                                      |
| Storage SDK    | `firebase_storage`                                                                             |
| เลือกรูป       | `image_picker`                                                                                 |
| Cache รูป      | `cached_network_image` + local file path สำหรับ offline                                        |
| Upload         | ผ่าน `app_sync` outbox แยกจาก sync ข้อมูลสินค้า (หรือรวมใน transaction เดียว — ตัดสินใจทีหลัง) |
| Security rules | อ่าน/เขียนเฉพาะ authenticated user ของร้านนั้น                                                 |

#### Import / Export Excel

- รูปภาพ **ไม่ embed** ในไฟล์ Excel (MVP)
- Import Excel ไม่สร้างรูป — ต้องเพิ่มรูปทีละรายการในแอป
- Export Excel อาจมีคอลัมน์ `image_url` (optional, read-only) ใน Phase 2 — ไม่ใช่ MVP

### 4.1.3 Products — วันหมดอายุ (Batch / FEFO)

สินค้าที่เปิด **ติดตามวันหมดอายุ** เก็บสต็อกเป็น **ล็อต** (`product_batches`) — แต่ละล็อตมี `quantity` + `expiry_date`

#### Product master (`products`)

| ฟิลด์                     | ประเภท | หมายเหตุ                                        |
| ------------------------- | ------ | ----------------------------------------------- |
| `tracks_expiry`           | bool   | เปิดติดตามอายุ (default false)                  |
| `expiry_alert_days`       | int?   | แจ้งเตือนล่วงหน้า (default 7 เมื่อเปิด)         |
| `default_shelf_life_days` | int?   | อายุเก็บมาตรฐาน — ใช้สร้างล็อตเปิดเมื่อ migrate |

#### ล็อต (`product_batches`)

| ฟิลด์                                                               | หมายเหตุ                                  |
| ------------------------------------------------------------------- | ----------------------------------------- |
| `product_id`, `quantity`, `expiry_date`, `received_at`, `lot_code?` | สต็อกจริงต่อล็อต                          |
| `products.stock`                                                    | cache = ผลรวมล็อต (เมื่อ `tracks_expiry`) |

#### Flow

- [x] ฟอร์มสินค้า — toggle ติดตามอายุ + วันแจ้งเตือน + อายุเก็บมาตรฐาน; สต็อก read-only → จัดการผ่านคลัง
- [x] คลังสินค้า — รับเข้า/ปรับ+/นับ+ ระบุวันหมดอายุ; แสดงวันหมดเร็วสุด + badge ใกล้หมดอายุ
- [x] ขาย — หักสต็อกแบบ **FEFO** (ข้ามล็อตหมดอายุ); เตือน SnackBar เมื่อใกล้หมด/หมดอายุ
- [x] ยกเลิกบิล — คืนจำนวนเข้าล็อตเดิม (จาก `stock_movements.batch_id`)
- [x] Sync Firestore — `stores/{storeId}/product_batches/{batchId}` + ฟิลด์ expiry บน product doc
- [x] Excel — คอลัมน์ `tracks_expiry`, `expiry_alert_days`, `default_shelf_life_days`

#### ข้อจำกัด MVP

- ไม่ import ล็อตจาก Excel — ระบุวันหมดอายุตอนรับเข้าในแอป
- ไม่บล็อกขายของหมดอายุ — แจ้งเตือนอย่างเดียว (ล็อตหมดอายุไม่ถูกหัก FEFO)

### 4.1.4 ตำแหน่งจัดเก็บ (Storage Location — Level B+C)

Master ตำแหน่ง + สต็อกแยกตามตำแหน่ง (WMS-lite) — สินค้าหนึ่ง SKU อยู่ได้หลายตำแหน่งพร้อมกัน

#### Master (`storage_locations`)

| ฟิลด์                                                       | หมายเหตุ                                    |
| ----------------------------------------------------------- | ------------------------------------------- |
| `code` (unique), `name`, `zone?`, `sort_order`, `is_active` | CRUD ในหน้า **คลังสินค้า → ตำแหน่งจัดเก็บ** |

#### สต็อกต่อตำแหน่ง (`product_stock_by_location`)

| ฟิลด์                                   | หมายเหตุ                                 |
| --------------------------------------- | ---------------------------------------- |
| `product_id`, `location_id`, `quantity` | สินค้าที่ไม่ติดตามอายุ — source of truth |
| `products.stock`                        | cache = ผลรวมทุกตำแหน่ง                  |

#### Product master

| ฟิลด์                 | หมายเหตุ                                                              |
| --------------------- | --------------------------------------------------------------------- |
| `primary_location_id` | ตำแหน่งหลัก — default รับเข้า/ขาย/แสดงผล (dual-write กับ assignments) |

#### ผูกตำแหน่งที่อนุญาต (`product_location_assignments`)

| ฟิลด์                       | หมายเหตุ                                                                                                                    |
| --------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `product_id`, `location_id` | Master — SKU หนึ่งรายการผูกได้หลายตำแหน่ง (แม้สต็อก = 0)                                                                    |
| Soft                        | ไม่บล็อกรับเข้า/ขายนอก list — เป็นคำแนะนำ                                                                                   |
| Primary                     | ถ้ามี allowed อย่างน้อย 1 → ต้องมี primary และอยู่ใน list                                                                   |
| ว่างได้                     | ไม่บังคับ assignment; fallback เดิม (MAIN / sort_order)                                                                     |
| UI                          | ฟอร์มสินค้า — multi-select chips + dropdown ตำแหน่งหลัก; **หน้าตำแหน่ง** — `/inventory/locations/:id/products` ดู/เพิ่ม/ถอด |
| สิทธิ์ (มุมตำแหน่ง)         | ทุกคนดูได้; เพิ่ม/ถอดเฉพาะผู้จัดการ                                                                                         |
| ถอดตำแหน่งที่เป็น primary   | `primary_location_id = null` เสมอ                                                                                           |
| เพิ่ม SKU ที่ไม่มี primary  | ตั้งตำแหน่งนี้เป็น primary อัตโนมัติ                                                                                        |
| Sync                        | Firestore `product_location_assignments` + outbox                                                                           |
| Migrate v6                  | seed จาก `primary_location_id` เดิม                                                                                         |

- [x] ตาราง assignments + migrate seed จาก primary
- [x] ฟอร์มสินค้า — เลือกหลายตำแหน่ง + primary (ถอด primary ต้องเลือกตัวแทนก่อน)
- [x] บันทึก dual-write assignments + `primary_location_id`
- [x] Sync push/pull assignments (รวม delete)
- [x] หน้าจัดการสินค้าในตำแหน่ง (ดู + สแกนเพิ่ม + ถอด) — manager แก้ได้
- [ ] Excel import/export assignments — นอกขอบเขตรอบนี้

#### ร่วมกับล็อตอายุ

| ฟิลด์                         | หมายเหตุ                   |
| ----------------------------- | -------------------------- |
| `product_batches.location_id` | ล็อตผูกตำแหน่งเมื่อรับเข้า |

#### Flow

- [x] CRUD ตำแหน่งจัดเก็บ (manager) — ลบได้เมื่อไม่มีสต็อกในตำแหน่ง
- [x] ฟอร์มสินค้า — เลือกตำแหน่งหลัก
- [x] คลัง — รับเข้า/ปรับ/นับ ระบุตำแหน่ง (dropdown)
- [x] ขาย — หักจากตำแหน่งหลักก่อน แล้วตาม `sort_order` (สินค้าไม่ติดอายุ); FEFO สำหรับสินค้าติดอายุ
- [x] ยกเลิกบิล — คืนสต็อกเข้าตำแหน่งเดิม (จาก `stock_movements.location_id`)
- [x] Migrate v5 — สร้างตำแหน่ง `MAIN` / คลังหลัก + ย้ายสต็อกเดิม
- [x] Sync Firestore — `storage_locations`, `product_stock_by_location`, `primaryLocationId`, `locationId` บน batch
- [x] Pull สต็อกตามตำแหน่งและ assignment — ถ้าคลาวด์มีหลาย doc คู่ `productId`+`locationId` เดียวกัน เก็บแถวที่ `updatedAt` ใหม่สุด แล้วลบ doc ซ้ำ เพื่อไม่ให้ unique index ทำให้ซิงค์สินค้าล้ม

#### ข้อจำกัด MVP

- ไม่ import สต็อกต่อตำแหน่งจาก Excel
- นับสต็อก = นับต่อตำแหน่ง (ไม่ใช่ยอดรวมทั้ง SKU ในครั้งเดียว)

#### Hub UI (`/inventory`)

- [x] หน้าแรกคลังสินค้า — **การ์ด 4 ใบ** (สินค้า | ตำแหน่ง | นับสต็อก | แจ้งเตือน) — ทุก role เห็นครบ
- [x] `/inventory/products` — รายการ SKU + dialog รับเข้า/ปรับ/นับ (เดิม)
- [x] `/inventory/locations` — CRUD ตำแหน่ง + พิมพ์ป้าย QR
- [x] `/inventory/count` — เลือกตำแหน่งหรือสแกน QR เปิด session นับ
- [x] `/inventory/alerts` — แท็บใกล้หมด (stock ≤ 5) และหมดอายุ/ใกล้หมดอายุ ตาม `expiry_alert_days`

#### ป้าย QR ตำแหน่ง (PDF)

| รายการ  | รายละเอียด                                             |
| ------- | ------------------------------------------------------ |
| Payload | `POSLOC:{locationId}` — แยกจากบาร์โค้ดสินค้า           |
| รูปแบบ  | PDF A4 grid 2×2 — QR + รหัส + ชื่อ + โซน               |
| พิมพ์   | Share/print ผ่านระบบ (`printing`) — ไม่ใช่ BT thermal  |
| จุดเข้า | ปุ่ม "พิมพ์ป้าย" ต่อแถว + "พิมพ์ทั้งหมด" ในหน้าตำแหน่ง |

#### นับสต็อกตามตำแหน่ง (Cycle count)

| รายการ     | รายละเอียด                                                                 |
| ---------- | -------------------------------------------------------------------------- |
| Flow       | สแกน QR ตำแหน่ง (`POSLOC:`) หรือเลือกจากรายการ → session นับ               |
| สแกนสินค้า | Handheld HID — **+1 ต่อการสแกน** + แก้จำนวนด้วยมือ                         |
| เริ่มนับ   | `countedQty = 0` — นับจากศูนย์                                             |
| ยืนยัน     | ปรับเฉพาะ SKU ที่ `countedQty ≠ expectedQty` → `adjustStock(count)` + note |
| Layout     | Split view (tablet ≥600dp) + stack (มือถือ)                                |

#### ข้อจำกัด MVP (นับตามตำแหน่ง)

- ไม่บันทึก draft session ค้าง
- ไม่เพิ่ม SKU ที่ไม่อยู่ใน expected list จากการสแกน
- ไม่พิมพ์ป้ายผ่าน Bluetooth thermal

### 4.2 Phase 2

- [x] ยกเลิกบิล / คืนสินค้า (ต้องมีสิทธิ์ผู้จัดการ) — `VoidSaleUseCase` + บิลล่าสุดใน Settings › การขายและการชำระ; **คืนสต็อก** เข้าตำแหน่ง/ล็อตเดิม, **ย้อนแต้ม** จาก snapshot บนบิล, **คืนคูปองที่ใช้ในบิล** (ลด `usedCount` / คืนสถานะรหัสไม่ซ้ำ + redemption `restore`), **ยกเลิกคูปองท้ายใบเสร็จ** ที่ยังไม่ถูกใช้ (`status: void` จาก `sales.receiptCouponCode`); หลังคืน **push Firebase ทันที** (`sale`/`sale_void`/สต็อก/แต้ม/คูปอง); ตอน push `sale_void` **ลบ JV** `sale_{id}`; **เว็บ** `/app/sales` ผู้จัดการกดยกเลิกบิล → `status=voided` + ลบ JV; แท็บเล็ตฟังบิล `voided` ทันทีแล้วคืนของในเครื่องและ push ต่อ (ถ้าออฟไลน์ ค้าง outbox จนมีเน็ต)
- [x] Login เข้าแอป — อีเมล/รหัสผ่านพนักงาน (`cashier` หรือ `manager` จาก Firebase `users/{uid}`) ครั้งแรก แล้วตั้ง PIN 4 หลักบนเครื่อง; เปิดแอปครั้งถัดไปกรอกแค่ PIN (`authentication`); session ใช้ `displayName` + `role` จากโปรไฟล์คลาวด์ — **เลิก** seed user จำลองใน Drift (`staff-manager-default` / `staff-cashier-default`) และ PIN พนักงาน `1234` / `0000`
- [x] **Remember me (จดจำอีเมล)** — checkbox บนหน้า login; เก็บอีเมลใน SharedPreferences เมื่อล็อกอินสำเร็จ (ไม่เก็บรหัสผ่าน); เปิดหน้า login ครั้งถัดไปเติมอีเมลอัตโนมัติ
- [x] Role-based access (แคชเชียร์ vs ผู้จัดการ) — `StaffPermissions`; ซ่อน Inventory / Excel / หมวดหมู่ CRUD สำหรับแคชเชียร์; แท็บเล็ต login ได้ทั้ง cashier และ manager (เว็บยังรับเฉพาะ manager)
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

- [x] Export รายการสินค้าทั้งหมด (หรือตาม filter หมวดหมู่ / สถานะ active) เป็นไฟล์ **`.xlsx`**
- [x] รองรับเลือกคอลัมน์ที่ต้องการ export (dialog ก่อนส่งออก — `ProductExportColumn`)
- [x] รูปแบบ export:
  - **ข้อมูลสินค้า** — ตามโครงสร้าง §4.2.3 (default)
  - **Template ว่าง** — header + แถวตัวอย่าง 1 แถว (ดู §4.2.3)
- [x] แชร์ / บันทึกไฟล์ผ่าน system share sheet (tablet) — `share_plus`
- [x] ชื่อไฟล์มี timestamp เช่น `products_…xlsx` / `products_template_…xlsx`
- [x] Export จากหน้า Products — ปุ่ม **ส่งออก Excel** และ **Template**

#### Import สินค้า

- [x] เลือกไฟล์ `.xlsx` / `.xls` / `.csv` จากเครื่อง (file picker)
  - CSV: UTF-8 (รองรับ BOM), คั่นด้วย `,` / `;` / tab; header แถวแรกเหมือน Excel
- [x] อ่านและ validate ก่อน import — แสดง **preview** + รายการ error ต่อแถว (ไม่ import จนกว่าจะ confirm)
- [x] โหมด import:
  - **เพิ่มใหม่** — สินค้าที่ไม่มีในระบบ (`addOnly`)
  - **อัปเดต** — match ด้วย `barcode` หรือ `sku` แล้วอัปเดตฟิลด์ที่ระบุ (`updateOnly`)
  - **เพิ่ม + อัปเดต** (upsert) — **default**
- [x] หมวดหมู่ในไฟล์: สร้างหมวดใหม่อัตโนมัติถ้ายังไม่มี (match ชื่อหมวด — case-insensitive)
- [x] บันทึกลง **local DB ก่อน** — batch ใน repository; UI แสดง loading ระหว่างนำเข้า
- [x] หลัง import สำเร็จ enqueue sync ไป Firebase (outbox ต่อสินค้า/หมวด)
- [x] Import จากหน้า Products — ปุ่ม **นำเข้า Excel**

#### Validation & UX (Import)

- [x] แถวซ้ำ `barcode` / `sku` ในไฟล์เดียวกัน → แจ้ง error
- [x] `barcode` / `sku` ซ้ำกับข้อมูลในระบบ (โหมดเพิ่มใหม่) → แจ้ง error
- [x] ราคา / ต้นทุน / สต็อก ต้องเป็นตัวเลข ≥ 0
- [x] `is_active` รับ `true`/`false`, `1`/`0`, `ใช่`/`ไม่` (map อัตโนมัติ)
- [x] แสดงสรุปหลัง import: **เพิ่ม X**, **อัปเดต Y**, **ข้าม Z**, **ล้มเหลว W**
- [x] แถวที่ล้มเหลว export เป็นไฟล์ `.xlsx` อัตโนมัติ (แชร์หลัง import — `import_errors_*.xlsx`)

#### Technical (draft)

| รายการ       | แนวทาง                                                    |
| ------------ | --------------------------------------------------------- |
| Package      | `products`                                                |
| Library      | **`excel`** (+ CSV ใน `product_excel_codec`)              |
| ไฟล์ชั่วคราว | app documents dir — ลบหลัง import/export เสร็จ            |
| ขนาดไฟล์     | แจ้งเตือนถ้าเกิน limit (เช่น 5 MB / 10,000 แถว)           |
| Background   | ใช้ `compute` / isolate สำหรับ parse ไฟล์ใหญ่ (ถ้าจำเป็น) |

### 4.2.2 Categories — จัดการหมวดหมู่

หมวดหมู่ใช้ร่วมกับสินค้าและหน้าขาย (filter / quick key ตามหมวด — ทีหลัง)

**สิทธิ์:** ผู้จัดการเท่านั้น (Phase 2 — role-based); MVP อนุญาตทุกคนที่เข้าหน้า Products

#### ฟีเจอร์

- [x] หน้ารายการหมวดหมู่ — ชื่อ, จำนวนสินค้าในหมวด (`CategoriesPage`)
- [x] เพิ่มหมวดหมู่ (ชื่อไม่ซ้ำ — trim + case-insensitive)
- [x] แก้ไขชื่อหมวดหมู่
- [x] ลบหมวดหมู่ — ได้เฉพาะเมื่อ **ไม่มีสินค้าผูกอยู่**
- [x] ค้นหาหมวดหมู่
- [x] เรียงลำดับหมวด (manual sort — ฟิลด์ `sort_order` ใน DB + ปุ่ม ↑↓ บน `CategoriesPage`; sync Firestore)
- [x] เลือกหมวดจาก **dropdown** ในฟอร์มสินค้า

#### ข้อมูล (local DB — ตาราง `categories`)

| ฟิลด์        | ประเภท   | หมายเหตุ                    |
| ------------ | -------- | --------------------------- |
| `id`         | UUID     | primary key                 |
| `name`       | text     | unique (case-insensitive)   |
| `sort_order` | int      | optional — สำหรับเรียงบน UI |
| `created_at` | datetime |                             |
| `updated_at` | datetime |                             |

#### UX

- [x] เข้าจากหน้า Products — ปุ่ม **จัดการหมวดหมู่**
- [x] ยืนยันก่อนลบ (`CommonDialog.showConfirm`)
- [x] แสดงจำนวนสินค้าในหมวดก่อนลบ

#### Technical (draft)

| รายการ  | แนวทาง                                                 |
| ------- | ------------------------------------------------------ |
| Package | `products` (vertical slice เดียวกับสินค้า)             |
| DAO     | `CategoryDao` ใน `app_database` (มีแล้ว)               |
| Domain  | `CategoryEntity`, `CategoryRepository`, use cases CRUD |

### 4.2.3 Products — โครงสร้างไฟล์ Excel

ไฟล์ Excel สำหรับ **import**, **export** และ **template** ใช้โครงสร้างเดียวกัน

#### Sheet

| รายการ     | ค่า                                         |
| ---------- | ------------------------------------------- |
| ชื่อ sheet | `products` (หรือ `สินค้า`)                  |
| แถวที่ 1   | Header (ชื่อคอลัมน์)                        |
| แถวที่ 2+  | ข้อมูลสินค้า (template มีแถวตัวอย่าง 1 แถว) |

#### คอลัมน์ (ลำดับมาตรฐาน)

| #   | คอลัมน์ (EN) | Header ไทย (รองรับ)   | บังคับ | ประเภท  | ตัวอย่าง        | หมายเหตุ                   |
| --- | ------------ | --------------------- | ------ | ------- | --------------- | -------------------------- |
| A   | `barcode`    | `บาร์โค้ด`            | ใช่\*  | text    | `8850999123456` | \*บังคับถ้าไม่มี `sku`     |
| B   | `sku`        | `รหัสสินค้า` / `SKU`  | ใช่\*  | text    | `SKU-001`       | \*บังคับถ้าไม่มี `barcode` |
| C   | `name`       | `ชื่อสินค้า` / `ชื่อ` | ใช่    | text    | `น้ำดื่ม 600ml` |                            |
| D   | `category`   | `หมวดหมู่` / `หมวด`   | ไม่    | text    | `เครื่องดื่ม`   | สร้างหมวดใหม่ถ้ายังไม่มี   |
| E   | `unit`       | `หน่วย`               | ไม่    | text    | `ขวด`           | default `ชิ้น`             |
| F   | `price`      | `ราคาขาย` / `ราคา`    | ใช่    | number  | `15.00`         | ≥ 0                        |
| G   | `cost`       | `ต้นทุน`              | ไม่    | number  | `10.50`         | ≥ 0                        |
| H   | `stock`      | `สต็อก` / `คงเหลือ`   | ไม่    | integer | `100`           | ≥ 0; upsert อัปเดตยอด      |
| I   | `is_active`  | `เปิดขาย` / `ใช้งาน`  | ไม่    | boolean | `true`          | default `true`             |

> **รูปภาพ:** ไม่มีคอลัมน์รูปใน Excel (MVP) — จัดการรูปในแอปเท่านั้น; ดู §4.1.2. คอลัมน์ `image_url` (read-only) อาจเพิ่มใน Phase 2 สำหรับ export เท่านั้น

#### Header mapping (อัตโนมัติ)

ระบบ map header จากชื่อคอลัมน์ — ไม่สนลำดับคอลัมน์ (อ่านจากแถวแรก):

| ฟิลด์       | รับชื่อ header (case-insensitive)            |
| ----------- | -------------------------------------------- |
| `barcode`   | `barcode`, `บาร์โค้ด`, `bar code`            |
| `sku`       | `sku`, `รหัสสินค้า`, `รหัส`                  |
| `name`      | `name`, `ชื่อ`, `ชื่อสินค้า`, `product name` |
| `category`  | `category`, `หมวด`, `หมวดหมู่`               |
| `unit`      | `unit`, `หน่วย`                              |
| `price`     | `price`, `ราคา`, `ราคาขาย`                   |
| `cost`      | `cost`, `ต้นทุน`                             |
| `stock`     | `stock`, `สต็อก`, `คงเหลือ`                  |
| `is_active` | `is_active`, `active`, `เปิดขาย`, `ใช้งาน`   |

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

- [x] มี **template Excel ว่าง** ให้ดาวน์โหลดจากหน้า Products (ปุ่ม **Template**)
- [x] รองรับ header ภาษาไทยและอังกฤษ (map คอลัมน์อัตโนมัติตามตารางด้านบน)

### 4.3 Phase 3

- [x] ชำระเงินหลายช่องทาง — โอน, QR PromptPay, บัตร (บิลเก็บ `payment_method`; QR ใช้ PromptPay ID จากหน้าตั้งค่า; โอน/บัตร/QR = ยืนยันรับเงินแล้ว ไม่คิดทอน)
- [x] โปรโมชัน & ส่วนลด รอบแรก — กลุ่มสมาชิก `farmer`/`villager`/`student`/`general`; เว็บ `/app/promotions` ตั้ง `group_price` (สมาชิกกลุ่มตรง + สินค้าหรือหมวด) และ `bill_threshold` (ทุกบิล); แท็บเล็ตคิดโปรอัตโนมัติหลังเลือกสมาชิก ลำดับ ราคาปกติ → โปรกลุ่มที่ดีสุดต่อรายการ → โปรครบบิลที่ดีสุด → คูปอง → ลดมือ → แต้ม; บิลเก็บ snapshot `customerGroup` / `promoDiscount` / `appliedPromotions`; **ซื้อ A แถม B (`buy_a_get_b`)** — แผน [`buy-a-get-b-promotion-plan.md`](../../webs/pos_web/docs/buy-a-get-b-promotion-plan.md) (สมาชิกเท่านั้น แจ้งของแถมในตะกร้า BOGO ตั้งค่าเว็บเท่านั้น) ยังไม่ implement; ลดใกล้หมดอายุ ยังไม่ทำ
- [x] แคชเชียร์ลดมือ — ลดรายชิ้นหรือท้ายบิล (บาทหรือ %) พร้อมเหตุผล; ลำดับ ราคาปกติ → โปร → คูปอง → ลดมือรายชิ้น → ลดท้ายบิล → ใช้แต้ม; วงเงินจาก `stores/default/settings/manual_discount` (ค่าเริ่มต้น รายชิ้น ฿20 / ท้ายบิล ฿50 / รวมต่อบิล ฿50); **ห้ามใส่ส่วนลดเกินวงเงินทุกระดับ** ทั้งแคชเชียร์และผู้จัดการ — ไม่มีทางอนุมัติข้ามเพดาน; คูปองไม่นับในวงเงินลดมือ; บิลเก็บ `manualDiscount` + เหตุผล; เว็บ `/app/settings/manual-discount` และแท็บเล็ต Settings › ร้านค้า
- [x] คูปองส่วนลด — เว็บ `/app/coupons` สร้างแคมเปญ (`shared` รหัสร่วมพิมพ์เองหรือสร้างอัตโนมัติ / `unique` แคมเปญ 1 แถว ออกคูปองย่อยรหัสไม่ซ้ำตอนพิมพ์) ตั้งผู้ใช้ ขอบเขต บาทหรือ % ยอดขั้นต่ำหลังโปร ช่วงวัน โควตา; พิมพ์ PDF Code 128 `POSCP:{code}`; เครื่องพิมพ์ใบเสร็จส่ง Code 128 พร้อม `{B` เพื่อไม่ให้ตัวอักษรหน้าของ `POSCP:` หาย; สแกนรับทั้ง `POSCP:` และคำนำหน้าที่ถูกตัด เช่น `SCP:`; แท็บเล็ตใช้ได้เฉพาะสมาชิก พิมพ์หรือสแกนรหัส หนึ่งบิลหนึ่งคูปอง; คิดหลังโปร ก่อนลดมือและแต้ม; พิมพ์คูปองออกเครื่องพิมพ์ใบเสร็จรายใบ ใบที่ยังไม่ใช้พิมพ์ซ้ำได้เนื้อหาเดิม และตัดกระดาษหลังแต่ละใบ แล้วรอเครื่องพิมพ์ในตัวพร้อมก่อนใบถัดไป (unique ออกคูปองย่อยตอนพิมพ์เมื่อออนไลน์); ยกเลิกบิลคืนสิทธิ์; Drift schema 19; ซื้อ X แถม Y / หลายคูปองต่อบิล / ขายบนเว็บ ยังไม่ทำ
- [x] คูปองท้ายใบเสร็จ — เว็บ `/app/settings/receipt-coupon` เขียน `stores/default/settings/receipt_coupon` (`enabled`, `campaignId` เฉพาะแคมเปญ `unique`, `minSpend` บาท, `audience` `members`/`all`, `headerText`); แท็บเล็ต live-pull หลังล็อกอิน (pull-only, cache ตาราง `ReceiptCouponSettings` Drift schema 21); หลังชำระเงิน ถ้ายอดสุทธิ ≥ ขั้นต่ำ ออกคูปองย่อยรหัสไม่ซ้ำ 1 ใบ ผูก `sales.receiptCouponCode` (Drift schema 22) แล้วพิมพ์แยกใบตัดกระดาษ (`PrintReceiptCouponUseCase`); ต้องออนไลน์ตอนออกโค้ด — ออฟไลน์หรือพิมพ์ไม่สำเร็จจะข้าม/ยกเลิกรหัสที่ออกแล้วและแจ้งแคชเชียร์ (SnackBar) ไม่พิมพ์ย้อนหลัง; ยกเลิกบิลยกเลิกรหัสนี้ถ้ายังไม่ถูกใช้
- [x] Receipt Profiles + ตัวออกแบบใบเสร็จแบบ Drag & Drop — เว็บ `/app/settings/receipt` จัดการโปรไฟล์ใน `stores/default/receipt_profiles/{id}` (สร้างโปรไฟล์ใหม่จะรีเซ็ตค่าเริ่มต้นใบเสร็จทุกประเภท, เปลี่ยนชื่อ, ลบ, กดเปิดใช้งานจะ mirror ลง `stores/default/settings/receipt` พร้อม `activeProfileId`/`activeProfileName` และ `blocks` ครบทั้ง 3 ประเภท `sale`/`moneyService`/`transfer`); ใช้ Drag & Drop แยกบล็อก 3 คอลัมน์ (`@dnd-kit`) ทั้ง 3 แท็บ; บล็อกข้อมูลบิลเปิด/ปิดชื่อและรหัสสมาชิกได้ (ค่าเริ่มต้นแสดง; บิลที่ไม่มีสมาชิกไม่พิมพ์บรรทัดว่าง); แท็บเล็ต live-pull อย่างเดียว (อ่านอย่างเดียวไม่ push กลับ) และพิมพ์ตามลำดับบล็อกผ่าน `ReceiptBlockRenderer` / `MoneyServiceSlipFormatter.renderLines` (iMin + ESC/POS Bluetooth)
- [x] สมาชิก / สะสมแต้ม — เว็บ `/app/customers` (CRUD + รหัส `CU######`) + ตั้งค่า `stores/default/settings/loyalty` + พิมพ์บัตร PDF (`POSCU:`); สินค้าแต่ละชิ้นมี `earnsPoints` (ค่าเริ่มต้นร่วม; ปิดได้ เช่น แอลกอฮอล์) บนเว็บและแท็บเล็ต; แท็บเล็ตคิดแต้มจากส่วนของบิลที่ร่วมสะสมหลังเกลี่ยส่วนลดทั้งบิล, redeem ยังใช้ได้ทั้งบิล; แท็บเล็ตเลือก/สร้างเร็ว/`สแกนบัตร` ตอนขาย, จัดการสมาชิกบนหน้า Members, กดใช้แต้มจากไอคอนข้างคูปองในตะกร้าก่อนชำระ (ปุ่มชำระเงินไม่ถามเรื่องแต้ม; ส่วนลดแต้มแสดงในสรุปยอด; แก้ตะกร้าแล้วแต้มถูกจำกัดตามยอดใหม่; เปลี่ยนหรือล้างสมาชิกล้างแต้มที่เลือก), earn ตาม settings; ตะกร้าแสดง "แต้มที่จะได้จากบิลนี้" ใต้ยอดสุทธิเมื่อเลือกสมาชิก มีสินค้า และเปิดการสะสมแต้ม คำนวณด้วยสูตรเดียวกับตอนชำระเงิน (`calculateBillEarnedPoints`) และอัปเดตทันทีเมื่อแก้ตะกร้า ส่วนลด หรือแต้มที่ใช้; sync pull/push `customer` / `customer_points` / `loyalty_settings` (**บันทึกตั้งค่าแต้มบนแท็บเล็ต → push Firebase ทันที**; เว็บแก้แล้วแท็บเล็ตดึงทันที); **ข้อมูลสมาชิก live sync** หลัง staff login — ฟัง `stores/default/customers` แล้วเขียน Drift ทันที (ข้ามถ้า local ยัง `pending`); หน้าเลือกสมาชิก สมาชิกในตะกร้า และหน้า Members รีเฟรชตาม; **ยกเลิกบิลย้อนแต้ม** จาก `pointsEarned`/`pointsRedeemed` บนบิล (`Δ = redeemed − earned`) + outbox `customer_points` (reason `sale_void`); **ประวัติแต้ม** ที่ `stores/default/customer_point_ledger/{id}` (แท็บเล็ตเขียนตอน push `customer_points`, เว็บเขียนตอนปรับแต้ม/แต้มเริ่มต้น) แสดงในแดชบอร์ดสมาชิก
- [x] บัตรสะสมซักผ้า — สมาชิกเท่านั้น แยกบัตรตาม `productId` ซักจ่ายเงิน 1 หน่วยได้ 1 ตรา ครบจำนวนครั้งที่ตั้งไว้ได้สินค้าหรือบริการที่กำหนด ใช้ได้บิลถัดไป; ผู้จัดการสร้าง แก้ไข และลบบัตรที่ `/app/settings/stamp-cards` (เลือกสินค้าที่สะสม, จำนวนครั้ง, สินค้าหรือบริการของรางวัล จำนวนของรางวัล และสีบัตร `color` 6 สี `purple`/`blue`/`teal`/`green`/`orange`/`pink` ค่าเริ่มต้น `purple` พร้อมตัวอย่างบัตร); บัตรแสดงแบบพาสเทลตามสีที่เลือกบนเว็บ หน้าเช็กบัตร และหน้า Members ของแท็บเล็ต (cache ใน Drift schema 26 และดึงสีใหม่ทุกครั้งที่เปิดแดชบอร์ดสมาชิก; deploy functions `setLaundryServices`/`updateLaundryCard`/`lookupLaundryCards` ที่รองรับสีแล้ว); สะสมต่อได้แม้ยังไม่ใช้สิทธิ์ ช่องตราบนบัตรแสดงรอบปัจจุบันเสมอ และสิทธิ์ที่ยังไม่ใช้แสดงในแถบ "มีสิทธิ์พร้อมใช้ N ครั้ง" เหนือช่องตรา; ตะกร้าขายแสดงเฉพาะปุ่มใช้สิทธิ์ตามสีบัตรของบัตรที่มีสิทธิ์ (`packages/sales/lib/presentation/widgets/cart_reward_buttons.dart`) ใช้ครบแล้วปุ่มกดซ้ำไม่ได้; ใช้สิทธิ์ได้โดยไม่เช็กสต็อกของรางวัล ตอนชำระเงินตัดสต็อกติดลบได้เหมือนขายปกติ; เปลี่ยนหรือล้างสมาชิกจะเอาของรางวัลออกจากตะกร้า; live sync หรือเลือกสมาชิกคนเดิมซ้ำจะคงของรางวัลไว้ และลดจำนวนตามสิทธิ์ที่บัตรยังเหลือ; ลบแล้วบัตรหายจากหน้าขายและหน้าเช็กบัตร; ยอดอยู่ที่ `laundry/default` นอก `stores/**` เขียนผ่าน Cloud Functions; แท็บเล็ตสะสมออฟไลน์แล้วลงผลเมื่อซิงค์บิล แลกได้ออนไลน์เท่านั้น; หน้าสาธารณะ `/stamp-card` ค้นเบอร์หรือ `CU######` แสดงชื่อปิดบางส่วน (`/laundry-card` ส่งต่อไปหน้านี้); Drift schema 24; รายละเอียด [`laundry-stamp-card-plan.md`](../../webs/pos_web/docs/laundry-stamp-card-plan.md); functions/rules ขึ้นแล้ว — Firestore อยู่ `asia-southeast3` จึงลงตราด้วย callable `reconcileLaundrySale` หลังซิงค์/ยกเลิกบิล และงาน `sweepLaundrySales` ทุก 1 นาที
- [x] Pull โปรโมชันจาก Firebase (`stores/default/promotions` — แท็บเล็ตดึงอย่างเดียว) คู่กับสินค้า/สมาชิก; สินค้า/ราคายัง pull ตามรอบซิงค์เดิม
- [x] Pull คูปองจาก Firebase (`coupon_campaigns` / `coupons` / `coupon_redemptions`) คู่โปรโมชัน; แท็บเล็ต push การใช้/คืนคูปองกับบิล; การ์ด **คูปอง** บน `/sync` ซิงค์เฉพาะชนิดนี้; **live pull** หลัง staff login
- [x] แจ้งเตือนสินค้าใกล้หมด / หมดอายุ — หน้า `/inventory/alerts` (แท็บใกล้หมด + หมดอายุ); หน้าขายยังมี dialog/SnackBar เดิม
- [ ] Multi-branch (หลายสาขา)

### 4.4 มินิมาร์ทเฉพาะ (Optional)

- [ ] สินค้าชั่งน้ำหนัก (ผัก/ผลไม้ ราคาต่อ กก.)
- [x] บริการเติมเงิน / จ่ายบิล — แท็บเล็ต `packages/money_services`: แท็บ **สร้างใบ** / **ประวัติ** (เลือกวันได้ ไม่จำกัดแค่วันนี้ + พิมพ์ซ้ำ); ประเภท `topup` / `transfer` / `deposit` / `withdraw` / `billpay`; อ่านค่าบริการจาก Drift (**เปิดฟอร์มแล้ว pull `settings/money_services` จาก Firebase** และฟังเอกสารนี้ต่อเนื่อง — เว็บเป็น source of truth สำหรับ enabled/ค่าธรรมเนียม); ยืนยัน → บันทึก local + outbox `money_service_order` + พิมพ์สลิปสั้น + push `money_service_orders` / `counters/money_service_orders` (เลขที่ `MS######`); ชำระเงินสด (principal + fee); **ลดค่าบริการ** กรอกบาทได้ (clamp ไม่เกินค่าบริการตามตาราง → เก็บ `feeDiscountSatang` + `feeSatang` สุทธิ); **โอน** เลือกธนาคารจาก Dialog (โลโก้+ชื่อ) + กรอก `bankAccountNumber` (พิมพ์บนสลิป); **ไม่เชื่อม API ค่าย/ธนาคาร** (พนักงานไปทำในแอปหลังพิมพ์)
- [x] **ค่าบริการเริ่มต้นตามป้ายร้าน** — เติมเงินขั้นบันได 20–50→3 / 51–200→5 / 201–500→10 บาท; ฝาก-ถอน-โอน 1–1k→15 / … / 5k–10k→50 บาท และ**เกิน 10,000 บาท คิดหมื่นละ 50** (`perPrincipalSatang`); จ่ายบิลค่าน้ำ-ค่าไฟ คงที่ 15 บาท/บิล (เว็บมีปุ่ม «ใช้ตารางป้ายร้าน»)
- [x] **บริการเงินบนเว็บ** — `/app/settings/money-services` (ค่าบริการคงที่ / เปอร์เซ็นต์ / **ขั้นบันได** + ค่าย) + sidebar **ประวัติบริการเงิน** `/app/money-services`; หลังทำในแอปภายนอกกด **ทำรายการแล้ว** → `status=settled` + JV `money_service_settle_{id}` ตัด 1190 / ตัดเงินที่จ่าย; ดึงเข้าสมุดรายวันได้ (JV รับเงิน: รายได้ค่าบริการ 4200 / พักเงินต้น 1190; ใบ settled ยังคง JV รับเงิน)
- [ ] Supplier management

### 4.5 In-app APK update (Android)

อัปเดตแอปบนแท็บเล็ตโดยไม่ผ่าน Play Store — ใช้ [`ota_update`](https://pub.dev/packages/ota_update) ดาวน์โหลด APK แล้วเปิดตัวติดตั้งระบบ

| รายการ | รายละเอียด |
| ------ | ---------- |
| Manifest | `releases/android/{flavor}/version.json` บน Firebase Storage (คู่กับ APK ตอน deploy) |
| เทียบเวอร์ชัน | `versionCode` บนเครื่อง vs ใน manifest (`package_info_plus`) |
| ติดตั้ง | `OtaUpdate().execute(apkUrl)` — `apkUrl` เป็น download-token HTTPS จาก deploy |
| เข้าแอป | หลัง auth เข้า shell เช็ค **หนึ่งครั้งต่อ cold start**; มีเวอร์ชันใหม่ → ไดอะล็อก อัปเดตเลย / ภายหลัง |
| Settings | หน้าหลัก — การ์ด **อัปเดตแอป** (ตรวจสอบมือ + ติดตั้ง) |
| ออฟไลน์ / อ่าน manifest ไม่ได้ | เงียบ (silent) — ไม่รบกวนขาย |
| ข้อจำกัด | ต้องเซ็นด้วย upload keystore ชุดเดียวกับที่ติดตั้ง; มีหน้ายืนยันติดตั้งของ Android; Android เท่านั้น |

- [x] Deploy อัปโหลด `version.json` (รวม `apkUrl`) คู่ APK
- [x] Storage rules `releases/**` — **public read** (แท็บเล็ตหลัง PIN ไม่มี Firebase Auth), client เขียนไม่ได้
- [x] เช็คเวอร์ชันตอนเข้าแอป + ไดอะล็อกแจ้งเตือน
- [x] Settings (หน้าหลัก) — ปุ่มตรวจสอบ / อัปเดต

---

## 5. Hardware

| อุปกรณ์         | รายละเอียด              |
| --------------- | ----------------------- |
| Barcode scanner | USB HID หน้าขาย: ไม่โฟกัส → หาสินค้าแล้วใส่ตะกร้า; โฟกัสช่องกรอก → วางรหัสในช่องนั้น |
| Thermal printer | เครื่องในตัว iMin D4 (58/80 mm, ข้อความไทย + ตัดกระดาษ) หรือ Bluetooth ESC/POS สำรอง |
| Cash drawer     | RJ11 ผ่านเครื่องพิมพ์ในตัว เมื่อรับเงินสด |

---

## 6. Data Strategy — Local-first + Firebase Sync

### หลักการ

| หลักการ               | รายละเอียด                                                                                                                |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| **Local-first**       | อ่าน/เขียนข้อมูลผ่าน **local database** เป็นหลัก — UI และ business logic ไม่รอ network                                    |
| **Offline ได้**       | ขาย, ตัดสต็อก, พิมพ์ใบเสร็จ ทำงานได้ครบเมื่อไม่มีเน็ต                                                                     |
| **Asset offline**     | ฟอนต์ Inter **bundle ลงแอป** (`app_design_system/assets/fonts/`) — ไม่ดึงจาก network ตอน runtime (เลิกใช้ `google_fonts`) |
| **Firebase = remote** | ใช้ **Firebase** เป็นที่เก็บข้อมูลกลาง + sync ขึ้น/ลงตามเวลาที่เหมาะสม                                                    |
| **ไม่ block UX**      | Sync ทำ background — ไม่ block หน้าขาย                                                                                    |

### ข้อมูลที่เก็บ local (source of truth ขณะใช้งานหน้าร้าน)

- สินค้า, หมวดหมู่, ราคา, **metadata รูปสินค้า** (`image_storage_path`, `image_url`)
- **Cache รูปสินค้า** — เฉพาะรูปที่เลือก/ถ่ายบนเครื่องนี้; รูปจากซิงค์ใช้ `imageUrl` ไม่เก็บไฟล์ลงเครื่อง
- สต็อกคงเหลือ
- บิลขาย / รายการในบิล
- คิว sync (outbox) — รายการที่ยังไม่ได้ push ไป Firebase
- การตั้งค่าร้าน / เครื่องพิมพ์ (local config)

### ข้อมูลบน Firebase (remote)

- บิลที่ sync แล้ว (สำรอง + รายงานส่วนกลาง)
- สต็อก / สินค้า (master หรือ replica ตามสาขา) — metadata ใน Firestore
- **รูปสินค้า** — ไฟล์ใน **Firebase Storage** (`stores/{storeId}/products/{productId}/…`) — ดู §4.1.2
- **Release APK + version.json** — `releases/android/{flavor}/` สำหรับ in-app OTA (§4.5)
- ผู้ใช้ / สิทธิ์ (ถ้าใช้ Firebase Auth)
- รายงานรวม / multi-branch (Phase 3)

### เวลาที่ sync (timing) — **offline-first + silent sales**

| เหตุการณ์                   | ทิศทาง                       | หมายเหตุ                                                 |
| --------------------------- | ---------------------------- | -------------------------------------------------------- |
| หลังชำระเงินสำเร็จ          | Local → outbox               | enqueue ทันที — push แบบ silent ตามรอบด้านล่าง           |
| หลังแก้สต็อก / รับของเข้า   | Local → outbox               | enqueue — push เมื่อผู้ใช้กดซิงค์ (silent **ไม่** ดัน)   |
| หลังบันทึก/แก้ไขรูปสินค้า   | Local → outbox               | enqueue อัปโหลด/ลบ — flush ตอนกดซิงค์                    |
| เปิดแอป                     | —                            | อัปเดตสถานะ online + นับค้าง — ไม่ auto pull สินค้า/บิล   |
| ล็อกอิน staff               | Remote → Local               | ฟัง `settings/loyalty` `manual_discount` `receipt` `money_services` `receipt_coupon` และ `customers` `coupon_campaigns` `coupons` `coupon_redemptions` แล้วดึงเข้าเครื่องทันทีเมื่อเอกสารถูกแก้; ดึงบัตรซักผ้า `laundry/default` |
| เน็ตกลับมา                  | Push บิล                     | debounce ~45 วินาที แล้ว silent push `sale`/`sale_void`  |
| Periodic (foreground)       | Push บิล                     | ทุก 5 นาที — เฉพาะบิลค้าง; **ไม่** pull / ไม่ดันสต็อก    |
| Manual `/sync`              | สองทาง                       | ปุ่มซิงค์ทั้งหมด / ซิงค์ต่อชนิด = push outbox + pull     |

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
- Outbox types: `sale`, `sale_void`, `product` (ทั้ง doc — แก้ master), `product_stock` (เฉพาะ `stock` — หลังขาย/ปรับสต็อก), `product_image`, `category`
- Firestore path: `stores/{storeId}/…` (`storeId` จาก `AppConfig`, default `default`)
- Security rules: `firebase/firestore.rules` + `firebase/storage.rules` (สำเนาจาก `pos_web/firebase/`) — sync เขียน `stores/{storeId}/…` ได้เมื่อ login ด้วย **staff ที่ active** (`users/{uid}` `role: cashier|manager`, `active: true`) ตั้งแต่หน้าเข้าแอป (`CloudAccountService`) — ไม่ใช้ Anonymous Auth แล้ว; ยังไม่ login → sync แจ้ง error — ดู `docs/firebase-rules.md`
  - Custom claims ผูก `storeId` ต่อร้านยัง TBD (multi-branch)
  - Firebase จำอีเมลไว้บนเครื่อง — เปิดแอปครั้งถัดไปกรอก PIN ที่ตั้งไว้หลังล็อกอิน; กดใช้บัญชีอื่น (หน้า unlock/setup PIN) หรือออกจากระบบที่ **ตั้งค่า → บัญชี** แล้วต้องใส่อีเมลใหม่ (PIN เดิมของบัญชีนั้นยังใช้ได้)
- Trigger: กดซิงค์ที่ `/sync` (สองทาง) **หรือ** silent push บิล (`sales_silent`) ทุก 5 นาที / หลังเน็ตกลับ (debounce) — ไม่ auto pull สินค้า/หมวด; **สมาชิกและคูปอง live sync** หลังล็อกอิน; ไม่ silent ดัน `product_stock`
- **ตั้งค่าร้านฟังแบบทันที:** หลัง staff login แท็บเล็ต subscribe `stores/default/settings/{loyalty,manual_discount,receipt,money_services,receipt_coupon}` — เว็บหรือเครื่องอื่นบันทึกแล้วดึงเข้า Drift ทันที (ข้ามถ้า local ยัง `pending`); หน้าขายคิดวงเงินลดมือ/แต้มใหม่, ฟอร์มบริการเงินอัปเดตค่าบริการโดยไม่ล้างที่กรอก, หน้าตั้งค่าที่เปิดอยู่โหลดค่าใหม่ถ้ายังไม่แก้ค้าง
- **สมาชิกฟังแบบทันที:** หลัง staff login แท็บเล็ต subscribe `stores/default/customers` — สร้าง/แก้/ปิดใช้/ปรับแต้ม/กลุ่มจากเว็บหรือเครื่องอื่นเข้า Drift ทันที (ข้ามถ้า local ยัง `pending`); หน้าเลือกสมาชิกอัปเดตรายการ, ถ้าสมาชิกในตะกร้าถูกปิดใช้จะเอาออก
- **คูปองฟังแบบทันที:** หลัง staff login แท็บเล็ต subscribe `coupon_campaigns` / `coupons` / `coupon_redemptions` — แคมเปญและรหัสจากเว็บเข้า Drift ทันที (ข้ามรหัสที่ local ยัง `pending`); หน้าพิมพ์คูปองรีเฟรช, ตะกร้าคิดคูปองใหม่; การ์ดซิงค์ **คูปอง** ดันคิว `coupon`/`coupon_redemption` แล้ว pull
- UI:
  - `SyncStatusIndicator` ที่ท้าย `AppSidebar` — กดเปิดหน้า `/sync` + badge จำนวนค้าง (ไม่ sync ทันที)
  - หน้า `SyncPage` (`packages/app_shell`) — **Dashboard ภาพรวมซิงค์ร้าน** (สไตล์ DreamsPOS KPI): การ์ดสีค้างทั้งหมด / เครือข่าย / สถานะซิงค์ / ซิงค์ล่าสุด + การ์ดขาวคิวต่อชนิดพร้อมปุ่มซิงค์; ข้อมูลจาก `SyncOverview` local **ไม่ดึง Firebase Console Usage**; ปุ่ม **ซิงค์ทั้งหมด**; ประวัติ `sync_logs`; **ไม่แสดงการ์ดบัญชี** (ดูที่ตั้งค่า); Firebase โปรเจกต์ `pos-app-3f0c4`
  - **ประวัติการซิงค์ (local)** — ตาราง `sync_logs` (Drift schema v12) บันทึกทุกครั้งที่กดซิงค์สำเร็จ/ล้มเหลว: เวลา, trigger (`all`/bucket), จำนวนที่ push แยกตาม `entityType`, ว่ามี pull หรือไม่, ข้อความ error; เก็บล่าสุด ~100 รายการ; แสดงบน `SyncPage`; API `SyncService.watchRecentLogs`
  - API: `SyncService.overviewStream` / `syncAll` / `syncEntityTypes` / `watchRecentLogs`

### กฎ sync

- ทุก write สำคัญต้อง **commit local ก่อน** แล้วค่อย mark `pending_sync` (ขาย/คลังใช้ได้ offline เต็มที่)
- Push ใช้ **idempotent key** (เช่น `saleId` UUID) ป้องกันบิลซ้ำ
- Retry: exponential backoff เมื่อ Firebase ล้มเหลว **ระหว่าง** ที่ผู้ใช้กดซิงค์
- แสดงสถานะ sync ใน UI — ไอคอน rail + หน้า `/sync` แยกการ์ดต่อชนิด; ไม่รบกวนการขาย
  - เมื่อมีรายการค้าง / offline แนะนำให้เปิดหน้าซิงค์แล้วกดซิงค์เมื่อพร้อม
- Conflict: หน้าร้าน (local sale) ชนะสำหรับบิลที่ขายแล้ว; master สินค้า/ราคา ใช้ `updatedAt` ล่าสุด (รายละเอียดตัดสินใจทีหลัง)

### 6.1 POS Web (`dohome/webs/pos_web`) — ใช้ข้อมูลชุดเดียวกัน

เว็บ React **หลังบ้าน (master data) สำหรับผู้จัดการเท่านั้น** ใช้ Firebase project `pos-app-3f0c4` และ `stores/default/**` ร่วมกับแท็บเล็ต — การขายทำที่แท็บเล็ต — ดู `pos_web/README.md`

- [x] Login ด้วย **Email/Password** + โปรไฟล์ `users/{uid}` (`role`, `active`) — สร้างใน Console เท่านั้น; เว็บรับเฉพาะ `role: manager`
- [x] **สินค้า**: ชื่อ/SKU/บาร์โค้ด/ราคา/ต้นทุน (บาท)/หน่วย/หมวดหมู่/ตำแหน่งหลัก/เปิดขาย/ปุ่มลัด/`isVatable`/`earnsPoints`/ติดตามวันหมดอายุ (+ วันแจ้งเตือน, อายุเก็บมาตรฐาน)/รูป บน doc เดียวกับแท็บเล็ต — เขียน `updatedAt` ทุกครั้ง; ไม่แตะ `stock`; เปลี่ยน `tracksExpiry` ได้เมื่อสต็อก = 0; ตำแหน่งหลักต้องอยู่ใน `product_location_assignments` ถ้ามี; `earnsPoints` ค่าเริ่มต้น `true` ถ้าเอกสารเก่ายังไม่มีฟิลด์
- [x] **หมวดหมู่**: เพิ่ม/เปลี่ยนชื่อ/จัดลำดับ (`sortOrder` 0..n-1) — ไม่มีลบ (แท็บเล็ตไม่ลบหมวดที่ pull มาแล้ว)
- [x] **ตำแหน่งจัดเก็บ**: เพิ่ม/แก้/เปิด-ปิดใช้ (`code` ห้ามซ้ำ ตาม unique index แท็บเล็ต) — ไม่มีลบ
- [x] **สต็อก**: ดูสต็อกตามตำแหน่ง + ล็อตวันหมดอายุ (อ่านอย่างเดียว) — รับเข้า/ปรับ/นับ ยังทำที่แท็บเล็ต
- [x] **แจ้งเตือนคลังบนเว็บ** — `/app/alerts` แท็บใกล้หมด (`stock` ≤ 5) + ล็อตใกล้หมดอายุ/หมดอายุตาม `expiryAlertDays`; การ์ดสรุปบนภาพรวมกดเข้าหน้าแจ้งเตือนได้; ปุ่มดูสินค้าเปิด `/app/products?search=…`
- [x] **หน้าสินค้าบนเว็บ** — `/app/products` การ์ดสรุปกดกรองได้ (ทั้งหมด / มีสต็อก / สต็อกหมด `stock` ≤ 0 / ปุ่มลัด); ตัวกรองหมวดหมู่ค้นหาได้พร้อมจำนวนสินค้า; ตารางแสดง % กำไรต่อชิ้นและไอคอนเฉพาะค่าที่ต่างจากปกติ; กดแถวเพื่อแก้ไข; นำเข้า ส่งออก และ Template รวมในเมนู Excel
- [x] ประวัติการขาย + สรุปวันนี้; คลิกบิลเปิดรายละเอียดครบ (สมาชิก รายการสินค้า ส่วนลด เงินสด/ทอน แต้ม คูปองท้ายใบเสร็จ บัตรประทับตรา); ผู้จัดการ**ยกเลิกบิลจากเว็บ**ได้ (สถานะ voided + ลบ JV; แท็บเล็ตฟังบิล voided ทันที แล้วคืนสต็อก แต้ม คูปองที่ใช้ และคูปองท้ายใบเสร็จ แล้ว push Firebase)
- [x] **รายงานบนเว็บ** — `/app/reports` กรองวันนี้/7 วัน/เดือนนี้/กำหนดเอง; สรุปยอด บิล ส่วนลด ต้นทุนโดยประมาณ (จาก `cost` ปัจจุบัน) กำไรหยาบ; สินค้าขายดี Top 20; แยกช่องทางชำระ (`paymentMethod`); ส่งออก CSV สรุปรายวัน + รายบิล (ดึงสูงสุด 3,000 บิลล่าสุดต่อช่วง)
- [x] **Excel สินค้าบนเว็บ** — หน้า Products: ส่งออก `.xlsx` ตาม filter, Template, นำเข้าพร้อม preview (โหมดเพิ่ม/อัปเดต/upsert); สร้างหมวดจากชื่ออัตโนมัติ; เขียน Firestore + `updatedAt`; **ไม่แตะ `stock`** (คอลัมน์สต็อกในไฟล์ถูกข้าม — ปรับที่แท็บเล็ต); คอลัมน์สอดคล้อง §4.2.3 + `tracks_expiry` / `expiry_alert_days` / `default_shelf_life_days`
- [x] **พนักงานบนเว็บ** — `/app/staff` รายชื่อจาก `users/{uid}`; ผู้จัดการสร้างพนักงาน (อีเมล+รหัสผ่าน) และตั้งรหัสผ่านใหม่ผ่าน Cloud Functions (`createStaffUser` / `setStaffPassword`); แก้ `displayName` / `role` / `active` ของบัญชีอื่น (rules กันแก้ตัวเอง); สคริปต์ `pos_web/scripts/create-staff-user.mjs` เป็นทางสำรอง — **ต้อง deploy functions** (`docs/staff-cloud-functions.md`)
- [x] **ค่าใช้จ่ายบนเว็บ** — `/app/expenses` CRUD (`spentAt`, `category`, `amountSatang`, `note`) ที่ `stores/default/expenses/{id}`; รายงานหักค่าใช้จ่ายเป็นกำไรสุทธิโดยประมาณ; ภาพรวมโชว์ยอดวันนี้/เดือนนี้ — ยังไม่โชว์บนแท็บเล็ต
- [x] **ซื้อของเข้าร้าน P1** — `/app/suppliers` + `/app/purchases` (`purchase_bills`, counter `PB……`, แนบรูป/PDF, draft/posted/void); สรุปเงินซื้อบน home/reports **ไม่หักจากกำไร** (คนละประเภทกับ expenses); รับเข้าสต็อกยังที่แท็บเล็ต — ดู `pos_web/docs/purchase-accounting-design.md`
- [x] **ซื้อของเข้าร้าน P2** — ตอนยืนยันใบซื้อ (`posted`) อัปเดต `products.cost` จากทุน/หน่วยล่าสุดต่อ `productId` ในใบ (+ `updatedAt`); ยกเลิกใบไม่ย้อนทุนอัตโนมัติ แต่**ลบ JV** `purchase_{id}`
- [ ] **ซื้อของเข้าร้าน P3** — ผูก `tabletMovementId` / รับเข้าอ้างอิงใบซื้อจากแท็บเล็ต
- [x] **สมาชิกบนเว็บ** — `/app/customers` CRUD + counter `CU######` + กลุ่ม `customerGroup` (`farmer`/`villager`/`student`/`general`, ค่าเริ่มต้นทั่วไป) + ตั้งค่า `settings/loyalty` (earn/redeem); ตั้งค่าบัตรประทับตราที่ `/app/settings/stamp-cards` (สร้าง แก้ไข ลบ); **กดรายการ** เปิด `/app/customers/:customerId` เป็นแดชบอร์ดสมาชิกคนนั้น (โปรไฟล์, QR `POSCU:{code}`, พิมพ์บัตร, แต้มคงเหลือ, บัตรซักผ้า, ลิงก์/QR `/stamp-card?code=CU######`, ยอดซื้อ/จำนวนบิลจาก `sales.customerId`, ประวัติบิล, ประวัติแต้ม); **พิมพ์บัตร Active** ทั้งชุด A4 กริด 2×2; แท็บเล็ตเลือกสมาชิก/ใช้แต้มตอนขาย + **สแกนบัตร `POSCU:`** บนหน้าขายแล้วเลือกสมาชิกทันที; เมนู sidebar **Members** (`/members`, package `customers`) ค้นชื่อ/เบอร์/รหัส แล้วดูแดชบอร์ดคนนั้น: โปรไฟล์ QR แต้ม ยอดซื้อ จำนวนบิล บัตรซักผ้า ประวัติบิล (ดึงจาก Firebase เมื่อออนไลน์, ออฟไลน์ใช้บิลในเครื่อง) และประวัติแต้มเมื่อออนไลน์; บนแท็บเล็ตเพิ่ม/แก้สมาชิก เปิด-ปิดใช้ และปรับแต้มได้ (บันทึก Drift แล้ว push `customer` / `customer_points` ทันที; เบอร์ซ้ำไม่ได้); พิมพ์บัตรยังทำบนเว็บ
- [x] **โปรโมชันบนเว็บ** — `/app/promotions` CRUD ที่ `stores/default/promotions/{id}` (เงินสตางค์); ผู้จัดการเปิด/ปิดและตั้งช่วงวัน; แท็บเล็ตดึงอย่างเดียว; รายละเอียดบิลแยกส่วนลดโปรกับแต้ม
- [x] **คูปองบนเว็บ** — `/app/coupons` สร้าง/แก้แคมเปญ รหัสร่วมพิมพ์เองหรือกดสร้างรหัสอัตโนมัติ รหัสไม่ซ้ำเป็นแคมเปญเดียวแล้วออกคูปองย่อยตอนพิมพ์; รายละเอียดมีปุ่มพิมพ์รายใบ PDF บาร์โค้ด `POSCP:` แบบใบเสร็จหนึ่งคูปองต่อหน้า พิมพ์ซ้ำใบที่ยังไม่ใช้ได้ใบเดิม และดูประวัติใช้/คืน; รายละเอียดบิลแยกบรรทัดคูปอง
- [x] **ตั้งค่าลดมือแคชเชียร์บนเว็บ** — `/app/settings/manual-discount` เปิด/ปิด บังคับเหตุผล วงเงินรายชิ้น/ท้ายบิล/รวมต่อบิล ที่ `settings/manual_discount` (เอกสารเก็บบาท); แท็บเล็ตฟังเอกสารนี้ทันที + ผู้จัดการแก้จาก Settings › ร้านค้า แล้ว push; รายละเอียดบิลโชว์ลดมือ; แท็บเล็ตกันส่วนลดเกินวงเงินรายชิ้น/ท้ายบิล/รวมต่อบิล
- [x] **ตั้งค่าใบเสร็จบนเว็บ** — `/app/settings/receipt` เป็นที่เดียวที่ออกแบบใบเสร็จได้ แท็บแยกบิลขาย / เติมเงิน / โอนเงิน; เขียน `settings/receipt` (`sale`, `moneyService`, `transfer`); บล็อกข้อมูลบิลแสดงชื่อและรหัสสมาชิกเมื่อบิลมีสมาชิก; แท็บเล็ตดึงทันทีเมื่อเอกสารถูกแก้ และแก้เลย์เอาต์บนแท็บเล็ตไม่ได้
- [x] **สมุดรายวัน (เว็บ)** — ผังบัญชี + JV; auto-post ขายเว็บ/ค่าใช้จ่าย/ใบซื้อ; **ดึงที่พบใหม่** / **ดึงเอกสารทั้งหมด** (+ บริการเงิน) + progress; ตอนดึงจะ**ลบ JV ของเอกสารที่ยกเลิกแล้ว** (บิลขาย voided / ใบซื้อ void / บริการเงิน voided); JV ลิงก์ไปบิลขาย/ค่าใช้จ่าย/ใบซื้อ/บริการเงิน; ลบค่าใช้จ่าย → ลบ JV; แท็บเล็ตยกเลิกบิล/ใบบริการเงิน (เมื่อ status=voided) ลบ JV ตอน push
- [x] **บัญชีแยกประเภท (เว็บ)** — `/app/accounting/ledger` สรุป Debit/Credit/คงเหลือต่อบัญชีจาก JV ตามช่วงวัน + drill-down เคลื่อนไหว
- [x] **ภาพรวมบัญชี (เว็บ)** — `/app/accounting` KPI + กำไรขาดทุน + บัญชีสำคัญจาก GL จริง มีคำอธิบายแต่ละส่วน + dialog วงจรชีวิต (เอกสาร → JV → GL → ภาพรวม / ขาย·ค่าใช้จ่าย·ใบซื้อ); งบทดลอง/ปิดงวด/VAT ยังไม่ทำ
- [ ] **ขายบนเว็บ** — โค้ด `features/sell` + rules `counters/sales` ยังอยู่ แต่ซ่อน route ไว้ (ยังไม่เปิดใช้)
- [x] แท็บเล็ตไม่เขียนทับการแก้จากเว็บ: การขาย/ปรับสต็อก enqueue outbox `product_stock` → push เฉพาะ `stock` (ถ้า doc ยังไม่มีจึง push ทั้ง doc); การเปลี่ยนสต็อกไม่ขยับ `products.updatedAt` และ `markProductSynced` ไม่ขยับ `updatedAt` แล้ว; pull สต็อกตามตำแหน่งไม่ mark สินค้าเป็น pending; push/pull `isVatable` และ `earnsPoints`; pull สินค้าเขียน `earnsPoints` เมื่อค่าบนเครื่องต่างจากคลาวด์ แม้ `updatedAt` เท่ากัน
- [x] Rules รวม (แท็บเล็ต + เว็บ + การเงินร้านรายเดือน) — ชุดที่ deploy ล่าสุดอยู่ที่ `pos-app-3f0c4` (`firestore:rules`, `firestore:indexes`, `storage`). Anonymous ไม่มีสิทธิ์อะไรเลย; แท็บเล็ตใช้บัญชี cashier หรือ manager ที่ active. หน้า `/app/shop-finance` ย้ายมาเว็บ POS แล้ว ยอดขายรายเดือนดึงจากบิลที่ชำระแล้วและยอดระบบเดิมของเดือนนั้น และ rules ใหม่ให้เฉพาะผู้จัดการอ่านเขียน `moneyMonthly/shop/**` — deploy แล้ว
- [x] ลบ anonymous user + ปิด Anonymous provider — ทำแล้ว 2026-11-06 (`pos_web/scripts/delete-anonymous-users.mjs --apply`); เหลือบัญชี Email/Password จริง + `users/{uid}`

### Tech (draft)

| ชั้น       | เทคโนโลยี                                                                                        |
| ---------- | ------------------------------------------------------------------------------------------------ |
| Local DB   | **Drift** (`app_database`)                                                                       |
| Remote     | **Firebase** — Firestore และ/หรือ Realtime DB + **Firebase Storage** (รูปสินค้า) + Firebase Auth |
| Sync layer | package `app_sync` — outbox, scheduler, conflict handler, **image upload queue**                 |

---

## 7. สถาปัตยกรรม (อ้างอิง ldd-zoning-officer)

### Tech stack

| หมวด                 | เทคโนโลยี                                                  |
| -------------------- | ---------------------------------------------------------- |
| Monorepo             | Melos 8 + Dart `workspace:`                                |
| Flutter              | FVM (อ้างอิง `3.44.2` จาก ldd-zoning-officer)              |
| Architecture         | Clean Architecture (domain / data / presentation)          |
| State                | `flutter_bloc`                                             |
| DI                   | `get_it` + `injectable`                                    |
| Routing              | `go_router`                                                |
| Local DB             | **Drift** — **local-first** (`app_database`)               |
| Remote / Sync        | **Firebase** (Firestore, **Storage**, Auth) + sync service |
| Image picker / cache | `image_picker`, `cached_network_image`                     |
| Network              | `dio` + `retrofit` (ถ้ามี REST เสริมนอก Firebase)          |
| i18n                 | `slang`                                                    |
| Assets               | `flutter_gen`                                              |
| Flavors              | `dev` / `stg` / `prd`                                      |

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
│   ├── customers                # แดชบอร์ดสมาชิก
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

| Phase       | ขอบเขต                                                                                                                      |
| ----------- | --------------------------------------------------------------------------------------------------------------------------- |
| **MVP**     | Local DB + ขาย + สินค้า (CRUD) + หมวดพื้นฐาน + **รูปสินค้า (UI + local cache)** + เงินสด + ใบเสร็จ + สต็อก (offline ได้)    |
| **Phase 2** | Firebase sync + **อัปโหลดรูปสินค้า Storage**, รายงาน, สิทธิ์, คืนสินค้า, **จัดการหมวดหมู่**, **Import/Export สินค้า Excel** |
| **Phase 3** | Pull master จาก Firebase, โปรโมชัน, ชำระหลายช่องทาง, multi-branch, สมาชิก                                                   |

---

## 9. สถานะ

- [x] รวบรวม requirement เบื้องต้น
- [x] กำหนด Design System อ้างอิง Figma
- [x] Scaffold โครง monorepo
- [x] พัฒนา MVP (ขาย / สินค้า / หมวด / เงินสด / ใบเสร็จ BT / สต็อก offline)
- [x] Phase 2 หลัก (PIN, RBAC, void, รายงาน, inventory, Excel, Firebase sync + รูป, หน้า `/sync`, Firebase rules)
- [x] Phase 2 เศษค้าง — เลือกคอลัมน์ export; `sort_order` หมวด; export error log import
- [ ] Phase 3 — ดู §4.3
- [ ] ตรวจสอบบน iMin D4-503 จริง (พิมพ์ใบเสร็จเครื่องในตัว + ตัดกระดาษ + ลิ้นชักเงินสด + สแกน USB HID) — โค้ดพร้อม ยังไม่ได้ลองบนเครื่อง
- [ ] Sync บน device จริงเสถียร — **โค้ดพร้อม**: pull สินค้าแบบ paginate + metadata รูปอย่างเดียว (ไม่ดาวน์โหลดไฟล์); ต้องทดสอบบนแท็บเล็ต (บัญชีผู้จัดการ + rules + เน็ต)
- [ ] WMS / ขยายคลังหลังร้าน — **เลื่อนไว้** (นอก scope ปัจจุบัน)

---

## 10. บันทึก / คำถามเปิด

### ตัดสินใจแล้ว

- [x] **Design System** — Mobile Apps Prototyping Kit (Figma Community)
- [x] **Local database first** — เก็บและทำงานบนเครื่องก่อนเสมอ
- [x] **Remote = Firebase** — sync ขึ้น/ลงตามเวลาที่เหมาะสม (ไม่ block UX)
- [x] **Local database = Drift** — package `app_database`
- [x] **รูปสินค้า = Firebase Storage** — metadata (`image_storage_path`, `image_url`) ใน local DB + Firestore; ไฟล์รูปใน Storage (§4.1.2)
- [x] **ไม่ทำระบบ Shift** — ตัดเปิด/ปิดกะออกจาก scope; ขายได้โดยไม่ต้องเปิดกะ; บิล sync ตาม outbox ปกติ
- [x] **Firestore** สำหรับ master/บิล (ไม่ใช้ Realtime Database ในรอบนี้)
- [x] Excel library = `excel` (+ CSV ใน codec)

### ยังไม่ตัดสินใจ

- รองรับ phone fallback ระดับไหน
- Font ภาษาไทย: ใช้ Inter อย่างเดียวหรือเพิ่ม Kanit/Sarabun
- Custom claims `storeId` สำหรับ multi-branch
- App Check ในแอป (ตอนนี้ยังไม่ติดตั้ง provider)

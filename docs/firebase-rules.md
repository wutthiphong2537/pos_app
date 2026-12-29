# Firebase Security Rules (Firestore + Storage)

แอป sync ข้อมูลผ่าน path `stores/{storeId}/…` (default `storeId = default` จาก `AppConfig`).

ก่อนใช้แอปต้อง **login อีเมล/รหัสผ่านพนักงาน** (cashier หรือ manager) ที่หน้าเข้าแอป (`CloudAccountService`) — บัญชีเดียวกับเว็บ `pos_web` แล้วตั้ง PIN 4 หลักบนเครื่อง

- ต้องมีเอกสาร `users/{uid}` ที่ `role: 'cashier' | 'manager'` และ `active: true`
- Firebase จำ session ไว้ — เปิดแอปครั้งถัดไปกรอกแค่ PIN; ยังไม่ login → หน้าเข้าแอปเป็นฟอร์มอีเมล และ sync แจ้ง "ยังไม่ได้เข้าสู่ระบบบัญชีคลาวด์"
- **ไม่ใช้ Anonymous Auth แล้ว** — session anonymous จากเวอร์ชันเก่าจะถูก sign out และ rules ไม่ให้สิทธิ์ใด ๆ
- กด "ใช้บัญชีอื่น" หรือออกจากระบบแล้วต้องใส่อีเมลใหม่
- เว็บหลังบ้านยังรับเฉพาะ **manager**; บนแท็บเล็ตแคชเชียร์ถูกจำกัดเมนูด้วย `StaffPermissions`

> PIN เป็นรหัสปลดล็อกบนเครื่องหลังมี session อีเมลแล้ว ไม่ใช่บัญชีพนักงานคนละคน

ถ้าเจอ error `PERMISSION_DENIED` แปลว่า rules ยังไม่ deploy, บัญชีไม่มีโปรไฟล์ staff ที่ active, หรือเน็ต/token มีปัญหา

## ไฟล์ rules

ต้นฉบับอยู่ที่ repo เว็บ `dohome/webs/pos_web/firebase/` (มี emulator test `npm run test:rules`) — ไฟล์ใน repo นี้เป็นสำเนา ต้องตรงกันเสมอ

| ไฟล์                                                      | ใช้กับ                                                                                                   |
| --------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| [`firebase/firestore.rules`](../firebase/firestore.rules) | แท็บเล็ตและเว็บ (staff active: อ่าน/เขียน `stores/**` สำหรับ sync), เว็บ UI จำกัด manager, การเงินร้านรายเดือนที่ `moneyMonthly` |
| [`firebase/storage.rules`](../firebase/storage.rules)     | อ่าน/เขียน `stores/**`: staff ที่ active (cashier + manager)                                            |

## ใช้ project ร่วมกับ pos_web

- การเงินร้านรายเดือน (`moneyMonthly/shop/**`) — ผู้จัดการอ่านและเขียนจาก `/app/shop-finance`; แคชเชียร์และบัญชีที่ไม่มีโปรไฟล์ผู้จัดการเข้าไม่ได้
- pos_web (หลังบ้าน ผู้จัดการเท่านั้น) — แก้ `products`, `categories`, `storage_locations`; อ่าน `product_stock_by_location`, `product_batches`, `product_location_assignments`, `sales`; `counters/sales` ใช้กับหน้าขายเว็บที่ซ่อนอยู่

## เปิด Email/Password (ทำครั้งเดียวต่อโปรเจกต์)

1. [Firebase Console](https://console.firebase.google.com/) → project **pos-app-3f0c4**
2. **Build** → **Authentication** → **Sign-in method** → เปิด **Email/Password**
3. Authentication → Users → **Add user** แล้วสร้าง `users/{uid}` ใน Firestore (`email`, `displayName`, `role`, `active`, `createdAt`)

## Deploy (หลัง review)

```bash
cd /path/to/pos_web
npm run test:rules
firebase deploy --only firestore:rules,firestore:indexes,storage
```

ครั้งแรก Firebase จะขอสิทธิ์ให้ Storage อ่าน Firestore (rules เช็ค `users/{uid}`) — กดยืนยัน  
ถ้า CLI ไม่ถาม: ใน IAM ให้ `service-910609944755@gcp-sa-firebasestorage.iam.gserviceaccount.com` มี role **Firebase Rules Firestore Service Agent** (`roles/firebaserules.firestoreServiceAgent`)

## ลำดับ rollout

1. [x] เปิด Email/Password + สร้างบัญชีผู้จัดการ + `users/{uid}`
2. [x] แอปแท็บเล็ต login บัญชี cashier/manager ที่หน้าเข้าแอป แล้วตั้ง PIN (เลิก seed user จำลองใน Drift)
3. [x] Deploy rules (แท็บเล็ตเวอร์ชันเก่าที่พึ่ง Anonymous sync ไม่ได้)
4. [x] ลบ anonymous user + ปิด provider — 2026-11-06 ที่ `pos-app-3f0c4` (`node scripts/delete-anonymous-users.mjs --apply` ใน `pos_web`)

## ตรวจว่าใช้งานได้

1. login บัญชีคลาวด์ที่หน้าเข้าแอป (ดูบัญชีที่ตั้งค่า → บัญชี)
2. สร้าง/แก้สินค้าหรือหมวดในแอป
3. sync indicator / หน้า `/sync` เปลี่ยนเป็น synced
4. Console → Firestore ควรเห็น `stores/default/categories` และ `products`

## Multi-branch (ยังไม่ทำ)

ผูก `storeId` ต่อบัญชี (เช่น field `storeId` ใน `users/{uid}` แล้วเช็คใน rules) — ยังไม่อยู่ในรอบนี้

# SQL Performance Playground

โปรเจกต์สำหรับทดสอบและเรียนรู้เกี่ยวกับประสิทธิภาพของ Microsoft SQL Server

## การติดตั้ง Extension

### Extension ที่แนะนำ

1. **SQL Server (mssql)** - Extension หลักจาก Microsoft
   - รองรับการเชื่อมต่อ SQL Server
   - รองรับ IntelliSense สำหรับ SQL
   - รองรับการรัน query และดูผลลัพธ์

2. **SQLTools** (ตัวเลือกเพิ่มเติม)
   - เครื่องมือจัดการฐานข้อมูลที่ครบถ้วน
   - รองรับหลาย database engines

### วิธีติดตั้ง

#### วิธีที่ 1: ผ่าน Extensions Marketplace
1. กด `Ctrl+Shift+X` เพื่อเปิด Extensions view
2. ค้นหา "SQL Server" หรือ "mssql"
3. คลิก Install บน extension "SQL Server (mssql)" จาก Microsoft

#### วิธีที่ 2: ผ่าน Command Palette
1. กด `Ctrl+Shift+P`
2. พิมพ์ `Extensions: Install Extensions`
3. ค้นหาและติดตั้ง "SQL Server (mssql)"

### การตั้งค่า Connection

หลังจากติดตั้ง extension แล้ว:

1. กด `Ctrl+Shift+P`
2. พิมพ์ `MS SQL: Add Connection`
3. ใส่ข้อมูลการเชื่อมต่อ:
   - Server name (เช่น: localhost, localhost\SQLEXPRESS)
   - Database name
   - Authentication type (Windows Authentication หรือ SQL Login)
   - Username/Password (ถ้าใช้ SQL Login)

### การใช้งาน

- สร้างไฟล์ `.sql` เพื่อเขียน query
- กด `Ctrl+Shift+E` เพื่อรัน query
- หรือคลิกขวาที่ query และเลือก "Execute Query"

## โครงสร้างโปรเจกต์

```
SQLPerformancePlayground/
├── queries/          # ไฟล์ SQL queries
├── scripts/          # Scripts สำหรับทดสอบ
└── README.md         # ไฟล์นี้
```

## หมายเหตุ

- ต้องมี SQL Server ติดตั้งและรันอยู่บนเครื่องหรือสามารถเข้าถึงได้
- สำหรับ SQL Server Express: ใช้ `localhost\SQLEXPRESS` เป็น server name




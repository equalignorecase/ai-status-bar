<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/app-icon-dark.png">
    <img src="docs/images/app-icon-light.png" width="112" alt="ไอคอนแอป AI Usage รูปแถบการใช้งานสามแถบ">
  </picture>
</p>

<h1 align="center">AI-Bar</h1>

<p align="center">
  <b>ดูโควตา AI เขียนโค้ดทุกตัวได้จากแถบเมนูของ Mac</b><br>
  รู้ทันทีว่า Claude Code, Codex, Cursor, Antigravity และตัวอื่นๆ เหลือเท่าไร และรีเซ็ตเมื่อไร
</p>

<p align="center">
  <b>ภาษาไทย</b> · <a href="README.en.md">English (README ต้นฉบับ)</a>
</p>

> [!NOTE]
> **โปรเจกต์นี้ดัดแปลงจาก [AI Usage](https://github.com/burakgon/ai-usage-menubar) ของ [Burak Gon (@burakgon)](https://github.com/burakgon)**
> ซึ่งเป็นผู้สร้างแอปต้นฉบับ เผยแพร่ภายใต้ MIT License
> repo นี้เป็นเวอร์ชันดัดแปลงที่ไม่เป็นทางการ ถ้าต้องการตัวต้นฉบับพร้อมตัวติดตั้ง
> ดูได้ที่ [หน้า Releases ของเจ้าของเดิม](https://github.com/burakgon/ai-usage-menubar/releases/latest)

ตัวแอปยังใช้ชื่อ **AI Usage** ตามต้นฉบับ

## สิ่งที่ต่างจากต้นฉบับ

ปรับต่อจาก AI Usage 0.7.0

- **Layout ใหม่ในแผง:** แสดงโควตาละหนึ่งบรรทัด แถบ ตัวเลข และเวลารีเซ็ตตรงคอลัมน์เดียวกันทุกการ์ด
- **สีเตือนบนแถบเมนู:** ตัวเลขเป็นสีส้มเมื่อใช้ไป 70% และสีแดงเมื่อใช้ไป 90% โดยแผงใช้เกณฑ์เดียวกัน
- **คีย์ลัด <kbd>⌘</kbd><kbd>⇧</kbd><kbd>U</kbd>:** เปิดหรือปิดแผงได้จากทุกแอป
- **ข้อมูลทยอยขึ้น:** ตัวไหนโหลดเสร็จก่อนแสดงก่อน ไม่ต้องรอครบทุกตัว
- **ปิดการเช็กอัปเดตอัตโนมัติ:** เพราะช่องทางอัปเดตเป็นของต้นฉบับ ซึ่งไม่มีส่วนที่แก้ใน repo นี้

## เครื่องมือที่รองรับ

| เครื่องมือ | สิ่งที่แสดง |
| --- | --- |
| **Claude Code** | Session, Weekly, Sonnet, Fable, ค่าใช้จ่ายส่วนเพิ่ม และสิทธิ์รีเซ็ตที่เก็บไว้ |
| **Codex** | Session, Weekly, Spark, เครดิต และสิทธิ์รีเซ็ตที่เก็บไว้ |
| **Cursor** | การใช้งานรวม, Auto, API และค่าใช้จ่ายตามการใช้งาน |
| **Antigravity** | Gemini แบบ Session และ Weekly, Argon และโควตา Claude |
| **GitHub Copilot** | เครดิต, แชต และ completions |
| **Devin** | โควตารายวันและรายสัปดาห์ |
| **Grok** | โควตารายสัปดาห์ |
| **Kiro** | เครดิต, เครดิตทดลองใช้ และค่าใช้จ่ายส่วนเกิน |
| **Z.ai** | Session, Weekly และการค้นเว็บของ GLM Coding Plan |
| **Command Code** | โควตา 5 ชั่วโมงและรายสัปดาห์ |
| **Token Harbor** | โควตารายสัปดาห์ของ Pass หรือโมเดลฟรี |

แอปใช้การล็อกอินที่เครื่องมือเหล่านี้บันทึกไว้ในเครื่องอยู่แล้ว จึงไม่ต้องสมัครบัญชีเพิ่ม
และจะแสดงเฉพาะเครื่องมือที่ติดตั้งไว้ วิธีล็อกอินของแต่ละตัวดูได้ใน [README ต้นฉบับ](README.en.md#supported-tools)

## ติดตั้ง

ต้องใช้ macOS 26 ขึ้นไป และ Xcode 27 ขึ้นไป repo นี้ยังไม่มีไฟล์ติดตั้งสำเร็จรูป ต้อง build เอง

```bash
git clone https://github.com/equalignorecase/AI-Bar.git
cd AI-Bar
./scripts/install.sh
```

สคริปต์จะ build แอป ติดตั้งที่ `~/Applications/AI Usage.app` แล้วเปิดให้
ถ้ามี AI Usage เปิดอยู่แล้ว ให้ปิดตัวเดิมก่อนรัน

## วิธีใช้

- คลิกไอคอนบนแถบเมนู หรือกด <kbd>⌘</kbd><kbd>⇧</kbd><kbd>U</kbd> เพื่อเปิดแผง
- สลับ **Left** (เหลือเท่าไร) กับ **Used** (ใช้ไปเท่าไร) ที่มุมขวาบน
- กดรูปเฟืองเพื่อเลือกเครื่องมือและโควตาที่จะแสดงบนแถบเมนู
- ⏳ หมายถึงถ้าใช้ในอัตรานี้ต่อ โควตาจะหมดก่อนเวลารีเซ็ต
- เอาเมาส์ชี้ที่บรรทัดโควตาเพื่อดูเวลาแบบเต็ม

## ความเป็นส่วนตัว

- อ่านเฉพาะข้อมูลล็อกอินที่เครื่องมือบันทึกไว้ในเครื่อง และไม่ขอรหัสผ่านหรือ API key
- ติดต่อตรงกับผู้ให้บริการแต่ละราย ไม่มีเซิร์ฟเวอร์กลาง และไม่เก็บสถิติการใช้งาน
- ไม่พิมพ์ บันทึกลง log หรือส่งโทเคนไปที่อื่น
- แสดงสิทธิ์รีเซ็ตให้ดูอย่างเดียว ไม่กดใช้แทนคุณ

รายละเอียดอยู่ใน [docs/provider-contracts.md](docs/provider-contracts.md)

## สำหรับนักพัฒนา

เปิด `AIUsage.xcodeproj` แล้วรัน scheme `AIUsage` ส่วนเทสต์รันด้วยคำสั่งนี้

```bash
xcodebuild test \
  -project AIUsage.xcodeproj \
  -scheme AIUsage \
  -destination 'platform=macOS'
```

## เครดิต

- **[AI Usage](https://github.com/burakgon/ai-usage-menubar)** โดย **[Burak Gon (@burakgon)](https://github.com/burakgon)** คือแอปต้นฉบับและโค้ดส่วนใหญ่ใน repo นี้ ถ้าชอบแอปนี้ ฝากกดดาวให้ repo ของเจ้าของเดิมด้วย
- **[OpenUsage](https://github.com/robinebers/openusage)** โดย Robin Ebers คือที่มาของวิธีเชื่อมต่อผู้ให้บริการและโค้ดบางส่วน
- **[CodexBar](https://github.com/steipete/CodexBar)** โดย Peter Steinberger คือที่มาของไอคอน Claude และ Codex
- **[Sparkle](https://github.com/sparkle-project/Sparkle)** คือระบบอัปเดตของแอป

รายละเอียดทั้งหมดอยู่ใน [NOTICE](NOTICE) ชื่อและเครื่องหมายการค้าของผู้ให้บริการเป็นของเจ้าของแต่ละราย
และไม่ได้หมายความว่ารับรองโปรเจกต์นี้

## สัญญาอนุญาต

[MIT License](LICENSE) · Copyright (c) 2026 Burak Gon

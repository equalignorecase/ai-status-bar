<div align="center">

# AI Status Bar

**ดูโควตา AI เขียนโค้ดที่เหลือ ได้จากแถบเมนูของ Mac**

![macOS 26+](https://img.shields.io/badge/macOS-26%2B-0B7F86?logo=apple&logoColor=white)
![MIT License](https://img.shields.io/badge/license-MIT-0B7F86)

ดัดแปลงจาก [AI Usage](https://github.com/burakgon/ai-usage-menubar) โดย [Burak Gon](https://github.com/burakgon)

<img src="docs/images/ui.png" width="418" alt="แผงของแอป แสดงโควตาของ Claude Code, Codex และ Antigravity ตัวละหนึ่งบรรทัด พร้อมแถบ เปอร์เซ็นต์ที่เหลือ และเวลารีเซ็ต">

</div>

---

## ทำอะไรได้

- ดูว่าโควตาเหลือเท่าไร และรีเซ็ตเมื่อไร
- เตือนด้วยสีส้มและแดงเมื่อใกล้หมด
- กด <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>U</kbd> เพื่อเปิดแผงจากแอปไหนก็ได้
- ใช้การล็อกอินที่มีอยู่ในเครื่อง ไม่ต้องสมัครบัญชีเพิ่ม

**รองรับ:** Claude Code · Codex · Cursor · Antigravity · GitHub Copilot · Devin · Grok · Kiro · Z.ai · Command Code · Token Harbor

## แถบเมนู

เลือกได้ว่าจะแสดงเครื่องมือไหน และโควตาไหนบ้าง

<div align="center">
<img src="docs/images/menubar.png" width="350" alt="แถบเมนูแสดง Claude Code 96%, Codex 98% และ Antigravity 60%">
</div>

## ติดตั้ง

ใช้ได้กับ macOS 26 ขึ้นไป ทั้ง Apple silicon และ Intel

1. ดาวน์โหลด [AI-Status-Bar.dmg](https://github.com/equalignorecase/ai-status-bar/releases/latest/download/AI-Status-Bar.dmg)
2. เปิดไฟล์ แล้วลาก **AI Status Bar** ไปที่ Applications
3. เปิดแอป ไอคอนจะอยู่บนแถบเมนู ไม่ได้อยู่ใน Dock

> [!IMPORTANT]
> แอปยังไม่ได้รับรองโดย Apple ครั้งแรก macOS จะไม่ยอมให้เปิด ให้กด **Done**
> แล้วไปที่ **System Settings → Privacy & Security** เลื่อนลงมากด **Open Anyway**

<details>
<summary>หรือ build เองจากซอร์ส</summary>

ต้องมี Xcode 27 ขึ้นไป แอปจะอยู่ที่ `~/Applications/AI Status Bar.app`

```bash
git clone https://github.com/equalignorecase/ai-status-bar.git
cd ai-status-bar
./scripts/install.sh
```

สร้างไฟล์ DMG ด้วย `./scripts/package_dmg.sh`

</details>

## เครดิต

| โปรเจกต์ | ผู้สร้าง | ส่วนที่นำมาใช้ |
| --- | --- | --- |
| [AI Usage](https://github.com/burakgon/ai-usage-menubar) | [Burak Gon](https://github.com/burakgon) | แอปต้นฉบับและโค้ดส่วนใหญ่ |
| [OpenUsage](https://github.com/robinebers/openusage) | Robin Ebers | วิธีเชื่อมต่อผู้ให้บริการ |
| [CodexBar](https://github.com/steipete/CodexBar) | Peter Steinberger | ไอคอน Claude และ Codex |

เวอร์ชันนี้ไม่เป็นทางการ ดูรายละเอียดเพิ่มใน [NOTICE](NOTICE)

เผยแพร่ภายใต้ [MIT License](LICENSE) · Copyright (c) 2026 Burak Gon, equalignorecase

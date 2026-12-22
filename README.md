<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/app-icon-dark.png">
  <img src="docs/images/app-icon-light.png" width="96" alt="ไอคอนแอป">
</picture>

# AI Status Bar

**ดูโควตา AI เขียนโค้ดที่เหลือ ได้จากแถบเมนูของ Mac**

![macOS 26+](https://img.shields.io/badge/macOS-26%2B-0B7F86?logo=apple&logoColor=white)
![MIT License](https://img.shields.io/badge/license-MIT-0B7F86)

ดัดแปลงจาก [AI Usage](https://github.com/burakgon/ai-usage-menubar) โดย [Burak Gon](https://github.com/burakgon)

</div>

---

## ทำอะไรได้

- ดูว่าโควตาเหลือเท่าไร และรีเซ็ตเมื่อไร
- เตือนด้วยสีส้มและแดงเมื่อใกล้หมด
- กด <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>U</kbd> เพื่อเปิดแผงจากแอปไหนก็ได้
- ใช้การล็อกอินที่มีอยู่ในเครื่อง ไม่ต้องสมัครบัญชีเพิ่ม

**รองรับ:** Claude Code · Codex · Cursor · Antigravity · GitHub Copilot · Devin · Grok · Kiro · Z.ai · Command Code · Token Harbor

## ติดตั้ง

ต้องมี macOS 26 และ Xcode 27 ขึ้นไป

```bash
git clone https://github.com/equalignorecase/ai-status-bar.git
cd ai-status-bar
./scripts/install.sh
```

แอปที่ติดตั้งจะใช้ชื่อ **AI Usage** ตามต้นฉบับ

## เครดิต

| โปรเจกต์ | ผู้สร้าง | ส่วนที่นำมาใช้ |
| --- | --- | --- |
| [AI Usage](https://github.com/burakgon/ai-usage-menubar) | [Burak Gon](https://github.com/burakgon) | แอปต้นฉบับและโค้ดส่วนใหญ่ |
| [OpenUsage](https://github.com/robinebers/openusage) | Robin Ebers | วิธีเชื่อมต่อผู้ให้บริการ |
| [CodexBar](https://github.com/steipete/CodexBar) | Peter Steinberger | ไอคอน Claude และ Codex |

เวอร์ชันนี้ไม่เป็นทางการ ดูรายละเอียดเพิ่มใน [NOTICE](NOTICE) และ [README ต้นฉบับ](README.en.md)

เผยแพร่ภายใต้ [MIT License](LICENSE) · Copyright (c) 2026 Burak Gon

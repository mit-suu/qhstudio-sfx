# qhstudio-sfx

Bộ công cụ làm SFX / soundtrack cho video của QH Studio: foley, tiếng nền thật (CC0) và một bản nhạc có giấy phép,
đặt đúng khung hình, mix, đo QA, master −14 LUFS rồi ghép vào video. Chạy trên plugin
earshot (skill `real-sound`) và sfxwright của Claude Code.

## Cài vào một workspace

Chép hai thư mục vào gốc workspace, giữ nguyên đường dẫn:

```
.claude/skills/sfx/SKILL.md     skill cho Claude Code ("làm SFX cho video ...")
tools/audio/sfx/                sfx.sh (lệnh chung), export-cues.py, README.md, BAI_HOC.md
```

Sau đó chạy `bash tools/audio/sfx/sfx.sh doctor` để kiểm tra công cụ. Hướng dẫn chi tiết:
[tools/audio/sfx/README.md](tools/audio/sfx/README.md). Bài học thực tế: [tools/audio/sfx/BAI_HOC.md](tools/audio/sfx/BAI_HOC.md).

Ví dụ `channels/phin/` được nhắc trong tài liệu không nằm trong repo này.

# sfx: làm âm thanh cho video bằng bản thu thật (earshot real-sound + sfxwright)

Dựng soundtrack cho một video đã có hình: một bản nhạc có giấy phép, foley và tiếng nền thật đặt đúng khung hình,
mix bằng máy trộn tất định, đo thay vì nghe, master −14 LUFS, ghép vào video. Quy trình gốc là skill `real-sound`
của plugin earshot; thư mục này chỉ thêm phần riêng của QH Studio: một lệnh chạy chung, bộ xuất cue cho video
HyperFrames, mặc định giấy phép và bài học đã gặp ([BAI_HOC.md](BAI_HOC.md)).

Ví dụ hoàn chỉnh: `channels/phin/` (60 s, 9:16, 42 tiếng trên 59 cue, 24 bản thu CC0). Mọi file design, manifest,
QA ở đó đều dùng được làm mẫu.

## Gọi Claude

Nói trong workspace này, Claude tự nạp skill `.claude/skills/sfx`:

> Làm SFX cho `channels/<job>/renders/<file>.mp4`. CC0 thôi, nhạc *[mood]*, cảm giác *[tiết chế / mạnh]*.

Thêm "giống cách làm video Phin" nếu muốn đúng mức độ như Phin. Nói rõ nếu cho phép Gemini nghe thử (tải âm thanh lên).

## Lệnh

Chạy từ thư mục job (các script nhận `--root .`):

```bash
T=../../tools/audio/sfx/sfx.sh          # từ channels/<job>/
$T doctor                                # kiểm tra đủ công cụ (máy mới chạy cái này trước)
$T cues .                                # data/timeline.json -> out/cues.json (video HyperFrames --silent)
$T arrange --help                        # dò nhịp, phách của nhạc (dùng --bpm khi tự dò sai)
$T mix --root . --design audio/sounddesign.json --trace out/qa/adds.json
$T mix --root . --design audio/sounddesign.json --dump out/audio-review/dump   # đo attack/peak từng sample
$T qa  --root . --design audio/sounddesign.json --trace out/qa/adds.json --layers --out out/qa/qa.json
$T audit --root . --manifests audio/assets/manifests --report out/qa/mix_report.json --fetch
$T credits --root . --report out/qa/mix_report.json --manifests audio/assets/manifests \
           --design audio/sounddesign.json --audit audio/assets/manifests/audit.json --title "<tên>"
$T mux --root . --video renders/<film>.mp4 --audio out/audio/soundtrack.wav --out renders/<film>-sound.mp4
earshot timeline renders/<film>-sound.mp4 --cues out/qa/cues_sounded.json     # đo khớp hình-tiếng
earshot sheet    renders/<film>-sound.mp4 --cues out/qa/cues_sounded.json -o out/qa/sheet.png
```

`$T paths` in ra đường dẫn đang dùng; `EARSHOT_PY=<python>` để đổi interpreter.

## Bố cục một job

```
channels/<job>/
├─ data/timeline.json          mốc cảnh (HyperFrames --silent)
├─ audio/cue-map.json          tên mốc -> loại hành động, pan, sự kiện hero (tuỳ chọn, xem export-cues.py)
├─ audio/sounddesign.json      file design gốc: include các fragment, buses, master
├─ audio/design/<nhóm>.json    music, ambience, motion, ... mỗi nhóm một file, tên có tiền tố (be., ro., ...)
├─ audio/assets/<nhóm>/        bản thu đã tải (fs-<id>_<slug>.ogg), bị gitignore
├─ audio/assets/manifests/     <nhóm>.json (nguồn, giấy phép, trim đề xuất) + audit.json
├─ out/cues.json, out/qa/, out/audio/soundtrack.wav
└─ CREDITS.md                  do credits.py viết
```

## Các bước (chi tiết: skill `real-sound`, `references/process.md` trong plugin earshot)

1. **Cue**: video HyperFrames: `$T cues .`. Renderer khác (Remotion...): viết `out/cues.json` từ hằng số thời gian
   trong code (format: `templates/cues.json` của real-sound); không gõ tay mốc (lệch 8-11 khung).
2. **Chọn tiếng cho từng loại cue**, và chọn chỗ để im (cắt cảnh, chuyển cảnh, mốc "kết thúc").
3. **Tìm nguồn** (giao cho 1 agent nền): Openverse `source=freesound&license=cc0` -> đọc giấy phép trên chính trang
   Freesound -> tải bản HQ preview -> `analyze.py`, earshot `rank`, `realness`, `find` -> manifest -> `audit.py`.
4. **Nhạc**: `arrange.py` dò phách, cắt ghép theo câu nhạc (phrase) trong `audio/design/music.json`, ghi lý do vào
   `label`. Bản nhạc cũng cần manifest (`audio/assets/manifests/music.json`).
5. **Design** từng nhóm -> `mix` -> `qa` -> sửa đến khi sạch (xem bài học về chói và đỉnh muộn).
6. **Render hình final**, `mux`, đo bằng ffprobe/ebur128/blackdetect, `earshot timeline` + `sheet`, `audit`, `credits`.

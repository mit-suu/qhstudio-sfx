# Bài học: làm SFX bằng earshot real-sound

Ghi từ video Phin (2026-12-07). Thêm bài mới ở cuối nhóm tương ứng.

## Công cụ, máy

- **earshot MCP báo "Connection closed"**: VS Code nhận PATH cũ của Explorer, nên `~/.local/bin` không có trong PATH
  kể cả sau khi tắt mở lại. Cách sửa: chép `~/.local/bin/earshot.exe` sang `~/bin/` (đã có trong PATH), rồi `/mcp`,
  chọn earshot, bấm Reconnect. Sau khi nâng cấp earshot phải chép lại (`sfx.sh doctor` báo).
- `earshot sheet` cần matplotlib + pillow trong Python của earshot; `real-sound` cần pyloudnorm. `sfx.sh doctor` chỉ lệnh cài.
- Chạy script real-sound bằng Python của earshot (`sfx.sh` tự chọn), không dùng Python hệ thống.
- Một hook chặn lệnh Bash có chữ "venv" trong nội dung lệnh: dùng `sfx.sh` hoặc đường dẫn `.../Scripts/python.exe`.
- `mix.py --only <nhóm> --out <file khác>` làm `qa.py` không tìm thấy report: để đường dẫn mặc định hoặc truyền `--report`.

## Nguồn và giấy phép

- Nhãn CC0 của Openverse **không đủ**: một file Openverse ghi cc0 nhưng trang Freesound ghi CC BY-NC (671565). Luôn
  đọc giấy phép trên chính trang Freesound (`creativecommons.org/publicdomain/zero`) và lưu lại trang.
- Openverse: bỏ `category=music` (trả 0 kết quả). Link HQ preview: `cdn.freesound.org/previews/<id/1000>/<id>_<user>-hq.ogg`;
  id user lấy trong HTML trang.
- Đọc mô tả trên trang: có file "làm bằng tiếng vỗ ngực", "làm bằng miệng", "white noise" (không phải bản thu thật),
  có file có giọng người nói ở giữa. Loại trước khi dùng.
- Không có bản thu CC0 nào là tiếng rang cà phê: tiếng bỏng ngô tách lẻ từng tiếng, nâng cao độ +2 st, cắt bớt 3.5 kHz
  thì nghe giống.
- Bản nhạc chọn tay cũng phải có manifest + dòng `licence_seen` / `licence_confirmed` trong audit.json, nếu không `audit.py` chặn.

- Trang Freesound đã xoá (404, vd. 721774) thì không đọc được giấy phép: bỏ, tìm bản khác.
- Trang Jamendo vẽ giấy phép bằng script nên HTML không có; đọc thẻ `copyright` trong file MP3 Jamendo tự ghi
  (`ffprobe -show_entries format_tags`) và đối chiếu bản ghi Openverse, ghi cả hai vào `licence_seen`.

## Nhạc

- `arrange.py` tự dò ra 127.956 BPM cho bản 100 BPM: ép `--bpm` đúng, xem `residual` và `phase confidence`.
- Ghép theo câu nhạc (đầu câu -> đầu câu), không ghép theo từng ô nhịp lẻ; ghi lý do từng mối nối vào `label`.

## Design và mix

- **Đỉnh muộn**: một số đoạn trim có tiếng nhỏ ở đầu, đỉnh nằm sau 150-500 ms -> qa báo "lands late". Dump
  (`mix --dump`) để xem `attack_ms` / `peak_ms` từng sample, đổi sang nhát khác trong cùng bản thu.
- Tiếng có đầu nhỏ rồi mới "phụp" (bật bếp gas) -> `align: peak` để tiếng chính rơi đúng khung.
- Tiếng liên tục (rót, xóc, đổ hạt) đỉnh muộn là tự nhiên: giữ `align: attack`, ghi `qa_ok` có lý do.
- **Chói**: giọt nước, đá, thìa, tiếng nổ thường vượt dải 2-6 kHz của nhạc 8-14 dB. Hạ gain 4-6 dB và `peq`
  `[3500, 0.9, -4]`; lặp `mix` + `qa` đến khi harshness OK.
- Cùng một sample lặp đều (tiếng chữ in) -> qa báo machine-gun: thêm `pitch: [-0.8, 0.8]` và `jitter_db`.
- Tiếng đầu tiên của phim khi nhạc mở đầu gần im sẽ thành tiếng to nhất phim: hạ mạnh (đổ hạt ở Phin: -10 dB).
- Cảnh kết nhỏ dần làm earshot critique báo "major" (so với phim launch có tiếng chốt). Với phim chậm, êm thì giữ
  nguyên và ghi lý do; muốn chốt thì thêm một tiếng ở khung hình cuối có nghĩa.

- **Video toàn thoại (2026-12-07)**: đưa lớp thoại đã dựng vào làm `ambience` (một bed, `fade_in` vài ms,
  không loop). `qa.py` tính audibility/harshness so với NHẠC, nên khi nhạc nằm -26 dB nó báo "clear" cho tiếng bị
  giọng che hoàn toàn và báo "harsh" cho coin vốn nhỏ hơn giọng. Đo lại trên stem: đỉnh SFX so với `amb.wav` tại
  từng cue, cả dải 1.5-8 kHz. Tiếng pop bật má (~500-1000 Hz) trùng dải giọng: phải lên gần ngang đỉnh giọng
  (+2 st, hp 300) mới nghe được; pop nằm giữa câu nói `earshot timeline` vẫn có thể không tách được.
- Master của real-sound nén 2:1 trên -14 dBFS: với thoại thu ở quán ồn dùng `"no_comp": true` (nén kéo ồn lên).

## Kiểm tra

- `sfxwright avsync` coi cú cắt cảnh là "sự kiện hình". Phim để im chỗ cắt cảnh thì luôn báo LOW_MATCH / LATE.
  Đo khớp bằng `earshot timeline <film> --cues out/qa/cues_sounded.json` (Phin: trung vị 1 ms, tiếng sắc trong ±1 khung).
- Chỉ nhờ Gemini nghe (`earshot llm`, `--yes-upload`) khi người dùng đồng ý tải âm thanh lên.

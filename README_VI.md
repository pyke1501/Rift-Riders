# Rift Riders v0.1.2 • Đèo Gió Cảng

## Chơi trên Windows 10/11 x64

Giải nén **RiftRiders-v0.1.2-Windows-x64.zip** vào thư mục riêng. Mở **RiftRiders.exe**, bấm Enter ở **Đua nhanh**, giữ W trong lúc chờ 3–2–1. Game chạy offline, không cần cài Godot hay cấp quyền quản trị. Tệp EXE đã nhúng dữ liệu. Hãy giữ các thông báo giấy phép kèm theo khi chuyển gói.

Bạn lái xe màu ngọc, áo sọc trắng. Vượt 5 đối thủ trên đường ven biển dài 4.200 m. Về nhất, nhì hoặc ba đều đạt. Mọi lần về đích đều được tính thời gian. Không bắt buộc đánh người.

| Phím mặc định | Thao tác |
|---|---|
| W hoặc ↑ | Giữ ga |
| S hoặc ↓ | Phanh, ưu tiên hơn ga |
| A / D hoặc ← / → | Lái liên tục. Nhả phím trước khi xe vào đúng vị trí để trừ quán tính |
| J / L | Đấm trái / phải, mất 24 thăng bằng |
| U / O | Đạp trái / phải, mất 42 thăng bằng |
| Space | Dùng 50 điểm Lướt gió |
| Esc | Tạm dừng, tiếp tục, lùi một menu. Trong menu chính chọn mục Thoát |
| ↑ ↓ và Enter | Chọn và xác nhận. Dùng ← → để chỉnh âm lượng |
| R hoặc Enter | Đua lại ở kết quả. Trong cuộc đua, chọn Đua lại ở menu tạm dừng |
| F11 | Bật/tắt toàn màn hình |
| F12 | Chụp ảnh PNG vào thư mục hồ sơ. Game lưu nền, bỏ qua nhấn cách nhau dưới 0,25 giây hoặc khi đã có 2 ảnh chờ xử lý |
| F3 | Chỉ khi chạy debug, hiện FPS, tọa độ và vùng đánh |

## Cách vượt và tránh ngã

- Bên trái vạch vàng có xe ngược chiều. Quan sát biển mũi tên, nhả ga hoặc phanh trước cua gắt, đánh lái về phía trong cua. Lề có bụi và làm mất tốc độ.
- Lái sau một tay đua cách 4–14 m, lệch ngang dưới 1,1 m và trên 70 km/h để nạp 30 điểm mỗi giây. Khi thanh đầy một nửa, nhấn Space để bứt tốc 1,4 giây. Giới hạn thông thường 190 km/h, khi tăng tốc 215 km/h.
- Đi song song khi muốn đánh. Nhãn xanh cho biết phím có thể dùng ở vị trí hiện tại. Nếu chỉ hiện U hoặc O thì đấm chưa tới. Đối thủ vẫn có thể rời tầm khi bạn lấy đà. TRÚNG! và tia sáng xác nhận va chạm, BỊ ĐÁNH báo đòn nhận. Hướng dẫn tự cập nhật theo phím bạn đổi. Đấm cần gần hơn, tối đa 1,85 m ngang và 1,15 m dọc. Đạp vươn 2,15 m ngang và 1,30 m dọc nhưng lấy đà lâu hơn. Nhấn từng lần, chờ thu đòn.
- Dấu cam **NÉ !** báo hướng tấn công. Phanh, lách hoặc tăng ga để rời tầm. Sau 3 giây không trúng đòn, thăng bằng hồi dần. Hết thăng bằng hoặc tông trực diện quá mạnh sẽ ngã. Tay đua sẽ chống tay, đứng dậy, dựng, dắt xe và lên yên trong khoảng 3 giây, sau đó được bảo vệ 1,5 giây và không thể tấn công.
- Nếu xe tải chặn trước và có đối thủ bên trái, thử nhả ga nhường họ vượt rồi lách sau, hoặc đạp trái mở khoảng trống. Giữ đủ đường phanh nếu đòn hụt.

## Cài đặt và xử lý sự cố

Mở **Cài đặt** để chọn kích thước cửa sổ 1280×720 hoặc 1920×1080, toàn màn hình theo màn hình hiện tại, hiệu ứng Vừa/Thấp, rung, âm lượng và phím. Ở **Đổi phím**, chọn thao tác, bấm Enter rồi bấm phím mới. Esc hủy, Mặc định khôi phục. Mũi tên được giữ làm phím phụ. Nếu tổ hợp phím bị bàn phím bỏ qua, dùng mũi tên thay WASD hoặc đổi phím đánh.

Hồ sơ ở `%APPDATA%\RiftRiders\profile.cfg`. Kỷ lục là thời gian tốt nhất trên Đèo Gió Cảng, kể cả khi chưa vào top 3. Tắt game trước khi sao lưu hoặc đổi tên hồ sơ để về mặc định. Bản không đọc được được sao chép thành `profile.cfg.bad-…`. Thư mục logs chứa nhật ký. Không cần quyền ghi trong thư mục cài đặt.

Bản 0.1.2 dùng tiếp hồ sơ v1, giữ kỷ lục và bộ phím cũ. Mất tiêu điểm khi đua hoặc đếm ngược sẽ tạm dừng. Chọn Tiếp tục, nhả rồi bấm lại các phím giữ. Nếu hình ảnh giật, thử cửa sổ 720p, hiệu ứng Thấp và cập nhật trình điều khiển OpenGL của máy. Nếu không mở được, kiểm tra Windows x64, giải nén lại từ ZIP nguyên vẹn và xem logs/godot.log. Bản này chưa ký mã. Xác minh SHA-256 với báo cáo trước khi chạy. Không tắt bảo vệ Windows.

## Mở mã nguồn và build lại

Dùng [Godot Standard 4.8 stable và template cùng phiên bản](https://godotengine.org/download/windows/). Giải nén editor, mở **Editor → Manage Export Templates**, cài tệp TPZ chính thức. Nếu dùng editor portable đã chuẩn bị ở workspace, thư mục .sdk/editor_data/export_templates/4.8.stable đã có template Windows. Trong Project Manager chọn Import rồi chọn `game/project.godot`. F6 chạy scene đang mở, F5 chạy game.

Trong PowerShell tại gốc mã nguồn, thay đường dẫn editor nếu cần.

~~~powershell
$env:GODOT_BIN = (Resolve-Path '.\.sdk\Godot_v4.8-stable_win64_console.exe').Path
& $env:GODOT_BIN --headless --path game --import
& $env:GODOT_BIN --headless --path game --script res://tests/run_all.gd
& .\tools\build-win.ps1 -GodotPath $env:GODOT_BIN
~~~

Từ thư mục khác có thể gọi script bằng đường dẫn tuyệt đối. Script tự tìm editor trong .sdk nếu không nhận tham số hoặc GODOT_BIN. Mỗi lượt dùng staging riêng trong .work, chạy test, khởi động scene, kiểm PE32+ x64, PCK và SHA-256 từng mục ZIP. Nếu đã có bản phát hành, bản mới nằm trong thư mục build riêng dưới dist/v0.1.2. Bản mặc định mới ở dist/v0.1.2/Windows-x64. Lệnh `--script res://tests/visual.gd` trong editor độc lập chụp các mốc vào .work/012/720. Thêm `-- --hd` để chụp 1080p. Để chạy cảnh hạng 4 dùng `--path game --script res://tests/duel.gd`, chọn U hoặc J. Cảnh thử chạy tới sau xe tải hoặc va chạm. Dùng `-- --left-kick` để chạy tự động ba cách xử lý. Dùng `& .\tools\test-release.ps1 -Exe .\dist\v0.1.2\Windows-x64\RiftRiders.exe` để đo bản Windows với hồ sơ thử riêng. Thêm `-Capture` để chụp F12 trong một lượt khác.

Xem docs/TEST_REPORT_v0.1.2.md trong gói mã nguồn để biết giới hạn phép đo và các bài đã thử. Mã nằm trong game/sim (đường, lái, AI, va chạm, đua), game/view (mesh, hiển thị, âm thanh), game/main.gd (vòng đời, camera), game/input_map.gd và game/save_store.gd.

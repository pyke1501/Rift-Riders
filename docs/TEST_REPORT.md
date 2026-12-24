# Rift Riders v0.1 • Báo cáo kiểm thử Windows x64

Ngày kiểm thử trên máy 24/12/2026. Windows 11 Home Single Language x64, Ryzen 5 5600H, RAM khả dụng cho hệ thống 24.490.044 KiB, Radeon tích hợp và GTX 1650. Godot Standard 4.8.stable.official.6b1d9928d, Compatibility, OpenGL 3.3.0 NVIDIA 621.47. Log game ghi thiết bị thực tế NVIDIA GeForce GTX 1650. Máy có màn hình 1920×1080. Không dùng Wine.

## Tái hiện

Từ thư mục gốc, dùng PowerShell 7 với editor và template 4.8 stable. Editor và TPZ đã đối chiếu SHA-512 với SHA512-SUMS.txt của bản 4.8-stable. Template debug và release x86_64 trong .sdk/editor_data/export_templates/4.8.stable.

~~~powershell
$env:GODOT_BIN = (Resolve-Path .sdk/*_console.exe).Path
& $env:GODOT_BIN --headless --path game --import
& $env:GODOT_BIN --headless --path game --script res://tests/run_all.gd
& $env:GODOT_BIN --headless --path game --script res://tests/route_check.gd
& $env:GODOT_BIN --path game --script res://tests/visual.gd
& $env:GODOT_BIN --path game --script res://tests/duel.gd -- --left-kick
& .\tools\build-win.ps1
& .\tools\test-release.ps1
~~~

M0 mở được scene bằng editor trên GTX 1650. Lần xuất sớm báo thiếu template. Sau khi bổ sung đúng phiên bản đã xuất được EXE thử và EXE cuối. Script build đã được gọi từ docs, dùng staging riêng và preset Windows Desktop. Kiểm tra MZ, PE AMD64, PE32+, subsystem GUI, đuôi GDPC, đủ bốn mục ZIP và hash nội dung. Không bật console, không ký mã.

## Logic và mô phỏng

| Bài | Kết quả | Quan sát thực tế |
|---|---|---|
| M1 | ĐẠT | Sau khi tăng độ cong cua đầu, xe bỏ lái ra lề tới 5,717 m, mất 21,78 giây cho 600 m. Có đánh lái thử mất 15,93 giây. Mốc 600 m cũng chạy qua với đồ họa. |
| T01 | ĐẠT | 0–100 km/h mất 4,233 giây. Chuyển ngang 3,5 m từ 120 km/h mất 0,750 giây. Đổi hướng, mép ngoài, ga, phanh đồng thời, thả ga và tốc độ tối đa đều qua kiểm tra. |
| T02 | ĐẠT | Mô phỏng nhịp hiển thị 30/60/120 FPS, 1.800 tick. Đều đi được 898,811858 m, chênh 0%. Không dùng bài này để đo FPS thực. |
| T03 | ĐẠT | Hai lần trúng khi đổi mục tiêu trái/phải ở 1,5 m. Còn 76 mỗi bên. Đánh sai phía, lệch dọc 2 m và rời tầm lúc lấy đà đều hụt. |
| T04 | ĐẠT | AI phản công hai đạp và một đấm gây đúng một lần ngã. Hồi xe ở 12,5 m/s, không gây/nhận đòn khi bảo vệ. Trúng lại sau khi hết bảo vệ. |
| T05 | ĐẠT | Đổi thứ tự dọc trong một tick, ghi một va chạm nặng. Tách ngang 1,5 m không chạm, quét cắt ngang có chạm. |
| T06 | ĐẠT | Bám 2 giây nạp 60, lệch 1,2 m không nạp, dùng còn 10. Không cộng dồn và hủy khi ngã. |
| T07 | ĐẠT | Hai xe cắt trong một tick ở 0,005561 và 0,011122 giây. Xe ngã chưa về. 300 tick tạm dừng giữ đồng hồ, boost, đòn, hồi và giao thông. |
| T08 | ĐẠT | 30/30 xe hoàn thành trước 240 giây, không xe kẹt. Chi tiết bên dưới. |
| T09 | ĐẠT | Khởi tạo lại 5 lần không tồn dư boost, đòn, sự kiện hay tăng số xe. Ghi 98,5 rồi 102 vẫn giữ 98,5 khi đọc mới. Hồ sơ sai phiên bản và thiếu trường được lưu bản dự phòng và dùng mặc định. |

### Năm lượt mô phỏng T08

Dùng cùng bộ điều khiển AI cho cả xe số 0, xe này không chủ động đánh. Mỗi dòng ghi số xe, khoảng thời gian về đích của cả đoàn, thời gian xe số 0 có đối thủ trong 14 m dọc trước đích, số lần bắt đầu vào tầm đạp của xe số 0, số tiếp xúc thân xe và đòn trúng toàn đoàn.

| Seed | Đích | Nhanh–chậm (s) | Gần (s) | Vào tầm | Va chạm | Trúng |
|---|---|---|---|---|---|---|
| 42 | 6/6 | 91,93–97,71 | 43,6 | 9 | 14 | 19 |
| 17 | 6/6 | 91,75–96,12 | 66,8 | 5 | 10 | 3 |
| 113 | 6/6 | 91,98–97,04 | 46,7 | 11 | 9 | 4 |
| 915 | 6/6 | 91,76–100,07 | 55,5 | 10 | 7 | 11 |
| 8108 | 6/6 | 91,01–98,56 | 77,1 | 8 | 8 | 9 |

Với lệnh chỉ giữ ga, seed 42, xe vào tầm từ giây 0,33 đến 4,23, đi 321,19 m sau 15 giây, không ngã. Ở phép thử đọc đường với AI lái, khi năm xe ngược chiều còn cách khoảng 150 m, tia từ camera đến độ cao nóc 1,45 m có khoảng cách đứng tối thiểu 1,45–1,48 m so với cao độ tim đường. Phép thử chỉ loại trừ khuất bởi đỉnh dốc. Ở khoảng 1.280 m tia lệch sang phía đá tới 9 m, chưa bảo đảm tầm nhìn 2 giây từ mọi vị trí ngang.

### Tình huống hạng 4

Đã quan sát trực tiếp và tiếp tục từ tạm dừng trong cảnh thử riêng. Ở 145 km/h, Bảo ở bên trái cách 1,5 m ngang và hơn 0,42 m dọc, xe tải ở trước 61 m. Cửa sổ bị mất tiêu điểm lúc thử U bằng tay. Lần chạy lại gửi U vào InputMap từ cảnh thử, trúng đúng một đòn, Bảo còn 58 thăng bằng, d chuyển từ 0 sang −1,46 m. Hạng vẫn là 4. Ảnh [trước](images/decision.png), [lúc trúng](images/kick.png) và [sau](images/decision_after.png) từ viewport Godot. Chưa chơi tay liên tục toàn bộ ba phương án né, phanh và đẩy.

## Sửa lỗi trong quá trình thử

- Tăng độ cong sau khi phát hiện xe bỏ lái vẫn lọt cua S. Đổi lưới xuất phát về hai cột và chạy lại toàn bộ seed.
- Đồng bộ khoảng cách gửi lệnh thử với thời gian cảnh báo dài hơn của AI. Giữ nguyên khóa thu đòn.
- Tách nhãn đối thủ chồng nhau, hạ mặt biển gần cao độ đường, chỉnh camera, giảm vân trời và bổ sung ảnh cú đạp.
- Sửa kiểm tra kiểu và khóa thiếu khi đọc hồ sơ. Chặn build khi Godot báo lỗi dù trả mã 0. Bỏ chạy vòng âm thanh khi headless.
- Loại tick chạy thừa lúc chuyển trạng thái trong trình phát chuỗi phím. Lượt thử EXE trước khi sửa lệch lộ trình, ngã một lần và về 133,835 giây. Không dùng lượt đó để tính kết quả bản cuối.

## Tệp phát hành

| Tệp | Byte | SHA-256 |
|---|---:|---|
| dist/Windows-x64/RiftRiders.exe | 104686320 | `61E0E24968A7E383DDE141D84305BE722C049DE377114F18499D80AF47645B14` |
| dist/RiftRiders-v0.1-Windows-x64.zip | 38883009 | `3DDAAE799D56E39C81D42E66C1F7C7720CAE755B4874DAD53F760FD2C53A89B5` |

Xem [log của bộ test](tests.txt). ZIP nguồn chỉ gồm project, mã, cảnh, âm thanh, thiết lập import, công cụ và tài liệu. Không kèm editor, cache hoặc hồ sơ máy.

## T10 • Windows thật và hiệu năng

**ĐẠT phần chạy độc lập, đua, pause, restart, lưu, mở lại và thoát. CHƯA CHẠY trọn thao tác Alt+Tab bằng tay.** Người dùng dừng Computer Use bằng Esc. Đã thấy game tự chuyển sang tạm dừng khi mất tiêu điểm ở các lượt thử trước. F11 đã chuyển 1280×720 sang 1920×1080 trên EXE thử. Lần mở lại EXE cuối cũng gửi F11 hai lần và trở về cửa sổ.

Đã chép riêng EXE phát hành vào thư mục trống có tên “Kiểm tra bản sạch”. Không có mã nguồn, DLL hay PCK rời ở thư mục đó. tools/test-release.ps1 dùng hồ sơ APPDATA riêng, chạy editor độc lập để sinh danh sách phím trước rồi chạy EXE. Cờ --play-input chỉ đọc sự kiện nhấn và nhả trong input.tsv, gửi qua InputMap. Chuỗi lái do bộ thử sinh theo tick, không phải chơi tay trọn chặng. Không có nút tự lái. Cờ --metrics ghi CSV cục bộ. Lệnh mở game thông thường không dùng hai cờ này.

Menu 720p → cài đặt cửa sổ 1080p → 3–2–1 → tạm dừng 5,22 giây ở 0,1667 giây mô phỏng → tiếp tục → hạng 3/6, 01:31.051, 0 ngã, 0 đòn trúng của người chơi, tốc độ tối đa 215 km/h → R về đếm ngược với 0 giây và hạng 6 → menu → thoát. Lần mở thứ hai đọc lại đúng 91,050786 giây. Script trả mã 0. Ảnh thật [đoàn xe](images/pack.png), [đèo](images/pass.png), [cầu](images/bridge.png), [kết quả](images/results.png).

Đo bằng chênh lệch Time.get_ticks_usec() giữa các lần _process liên tiếp trên Release có hình ảnh 1920×1080, mức Vừa, MSAA 2×. Tính trên 12.972 khung liên tục sau tiếp tục tới ngay trước kết quả. Tổng 91,521 giây thực, trung bình 141,74 FPS, p95 7,703 ms theo hạng gần nhất. Có 7 khung trên 16,67 ms. Các cực đại 242–272 ms trùng các đoạn F12 đọc lại ảnh và ghi PNG đồng bộ, có thể khựng thấy rõ khi chụp. Chưa đo riêng khi tắt ghi ảnh. Đây là số đo vòng lặp game trên máy này, không đo thời gian quét màn hình hay mọi phần cứng.

| Đoạn | FPS TB | p95 ms | Chậm nhất (ms) | Mốc m |
|---|---:|---:|---:|---:|
| Bến cảng | 139,60 | 7,748 | 262,56 | 1,4 |
| Bờ biển | 142,39 | 7,715 | 272,10 | 731,6 |
| Đèo đá | 142,70 | 7,668 | 249,04 | 1659,8 |
| Cầu thép | 142,07 | 7,714 | 242,27 | 2989,6 |
| Dốc về đích | 140,82 | 7,677 | 267,82 | 3837,6 |

Âm thanh dùng các đoạn hiệu ứng đã cắt và xử lý từ một nguồn Sound. Chưa đánh giá riêng toàn bộ phối âm qua loa. Chưa thử trên Windows 10, màn hình siêu rộng hoặc bàn phím có giới hạn nhận nhiều phím.

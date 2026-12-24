# Rift Riders v0.1.1 • Biên bản thử Windows x64

Ngày 24/12/2026. Windows 11 x64, Ryzen 5 5600H, RAM khoảng 24 GB. Godot Standard 4.8.stable.official.6b1d9928d, 60 tick/s, Compatibility. Log EXE xác nhận OpenGL 3.3.0 NVIDIA 621.47, GeForce GTX 1650. Các phép đo mô phỏng và dựng hình được tách riêng.

## Đối chứng và sửa lỗi

Nguồn v0.1 trong workspace khớp ZIP có SHA-256 `06358DF89D278EC68449F3CF001BAF62C4866456503BA94C5800BDBD26DA1DC1`. Thư mục không phải kho Git. Đã giải nén gói chẩn đoán vào .work/011/diagnostics, chạy hai script trên bản sao riêng của v0.1. Baseline T01–T09 đạt. Sau đó chạy regression trước khi sửa, mã thoát 1, có 32 kiểm tra thất bại trong 309. [Log trước sửa](v0.1.1/measurements/red-regression_011.txt) và [sau sửa](v0.1.1/measurements/regression_011.txt). Bộ cuối mở rộng lên 1.247 kiểm tra, không lỗi.

| Hạng mục | v0.1 | v0.1.1 |
|---|---|---|
| U khi giữ, Esc, nhả trong pause, Enter, U mới | pending 0, lần hai −2 | −2 ngay lần đầu |
| Giữ phím xuyên pause | Phải nhả rồi nhấn lại | Vẫn phải nhả rồi nhấn lại |
| Nhãn tại 2 m trái | J / U | U |
| Khi đang thu đòn đã trúng | Còn nhãn tấn công | Ẩn gợi ý, vẫn báo NÉ khi cần |
| Nội suy alpha 0,05 → 0,95 khi pause | Xe chính 0,749336 m, đối thủ 0,704338 m, ô tô 0,239990 m | 0 m cho cả ba và camera |
| FOV khi pause | Lệch 2,523533° | 0° |
| FOV sau 1/6 s, đích cố định, 30/60/144 Hz mô phỏng | 52,909 / 58,982 / 63,723° | 58,982384° ở cả ba nhịp |
| Hai tia đèn/nóc mỗi xe, seed 42 ở 150 m | 10/10 thông | 10/10 thông |

- **main.gd, input_map.gd** nhận nhả phím cả ngoài run, đồng bộ lại trạng thái giữ lúc chuyển mode và xóa lệnh tồn. Test J, L, U, O, Space đủ 100 còn 50, remap K/B/X, WASD và mũi tên, W trong đếm ngược, mô phỏng thiếu key-up khi mất focus. Ảnh thế giới đứng yên khi pause và results, overlay vẫn vẽ. Camera dùng 1−exp(−9,05Δt), rung theo trục phải, trở lại FOV 59° khi đua mới.
- **sim/rider.gd, resolver.gd, race.gd, combat_tuning.gd** dùng chung điều kiện bắt đầu và chọn mục tiêu gần nhất, hòa thì giữ thứ tự danh sách. Chỉ Resolver.strike cộng sát thương. Hai cặp giới hạn tầm chuyển từ Vector2 đơn chính xác sang mảng Float64 vì giá trị 1,15 và 1,30 bị làm tròn xuống ở biên. Giữ giá trị thiết kế 1,85/2,15 và 1,15/1,30 m. Không đổi AI, seed, mô phỏng xe, sát thương, thời gian đòn hay kích thước va chạm.
- **view/overlay.gd** dùng bộ phím hiện tại, đo chữ, nhãn từng bên, ưu tiên né, hai vị trí phản hồi khi trao đổi đòn. Vùng dành cho bảng đếm, timer và HUD được loại khi xếp tên. Thanh đầy báo ĐẦY. Kết quả dừng ở ảnh chụp thứ hạng và ghi Chưa về đích.
- **view/bike.gd, course.gd, sound.gd** hai xương cố định mỗi chi, khuỷu và gối xoay theo đích, găng và giày độc lập, tư thế theo tốc độ, cua, phanh. Test 4 đòn, 58 tick/đòn, sai lệch nắm ghi đông tối đa 0,000002 m. Thêm đĩa phanh, chắn bùn, gân thân, đường viền, đèn, mảng vai và kính mũ, bóng dầm cầu và biển Km. Hiệu ứng tái sử dụng tại điểm trúng. Đếm tín hiệu âm qua hit và received, hai đòn đồng thời phát hai tín hiệu, gọi mix ba lần không lặp. Đây là kiểm tra sự kiện chứ chưa đánh giá bằng tai từng âm qua loa.

## T01–T09 và đối chiếu trace

| Test | Kết quả | Ghi nhận |
|---|---|---|
| T01 | ĐẠT | 0–100 km/h 4,233 s, chuyển 3,5 m trong 0,750 s, bằng v0.1 |
| T02 | ĐẠT | 898,811858 m cho cả ba nhịp render giả lập, sai khác 0% |
| T03 | ĐẠT | Hai phía, 2 đòn trúng hợp lệ. Đánh ngược phía, lệch 2 m dọc hoặc rời tầm đều hụt |
| T04 | ĐẠT | 1 lần ngã sau hai đạp một đấm. Hồi 12,5 m/s, chặn đòn trong thời gian bảo vệ |
| T05 | ĐẠT | 1 va chạm quét khi đổi thứ tự trong tick. Hai xe song song đủ xa không chạm |
| T06 | ĐẠT | Nạp 60 còn 10, không cộng thời lượng, ngã hủy boost |
| T07 | ĐẠT | 0,005561 s trước 0,011122 s. Ngã sát vạch và pause 300 tick đúng quy tắc. Bổ sung kiểm tra transform và FOV ở cả results |
| T08 | ĐẠT | 30/30 xe về trong 91,01–100,07 s trên 5 seed. Seed 42 gần 43,6 s, 9 cửa sổ, 14 tiếp xúc và 19 đòn trúng cả đoàn |
| T09 | ĐẠT | 5 restart sạch, kỷ lục cũ, cấu hình thiếu hoặc sai phiên bản được giữ bản lỗi |
| route_check, trace, main | ĐẠT | Chỉ giữ W mở cửa sổ 0,33–4,23 s. Trace index 5453, hạng 3, 91,0507862253773 s, 0 trúng, 0 ngã. Hai đòn lập lịch của trace vẫn hụt |

[Baseline](v0.1.1/measurements/base-run_all.txt) · [Suite cuối](v0.1.1/measurements/tests.txt) · [Trace](v0.1.1/measurements/trace.txt) · [Route](v0.1.1/measurements/route_check.txt)

## Gợi ý và cơ hội chiến đấu

Đếm mỗi bên mỗi tick cho xe 0 do Pilot lái như field.gd. So sánh nhãn cũ với chính Overlay.key_hint sau lọc trạng thái, cảnh báo, vật chắn và phản hồi. Không dự đoán vị trí sau lấy đà. Tỷ lệ 24,9% cũ là nhãn có phím đấm ngoài tầm, không phải tỷ lệ hụt.

| Seed | Nhãn cũ | Sai đấm cũ | Nhãn mới | Cả hai | Chỉ đạp | Sai đấm mới |
|---|---:|---:|---:|---:|---:|---:|
|42|388|80|347|276|71|0|
|17|91|29|74|45|29|0|
|113|246|58|239|184|55|0|
|915|256|65|229|178|51|0|
|8108|139|47|135|91|44|0|
|Tổng|1120|279|1024|774|250|0|

Tổng 5 seed. Trong từng ô, số đầu là xe 0, số sau là cả đoàn gồm xe 0. Gần là chênh dọc dưới 14 m. Cơ hội là có thể bắt đầu đòn với mục tiêu thật trong tầm đạp, loại xe chắn và trạng thái bận. Đơn vị tick xe, chia 60 để có giây xe. Khoảng được tách tại ranh giới khu vực nên 44 đoạn của xe 0 tương ứng 43 khoảng liên tục. Ghi khu vực tại tick xảy ra sự kiện nên một đòn có thể bắt đầu ở khu vực trước và trúng ở khu vực sau.

| Khu vực | Ra đòn | Trúng | Bị đánh | Gần | Có cơ hội | Số đoạn |
|---|---:|---:|---:|---:|---:|---:|
| Cảng |0/24|0/15|5/15|4860/27191|856/2231|28/108|
| Bờ biển |0/19|0/15|5/15|3797/21866|482/1502|10/56|
| Đèo |0/11|0/10|1/10|5552/23200|160/564|4/34|
| Cầu |0/5|0/3|0/3|2339/12760|20/344|2/17|
| Dốc đích |0/2|0/3|0/3|844/5570|0/269|0/20|

[CSV từng xe, từng seed và độ dài mỗi đoạn](v0.1.1/measurements/sectors.csv) · [Đo HUD và tia](v0.1.1/measurements/audit_011.txt). Xe 0 không chủ động tấn công trong thống kê này. Lượt trúng riêng bên dưới sử dụng InputMap. Khoảng mở đầu AI chỉ dài 11 tick, ngắn hơn lấy đà đạp.

## Ba lượt từ hạng 4

Cùng s=620 m, d=1,5 m, 145 km/h, Bảo ở trái 1,5 m và trước 0,42 m, xe tải ở 681 m. Các phím được gửi qua InputMap trong cảnh thử bằng Godot, không dùng để tự lái khi mở game bình thường.

| Cách thử | Thời gian | s / d xe chính (m) | s tải (m) | Hạng | Ngã | Kết quả |
|---|---:|---:|---:|---:|---:|---|
| Nhả rồi lách trái | 1,817 s | 687,37 / −1,17 |710,07|5|1|Va quệt đầu ở 1,533 s, còn cách tải 26,92 m. Ngã sau lần tiếp xúc thứ hai, chưa vượt |
| U trái rồi lách |2,617 s|728,03 / −0,90|722,87|4|0|Qua tải, trúng 1, bị đánh 1 |
| Tăng ga vượt phải |2,367 s|724,08 / 4,09|718,87|4|0|Qua tải, không tiếp xúc hoặc ăn đòn |

Ở tick 16 tính từ 0, U đưa Bảo từ 100 về 58. Giữ U không lặp. O đối xứng cũng trúng một lần. Phanh với mục tiêu ban đầu cách dọc 1,1 m làm hụt, không tia hoặc chữ trúng. Ca bị xe chắn, cảnh báo khi đang đánh, hai bên trao đổi đòn và xóa hiệu ứng khi restart đều qua. Tại tick trúng, giày cách điểm hiệu ứng cố định 0,307 m và có vệt nối. Sau 1, 3, 6 tick, khoảng cách tới **điểm cũ trên đường** là 0,493 / 1,769 / 3,727 m do xe đang chạy. Đây không phải khoảng cách tới đối thủ đang di chuyển. [Log chi tiết](v0.1.1/measurements/duel.txt).

## Tầm nhìn

Tại 150 m của năm xe ngược chiều seed 42, cả 10 tia từ camera danh định tới đèn và nóc thông. Không phát hiện ô tô khác che trên 10 tia đó. Đặt thử một mesh xe tải giữa mỗi tia nóc và camera phát hiện che ở cả năm trường hợp. Thử thêm 40 tia với d=−4,5 / −1,5 / 1,5 / 4,5 m và 12 tia qua hai đỉnh dốc tại s=345 và 1920 m. Ban đầu 7/52 bị che. Đã lùi cụm đá và cây tại hai đoạn, không thay tim đường. Sau chỉnh còn 4/52 tia thấp 0,78 m bị che ở đỉnh dốc, mọi tia nóc 1,45 m đều thông. Không bảo đảm mọi làn, tư thế hoặc tốc độ. TTC ở vận tốc đo là 2,15–2,36 s, nếu xe đang chạy 215 km/h thì chỉ 1,845–1,993 s. Đã chụp [Thấp](v0.1.1/after/720/visibility_low.png) và [Vừa](v0.1.1/after/720/visibility_medium.png) tại cùng mốc. Hai mức giữ mật độ sương 0,0021, khác MSAA và cự ly cắt.

## T10 • Windows x64 Release

Đã chạy trên máy Windows thật. Dùng đúng EXE v0.1.1, PCK nhúng, trong thư mục chỉ có một file ở đường dẫn có dấu “Kiểm tra bản sạch” hoặc “Đua thử phím”. SHA-256 bản xuất và các bản chép thử trùng nhau. Các lượt đặt APPDATA riêng dưới .work, không dùng hồ sơ người chơi thật.

**Điều khiển trực tiếp cửa sổ Windows qua Computer Use, tắt --play-input.** Phiên đầu hết thời gian tại menu, không dùng làm bằng chứng. Trong phiên sau đã chuyển bằng Alt+Tab khi đua, đưa game về trước và thấy [Tạm dừng](v0.1.1/after/release/alt_tab.png). Thời gian đứng tại 0,300 s trong 1.515 khung hình, sau đó tiếp tục bằng Enter. Đã thử thêm khi đang đua, chọn Đua lại, rồi chuyển cửa sổ khi hiện số 3. Log có count 114 khung → pause 1.000 khung ở thời gian 0 → count 318 khung → run. Không tự tiếp tục khi quay về. [Các lần đổi trạng thái](v0.1.1/measurements/desktop.csv). Phiên này kết thúc bằng giới hạn số khung hình.

Chạy thêm một phiên trực tiếp. F11 mở toàn màn hình và F11 lần nữa trở về cửa sổ. Alt+Tab trong cuộc đua, quay lại, Enter, bấm U đúng một lần. Quan sát thấy chân trái duỗi ở đồng hồ 5,150 s, không có mục tiêu trong tầm. Esc → Thoát, mã thoát 0 ở khoảng khung 4.937, trước giới hạn 11.500. Đây là kiểm tra qua giao diện Windows bằng công cụ, chưa có người chơi thử bằng bàn phím vật lý hoặc lái tay trọn chặng.

**EXE phát lại phím.** Hai lượt trace riêng kiểm tra mở hồ sơ v1 do v0.1 tạo với kỷ lục 98,125 s, K thay U và âm lượng 4. Cả hai về hạng 3 sau 91,0507862253773 s, 0 trúng, 0 ngã. Đua lại trở về đếm ngược ở thời gian 0, quay về menu và thoát. Mở lại nhận kỷ lục mới, còn K và âm lượng 4. Không phát hiện lỗi script trong log. InputPlayback có thể tự tiếp tục sau 90 tick khi mất tiêu điểm ngoài lịch, không dùng các lượt này để kết luận Alt+Tab.

Ca riêng [U đầu tiên](v0.1.1/measurements/first_U.csv) đang giữ W, bấm U rồi Esc ở tick 47, nhả U và W trong pause, Enter, bấm lại W và U một lần. Hits từ 0 ở 0,783 s lên 1 ở 2,033 s, không lặp dù giữ U 65 tick. [Ảnh EXE lúc hai bên đánh trúng](v0.1.1/after/release/first_U.png).

## Đo thời gian dựng hình

1920×1080 Vừa, MSAA 2×. Hai lượt dùng cùng tệp lệnh sau khi loại các dòng F12. Chỉ tính khung ở mode run theo khoảng thời gian thật giữa hai lần _process, dùng bộ đệm ghi CSV, không flush từng khung trong run. FPS tính bằng số khung chia tổng thời gian. p95 lấy mẫu ở vị trí làm tròn lên 95% trong dãy đã sắp xếp. Từng đoạn đường có số liệu CSV.

| Lượt | Khung | Giây đo | FPS | p95 (ms) | >16,67 ms | Đỉnh (ms) | Vị trí (m) |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Không F12](v0.1.1/measurements/clean.csv) | 13.116 | 91,1154 | 143,949 | 7,805 | 3 | 30,633 | 284,09 |
| [Có F12](v0.1.1/measurements/capture.csv) | 12.996 | 91,6732 | 141,764 | 7,687 | 7 | 264,720 | 3.837,65 |

Lượt không F12 có thêm một lần ngắt tại 80,967 s. Không tính thời gian pause. Sáu đỉnh 250,6–264,7 ms trong lượt chụp trùng các mốc F12. Cả hai lượt có khung chậm ở khoảng 284–285 m. Chưa xác định nguyên nhân ở đó. F12 vẫn có thể gây khựng. Đây là hai lượt trên một máy, không đủ để kết luận cải thiện FPS so với 141,74 của v0.1.

## Ảnh và cách chạy lại

Ảnh bằng Godot Standard chạy script đồ họa độc lập từ mã nguồn, không dùng headless hoặc nhấn Play trong giao diện editor. Đã kiểm tra lại các khung bị che bởi menu khi mất focus. visual.gd và duel.gd cho 22 ảnh mỗi độ phân giải. Tệp thử tách khỏi bản xuất. Thư mục release chứa ảnh F12 từ chính EXE.

| Mốc | v0.1 | v0.1.1 • 720p | v0.1.1 • 1080p |
|---|---|---|---|
| Menu | [Cũ](v0.1.1/before/menu.png) | [Mới](v0.1.1/after/720/menu.png) | [Mới](v0.1.1/after/1080/menu.png) |
| Hạng 4 | [Cũ](v0.1.1/before/decision.png) | [Mới](v0.1.1/after/720/decision.png) | [Mới](v0.1.1/after/1080/decision.png) |
| Đạp trái | [Cũ](v0.1.1/before/kick.png) | [Mới](v0.1.1/after/720/kick.png) | [Mới](v0.1.1/after/1080/kick.png) |
| Kết quả | [Cũ](v0.1.1/before/result.png) | [Mới](v0.1.1/after/720/results.png) | [Mới](v0.1.1/after/1080/results.png) |

Chuỗi va chạm ở 1080p có ảnh [tick trúng](v0.1.1/after/1080/hit_0.png), [+1](v0.1.1/after/1080/hit_1.png), [+3](v0.1.1/after/1080/hit_3.png) và [+6](v0.1.1/after/1080/hit_6.png).

Dùng Godot 4.8 Standard và export template cùng phiên bản như README. tools/build-win.ps1 kiểm mã thoát của runner hồi quy và các bài kiểm tra trước khi xuất. tools/test-release.ps1 yêu cầu chỉ rõ EXE. Nếu build lại, thay đường dẫn dưới đây bằng đường dẫn mới mà lệnh build in ra.

~~~powershell
$exe = (Resolve-Path '.\dist\v0.1.1\Windows-x64\RiftRiders.exe').Path
Get-FileHash -LiteralPath $exe
& .\tools\test-release.ps1 -Exe $exe
& .\tools\test-release.ps1 -Exe $exe -Capture
& .\tools\test-first-kick.ps1 -Exe $exe
~~~

Muốn đối chiếu kỷ lục cũ như trên, truyền thêm -TestProfile trỏ đến bản sao hồ sơ thử K và âm lượng 4. Khi thử Alt+Tab mở EXE bình thường, tắt phát lại.

## Gói bàn giao

- dist/v0.1.1/Windows-x64/RiftRiders.exe • SHA-256 D315AD2718C7E5BCCFA2B84982AE0D5C6A0C83D15693621F0992A5F54FDD0B73
- dist/v0.1.1/RiftRiders-v0.1.1-Windows-x64.zip • SHA-256 FBD0D0B9916B23BB1C4CF87AF801B2A3E749A746D9F413499DA6341F91E4E13C
- dist/v0.1.1/RiftRiders-v0.1.1-Source.zip gồm game, tools, docs, hướng dẫn và giấy phép. SHA-256 cả ba tệp nằm trong SHA256SUMS.txt cạnh hai gói ZIP.

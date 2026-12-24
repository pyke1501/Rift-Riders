# Rift Riders v0.1.2 • Kiểm thử ngày 24/12/2026

Godot Standard 4.8.stable.official.6b1d9928d, Compatibility, Windows x64, GeForce GTX 1650. Đường 4.200 m, 60 tick/s, Đua nhanh seed 42. Tách mô phỏng headless, cảnh QA chạy đồ họa, EXE phát lại phím và điều khiển trực tiếp cửa sổ. Đơn vị khoảng cách là mét. 1 tick bằng 1/60 giây.

## Đối chứng v0.1.1

Không có .git hoặc gói QA v0.1.1 trong workspace. Đối chiếu game và tools với ZIP nguồn v0.1.1 khớp từng byte. Chạy trên bản sao dưới .work/012/base, hồ sơ riêng. Import và tám script đều trả 0, không có lỗi script. [T01–T09](v0.1.2/measurements/base-run_all.txt) không lỗi, T08 đủ 30/30. [Hồi quy](v0.1.2/measurements/base-regression_011.txt) 1.247/1.247. [Trace](v0.1.2/measurements/base-trace.txt) hạng 3 trong 91,050786 s, 0 hit, 0 ngã. [Audit](v0.1.2/measurements/base-audit_011.txt) 774 nhãn cả hai và 250 chỉ đạp, 0 gợi ý đấm sai. Đã chạy pause_011, stats_011, route_check, duel. 22 ảnh đối chứng mỗi kích thước từ visual.gd và duel.gd với --left-kick.

Đã đọc RECOVERY_VI.md, đối chiếu và áp dụng riêng các thay đổi GDScript của recovery.patch trong gói Recovery. Không lấy project.godot, preset hay script đóng gói từ gói này. Đối chiếu mã sau sửa xác nhận giữ nguyên Road, Pilot, BikeTuning, CombatTuning, cài đặt, InputMap, InputPlayback, Course và âm thanh. Không thêm cơ chế chơi hoặc đổi AI.

## Ngã, dựng xe và trở lại đường

- sim/rider.gd lưu hướng, tốc độ, độ nghiêng trước khi ngã. Sát lề chọn phía trong. sim/resolver.gd giữ tìm chỗ cũ và ghi độ lệch hình khi đổi chỗ. Vị trí mô phỏng chuyển ngay. Camera và xe bù dần trong 0,36 s, kể cả lúc hết bảo vệ.
- view/recovery_pose.gd tính góc xe và tư thế hông riêng theo thời gian mô phỏng và alpha. Chống tay → trượt → đứng → tới xe → dựng → dắt → lên yên. Hai tay giữ hai điểm khi dựng, đổi tay khi dắt. Hai chân dùng IK xương cố định. Xe dắt tiến khoảng 0,45 m trong hệ tọa độ hiển thị. Không cộng quãng đường đua. main.gd đổi hướng nhìn theo người, giữ chân trời, overlay.gd báo từng pha và bảo vệ.
- view/bike.gd và livery.gd dùng đuôi thể thao vát, đuôi ngắn pô lệch và đuôi ngang đèn đôi. Cặp xe tương ứng là Bạn/Lam, Kha/Bảo, Yến/Vũ. Mỗi bộ có điểm đỡ, yên sau và quỹ đạo vắt chân theo độ cao đuôi. Giữ trục bánh, tay nắm và gác chân. Bổ sung vân lốp, gắp, viền yên, đèn phanh, ống xả, khe gió gáy, sọc mũ, vai và áo. Dùng chung bóng và vật liệu, bỏ các chi tiết nhỏ ở mức Thấp.
- Đã phát hiện tiếp đất sai tới 16,8 mm với pô một bên trong bản thử. Sửa bằng các đỉnh ngoài thấp nhất của mesh mỗi phía kết hợp điểm tựa lốp. Không nới ngưỡng kiểm tra.

| Phép đo | v0.1.1 | v0.1.2 |
|---|---:|---:|
| Bước hông cục bộ lúc lên yên | 1,439225 | 0,000017 |
| Tick ẩn trong 270 tick | 30 | 0 |
| Nghiêng tại 3,0 s | 1,32 rad | 0 |
| Dịch hông cục bộ lớn nhất trong cả chuỗi | 1,439225 | 0,138866 |
| Dịch hông thế giới lớn nhất tới tick 182 ở bốn cảnh mới | — | 0,211985 |

[Probe trước](v0.1.2/measurements/base-mount_probe.txt) · [Probe sau](v0.1.2/measurements/mount_probe.txt) · [Tiếp đất](v0.1.2/measurements/recovery_check.txt) · [Sáu xe](v0.1.2/measurements/fleet_012.txt)

180 tick còn trong tư thế ngã, tick 181 trả RIDING, 12,5 m/s trước ga và bảo vệ 1,5 s. Sáu tổ hợp thân xe và phía ngã có sai lệch tay khi nâng dưới 0,000001 m. Điểm thấp nhất dưới mặt phẳng tiếp tuyến 0,723 mm. Khi lái không ra đòn bằng tay đó, sai số tay nắm dưới 0,002 m. Kiểm tra tâm khớp, khoảng cách mắt cá tới trục pô và khoảng hở ước tính với đuôi khi vắt chân, nhỏ nhất 3,78 cm. Đây là kiểm tra theo điểm và thể tích gần đúng, chưa chứng minh mọi tam giác đều không xuyên nhau.

Ca logic gồm hết thăng bằng do đấm và đạp, đang boost và ra đòn, tông tải, va liên tiếp, hai xe cùng ngã, sát lan can, chỗ hồi bị chắn, đổi chỗ khi hết guard. Chỗ bị chắn buộc lùi 6 m trong mô phỏng và bù 6 m trên hình. Khi hết bảo vệ có ca dời 3,5 m ngang. Chuyển làn lớn có thể vẫn nhanh. Cảnh s=120, 1825, 3010 và 4199,4 m kiểm pause, không tự qua đích khi ngã, restart. Kiểm riêng mất focus bằng thông báo, results và về menu khi đang ngã.

### Bằng chứng hình ảnh

[Dàn sáu xe không tên](v0.1.2/after/recovery/lineup.png) · [Bám 5 m](v0.1.2/after/recovery/follow_5.png) · [Bám 15 m](v0.1.2/after/recovery/follow_15.png) · [Menu cũ](v0.1.2/before/720/menu.png) · [Menu mới](v0.1.2/after/720/menu.png) · [Xuất phát](v0.1.2/after/1080/pack.png) · [Cầu](v0.1.2/after/1080/bridge.png)

[Ngã](v0.1.2/after/recovery/pose_039.png) · [Đứng](v0.1.2/after/recovery/pose_073.png) · [Nắm xe](v0.1.2/after/recovery/pose_101.png) · [Dựng](v0.1.2/after/recovery/pose_116.png) · [Dắt](v0.1.2/after/recovery/pose_127.png) · [Vắt chân](v0.1.2/after/recovery/pose_141.png) · [Bảo vệ](v0.1.2/after/recovery/pose_159.png)

[12 cảnh quay](v0.1.2/measurements/reel.txt) từ viewport Godot, tổng 1.728 khung ở 24 FPS. Mỗi đoạn 12 giây gồm ngã trái 1× trong 4 giây rồi ngã phải 0,5× trong 8 giây. Thứ tự ba kiểu xe như trên, Vừa nhìn sau trong 36 giây đầu rồi Thấp nhìn chéo trong 36 giây tiếp. Không phát hiện đầu, hông, hai bàn chân hoặc gốc thân xe ra ngoài khung. Cảnh quay chủ động kích hoạt ngã và bỏ giao thông để quan sát. Góc quay và tốc độ chậm chỉ có trong tests. Không phải video quay trực tiếp người lái.

## Hiệu ứng và âm thanh

[Trước sửa](v0.1.2/measurements/red-impact_012.txt) bài mới trả 1 với 92 lỗi. [Sau sửa](v0.1.2/measurements/impact_012.txt) trả 0. Resolver lưu ID nạn nhân và tọa độ cục bộ bên cạnh hit_point lịch sử. main.gd đặt transform mọi xe trước khi tạo tư thế. Bike nhận đúng xe bị đánh, khóa sự kiện theo ID người đánh và số đòn, dùng lại mesh. Hiệu ứng tồn tại dưới 0,13 s, vệt chỉ khi dài tối đa 0,45 m và tuổi dưới 0,05 s. Không dùng animation để tính hit.

| Tick so với lúc U trúng Bảo | Giày tới điểm cũ ở v0.1.1 | Giày tới điểm lịch sử ở v0.1.2 | Giày tới sườn đang chạy | Vệt mới |
|---|---:|---:|---:|---:|
| 0 | 0,307 | 0,307 | 0,307 | 0,307 |
| +1 | 0,493 | 0,432 | 0,395 | 0,395 |
| +3 | 1,769 | 1,636 | 0,583 | tắt |
| +4 | 2,421 | 2,259 | 0,679 | tắt |
| +6 | 3,727 | 3,519 | 0,869 | tắt |

[+3 cũ](v0.1.2/before/720/hit_3.png) · [+3 mới](v0.1.2/after/720/hit_3.png) · [+4 mới](v0.1.2/after/1080/hit_4.png) · [Đòn U trong EXE](v0.1.2/after/release/first_U.png)

Khoảng hở ở biên tầm arcade vẫn tồn tại. Chớp bám sườn thay vì kéo chân dài. Kiểm hai phía, hai loại đòn, alpha 0,25 và 1, giữ đúng một hit và tín hiệu âm. [Duel](v0.1.2/measurements/duel.txt) trúng tick 16, Bảo còn 58, giữ U không lặp. Đạp đối xứng, phanh hụt, chắn xe, cảnh báo né, trao đổi đòn và restart đều qua. Chưa thẩm âm bằng tai.

## Nhịp giao tranh và độ trễ

[27 lượt](v0.1.2/measurements/final-windows_012.txt) gồm Pilot 0 ở 42, 17, 113, 915, 8108 và 1001–1020, một trace 42 và một lượt chạy lại phím từ input.tsv qua InputMap. Không có người chơi thật. Pilot xe 0 giữ tham số aggression bằng 0. Số lần bị đánh dưới đây tính cho xe 0. Tick có cơ hội nghĩa là có thể bắt đầu đạp, có mục tiêu và không bị xe cản. Đếm một lần mỗi tick dù đủ cả hai phía. Khoảng liên tục trong CSV tách theo phía, ID mục tiêu và khu vực. Đổi mục tiêu là đổi ID ngay tick liền kề trên cùng phía. Không có lần đổi trực tiếp trong mẫu này.

| 25 lượt Pilot | Lượt không có cơ hội | Số khoảng | Tick hợp lệ | Tick thấy nhãn | Tick báo né | Đòn ra / trúng / nhận | Chuỗi nhãn dài nhất |
|---|---:|---:|---:|---:|---:|---:|---:|
| Cảng | 0 | 128 | 4.362 | 3.023 | 1.413 | 0 / 0 / 24 | 81 |
| Bờ biển | 5 | 39 | 1.502 | 981 | 382 | 0 / 0 / 15 | 106 |
| Đèo | 11 | 25 | 1.159 | 767 | 288 | 0 / 0 / 9 | 75 |
| Cầu | 17 | 15 | 435 | 281 | 144 | 0 / 0 / 4 | 70 |
| Dốc đích | 17 | 17 | 563 | 362 | 144 | 0 / 0 / 6 | 45 |

Từ 2.850 m, 13/25 lượt không có cơ hội, 7/25 có nhãn cùng mục tiêu và bên đủ 16 tick. Trace 42 có 23 tick trên cầu và 48 tick ở dốc đích, nhãn dài nhất 15 tick. Phát lại phím cho cùng số liệu. Trong lần đầu, hàm _input của SceneTree thử không nhận lệnh tức thời như Node. Đã chuyển sự kiện vào Controls.receive sau flush trong script thử và kiểm lại đủ 27 lượt. Không đổi mã nhận phím của game.

[CSV theo khu vực](v0.1.2/measurements/windows.csv) · [Từng khoảng và đối thủ](v0.1.2/measurements/spans.csv) · [798 thử nghiệm](v0.1.2/measurements/reaction.csv)

Mỗi lần bắt đầu nhãn mới, tạo ba nhánh cùng trạng thái (gồm thời gian, tiếp xúc, đối thủ và RNG), gửi lệnh đạp bên đó sau 0/6/12 tick. Không tạo nhánh mới chỉ vì đi qua ranh giới khu vực. Nếu mục tiêu không còn hợp lệ trước nhấn, ghi lý do riêng. Sau nhấn dùng Resolver thật, theo dõi hết pha hiệu lực. Kết quả bấm thử không đưa vào lượt chuẩn.

| Pilot cả chặng | Đúng mục tiêu | Trúng xe khác | Ra khỏi tầm trước nhấn | Bận trước nhấn | Bị ngắt | Hụt sau lấy đà | Bị chắn |
|---|---:|---:|---:|---:|---:|---:|---:|
| Ngay | 150 | 3 | 0 | 0 | 3 | 96 | 0 |
| 6 tick | 127 | 1 | 15 | 1 | 1 | 107 | 0 |
| 12 tick | 111 | 2 | 67 | 1 | 1 | 70 | 0 |

Ở 32 lần nhãn mới cuối chặng, số trúng đúng mục tiêu của Pilot là 20 / 17 / 16. Cùng cách thử ở trace có 7 nhãn cuối chặng, không lần nào trúng. Trên toàn trace, mỗi mức có 2/14 lần trúng. Không có ca bị chắn tự nhiên trong 798 nhánh. Kiểm tra có xe chắn ở duel. Khác biệt lớn giữa hai cách lái chưa đủ để tăng độ hung hăng. Chưa có ba lượt người thật chạy sạch, chủ động đánh và bám gió vượt cuối chặng.

## Tầm nhìn

[Audit cũ](v0.1.2/measurements/audit_011.txt) cho 10/10 tia danh định thông và 4/52 tia thấp bổ sung bị che. Giữ nguyên tim đường và trang trí. Script crest_012 thử 4 tình huống × 3 đường chạy × 12 mốc × 2 mức đồ họa. Tốc độ tham chiếu 215 km/h giữ cố định để so sánh, không phải lượt chạy hết boost thật. Ba đường là cùng làn, giữ độ lệch và nội suy chuyển vào làn đối diện trong 1,28 s. Hai xe có nguy cơ giao nhau nếu khoảng cách ngang ở thời điểm gặp không quá nửa tổng bề rộng. Quỹ đạo kiểm tra là giả định hình học, không khẳng định mọi chuyển làn đều thực hiện được bằng tay.

TTC = (chênh dọc − nửa tổng chiều dài) / vận tốc khép khoảng cách. Xe tải 104 có chiều dài 7,8 m, xe máy 2,1 m. Ngoài hai tia quy ước giữa xe cao 0,78/1,45 m, đo tới hai đèn trước, góc kính cabin và đỉnh thùng theo mesh. Kiểm vật tĩnh, mesh ô tô khác và trường nhìn riêng. Kiểm sương bằng ảnh có và không sương trong cảnh thử.

- s=262,5, d=4,5, đối diện cách 165 m. Hai tia giữa xe bị che, khoảng hở 160,05 m, TTC 2,059 s. Khác làn, cùng làn chỉ che tia thấp. Ở s=256,53 cùng làn, hai tia giữa xe khuất nhưng bốn tia tới cabin và thùng đều thông.
- Seed 17, s=1.313,115, d=−1,019. Khoảng hở 157,832 m, TTC 1,992 s. Hai tia quy ước khuất nhưng hai đèn thật và hai góc kính đều thông. Dời về d=−3,5 thông cả hai tia giữa xe. Giữ độ lệch không có giao ngang, chuyển làn thì có.
- Từ s=1.845, d=−4,5 sau 0,35 s tại s=1.865,9, cả hai tia giữa xe bị cột che ở hai quỹ đạo có chồng ngang. TTC còn 1,516 s, cả sáu tia bổ sung vẫn thông. Vì vậy không dời cột chỉ để giảm số tia lỗi.

Trong 288 mẫu có 38 mẫu che cả hai tia giữa xe, 6 mẫu đang chồng ngang. Không ghi nhận xe khác che hai tia hoặc tâm cao 1,45 m ngoài khung. Hai đường chạy và hai mức đồ họa có thể trùng tọa độ. Không suy ra xác suất va chạm từ tỷ lệ này.

## T01–T09 và các ca bổ sung

[Nhật ký bộ chính](v0.1.2/measurements/tests.txt) · [Regression 011](v0.1.2/measurements/regression_011.txt) · [Trace](v0.1.2/measurements/trace.txt) · [Tạm dừng](v0.1.2/measurements/pause_011.txt) · [Scene](v0.1.2/measurements/scene.txt)

| Bài | Kết quả v0.1.2 |
|---|---|
| T01 | 0–100 km/h 4,233 s. Chuyển làn 0,750 s |
| T02 | Cả ba nhịp đạt 898,81185768 m |
| T03 | Hai phía, 2 đòn trúng |
| T04 | 1 lần ngã, trả 12,5 m/s |
| T05 | 1 va chạm quét |
| T06 | Năng lượng từ 60 về 10, ngã hủy boost |
| T07 | Thứ tự 0,005561 và 0,011122 s |
| T08 | 30/30 về đích, seed 42 giữ 9 cửa sổ, 14 tiếp xúc, 19 hit cả đoàn |
| T09 | 5 restart, đọc kỷ lục và xử lý bản lưu lỗi |
| regression_011 | 1.247 kiểm tra, không lỗi. Phím đổi K/B/X, nhãn chỉ đạp, pause và results không trôi |
| trace, audit, stats, route, scene | Không lệch trace chuẩn, HUD 774/250, 0 đấm sai, 10/10 tia danh định thông |

## F12 và kiểm tra hiệu năng Windows

Đo thử trên bản sao mã nguồn cũ, tách save_png thành mã hóa cùng luồng rồi ghi riêng. Ba mẫu 1080p tốn 6,54–6,76 ms chờ khung, 7,88–12,53 ms đọc, 220,42–244,02 ms mã hóa và 0,94–2,21 ms ghi. [Số đo đồng bộ](v0.1.2/measurements/old-timing.txt). Bản v0.1.1 trước đây ghi đỉnh 264,72 ms có F12, 30,633 ms không F12 trên máy này.

main.gd nhận Image sau frame_post_draw trên luồng chính. view/capture_queue.gd chỉ đưa Image độc lập, tên và số đo sang worker. Giới hạn tổng cộng hai ảnh, bỏ nhấn cách nhau dưới 250 ms, tên có thời gian và số thứ tự, kiểm lỗi ghi, chờ worker khi thoát. Test nhanh nhấn dồn, hàng đợi và đóng ứng dụng trong fleet_012. Không cưỡng bức sự cố đầy đĩa trên máy người dùng.

Ba cặp EXE 1920×1080 Vừa, MSAA 2×. Đối chiếu tệp lệnh sau khi bỏ F12. Tính khung mode run, không tính menu và pause. FPS là số khung chia tổng thời gian giữa các _process. p95, p99 lấy hạng làm tròn lên. Dùng CSV có bộ đệm, không flush trong run. Đây là số đo khi làm việc trên máy Windows có thể có tác vụ nền, gồm một số kiểm thử headless. Các lượt đồ họa được tách khỏi lúc quay video.

[Số đo từng lượt](v0.1.2/measurements/performance.csv) · [Từng lần F12](v0.1.2/measurements/f12.csv) · [Khung vượt 16,67 ms](v0.1.2/measurements/slow.csv)

| Cặp | F12 | Khung | FPS | p95 ms | p99 ms | Đỉnh ms | Vị trí đỉnh m | >16,67 ms | Đỉnh gần 285 m, ms |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | Không | 13.116 | 143,979 | 7,666 | 7,915 | 32,465 | 284,09 | 1 | 32,465 |
| 1 | Có | 13.114 | 143,976 | 7,679 | 8,036 | 35,101 | 285,02 | 1 | 35,101 |
| 2 | Không | 13.112 | 143,978 | 7,687 | 8,032 | 35,886 | 285,02 | 2 | 35,886 |
| 2 | Có | 13.106 | 143,859 | 7,759 | 8,197 | 51,377 | 285,02 | 7 | 51,377 |
| 3 | Không | 13.105 | 143,917 | 7,796 | 8,166 | 66,009 | 3.158,44 | 2 | 32,664 |
| 3 | Có | 13.112 | 143,934 | 7,674 | 8,065 | 31,201 | 284,09 | 5 | 31,201 |

Đọc cả 30 PNG, đối chiếu kích thước và mode theo frame_id. Mỗi lượt có 1 menu 720p, 1 đếm, 1 pause, 6 chạy, 1 kết quả ở 1080p sau đổi cài đặt. Với 18 mốc khi đua, trung vị chờ khung 6,681 ms, đọc GPU 7,999 ms, mã hóa nền 248,019 ms và ghi 1,218 ms. Đỉnh khung trong cửa sổ ±2 quanh từng F12 từ 14,371 đến 18,383 ms, trung vị 14,941 ms. Bốn lần trên 16,67 ms. GPU readback vẫn đồng bộ. Sáu lần đi qua 284,09 hoặc 285,02 m đều chậm, xa mốc F12. Dùng vùng 280–290 m để không bỏ lần nhảy qua 285,00 m. Chưa xác định nguyên nhân đỉnh tại đây hoặc 3.158,44 m.

## T10 trên Windows

- EXE phát hành trong thư mục sạch có dấu, mỗi lượt chỉ chép một EXE có SHA-256 trùng bản xuất. Tách APPDATA. Các lượt trace dùng bản sao hồ sơ v1 từ bản cũ với 98,125 giây, K thay U và âm lượng 4. Kết quả 6/6 hạng 3, 91,050786 s, 0 hit, 0 ngã. Năm lượt có xác nhận mở lại giữ kỷ lục mới, phím và âm lượng. Lượt không F12 của cặp 2 ghi đầy đủ race.csv qua kết quả, đua lại và về menu trước khi phiên Windows ngắt lúc mở lại, không tính mở lại lượt này. Lần thử trước ba cặp đã dừng do script còn tìm chuỗi phiên bản 0.1.1. Đã sửa test-release.ps1 lấy phiên bản từ project.godot và bỏ lượt đó khỏi bảng.
- test-first-kick.ps1 chạy riêng qua -Exe, giữ U, nhả trong pause, tiếp tục, nhấn lại một lần từ 0,783 đến 2,033 s đạt đúng 1 hit. [Nhật ký](v0.1.2/measurements/key.txt). Không dùng --play-input để kết luận về Alt+Tab.
- [Video MP4](v0.1.2/after/recovery/RiftRiders-Recovery.mp4) dùng chính khung JPEG từ Godot, không âm thanh. Đã giải mã kiểm tra 1.728/1.728 khung, 1280×720, 72 giây.

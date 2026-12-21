# Kịch bản demo BlogApp trên AWS

10 video trong `D:\demo` theo thứ tự trình chiếu. Mốc tính từ đầu từng tệp, làm tròn đến giây. Cột giữa nêu nội dung cần chỉ trên màn hình. Cột cuối là lời thuyết minh và cách đọc kết quả.

Các PR và thao tác thay đổi dữ liệu là diễn biến đã quay trên dev. Khi thuyết trình chỉ phát lại video. Clip 03 và 07 mỗi clip có hai phần. Phép đo HTTPS nằm trong 03.2. Thư mục không có tệp riêng cho 01, 06, 10 và 11.

- [02 - CI-CD và GitOps End-to-End](#clip-02) · 12:38
- [03.1 - Blue-Green Deployment thành công - Kiểm tra Green](#clip-03-1) · 04:13
- [03.2 - Blue-Green Deployment thành công - Promote và kiểm tra chuyển lưu lượng](#clip-03-2) · 05:36
- [04 - Blue-Green Deployment thất bại tự động - Automatic Abort](#clip-04) · 14:12
- [05 - Manual Abort và Git Revert](#clip-05) · 13:47
- [07.1 - Auto Scaling toàn hệ thống - Tăng tải và mở rộng](#clip-07-1) · 13:14
- [07.2 - Auto Scaling toàn hệ thống - Giảm tải và thu hồi worker](#clip-07-2) · 06:40
- [08 - Observability End-to-End](#clip-08) · 09:59
- [09 - Alerting và Incident Response](#clip-09) · 03:56
- [12 - RDS Point-in-Time Recovery](#clip-12) · 16:56

<a id="clip-02"></a>
## 02 - CI-CD và GitOps End-to-End

**Câu hỏi mở đầu**  Thay đổi mã nguồn đến được cụm dev bằng cách nào?

Mở BlogApp và ghi nhận bản đang phục vụ trước PR #28.

**Trình tự trên màn hình**  GitHub Actions → GHCR → PR GitOps #85 → Argo CD → Rollouts

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:05 | CI/CD và GitOps | Từ một thay đổi trên GitHub đến phiên bản Green trong Kubernetes, BlogApp trải qua những bước kiểm tra nào? |
| 00:05–00:12 | Bản đang chạy | Lần đăng nhập đầu bị từ chối. Sau khi đăng nhập thành công, người dùng có thể xem các bài viết gần đây. |
| 00:12–00:18 | Bản đang chạy | Đây là giao diện trước khi cập nhật. Ta sẽ tạo một bài viết để kiểm tra phiên bản đang phục vụ. |
| 00:18–00:25 | Bản đang chạy | Nhập tiêu đề và nội dung, rồi chọn Create Post. Bài “test demo” xuất hiện trong danh sách bài viết. |
| 00:25–00:32 | Bản đang chạy | Mở phần bình luận dưới bài vừa tạo. Thao tác này kiểm tra thêm chức năng tương tác với bài viết. |
| 00:32–00:39 | Bản đang chạy | Bài viết vẫn xuất hiện dưới tên người đăng. Nút View Comments mở danh sách bình luận của bài đó. |
| 00:39–00:46 | Bản đang chạy | Các thao tác trên ghi nhận trạng thái ban đầu của BlogApp. Tiếp theo, kiểm tra phiên bản đang chạy trong cụm dev. |
| 00:46–00:52 | Trạng thái ban đầu | Argo CD hiển thị Healthy và Synced. Ứng dụng hoạt động tốt và cấu hình đang khớp với Git. |
| 00:52–00:59 | Trạng thái ban đầu | Argo Rollouts hiển thị phiên bản hiện tại của từng dịch vụ. Các thẻ BlueGreen cho biết mỗi dịch vụ hỗ trợ chạy hai bản song song. |
| 00:59–01:07 | Kết nối cụm dev | Lệnh aws ssm start-session mở phiên làm việc trên máy EC2 ở vùng Singapore để kiểm tra cụm Kubernetes. |
| 01:07–01:14 | Kết nối cụm dev | Starting session xác nhận AWS đã mở phiên. Lệnh sudo -i chuyển sang tài khoản quản trị trên máy. |
| 01:14–01:21 | Kết nối cụm dev | KUBECONFIG chỉ đường dẫn đến tệp cấu hình Kubernetes. Lệnh alias k=kubectl cho phép gõ k thay cho kubectl. |
| 01:21–01:29 | Kết nối cụm dev | Lệnh k config current-context cho biết cụm đang được chọn. Kết quả kubernetes-admin@blogapp-dev xác nhận đúng môi trường dev. |
| 01:29–01:38 | Kiểm tra Argo CD | Lệnh get applications liệt kê các ứng dụng do Argo CD quản lý. Tham số -n argocd giới hạn truy vấn trong namespace argocd. |
| 01:38–01:46 | Kiểm tra Argo CD | Cột SYNC STATUS so sánh cấu hình trong cụm với Git. Cột HEALTH STATUS cho biết tình trạng các tài nguyên. |
| 01:46–01:54 | Kiểm tra Argo CD | Cả 16 ứng dụng đều hiển thị Synced và Healthy. Đây là mốc để đối chiếu sau khi phát hành phiên bản mới. |
| 01:54–02:02 | Kiểm tra Rollout | Lệnh get rollouts kiểm tra số bản sao của từng thành phần. DESIRED là số cần chạy, AVAILABLE là số có thể phục vụ. |
| 02:02–02:09 | Kiểm tra Rollout | Cả 5 thành phần đều có một bản sao sẵn sàng. Chưa có cặp Pod cũ và mới chạy song song. |
| 02:09–02:17 | Kiểm tra Pod | Lệnh get pods -o wide hiển thị thêm IP và máy chạy từng Pod. Cả 5 Pod đều Running, sẵn sàng 1/1 và chưa khởi động lại. |
| 02:17–02:25 | Kiểm tra node | Lệnh get nodes liệt kê một máy điều phối và hai máy chạy ứng dụng. Cả ba đều Ready và cùng dùng Kubernetes v1.36.6. |
| 02:25–02:31 | Kiểm tra node | Đã xác nhận trạng thái cụm trước khi phát hành. Bây giờ quay lại GitHub để xem thay đổi trên nhánh dev. |
| 02:31–02:39 | PR mã nguồn #28 | Pull request đề xuất gộp dev vào main. Bản mới thay đổi giao diện và bổ sung tra cứu bài viết sau đăng nhập. |
| 02:39–02:46 | PR mã nguồn #28 | Tab Checks tổng hợp các bước kiểm tra tự động. Dấu tích xanh giúp xác định những bước đã chạy thành công. |
| 02:46–02:54 | Kiểm thử tự động | GitHub Actions chia quy trình CI thành nhiều tác vụ. Mỗi tác vụ kiểm tra một phần của thay đổi trước khi gộp mã. |
| 02:54–03:02 | Kiểm thử tự động | Verify postservice kiểm tra riêng dịch vụ bài viết. Các bước chuẩn bị Java và Maven tạo môi trường để chạy kiểm thử. |
| 03:02–03:09 | Kiểm thử tự động | Các dịch vụ có kết quả riêng trong danh sách bên trái. Nhờ đó có thể xác định thành phần nào cần sửa khi CI thất bại. |
| 03:09–03:17 | Quét bảo mật | Trivy kiểm tra các thư viện và phần mềm trong image. Image là gói chứa ứng dụng cùng môi trường cần để chạy nó. |
| 03:17–03:25 | Quét bảo mật | Trivy image gate đã đạt yêu cầu của quy trình CI. Bước quét trước khi gộp mã khác với việc phát hành image lên kho. |
| 03:25–03:34 | Duyệt thay đổi | Quay lại danh sách pull request để mở đề xuất cập nhật ứng dụng. Kiểm tra lần cuối nhánh nguồn dev và nhánh đích main. |
| 03:34–03:42 | Duyệt thay đổi | Ready to merge cho biết PR đáp ứng điều kiện gộp mã. Người duyệt kiểm tra nội dung trước khi xác nhận. |
| 03:42–03:50 | Gộp PR #28 | Confirm merge đưa thay đổi vào main của kho mã nguồn. GitHub tạo một commit ghi lại lần gộp này. |
| 03:50–03:59 | Gộp PR #28 | Trạng thái Merged xác nhận thay đổi đã vào main. Cụm Kubernetes vẫn cần cấu hình phát hành trỏ tới image mới. |
| 03:59–04:07 | CI trên main | GitHub Actions khởi chạy quy trình cho commit vừa gộp. Lần chạy số 86 gắn với PR mã nguồn số 28. |
| 04:07–04:15 | CI trên main | Sơ đồ cho thấy quan hệ giữa các tác vụ. Một bước phụ thuộc phải chờ các bước phía trước hoàn thành. |
| 04:15–04:23 | CI trên main | Classify CI inputs xác định phạm vi thay đổi. Các bước tiếp theo dựa vào kết quả này để chọn phần cần kiểm tra. |
| 04:23–04:31 | CI trên main | Gitleaks tìm dấu hiệu lộ thông tin bí mật trong mã nguồn. Các tác vụ kiểm thử ứng dụng có thể chạy song song. |
| 04:31–04:40 | CI trên main | Các tác vụ Verify kiểm tra từng dịch vụ phía máy chủ. Màu xanh biểu thị đã đạt, màu vàng cho biết tác vụ đang chạy. |
| 04:40–04:49 | CI trên main | Sonar phân tích chất lượng mã của từng thành phần. Kết quả được tổng hợp để quyết định quy trình có thể đi tiếp hay chưa. |
| 04:49–04:58 | CI trên main | Các bước quét image kiểm tra gói ứng dụng trước khi phát hành. Mở từng tác vụ để xem nhật ký nếu có bước thất bại. |
| 04:58–05:07 | CI trên main | In progress nghĩa là quy trình vẫn đang chạy. Một số bước đã xanh nhưng toàn bộ lần chạy chưa kết thúc. |
| 05:07–05:15 | CI trên main | Sonar quality gate đối chiếu kết quả với tiêu chí chất lượng. Các bước phát hành còn phụ thuộc vào kết quả kiểm tra. |
| 05:15–05:23 | Đối chiếu cụm | Trong lúc CI chạy, bảng Rollouts vẫn hiển thị các bản đang phục vụ. Đây là phiên bản Blue dùng làm mốc so sánh. |
| 05:23–05:31 | Đối chiếu cụm | Argo CD vẫn báo Healthy và Synced với cấu hình GitOps hiện tại. Commit mã nguồn và commit triển khai thuộc hai kho khác nhau. |
| 05:31–05:40 | Phát hành image | Khi các bước kiểm tra đạt yêu cầu, quy trình đẩy image lên GHCR, kho lưu trữ container của GitHub. |
| 05:40–05:49 | Phát hành image | Quy trình tự động đề xuất phiên bản image mới trong blog-gitops. Kiểm tra danh sách pull request để theo dõi đề xuất này. |
| 05:49–05:57 | CI của GitOps | Kho blog-gitops có quy trình kiểm tra riêng. Lần chạy mới mang tên cập nhật image digest cho môi trường dev. |
| 05:57–06:05 | CI của GitOps | Digest là mã nhận diện chính xác nội dung của một image. GitOps dùng mã này để xác định bản cần triển khai. |
| 06:05–06:13 | Kiểm tra Helm | Helm render gate kiểm tra cấu hình trước khi gộp PR GitOps. Helm kết hợp mẫu với các giá trị dev để tạo tài nguyên Kubernetes. |
| 06:13–06:21 | Kiểm tra Helm | Các bước lint và render kiểm tra mẫu và kết quả sinh ra. Quy trình cũng kiểm tra cấu hình giám sát và hạ tầng liên quan. |
| 06:21–06:29 | Kiểm tra Helm | Nhật ký cho thấy từng lệnh kiểm tra đang thực hiện. Các bước đạt yêu cầu được đánh dấu xanh ở bên trái. |
| 06:29–06:37 | PR GitOps #85 | PR do bot tạo liên kết tới commit mã nguồn và lần chạy CI. Ready to merge cho biết đề xuất đã đủ điều kiện để duyệt. |
| 06:37–06:46 | PR GitOps #85 | Tab Files changed hiển thị các dòng bị thay và dòng mới. Đối chiếu phiên bản nguồn cùng các digest được cập nhật. |
| 06:46–06:54 | Kho image GHCR | Mục Packages trên GitHub liệt kê các image đã phát hành. Mở một gói để kiểm tra các phiên bản đang lưu trong kho. |
| 06:54–07:03 | Kho image GHCR | Mỗi phiên bản có một digest riêng. Đối chiếu digest trong kho với giá trị mà GitOps đề xuất. |
| 07:03–07:12 | Kho image GHCR | Ứng dụng và tác vụ cập nhật cơ sở dữ liệu dùng các image riêng. Quy trình phát hành cần chọn đúng bản cho từng thành phần. |
| 07:12–07:21 | Duyệt cấu hình | Quay lại phần thay đổi của tệp release-values.yaml. Dòng đỏ là giá trị cũ, dòng xanh là giá trị đề xuất. |
| 07:21–07:29 | Duyệt cấu hình | PR cập nhật 5 image ứng dụng và 3 image chạy Flyway. Flyway đưa cấu trúc cơ sở dữ liệu về phiên bản cần thiết. |
| 07:29–07:38 | Gộp PR GitOps | Xác nhận gộp PR #85 vào main của blog-gitops. Đây là lúc phiên bản mong muốn trong Git thay đổi. |
| 07:38–07:47 | Gộp PR GitOps | GitHub ghi nhận commit hợp nhất của kho cấu hình. Argo CD sẽ đối chiếu commit này với trạng thái trong Kubernetes. |
| 07:47–07:56 | Gộp PR GitOps | Nhãn Merged xác nhận PR GitOps đã được gộp. Bước tiếp theo là kiểm tra Argo CD đã nhận thay đổi hay chưa. |
| 07:56–08:04 | Đồng bộ Argo CD | Mở blogapp-dev để theo dõi phiên bản Git và thao tác đồng bộ. Hai cột Health và Sync trả lời hai câu hỏi khác nhau. |
| 08:04–08:12 | Đồng bộ Argo CD | OutOfSync cho biết cấu hình trong cụm chưa khớp với Git mới. Syncing cho biết Argo CD đang áp dụng thay đổi. |
| 08:12–08:19 | Đồng bộ Argo CD | Phiên SSM cũ hết hạn vì không hoạt động. Trạng thái triển khai vẫn có thể theo dõi trên Argo CD. |
| 08:19–08:28 | Đồng bộ Argo CD | Synced và Sync OK xác nhận cấu hình mới đã được áp dụng. Progressing cho biết quá trình triển khai vẫn đang tiếp diễn. |
| 08:28–08:37 | Kết nối lại SSM | Mở lại phiên SSM trên máy điều phối để kiểm tra từ bên trong cụm. Các dòng phía trên thông báo hết phiên là kết quả cũ. |
| 08:37–08:46 | Kết nối lại SSM | Starting session cho biết đã kết nối lại với EC2. Lệnh sudo -i mở môi trường làm việc của quản trị viên. |
| 08:46–08:55 | Kết nối lại SSM | Thiết lập lại KUBECONFIG trong phiên mới. kubectl sẽ dùng tệp admin.conf để kết nối đến Kubernetes API. |
| 08:55–09:04 | Kết nối lại SSM | Khai báo lại bí danh k cho kubectl. Các lệnh tiếp theo sẽ đọc nhật ký và kiểm tra tài nguyên trong cụm. |
| 09:04–09:13 | Truy vết webhook | GitHub gửi thông báo tới Argo CD khi kho GitOps thay đổi. Thông báo tự động này được gọi là webhook. |
| 09:13–09:22 | Truy vết webhook | Lệnh logs deployment/argocd-server đọc nhật ký của máy chủ Argo CD. Đây là nơi tiếp nhận sự kiện từ GitHub. |
| 09:22–09:31 | Truy vết webhook | Tùy chọn --since=5m giới hạn nhật ký trong 5 phút gần nhất. Nhờ đó dễ tìm sự kiện vừa xảy ra sau khi gộp PR. |
| 09:31–09:40 | Truy vết webhook | Dấu gạch đứng chuyển nhật ký sang grep để lọc nội dung. Tùy chọn -i bỏ qua sự khác biệt giữa chữ hoa và chữ thường. |
| 09:40–09:49 | Truy vết webhook | Tùy chọn -E cho phép tìm theo nhiều mẫu. Chỉ giữ các dòng chứa webhook hoặc refreshing app. |
| 09:49–09:58 | Nhật ký Argo CD | Webhook handler started cho biết Argo CD bắt đầu xử lý sự kiện. Các từ màu đỏ là phần grep tô sáng vì khớp với mẫu tìm kiếm. |
| 09:58–10:07 | Nhật ký Argo CD | Dòng refreshing app from webhook có tên blogapp-dev. Argo CD đã yêu cầu kiểm tra lại phiên bản của ứng dụng này. |
| 10:07–10:16 | Nhật ký Argo CD | Nhiều ứng dụng cùng tham chiếu kho GitOps nên cùng được làm mới. Mỗi ứng dụng sẽ đối chiếu cấu hình thuộc phạm vi của mình. |
| 10:16–10:25 | Nhật ký Argo CD | Webhook handler completed đánh dấu kết thúc xử lý thông báo. Để biết kết quả triển khai, cần xem các tác vụ trong Kubernetes. |
| 10:25–10:33 | Cập nhật dữ liệu | Lệnh get jobs liệt kê ba tác vụ cập nhật cấu trúc cơ sở dữ liệu cho CommentService, PostService và UserAuthService. |
| 10:33–10:41 | Cập nhật dữ liệu | Cả ba tác vụ đều Complete với số lần hoàn thành 1/1. Mỗi tác vụ đã chạy thành công đúng số lần yêu cầu. |
| 10:41–10:49 | Khởi tạo Green | Lệnh get pods hiển thị các Pod cũ và mới chạy cạnh nhau. Mỗi dịch vụ có thêm một Pod mang mã phiên bản khác. |
| 10:49–10:57 | Khởi tạo Green | Các Pod ứng dụng ở trạng thái Running, còn Pod chạy Job là Completed. Tác vụ đã hoàn tất nên không cần tiếp tục chạy. |
| 10:57–11:06 | Khởi tạo Green | So sánh cột AGE để phân biệt Pod vừa tạo với Pod đã chạy trước đó. Cột READY cho biết các container trong Pod đã sẵn sàng hay chưa. |
| 11:06–11:16 | Theo dõi Rollout | Argo CD theo dõi tiến độ triển khai các phiên bản mới. Trạng thái Progressing cho biết vẫn còn bước đang thực hiện. |
| 11:16–11:25 | Theo dõi Rollout | Lệnh get rollouts cho thấy mỗi thành phần có DESIRED bằng 1 nhưng CURRENT bằng 2 vì Blue và Green đang chạy song song. |
| 11:25–11:31 | Theo dõi Rollout | Mỗi dịch vụ có một bản mới ở cột UP-TO-DATE. Số Pod đang chạy chưa cho biết phiên bản nào nhận lưu lượng chính. |
| 11:31–11:37 | Kiểm tra ReplicaSet | Lệnh get rs liệt kê các nhóm Pod theo từng phiên bản. Những nhóm cũ có số bản sao bằng 0 chỉ còn lưu lịch sử. |
| 11:37–11:43 | Kiểm tra ReplicaSet | Lệnh get pods -o wide cho biết IP và máy chạy từng Pod. Hai bản của cùng một dịch vụ có địa chỉ IP riêng. |
| 11:43–11:50 | Kiểm tra Green | Lệnh get analysisruns sắp xếp các lần kiểm tra theo thời điểm tạo. Các lần kiểm tra mới nhất nằm ở cuối danh sách. |
| 11:50–11:57 | Kiểm tra Green | Gateway, PostService và UserAuthService đã đạt Successful. Lần kiểm tra mới của CommentService vẫn đang Running. |
| 11:57–12:06 | Chờ chuyển phiên bản | Argo CD hiển thị CommentService đang Progressing. Active service cutover pending nghĩa là đang chờ chuyển lưu lượng. |
| 12:06–12:13 | Chờ chuyển phiên bản | Các tác vụ cập nhật cơ sở dữ liệu đã hoàn thành. Rollout vẫn cần đáp ứng các điều kiện trước khi chuyển sang Green. |
| 12:13–12:21 | Chờ chuyển phiên bản | Synced cho biết cấu hình đã khớp với Git. Suspended cho biết quy trình đang tạm dừng để chờ bước tiếp theo. |
| 12:21–12:30 | Kiểm tra lần cuối | Chạy lại truy vấn AnalysisRun để kiểm tra CommentService. So sánh trạng thái của cùng một lần kiểm tra ở cuối hai bảng. |
| 12:30–12:38 | Green đã sẵn sàng | CommentService đã chuyển từ Running sang Successful. Các kiểm tra trước khi chuyển phiên bản đã đạt. Green vẫn chờ Promote. |

**Chốt clip**  Phân biệt webhook yêu cầu kiểm tra Git với hành động đồng bộ. Green đạt kiểm tra nhưng vẫn chờ duyệt.

<a id="clip-03-1"></a>
## 03.1 - Blue-Green Deployment thành công - Kiểm tra Green

**Câu hỏi mở đầu**  Làm sao biết người dùng vẫn thấy Blue?

Giữ nguyên trạng thái chờ Promote của clip 02.

**Trình tự trên màn hình**  Rollouts → ReplicaSet → Service → EndpointSlice → tệp JS

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:08 | Blue-Green | Green đã được tạo nhưng chưa nhận lưu lượng chính. Làm sao xác nhận người dùng vẫn đang truy cập Blue? |
| 00:08–00:17 | Hai phiên bản | Mỗi thẻ Rollout hiển thị các phiên bản của một thành phần. Phiên bản mới chờ được duyệt trước khi chuyển lưu lượng. |
| 00:17–00:26 | Kiểm tra Rollout | Lệnh get rollouts liệt kê các thành phần trong blogapp-dev. So sánh số bản mong muốn với số đang chạy. |
| 00:26–00:34 | Kiểm tra Rollout | Mỗi thành phần cần một bản phục vụ nhưng hiện có hai bản. Đây là giai đoạn Blue và Green cùng tồn tại. |
| 00:34–00:43 | Đối chiếu Pod | Lệnh get pods -o wide hiển thị địa chỉ IP và máy chạy từng Pod. Cùng tên dịch vụ nhưng mỗi phiên bản có Pod và IP riêng. |
| 00:43–00:51 | Đối chiếu Pod | Bộ lọc status.phase=Running chỉ giữ các Pod đang chạy. Tùy chọn custom-columns chọn tên, trạng thái, địa chỉ IP và mã phiên bản. |
| 00:51–00:59 | Đối chiếu Pod | Cột HASH lấy từ nhãn rollouts-pod-template-hash. Đối chiếu mã này với bộ chọn của Service để xác định đích nhận yêu cầu. |
| 00:59–01:08 | Nhóm Pod | Lệnh get rs kết hợp grep postservice lọc các ReplicaSet của dịch vụ bài viết. Hai nhóm đang có một Pod sẵn sàng, các nhóm cũ đã về 0. |
| 01:08–01:18 | Service nội bộ | Lệnh get svc liệt kê các địa chỉ truy cập trong cụm. Mỗi thành phần có một Service chính và một Service mang hậu tố preview. |
| 01:18–01:27 | Service nội bộ | ClusterIP là địa chỉ nội bộ của Service. Service chọn các Pod phía sau dựa vào nhãn của chúng. |
| 01:27–01:36 | Kiểm tra bộ chọn | Lệnh tiếp theo chỉ lấy postservice và postservice-preview. Cột HASH cho biết mỗi Service đang chọn phiên bản nào. |
| 01:36–01:46 | Kiểm tra bộ chọn | Service chính chọn ffb7dcd4b. Preview chọn 84d654bbb6. Hai nhóm Pod nhận yêu cầu qua hai địa chỉ riêng. |
| 01:46–01:55 | Đích thực tế | Lệnh get endpointslice cho biết IP Pod mà Service có thể chuyển tới. Đây là bước kiểm tra tiếp theo sau khi đọc bộ chọn. |
| 01:55–02:05 | Đích thực tế | Service chính trỏ tới 172.20.28.2, Preview trỏ tới 172.20.28.17. Cả hai đều dùng cổng 8080 nhưng phục vụ hai bản khác nhau. |
| 02:05–02:14 | Đích thực tế | Lọc danh sách Pod PostService theo tên để đối chiếu IP. Dòng Completed là tác vụ cập nhật dữ liệu đã chạy xong. |
| 02:14–02:24 | Kiểm tra Green | Lệnh get analysisruns sắp xếp các lần kiểm tra theo thời gian tạo. Bốn lần kiểm tra gần nhất đều có trạng thái Successful. |
| 02:24–02:34 | Kiểm tra Green | Chọn AnalysisRun của PostService để xem tiêu chí cụ thể. JSONPath trích tên chỉ số, trạng thái và số lần đo thành công. |
| 02:34–02:43 | Kiểm tra Green | revision-scrape-ready ghi nhận ba lần thành công. Kiểm tra từng mẫu để xác định giá trị Prometheus đã trả về. |
| 02:43–02:53 | Kiểm tra Green | Ba mẫu cách nhau 30 giây đều trả về 1. Green đạt tiêu chí thu thập số liệu trước khi chuyển phiên bản. |
| 02:53–03:04 | So sánh giao diện | Đặt biến NS cho môi trường blogapp-dev. Hai biến BLUE và GREEN lấy địa chỉ Service chính và Preview của blog-client. |
| 03:04–03:15 | So sánh giao diện | Lệnh curl tải trang HTML từ từng Service qua cổng 8080. grep chỉ giữ đường dẫn tới tệp JavaScript của bản giao diện. |
| 03:15–03:25 | So sánh giao diện | Tên tệp chứa mã nhận diện nội dung của gói JavaScript. So sánh hai tên tệp để phân biệt giao diện Blue và Green. |
| 03:25–03:35 | So sánh giao diện | Hai Service trả về hai tên tệp khác nhau. Tiếp theo, dùng cùng cách kiểm tra trên địa chỉ HTTPS công khai. |
| 03:35–03:45 | Bản đang phục vụ | Trang công khai tham chiếu cùng tệp JavaScript với Blue. Green vẫn được tách riêng để kiểm tra trước khi duyệt. |
| 03:45–03:54 | Theo dõi HTTPS | Vòng lặp dự kiến ghi thời gian, mã HTTP và độ trễ mỗi giây. Lệnh tee vừa hiển thị kết quả vừa ghi vào tệp. |
| 03:54–04:04 | Lỗi công cụ đo | curl báo lỗi 43 do đối số không hợp lệ trên máy chạy thử. Giá trị 000 nghĩa là công cụ chưa nhận được mã HTTP. |
| 04:04–04:13 | Kết luận | Đã xác nhận website đang phục vụ Blue và Preview có bản Green riêng. Cần chạy lại phép đo HTTPS để đánh giá gián đoạn khi chuyển bản. |

**Chốt clip**  Bản công khai khớp Blue. Preview cho tệp khác. Bỏ lượt đo curl lỗi 43 khi đánh giá gián đoạn.

<a id="clip-03-2"></a>
## 03.2 - Blue-Green Deployment thành công - Promote và kiểm tra chuyển lưu lượng

**Câu hỏi mở đầu**  Người dùng thấy gì khi chuyển sang Green?

Mở đồng thời dashboard và vòng đo HTTPS đã sửa.

**Trình tự trên màn hình**  Promote → Service active → thu hồi Blue → tạo bài viết

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:08 | Chuyển sang Green | Năm thành phần của BlogApp đã có phiên bản mới. Ta sẽ chuyển lưu lượng theo từng dịch vụ và kiểm tra kết quả. |
| 00:08–00:16 | Duyệt bản phát hành | Mỗi thẻ hiển thị lịch sử phiên bản của một dịch vụ. Nút Promote cho phép đưa bản Green vào phục vụ. |
| 00:16–00:24 | Theo dõi HTTPS | Các yêu cầu kiểm tra được gửi liên tục trong lúc chuyển phiên bản. Mã HTTP và thời gian phản hồi được ghi lại cho từng lần đo. |
| 00:24–00:31 | Đối chiếu phiên bản | Lệnh watch cập nhật danh sách Rollout mỗi 2 giây. UserAuthService đã Healthy. Bốn thành phần còn lại đang Paused. |
| 00:31–00:38 | Đối chiếu phiên bản | STABLE là mã bản ổn định, CURRENT là mã bản mới nhất. Hai giá trị trùng nhau ở dịch vụ đã hoàn tất chuyển đổi. |
| 00:38–00:46 | Chuyển PostService | Promote yêu cầu Argo Rollouts chuyển Service đang phục vụ sang nhóm Pod mới của dịch vụ bài viết. |
| 00:46–00:54 | Kiểm tra backend | Theo dõi cột STATUS sau mỗi lần duyệt. Một dịch vụ chuyển sang Healthy khi quá trình triển khai hoàn tất. |
| 00:54–01:02 | Kiểm tra backend | Cả ba dịch vụ phía sau đã có STABLE trùng CURRENT. API Gateway và giao diện web vẫn chờ duyệt. |
| 01:02–01:11 | Kiểm tra lịch sử | Mỗi Revision là một lần cập nhật của Rollout. Mã bên cạnh tên dịch vụ giúp nhận ra nhóm Pod của từng phiên bản. |
| 01:11–01:20 | Kiểm tra lịch sử | Bộ đếm trên phiên bản cũ cho biết thời gian còn lại trước khi Argo Rollouts giảm số Pod của bản đó. |
| 01:20–01:29 | Chuyển API Gateway | Khi các dịch vụ phía sau đã sẵn sàng, tiếp tục với API Gateway. Đây là thành phần tiếp nhận và chuyển tiếp yêu cầu API. |
| 01:29–01:38 | Chuyển API Gateway | Kiểm tra thẻ Gateway sau khi duyệt phiên bản. Bản cũ có thể còn Pod trong thời gian chờ thu hồi. |
| 01:38–01:47 | Chuyển giao diện | Tiếp đến là blog-client, thành phần cung cấp giao diện web. Theo dõi phiên bản mới và bộ đếm trên bản cũ. |
| 01:47–01:56 | Chuyển giao diện | Dấu tích xanh trên các thẻ cho biết trạng thái từng Rollout. Cần kiểm tra thêm trang web từ phía người dùng. |
| 01:56–02:04 | Kiểm tra trình duyệt | Trang đang mở vẫn có thể hiển thị giao diện đã tải trước đó. Ta sẽ kiểm tra lại bằng một lượt tải trang mới. |
| 02:04–02:12 | Theo dõi ReplicaSet | Quay lại terminal để theo dõi các nhóm Pod. Các dòng phía trên là kết quả đã in trước khi chạy lệnh theo dõi. |
| 02:12–02:21 | Theo dõi ReplicaSet | Lệnh watch chạy get rs mỗi 3 giây. DESIRED là số Pod cần có, CURRENT là số hiện có và READY là số đã sẵn sàng. |
| 02:21–02:30 | Theo dõi ReplicaSet | Một số dịch vụ còn hai nhóm cùng có một Pod sẵn sàng. Chỉ đếm Pod chưa đủ để biết bản nào đang nhận lưu lượng. |
| 02:30–02:39 | Thời gian chờ | Argo Rollouts giữ bản cũ thêm một khoảng thời gian để các thay đổi định tuyến có thời gian lan truyền. |
| 02:39–02:48 | Thời gian chờ | Các thẻ có No Pods! cho biết phiên bản đó đã về 0 Pod. Lịch sử phiên bản vẫn còn trên bảng điều khiển. |
| 02:48–02:56 | Kiểm tra Argo CD | Đối chiếu trạng thái trên Argo CD sau khi duyệt các Rollout. Synced cho biết cấu hình trong cụm khớp với Git. |
| 02:56–03:04 | Kiểm tra Argo CD | Healthy cho biết Argo CD đánh giá ứng dụng đang hoạt động tốt. Tiếp theo, kiểm tra tiến độ thu hồi từng bản Blue. |
| 03:04–03:13 | Thu hồi bản Blue | Quan sát bộ đếm trên bản cũ của PostService và UserAuthService. Mỗi dịch vụ có thời điểm chuyển lưu lượng riêng. |
| 03:13–03:22 | Thu hồi bản Blue | Khi hết thời gian chờ, bộ điều khiển giảm số bản sao cũ về 0. Bản Green tiếp tục chạy với một Pod sẵn sàng. |
| 03:22–03:32 | Thu hồi bản Blue | Kiểm tra lần lượt Gateway, giao diện và dịch vụ bình luận. Các phiên bản cũ dần chuyển sang trạng thái không còn Pod. |
| 03:32–03:41 | Đối chiếu Dashboard | Mỗi thẻ giữ một phiên bản đang chạy. Các dòng Revision bên dưới cho phép tra cứu bản trước đó. |
| 03:41–03:50 | Đối chiếu Dashboard | Kiểm tra thêm hai dịch vụ ở cuối danh sách. Bước tiếp theo là xác nhận số Pod trực tiếp trong Kubernetes. |
| 03:50–03:59 | Kiểm tra cụm | Lệnh get pods liệt kê các Pod trong namespace blogapp-dev. Phân biệt các dịch vụ chạy liên tục với các tác vụ chạy một lần. |
| 03:59–04:08 | Kiểm tra cụm | Năm Pod ứng dụng đều Running, sẵn sàng 1/1 và chưa khởi động lại. Ba tác vụ cập nhật cơ sở dữ liệu đã Completed. |
| 04:08–04:17 | Xác nhận về 0 | Lệnh get rs hiển thị cả các nhóm Pod của phiên bản trước. Ba cột đều bằng 0 cho biết nhóm đó không còn chạy Pod. |
| 04:17–04:25 | Xác nhận về 0 | Mỗi thành phần chỉ còn một nhóm có một bản sao sẵn sàng. Các bản Blue đã được thu hồi sau thời gian chờ. |
| 04:25–04:34 | Trạng thái GitOps | Lệnh get applications kiểm tra các ứng dụng do Argo CD quản lý. Cả 16 ứng dụng đều hiển thị Synced và Healthy. |
| 04:34–04:42 | Kết quả HTTPS | Các mẫu trên màn hình đều trả HTTP 200 và PASS. Tên tệp JavaScript cho biết gói giao diện được tải trong mỗi lần đo. |
| 04:42–04:52 | Nghiệm thu | Đối chiếu lần cuối trạng thái cụm và bảng Rollouts. Sau đó kiểm tra bản phát hành qua địa chỉ công khai của BlogApp. |
| 04:52–05:00 | Giao diện mới | Trang Latest posts đã hiển thị giao diện mới. Những bài viết trước khi cập nhật vẫn xuất hiện trong danh sách. |
| 05:00–05:09 | Thử tạo bài viết | Mở New post và nhập tiêu đề cho bài thử. Thao tác này kiểm tra luồng ghi dữ liệu sau khi chuyển phiên bản. |
| 05:09–05:18 | Thử tạo bài viết | Điền nội dung và gửi bài từ giao diện Green. Trình duyệt gửi yêu cầu qua Gateway tới dịch vụ bài viết. |
| 05:18–05:26 | Kiểm tra kết quả | Quay về danh sách và tìm bài vừa đăng. Tiêu đề giúp phân biệt dữ liệu mới với các bài viết có sẵn. |
| 05:26–05:36 | Phát hành thành công | Bài “test after promote green” xuất hiện đầu danh sách. Giao diện mới đã hiển thị được cả bài vừa tạo và các bài cũ. |

**Chốt clip**  Các mẫu đo hợp lệ đều thành công. Chỉ kết luận trong phạm vi lấy mẫu.

<a id="clip-04"></a>
## 04 - Blue-Green Deployment thất bại tự động - Automatic Abort

**Câu hỏi mở đầu**  Điều gì xảy ra khi Green mất metrics?

Ghi nhận PostService ổn định rồi mở thay đổi thử nghiệm #88 trên dev.

**Trình tự trên màn hình**  AnalysisRun → Failed → tự hủy → kiểm tra Blue → PR #89

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:08 | Tự động hủy Green | Nếu Pod mới vẫn chạy nhưng không cung cấp số liệu giám sát, Argo Rollouts có ngăn phiên bản đó nhận lưu lượng không? |
| 00:08–00:19 | Cấu hình Blue-Green | activeService phục vụ người dùng, previewService trỏ tới bản thử. autoPromotionEnabled đặt là false để yêu cầu duyệt trước khi chuyển. |
| 00:19–00:29 | Điều kiện phát hành | prePromotionAnalysis chạy các phép kiểm tra trước khi chuyển phiên bản. Prometheus cung cấp kết quả để Argo Rollouts đánh giá Green. |
| 00:29–00:39 | Điều kiện phát hành | Truy vấn up lọc theo namespace, tên dịch vụ và mã của phiên bản mới. Nhờ đó, số liệu tốt của Blue không thể che khuất lỗi của Green. |
| 00:39–00:48 | Điều kiện phát hành | Hàm min chọn giá trị thấp nhất trong các đích khớp bộ lọc. Nếu không có chuỗi dữ liệu, or vector(0) trả về 0. |
| 00:48–00:58 | Mốc ban đầu | Trước khi tạo lỗi, kiểm tra blogapp-dev trên Argo CD. Healthy và Synced cho biết trạng thái ứng dụng và cấu hình đều ổn. |
| 00:58–01:09 | Mốc ban đầu | Trên Dashboard, xác định PostService và phiên bản đang chạy. Đây là bản Blue cần được giữ lại nếu Green không đạt. |
| 01:09–01:20 | Kiểm tra Blue | Lệnh get rollout dùng JSONPath để lấy trạng thái và mã phiên bản. Active Hash nhận diện bản đang phục vụ người dùng. |
| 01:20–01:31 | Kiểm tra Blue | Revision 11 đang Healthy với một bản sao sẵn sàng. Current Hash và Active Hash cùng là 84d654bbb6. |
| 01:31–01:43 | Đối chiếu số liệu | Trong Grafana, chọn nguồn Prometheus và kiểm tra chỉ số up. Ghi nhận tình trạng của Blue trước khi kích hoạt lần triển khai mới. |
| 01:43–01:52 | Đối chiếu số liệu | Dùng mã phiên bản để phân biệt số liệu giữa các Pod. Kết quả ban đầu là mốc đối chiếu cho sự cố sắp tạo. |
| 01:52–02:03 | Kiểm tra BlogApp | Mở trang công khai để xác nhận có thể đăng nhập. Tiếp theo, kiểm tra thay đổi cấu hình gây lỗi có chủ đích. |
| 02:03–02:12 | PR thử nghiệm #88 | PR #88 tạo tình huống mất số liệu ở Green của PostService. Điều kiện trong mẫu Helm giới hạn thay đổi ở môi trường dev. |
| 02:12–02:21 | PR thử nghiệm #88 | Cấu hình mới chỉ mở hai điểm quản trị health và info. Đường dẫn cung cấp dữ liệu cho Prometheus bị loại khỏi danh sách. |
| 02:21–02:33 | Theo dõi phân tích | Lệnh get analysisruns với --watch-only chờ sự kiện mới. Terminal chưa in kết quả khi chưa có thay đổi. |
| 02:33–02:45 | Gộp thay đổi | Sau khi các bước CI đạt yêu cầu, PR có thể được gộp. CI kiểm tra cấu hình, còn AnalysisRun sẽ đo phiên bản đang chạy. |
| 02:45–02:56 | Gộp thay đổi | Xác nhận gộp PR #88 vào main của blog-gitops. Commit mới đưa cấu hình diễn tập vào trạng thái mong muốn. |
| 02:56–03:08 | Argo CD đồng bộ | Argo CD phát hiện thay đổi và áp dụng mẫu Pod mới. Rollout của PostService bắt đầu một phiên bản mới. |
| 03:08–03:19 | Argo CD đồng bộ | Theo dõi tiến độ trong cây tài nguyên của blogapp-dev. Trạng thái đồng bộ cho biết cấu hình nào đã được áp dụng. |
| 03:19–03:30 | Khởi tạo Green | Mở PostService trên Dashboard để xem Revision mới. Phần Active vẫn cho biết phiên bản đang nhận lưu lượng chính. |
| 03:30–03:40 | Khởi tạo Green | Green được tạo từ mẫu Pod đã thay đổi cấu hình quản trị. Lúc này cần kiểm tra xem Pod đã chạy và có thể được giám sát chưa. |
| 03:40–03:52 | Theo dõi Pod | Lệnh get pods -l app=postservice chỉ liệt kê Pod của dịch vụ bài viết. Kết quả đầu tiên ghi nhận Blue đang Running và sẵn sàng 1/1. |
| 03:52–04:05 | Theo dõi Pod | Theo dõi thay đổi để nhận biết tên Pod mới khi Green xuất hiện. Tên Pod chứa mã của nhóm ReplicaSet tương ứng. |
| 04:05–04:18 | Theo dõi Pod | Đối chiếu song song các trường trạng thái và truy vấn Prometheus. Pod có thể qua kiểm tra sức khỏe dù cổng số liệu không phản hồi. |
| 04:18–04:31 | Theo dõi AnalysisRun | Lệnh --watch-only chỉ theo dõi thay đổi kể từ lúc bắt đầu chạy. Muốn xem những lần đã kết thúc, cần truy vấn lại danh sách. |
| 04:31–04:42 | Theo dõi AnalysisRun | Kiểm tra thêm đồ thị up để đối chiếu với kết quả của Rollout. Mỗi mã phiên bản có chuỗi số liệu riêng. |
| 04:42–04:54 | Tín hiệu từ Grafana | Đường ở mức 1 cho biết Prometheus đọc được dữ liệu của đích đó. Kiểm tra đúng mã Green trước khi kết luận về bản mới. |
| 04:54–05:06 | Lịch sử phân tích | Lệnh get analysisruns liệt kê các lần kiểm tra trong blogapp-dev. Tìm lần có số Revision 12 và tên PostService. |
| 05:06–05:17 | Lịch sử phân tích | Các dòng Successful trước đó thuộc những lần triển khai khác. Dùng thời gian tạo để chọn đúng lần kiểm tra mới nhất. |
| 05:17–05:28 | Lịch sử phân tích | Lệnh lọc tên PostService rồi dùng tail để lấy dòng cuối. Biến RUN lưu tên lần kiểm tra của Green mang mã 578b6b6d46. |
| 05:28–05:38 | Green không đạt | JSONPath trích trạng thái, kết quả đo và giới hạn thất bại. AnalysisRun của Revision 12 trả về Failed. |
| 05:38–05:50 | Green không đạt | Dashboard hiển thị cảnh báo ngay trên thẻ PostService. Bản cập nhật đã bị dừng trước khi nhận lưu lượng chính. |
| 05:50–06:02 | Green không đạt | Các dịch vụ còn lại vẫn có trạng thái riêng trên Dashboard. Mở chi tiết PostService để xem lý do bản mới bị từ chối. |
| 06:02–06:15 | Tự động Abort | Tiêu chí revision-scrape-ready không đạt yêu cầu. Argo Rollouts tự hủy phát hành mà không cần người vận hành nhấn Abort. |
| 06:15–06:26 | Tự động Abort | Hai bản có thể dùng cùng một image nhưng khác cấu hình Pod. Lần này biến môi trường đã thay đổi khả năng cung cấp số liệu. |
| 06:26–06:36 | Truy nguyên sự cố | Lệnh get events lọc các sự kiện AnalysisRunFailed và RolloutAborted. Một lần đo thất bại đã vượt giới hạn cho phép bằng 0. |
| 06:36–06:46 | Truy nguyên sự cố | Cờ abort là true và trạng thái Rollout là Degraded. Current là mã Green, còn Active vẫn giữ mã Blue 84d654bbb6. |
| 06:46–06:57 | Đối chiếu Argo CD | Argo CD có thể đã đồng bộ đúng cấu hình nhưng ứng dụng bị Degraded. Cần kiểm tra trực tiếp Service để biết bản nào còn phục vụ. |
| 06:57–07:08 | Kiểm tra định tuyến | Lệnh get svc đọc nhãn chọn Pod của Service chính và Preview. Service chính vẫn chọn Blue. Preview còn giữ mã Green. |
| 07:08–07:18 | Kiểm tra định tuyến | Lệnh get rs cho thấy nhóm Green đã giảm từ 1 xuống 0 Pod. Nhóm Blue vẫn còn một bản sao sẵn sàng. |
| 07:18–07:28 | Kiểm tra định tuyến | Lệnh get pods -o wide xác nhận Pod Blue đang Running, sẵn sàng 1/1. Địa chỉ 172.20.28.17 và số lần khởi động lại bằng 0 được giữ nguyên. |
| 07:28–07:39 | Thử ghi dữ liệu | Mở BlogApp và tạo một bài viết để kiểm tra đường xử lý thực tế. Đây là thao tác ghi sau khi hệ thống đã tự hủy Green. |
| 07:39–07:51 | Thử ghi dữ liệu | Bài “Automatic Abort – Blue Version Verification” xuất hiện trên trang. Tiếp theo, kiểm tra bộ đếm yêu cầu của đúng phiên bản Blue. |
| 07:51–08:02 | Yêu cầu thành công | Truy vấn Prometheus lọc mã Blue và các đường dẫn /api/post/. Bộ lọc 2xx chỉ giữ những phản hồi HTTP thành công. |
| 08:02–08:13 | Yêu cầu thành công | Hàm increase ước tính mức tăng của bộ đếm trong hai phút. Kết quả được nhóm theo phương thức, đường dẫn và mã HTTP. |
| 08:13–08:24 | Yêu cầu thành công | Đồ thị ghi nhận các yêu cầu thành công trên Blue sau sự cố. Đối chiếu với thao tác tạo và đọc bài viết vừa thực hiện. |
| 08:24–08:37 | Trạng thái sau Abort | Trên Rollouts, bản Green bị hủy còn lưu trong lịch sử. Bản Blue tiếp tục phục vụ dù trạng thái cập nhật là Degraded. |
| 08:37–08:50 | Trạng thái sau Abort | Cảnh báo vẫn còn vì Git đang yêu cầu cấu hình gây lỗi. Muốn đưa hệ thống về trạng thái ổn định, cần sửa lại Git. |
| 08:50–09:04 | Trạng thái sau Abort | Việc hủy đã ngăn lưu lượng chuyển sang Green. Cấu hình trong kho GitOps vẫn cần được hoàn nguyên riêng. |
| 09:04–09:17 | Chuẩn bị Git Revert | Xác định đúng PR #88 đã đưa thay đổi thử nghiệm vào main. Kiểm tra lịch sử trước khi tạo commit đảo ngược. |
| 09:17–09:30 | Chuẩn bị Git Revert | Mở kho blog-gitops và tìm commit hợp nhất tương ứng. Giữ các thay đổi khác trong lịch sử để không ảnh hưởng công việc chung. |
| 09:30–09:42 | Chuẩn bị Git Revert | Đối chiếu tiêu đề, nhánh và mã commit của lần diễn tập. Chỉ đảo ngược phần cấu hình đã giới hạn điểm quản trị. |
| 09:42–09:54 | Đảo ngược thay đổi | Lệnh git revert tạo commit mới hoàn tác thay đổi của PR #88. Lịch sử cũ vẫn được giữ để truy vết sự cố. |
| 09:54–10:06 | Đảo ngược thay đổi | Tùy chọn -m 1 chọn nhánh cha thứ nhất của commit hợp nhất làm mốc. --no-edit dùng thông báo hoàn nguyên mặc định. |
| 10:06–10:19 | Đảo ngược thay đổi | Kết quả một tệp thay đổi và bốn dòng bị xóa khớp với phần tạo lỗi. Kiểm tra lại bản so sánh trước khi gộp vào main. |
| 10:19–10:32 | PR phục hồi #89 | PR #89 đưa cấu hình cung cấp số liệu của PostService trở lại. Theo dõi CI để xác nhận mẫu triển khai sau hoàn nguyên hợp lệ. |
| 10:32–10:44 | PR phục hồi #89 | Các bước kiểm tra chạy trên nhánh phục hồi. Trong lúc chờ, Blue vẫn là phiên bản phục vụ. |
| 10:44–10:57 | Theo dõi phục hồi | Mở phiên theo dõi trạng thái để quan sát thay đổi sau khi gộp. Các dòng Terminating của Green ghi lại quá trình thu hồi trước đó. |
| 10:57–11:09 | Theo dõi phục hồi | Phân biệt tên Pod theo mã phiên bản. Những dòng kết thúc của Green thuộc nhóm đã bị loại khỏi lần phát hành. |
| 11:09–11:21 | Duyệt cấu hình | Files changed hiển thị bốn dòng cấu hình thử nghiệm được gỡ bỏ. Không cần thay image để khôi phục cấu hình quản trị ban đầu. |
| 11:21–11:33 | Duyệt cấu hình | Xác nhận gộp PR #89. Git lại mô tả mẫu Pod ổn định. Argo CD sẽ đối chiếu commit hoàn nguyên với trạng thái trong cụm. |
| 11:33–11:45 | Đồng bộ lại | Theo dõi phiên bản Git trong Argo CD sau khi gộp. Ứng dụng cần đồng bộ commit mới trước khi xác nhận phục hồi. |
| 11:45–11:57 | Đồng bộ lại | Kiểm tra cả kết quả Sync và trạng thái Health. Hai chỉ báo lần lượt phản ánh cấu hình và sức khỏe tài nguyên. |
| 11:57–12:10 | Kiểm tra Dashboard | Rollouts cho phép đối chiếu phiên bản bị hủy với bản ổn định. Tìm thẻ PostService và theo dõi khi Revision mới xuất hiện. |
| 12:10–12:22 | Kiểm tra Dashboard | Sau hoàn nguyên, mẫu Pod trùng với mẫu Blue đã có. Bộ điều khiển có thể dùng lại ReplicaSet ổn định. |
| 12:22–12:34 | Số bản sao | Lệnh get rollout postservice -w theo dõi số bản sao theo thời gian. So sánh số cần chạy, số hiện có, số cập nhật và số sẵn sàng. |
| 12:34–12:46 | Số bản sao | Các cột DESIRED, CURRENT, UP-TO-DATE và AVAILABLE cùng bằng 1. PostService đã trở về một bản sao sẵn sàng. |
| 12:46–12:58 | Revision 13 | Đối chiếu trạng thái trên Dashboard sau khi cập nhật. Bản đang phục vụ có thể giữ mã Blue dù số Revision đã tăng. |
| 12:58–13:10 | Revision 13 | Argo CD hiển thị Healthy và Synced sau khi đồng bộ lại. Kiểm tra thêm hai Service để xác nhận đường truy cập. |
| 13:10–13:23 | Đối chiếu hai Service | Lệnh get svc trích nhãn chọn Pod của Active và Preview. Cả hai đã cùng trỏ về mã Blue 84d654bbb6. |
| 13:23–13:37 | Đối chiếu hai Service | Kiểm tra Pod đích và lịch sử sự kiện theo thứ tự thời gian. Các dòng cuối giúp xác định lúc Preview chuyển về Blue. |
| 13:37–13:50 | Kiểm tra sự kiện | Lịch sử ghi nhận lần phân tích thất bại, hủy Revision 12 và thu hồi nhóm Green trước khi áp dụng bản hoàn nguyên. |
| 13:50–14:01 | Kiểm tra sự kiện | SwitchService cho thấy Preview quay về Blue. RolloutUpdated ghi nhận Revision 13 sử dụng lại bản ổn định. |
| 14:01–14:12 | Kết quả phục hồi | Chỉ số up trở về mức 1. Prometheus đọc được dữ liệu PostService. Green lỗi đã bị hủy tự động và cấu hình trong Git đã được phục hồi. |

**Chốt clip**  Revision 12 bị hủy trước khi nhận traffic chính. Revision 13 trở lại cấu hình ổn định.

<a id="clip-05"></a>
## 05 - Manual Abort và Git Revert

**Câu hỏi mở đầu**  Có thể từ chối một bản đã vượt kiểm tra không?

Đối chiếu PR #90 chỉ thay restartTrigger của PostService.

**Trình tự trên màn hình**  Successful → chờ duyệt → Abort → kiểm tra Blue → PR #91

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:12 | Hủy thủ công | Green đã vượt qua kiểm tra. Nếu quyết định hoãn phát hành, người vận hành có thể giữ Blue tiếp tục phục vụ bằng cách nào? |
| 00:12–00:25 | Trước khi triển khai | Kiểm tra cấu hình PostService và lịch sử sự kiện Kubernetes. Các lần triển khai trước giúp xác định phiên bản ổn định ban đầu. |
| 00:25–00:38 | Trước khi triển khai | Trong values.yaml, restartTrigger là giá trị dùng để đổi mẫu Pod. Thay đổi giá trị này sẽ tạo một phiên bản mới cho PostService. |
| 00:38–00:50 | Đề xuất thay đổi | Mở PR #90 trong kho blog-gitops để kiểm tra phạm vi diễn tập. Mục tiêu là tạo Green mà vẫn giữ ứng dụng hoạt động bình thường. |
| 00:50–01:02 | Đề xuất thay đổi | Tab Files changed cho thấy một dòng cấu hình được thay thế. Chỉ restartTrigger của PostService thay đổi. |
| 01:02–01:14 | Đề xuất thay đổi | Giá trị mới đánh dấu lần diễn tập Manual Abort. Thay đổi mẫu Pod giúp phân biệt nhóm Pod mới với bản đang chạy. |
| 01:14–01:26 | Gộp PR #90 | Sau khi các bước kiểm tra đạt yêu cầu, xác nhận gộp PR. Argo CD sẽ nhận cấu hình mới từ nhánh main. |
| 01:26–01:38 | Gộp PR #90 | Merged xác nhận cấu hình đã vào Git. Để biết cụm đã tạo Green hay chưa, cần đọc trạng thái Kubernetes. |
| 01:38–01:50 | Sự kiện Rollout | Lệnh get events lọc các sự kiện của PostService. Đọc theo thứ tự thời gian để phân biệt lần này với các lần trước. |
| 01:50–02:02 | Sự kiện Rollout | RolloutUpdated ghi nhận Revision 14. ReplicaSet mới mang mã 6697d8dfb6 được tăng từ 0 lên 1 Pod. |
| 02:02–02:14 | Sự kiện Rollout | Preview Service chuyển tới Green để phục vụ kiểm tra. BlueGreenPause cho biết hệ thống đang chờ quyết định phát hành. |
| 02:14–02:26 | Kết quả phân tích | Lệnh get analysisruns sắp xếp các lần kiểm tra theo thời gian. Các dòng Failed thuộc phiên bản cũ. Xem dòng có mã Green và số 14. |
| 02:26–02:38 | Kết quả phân tích | AnalysisRun của Revision 14 có trạng thái Successful. Truy vấn chi tiết giúp xác định tiêu chí nào đã đạt. |
| 02:38–02:50 | Kết quả phân tích | Chỉ số revision-scrape-ready có 3 lần đo cùng trả về 1. Failure Limit bằng 0 nghĩa là không chấp nhận lần đo thất bại. |
| 02:50–03:02 | Đối chiếu Grafana | Truy vấn up giới hạn ở cổng quản trị PostService trong blogapp-dev. Bộ lọc chọn cả mã Blue lẫn mã Green. |
| 03:02–03:14 | Đối chiếu Grafana | Mỗi hàng ứng với một đích mà Prometheus theo dõi. Hai địa chỉ khác nhau cho thấy có hai Pod phát số liệu. |
| 03:14–03:26 | Đối chiếu Grafana | Kiểm tra cột hash để ghép từng địa chỉ với phiên bản tương ứng. Giá trị 1 cho biết lần thu thập số liệu thành công. |
| 03:26–03:38 | Trạng thái chờ | Lệnh get rollout dùng JSONPath để chọn các trường cần đối chiếu. Phase là Paused và Revision hiện tại là 14. |
| 03:38–03:50 | Trạng thái chờ | Active Hash là 84d654bbb6, bản Blue đang phục vụ. Preview Hash là 6697d8dfb6, bản Green đang chờ duyệt. |
| 03:50–04:02 | Trạng thái chờ | Trên Grafana, cả hai đích đều có số liệu. Ta có thể chủ động hoãn phát hành dù hệ thống kiểm tra đã đạt. |
| 04:02–04:14 | Trạng thái chờ | Analysis là Successful nhưng Rollout vẫn ở BlueGreenPause. Việc chuyển lưu lượng cần một quyết định riêng của người vận hành. |
| 04:14–04:26 | Hai bản song song | Lệnh get pods lọc các Pod thuộc PostService. Tùy chọn -w tiếp tục in thay đổi trong lúc theo dõi. |
| 04:26–04:38 | Hai bản song song | Trên Dashboard, chọn đúng thẻ PostService. Đối chiếu Revision 14 trước khi thao tác với bản đang chờ. |
| 04:38–04:50 | Hai bản song song | Hai Pod đều Running, sẵn sàng 1/1 và chưa khởi động lại. Bản Green mới hơn có mã 6697d8dfb6. |
| 04:50–05:02 | Chọn Abort | Chọn Abort để dừng phát hành Revision 14. Dịch vụ chính tiếp tục trỏ tới Blue thay vì chuyển sang Green. |
| 05:02–05:14 | Xác nhận đã hủy | Abort bằng true và thông báo RolloutAborted xác nhận thao tác. Active Hash vẫn là 84d654bbb6. |
| 05:14–05:27 | Xác nhận đã hủy | Đọc lại AnalysisRun của chính Revision 14. Kết quả Successful vẫn được giữ sau khi người vận hành hủy. |
| 05:27–05:40 | Xác nhận đã hủy | Hai trạng thái trả lời hai câu hỏi khác nhau. AnalysisRun cho biết kết quả kiểm tra, Rollout cho biết quyết định phát hành. |
| 05:40–05:52 | Kiểm tra Rollout | Truy vấn trạng thái, cờ abort và hai mã phiên bản. Current Hash nhận diện bản vừa triển khai, Active Hash chỉ bản phục vụ. |
| 05:52–06:05 | Kiểm tra Rollout | Phase là Degraded vì bản cập nhật đã bị hủy. Cờ abort và thông báo đi kèm giải thích nguyên nhân của trạng thái này. |
| 06:05–06:18 | Kiểm tra Rollout | Current vẫn là Green trong khi Active vẫn là Blue. Cấu hình trong Git chưa được đưa về phiên bản ổn định. |
| 06:18–06:29 | Dòng thời gian | Lệnh get events lọc theo tên PostService và lấy bốn sự kiện cuối. Dùng mốc thời gian để kiểm tra thứ tự các bước. |
| 06:29–06:41 | Dòng thời gian | AnalysisRunSuccessful xuất hiện trước RolloutAborted. Quyết định dừng đến sau khi Green đã đạt tiêu chí kiểm tra. |
| 06:41–06:53 | Dòng thời gian | Khoảng 30 giây sau Abort, ScalingReplicaSet ghi nhận nhóm Green của Revision 14 giảm từ 1 Pod xuống 0. |
| 06:53–07:05 | Thu hồi Green | Lệnh get rs lọc hai nhóm theo mã phiên bản. So sánh số bản sao mong muốn, hiện có và sẵn sàng. |
| 07:05–07:17 | Thu hồi Green | Green có ba giá trị bằng 0. Blue vẫn có một Pod sẵn sàng. Dashboard giữ lịch sử phiên bản dù Pod Green đã bị thu hồi. |
| 07:17–07:29 | Kiểm tra định tuyến | Service dùng bộ chọn nhãn để tìm Pod phù hợp. Đối chiếu Service chính và Preview sau khi thu hồi Green. |
| 07:29–07:41 | Kiểm tra định tuyến | Lệnh get svc cho thấy Service chính vẫn chọn mã Blue. Preview còn chọn mã Green nên cần kiểm tra đích thực tế. |
| 07:41–07:53 | Kiểm tra định tuyến | EndpointSlice ghi nhận Pod Blue với READY bằng true. Preview không còn đích vì Green đã về 0 Pod. |
| 07:53–08:06 | Kiểm tra số liệu | Trên Grafana, lọc chỉ số up theo hai mã phiên bản. Chọn khoảng thời gian bao gồm thời điểm trước và sau Abort. |
| 08:06–08:19 | Kiểm tra số liệu | Mỗi chuỗi dữ liệu gắn với một Pod và một mã phiên bản. Một điểm cũ vẫn có thể xuất hiện trong khoảng đang xem. |
| 08:19–08:32 | Kiểm tra số liệu | Đồ thị theo thời gian cho biết khi nào từng Pod còn phát số liệu. So sánh với mốc Kubernetes thu hồi Green. |
| 08:32–08:45 | Kiểm tra số liệu | Dùng mã phiên bản làm nhãn để phân biệt hai đường. Hai đường có thể chồng lên nhau khi chúng cùng có giá trị 1. |
| 08:45–08:59 | Kiểm tra số liệu | Giá trị up bằng 1 cho biết Prometheus đọc được số liệu. Để xác minh yêu cầu thực tế, cần xem thêm bộ đếm HTTP. |
| 08:59–09:12 | Kiểm tra số liệu | Di chuột trên đồ thị để kiểm tra thời gian và mã của từng mẫu. Bước tiếp theo là lọc riêng yêu cầu tạo bài viết trên Blue. |
| 09:12–09:24 | Lưu lượng trên Blue | Chọn bộ đếm yêu cầu HTTP của PostService. Bộ lọc theo mã Blue giúp loại các yêu cầu của phiên bản khác. |
| 09:24–09:36 | Lưu lượng trên Blue | Chọn đường dẫn tạo bài viết và mã phản hồi 201. HTTP 201 cho biết máy chủ đã tạo tài nguyên thành công. |
| 09:36–09:49 | Lưu lượng trên Blue | Thu hẹp khoảng thời gian sau khi hủy phát hành. Đồ thị sẽ cho thấy số yêu cầu thành công trong giai đoạn này. |
| 09:49–10:02 | Lưu lượng trên Blue | Bộ đếm tăng từ 6 lên 7, tức có thêm một yêu cầu tạo bài thành công. Đây là số tích lũy, không phải số yêu cầu mỗi giây. |
| 10:02–10:15 | Kiểm tra BlogApp | Mở danh sách và nội dung bài viết trên trang công khai. Tiêu đề bài cũ là dữ liệu thử nghiệm từ lần diễn tập trước. |
| 10:15–10:28 | Kiểm tra BlogApp | Quay lại danh sách rồi thử thao tác ghi trên ứng dụng. Kết quả này bổ sung cho số liệu quan sát được trên Grafana. |
| 10:28–10:41 | Kiểm tra BlogApp | Gửi nội dung qua giao diện BlogApp và kiểm tra phản hồi. Bước tiếp theo là đưa cấu hình trong Git về bản ổn định. |
| 10:41–10:54 | Trạng thái GitOps | Argo CD có thể báo Synced và Degraded cùng lúc. Cụm đã nhận cấu hình trong Git nhưng bản phát hành bị hủy. |
| 10:54–11:07 | Hoàn nguyên Git | PR #91 đảo ngược thay đổi restartTrigger của PR #90. Git Revert tạo một commit mới và giữ lịch sử của lần diễn tập. |
| 11:07–11:20 | Hoàn nguyên Git | Kiểm tra phần thay đổi và kết quả CI trước khi gộp. Giá trị cũ sẽ đưa mẫu Pod về cùng cấu hình với Blue. |
| 11:20–11:33 | Hoàn nguyên Git | Theo dõi PostService trong lúc chuẩn bị gộp PR hoàn nguyên. Một bản sao vẫn sẵn sàng phục vụ. |
| 11:33–11:46 | Gộp PR #91 | Khi PR được gộp, nhánh main mô tả lại bản ổn định. Argo CD cần đồng bộ commit mới xuống cụm. |
| 11:46–11:57 | Theo dõi đồng bộ | Tùy chọn -w của get application theo dõi thay đổi liên tục. OutOfSync xuất hiện khi Argo CD nhận ra Git đã thay đổi. |
| 11:57–12:10 | Theo dõi đồng bộ | Rollouts và Argo CD cho thấy tiến trình phục hồi. Kiểm tra kết quả đồng bộ thay vì chỉ dựa vào trạng thái PR. |
| 12:10–12:22 | Trở lại Healthy | Argo CD hiển thị Synced và Sync OK với commit 6c3c659. Ứng dụng đã đồng bộ thành công cấu hình hoàn nguyên. |
| 12:22–12:36 | Trở lại Healthy | Đối chiếu ứng dụng blogapp-dev với trạng thái của PostService. Bản ổn định được sử dụng lại sau khi đồng bộ. |
| 12:36–12:50 | Kiểm tra Revision | Lệnh get rollout đọc số Revision, trạng thái và mã bản ổn định. So sánh chúng với mã Blue ghi nhận trước khi hủy. |
| 12:50–13:04 | Kiểm tra Revision | Revision 15 đã Healthy. Stable Hash và Current Hash cùng là 84d654bbb6. Số Revision tăng nhưng cấu hình Pod đã trở về bản Blue. |
| 13:04–13:18 | Kiểm tra ReplicaSet | Lệnh get rs lọc các nhóm của PostService. Bản Green 6697d8dfb6 vẫn có 0 Pod, bản Blue có một Pod sẵn sàng. |
| 13:18–13:31 | Kiểm tra ReplicaSet | Bản hoàn nguyên sử dụng lại nhóm Pod ổn định. Không cần duyệt chuyển lưu lượng sang phiên bản đã hủy. |
| 13:31–13:47 | Phục hồi hoàn tất | Abort giữ Blue phục vụ. Git Revert đưa cấu hình về bản ổn định. Argo CD xác nhận ứng dụng đã Synced và Healthy. |

**Chốt clip**  Người vận hành hủy Green. Git Revert đưa Git về cấu hình Blue và Rollout về Revision 15.

<a id="clip-07-1"></a>
## 07.1 - Auto Scaling toàn hệ thống - Tăng tải và mở rộng

**Câu hỏi mở đầu**  Tăng tải làm thay đổi số Pod hay số máy?

Ghi số worker và số Pod Gateway trước khi chạy k6.

**Trình tự trên màn hình**  HPA → Grafana → k6 → sự kiện Kubernetes → lịch sử AWS

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:10 | Tự động mở rộng | Phần 1 theo dõi hai cấp điều chỉnh tài nguyên của BlogApp. HPA thay đổi số Pod, còn Cluster Autoscaler điều chỉnh số máy. |
| 00:10–00:22 | Kiểm tra node | Lệnh get nodes liệt kê một máy điều phối và ba máy worker. Cả bốn node đã Ready ngay từ đầu đoạn quay. |
| 00:22–00:35 | Kiểm tra HPA | Lệnh get hpa cho biết đối tượng được điều chỉnh là API Gateway. HPA theo dõi CPU để chọn số bản sao phù hợp. |
| 00:35–00:46 | Kiểm tra HPA | Cột TARGETS đặt mức CPU đo được cạnh mục tiêu 60%. MINPODS và MAXPODS giới hạn Gateway từ 1 đến 2 Pod. |
| 00:46–00:56 | Kiểm tra HPA | Lệnh get rollouts cho thấy mỗi thành phần đang có một bản sẵn sàng. Ta sẽ theo dõi riêng Gateway khi tăng số yêu cầu. |
| 00:56–01:08 | Bộ điều khiển | Lệnh get deploy cluster-autoscaler trả về READY 1/1. Bộ điều khiển số worker đang hoạt động trong namespace kube-system. |
| 01:08–01:20 | Chính sách HPA | Lệnh describe hpa hiển thị mức CPU hiện tại và mục tiêu. Tỷ lệ được tính theo lượng CPU mà Pod yêu cầu cấp trước. |
| 01:20–01:33 | Chính sách HPA | Scale Up có cửa sổ ổn định bằng 0 giây. Khi có đề xuất tăng hợp lệ, HPA không phải chờ qua cửa sổ này. |
| 01:33–01:45 | Chính sách HPA | Scale Down có cửa sổ ổn định 180 giây. HPA giữ lại đề xuất cao gần đây để tránh giảm Pod quá sớm. |
| 01:45–01:57 | Chính sách HPA | AbleToScale và ScalingActive đều True. HPA có thể đọc số liệu và tính số bản sao cho Gateway. |
| 01:57–02:10 | Mốc trước khi tải | Rollout hiện có 1 Pod và HPA cũng đề xuất 1 Pod. Chưa có lý do để tăng số bản sao ở mức tải này. |
| 02:10–02:23 | Mở Grafana | Chọn bảng BlogApp / Gateway HPA của môi trường dev. Dùng cùng khoảng thời gian để đối chiếu CPU và số Pod. |
| 02:23–02:35 | Mở Grafana | Các ô đầu trang cho biết số bản hiện tại, số mong muốn, số Pod sẵn sàng và tỷ lệ sử dụng CPU. |
| 02:35–02:48 | Mở Grafana | Cả ba số đếm đều bằng 1. CPU chỉ ở mức vài phần trăm. Đường mục tiêu 60% nằm cao hơn nhiều so với mức hiện tại. |
| 02:48–03:02 | Mở Grafana | Hai đường trên biểu đồ CPU cho biết mức đo được và mục tiêu. Những đỉnh ngắn ở đầu biểu đồ chưa làm thay đổi số bản sao. |
| 03:02–03:16 | Mở Grafana | Gateway request rate biểu diễn số yêu cầu mỗi giây. Các ô HPA conditions cho biết bộ điều khiển có thể tính và áp dụng đề xuất. |
| 03:16–03:29 | Theo dõi trực tiếp | Lệnh watch chạy lại get hpa mỗi 2 giây. Dùng cột REPLICAS để theo dõi lúc số bản sao thay đổi. |
| 03:29–03:42 | Theo dõi trực tiếp | Giữ phiên theo dõi trên cụm và mở terminal khác để tạo tải. Nhờ đó có thể đối chiếu lượng yêu cầu với phản ứng của HPA. |
| 03:42–03:56 | Chuẩn bị k6 | k6 mô phỏng nhiều người dùng cùng gọi API. Bài thử này đọc thông tin người dùng, bài viết và bình luận. |
| 03:56–04:10 | Chuẩn bị k6 | Chuyển tới kho blog-gitops, nơi lưu kịch bản kiểm thử. Tệp tests/k6/blogapp-read.js mô tả các yêu cầu cần gửi. |
| 04:10–04:24 | Chuẩn bị k6 | BASE_URL chọn địa chỉ HTTPS của BlogApp dev. Thông tin đăng nhập được truyền cho kịch bản khi chạy. |
| 04:24–04:38 | Thử tải nhẹ | Chạy thử với tải thấp để kiểm tra phản hồi trước khi tăng tải. Mỗi bước kiểm tra cả mã HTTP và cấu trúc JSON. |
| 04:38–04:50 | Thử tải nhẹ | Các dấu tích xanh xác nhận ba API trả HTTP 200 và JSON hợp lệ. http_req_failed bằng 0% trong lượt thử này. |
| 04:50–05:02 | Thử tải nhẹ | http_req_duration đo thời gian phản hồi của từng yêu cầu. p95 là ngưỡng mà khoảng 95% yêu cầu hoàn tất trong thời gian đó. |
| 05:02–05:15 | Tăng lên 3 người | Tùy chọn --vus 3 tạo ba người dùng ảo hoạt động đồng thời. --duration 3m đặt thời lượng chạy là ba phút. |
| 05:15–05:27 | Tăng lên 3 người | Kịch bản lặp lại chuỗi yêu cầu đọc trong thời gian chạy. Một người dùng ảo có thể gửi nhiều yêu cầu liên tiếp. |
| 05:27–05:39 | CPU tăng | Cột TARGETS ghi nhận CPU khoảng 43% so với mục tiêu 60%. Gateway vẫn có một bản sao ở thời điểm quan sát này. |
| 05:39–05:53 | CPU tăng | Trên Grafana, đường CPU đã tăng so với mốc ban đầu. Số bản hiện tại và mong muốn vẫn ở mức 1. |
| 05:53–06:06 | CPU tăng | Đọc hai biểu đồ cùng thời điểm để thấy độ trễ giữa các lần đo. HPA ra quyết định khi nhận được số liệu mới. |
| 06:06–06:19 | CPU tăng | So sánh đường CPU với vạch mục tiêu 60%. Khi nhu cầu tăng, HPA có thể đề xuất thêm một bản sao. |
| 06:19–06:32 | Gateway mở rộng | Số bản mong muốn tăng lên 2. Kubernetes tạo thêm Pod. Theo dõi Ready pods để biết khi nào bản mới đủ điều kiện phục vụ. |
| 06:32–06:44 | Gateway mở rộng | Lệnh get hpa ghi nhận CPU đã vượt mục tiêu và REPLICAS bằng 2. Đây là giới hạn trên đã cấu hình cho Gateway. |
| 06:44–06:56 | Tăng lên 10 người | Lượt tiếp theo đặt --vus 10 và --duration 3m. Giữ cùng kịch bản đọc để so sánh ở mức tải cao hơn. |
| 06:56–07:09 | Tăng lên 10 người | k6 chạy trên máy tạo tải và gửi yêu cầu qua HTTPS. Thông tin đầu ra cho biết tệp kiểm thử và số người dùng ảo. |
| 07:09–07:22 | Giới hạn mở rộng | CPU có lúc đạt khoảng 80% so với mục tiêu 60%. HPA vẫn giữ 2 bản vì MAXPODS đã đặt bằng 2. |
| 07:22–07:36 | Giới hạn mở rộng | Khi đã chạm mức tối đa, HPA không tạo bản thứ ba. Cần xem đồng thời độ trễ và tỷ lệ lỗi để đánh giá khả năng phục vụ. |
| 07:36–07:50 | Theo dõi tải | k6 tiếp tục lặp các yêu cầu trong ba phút. Mỗi vòng kiểm tra lần lượt các API theo kịch bản. |
| 07:50–08:04 | Theo dõi tải | Số người dùng ảo là số luồng hoạt động đồng thời. Số yêu cầu mỗi giây còn phụ thuộc thời gian phản hồi và thời gian chờ. |
| 08:04–08:18 | Theo dõi tải | Khi bài thử kết thúc, xem http_req_failed và số vòng hoàn thành. Kết quả gửi yêu cầu và kết quả ghi tệp báo cáo được kiểm tra riêng. |
| 08:18–08:29 | Kết quả k6 | Kết quả ghi nhận 4.109 yêu cầu HTTP và 1.369 vòng hoàn thành. Tại 08:26, k6 ghi khoảng 22,6 yêu cầu/giây, 0% lỗi HTTP. p95 của một vòng lặp là 1,48 giây, bao gồm nhiều yêu cầu. |
| 08:29–08:41 | Kết quả k6 | Dòng lỗi cuối cho biết k6 không ghi được tệp tổng kết JSON. Đường dẫn không tồn tại, nhưng số liệu vẫn hiển thị trên terminal. |
| 08:41–08:54 | Sự kiện tăng Pod | Lệnh describe hpa cho biết vì sao số bản sao thay đổi. Tìm sự kiện SuccessfulRescale ở cuối kết quả. |
| 08:54–09:06 | Sự kiện tăng Pod | New size: 2 xác nhận HPA tăng Gateway lên hai bản. Lý do được ghi nhận là CPU vượt ngưỡng mục tiêu. |
| 09:06–09:19 | Sự kiện tăng Pod | Khi tải giảm, CPU đã xuống dưới 60% nhưng vẫn còn 2 Pod. Cửa sổ ổn định giúp tránh thu hồi ngay khi mức tải vừa giảm. |
| 09:19–09:32 | Đối chiếu Grafana | Trên biểu đồ, số bản mong muốn tăng trước khi Pod mới sẵn sàng. Các đường gặp lại nhau khi cả hai Pod đều có thể phục vụ. |
| 09:32–09:45 | Đối chiếu Grafana | Cột AGE trong Kubernetes giúp phân biệt tài nguyên cũ và mới. Đối chiếu với thời gian của sự kiện tăng số bản sao. |
| 09:45–09:58 | Đối chiếu Grafana | Sau đợt tải, theo dõi đường CPU và mức mong muốn. HPA đánh giá lại nhu cầu dựa trên những mẫu gần đây. |
| 09:58–10:11 | Kiểm tra hạ tầng | HPA điều chỉnh số Pod trong cụm. Để biết vì sao có thêm worker, cần xem lịch sử Cluster Autoscaler và AWS. |
| 10:11–10:24 | Kiểm tra hạ tầng | Lệnh get nodes -o wide hiển thị địa chỉ nội bộ và trạng thái. Danh sách có ba worker cùng một máy điều phối. |
| 10:24–10:37 | Kiểm tra hạ tầng | Lọc nhật ký Cluster Autoscaler theo quyết định tăng số máy. Dòng Final scale-up plan ghi nhóm máy được chọn và mức tăng. |
| 10:37–10:50 | Lịch sử thêm máy | Nhóm worker đã có kế hoạch tăng từ 1 lên 2 máy. Đây là số máy trong một nhóm, không phải tổng số worker của cụm. |
| 10:50–11:03 | Lịch sử thêm máy | Dòng ScaledUpGroup xác nhận bộ điều khiển yêu cầu tăng quy mô. Kiểm tra tiếp Pod nào đã khiến nhóm cần thêm chỗ. |
| 11:03–11:16 | Lịch sử thêm máy | Nhật ký TriggeredScaleUp nhắc tới Pod CommentService. Sự kiện này thuộc lịch sử triển khai trước lượt tạo tải Gateway. |
| 11:16–11:28 | Lịch sử thêm máy | Lệnh get pods -o wide cho thấy worker đang chạy CommentService. Không thể quy lần thêm máy trước đó cho bài thử k6 vừa quay. |
| 11:28–11:41 | Đối chiếu AWS | Mở EC2 Auto Scaling Groups để xem các nhóm worker. Mỗi nhóm quản lý số máy EC2 trong vùng sẵn sàng tương ứng. |
| 11:41–11:54 | Đối chiếu AWS | Đối chiếu tên nhóm trên AWS với tên ghi trong nhật ký. Desired capacity là số máy AWS được yêu cầu duy trì. |
| 11:54–12:07 | Đối chiếu AWS | Chọn nhóm worker và mở lịch sử hoạt động. Các cột thời gian và nguyên nhân giúp xác định lần thay đổi phù hợp. |
| 12:07–12:21 | Lịch sử EC2 | Activity history ghi cả thao tác khởi tạo và thu hồi máy. Successful cho biết AWS đã hoàn tất hoạt động tương ứng. |
| 12:21–12:34 | Lịch sử EC2 | Tìm dòng Launching a new EC2 instance và đọc cột Cause. AWS ghi rõ mức dung lượng mong muốn trước và sau thay đổi. |
| 12:34–12:48 | Lịch sử EC2 | Đối chiếu mốc tăng từ 1 lên 2 với sự kiện của Cluster Autoscaler. Lịch sử này giải thích vì sao cụm đã có ba worker khi bắt đầu quay. |
| 12:48–13:01 | Lịch sử EC2 | Hai phép kiểm tra cho thấy cách hệ thống điều chỉnh Pod và máy. Mỗi kết luận dựa trên sự kiện của đúng bộ điều khiển. |
| 13:01–13:14 | Gateway giảm tải | Grafana cho thấy số bản Gateway tăng từ 1 lên 2 rồi trở về 1. Tiếp theo, kiểm tra điều kiện để thu hồi worker dư. |

**Chốt clip**  Gateway tăng từ 1 lên 2 Pod rồi về 1. Lần thêm worker thuộc sự kiện trước đó của CommentService.

<a id="clip-07-2"></a>
## 07.2 - Auto Scaling toàn hệ thống - Giảm tải và thu hồi worker

**Câu hỏi mở đầu**  Khi nào một worker có thể được thu hồi?

Bắt đầu với ba worker và theo dõi vị trí CommentService.

**Trình tự trên màn hình**  Cluster Autoscaler → xếp lại Pod → EC2 → Argo CD → BlogApp

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:09 | Thu hồi worker | Phần 2 theo dõi cách cụm giảm từ ba worker về hai. Điều kiện quan trọng là vẫn có chỗ chạy CommentService. |
| 00:09–00:19 | Máy có thể thu hồi | Cluster Autoscaler đánh dấu worker 10.10.10.249 là unneeded. Các dòng log lặp lại cho biết máy đã dư tài nguyên trong bao lâu. |
| 00:19–00:28 | Theo dõi Pod | Lệnh watch làm mới danh sách node và Pod bình luận mỗi 3 giây. Cột NODE cho biết từng Pod đang chạy trên máy nào. |
| 00:28–00:37 | Theo dõi Pod | Pod CommentService nằm trên worker có địa chỉ kết thúc bằng 249. Pod thử nghiệm scalein đang chạy trên một worker khác. |
| 00:37–00:48 | Mô phỏng xếp lịch | Simulating node removal nghĩa là thử tính phương án bỏ một worker. Bộ điều khiển kiểm tra xem các máy còn lại có nhận được Pod hay không. |
| 00:48–00:59 | Mô phỏng xếp lịch | Dòng may be removed cho biết máy đủ điều kiện trong lần mô phỏng. Cần chờ quyết định ScaleDown để biết lúc thu hồi thực sự. |
| 00:59–01:10 | Mô phỏng xếp lịch | Giá trị duration tăng qua từng lần đánh giá. Đây là thời gian máy liên tục được xem là không cần thiết. |
| 01:10–01:19 | Mô phỏng xếp lịch | Tên máy được tô đỏ vì khớp với bộ lọc nhật ký. Nhìn vào nội dung thông báo để phân biệt bước kiểm tra và lỗi. |
| 01:19–01:29 | Đối chiếu Grafana | Biểu đồ Gateway cho thấy số bản sao đã giảm từ 2 về 1. Số worker phải kiểm tra riêng trong Kubernetes và AWS. |
| 01:29–01:40 | Nhóm máy trên AWS | Mở Auto Scaling Groups để xem nhóm đang quản lý worker. So sánh số máy hiện có với dung lượng mong muốn của nhóm. |
| 01:40–01:51 | Nhóm máy trên AWS | Thẻ Activity ghi lại từng yêu cầu tăng hoặc giảm số máy. Dùng thời điểm và mã máy EC2 để đối chiếu với nhật ký trong cụm. |
| 01:51–02:01 | Chờ quyết định | Cluster Autoscaler tiếp tục đánh giá worker 10.10.10.249. Chỉ khi đủ thời gian chờ, bộ điều khiển mới yêu cầu thu hồi máy. |
| 02:01–02:11 | Chờ quyết định | Làm mới lịch sử hoạt động trên AWS. Dòng tạo máy trước đó là mốc đối chiếu cho lần thu hồi này. |
| 02:11–02:21 | Bắt đầu giảm máy | Khi thời gian máy dư đạt khoảng 5 phút, theo dõi thông báo ScaleDown. Nhật ký chỉ rõ worker cần loại và Pod cần bố trí lại. |
| 02:21–02:31 | Bắt đầu giảm máy | Dòng removing node xác nhận quyết định thu hồi worker. CommentService nằm trong danh sách Pod cần chuyển sang máy khác. |
| 02:31–02:42 | Bắt đầu giảm máy | Bộ điều khiển đánh dấu node sắp bị xóa và ngăn nhận Pod mới. Việc này tránh xếp thêm công việc lên máy đang được thu hồi. |
| 02:42–02:53 | Bắt đầu giảm máy | Sự kiện ScaleDown ghi lại yêu cầu gỡ worker khỏi nhóm máy. Bước tiếp theo là kiểm tra Pod thay thế có sẵn sàng hay chưa. |
| 02:53–03:02 | Kiểm tra Pod mới | SchedulingDisabled nghĩa là node không nhận Pod mới. Pod CommentService mới đang Running trên worker 10.10.11.13. |
| 03:02–03:12 | Kiểm tra Pod mới | Tên Pod và địa chỉ IP đã thay đổi, mã phiên bản vẫn giữ nguyên. Kubernetes đã tạo Pod thay thế trên máy còn lại. |
| 03:12–03:24 | Đối chiếu EC2 | Mở lại trang Auto Scaling Groups để kiểm tra tiến độ phía AWS. Theo dõi đúng nhóm đã chứa worker vừa được đánh dấu. |
| 03:24–03:35 | Đối chiếu EC2 | Activity history hiển thị thao tác Terminating EC2 instance. Đối chiếu mã máy với lần khởi tạo trước đó. |
| 03:35–03:46 | Đối chiếu EC2 | Cột Cause ghi nhận yêu cầu giảm dung lượng nhóm từ 2 xuống 1. Worker ở nhóm còn lại vẫn được duy trì. |
| 03:46–03:57 | Đối chiếu EC2 | Hai cột thời gian phân biệt lúc AWS bắt đầu và kết thúc thao tác. Tìm trạng thái Successful trên đúng dòng thu hồi. |
| 03:57–04:09 | AWS đã thu hồi | Successful xác nhận AWS đã kết thúc máy EC2 của nhóm này. Số worker của cả cụm cần được đếm lại từ Kubernetes. |
| 04:09–04:21 | AWS đã thu hồi | Quay lại danh sách nhóm để kiểm tra số máy còn hoạt động. Hai nhóm worker cùng đóng góp tài nguyên cho cụm dev. |
| 04:21–04:32 | Kiểm tra sau giảm | Nhật ký Cluster Autoscaler ghi nhận worker đã được loại bỏ. Tiếp theo, dùng get nodes để xác minh trực tiếp. |
| 04:32–04:44 | Kiểm tra sau giảm | Danh sách còn ba node Ready, gồm một máy điều phối và hai worker. Địa chỉ 10.10.10.249 không còn trong danh sách. |
| 04:44–04:56 | Phân bố Pod | Lệnh get pods -o wide hiển thị trạng thái, IP và node của từng Pod. Kiểm tra các dịch vụ sau khi cụm giảm một worker. |
| 04:56–05:08 | Phân bố Pod | Các Pod ứng dụng đều Running và sẵn sàng 1/1. Những dòng Completed là các tác vụ cập nhật dữ liệu đã kết thúc. |
| 05:08–05:19 | Phân bố Pod | Cột NODE cho thấy ứng dụng đang chạy trên hai worker còn lại. Kiểm tra riêng CommentService sau lần bố trí lại. |
| 05:19–05:31 | Kiểm tra HPA | Lệnh get hpa xác nhận API Gateway còn một bản sao. Mức CPU hiện tại thấp hơn mục tiêu 60%. |
| 05:31–05:44 | Kiểm tra Rollout | Lệnh get rollouts đối chiếu số bản mong muốn với số đang phục vụ. Cả năm thành phần đều có một bản sẵn sàng. |
| 05:44–05:54 | Kiểm tra Rollout | Hai lớp điều chỉnh đã về mức tải thấp. Gateway còn một Pod và cụm còn hai worker. |
| 05:54–06:06 | Kiểm tra trên AWS | Đối chiếu lần cuối thông tin nhóm và các máy đang hoạt động. Kết quả trên AWS bổ sung cho danh sách node trong Kubernetes. |
| 06:06–06:19 | Trạng thái GitOps | Mở Argo CD để kiểm tra các ứng dụng sau khi giảm tài nguyên. Đối chiếu hai trạng thái Healthy và Synced trên từng thẻ. |
| 06:19–06:31 | Thử truy cập | Mở địa chỉ công khai của BlogApp và đăng nhập. Bước này kiểm tra ứng dụng từ phía người dùng. |
| 06:31–06:40 | Kết quả | Danh sách bài viết tải được sau khi giảm từ ba worker về hai. CommentService đã có Pod thay thế trên máy còn lại. |

**Chốt clip**  Còn hai worker. Kiểm tra cả Pod thay thế lẫn khả năng đọc bài.

<a id="clip-08"></a>
## 08 - Observability End-to-End

**Câu hỏi mở đầu**  Một lượt đọc bài mất thời gian ở đâu?

Mở Grafana Explore và tạo lưu lượng từ BlogApp.

**Trình tự trên màn hình**  Prometheus → Loki → Tempo → Related logs

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:07 | Theo dấu yêu cầu | Một lượt xem bài viết đi qua những dịch vụ nào? Ta sẽ đối chiếu số liệu, nhật ký và thời gian xử lý trong Grafana. |
| 00:07–00:15 | Cụm giám sát | Lệnh get pods trong namespace monitoring liệt kê các thành phần. Cột READY cho biết số container đã sẵn sàng trong từng Pod. |
| 00:15–00:26 | Cụm giám sát | Lệnh get svc cho biết địa chỉ và cổng truy cập của mỗi dịch vụ. ClusterIP là địa chỉ dùng bên trong cụm Kubernetes. |
| 00:26–00:36 | Cụm giám sát | Prometheus cung cấp số liệu, Loki lưu nhật ký và Tempo lưu dấu vết. Grafana cho phép tra cứu cả ba nguồn trên cùng giao diện. |
| 00:36–00:46 | Lưu trữ | Lệnh get pvc liệt kê các yêu cầu cấp ổ đĩa cho hệ thống giám sát. Bound nghĩa là yêu cầu đã được gắn với một vùng lưu trữ. |
| 00:46–00:57 | Tạo lưu lượng | Đăng nhập BlogApp để thực hiện một chuỗi thao tác thực tế. Các yêu cầu HTTP sẽ để lại dữ liệu trong hệ thống giám sát. |
| 00:57–01:07 | Tạo lưu lượng | Mở Latest posts để tải danh sách bài viết. Yêu cầu đọc bài đi qua API Gateway tới PostService. |
| 01:07–01:18 | Tạo lưu lượng | Mở chi tiết bài viết và xem phần thảo luận. Một thao tác trên giao diện có thể tạo nhiều yêu cầu riêng biệt. |
| 01:18–01:30 | Tạo lưu lượng | Quay lại danh sách và mở công cụ dành cho nhà phát triển. Tab Network ghi lại các kết nối do trình duyệt thực hiện. |
| 01:30–01:42 | Góc nhìn trình duyệt | Quan sát từng dòng trong Network khi tải lại dữ liệu. Status là mã phản hồi, Time là thời gian chờ ở phía trình duyệt. |
| 01:42–01:54 | Góc nhìn trình duyệt | Mở lại bài viết để tạo thêm yêu cầu đọc và tải bình luận. Dùng thời điểm thao tác làm mốc đối chiếu trong Grafana. |
| 01:54–02:06 | Góc nhìn trình duyệt | Danh sách Network cho biết trình duyệt đã tải những tài nguyên nào. Các lệnh gọi API cần được phân biệt với tệp giao diện và hình ảnh. |
| 02:06–02:18 | Tổng quan Grafana | Chuyển từ một phiên trình duyệt sang số liệu toàn hệ thống. Các ô UP cho biết những đích giám sát đang phản hồi. |
| 02:18–02:30 | Tổng quan Grafana | Trong Explore, chọn Prometheus làm nguồn dữ liệu. Mỗi truy vấn sẽ trả về các chuỗi số liệu theo thời gian. |
| 02:30–02:42 | Khả năng thu thập | Truy vấn up lọc các đích trong namespace blogapp-dev. Giá trị 1 là lấy được số liệu, 0 là lần thu thập thất bại. |
| 02:42–02:54 | Khả năng thu thập | Mỗi đường ứng với một đích mà Prometheus theo dõi. Các nhãn job, pod và instance giúp xác định dịch vụ và địa chỉ. |
| 02:54–03:06 | Khả năng thu thập | Đường nằm ở mức 1 cho biết các lần thu thập đang thành công. Cần xem số liệu HTTP để biết ứng dụng xử lý bao nhiêu yêu cầu. |
| 03:06–03:18 | Đọc kết quả | Bảng bên dưới liên kết giá trị với từng Pod và cổng quản trị. Những đường trùng nhau trên đồ thị vẫn có các nhãn riêng. |
| 03:18–03:29 | Lưu lượng API | Đếm yêu cầu HTTP theo ứng dụng để so sánh các dịch vụ. Bộ lọc loại các đường dẫn quản trị bắt đầu bằng /actuator. |
| 03:29–03:40 | Lưu lượng API | Hàm rate tính mức tăng trung bình mỗi giây trong 5 phút. Kết quả biểu thị tốc độ xử lý, không phải tổng số lượt gọi. |
| 03:40–03:52 | Độ trễ p95 | histogram_quantile tính gần đúng phân vị 95 từ các nhóm thời gian. Nhân với 1.000 để đổi đơn vị từ giây sang mili giây. |
| 03:52–04:04 | Độ trễ p95 | p95 là ngưỡng mà khoảng 95% yêu cầu hoàn thành trong thời gian đó. Các đỉnh cho biết lúc nhóm yêu cầu chậm mất nhiều thời gian hơn. |
| 04:04–04:15 | So sánh dịch vụ | Đọc từng chuỗi theo nhãn application và đơn vị của truy vấn. Không so trực tiếp số yêu cầu mỗi giây với độ trễ tính bằng ms. |
| 04:15–04:27 | So sánh dịch vụ | Tại 04:16, đọc theo application. Gateway nhận 0,0778 yêu cầu/giây với p95 39,0 ms. UserAuthService chỉ nhận 0,0296 yêu cầu/giây nhưng có p95 cao nhất, 104 ms. |
| 04:27–04:39 | Từ số liệu đến log | Số liệu cho thấy xu hướng. Để xem một yêu cầu cụ thể, chuyển nguồn dữ liệu của Explore sang Loki. |
| 04:39–04:51 | Từ số liệu đến log | Loki tìm các dòng nhật ký trong khoảng thời gian đã chọn. Biểu đồ phía trên đếm dòng log theo thời gian và mức độ. |
| 04:51–05:03 | Đọc nhật ký | Mỗi dòng ghi thời điểm, tên dịch vụ và sự kiện nhận yêu cầu. method=GET cho biết đây là thao tác đọc dữ liệu. |
| 05:03–05:15 | Đọc nhật ký | trace_id liên kết các bước thuộc cùng một yêu cầu. span_id nhận diện một bước xử lý riêng trong hành trình đó. |
| 05:15–05:27 | Đọc nhật ký | Các dòng nhật ký có thể đến từ nhiều dịch vụ khác nhau. Lọc theo tên dịch vụ để thu hẹp phạm vi điều tra. |
| 05:27–05:39 | Lọc API Gateway | Chọn namespace blogapp-dev và service_name là api-gateway-server. Đây là nơi tiếp nhận yêu cầu trước khi chuyển tới dịch vụ phía sau. |
| 05:39–05:51 | Lọc API Gateway | Trong LogQL, toán tử \|= giữ lại dòng chứa chuỗi cần tìm. Ở đây chuỗi tìm kiếm là event=http_request_received. |
| 05:51–06:03 | Lọc API Gateway | Phần tô sáng đánh dấu nội dung trùng với bộ lọc. Mỗi dòng cho biết Gateway đã nhận một yêu cầu HTTP. |
| 06:03–06:16 | Mở dấu vết | Mở chi tiết một dòng log để tìm TraceID. Chọn View trace để xem các bước của cùng yêu cầu trong Tempo. |
| 06:16–06:28 | Mở dấu vết | Grafana mở dấu vết bên cạnh nhật ký đã chọn. Dùng mã trace để kiểm tra hai khung đang nói về cùng yêu cầu. |
| 06:28–06:40 | Đọc kết quả Tempo | Yêu cầu GET posts trả HTTP 200 trong khoảng 13,02 ms. Tempo ghi nhận 2 dịch vụ với tổng cộng 6 bước xử lý. |
| 06:40–06:53 | Đọc kết quả Tempo | Mỗi thanh ngang là một span, tức một bước xử lý có thời điểm bắt đầu và kết thúc riêng. Thanh dài hơn biểu thị thời gian lâu hơn. |
| 06:53–07:06 | Gateway → PostService | Thanh ngoài cùng thể hiện toàn bộ yêu cầu tại Gateway. Các thanh lồng bên dưới cho biết những lời gọi tiếp theo. |
| 07:06–07:18 | Gateway → PostService | Mở rộng PostService để xem các thao tác bên trong. Các bước con có thể diễn ra trong thời gian của bước cha. |
| 07:18–07:30 | Gateway → PostService | Không cộng tất cả độ dài thanh để tính tổng thời gian. Thời lượng của bước cha đã bao gồm các bước con nằm trong nó. |
| 07:30–07:42 | Đối chiếu yêu cầu | Trace ID trên đầu trang là khóa để tìm lại cùng giao dịch. Mã 200 cho biết yêu cầu đọc bài đã thành công. |
| 07:42–07:55 | Đối chiếu yêu cầu | So sánh thời gian tại Gateway với phần xử lý ở PostService. Khoảng chênh còn bao gồm thời gian chờ và các bước trung gian. |
| 07:55–08:06 | Tìm theo Trace ID | Quay lại Loki và tìm các dòng có chung mã trace. Bộ lọc giúp tách một yêu cầu giữa nhiều lượt gọi giống nhau. |
| 08:06–08:18 | Tìm theo Trace ID | Kết quả thu hẹp còn các dòng liên quan tới yêu cầu đã chọn. Đối chiếu tên dịch vụ và thời điểm ở từng dòng. |
| 08:18–08:30 | Tìm theo Trace ID | Chọn View trace để mở dấu vết thứ hai trong Tempo. Giữ khung nhật ký bên trái để tiện đối chiếu. |
| 08:30–08:42 | Yêu cầu thứ hai | Lượt GET posts này trả HTTP 200 trong khoảng 21,93 ms. Cùng đường dẫn nhưng thời gian xử lý có thể khác nhau. |
| 08:42–08:54 | Yêu cầu thứ hai | Tempo ghi nhận 2 dịch vụ và 6 span. Thanh của Gateway bao trùm thời gian gọi xuống PostService. |
| 08:54–09:06 | Yêu cầu thứ hai | Dòng GET /api/post/getAllPosts xác định API xử lý danh sách. PostService mất khoảng 7,37 ms cho bước này. |
| 09:06–09:18 | Phân tích độ trễ | Mở rộng các bước truy xuất dữ liệu bên trong PostService. So sánh độ dài và vị trí các thanh để tìm bước chiếm nhiều thời gian. |
| 09:18–09:30 | Phân tích độ trễ | Bước gọi HTTP bên trong Gateway kéo dài khoảng 9,66 ms. Thời gian này bao gồm cả lúc chờ PostService phản hồi. |
| 09:30–09:44 | Trở về nhật ký | Chọn Related logs để đi từ dấu vết về các dòng log liên quan. Không cần tìm lại thủ công trong toàn bộ nhật ký của cụm. |
| 09:44–09:59 | Kết quả đối chiếu | Mã trace được tô sáng trong log của PostService. Từ biểu đồ tổng quan, ta đã lần tới đúng yêu cầu và các bước xử lý. |

**Số liệu đối chiếu tại 04:16**

| Dịch vụ | Yêu cầu/giây trong 5 phút | p95 (ms) |
|---|---:|---:|
| API Gateway | 0,0778 | 39,0 |
| PostService | 0,0444 | 15,9 |
| UserAuthService | 0,0296 | 104 |
| CommentService | 0,00741 | 11,8 |

Bảng Grafana hiển thị nhiều dòng PostService. Đọc mỗi giá trị một lần theo nhãn `application` của truy vấn B và C. Không ghép chúng với cột Pod của truy vấn A.

**Chốt clip**  So sánh p95 của nhiều yêu cầu với thời lượng từng trace. Dùng trace_id để nối các log.

<a id="clip-09"></a>
## 09 - Alerting và Incident Response

**Câu hỏi mở đầu**  Mất metrics có đồng nghĩa ứng dụng dừng chạy?

Mở biểu đồ up và kênh nhận cảnh báo trước thử nghiệm.

**Trình tự trên màn hình**  NetworkPolicy → Prometheus → Alertmanager → Slack → khôi phục

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:03 | Cảnh báo Slack | Khi Prometheus mất kết nối với PostService, đội vận hành phát hiện và xử lý ra sao? |
| 00:03–00:08 | Trước sự cố | Truy vấn ALERTS tìm cảnh báo mất số liệu của PostService. Grafana chưa ghi nhận cảnh báo nào trong khoảng đang xem. |
| 00:08–00:14 | Trước sự cố | Truy vấn up kiểm tra lần thu thập số liệu gần nhất. Giá trị 1 cho biết Prometheus đã lấy được dữ liệu. |
| 00:14–00:19 | Trước sự cố | Bộ lọc giới hạn kết quả ở cổng quản trị của PostService trong môi trường blogapp-dev. |
| 00:19–00:25 | Giả lập sự cố | Lệnh bash chạy kịch bản diễn tập trên cụm dev. Script kiểm tra Pod đang phục vụ trước khi tạo sự cố. |
| 00:25–00:31 | Giả lập sự cố | Baseline OK xác nhận trạng thái ban đầu đạt yêu cầu. Script hẹn giờ tự gỡ quy tắc mạng sau 8 phút. |
| 00:31–00:37 | Giả lập sự cố | NetworkPolicy vừa tạo giới hạn kết nối đến Pod. Khi up giảm về 0, Prometheus đã bỏ lỡ một lần thu thập. |
| 00:37–00:44 | Mất số liệu | Đường biểu diễn hạ từ 1 xuống 0. Prometheus không đọc được số liệu từ cổng quản trị. |
| 00:44–00:51 | Mất số liệu | Giá trị up chỉ phản ánh kết quả thu thập số liệu. Muốn biết ứng dụng còn phục vụ hay không, cần kiểm tra thêm. |
| 00:51–00:58 | Chờ xác nhận | Pod vẫn Ready. HTTP 403 cho biết yêu cầu bị từ chối. Mã này chưa xác nhận một thao tác nghiệp vụ thành công. |
| 00:58–01:05 | Chờ xác nhận | Cảnh báo chuyển từ inactive sang pending. Prometheus chờ xem tình trạng mất số liệu có kéo dài đủ 2 phút. |
| 01:05–01:12 | Phát cảnh báo | Khi đủ thời gian chờ, cảnh báo chuyển sang firing. Dòng PASS xác nhận kịch bản đã kích hoạt được cảnh báo thật. |
| 01:12–01:19 | Phát cảnh báo | Alertmanager nhận cảnh báo từ Prometheus và gửi thông báo tới kênh Slack của môi trường dev. |
| 01:19–01:26 | Kiểm tra Slack | Trong kênh blogapp-dev-alerts, tìm BlogAppMetricsUnavailable. Các tin báo thiếu bộ nhớ thuộc một sự cố khác. |
| 01:26–01:32 | Kiểm tra Slack | Thông báo FIRING chỉ rõ dịch vụ bị ảnh hưởng là postservice. Prometheus đã mất số liệu trong ít nhất 2 phút. |
| 01:32–01:37 | Kiểm tra Slack | Tên dịch vụ và namespace trong tin nhắn giúp xác định cần kiểm tra Pod nào trong Kubernetes. |
| 01:37–01:43 | Kiểm tra Pod | Lệnh get pods -o wide cho thấy Pod đang Running, sẵn sàng 1/1 và chưa khởi động lại lần nào. |
| 01:43–01:49 | Kiểm tra Service | Lệnh get svc cho thấy PostService có IP nội bộ 172.30.190.248 và nhận kết nối TCP trên cổng 8080. |
| 01:49–01:56 | Kiểm tra Service | Lệnh get endpointslice tìm địa chỉ Pod đứng sau Service. Địa chỉ 172.20.28.17 khớp với IP của Pod vừa kiểm tra. |
| 01:56–02:03 | Khoanh vùng lỗi | Lệnh get networkpolicy liệt kê quy tắc mạng trong blogapp-dev. Quy tắc diễn tập chọn đúng phiên bản PostService đang chạy. |
| 02:03–02:10 | Khoanh vùng lỗi | Lệnh describe networkpolicy cho biết Pod nào chịu tác động và cổng nào được phép nhận kết nối. |
| 02:10–02:16 | Khoanh vùng lỗi | Quy tắc chỉ cho phép kết nối vào cổng 8080. Prometheus không thể truy cập cổng quản trị 9090. |
| 02:16–02:22 | Gỡ giới hạn mạng | Lệnh delete networkpolicy gỡ quy tắc diễn tập. Kết quả deleted xác nhận Kubernetes đã xóa quy tắc này. |
| 02:22–02:28 | Gỡ giới hạn mạng | Lệnh get networkpolicy trả về No resources found. Trong namespace blogapp-dev không còn quy tắc mạng nào. |
| 02:28–02:36 | Gỡ giới hạn mạng | Lệnh systemctl stop dừng bộ hẹn giờ dọn dẹp vì quy tắc thử nghiệm đã được gỡ thủ công. |
| 02:36–02:39 | Kiểm tra lại | Trang BlogApp hiển thị nội dung bài viết. Tiếp theo, kiểm tra đường thu thập số liệu trên Grafana. |
| 02:39–02:46 | Kiểm tra lại | Đường up tăng từ 0 lên 1 ở cuối biểu đồ. Prometheus đã đọc được số liệu của PostService trở lại. |
| 02:46–02:52 | Kiểm tra lại | Khoảng nằm ngang ở mức 0 ghi lại thời gian mất số liệu. Các điểm mới ở mức 1 cho thấy việc thu thập đã phục hồi. |
| 02:52–02:59 | Đối chiếu GitOps | Mở Argo CD để kiểm tra trạng thái triển khai sau khi gỡ quy tắc mạng tạm thời. |
| 02:59–03:05 | Đối chiếu GitOps | Healthy cho biết Argo CD đánh giá tài nguyên hoạt động tốt. Synced cho biết cấu hình được quản lý đã khớp với Git. |
| 03:05–03:12 | Đối chiếu GitOps | Trong ứng dụng blogapp-dev, Sync OK cho biết lần đồng bộ gần nhất đã hoàn tất thành công. |
| 03:12–03:18 | Xác nhận phục hồi | Đồ thị up cho thấy đầy đủ ba giai đoạn thu thập thành công, gián đoạn rồi phục hồi. |
| 03:18–03:24 | Xác nhận phục hồi | Slack hiển thị RESOLVED cho cùng cảnh báo của PostService. Đối chiếu với FIRING để xác nhận đúng sự cố vừa xử lý. |
| 03:24–03:30 | Xác nhận phục hồi | FIRING lúc 19:21 và RESOLVED lúc 19:26. Đây là hai mốc thông báo trên Slack, không phải thời gian API ngừng chạy. |
| 03:30–03:36 | Kiểm tra cuối | Lệnh get pods cho thấy 5 Pod ứng dụng đang chạy. Ba tác vụ cập nhật cơ sở dữ liệu đã hoàn tất. |
| 03:36–03:42 | Kiểm tra cuối | Lệnh get networkpolicy xác nhận đã dọn quy tắc thử nghiệm. Tiếp theo, get applications kiểm tra các ứng dụng trong Argo CD. |
| 03:42–03:48 | Kiểm tra cuối | Cả 16 ứng dụng đều hiển thị Synced và Healthy. PostService vẫn chạy với số lần khởi động lại bằng 0. |
| 03:48–03:56 | Kết quả | Sau khi gỡ quy tắc mạng, chỉ số up trở lại 1. Slack xác nhận sự cố đã kết thúc. PostService không cần khởi động lại. |

**Chốt clip**  Sau khi gỡ giới hạn, up về 1 và Slack báo RESOLVED. Pod không khởi động lại.

<a id="clip-12"></a>
## 12 - RDS Point-in-Time Recovery

**Câu hỏi mở đầu**  Lấy lại dữ liệu đã xóa mà vẫn giữ các thay đổi mới ra sao?

Xác nhận bản sao lưu và phạm vi bảng thử riêng trên dev.

**Trình tự trên màn hình**  Mốc UTC → RDS tạm → đối chiếu → rollback thử → commit → dọn tài nguyên

| Thời gian | Cảnh | Lời dẫn và cách đọc kết quả |
|---|---|---|
| 00:00–00:10 | Phục hồi RDS | Nếu xóa nhầm 1.000 bài viết, làm sao lấy lại dữ liệu mà vẫn giữ các giao dịch mới trên máy chủ chính? |
| 00:10–00:21 | Máy chủ nguồn | Trong Amazon RDS, chọn blogapp-dev ở Singapore. Đây là máy chủ MySQL mà ứng dụng đang sử dụng. |
| 00:21–00:33 | Máy chủ nguồn | Kiểm tra thông tin kết nối và mạng của máy chủ nguồn. Khi phục hồi, BlogApp vẫn dùng địa chỉ kết nối hiện tại. |
| 00:33–00:46 | Máy chủ nguồn | Ghi nhận phiên bản MySQL, loại máy và cấu hình lưu trữ. Các thông số này giúp chọn cấu hình tương thích cho bản tạm. |
| 00:46–00:59 | Hạ tầng AWS | Mở kho blog-infra để đối chiếu cấu hình hạ tầng. Terraform lưu các tham số triển khai dưới dạng mã. |
| 00:59–01:12 | Hạ tầng AWS | Phần cấu hình mô tả các tài nguyên của môi trường dev. Cần kiểm tra thêm trên AWS để biết trạng thái thực tế. |
| 01:12–01:25 | Sao lưu tự động | RDS lưu bản sao dữ liệu và nhật ký giao dịch. Kết hợp hai nguồn này cho phép phục hồi theo thời điểm. |
| 01:25–01:37 | Sao lưu tự động | Mục Maintenance & backups cho biết chính sách sao lưu. Môi trường dev giữ lịch sử phục hồi trong một ngày. |
| 01:37–01:48 | Kiểm tra snapshot | Snapshot lưu trạng thái dữ liệu tại một thời điểm. Chọn nhóm Automated để xem những bản do RDS tạo tự động. |
| 01:48–02:00 | Kiểm tra snapshot | Mỗi dòng là một bản sao với thời gian tạo riêng. Trạng thái Available cho biết bản sao đã sẵn sàng sử dụng. |
| 02:00–02:11 | Đối chiếu bằng CLI | Lệnh describe-db-instances đọc cấu hình máy chủ từ AWS. Các cột trong bảng được chọn bằng tham số --query. |
| 02:11–02:22 | Đối chiếu bằng CLI | BackupDays bằng 1, Encrypted là True và Public là False. Dữ liệu được mã hóa và máy chủ không mở truy cập công khai. |
| 02:22–02:33 | Cửa sổ phục hồi | Lệnh describe-db-instance-automated-backups trả về RestoreWindow. Hai mốc UTC giới hạn khoảng thời gian có thể khôi phục. |
| 02:33–02:44 | Cửa sổ phục hồi | Lệnh describe-db-snapshots lọc các bản sao tự động của blogapp-dev. Cột Created ghi thời điểm tạo, Status ghi trạng thái từng bản. |
| 02:44–02:56 | Cửa sổ phục hồi | Cả bốn bản sao được liệt kê đều ở trạng thái available. Để chọn mốc phục hồi cụ thể, ta dùng cửa sổ thời gian của RDS. |
| 02:56–03:08 | Dữ liệu mẫu | Chuyển vào thư mục chứa các script diễn tập. Bảng posts nằm trong schema riêng, tách khỏi dữ liệu người dùng. |
| 03:08–03:20 | Dữ liệu mẫu | Lệnh python demo.py show đọc bảng thử nghiệm trên blogapp-dev. Script dùng TLS để bảo vệ kết nối tới MySQL. |
| 03:20–03:32 | Dữ liệu mẫu | Rows bằng 1000 là tổng số bản ghi trước sự cố. Màn hình chỉ in ba dòng đầu và ba dòng cuối để dễ đối chiếu. |
| 03:32–03:43 | Dữ liệu mẫu | MATCH 1000/1000 xác nhận từng ID và tiêu đề đều khớp mẫu. Chỉ đếm số dòng sẽ không phát hiện được tiêu đề sai. |
| 03:43–03:55 | Chọn mốc phục hồi | Lệnh cat point.txt đọc thời điểm đã lưu sau khi ghi dữ liệu. Mốc cần khôi phục là 16:14:31 UTC ngày 21/12/2026. |
| 03:55–04:07 | Chọn mốc phục hồi | Lệnh demo.py point so sánh mốc đã chọn với cửa sổ của AWS. Earliest là thời điểm sớm nhất, Latest là thời điểm mới nhất. |
| 04:07–04:18 | Chọn mốc phục hồi | READY xác nhận mốc đã chọn nằm giữa hai giới hạn. Khi đó bản sao phục hồi có thể chứa đủ dữ liệu trước khi xóa. |
| 04:18–04:30 | Kiểm tra an toàn | Lệnh demo.py check kiểm tra đúng bảng và 1.000 bản ghi mẫu. Bước này chưa thay đổi dữ liệu. |
| 04:30–04:41 | Kiểm tra an toàn | Preflight PASS xác nhận bảng dùng InnoDB, không có trigger hay khóa ngoại có thể gây ảnh hưởng ngoài phạm vi diễn tập. |
| 04:41–04:54 | Giả lập sự cố | Đọc lại bảng ngay trước khi xóa để ghi nhận trạng thái ban đầu. Kết quả vẫn là 1.000 bản ghi khớp mẫu. |
| 04:54–05:05 | Giả lập sự cố | Lệnh demo.py delete-demo yêu cầu xác nhận tên bảng. Nhập DELETE-1000 để xóa đúng bộ dữ liệu diễn tập. |
| 05:05–05:16 | Giả lập sự cố | COMMITTED UTC đánh dấu lúc MySQL lưu giao dịch xóa. Rows bằng 0 cho thấy bảng thử nghiệm đã trống. |
| 05:16–05:28 | Giả lập sự cố | Chạy lại demo.py show bằng kết nối mới. Kết quả vẫn là 0 dòng. Giao dịch đã commit nên không thể hoàn tác bằng ROLLBACK. |
| 05:28–05:40 | Khôi phục theo mốc | Trở lại RDS và chọn blogapp-dev làm nguồn. Restore to point in time sẽ tạo một máy chủ riêng. |
| 05:40–05:52 | Khôi phục theo mốc | PITR là cách dựng lại toàn bộ máy chủ tại một thời điểm. Ta sẽ chỉ chép phần dữ liệu bị mất từ bản này về nguồn. |
| 05:52–06:04 | Chọn Custom | Chọn thời điểm cụ thể thay vì mốc mới nhất. Bản mới nhất có thể đã ghi nhận thao tác xóa. |
| 06:04–06:17 | Chọn Custom | Đối chiếu ngày và múi giờ của biểu mẫu với point.txt. 16:14:31 UTC tương ứng 23:14:31 tại Việt Nam. |
| 06:17–06:30 | Chọn Custom | Mốc này nằm sau khi tạo đủ 1.000 dòng và trước giao dịch xóa. Hai điều kiện giúp chọn đúng phiên bản dữ liệu cần lấy lại. |
| 06:30–06:42 | Máy chủ tạm | Đặt tên blogapp-dev-pitr-lab để phân biệt với máy chủ nguồn. Ứng dụng vẫn kết nối tới blogapp-dev. |
| 06:42–06:54 | Máy chủ tạm | Chọn cấu hình máy tương thích với MySQL nguồn. Bản tạm chỉ phục vụ đối chiếu và lấy lại dữ liệu. |
| 06:54–07:06 | Mạng riêng | Chọn mạng VPC và nhóm subnet của môi trường dev. Máy chủ tạm chứa bản sao của toàn bộ cơ sở dữ liệu. |
| 07:06–07:19 | Mạng riêng | Tắt truy cập công khai và chọn nhóm bảo mật riêng. Chỉ máy automation được phép kết nối MySQL qua cổng 3306. |
| 07:19–07:32 | Cấu hình phục hồi | Đối chiếu nhóm tham số MySQL và các tùy chọn lưu trữ. Giữ mã hóa cho dữ liệu trên máy chủ tạm. |
| 07:32–07:46 | Cấu hình phục hồi | Kiểm tra các tùy chọn giám sát và sao lưu trước khi tạo máy. Các thiết lập ở đây áp dụng cho bản phục hồi. |
| 07:46–08:00 | Cấu hình phục hồi | Đối chiếu lại cấu hình và tên máy đích. Bản tạm sẽ được xóa sau khi đối chiếu dữ liệu thành công. |
| 08:00–08:13 | Bắt đầu phục hồi | Gửi yêu cầu Restore để AWS dựng lại máy chủ tại mốc đã chọn. RDS áp dụng các giao dịch cần thiết từ nhật ký. |
| 08:13–08:25 | Bắt đầu phục hồi | Danh sách RDS xuất hiện thêm blogapp-dev-pitr-lab. Creating cho biết AWS vẫn đang tạo tài nguyên. |
| 08:25–08:39 | Theo dõi tiến độ | Theo dõi riêng trạng thái của hai máy chủ. Máy nguồn vẫn Available trong lúc AWS chuẩn bị bản phục hồi. |
| 08:39–08:52 | Theo dõi tiến độ | Các bước khởi tạo và sao lưu có thể mất vài phút. Chỉ tiếp tục đối chiếu khi máy tạm đã nhận được kết nối. |
| 08:52–09:05 | Hai máy độc lập | Khi cả hai máy cùng Available, mở thông tin máy tạm. Kiểm tra nhật ký để biết AWS đã phục hồi về thời điểm nào. |
| 09:05–09:18 | Hai máy độc lập | Trong Logs & events, tìm sự kiện Restored from DB instance. Tên nguồn cần khớp với blogapp-dev. |
| 09:18–09:31 | Hai máy độc lập | Dòng Restored ghi mốc 16:14:31 UTC ngày 21/12/2026. Đây là thời điểm dữ liệu được dựng lại, khác với giờ hoàn tất. |
| 09:31–09:44 | Kiểm tra kết nối | Hai máy chủ có hai địa chỉ kết nối riêng. Script dùng hai đường hầm SSM để tránh nhầm nguồn và bản tạm. |
| 09:44–09:58 | Kiểm tra kết nối | Trong Connectivity & security, kiểm tra VPC và nhóm bảo mật. Publicly accessible đặt ở No để máy tạm nằm trong mạng riêng. |
| 09:58–10:13 | Kiểm tra kết nối | Cổng 19306 trên máy quay dẫn tới nguồn, 19307 dẫn tới bản tạm. Cả hai đường hầm đều kết nối tới MySQL qua máy automation. |
| 10:13–10:26 | Đối chiếu dữ liệu | Quay lại terminal và đọc bảng trên máy chính bằng demo.py show. Việc tạo máy tạm chưa chép dữ liệu trở về nguồn. |
| 10:26–10:38 | Đối chiếu dữ liệu | Rows bằng 0 xác nhận bảng thử nghiệm trên nguồn vẫn trống. Tiếp theo, đọc cùng bảng trên cả hai máy. |
| 10:38–10:50 | Đối chiếu dữ liệu | Lệnh compare.py kiểm tra TLS và mã định danh của hai máy MySQL. Các truy vấn đối chiếu chỉ đọc dữ liệu. |
| 10:50–11:02 | Đối chiếu dữ liệu | Source có 0 dòng, Restore có 1.000 dòng. Chênh lệch này cho thấy bản tạm chứa dữ liệu đã mất. |
| 11:02–11:14 | Đối chiếu dữ liệu | Các dòng đầu và cuối minh họa nội dung lấy lại được. Script còn kiểm tra từng cặp ID và tiêu đề trong toàn bộ bảng. |
| 11:14–11:27 | Đối chiếu dữ liệu | PITR MATCH xác nhận cả 1.000 dòng khớp dữ liệu ban đầu. Bây giờ có thể chuẩn bị nhập lại bảng thử nghiệm. |
| 11:27–11:39 | Phục hồi chọn lọc | Chép riêng các dòng đã xác minh giúp giữ nguyên dữ liệu khác và các giao dịch phát sinh sau mốc phục hồi trên máy chính. |
| 11:39–11:51 | Phục hồi chọn lọc | Lệnh recover.py check xác nhận đúng máy, đúng bảng và bảng đích trống. Preflight PASS cho biết có thể diễn tập mà chưa ghi thay đổi. |
| 11:51–12:04 | Thử hoàn tác | Lệnh recover.py rehearse thử chèn dữ liệu trong một giao dịch. Bảng đích được kiểm tra lại sau khi khóa để tránh xung đột. |
| 12:04–12:15 | Thử hoàn tác | SERIALIZABLE là mức cô lập giao dịch dùng khi nhập dữ liệu. Script đối chiếu đủ 1.000 dòng trước khi quyết định lưu. |
| 12:15–12:28 | Thử hoàn tác | ROLLBACK hủy toàn bộ thay đổi trong lần diễn tập. Một kết nối mới xác nhận bảng đích vẫn có 0 dòng. |
| 12:28–12:40 | Thử hoàn tác | Lệnh demo.py show đọc lại máy chính một lần nữa. Bảng vẫn trống nên có thể bắt đầu phục hồi chính thức. |
| 12:40–12:53 | Ghi dữ liệu | Lệnh recover.py apply yêu cầu xác nhận RESTORE-1000. Dữ liệu được đọc từ máy tạm và chèn vào bảng mẫu trên máy chính. |
| 12:53–13:04 | Ghi dữ liệu | Script khóa và kiểm tra bảng đích ngay trong giao dịch. Nếu phát hiện xung đột trước khi lưu, script sẽ hoàn tác. |
| 13:04–13:16 | Ghi dữ liệu | COMMIT confirmed cho biết MySQL đã lưu giao dịch. Kết nối mới đọc được đủ 1.000 dòng trên blogapp-dev. |
| 13:16–13:30 | Kiểm tra toàn vẹn | Lệnh demo.py show hiển thị lại các dòng đầu và cuối. Kết quả MATCH xác nhận dữ liệu khớp với mẫu ban đầu. |
| 13:30–13:45 | Kiểm tra toàn vẹn | Lệnh recover.py verify đối chiếu trực tiếp hai máy chủ. VERIFIED xác nhận cả 1.000 ID và tiêu đề đều giống nhau. |
| 13:45–13:57 | Thử ứng dụng | Mở BlogApp để kiểm tra luồng sử dụng thực tế. Dữ liệu diễn tập nằm ở schema riêng nên không hiện trên trang. |
| 13:57–14:10 | Thử ứng dụng | Tạo một bài viết mới sau khi phục hồi. Thao tác này kiểm tra khả năng ghi dữ liệu qua giao diện. |
| 14:10–14:21 | Thử ứng dụng | Kiểm tra bài viết và phần bình luận trên trang. Ứng dụng vẫn sử dụng địa chỉ kết nối cơ sở dữ liệu ban đầu. |
| 14:21–14:34 | Kiểm tra trước khi xóa | Lệnh describe-db-instances liệt kê cả hai máy đang hoạt động. Máy chính có bảo vệ chống xóa. Máy tạm không bật tùy chọn này. |
| 14:34–14:46 | Thu hồi máy tạm | Chọn đúng blogapp-dev-pitr-lab trong RDS. Giữ nguyên máy nguồn blogapp-dev cùng chính sách sao lưu. |
| 14:46–14:58 | Thu hồi máy tạm | Sau khi xác minh dữ liệu, chọn Delete cho máy phục hồi. Kiểm tra lại tên trong hộp xác nhận trước khi tiếp tục. |
| 14:58–15:10 | Thu hồi máy tạm | Bản tạm không cần thêm snapshot cuối hay bản sao lưu giữ lại. Các tùy chọn này chỉ áp dụng cho máy tạm đã chọn. |
| 15:10–15:23 | Thu hồi máy tạm | Xác nhận yêu cầu xóa máy tạm. RDS bắt đầu thu hồi tài nguyên, trong khi máy chính vẫn hoạt động. |
| 15:23–15:37 | Theo dõi thu hồi | Deleting cho biết AWS đang xử lý yêu cầu xóa. Chờ máy tạm biến mất trước khi thu hồi nhóm bảo mật. |
| 15:37–15:51 | Theo dõi thu hồi | RDS cần giải phóng giao diện mạng gắn với máy tạm. Khi còn giao diện sử dụng, AWS chưa cho phép xóa nhóm bảo mật. |
| 15:51–16:06 | Theo dõi thu hồi | Làm mới danh sách và kiểm tra máy còn lại là blogapp-dev. Máy nguồn phải ở trạng thái Available. |
| 16:06–16:20 | Dọn cấu hình mạng | Script cleanup-network.sh kiểm tra máy nguồn và tài nguyên tạm. Script sẽ dừng nếu RDS tạm vẫn còn tồn tại. |
| 16:20–16:34 | Dọn cấu hình mạng | Xác nhận CLEAN-LAB để thu hồi quyền kết nối tạm trên máy automation và xóa nhóm bảo mật dành riêng cho bản phục hồi. |
| 16:34–16:46 | Dọn cấu hình mạng | Temporary SG removed xác nhận nhóm bảo mật tạm đã được xóa. Kiểm tra lại danh sách máy chủ và chính sách sao lưu. |
| 16:46–16:56 | Phục hồi thành công | Chỉ còn blogapp-dev ở trạng thái Available, có bảo vệ chống xóa. Đã lấy lại đủ 1.000 bản ghi và giữ thời hạn sao lưu một ngày. |

**Chốt clip**  Khớp đủ 1.000 bản ghi. Ứng dụng giữ endpoint cũ. Máy tạm và nhóm bảo mật tạm đã được thu hồi.

# CIS IIS 10 Hardening

Đánh giá và củng cố **Microsoft IIS 10** trên **Windows Server 2022** theo **CIS Microsoft IIS 10 Benchmark v1.2.1**, chạy từ xa bằng **Ansible** lên **AWS EC2**. Đồ án môn NT542.

> [!WARNING]
> Công cụ này **sửa cấu hình hệ thống** (IIS, `machine.config`, SCHANNEL) và có thể tự khởi động lại máy. Chỉ dùng trên máy chủ lab, và **tạo snapshot EBS hoặc AMI** trước khi sửa.

## Cách hoạt động

```
Máy điều khiển (WSL + Ansible)  ── WinRM HTTPS :5986 ──>  EC2 Windows Server + IIS
                                <── báo cáo CSV / JSON / HTML ──
```

Ansible chép bộ script PowerShell lên EC2, chạy Audit hoặc Remediate, rồi tải báo cáo về `ansible/results/`. Trên EC2 không cần cài thêm phần mềm.

## Bắt đầu nhanh

**1. Trên EC2** (một lần): mở cổng `5986` và `3389` trong Security Group, **chỉ cho IP của bạn**. RDP vào và chạy bằng PowerShell Administrator:

- [`ansible/bootstrap/Enable-WinRM-HTTPS.ps1`](ansible/bootstrap/Enable-WinRM-HTTPS.ps1) để bật WinRM HTTPS.
- [`run/automation/scripts/00-Setup-Lab.ps1`](run/automation/scripts/00-Setup-Lab.ps1) để dựng site lab (cần thêm ổ D:).

**2. Trên máy điều khiển** (WSL Ubuntu), trong thư mục repo:

```bash
sudo apt install ansible python3-winrm
cd ansible
ansible-galaxy collection install -r requirements.yml
cp inventory.example.ini inventory.ini      # điền IP của EC2
read -rs CIS_WIN_PASSWORD && export CIS_WIN_PASSWORD
```

**3. Chạy:**

```bash
ansible-playbook -i inventory.ini cis.yml
```

Playbook hỏi Audit hay Remediate và phạm vi. Nhấn Enter ở mọi câu thì **chỉ kiểm tra**; phải gõ `yes` mới sửa thật.

## Lệnh thường dùng

| Mục đích | Lệnh |
|---|---|
| Kiểm tra trước | `ansible-playbook -i inventory.ini audit.yml -e cis_label=before` |
| Xem trước thay đổi | `ansible-playbook -i inventory.ini remediate.yml` |
| Sửa đợt 1 và 2 | `ansible-playbook -i inventory.ini remediate.yml -e cis_apply=true` |
| Thêm đợt rủi ro cao (3.10, 4.7, 7.4, 7.5) | `ansible-playbook -i inventory.ini remediate.yml -e cis_apply=true -e cis_high_risk=true` |
| Kiểm tra sau | `ansible-playbook -i inventory.ini audit.yml -e cis_label=after` |

Chọn phạm vi và các tùy chọn khác: xem [`ansible/README.md`](ansible/README.md).

## Phạm vi

Benchmark có 55 tiêu chí trong 7 nhóm (40 Level 1, 15 Level 2). Mặc định chạy 32 mục tự động: 30 mục Level 1 và 2 mục Level 2 (4.2, 7.12). Các mục **Manual** vẫn làm tay theo [hướng dẫn](run/manual/HuongDan_CIS_IIS10.md).

## Cấu trúc

| Đường dẫn | Nội dung |
|---|---|
| [`ansible/`](ansible) | Playbook, inventory mẫu, script bootstrap |
| [`run/automation/`](run/automation) | `Audit.ps1`, `Remediate.ps1`, mỗi tiêu chí một file trong `checks/` |
| [`run/manual/`](run/manual) | Hướng dẫn từng tiêu chí; `scripts/` có script độc lập cho từng tiêu chí (thêm `-Fix` để sửa) |
| [`BaoCao_CIS_IIS10.md`](BaoCao_CIS_IIS10.md) | Kế hoạch và phân tích |

Muốn chạy trực tiếp trên server, không qua Ansible: xem [hướng dẫn PowerShell](run/automation/TuDongHoa_CIS_IIS10.md).

## Lưu ý

- Bộ script hiện tại **chưa được kiểm chứng đầy đủ trên IIS thật**. Hãy kiểm tra lại website sau mỗi lần sửa.
- Đây không phải công cụ thay thế CIS-CAT. Kết quả chỉ phản ánh phạm vi đã chọn.
- Nội dung benchmark thuộc bản quyền của Center for Internet Security; repo không chứa tài liệu gốc.

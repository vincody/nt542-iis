# CIS IIS 10 Hardening

Đánh giá và tăng cường bảo mật Microsoft IIS 10 trên Windows Server 2022 theo CIS Microsoft IIS 10 Benchmark v1.2.1. Đồ án môn NT542.

> [!WARNING]
> Các script thay đổi cấu hình hệ thống (IIS, .NET, SCHANNEL). Chỉ dùng trên máy chủ lab và tạo snapshot trước khi sửa.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| [`ansible/`](ansible) | Chạy Audit và Remediate từ xa qua WinRM HTTPS |
| [`run/automation/`](run/automation) | `Audit.ps1`, `Remediate.ps1` và định nghĩa từng tiêu chí |
| [`run/manual/`](run/manual) | Script độc lập cho từng tiêu chí và hướng dẫn thủ công |

## Sử dụng

Với Ansible, sau khi [cấu hình kết nối](ansible/README.md):

```bash
cd ansible
ansible-playbook -i inventory.ini audit.yml
ansible-playbook -i inventory.ini remediate.yml                      # xem trước
ansible-playbook -i inventory.ini remediate.yml -e cis_apply=true    # sửa
```

Chạy một tiêu chí trực tiếp trên máy chủ (PowerShell, quyền Administrator):

```powershell
.\run\manual\scripts\7-TLS\7.7-NullCipher.ps1         # kiểm tra
.\run\manual\scripts\7-TLS\7.7-NullCipher.ps1 -Fix    # sửa
```

## Phạm vi

Benchmark gồm 55 tiêu chí trong 7 nhóm. Đồ án tập trung vào 40 tiêu chí Level 1: 30 tự động và 10 thủ công.

## Tài liệu

- [Tự động hóa bằng PowerShell](run/automation/TuDongHoa_CIS_IIS10.md)
- [Triển khai bằng Ansible](ansible/README.md)
- [Hướng dẫn từng tiêu chí](run/manual/HuongDan_CIS_IIS10.md)

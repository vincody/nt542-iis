# Chạy CIS IIS 10 trên EC2 bằng Ansible

Ansible chạy ở máy bạn (trong WSL Ubuntu), chép `run/automation` lên EC2 Windows Server qua WinRM HTTPS, chạy `Audit.ps1` / `Remediate.ps1` rồi tải báo cáo về `ansible/results/`.

> Chỉ dùng cho EC2 dành riêng cho bài lab. Tạo **AMI hoặc snapshot EBS** trước khi sửa thật.

## 1. Chuẩn bị EC2 (một lần)

1. Windows Server 2022, đã cài IIS. Mục 5.1 cần ổ thứ hai (D:), tức là gắn thêm một volume EBS.
2. Security Group: mở TCP **5986** và 3389 **chỉ cho IP của bạn**.
3. RDP vào, chạy `bootstrap\Enable-WinRM-HTTPS.ps1` bằng PowerShell Administrator.

## 2. Chuẩn bị máy điều khiển (WSL Ubuntu)

```bash
sudo apt install ansible python3-winrm
cd /mnt/c/UIT/nt542/ansible
ansible-galaxy collection install -r requirements.yml
cp inventory.example.ini inventory.ini      # sửa IP của EC2
read -rs CIS_WIN_PASSWORD && export CIS_WIN_PASSWORD
ansible -i inventory.ini iis -m ansible.windows.win_ping
```

## Demo nhanh: một lệnh duy nhất

```bash
ansible-playbook -i inventory.ini cis.yml
```

Để màn hình gọn khi demo (ẩn các dòng `skipping`), dùng `sh demo.sh`. Kết quả hiện dạng bảng, mỗi tiêu chí một dòng; xem log đầy đủ bằng `-e cis_verbose=true`.

Playbook hỏi lần lượt: Audit hay Remediate, phạm vi, và (nếu Remediate) có sửa thật, có gồm đợt rủi ro cao không. Phải gõ đúng `yes` mới sửa thật; nhấn Enter ở mọi câu thì chỉ audit phạm vi đồ án.

## 3. Chạy

```bash
# kiểm tra (chỉ đọc), phạm vi đồ án
ansible-playbook -i inventory.ini audit.yml -e cis_label=before

# xem trước, không sửa gì
ansible-playbook -i inventory.ini remediate.yml

# sửa thật đợt 1 và 2
ansible-playbook -i inventory.ini remediate.yml -e cis_apply=true

# đợt 3 (rủi ro cao: 3.10, 4.7, 7.4, 7.5)
ansible-playbook -i inventory.ini remediate.yml -e cis_apply=true -e cis_high_risk=true

# kiểm tra lại
ansible-playbook -i inventory.ini audit.yml -e cis_label=after
```

## 4. Chọn phạm vi

Chạy playbook không kèm phạm vi thì Ansible hiện menu (1: Level 1, 2: Level 2, 3: tất cả, 4: theo phần, 5: tiêu chí chỉ định, Enter: phạm vi đồ án). Truyền sẵn phạm vi bằng `-e` thì không hỏi; muốn chạy phạm vi đồ án mà không hỏi, thêm `-e cis_menu=false`.

| Muốn chạy | Thêm vào lệnh |
|---|---|
| Tất cả Level 1 | `-e '{"cis_level":[1]}'` |
| Tất cả tiêu chí | `-e cis_all=true` |
| Một phần | `-e '{"cis_part":[7]}'` |
| Tiêu chí cụ thể | `-e '{"cis_id":["3.10","7.4"]}'` |

Mục thuộc đợt 3 chỉ được sửa khi có `cis_high_risk=true`.

## Lưu ý

- Ansible không trả lời được `y/N`, nên `cis_apply=true` chính là bước xác nhận cho cả đợt.
- Sau khi sửa SCHANNEL, playbook tự khởi động lại EC2 (tắt bằng `-e cis_reboot=false`).
- Bản sao lưu cấu hình nằm trên EC2, trong `C:\cis\out\<thời gian>\backup`.
- Mục Manual vẫn phải làm tay.

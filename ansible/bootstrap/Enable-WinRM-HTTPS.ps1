# Run ONCE on the EC2 Windows server (RDP, PowerShell as Administrator) so Ansible can connect.
# Creates a self-signed certificate, a WinRM HTTPS listener and a firewall rule for TCP 5986.
# Also open 5986 in the EC2 Security Group, for YOUR public IP only (never 0.0.0.0/0).
$ErrorActionPreference = 'Stop'
Enable-PSRemoting -Force -SkipNetworkProfileCheck | Out-Null

$https = Get-ChildItem WSMan:\localhost\Listener | Where-Object { $_.Keys -contains 'Transport=HTTPS' }
if (-not $https) {
  $cert = New-SelfSignedCertificate -DnsName $env:COMPUTERNAME -CertStoreLocation Cert:\LocalMachine\My
  New-Item -Path WSMan:\localhost\Listener -Transport HTTPS -Address * -CertificateThumbPrint $cert.Thumbprint -Force | Out-Null
}

if (-not (Get-NetFirewallRule -DisplayName 'WinRM HTTPS (Ansible)' -ErrorAction SilentlyContinue)) {
  New-NetFirewallRule -DisplayName 'WinRM HTTPS (Ansible)' -Direction Inbound -Protocol TCP -LocalPort 5986 -Action Allow | Out-Null
}
Write-Host 'WinRM HTTPS is listening on 5986.'

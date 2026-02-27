param([string]$ManagerIP = "")
if (-not $ManagerIP) { $ManagerIP = Read-Host "Enter SOC Server IP" }
$currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Run as Administrator" -ForegroundColor Red; exit 1
}
$url = "https://packages.wazuh.com/4.x/windows/wazuh-agent-4.7.3-1.msi"
$out = "$env:TEMP\wazuh-agent.msi"
Write-Host "Downloading Wazuh agent..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing
Write-Host "Installing..." -ForegroundColor Cyan
Start-Process msiexec.exe -ArgumentList "/i $out /q WAZUH_MANAGER=$ManagerIP WAZUH_AGENT_NAME=$env:COMPUTERNAME" -Wait
Start-Service WazuhSvc
Write-Host "Agent deployed! Check https://$ManagerIP -> Wazuh -> Agents" -ForegroundColor Green

Install-WindowsFeature -Name Web-Server -IncludeManagementTools
Set-Content -Path "C:\inetpub\wwwroot\iisstart.htm" -Value "<h1>portal-dev Windows (IIS)</h1><p>Host: $env:COMPUTERNAME</p>"
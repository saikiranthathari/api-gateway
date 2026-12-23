# Nginx API Gateway Guide

This guide covers installing Nginx on Windows and running the gateway configured in [`nginx.conf`](./nginx.conf).

## Request flow

```mermaid
flowchart LR
    Client[Client]
    Gateway[Nginx API Gateway<br/>localhost:80]

    Client -->|/inventory/...| Gateway
    Client -->|/order/...| Gateway
    Client -->|/payment/...| Gateway

    Gateway -->|Round-robin| Inventory[Inventory service]
    Gateway -->|Round-robin| Order[Order service]
    Gateway -->|Round-robin| Payment[Payment service]

    Inventory --> Inventory1[Instance :8081]
    Inventory --> Inventory2[Instance :8084]
    Order --> Order1[Instance :8082]
    Order --> Order2[Instance :8085]
    Payment --> Payment1[Instance :8083]
    Payment --> Payment2[Instance :8086]
```

Nginx routes by URL prefix and distributes requests between the instances in each upstream group using round-robin. The URL path is forwarded unchanged; for example, `/inventory/health` reaches the Inventory service as `/inventory/health`.

## Install Nginx (one time)

Run in PowerShell. This downloads the official Windows zip from nginx.org and extracts it under your local application data folder:

```powershell
$Version = '1.30.9'
$InstallRoot = Join-Path $env:LOCALAPPDATA 'Programs\nginx'
$Archive = Join-Path $env:TEMP "nginx-$Version.zip"

New-Item -ItemType Directory -Path $InstallRoot -Force | Out-Null
Invoke-WebRequest -Uri "https://nginx.org/download/nginx-$Version.zip" -OutFile $Archive
Expand-Archive -Path $Archive -DestinationPath $InstallRoot -Force
Remove-Item -LiteralPath $Archive
```

## Start, check, and stop using the shortcut script

From PowerShell in the project folder, use:

```powershell
.\gateway.cmd test
.\gateway.cmd start
.\gateway.cmd stop
```

`test` checks the Nginx configuration. `start` checks it and launches Nginx in the background. `stop` asks Nginx to stop gracefully. The script uses the Nginx installation folder from the install instructions and the `nginx.conf` beside the script.

## Test the routes

Start the backend services on the ports listed in `nginx.conf`, then try:

```powershell
curl.exe -i http://localhost/inventory/health
curl.exe -i http://localhost/order/health
curl.exe -i http://localhost/payment/health
```

Use health-check paths that your services actually implement. Since the gateway forwards paths unchanged, each service must handle its prefixed path (such as `/inventory/health`), or the Nginx configuration must be adjusted to strip the prefix.

An HTTP `502 Bad Gateway` means Nginx received the request but could not connect to that service's configured backend instances. To verify load balancing, run both instances for a service and have them return distinguishable responses; repeated requests should show responses from both.

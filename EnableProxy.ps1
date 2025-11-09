$ErrorActionPreference = 'Stop'

$registryPath = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
$propertyName = 'ProxyEnable'

if (-not (Test-Path -Path $registryPath)) {
    throw "Registry path '$registryPath' was not found. Configure the proxy once through Windows Settings and try again."
}

$currentSettings = Get-ItemProperty -Path $registryPath
$proxyServer = $currentSettings.ProxyServer

if ([string]::IsNullOrWhiteSpace($proxyServer)) {
    Write-Warning 'No proxy server is configured. Open Settings > Network & Internet > Proxy, enter your proxy and re-run this script.'
}

Set-ItemProperty -Path $registryPath -Name $propertyName -Value 1

if (-not ('ProxyRefresh' -as [type])) {
    Add-Type @"
using System;
using System.Runtime.InteropServices;

public static class ProxyRefresh
{
    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Auto)]
    public static extern IntPtr SendMessageTimeout(
        IntPtr hWnd, int Msg, IntPtr wParam, string lParam,
        int fuFlags, int uTimeout, out IntPtr lpdwResult);
}
"@
}

$HWND_BROADCAST = [IntPtr]0xffff
$WM_SETTINGCHANGE = 0x1A
$result = [IntPtr]::Zero

[ProxyRefresh]::SendMessageTimeout(
    $HWND_BROADCAST,
    $WM_SETTINGCHANGE,
    [IntPtr]::Zero,
    'Software\Microsoft\Windows\CurrentVersion\Internet Settings',
    2,
    5000,
    [ref]$result
) | Out-Null

Write-Host 'System proxy has been turned ON.' -ForegroundColor Green

if ($proxyServer) {
    Write-Host "Using proxy server: $proxyServer"
}

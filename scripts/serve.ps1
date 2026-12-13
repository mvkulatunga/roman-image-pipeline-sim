# Tiny local web server for the Roman WFI image pipeline sim.
# Uses only what ships with Windows (PowerShell + .NET). Serves index.html on localhost only.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$page = Join-Path $root 'index.html'

$listener = $null
foreach ($port in 8000..8010) {
  try {
    $l = New-Object System.Net.HttpListener
    $l.Prefixes.Add("http://localhost:$port/")
    $l.Start()
    $listener = $l
    break
  } catch { }
}
if (-not $listener) { Write-Host 'Could not find a free port between 8000 and 8010.'; exit 1 }

$url = $listener.Prefixes | Select-Object -First 1
Write-Host ''
Write-Host '  Roman WFI image pipeline sim'
Write-Host "  Running at: $url"
Write-Host '  Leave this window open while you use it. Close it to stop.'
Write-Host ''
Start-Process $url

$bytes = [System.IO.File]::ReadAllBytes($page)
while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $path = $ctx.Request.Url.AbsolutePath
  $res = $ctx.Response
  if ($path -eq '/' -or $path -eq '/index.html') {
    $res.ContentType = 'text/html; charset=utf-8'
    $res.ContentLength64 = $bytes.Length
    $res.OutputStream.Write($bytes, 0, $bytes.Length)
  } else {
    $res.StatusCode = 404
  }
  $res.Close()
}

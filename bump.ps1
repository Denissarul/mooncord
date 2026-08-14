$ROOT = $env:ROOT
$CUSTOM = $env:CUSTOM
$OWNER = $env:OWNER
$REPO = $env:REPO
$FULL = $env:FULL

$v = Get-Content (Join-Path $ROOT 'version.json') -Raw | ConvertFrom-Json
$p = $v.version.Split('.')
$p[2] = [int]$p[2] + 1
$nv = $p -join '.'

$obj = @{
    version     = $nv
    url         = "https://github.com/$OWNER/$REPO/releases/latest/download/Mooncord-latest.zip"
    pluginsUrl  = "https://github.com/$OWNER/$REPO/releases/latest/download/Mooncord-plugins.zip"
    full        = ($FULL -eq '1')
    notes       = $v.notes
}
$obj | ConvertTo-Json -Compress | Set-Content (Join-Path $ROOT 'version.json')

$f = Join-Path $CUSTOM 'updateNotifier.js'
$c = Get-Content $f -Raw
$c = $c -replace 'const LOCAL_VERSION = "[^"]*"', "const LOCAL_VERSION = ""$nv"""
$c = $c -replace 'const DEFAULT_VERSION_URL = "[^"]*"', "const DEFAULT_VERSION_URL = ""https://github.com/$OWNER/$REPO/releases/latest/download/version.json"""
Set-Content $f $c

Write-Output ("VERSION=" + $nv)

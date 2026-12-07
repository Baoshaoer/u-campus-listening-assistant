[CmdletBinding()]
param([Parameter(Mandatory, Position=0)][string]$AudioPath)
$ErrorActionPreference = 'Stop'
$audio = Get-Item -LiteralPath $AudioPath
if ($audio -isnot [System.IO.FileInfo] -or $audio.Length -eq 0) {
    throw 'Expected a non-empty audio file.'
}
$root = Split-Path -Parent $PSScriptRoot
$model = Join-Path $root 'models/ggml-base.en.bin'
$cli = Join-Path $root 'tools/whisper-cli.exe'
foreach ($path in @($model, $cli)) {
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing skill component: $path" }
}
# Keep the input and working directory intact. Emit text only after successful decoding.
# The native model loader needs an ASCII model argument even under Unicode install paths.
Push-Location -LiteralPath $root
try {
    $lines = & $cli -m 'models/ggml-base.en.bin' -l en -ng -np -f $audio.FullName
} finally {
    Pop-Location
}
if ($LASTEXITCODE -ne 0) { throw "whisper-cli failed (exit $LASTEXITCODE)." }
$segments = @($lines | Where-Object { $_ -match '^\s*\[\d+:\d\d:\d\d\.\d+\s+-->\s+\d+:\d\d:\d\d\.\d+\]\s*\S' })
if (!$segments.Count) { throw 'No timestamped speech returned. Check the recording and decoder.' }
$segments

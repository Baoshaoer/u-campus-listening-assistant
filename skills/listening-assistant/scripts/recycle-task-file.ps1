[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$LiteralPath,
    [Parameter(Mandatory)][ValidatePattern('^[a-fA-F0-9]{64}$')][string]$ExpectedSha256
)
$ErrorActionPreference = 'Stop'
if (![IO.Path]::IsPathRooted($LiteralPath)) { throw 'Supply the recorded absolute file path.' }
$file = Get-Item -LiteralPath $LiteralPath
if ($file -isnot [IO.FileInfo] -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
    throw 'Expected one regular task-created file.'
}
if ((Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -ne $ExpectedSha256) {
    throw 'File changed since download. Left in place.'
}
$drive = [IO.DriveInfo]::new($file.Directory.Root.FullName)
if ($drive.DriveType -ne [IO.DriveType]::Fixed) { throw 'Use the native Trash interface on this volume.' }
Add-Type -AssemblyName Microsoft.VisualBasic
[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($file.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin')
if (Test-Path -LiteralPath $file.FullName) { throw 'File is still present.' }

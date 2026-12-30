# Starts the program, takes a picture of the screen and checks that its window is still there after 20 seconds:
#     tools/try.ps1 <pwnger.exe> <picture.png> [database]
# With a database the window lets itself be photographed. Without one it starts as from the menu, and a second start has to end by itself: the open window takes over.
param([string]$Program, [string]$Picture, [string]$Database)
$ErrorActionPreference = 'Stop'
$errors = New-TemporaryFile
# Nothing of MSYS2 may be found: a library missing from the folder has to show here.
$env:PATH = "$env:SystemRoot\System32;$env:SystemRoot"
if ($Database) {
    if (Test-Path "$Database.ini") { throw "$Database.ini is there already" }
    "[window]`nconcealed=false" | Set-Content "$Database.ini"
}
$more = if ($Database) { @{ ArgumentList = "`"$Database`"" } } else { @{} }
$run = Start-Process $Program @more -PassThru -RedirectStandardError $errors
Start-Sleep 20
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$area = [Windows.Forms.Screen]::PrimaryScreen.Bounds
$image = New-Object Drawing.Bitmap $area.Width, $area.Height
[Drawing.Graphics]::FromImage($image).CopyFromScreen(0, 0, 0, 0, $image.Size)
$image.Save($Picture)
$run.Refresh()
Get-Content $errors
if ($run.HasExited) { throw "it closed with code $($run.ExitCode)" }
if ($run.MainWindowTitle -ne 'Pwnger') { throw "no window: '$($run.MainWindowTitle)'" }
"{0:N0} MB of memory" -f ($run.WorkingSet64 / 1MB)
if (-not $Database) {
    $second = Start-Process $Program -PassThru
    # Without this PowerShell forgets the code of a program that has ended.
    $null = $second.Handle
    if (-not $second.WaitForExit(20000)) { Stop-Process $second; throw 'a second start opened a second window' }
    if ($second.ExitCode) { throw "a second start failed with code $($second.ExitCode)" }
    $run.Refresh()
    if ($run.HasExited -or $run.MainWindowTitle -ne 'Pwnger') { throw 'a second start closed the first window' }
}
Stop-Process $run

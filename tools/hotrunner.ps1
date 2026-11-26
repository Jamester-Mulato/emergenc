param(
  [string]$Device = "192.168.1.80:45061",
  [string]$Project = "C:\Users\caloy\StudioProjects\emergenc"
)

$trigger = Join-Path $Project ".tmp\hotreload.trigger"
New-Item -ItemType Directory -Force -Path (Split-Path $trigger) | Out-Null
New-Item -ItemType File -Force -Path $trigger | Out-Null
$last = (Get-Item $trigger).LastWriteTime

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "cmd.exe"
$psi.Arguments = "/c flutter run -d $Device --debug"
$psi.WorkingDirectory = $Project
$psi.UseShellExecute = $false
$psi.RedirectStandardInput = $true

$process = [System.Diagnostics.Process]::Start($psi)
Write-Host "Hot runner attached (pid $($process.Id)). Touch $trigger to reload."

while (-not $process.HasExited) {
  Start-Sleep -Milliseconds 400
  $stamp = (Get-Item $trigger).LastWriteTime
  if ($stamp -ne $last) {
    $last = $stamp
    if (-not $process.HasExited) {
      $process.StandardInput.WriteLine("r")
      $process.StandardInput.Flush()
      Write-Host "Hot reload requested."
    }
  }
}

param(
  [string]$Device = "192.168.1.80:45061",
  [string]$Project = "C:\Users\caloy\StudioProjects\emergenc"
)

$ErrorActionPreference = "Stop"
$tmp = Join-Path $Project ".tmp"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
$trigger = Join-Path $tmp "reload.trigger"
$log = Join-Path $tmp "run_machine.log"
$err = Join-Path $tmp "run_machine.err"
$state = Join-Path $tmp "dev_state.txt"

New-Item -ItemType File -Force -Path $trigger | Out-Null
Set-Content -Path $state -Value "starting" -Encoding UTF8
$last = (Get-Item $trigger).LastWriteTimeUtc

$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = "cmd.exe"
$psi.Arguments = '/c flutter run --machine -d ' + $Device + ' 2> "' + $err + '"'
$psi.WorkingDirectory = $Project
$psi.UseShellExecute = $false
$psi.RedirectStandardInput = $true
$psi.RedirectStandardOutput = $true
$psi.CreateNoWindow = $true

$process = [System.Diagnostics.Process]::Start($psi)
$writer = New-Object System.IO.StreamWriter($log, $false)
$writer.AutoFlush = $true
Write-Host ("dev runner started (pid " + $process.Id + ")")

$appId = $null
$requestId = 1
$task = $process.StandardOutput.ReadLineAsync()

while (-not $process.HasExited) {
  if ($task.Wait(200)) {
    $line = $task.Result
    if ($null -eq $line) { break }
    $writer.WriteLine($line)
    if ($line -match 'app\.started') {
      $match = [regex]::Match($line, '"appId":"([^"]+)"')
      if ($match.Success) {
        $appId = $match.Groups[1].Value
        Set-Content -Path $state -Value ("started " + $appId) -Encoding UTF8
        Write-Host "app started"
      }
    }
    $task = $process.StandardOutput.ReadLineAsync()
    continue
  }

  $stamp = (Get-Item $trigger).LastWriteTimeUtc
  if ($stamp -ne $last) {
    $last = $stamp
    if ($appId) {
      $message = '{"id":' + $requestId + ',"method":"app.restart","params":{"appId":"' + $appId + '","fullRestart":false,"pause":false,"debounce":false}}'
      $requestId++
      $process.StandardInput.WriteLine($message)
      $process.StandardInput.Flush()
      Add-Content -Path $state -Value ("reload " + (Get-Date -Format "HH:mm:ss")) -Encoding UTF8
      Write-Host ("reload " + (Get-Date -Format "HH:mm:ss"))
    } else {
      Write-Host "reload requested before the app started"
    }
  }
}

$writer.Close()
Write-Host ("dev runner exited with " + $process.ExitCode)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
# One request to GitHub's API can time out, so each lookup is tried five times.
function Invoke-GhApi {
  foreach ($delay in 2, 4, 8, 16, 0) {
    $output = gh api @args
    if ($LASTEXITCODE -eq 0) { return $output }
    if ($delay -eq 0) { throw "gh api $args failed five times" }
    Start-Sleep -Seconds $delay
  }
}
$release_id = (Invoke-GhApi repos/BtbN/FFmpeg-Builds/releases/latest -q .id)
Add-Content $env:GITHUB_OUTPUT release_id=$release_id
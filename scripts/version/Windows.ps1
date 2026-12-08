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
if ($env:version -eq 'release') {
  $latest_release = Invoke-GhApi repos/BtbN/FFmpeg-Builds/releases/latest -q '[.assets[].name | capture("^ffmpeg-n(?<v>[0-9]+(?:\\.[0-9]+)+)-latest-") | .v] | unique | max_by(split(".") | map(tonumber))'
  if (-not $latest_release) {
    $latest_release = (Invoke-RestMethod https://endoflife.date/api/ffmpeg.json)[0].cycle
  }
  Add-Content $env:GITHUB_OUTPUT version=$latest_release
}
else {
  Add-Content $env:GITHUB_OUTPUT version=$env:version
}
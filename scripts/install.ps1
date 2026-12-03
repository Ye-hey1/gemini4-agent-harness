param(
  [string]$Project = "",
  [switch]$Uninstall
)

$ErrorActionPreference = "Stop"
$PluginName = "gemini4-agent-harness"
$SrcDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

if ($Project -ne "") {
  $TargetBase = Join-Path $Project ".agents\plugins"
} else {
  $TargetBase = Join-Path $HOME ".gemini\config\plugins"
}

$TargetDir = Join-Path $TargetBase $PluginName

if ($Uninstall) {
  if (Test-Path $TargetDir) {
    Remove-Item -Recurse -Force $TargetDir
    Write-Host "Removed plugin: $TargetDir"
  } else {
    Write-Host "Plugin not found at: $TargetDir"
  }
  exit 0
}

New-Item -ItemType Directory -Force -Path $TargetBase | Out-Null
if (Test-Path $TargetDir) {
  Remove-Item -Recurse -Force $TargetDir
}
New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

$Items = @("plugin.json", "README.md", "LICENSE", "assets", "rules", "agents", "skills")
foreach ($Item in $Items) {
  $SourcePath = Join-Path $SrcDir $Item
  if (Test-Path $SourcePath) {
    Copy-Item -Recurse -Force $SourcePath (Join-Path $TargetDir $Item)
  }
}

Write-Host "Installed $PluginName -> $TargetDir"
Write-Host "Ready immediately on next turn in Antigravity App (or run '/skills reload' in agy CLI)."
Write-Host "Toggle on/off anytime in Customizations -> Installed -> Gemini 4 Agent Harness."

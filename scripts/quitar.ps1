# quitar.ps1 - quita los skills de un repo de la lista, borra su copia y sus enlaces.
param([string]$Repo)

$ErrorActionPreference = 'Stop'
trap { Write-Host ""; Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red; exit 1 }
. (Join-Path $PSScriptRoot 'config.ps1')

$cfg = Read-Config
$list = @($cfg.externos)
if ($list.Count -eq 0) { Write-Host "No tienes skills de otros repos."; return }

if ($Repo) {
  $target = $list | Where-Object { $_.repo -like "*$Repo*" } | Select-Object -First 1
  if (-not $target) { throw "No encontre '$Repo' en skills.json." }
} else {
  Write-Host "Skills de otros repos que tienes:"
  for ($i = 0; $i -lt $list.Count; $i++) {
    $e = $list[$i]
    $which = if ($e.skills -contains '*') { 'todos' } else { $e.skills -join ', ' }
    Write-Host ("  {0}) {1}  [{2}]" -f ($i + 1), ($e.repo -replace '^https://github.com/', ''), $which)
  }
  $pick = Read-Host "Numero del que quieres quitar (Enter para cancelar)"
  if (-not $pick) { return }
  $target = $list[[int]$pick - 1]
  if (-not $target) { throw "Ese numero no esta en la lista." }
}

$repoName = Get-RepoName $target.repo
$cfg.externos = @($list | Where-Object { $_ -ne $target })
Save-Config $cfg
$dest = Join-Path $vendor $repoName
if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
Write-Host "Quitado $($target.repo -replace '^https://github.com/', '')."
Write-Host ""

& (Join-Path $PSScriptRoot 'sync.ps1')
Write-Host ""
Write-Host "Para quitarlo tambien de tus otras compus: Commit y Push en GitHub Desktop."

# agregar.ps1 - agrega skills de un repo de GitHub pegando su link.
# Acepta: https://github.com/autor/repo
#         https://github.com/autor/repo/tree/main/carpeta/de/skills
#         https://github.com/autor/repo/tree/main/skills/un-skill   (solo ese skill)
#         autor/repo
param([string]$Url)

$ErrorActionPreference = 'Stop'
trap { Write-Host ""; Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red; exit 1 }
. (Join-Path $PSScriptRoot 'config.ps1')

if (-not $Url) {
  Write-Host "Pega el link de GitHub del repo o carpeta de skills y presiona Enter:"
  $Url = Read-Host ">"
}
$Url = $Url.Trim().Trim('"')

$m = [regex]::Match($Url, '^(?:https?://)?(?:www\.)?github\.com/([^/]+)/([^/#?]+?)(?:\.git)?(?:/(?:tree|blob)/([^/]+)(?:/([^?#]+?))?)?/?(?:[?#].*)?$')
if ($m.Success) {
  $owner = $m.Groups[1].Value; $name = $m.Groups[2].Value; $branch = $m.Groups[3].Value; $sub = $m.Groups[4].Value
} elseif ($Url -match '^([\w.-]+)/([\w.-]+)$') {
  $owner = $Matches[1]; $name = $Matches[2]; $branch = ''; $sub = ''
} else {
  throw "No reconozco ese link. Usa algo como https://github.com/autor/repo"
}
$sub = ($sub -replace '/SKILL\.md$', '').Trim('/')
$repo = "https://github.com/$owner/$name"
$repoName = Get-RepoName $repo
$cfg = Read-Config

# Bajar el repo (o actualizarlo si ya estaba).
$dir = Join-Path $cache $repoName
New-Item -ItemType Directory -Force $cache | Out-Null
if (-not (Test-Path $dir)) {
  Write-Host "Bajando $repo ..."
  git clone --depth 1 -q $repo $dir
} else {
  git -C $dir pull --ff-only -q
}
if ($LASTEXITCODE -ne 0) { throw "No pude bajar $repo. Revisa el link y que el repo sea publico." }
$defaultBranch = (git -C $dir rev-parse --abbrev-ref HEAD)
if ($branch -and $branch -ne $defaultBranch) {
  Write-Warning "El link apunta a la rama '$branch', pero se usa la rama principal '$defaultBranch'."
}

# Encontrar donde estan los skills.
$path = ''; $names = @()
if ($sub) {
  $subDir = Join-Path $dir $sub
  if (-not (Test-Path $subDir)) { throw "No existe la carpeta '$sub' en el repo." }
  if (Test-Path (Join-Path $subDir 'SKILL.md')) {
    $path = (Split-Path $sub -Parent) -replace '\\', '/'
    $names = @(Split-Path $sub -Leaf)
  } elseif ((Get-SkillDirs $subDir).Count -gt 0) {
    $path = $sub
  } else {
    throw "No encontre skills (carpetas con SKILL.md) en '$sub'."
  }
} elseif ((Get-SkillDirs $dir).Count -gt 0) {
  $path = ''
} elseif ((Get-SkillDirs (Join-Path $dir 'skills')).Count -gt 0) {
  $path = 'skills'
} else {
  $groups = @(Get-ChildItem $dir -Recurse -Filter 'SKILL.md' -File |
    Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } |
    ForEach-Object { (Split-Path (Split-Path $_.FullName -Parent) -Parent).Substring($dir.Length).TrimStart('\').Replace('\', '/') } |
    Sort-Object -Unique)
  if ($groups.Count -eq 0) { throw "Ese repo no tiene skills (ninguna carpeta con SKILL.md)." }
  if ($groups.Count -eq 1) { $path = $groups[0] } else {
    Write-Host "Ese repo tiene skills en varias carpetas:"
    for ($i = 0; $i -lt $groups.Count; $i++) {
      $label = if ($groups[$i]) { $groups[$i] } else { '(raiz)' }
      Write-Host ("  {0}) {1}  ({2} skills)" -f ($i + 1), $label, (Get-SkillDirs (Join-Path $dir $groups[$i])).Count)
    }
    $pick = [int](Read-Host "Numero de la carpeta que quieres")
    $path = $groups[$pick - 1]
  }
}
$base = if ($path) { Join-Path $dir $path } else { $dir }
$available = Get-SkillDirs $base

# Elegir cuales.
if ($names.Count -eq 0) {
  Write-Host ""
  Write-Host "Encontre $($available.Count) skills:"
  Write-Host ("  " + ($available -join ', '))
  $answer = Read-Host "Agregar todos? [S/n]"
  if ($answer -match '^[nN]') {
    $typed = Read-Host "Escribe los que quieres, separados por coma"
    $names = @($typed -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $bad = @($names | Where-Object { $available -notcontains $_ })
    if ($bad.Count) { throw "Estos no existen en el repo: $($bad -join ', ')" }
    if ($names.Count -eq 0) { throw "No elegiste ninguno." }
  } else {
    $names = @('*')
  }
}
$chosen = if ($names -contains '*') { $available } else { $names }

# Revisar que no choquen con skills que ya tienes.
$existing = @{}
Get-SkillDirs (Join-Path $root 'skills') | ForEach-Object { $existing[$_] = 'skills' }
if (Test-Path $vendor) {
  Get-ChildItem $vendor -Directory | Where-Object { $_.Name -ne $repoName } | ForEach-Object {
    $from = $_.Name
    Get-SkillDirs $_.FullName | ForEach-Object { $existing[$_] = $from }
  }
}
$clash = @($chosen | Where-Object { $existing.ContainsKey($_) })
if ($clash.Count) {
  throw ("Ya tienes skills con estos nombres: " + (($clash | ForEach-Object { "$_ (de $($existing[$_]))" }) -join ', ') + ". Vuelve a correr y elige otros.")
}

# Guardar en skills.json.
$entry = $cfg.externos | Where-Object { (Get-RepoName $_.repo) -eq $repoName } | Select-Object -First 1
if ($entry) {
  $oldPath = if ($entry.path) { $entry.path } else { '' }
  if ($oldPath -ne $path) { throw "Ya tienes skills de $owner/$name desde otra carpeta ('$oldPath'). Quitalo primero con quitar.cmd." }
  if ($entry.skills -contains '*') {
    Write-Host "Ya tenias todos los skills de $owner/$name."
  } elseif ($names -contains '*') {
    $entry.skills = @('*')
  } else {
    $entry.skills = @(@($entry.skills) + $names | Sort-Object -Unique)
  }
} else {
  $new = [ordered]@{ repo = $repo }
  if ($path) { $new.path = $path }
  $new.skills = $names
  if (@($chosen | Where-Object { Test-Path (Join-Path (Join-Path $base $_) 'package.json') }).Count) { $new.npm = $true }
  $cfg.externos = @($cfg.externos) + [pscustomobject]$new
}
Save-Config $cfg
Write-Host "Guardado en skills.json."
Write-Host ""

# Copiar y conectar.
& (Join-Path $PSScriptRoot 'sync.ps1')
Write-Host ""
Write-Host "Para tenerlo en tus otras compus: Commit y Push en GitHub Desktop."

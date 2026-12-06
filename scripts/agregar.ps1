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

# Si ya tienes skills de este repo, se usa la misma carpeta base.
$entry = $cfg.externos | Where-Object { (Get-RepoName $_.repo) -eq $repoName } | Select-Object -First 1
$entryPath = if ($entry -and $entry.path) { $entry.path } else { '' }
function Get-Rel($full, $basePath) {
  if (-not $basePath) { return $full }
  if ($full -eq $basePath) { return '' }
  if ($full.StartsWith("$basePath/")) { return $full.Substring($basePath.Length + 1) }
  return $null
}

# Encontrar donde estan los skills.
$path = ''; $patterns = @()
if ($sub) {
  $subDir = Join-Path $dir $sub
  if (-not (Test-Path $subDir)) { throw "No existe la carpeta '$sub' en el repo." }
  $isSkill = Test-Path (Join-Path $subDir 'SKILL.md')
  if (-not $isSkill -and (Find-Skills $subDir).Count -eq 0) { throw "No encontre skills (carpetas con SKILL.md) en '$sub'." }
  $rel = if ($entry) { Get-Rel $sub $entryPath } else { $null }
  if ($null -ne $rel) {
    $path = $entryPath
    $patterns = @(if ($isSkill) { $rel } elseif ($rel) { "$rel/*" })
  } elseif ($isSkill) {
    $path = (Split-Path $sub -Parent) -replace '\', '/'
    $patterns = @(Split-Path $sub -Leaf)
  } else {
    $path = $sub
  }
} elseif ($entry) {
  $path = $entryPath
} elseif ((Find-Skills (Join-Path $dir 'skills')).Count -gt 0) {
  $path = 'skills'
} elseif ((Find-Skills $dir).Count -gt 0) {
  $path = ''
} else {
  throw "Ese repo no tiene skills (ninguna carpeta con SKILL.md)."
}
$base = if ($path) { Join-Path $dir $path } else { $dir }
$available = @(Find-Skills $base)

# Elegir cuales.
if ($patterns.Count -eq 0) {
  Write-Host ""
  Write-Host "Encontre $($available.Count) skills:"
  $available | Group-Object { if ($_.Contains('/')) { $_.Substring(0, $_.LastIndexOf('/')) } else { '' } } | ForEach-Object {
    $label = if ($_.Name) { "$($_.Name): " } else { '' }
    Write-Host ("  " + $label + (($_.Group | ForEach-Object { Get-Leaf $_ }) -join ', '))
  }
  $answer = Read-Host "Agregar todos? [S/n]"
  if ($answer -match '^[nN]') {
    Write-Host "Escribe los que quieres separados por coma. Puedes poner nombres de skills"
    Write-Host "o una carpeta entera (ej. engineering)."
    $typed = @((Read-Host ">") -split ',' | ForEach-Object { $_.Trim().Trim('/') } | Where-Object { $_ })
    if ($typed.Count -eq 0) { throw "No elegiste ninguno." }
    $patterns = @()
    foreach ($t in $typed) {
      if (@($available | Where-Object { $_.StartsWith("$t/") }).Count -gt 0) { $patterns += "$t/*"; continue }
      $match = @($available | Where-Object { Test-SkillPattern $_ $t })
      if ($match.Count -eq 0) { throw "No existe '$t' en el repo." }
      $patterns += $match
    }
  } else {
    $patterns = @('*')
  }
}

# Saltar los que chocan con nombres que ya tienes (de tus skills o de otro repo).
$existing = @{}
Get-SkillDirs (Join-Path $root 'skills') | ForEach-Object { $existing[$_] = 'tus skills' }
if (Test-Path $vendor) {
  Get-ChildItem $vendor -Directory | Where-Object { $_.Name -ne $repoName } | ForEach-Object {
    $from = $_.Name
    Find-Skills $_.FullName | ForEach-Object { $existing[(Get-Leaf $_)] = $from }
  }
}
$oldExclude = if ($entry -and $entry.exclude) { @($entry.exclude) } else { @() }
$picked = @(Select-Skills $available $patterns @())
$exclude = @($oldExclude | Where-Object { $e = $_; @($picked | Where-Object { Test-SkillPattern $_ $e }).Count -eq 0 })
foreach ($s in $picked) {
  $leaf = Get-Leaf $s
  if ($existing.ContainsKey($leaf)) {
    Write-Host "Me salto '$leaf': ya tienes uno con ese nombre (de $($existing[$leaf]))." -ForegroundColor Yellow
    $exclude += $s
  }
}
$chosen = @(Select-Skills $available $patterns $exclude)
if ($chosen.Count -eq 0) { throw "No quedo ningun skill para agregar." }

# Guardar en skills.json.
if ($entry) {
  $all = @(@($entry.skills) + $patterns | Sort-Object -Unique)
  $entry.skills = @(if ($all -contains "*") { "*" } else { $all })
  if ($exclude.Count) { $entry | Add-Member -NotePropertyName exclude -NotePropertyValue @($exclude | Sort-Object -Unique) -Force }
  elseif ($entry.PSObject.Properties['exclude']) { $entry.PSObject.Properties.Remove('exclude') }
} else {
  $new = [ordered]@{ repo = $repo }
  if ($path) { $new.path = $path }
  $new.skills = @($patterns)
  if ($exclude.Count) { $new.exclude = @($exclude | Sort-Object -Unique) }
  if (@($chosen | Where-Object { Test-Path (Join-Path (Join-Path $base $_) 'package.json') }).Count) { $new.npm = $true }
  $cfg.externos = @($cfg.externos) + [pscustomobject]$new
}
Save-Config $cfg
Write-Host "Guardado en skills.json ($($chosen.Count) skills de $owner/$name)."
Write-Host ""

# Copiar y conectar.
& (Join-Path $PSScriptRoot 'sync.ps1')
Write-Host ""
Write-Host "Para tenerlo en tus otras compus: Commit y Push en GitHub Desktop."

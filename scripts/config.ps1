# Funciones compartidas: leer y guardar skills.json con un formato legible.

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$configFile = Join-Path $root 'skills.json'
$vendor = Join-Path $root 'skills_external'
$cache = Join-Path $root '.skills_external_cache'

function Read-Config { Get-Content $configFile -Raw | ConvertFrom-Json }

function ConvertTo-PrettyJson($v, $ind = '') {
  $n = $ind + '  '
  if ($null -eq $v) { return 'null' }
  if ($v -is [string]) { return '"' + ($v -replace '\\', '\\' -replace '"', '\"') + '"' }
  if ($v -is [bool]) { return $v.ToString().ToLower() }
  if ($v -is [int] -or $v -is [long] -or $v -is [double]) { return "$v" }
  if ($v -is [System.Collections.IEnumerable] -and -not ($v -is [System.Collections.IDictionary])) {
    $items = @($v)
    if ($items.Count -eq 0) { return '[]' }
    if (@($items | Where-Object { $_ -isnot [string] }).Count -eq 0) {
      return '[' + (($items | ForEach-Object { ConvertTo-PrettyJson $_ }) -join ', ') + ']'
    }
    return "[`n" + (($items | ForEach-Object { $n + (ConvertTo-PrettyJson $_ $n) }) -join ",`n") + "`n$ind]"
  }
  $pairs = @()
  if ($v -is [System.Collections.IDictionary]) {
    foreach ($k in $v.Keys) { $pairs += , @($k, $v[$k]) }
  } else {
    foreach ($p in $v.PSObject.Properties) { $pairs += , @($p.Name, $p.Value) }
  }
  if ($pairs.Count -eq 0) { return '{}' }
  return "{`n" + (($pairs | ForEach-Object { $n + '"' + $_[0] + '": ' + (ConvertTo-PrettyJson $_[1] $n) }) -join ",`n") + "`n$ind}"
}

function Save-Config($cfg) {
  [IO.File]::WriteAllText($configFile, (ConvertTo-PrettyJson $cfg) + "`n")
}

function Get-RepoName($repoUrl) {
  $parts = ($repoUrl -replace '\.git$', '').TrimEnd('/') -split '/'
  return "$($parts[-2])-$($parts[-1])"
}

function Get-SkillDirs($dir) {
  if (-not (Test-Path $dir)) { return @() }
  @(Get-ChildItem $dir -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object { $_.Name })
}

# Todos los skills bajo $base, tambien en subcarpetas (ej. "engineering/tdd").
# No entra dentro de un skill ni en .git o node_modules.
function Find-Skills($base, $rel = '') {
  $here = if ($rel) { Join-Path $base $rel } else { $base }
  if (-not (Test-Path $here)) { return @() }
  $found = @()
  foreach ($d in Get-ChildItem $here -Directory -Force) {
    if ($d.Name -in '.git', 'node_modules') { continue }
    $r = if ($rel) { "$rel/$($d.Name)" } else { $d.Name }
    if (Test-Path (Join-Path $d.FullName 'SKILL.md')) { $found += $r } else { $found += @(Find-Skills $base $r) }
  }
  return $found
}

function Get-Leaf($rel) { ($rel -split '/')[-1] }

# Coincide un skill (ruta relativa) con un patron de skills.json:
# "*" = todos, "carpeta/*" = todos los de esa carpeta, o el nombre / ruta del skill.
function Test-SkillPattern($rel, $pattern) {
  if ($pattern -eq '*') { return $true }
  if ($pattern.EndsWith('/*')) { return $rel.StartsWith($pattern.Substring(0, $pattern.Length - 1)) }
  return ($rel -eq $pattern -or (Get-Leaf $rel) -eq $pattern)
}

function Select-Skills($available, $patterns, $exclude) {
  @($available | Where-Object { $_ } | Where-Object {
      $r = $_
      @($patterns | Where-Object { $_ -and (Test-SkillPattern $r $_) }).Count -gt 0 -and
      @($exclude | Where-Object { $_ -and (Test-SkillPattern $r $_) }).Count -eq 0
    })
}

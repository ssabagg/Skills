# sync.ps1 - conecta tus skills a Claude, Codex y Copilot.
#
#   sync.cmd        Enlaza lo que ya esta en el repo (skills\ y skills_external\). No baja nada
#                   salvo un skill nuevo de skills.json que todavia no este copiado.
#   actualizar.cmd  Baja la ultima version de cada repo de skills.json, la copia en
#                   skills_external\ y enlaza. Despues haz commit y push para compartirlo.
param([switch]$Actualizar)

$ErrorActionPreference = 'Stop'
trap { Write-Host ""; Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red; exit 1 }
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$cfg = Get-Content (Join-Path $root 'skills.json') -Raw | ConvertFrom-Json
$vendor = Join-Path $root 'skills_external'    # copias guardadas en el repo (se suben a GitHub)
$cache = Join-Path $root '.skills_external_cache'    # clones de trabajo (no se suben)

$agents = [ordered]@{}
foreach ($prop in $cfg.agents.PSObject.Properties) { $agents[$prop.Name] = $prop.Value -replace '^~', $HOME }
$allAgents = @($agents.Keys)

$wanted = @{}
function Add-Wanted($name, $source, $agentList) {
  if ($wanted.ContainsKey($name)) { throw "Skill repetido: $name" }
  if (-not (Test-Path (Join-Path $source 'SKILL.md'))) { throw "No hay SKILL.md en $source" }
  $wanted[$name] = @{ Source = $source; Agents = @($agentList) }
}

function Get-LinkTarget($path) {
  $item = Get-Item $path -Force -ErrorAction SilentlyContinue
  if ($item -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return @($item.Target)[0] }
  return $null
}

. (Join-Path $PSScriptRoot 'config.ps1')

# 1. Skills propios: todo lo que este en skills\ va a todas las herramientas.
$own = Join-Path $root 'skills'
if (Test-Path $own) {
  Get-ChildItem $own -Directory | ForEach-Object { Add-Wanted $_.Name $_.FullName $allAgents }
}

# 2. Skills de otros repos: copias guardadas en skills_external\<autor-repo>\.
foreach ($ext in $cfg.externos) {
  $parts = ($ext.repo -replace '\.git$', '').TrimEnd('/') -split '/'
  $repoName = "$($parts[-2])-$($parts[-1])"
  $dest = Join-Path $vendor $repoName
  $patterns = @($ext.skills)
  $exclude = @($ext.exclude)
  # Que skills ya estan copiados, y si falta alguno de la lista.
  $names = Select-Skills (Find-Skills $dest) $patterns $exclude
  $missing = -not (Test-Path $dest)
  foreach ($p in $patterns) {
    if (@($names | Where-Object { Test-SkillPattern $_ $p }).Count -eq 0) { $missing = $true }
  }

  if ($Actualizar -or $missing) {
    $dir = Join-Path $cache $repoName
    if (-not (Test-Path $dir)) {
      Write-Host "Clonando $($ext.repo)"
      git clone --depth 1 -q $ext.repo $dir
    } else {
      Write-Host "Bajando cambios de $repoName"
      git -C $dir pull --ff-only -q
      if ($LASTEXITCODE -ne 0) {
        # El clon de trabajo se dano o el autor reescribio la historia: se baja de nuevo.
        Write-Host "Volviendo a bajar $repoName"
        Remove-Item $dir -Recurse -Force
        git clone --depth 1 -q $ext.repo $dir
      }
    }
    if ($LASTEXITCODE -ne 0) { throw "git fallo con $($ext.repo)" }

    $base = if ($ext.path) { Join-Path $dir $ext.path } else { $dir }
    $names = Select-Skills (Find-Skills $base) $patterns $exclude
    if ($names.Count -eq 0) { throw "No encontre skills de la lista en $($ext.repo)" }

    New-Item -ItemType Directory -Force $dest | Out-Null
    foreach ($s in $names) {
      robocopy (Join-Path $base $s) (Join-Path $dest $s) /MIR /XD node_modules /NFL /NDL /NJH /NJS /NP | Out-Null
      if ($LASTEXITCODE -ge 8) { throw "No se pudo copiar $s" }
    }
    foreach ($old in (Find-Skills $dest)) {
      if ($names -notcontains $old) {
        Write-Host "Ya no esta en la lista, lo borro: $old"
        Remove-Item (Join-Path $dest $old) -Recurse -Force
      }
    }
    # Borrar carpetas de categoria que quedaron vacias.
    Get-ChildItem $dest -Directory -Recurse | Sort-Object { $_.FullName.Length } -Descending |
      Where-Object { -not (Get-ChildItem $_.FullName -Force) } | Remove-Item -Force

    $licenses = @(Get-ChildItem $dir -File -Filter 'LICENSE*')
    if ($ext.path) { $licenses += @(Get-ChildItem (Split-Path $base) -File -Filter 'LICENSE*') }
    foreach ($lic in $licenses) { Copy-Item $lic.FullName $dest -Force }
    $commit = (git -C $dir rev-parse --short HEAD)
    $date = Get-Date -Format 'yyyy-MM-dd'
    @("# Origen", "", "Copiado de $($ext.repo) (carpeta: $(if ($ext.path) { $ext.path } else { '/' })).",
      "Commit $commit, actualizado el $date con actualizar.cmd.", "",
      "No edites estos archivos: actualizar.cmd los sobrescribe.") |
      Set-Content (Join-Path $dest 'ORIGEN.md') -Encoding utf8
  }

  $agentList = if ($ext.agents) { $ext.agents } else { $allAgents }
  foreach ($s in $names) {
    $src = Join-Path $dest $s
    Add-Wanted (Get-Leaf $s) $src $agentList
    if ($ext.npm -and -not (Test-Path (Join-Path $src 'node_modules'))) {
      Write-Host "Instalando dependencias de $s"
      Push-Location $src
      try { npm install --no-fund --no-audit } finally { Pop-Location }
    }
  }
}

# 3. Enlaces en la carpeta de cada herramienta.
foreach ($agent in $allAgents) {
  $dir = $agents[$agent]
  New-Item -ItemType Directory -Force $dir | Out-Null

  # Quitar enlaces de este repo que ya no estan en la lista.
  Get-ChildItem $dir -Force | Where-Object { $_.PSIsContainer } | ForEach-Object {
    $t = Get-LinkTarget $_.FullName
    if ($t -and $t.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
      $w = $wanted[$_.Name]
      if (-not $w -or $w.Agents -notcontains $agent -or $t -ne $w.Source) {
        [IO.Directory]::Delete($_.FullName, $false)
        if (-not $w -or $w.Agents -notcontains $agent) { Write-Host "Quitado:  $agent/$($_.Name)" }
      }
    }
  }

  foreach ($name in ($wanted.Keys | Sort-Object)) {
    $w = $wanted[$name]
    if ($w.Agents -notcontains $agent) { continue }
    $link = Join-Path $dir $name
    if (Get-Item $link -Force -ErrorAction SilentlyContinue) {
      $t = Get-LinkTarget $link
      if (-not $t) { Write-Warning "$link es una carpeta normal, no un enlace: no la toco"; continue }
      if ($t -eq $w.Source) { continue }
      [IO.Directory]::Delete($link, $false)
    }
    New-Item -ItemType Junction -Path $link -Target $w.Source | Out-Null
    Write-Host "Enlazado: $agent/$name"
  }
}

# 4. Plugins de Claude Code.
if ($cfg.plugins) {
  if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Warning "No encontre 'claude': instala Claude Code para los plugins"
  } else {
    $installed = (claude plugin list) -join "`n"
    foreach ($p in $cfg.plugins) {
      if ($installed -notmatch [regex]::Escape($p.plugin)) {
        Write-Host "Instalando plugin $($p.plugin)"
        claude plugin marketplace add $p.marketplace
        claude plugin install $p.plugin --scope user
      } elseif ($Actualizar) {
        Write-Host "Actualizando plugin $($p.plugin)"
        claude plugin marketplace update $p.marketplaceName | Out-Null
        claude plugin update $p.plugin
      }
    }
  }
}

if ($Actualizar) {
  Write-Host ""
  Write-Host "Listo. Para compartirlo con tus otras compus:"
  Write-Host "  git add -A; git commit -m 'Actualizar skills'; git push"
} else {
  Write-Host "Listo. Reinicia Claude, Codex o Copilot para que vean los cambios."
}

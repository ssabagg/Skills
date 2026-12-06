# Cómo actualizar mis skills

Los skills vienen de dos lugares, y cada uno se actualiza distinto:

``` d
Repos originales (benjitaylor, cursor, ...)
        │
        │  actualizar.cmd        ← trae lo nuevo de los AUTORES
        ▼
Mi repo ssabagg/Skills (GitHub)
        │
        │  Pull + sync.cmd       ← trae lo de MI repo a mis otras compus
        ▼
Mis otras compus
```

- **`git pull`** solo trae lo que ya está en mi repo. No trae lo nuevo de los autores.
- **`actualizar.cmd`** va a los repos originales, baja lo nuevo y lo copia a `skills_external\`.
- Si no corro `actualizar.cmd`, mis skills se quedan en la versión guardada. Nada cambia sin que lo vea.

---

## 1. Traer versiones nuevas de los autores (en UNA compu)

1. Doble clic en **`actualizar.cmd`** (en `D:\Github\Skills`).
2. Abro **GitHub Desktop**: en *Changes* veo qué llegó (skills nuevos, modificados o borrados).
3. Escribo un resumen (ej. `Actualizar skills`) → **Commit to main** → **Push origin**.
4. Reinicio Claude, Codex y VS Code para que carguen los cambios.

## 2. Pasar los cambios a mis otras compus

1. En GitHub Desktop: **Fetch origin** → **Pull origin**.
2. Doble clic en **`sync.cmd`**.
3. Reinicio Claude, Codex y VS Code.

## 3. Compu nueva

```powershell
git clone https://github.com/ssabagg/Skills D:\Github\Skills
```
```powershell
D:\Github\Skills\sync.cmd
```

O desde GitHub Desktop: *File → Clone repository → ssabagg/Skills* en `D:\Github\Skills`, y luego `sync.cmd`.

---

## Agregar o quitar skills

### Agregar skills de otro repo: `agregar.cmd`

1. Copio el link de GitHub (del navegador, tal cual).
2. Doble clic en **`agregar.cmd`** → pego el link → Enter.
3. Me muestra los skills que encontró y pregunta *¿Agregar todos? [S/n]*.
   Enter = todos; `n` = escribo solo los que quiero, separados por coma.
4. Commit y Push en GitHub Desktop.

Sirve cualquier link de este tipo:

| Link | Qué agrega |
|---|---|
| `https://github.com/autor/repo` | Busca solo dónde están los skills |
| `https://github.com/autor/repo/tree/main/carpeta/skills` | Los skills de esa carpeta |
| `https://github.com/autor/repo/tree/main/skills/un-skill` | Solo ese skill |
| `autor/repo` | Igual que el primero |

Si después pego el link de otro skill del mismo repo, lo suma a los que ya tenía.

### Quitar: `quitar.cmd`

Doble clic → me muestra la lista numerada → escribo el número → Commit y Push.
Borra la copia y los enlaces de ese repo.

### Agregar uno mío

Creo `skills\<nombre>\SKILL.md` → `sync.cmd` → Commit y Push.

### A mano (opcional)

Todo queda guardado en `skills.json`, y también se puede editar directo. `"skills": ["*"]` toma
**todos** los skills de esa carpeta: si el autor agrega uno nuevo, `actualizar.cmd` lo trae solo.
Si los pongo por nombre, solo se actualizan esos.

Ejemplo de entrada:

```json
{
  "repo": "https://github.com/autor/repo",
  "path": "carpeta/de/los/skills",
  "skills": ["skill-1", "categoria/*"],
  "exclude": ["categoria/skill-que-no-quiero"],
  "agents": ["codex", "copilot"],
  "npm": true
}
```

- `skills`: nombres de skills, `"carpeta/*"` para todos los de una subcarpeta, o `"*"` para todos.
- `path`: opcional, si los skills no están en la raíz del repo.
- `exclude`: opcional; los que no quiero aunque entren en `skills`. `agregar.cmd` pone aquí los que
  chocan con un nombre que ya tengo.
- `agents`: opcional; sin él, va a Claude, Codex y Copilot.
- `npm`: opcional; corre `npm install` en el skill la primera vez en cada compu.

## Plugins de Claude (pstack)

En Claude, pstack va como plugin, no como enlace. `actualizar.cmd` también lo actualiza.
Para que se actualice solo: en Claude Code escribo `/plugin` → **Marketplaces** → `cursor-plugins`
→ **Enable auto-update**.

---

## Dónde están las cosas

| Carpeta | Qué es |
|---|---|
| `D:\Github\Skills\skills\` | Mis skills propios |
| `D:\Github\Skills\skills_external\` | Copias de skills de otros (no editar: `actualizar.cmd` las sobrescribe) |
| `D:\Github\Skills\.skills_external_cache\` | Clones de trabajo (no se suben a GitHub) |
| `%USERPROFILE%\.claude\skills\` | Enlaces para Claude |
| `%USERPROFILE%\.codex\skills\` | Enlaces para Codex |
| `%USERPROFILE%\.copilot\skills\` | Enlaces para GitHub Copilot |

Las carpetas de `.claude`, `.codex` y `.copilot` **no son copias**: son enlaces (ícono con flechita)
a `D:\Github\Skills`. Si borro uno, `sync.cmd` lo vuelve a crear. **No borrar `D:\Github\Skills`.**

## Si algo falla

- **No aparece un skill:** corro `sync.cmd` y reinicio la herramienta.
- **En VS Code no salen:** uso el chat en modo **Agent** y reviso que *Agent Skills* esté activado en la configuración.
- **`actualizar.cmd` da error de git:** reviso mi conexión a internet, o borro la carpeta de ese repo en `.skills_external_cache\` y lo vuelvo a correr.
- **Aviso "es una carpeta normal, no un enlace":** hay una carpeta real con ese nombre en `.claude`/`.codex`/`.copilot`; la muevo o la borro y corro `sync.cmd`.

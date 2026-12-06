# Skills

Mis skills y los que me gustan de otros, guardados aquí para usarlos en todas mis compus con
Claude Code, Codex y GitHub Copilot.

## Qué hay aquí

- `skills/`: mis propios skills (una carpeta con `SKILL.md` cada uno).
- `skills_external/`: copias de skills de otros repos, una carpeta por repo, con su licencia y un `ORIGEN.md`
  que dice de dónde y de qué commit salieron. No los edito a mano: `actualizar.cmd` los sobrescribe.
- `skills.json`: qué skills de otros repos quiero y en qué herramientas, más los plugins de Claude.
- `sync.cmd`: conecta todo (enlaces en `~/.claude/skills`, `~/.codex/skills` y `~/.copilot/skills`).
- `actualizar.cmd`: baja la última versión de los repos de `skills.json` y la copia en `skills_external/`.

## Uso

| Quiero… | Hago… |
|---|---|
| Instalar en una compu nueva | `git clone https://github.com/ssabagg/Skills D:\Github\Skills` y luego `sync.cmd` |
| Traer los cambios que hice en otra compu | `git pull` y luego `sync.cmd` |
| Actualizar los skills de otros | `actualizar.cmd`, luego commit y push |
| Agregar skills de otro repo | Los agrego en `externos` de `skills.json`, `sync.cmd`, commit y push |
| Quitar un skill de otro repo | Lo borro de `skills.json`, `actualizar.cmd`, commit y push |
| Agregar uno mío | Creo `skills/<nombre>/SKILL.md`, `sync.cmd`, commit y push |

### Formato de `externos` en `skills.json`

```json
{
  "repo": "https://github.com/autor/repo",
  "path": "carpeta/donde/estan/los/skills",
  "skills": ["skill-1", "skill-2"],
  "agents": ["codex", "copilot"],
  "npm": true
}
```

- `skills`: nombres de las carpetas que quiero, o `["*"]` para todas.
- `path`: opcional, si los skills no están en la raíz del repo.
- `agents`: opcional; sin él, va a todas las herramientas.
- `npm`: opcional; corre `npm install` en el skill la primera vez en cada compu.

## Fuentes

| Skills | Repo | Licencia | Dónde se usan |
|---|---|---|---|
| stageshow | github.com/benjitaylor/skills | MIT | Claude, Codex, Copilot |
| todos los de pstack | github.com/cursor/plugins (`pstack/skills`) | MIT | Codex y Copilot (en Claude va como plugin `pstack@cursor-plugins`) |

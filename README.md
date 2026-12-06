# 🧰 Mis Skills

Los skills que uso con **Claude Code**, **Codex** y **GitHub Copilot**, guardados en un solo lugar
para tenerlos iguales en todas mis compus.

> **¿Qué es un skill?** Una carpeta con instrucciones (`SKILL.md`) que le enseña al agente a hacer
> algo bien. El agente lo usa solo cuando tu pedido encaja, o cuando lo llamas por su nombre
> (ej. `/grill-me`).

---

## ⚡ Uso rápido

| Quiero… | Doble clic en… |
|---|---|
| Agregar skills de GitHub | **`agregar.cmd`** → pego el link |
| Quitar skills | **`quitar.cmd`** |
| Traer versiones nuevas de los autores | **`actualizar.cmd`** |
| Conectar todo (compu nueva o después de un Pull) | **`sync.cmd`** |

Después de cambiar algo: **Commit** y **Push** en GitHub Desktop.
Paso a paso → [COMO-ACTUALIZAR.md](COMO-ACTUALIZAR.md)

---

## 📦 Colecciones

| | Colección | Para qué | Aprende aquí |
|---|---|---|---|
| 🎨 | [**Emil Kowalski**](#-emil-kowalski--diseño-y-animación) | Diseño de UI y animaciones que se sienten bien | ▶️ [Video](https://youtu.be/Ysr7oNDajJI?t=70) |
| 🧠 | [**pstack**](#-pstack--trabajar-con-rigor) (Cursor) | Escribir menos código pero mejor; flujo de trabajo serio | 🗺️ [Mapa interactivo](https://erictechpro.github.io/super-board/pstack/) |
| 🧱 | [**Matt Pocock**](#-matt-pocock--ingeniería-de-verdad) | Planear, especificar, construir y revisar como ingeniero | ▶️ [Video 1](https://www.youtube.com/watch?v=EJyuu6zlQCg) · ▶️ [Video 2](https://www.youtube.com/watch?v=M6mYodf0dJM) |
| 🎬 | [**Stageshow**](#-stageshow--ui-falsa-para-demos) | Ilustraciones y demos animados de UI de producto | 🌐 [Cómo funciona](https://benji.org/stageshow) |

---

## 🗂️ ¿Cuál uso? (por tema)

### 🎨 Diseño y animación
| Skill | Para |
|---|---|
| `emil-design-eng` | Pulir un componente: hover, press, transiciones, detalles |
| `animate` | Crear una animación desde cero |
| `review-animations` | Revisión estricta de animaciones *(llámalo tú)* |
| `apple-design` | Estilo Apple: gestos, resortes, materiales |
| `mobile-native` | Que una web se sienta app en el celular |
| `stageshow` | Mockups y demos animados de un producto |

### 🧱 Estructura y arquitectura
| Skill | Para |
|---|---|
| `architect` | Diseñar tipos y módulos antes de escribir código |
| `codebase-design` | Diseñar módulos "profundos" con interfaces simples |
| `improve-codebase-architecture` | Encontrar qué mejorar en la estructura (reporte visual) |
| `domain-modeling` | Ordenar los términos del proyecto (glosario, decisiones) |
| `principle-*` | 24 principios de ingeniería de pstack (raíz del problema, tipos, simplicidad…) |

### 🧭 Planear
| Skill | Para |
|---|---|
| `grill-me` | Que te interrogue hasta que tu plan esté claro |
| `to-spec` / `to-tickets` | Convertir la plática en especificación y en tickets |
| `wayfinder` | Planear algo enorme que no cabe en una sesión |
| `figure-it-out` | Armar un plan auditable para cambios grandes |
| `sharpen` | Mejorar un pedido antes de empezar |

### 🛠️ Construir
| Skill | Para |
|---|---|
| `implement` | Implementar a partir de una spec o tickets |
| `poteto-mode` | Modo de trabajo riguroso de pstack (el principal) |
| `tdd` | Primero la prueba, luego el código |
| `arena` / `swarm` | Varios agentes en paralelo y quedarse con lo mejor |

### 🔍 Revisar y arreglar
| Skill | Para |
|---|---|
| `code-review` | Revisar cambios contra los estándares y la spec |
| `diagnosing-bugs` | Encontrar la causa de un bug difícil |
| `blast-radius` | Ver qué más puede romper un cambio |
| `interrogate` | Revisión adversarial con varios modelos |
| `break-ui` | Romper la UI con datos extremos |
| `fix-layout-shift` | Contenido que brinca al cargar |

### 📖 Entender y explicar
| Skill | Para |
|---|---|
| `how` / `why` | Cómo funciona algo / por qué es así |
| `teach` | Explicación clara de un tema o trabajo |
| `ketchup` | Ponerte al día de lo que pasó en el chat |
| `bro` / `wait-what` | "Dímelo en simple" |

### ✍️ Escribir
| Skill | Para |
|---|---|
| `unslop` | Quitarle lo "escrito por IA" a un texto |
| `technical-writing` | Documentación técnica bien escrita |
| `writing-for-agents` | Escribir skills, `CLAUDE.md` o `AGENTS.md` |
| `pr` / `handoff` | Descripción de PR / pasarle el trabajo a otro agente |

---

## 🎨 Emil Kowalski · Diseño y animación

Creador de [Sonner](https://sonner.emilkowal.ski) y [Vaul](https://vaul.emilkowal.ski). Sus skills
enseñan a hacer interfaces que **se sienten** bien: animaciones con propósito, gestos que siguen el
dedo y detalles pulidos.

▶️ **Video:** [Insane Claude Design Skills You Need To Actually Build Beautiful Sites](https://youtu.be/Ysr7oNDajJI?t=70) (AI LABS)
📁 [github.com/emilkowalski/skill](https://github.com/emilkowalski/skill)
🚀 **Empieza con:** `/ask-emil` te dice qué skill usar.

<details>
<summary>Los 21 skills</summary>

| Skill | Para |
|---|---|
| `animate` | Crear una animación desde cero |
| `animate-expo` | Animaciones en React Native / Expo |
| `animation-performance` | Que la animación no se trabe |
| `animation-vocabulary` | "¿Cómo se llama ese efecto?" |
| `apple-design` | Estilo Apple: gestos, resortes, materiales |
| `ask-emil` | Te dice qué skill usar *(llámalo tú)* |
| `ask-sonner` | Todo sobre la librería de toasts Sonner |
| `break-ui` | Romper la UI con datos extremos |
| `choreograph` | Coordinar varias animaciones juntas |
| `emil-design-eng` | Pulido general de componentes |
| `find-animation-opportunities` | Dónde falta animación |
| `fix-layout-shift` | Contenido que brinca al cargar |
| `gestures` | Arrastrar, deslizar, sheets |
| `improve-animations` | Auditoría de animaciones del proyecto |
| `learn-taste` | Convierte tus correcciones en reglas *(llámalo tú)* |
| `mobile-native` | Que una web se sienta app en el celular |
| `pick-ui-library` | Elegir librería de UI *(llámalo tú)* |
| `prototype` | Varias versiones para comparar *(llámalo tú)* |
| `remove-animations` | Quitar animaciones de más |
| `review-animations` | Revisión estricta *(llámalo tú)* |
| `write-swift` | Swift moderno |

</details>

---

## 🧠 pstack · Trabajar con rigor

De Lauren Tan (poteto), publicado por Cursor. Su idea: *"si quieres ir rápido, primero ve profundo"*.
Escribes menos código pero de más calidad, con flujos que puedes paralelizar con confianza.

🗺️ **Guía visual:** [Mapa de pstack](https://erictechpro.github.io/super-board/pstack/): todos los skills por categoría
📁 [github.com/cursor/plugins/tree/main/pstack](https://github.com/cursor/plugins/tree/main/pstack)
🚀 **Empieza con:** `setup-pstack` (una vez) y luego `poteto-mode` para cualquier tarea seria.

> En **Claude** va como plugin, así que los nombres llevan prefijo: `/pstack:poteto-mode`.
> En **Codex y Copilot** van sin prefijo: `poteto-mode`.

<details>
<summary>Los 60 skills</summary>

| Grupo | Skills |
|---|---|
| Empezar | `setup-pstack`, `poteto-mode`, `poteto-help` |
| Entender | `how`, `why`, `teach`, `recall`, `in-your-own-words`, `reframe` |
| Planear | `figure-it-out`, `sharpen`, `architect`, `statechart` |
| Construir | `tdd`, `arena`, `swarm`, `make-bot-ui`, `typescript-best-practices` |
| Revisar | `interrogate`, `blast-radius`, `benchmark-checklist`, `correct`, `no-comments`, `no-prose` |
| Verificar | `create-verification-skill`, `maintain-verification-skill`, `create-formal-verification-skill`, `maintain-formal-verification-skill` |
| Comunicar | `ketchup`, `ketchup-video`, `bro`, `show-me-your-work`, `unslop`, `technical-writing` |
| Mejorar tu flujo | `automate-me`, `reflect` |
| Principios (24) | `principle-attack-the-premise`, `principle-boundary-discipline`, `principle-build-the-lever`, `principle-encode-lessons-in-structure`, `principle-exhaust-the-design-space`, `principle-experience-first`, `principle-explain-the-number`, `principle-fix-root-causes`, `principle-foundational-thinking`, `principle-guard-the-context-window`, `principle-laziness-protocol`, `principle-make-operations-idempotent`, `principle-migrate-callers-then-delete-legacy-apis`, `principle-minimize-reader-load`, `principle-model-the-domain`, `principle-never-block-on-the-human`, `principle-outcome-oriented-execution`, `principle-prove-it-works`, `principle-redesign-from-first-principles`, `principle-separate-before-serializing-shared-state`, `principle-sequence-verifiable-units`, `principle-subtract-before-you-add`, `principle-test-behavior-not-implementation`, `principle-type-system-discipline` |

</details>

---

## 🧱 Matt Pocock · Ingeniería de verdad

Educador de TypeScript ([Total TypeScript](https://www.totaltypescript.com), [AI Hero](https://www.aihero.dev)).
Skills pequeños y combinables para hacer **ingeniería de verdad, no "vibe coding"**: alinear el plan,
dividirlo en tickets, implementar y revisar.

▶️ **Videos:**
- [5 Claude Code skills I use every single day](https://www.youtube.com/watch?v=EJyuu6zlQCg)
- [mattpocock/skills: A complete AI Coding workflow, end-to-end](https://www.youtube.com/watch?v=M6mYodf0dJM)

📁 [github.com/mattpocock/skills](https://github.com/mattpocock/skills)
🚀 **Empieza con:** `/grill-me` para aclarar una idea. Para el flujo completo con tickets, corre
`/setup-matt-pocock-skills` una vez en cada repo.

<details>
<summary>Los 24 skills que tengo (engineering + productivity)</summary>

| Skill | Para |
|---|---|
| `ask-matt` | Te dice qué skill o flujo usar |
| `grill-me` / `grilling` | Interrogarte hasta que el plan esté claro |
| `grill-with-docs` | Igual, y además escribe la documentación |
| `to-spec` | Convertir la plática en especificación |
| `to-tickets` | Dividir un plan en tickets |
| `wayfinder` | Planear trabajo enorme como mapa de decisiones |
| `implement` / `implement-spec` | Implementar a partir de spec o tickets |
| `codebase-design` | Diseñar módulos con interfaces simples |
| `improve-codebase-architecture` | Encontrar mejoras de arquitectura |
| `domain-modeling` | Glosario y decisiones del proyecto |
| `code-review` | Revisar cambios contra estándares y spec |
| `diagnosing-bugs` | Encontrar la causa de bugs difíciles |
| `research` | Investigar en fuentes confiables y guardarlo en un `.md` |
| `triage` | Clasificar issues y PRs |
| `pr` | Escribir la descripción de un PR |
| `retro` | Retrospectiva de una sesión |
| `handoff` | Pasarle el trabajo a otro agente |
| `to-questionnaire` | Convertir una duda en cuestionario para otra persona |
| `wait-what` | "No entendí, explícalo otra vez" |
| `wizard` | Asistente paso a paso para cosas que solo tú puedes hacer |
| `writing-for-agents` | Escribir skills y `CLAUDE.md` |
| `setup-matt-pocock-skills` | Configuración inicial del repo |

No incluí `tdd`, `teach` y `prototype` porque ya tengo skills con esos nombres (de pstack y Emil),
ni las carpetas `misc` e `in-progress`.

</details>

---

## 🎬 Stageshow · UI falsa para demos

De Benji Taylor. Hace **mockups de producto que parecen reales**: ventanas, dashboards, celulares y
demos animados con cursor, para landing pages, tarjetas de features o documentación.

🌐 [Cómo funciona](https://benji.org/stageshow) · 📁 [github.com/benjitaylor/skills](https://github.com/benjitaylor/skills)

---

## 📁 Qué hay en esta carpeta

```
Skills/
├── skills/            ← mis propios skills
├── skills_external/   ← copias de los skills de otros (no editar)
├── skills.json        ← la lista de qué uso
├── *.cmd              ← agregar, quitar, sync, actualizar
└── scripts/           ← el código de los .cmd
```

Todos los skills de otros son **licencia MIT** y cada carpeta en `skills_external/` trae su licencia y un
`ORIGEN.md` con el repo y la versión de donde salió.

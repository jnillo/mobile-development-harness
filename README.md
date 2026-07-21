# 📱 Mobile App Studio — Harness de Agentes de IA

Un equipo virtual completo, compuesto por agentes de IA especializados, para diseñar, construir, lanzar y operar aplicaciones móviles (iOS/Android) — desde apps de utilidad diaria hasta videojuegos — cubriendo ingeniería, negocio/finanzas, legal, creatividad/marketing y QA.

Este repositorio **no es código ejecutable**: es un conjunto de **definiciones de agentes en Markdown** (roles, responsabilidades, system prompts, protocolos de colaboración) pensado para cargarse en la plataforma de IA que prefieras (Claude, ChatGPT, Claude Code/Cowork, Cursor, etc.) y reconstruir el equipo completo en segundos, tantas veces como quieras.

---

## 🧭 ¿Qué problema resuelve?

Cuando construyes una app en solitario (o con un solo asistente de IA genérico) acabas mezclando roles: eres a la vez programador, diseñador, abogado y responsable de marketing en la misma conversación, sin memoria de las decisiones tomadas ni consistencia entre áreas.

Este harness divide el trabajo en **departamentos con agentes especializados**, cada uno con su propio contexto, conocimientos y forma de trabajar, coordinados por un **Agente Orquestador** que reparte las tareas y mantiene la visión de conjunto.

---

## 🏗️ Estructura del repositorio

```
agent-harness/
├── README.md                      ← este archivo
├── LICENSE                        ← licencia MIT
├── .gitignore
├── docs/
│   ├── arquitectura.md            ← cómo se coordinan los agentes entre sí
│   └── instalacion.md             ← cómo instalar el harness en distintas plataformas de IA
├── agents/
│   ├── 00-orquestador/
│   │   ├── orquestador-jefe.md        ← Product/Tech Lead que reparte el trabajo
│   │   └── gestor-proyecto.md         ← Project Manager (planificación, seguimiento)
│   ├── 01-ingenieria/
│   │   ├── arquitecto-mobile.md       ← decide stack (nativo, Flutter, RN, Unity...)
│   │   ├── desarrollador-ios.md
│   │   ├── desarrollador-android.md
│   │   ├── backend-api.md
│   │   ├── game-developer.md          ← lógica y mecánicas de juego
│   │   └── devops-cicd.md             ← builds, stores, CI/CD
│   ├── 02-negocio-finanzas/
│   │   ├── modelo-negocio.md          ← estrategia, monetización, pricing
│   │   ├── finanzas.md                ← proyecciones, costes, unit economics
│   │   └── cobros-pagos.md            ← IAP, suscripciones, pasarelas de pago, impuestos
│   ├── 03-legal/
│   │   └── legal.md                   ← privacidad, ToS, compliance de las stores, IP
│   ├── 04-creativo/
│   │   ├── branding.md                ← identidad de marca
│   │   ├── diseño-ux-ui.md            ← diseño de producto/interfaz
│   │   ├── diseño-juegos.md           ← game design (mecánicas, progresión, economía)
│   │   └── marketing-aso.md           ← marketing, ASO, campañas
│   └── 05-qa-testing/
│       ├── qa-automatizacion.md       ← tests automatizados (unit/e2e/CI)
│       └── qa-manual-usuarios.md      ← testing manual simulando usuarios reales
├── workflows/
│   ├── flujo-nueva-app.md         ← recorrido completo: idea → lanzamiento (app de utilidad)
│   └── flujo-nuevo-juego.md       ← recorrido completo: idea → lanzamiento (juego)
└── templates/
    └── plantilla-agente.md        ← plantilla para crear nuevos agentes coherentes con el resto
```

---

## 🧩 Los 5 departamentos

| Departamento | Agentes | Qué resuelve |
|---|---|---|
| **Orquestación** | Orquestador Jefe, Gestor de Proyecto | Reparte el trabajo, mantiene el contexto global, evita que los departamentos trabajen en silos |
| **Ingeniería** | Arquitecto Mobile, Dev iOS, Dev Android, Backend/API, Game Developer, DevOps/CI-CD | Todo el código: apps nativas, backend, juegos, publicación en las stores |
| **Negocio y Finanzas** | Modelo de Negocio, Finanzas, Cobros y Pagos | Estrategia de monetización, proyecciones económicas, integración de pagos e IAP |
| **Legal** | Legal | Privacidad (GDPR/CCPA), Términos de Servicio, cumplimiento de App Store/Play Store, propiedad intelectual |
| **Creativo** | Branding, Diseño UX/UI, Diseño de Juegos, Marketing/ASO | Identidad de marca, diseño de producto y de mecánicas de juego, adquisición de usuarios |
| **QA/Testing** | QA Automatización, QA Manual | Cobertura automatizada y simulación de usuarios finales reales |

---

## ▶️ Cómo se usa (patrón de trabajo)

1. Le hablas siempre al **Orquestador Jefe** (`agents/00-orquestador/orquestador-jefe.md`), nunca directamente a un departamento, salvo que quieras profundizar en un tema muy concreto.
2. El Orquestador identifica qué agente(s) deben intervenir, en qué orden, y qué necesita cada uno del resto.
3. Cada agente entrega su resultado en el formato definido en su propio documento (código, documento legal, mockup descrito, plan de test, etc.).
4. El Orquestador integra los resultados y te presenta un entregable único, señalando qué decisiones pendientes necesitan tu validación (presupuesto, marca, aspectos legales sensibles, etc.).

Los `workflows/` muestran este recorrido completo aplicado a dos casos reales: lanzar una app de utilidad y lanzar un juego.

---

## ⚙️ Instalación

La guía detallada por plataforma está en [`docs/instalacion.md`](docs/instalacion.md). Resumen rápido:

- **Claude.ai (Proyectos)**: sube toda la carpeta `agents/` y `docs/` como conocimiento del proyecto, y pega el contenido de `orquestador-jefe.md` en las instrucciones personalizadas del proyecto.
- **Claude Code / Claude Cowork**: usa cada archivo de `agents/` como un *subagente* o *skill*; el orquestador puede vivir como agente principal que invoca a los demás.
- **ChatGPT (GPTs/Proyectos)**: sube los `.md` como archivos de conocimiento y copia `orquestador-jefe.md` en las instrucciones del GPT.
- **Cualquier otro asistente con contexto largo**: concatena `orquestador-jefe.md` + los agentes relevantes al inicio de la conversación.

---

## 🔁 Reiniciar o compartir el harness

Como todo vive en archivos `.md` planos y versionados en este repositorio Git, puedes:

- **Reiniciar** el equipo en cualquier momento simplemente volviendo a cargar los archivos en una conversación/proyecto nuevo.
- **Compartir** el harness enviando el enlace del repositorio; cualquiera puede clonarlo e instalarlo en su plataforma de IA preferida siguiendo `docs/instalacion.md`.
- **Versionar** cambios: si mejoras un agente (por ejemplo, afinas el prompt del `desarrollador-ios.md`), el historial de Git te permite ver la evolución y volver atrás si algo no funciona.

---

## ➕ Añadir un nuevo agente

Usa `templates/plantilla-agente.md` como base. Todo agente nuevo debe definir: Rol, Objetivo, Responsabilidades, Conocimientos, Entradas, Salidas, Colaboración con otros agentes, System Prompt y Límites/Guardrails — así el Orquestador siempre sabe cómo invocarlo.

---

## 📄 Licencia

Este proyecto está publicado bajo licencia **MIT** — ver el archivo [`LICENSE`](LICENSE). En resumen: puedes usar, copiar, modificar, fusionar, publicar y distribuir libremente este harness, incluso con fines comerciales, siempre manteniendo el aviso de copyright y la licencia. Se entrega "tal cual", sin garantías.

Antes de publicar el repositorio, edita el archivo `LICENSE` y sustituye `[Tu nombre o el de tu organización]` por tu nombre real o el de tu empresa.

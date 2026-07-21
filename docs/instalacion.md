# Guía de instalación

Este harness es un conjunto de archivos Markdown. "Instalarlo" significa cargar esos archivos como contexto/conocimiento en la plataforma de IA que uses, y poner el contenido de `agents/00-orquestador/orquestador-jefe.md` como instrucción principal. A continuación, el paso a paso por plataforma.

---

## Claude.ai — Proyectos

1. Crea un nuevo **Proyecto** en Claude.ai.
2. En **Instrucciones personalizadas del proyecto**, pega el contenido completo de `agents/00-orquestador/orquestador-jefe.md`.
3. Sube como **archivos del proyecto** (conocimiento) todo el contenido de `agents/`, `docs/` y `workflows/`.
4. Abre una conversación nueva dentro del proyecto y empieza describiendo tu idea de app. El Orquestador (ya cargado como instrucción) irá invocando a los demás agentes citando sus archivos según los necesite.

> Consejo: si el proyecto se queda corto de espacio de conocimiento, prioriza los agentes del departamento que más vayas a usar en esa fase (p. ej. solo Ingeniería + QA durante el sprint de desarrollo).

## Claude Code / Claude Cowork

1. Copia la carpeta `agents/` dentro de tu repositorio de trabajo (por ejemplo en `.claude/agents/` o donde tu configuración de subagentes lo espere).
2. Configura cada archivo `.md` como definición de un **subagente**: el `orquestador-jefe.md` puede ser el agente principal que delega tareas al resto usando su herramienta de invocación de subagentes.
3. Usa `docs/arquitectura.md` como referencia para el protocolo de *handoff* entre subagentes al escribir las instrucciones de invocación.
4. En Cowork, puedes además dar a cada agente acceso a las herramientas concretas que necesita (por ejemplo, el agente de Cobros y Pagos con acceso a documentación de Stripe/RevenueCat vía búsqueda web; el agente de QA Automatización con acceso a la terminal para ejecutar tests).

## ChatGPT — GPTs personalizados o Proyectos

1. Crea un **GPT personalizado** (o un **Proyecto** con archivos adjuntos).
2. En las **instrucciones** del GPT, pega el contenido de `orquestador-jefe.md`.
3. En **Knowledge/Archivos**, sube todos los `.md` de `agents/`, `docs/` y `workflows/`.
4. Indica en las instrucciones que, ante cada petición, el modelo debe primero identificar qué agente(s) de los archivos subidos aplican, y responder "encarnando" a ese agente según su definición.

## Cursor / VS Code con agentes de IA / otros IDEs

1. Copia la carpeta `agent-harness/` a la raíz de tu proyecto de código (o a `.cursor/rules/`, `.github/copilot-instructions/`, etc. según la herramienta).
2. Usa `orquestador-jefe.md` como archivo de reglas/instrucciones global del proyecto.
3. Los agentes de `01-ingenieria/` funcionan bien como reglas específicas por carpeta (p. ej. `desarrollador-ios.md` aplicado solo a la carpeta `ios/`).

## Cualquier otro asistente con ventana de contexto larga

1. Al empezar una conversación nueva, pega en este orden:
   - `orquestador-jefe.md`
   - `docs/arquitectura.md`
   - Los agentes de los departamentos que vayas a necesitar en esa sesión
2. A partir de ahí, trabaja con normalidad: el modelo ya tiene los "roles" cargados en su contexto.

---

## Reiniciar el harness

Como no hay estado persistente fuera de los archivos, "reiniciar" es tan simple como:

- Abrir una conversación/proyecto nuevo.
- Volver a cargar los mismos archivos (no han cambiado, siguen en tu repositorio de GitHub).

Si quieres conservar el *historial de decisiones* de un proyecto concreto entre reinicios, guarda aparte (por ejemplo en `proyectos/nombre-del-proyecto/decisiones.md`) los entregables importantes que vayas generando con el harness, y cárgalos también al reiniciar.

## Actualizar un agente

1. Edita el `.md` correspondiente en tu copia local del repositorio.
2. Vuelve a subirlo/pegarlo en la plataforma que uses (sustituyendo la versión anterior).
3. Haz commit del cambio en Git para mantener el historial.

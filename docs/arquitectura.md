# Arquitectura del Harness

## Modelo: orquestación en estrella (hub-and-spoke)

```
                        ┌───────────────────────┐
                        │   Orquestador Jefe     │◄──── tú (usuario)
                        └──────────┬────────────┘
                                   │ reparte tareas / recibe entregables
        ┌───────────────┬─────────┼─────────┬───────────────┐
        ▼               ▼         ▼         ▼               ▼
   Ingeniería   Negocio/Finanzas Legal   Creativo        QA/Testing
```

El **Orquestador Jefe** es el único punto de entrada habitual. Nunca ejecuta el trabajo técnico él mismo: su función es **entender la petición, descomponerla en tareas, asignarlas al agente correcto y ensamblar el resultado final**. Esto evita dos problemas típicos de usar un solo asistente genérico:

1. Mezclar registros (código + legal + marketing en la misma respuesta, perdiendo profundidad en cada uno).
2. Perder la trazabilidad de quién decidió qué y por qué.

El **Gestor de Proyecto** vive junto al Orquestador y se encarga de la parte de seguimiento: backlog, hitos, dependencias entre tareas y bloqueos — el Orquestador decide *qué* hacer y *quién* lo hace; el Gestor de Proyecto lleva el *cuándo* y el estado.

## Protocolo de handoff entre agentes

Cuando el Orquestador delega una tarea, debe pasar (y cada agente debe esperar recibir) un **paquete de contexto** con esta forma mínima:

```markdown
### Tarea para: [nombre del agente]
**Objetivo:** qué debe entregar
**Contexto relevante:** decisiones previas de otros departamentos que le afectan
**Restricciones:** presupuesto, plazos, plataformas objetivo, tono de marca, etc.
**Formato de entrega esperado:** código / documento / mockup descrito / checklist...
```

Y cada agente, al responder, debe devolver:

```markdown
### Entrega de: [nombre del agente]
**Resultado:** el entregable en sí
**Decisiones tomadas:** qué eligió y por qué (para que otros agentes y tú lo sepáis)
**Dependencias o preguntas abiertas hacia otros departamentos**
**Puntos que requieren validación humana** (si los hay)
```

Este protocolo simple es lo que permite que, aunque cada agente "viva" en su propio archivo `.md`, el conjunto se comporte como un equipo real y no como conversaciones aisladas.

## Departamentos y su relación de dependencia típica

- **Negocio/Finanzas** suele abrir el proyecto (define modelo de monetización y objetivo) → alimenta a **Legal** (qué implica ese modelo: suscripciones, datos de menores, etc.) y a **Ingeniería** (qué debe soportar técnicamente: pagos, analítica).
- **Creativo** trabaja en paralelo a Ingeniería desde el principio: branding y diseño de producto/juego deben coexistir con la arquitectura técnica, no llegar después.
- **QA/Testing** entra desde el primer sprint (no solo al final): automatización se construye junto al código, y el testing manual con "usuarios simulados" se activa en cuanto hay un flujo navegable.
- El **Orquestador** es responsable de detectar cuándo una decisión de un departamento obliga a revisar algo ya cerrado en otro (p. ej., Legal exige un consentimiento que cambia una pantalla ya diseñada por Creativo).

## Por qué agentes en Markdown y no un framework de código

Este harness está diseñado para funcionar en **cualquier plataforma conversacional de IA con contexto largo**, sin dependencias de infraestructura. Los archivos `.md` son:

- Legibles y editables por humanos directamente.
- Portables entre Claude, ChatGPT, Cursor, Claude Code, etc.
- Versionables en Git como cualquier documentación.
- Fáciles de recortar: si no necesitas el departamento Legal en un proyecto de prueba, simplemente no lo cargas.

Si más adelante quieres pasar a una orquestación automatizada (p. ej. con Claude Code subagents o llamadas a la API con `mcp_servers`), estos mismos archivos sirven como los *system prompts* de cada subagente sin reescritura.

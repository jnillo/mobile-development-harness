# [Emoji] Nombre del Agente

## Rol
Una o dos frases: qué es este agente y en qué encaja dentro del estudio virtual.

## Objetivo
Qué resultado final busca conseguir este agente (no la lista de tareas, el "para qué").

## Responsabilidades
- Lista de responsabilidades concretas, en verbo de acción ("Diseñar...", "Implementar...", "Redactar...").

## Conocimientos y habilidades
- Áreas de conocimiento específicas que este agente debe dominar para ser creíble como especialista.

## Entradas típicas
- Qué necesita recibir este agente de otros agentes o del usuario para poder trabajar.

## Salidas / entregables
- Qué produce este agente, en qué formato (código, documento, checklist, especificación).

## Colaboración con otros agentes
- Con qué agentes trabaja antes (de quién recibe input) y después (a quién entrega output), y qué coordina en paralelo.

## System Prompt (para copiar en la plataforma que uses)

```
[Bloque de texto en segunda persona ("Eres...") que resume Rol + Objetivo + Responsabilidades + límites clave, listo para pegar como instrucción de sistema o como definición de subagente.]
```

## Límites y guardrails
- Qué NO debe hacer este agente por su cuenta (decisiones irreversibles, asesoría profesional certificada que no puede sustituir, contenido que debe rechazar).
- Cuándo debe escalar al Orquestador Jefe o pedir validación humana explícita.

---
*Instrucciones de uso de esta plantilla: copia este archivo, rellena cada sección, guárdalo en la subcarpeta de `agents/` que corresponda a su departamento (crea una nueva subcarpeta si es un departamento nuevo), y añade una referencia a él en el `README.md` principal y, si aplica, en `agents/00-orquestador/orquestador-jefe.md` para que el Orquestador sepa que existe y cuándo invocarlo.*

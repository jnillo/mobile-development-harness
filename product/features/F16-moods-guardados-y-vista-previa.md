# F16 — Moods guardados y vista previa

> **APLAZADO a v2 por D-040; no forma parte de v1.** El mood de v1 es vibra + frase + música + apertura (F10) y no admite moods guardados ni versiones. Este documento se conserva solo como referencia de la especificación anterior (ver `product/backlog-v2.md`). Los criterios de aceptación de abajo **no se implementan en v1**. La vista previa antes de publicar (F17) ya está cubierta por F10 RF-09 y sigue vigente allí.

- **ID:** F16 (moods guardados) y F17 (vista previa antes de publicar)
- **Estado:** APLAZADO a v2 (D-040) · **Prioridad v1:** — (fuera de v1) · **Última actualización:** 2026-12-04

## 1. Objetivo
Permitir guardar moods propios para reutilizarlos con un toque (identificados por su título) y ver cómo quedará un mood antes de publicarlo.

## 2. Historias
- Como usuario, quiero guardar mis moods habituales ("Entrenando duro en el gym") y activarlos rápido.
- Como usuario, quiero previsualizar mi mood tal como lo ve otra persona antes de publicar.

## 3. Alcance
**Incluye:** guardar, listar, renombrar (el título), editar, duplicar, eliminar y activar moods; vista previa en el editor.
**No incluye:** compartir moods guardados, programar moods por horario, plantillas del sistema.

## 4. Decisiones (D-029)
- **Hasta 10 moods guardados** por usuario; cada uno se identifica por su **título** (D-015).
- **Un toque para activar**: activar un guardado lo publica de inmediato como mood activo (misma lógica que publicar o editar).
- Solo un mood activo a la vez (F10); el activo es una copia, el guardado se conserva.

## 5. Requisitos funcionales
### Moods guardados (F16)
- **RF-01:** Desde el editor, "Guardar como…" crea un mood guardado con el contenido actual; el título es obligatorio (heredado).
- **RF-02:** "Mis moods" lista los guardados (título, color, miniatura) y marca el activo.
- **RF-03:** Tocar uno ofrece **Activar** (publica ya), **Editar**, **Duplicar** y **Eliminar**.
- **RF-04:** Activar con una conexión Match activa: el mood propio es el adoptado; se pide confirmar que el match terminará antes de cambiar (F30).
- **RF-05:** Límite de 10; al intentar el 11.º se ofrece eliminar o reemplazar uno.
- **RF-06:** Los guardados conservan música e imágenes; si un enlace (vídeo/Spotify) deja de estar disponible, se avisa al activarlo.
- **RF-07:** Activar un guardado pasa por moderación (F43) igual que publicar; si un elemento fue rechazado antes, se indica.
- **RF-08:** Eliminar un guardado no afecta al mood activo si es una copia; eliminar el que está activo pide confirmación y lo despublica.
- **RF-09:** Se muestran ordenados por último uso; el título se puede editar sin crear un duplicado.

### Vista previa (F17)
- **RF-10:** El editor tiene **Previsualizar**, que muestra el mood con la tarjeta y el detalle como los vería otra persona (F22), con el mismo comportamiento que la previsualización real (todo menos el audio).
- **RF-11:** La vista previa muestra los avisos de legibilidad (F10 RF-10) y los elementos pendientes o rechazados.
- **RF-12:** La vista previa no publica nada ni toca la red salvo para cargar imágenes ya subidas.

## 6. Datos
`Mood.status` incluye `guardado`; `Mood.lastUsedAt`; el mood activo apunta a su origen (`sourceMoodId?`). Límite de 10 guardados por `Entity`.

## 7. Casos límite
Guardar con el mismo título que otro → se permite (se distingue por contenido); título duplicado muestra un aviso. Sin red → no se puede guardar (el borrador del editor sí se conserva en local, F10). Cuenta borrada → se eliminan los guardados.

## 8. Criterios de aceptación
- [ ] Dado un mood en edición, cuando lo guardo, entonces aparece en "Mis moods" con su título.
- [ ] Dados 10 moods guardados, cuando intento guardar otro, entonces se me ofrece eliminar uno.
- [ ] Dado un guardado, cuando toco Activar, entonces se publica y los conectados reciben el cambio en < 2 s.
- [ ] Dado un match activo, cuando activo otro mood, entonces se pide confirmación porque el match terminará.
- [ ] Dado un mood con vídeo no disponible, cuando lo activo, entonces se avisa y el resto se publica.
- [ ] Dada la vista previa, entonces veo mi mood como lo vería otro usuario y no se publica nada.
- [ ] Dado que elimino mi cuenta, entonces se eliminan todos mis moods guardados.

## 9. Dependencias
F10, F22, F30, F43. **Preguntas abiertas:** ❓ ordenación y carpetas (no en v1); ❓ si "Guardar" es automático al publicar (propuesta: no).

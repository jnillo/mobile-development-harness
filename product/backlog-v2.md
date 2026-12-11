# Backlog v2 — funcionalidades retiradas de v1 por D-040

> No se han borrado: la especificación completa de cada una está en el commit `e6eed63` (`product/features/F10`, `F14`, `F16`, `F20`, `F23`, `F30`, `contrato-tecnico.md`, `openapi.yaml`, `catalogo-textos.md`, `maquetas.md`). Para recuperarlas: `git show e6eed63:<ruta>`.

| Funcionalidad | Origen | Motivo de retirada | Condición para volver |
|---|---|---|---|
| Título y texto largo del mood (≤ 60 + ≤ 280) | F10 | Crear cuesta demasiado; la vibra + frase corta basta | Si la beta muestra que falta expresividad |
| Selector libre de color (principal + secundario) | F10/F11 | Sustituido por 12 vibras con color fijo | Con temas personalizados |
| Imágenes (≤ 4) y moderación de imágenes | F10/F13 | Coste de moderación y almacenamiento; no sirve al motivo central | v2 |
| Vídeo de YouTube (F14) y cuenta de YouTube (F07) | F14, D-032 | Aplazado ya por D-032; compite con música (D-031) | v2 |
| Versiones y moods guardados, vista previa de guardados | F16 | Un mood activo basta | v2 |
| Match espejo (adoptar el mood del otro) | F30, D-017/D-018 | Mucha complejidad (cadenas, restauración) sin aportar al concepto | v2 |
| Modo Invitado/Match, anónimo en conexión | F30, D-023 | Sin lista de quien sintoniza no hace falta | — |
| Lista de quién sintoniza y expulsar con veto de 24 h | F30/F35 antiguo, D-033, D-036 | Recompensa y presión innecesarias; sustituido por contador agregado | Si surge acoso |
| Radio configurable | F23 | Complejidad de celdas sin valor claro en beta | v2 |
| Moods similares por color/título (ΔE2000 + Jaccard) | F24 | Sustituido por compatibilidad por vibra y familia | Con más datos |
| Conocer a distancia (ampliar radio a ciudad/mundo) | D-040 | Otro modelo de datos y privacidad; sin masa crítica | Tras la beta |
| Compatibilidad por gusto musical | D-040 | Spotify no permite leer playlists ajenas (D-035); revisión legal | Cuando Spotify lo permita |
| Chat propio | F54 | La app presenta y se retira | Solo si hay demanda |
- **Vídeos cortos propios en el mood (tipo stories)** — ajuste de D-040 (2026-12-08): se aplazan por coste de almacenamiento; en v1 el vídeo es un enlace embebido.
- **Fotos en el mood** — ajuste de D-040 (2026-12-08): se aplazan por coste de almacenamiento junto con los vídeos propios.
- **Estadística del mood al terminar** — ajuste de D-040 (2026-12-08): al cerrar o caducar un mood se guarda una estadística suya.
- **Moderación de textos y enlaces del mood** — 2026-12-11: fuera de v1; se implementa más adelante. Mientras, solo reportar y bloquear (riesgo R2).

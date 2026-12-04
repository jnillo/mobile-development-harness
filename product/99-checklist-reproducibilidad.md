# 99 — Checklist de reproducibilidad

- **Estado:** v0.2 · **Última actualización:** 2026-12-04 (añadida la Ronda 3 tras **D-040**)
- **Objetivo:** que un agente (o persona) sin contexto previo pueda generar la app **Mood** desde cero leyendo solo `product/`. Este documento indica el orden de lectura, qué está cerrado y qué falta.

## 1. Orden de lectura para generar la app
1. `00-vision.md` — qué es, para quién, alcance, éxito.
2. `02-decisiones.md` — D-001…D-033 (manda sobre cualquier otro texto en caso de conflicto).
3. `01-riesgos-y-preguntas-abiertas.md` — límites conocidos (R10 Spotify).
4. `03-features-candidatas.md` — catálogo F01–F66 con prioridad.
5. `transversal/stack-y-arquitectura.md` → `modelo-de-datos.md` → `privacidad-permisos.md` → `diseno-ux.md`.
6. `transversal/contrato-tecnico.md` (rutas, WebSocket, celdas, valores y errores), después el PRD de cada feature (tabla siguiente), en este orden: F60 → F01 → F40 → F10 → F20 → F30 → F15 → Should.

## 2. Cobertura de features
| Features | PRD | Estado |
|---|---|---|
| F01–F05 | `features/F01-cuenta-perfil-onboarding.md` | Escrito |
| F10–F13 | `features/F10-editor-de-mood.md` | Escrito |
| F15 | `features/F15-musica-spotify.md` | Escrito; spike resuelto (D-035) |
| F20–F22 | `features/F20-descubrimiento.md` | Escrito |
| F30–F34 | `features/F30-conexion-en-directo.md` | Escrito |
| F40–F44 | `features/F40-privacidad-y-seguridad.md` | Escrito |
| F60, F62 | `features/F60-backend-y-beta.md` | Escrito |
| F07, F14 | `features/F14-video-youtube.md` | Escrito (Should) |
| F16, F17 | `features/F16-moods-guardados-y-vista-previa.md` | Escrito (Should) |
| F23, F24, F35 | `features/F23-descubrimiento-ampliado.md` | Escrito (Should) |
| F51, F61, F63, F64, F66 | `features/F51-plataforma-notificaciones-idiomas-accesibilidad.md` | Escrito (Should) |
| F25, F50, F52, F55, F65 | — | Could: sin PRD (fuera de v1) |
| F26, F27, F53, F54 | — | Won't v1 |

## 3. Comprobaciones de completitud
- [x] Cada Must (25) y Should (12) tiene PRD con requisitos, flujos, datos y criterios de aceptación.
- [x] Modelo de datos, arquitectura, UX y privacidad consolidados.
- [x] Decisiones numeradas con motivo y alternativas descartadas.
- [x] Spike de Spotify, parte documental (D-020). [x] Parte con iPhone físico (D-035; pendientes A3, C3 y segundo plano en §3b).
- [ ] Verificación de YouTube: términos, cuotas, OAuth (F07).
- [x] Límite de Spotify confirmado: 5 usuarios (D-020). [x] Beta de 5 usuarios (D-030). [ ] Plan de proveedor de música para más de 5 usuarios.
- [x] Análisis de condiciones de Spotify (D-031, `transversal/revision-legal-spotify.md`). [ ] Confirmación escrita de Spotify (5 preguntas) y revisión por abogado; [x] términos de YouTube (D-032, `transversal/revision-youtube.md`); [ ] política de privacidad.
- [x] Maquetas de baja fidelidad de las pantallas centrales (`transversal/maquetas.md`, D-038).
- [ ] Nombre comercial, logotipo y textos legales.
- [x] Prueba de reproducibilidad, ronda 1 (2026-12-03): dos agentes sin contexto (backend e iOS) encontraron 66 y 16+22 puntos; corregidos en D-033. [ ] **Ronda 2** tras maquetas y OpenAPI (sección 5).

## 4. Decisiones pendientes que bloquean o condicionan la generación
| Tema | Dónde | Efecto |
|---|---|---|
| Mecanismo de reproducción Spotify | F15 §11, D-020 | Define F32 y la sincronización de música |
| PaaS concreto, Redis vs `LISTEN/NOTIFY`, almacenamiento | stack §9 | Infraestructura |
| Algoritmo de celdas (rejilla vs H3) y tamaño | F20 §15, stack §4 | Presencia y consultas |
| Proveedor de moderación automática | F40 §14, F60 §14 | F43 |
| Hide My Email vs allowlist | F60 §14 | Registro en beta |
| Fecha de nacimiento completa vs `isAdult` | F40 §14 | Modelo de datos |
| Pesos de similitud, horario silencioso, informes de fallos | F23, F51 | Should |

Los valores por defecto están fijados en `transversal/contrato-tecnico.md` (D-033); un agente generador **no debe inventar valores**: si falta alguno, lo anota como decisión nueva. El spike de Spotify requiere dispositivo físico.

## 5. Prueba de reproducibilidad (a ejecutar)
1. Lanzar un agente nuevo sin historial con solo la carpeta `product/` y la orden "genera el modelo de datos, la API y las pantallas de la v1".
2. Pedirle que liste, antes de escribir código, **todas las ambigüedades** que encuentre.
3. Cada ambigüedad se resuelve en el documento correspondiente (no en el chat) y se registra en `02-decisiones.md`.
4. Repetir hasta que el agente no encuentre ambigüedades bloqueantes.
5. Generar la app dos veces y comparar el comportamiento frente a los criterios de aceptación de los PRD.

## 6. Inconsistencias conocidas
**Resueltas el 2026-12-03:**
- ✅ Match en modo fantasma: recogido en F30 RF-30 y alineado con F40 RF-05.
- ✅ Preguntas abiertas de `01-riesgos-y-preguntas-abiertas.md` depuradas.
- ✅ "Estilo" en F10 y F15: solo aparece para indicar que no existe en v1 (D-015); no hay contradicción.
- ✅ "5 usuarios" en R10 y F15: describe el límite de Spotify, no el de la beta; ahora remiten a D-030 (beta de 5, tope verificado).

**Entregados tras la ronda 1:** `backend/openapi.yaml` (50 operaciones, 75 esquemas, 26 `x-todo`) y `transversal/catalogo-textos.md` (468 claves es/en). **Pendientes:** maquetas de baja fidelidad, diseño de tarjeta/mapa/lista del dueño, configuración definitiva del proyecto (URLs, client IDs), resolver los `x-todo` del OpenAPI y las 12 contradicciones listadas al final del catálogo. D-020 reservada para el spike de Spotify.

## 7. Mantenimiento
Cada cambio de alcance o regla debe: (1) registrarse en `02-decisiones.md`, (2) actualizarse en el PRD afectado y en `modelo-de-datos.md` si toca datos, (3) reflejarse en este checklist si cambia la cobertura.

## Ronda 2 (2026-12-04): resultado y pendientes
Dos agentes sin contexto (backend e iOS) reportaron ~80 puntos; los bloqueantes se cerraron en D-039. **Precedencia ampliada:** `02-decisiones.md` > `contrato-tecnico.md` y `openapi.yaml` > `diseno-ux.md` > `maquetas.md` > `catalogo-textos.md`, `privacidad-permisos.md` > PRD > `modelo-de-datos.md` y `stack-y-arquitectura.md` (orientativos).

**Pendientes priorizados (siguiente ronda):** *(parte obsoleta tras D-040: ver «Ronda 3», apartado (a))*
1. Backend: esquema SQL normativo (tablas faltantes y enums en inglés); efectos de cada sanción de moderación (ocultar, suspender, banear, avisar) y endpoints de levantar sanciones; proveedor de moderación y reglas de imágenes dudosas; precedencia de validaciones al conectar y veto de 24 h; trabajos programados con bloqueo entre instancias; límites y tolerancias.
2. Cuentas: sesiones y refresco (familia, 6.ª sesión), correo transaccional y variables de entorno completas, borrado con reautenticación en servidor, aceptación de términos, ajustes (PATCH parcial).
3. Contenido: validación de texto (enlaces, grafemas, Unicode), subida y proceso de imágenes, YouTube (motivos, caché, IFrame), metadatos de música.
4. Cliente: ciclo del WebSocket (reconexión, segundo plano), push (registro, carga útil, toque), enlaces profundos e invitación, onboarding con progreso, colores y contraste, pantallas sin maqueta (bienvenida, ajustes, mis moods, reportar), accesibilidad por pantalla, entornos de compilación.
5. Pequeños: control Similares duplicado, reportes por usuario o mood, presencia al cerrar sesión, `canConnect` con motivos.

## Ronda 3 — tras D-040
Nuevo concepto (compañía y compatibilidad por niveles, D-040): `00-vision.md`, F10, F30, F35, `diseno-ux.md`, `maquetas.md` y `catalogo-textos.md` ya están alineados; `contrato-tecnico.md`, `openapi.yaml`, F01, F20, F23, F40, F51, F60, `modelo-de-datos.md` y `privacidad-permisos.md` **aún no** (ver (b)). Precedencia sin cambios (ronda 2).

### (a) Puntos de la ronda 2 obsoletos o vigentes
**Obsoletos (retirados por D-040, no hay que resolverlos):** subida y proceso de imágenes y su moderación; YouTube (motivos, caché, IFrame, cuota, F07/F14); metadatos de vídeo; Match espejo y sus cadenas; lista de conectados, marcas Invitado/Match, anónimo y orden del dueño; expulsar y veto de 24 h (`connection_unavailable`); radio configurable; "Similares" y similitud ΔE2000+Jaccard; moods guardados y vista previa de guardados (F16); título y texto largo y su validación; `error.music_video_exclusive`; paginación de la lista del dueño; control "Similares" duplicado; pantalla "Mis moods". También "Hide My Email vs allowlist" y pesos de similitud dejan de bloquear.
**Siguen vigentes:** esquema SQL normativo (con tablas nuevas, ver (b)); efectos de las sanciones de moderación y levantarlas (la moderación ahora solo cubre la **frase**, el nombre y los reportes); trabajos programados con bloqueo entre instancias; límites y tolerancias; sesiones y refresco, correo transaccional, borrado con reautenticación, aceptación de términos, ajustes (PATCH parcial); validación de texto (enlaces, grafemas) solo para la frase; ciclo del WebSocket (reconexión, 15 min, segundo plano); push (registro, carga útil, toque); enlaces profundos e invitación; onboarding con progreso; accesibilidad por pantalla; entornos de compilación; metadatos de música; presencia al cerrar sesión; reportes por usuario.
**Reformulados:** "`canConnect` con motivos" pasa a `canTune` y `canExpressInterest` con motivos; "colores y contraste" pasa a la tabla fija de 12 vibras (F10 §4.1); "precedencia de errores de conexión" pasa a la de F30/F35.

### (b) Puntos nuevos a verificar en una futura ronda
1. **Compatibilidad:** definición exacta (`same` = misma vibra, `similar` = misma familia), cálculo en servidor, qué ve cada parte, y que la afinidad musical **no** interviene (D-035); contrato y OpenAPI sin las rutas de F35 §9.
2. **Doble ciego:** respuesta idéntica (`pending`) exista o no interés recíproco; sin indicios temporales ni de errores (`404` en bloqueos); condición de carrera si los dos envían a la vez; mitigación del sondeo (10 intereses/24 h, 7 días de espera).
3. **Compañía (nivel 0):** qué cuenta ("misma vibra o familia"), si incluye fantasma, umbral mínimo para no revelar a una persona concreta, y frecuencia de actualización.
4. **Contactos cifrados:** cifrado a nivel de campo, clave y rotación, quién puede leer, borrado con la cuenta, registros sin valores, etiqueta de privacidad de Apple.
5. **Trabajos de caducidad:** intereses (24 h) y coincidencias (48 h) cada ≤ 5 min, idempotencia, retirada al pasar a `company`, fantasma, bloqueo o despublicar.
6. **Seguridad de encuentros:** `near`/`far` sin ubicación ni celda; revelado simultáneo y atómico; "Esto no va bien", bloqueo que deshace la coincidencia; reincidencia que excluye del flujo; edad 18+; revisión legal y política de Apple (calificación por edad).
7. **Sintonizar:** contador agregado sin lista, fantasma que cuenta, una sola sintonía, `endReason` sin `expelled`.
8. **Textos nuevos:** claves de `catalogo-textos.md` §15–§18 (marcadas "propuesto"), `interest.expired*`, nombres de las 4 familias, cadencia de los dos pushes, y que ningún texto sugiera rechazo.
9. **Mapas y UX:** rejilla de vibras con VoiceOver, color + icono, contraste de las 12 vibras, ubicación de intereses y coincidencias en "Mi mood".
10. **Documentos por alinear:** F01 (contactos, 18+), F20 (compañía, detalle), F23 (radio fijo), F40 (seguridad de encuentros, RF-05), F51 (pushes de coincidencia), F60 (trabajos), `modelo-de-datos.md`, `privacidad-permisos.md` (cámara solo para avatar).

### (c) Lista priorizada
1. **Bloqueantes:** contrato y OpenAPI de F35 §9 (rutas, errores, WebSocket `match.*`); modelo de datos de `Interest`, `Match`, `MatchChoice`, `Contact`; elegibilidad y doble ciego sin filtraciones; cifrado de contactos.
2. **Seguridad y legal:** consejos de seguridad, reportar/bloquear desde la coincidencia, 18+, política de Apple, revisión legal.
3. **Backend:** trabajos de caducidad, límites, compañía agregada, sintonizar sin lista.
4. **Cliente:** editor de vibras, resumen de compañía, flujo de interés y coincidencia, Mis contactos, pushes.
5. **Textos y accesibilidad:** confirmar claves "propuesto" y VoiceOver de la rejilla y el revelado.
6. **Alineación de PRD restantes** (punto 10 de (b)) y actualizar las cifras de las secciones 3 y 6 de este checklist.

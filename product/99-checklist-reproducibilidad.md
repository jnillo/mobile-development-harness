# 99 — Checklist de reproducibilidad

- **Estado:** v0.4 · **Última actualización:** 2026-12-04 (D-042) (reescrito §1–§6; resultado de la Ronda 3, **D-041**, y de la Ronda 4, **D-042**)
- **Objetivo:** que un agente (o persona) sin contexto previo pueda generar la app **Mood** desde cero leyendo solo `product/`. Este documento indica el orden de lectura, qué está cerrado y qué falta.

## 1. Orden de lectura para generar la app
1. `00-vision.md` — qué es, para quién, alcance, éxito (concepto D-040: compañía y compatibilidad por niveles).
2. `02-decisiones.md` — D-001…D-042 (manda sobre cualquier otro texto; **D-040, D-041 y D-042 son las más recientes y prevalecen; D-042 corrige a D-041 donde difieren**).
3. `01-riesgos-y-preguntas-abiertas.md` — límites conocidos (R10 Spotify, R11–R17 encuentros, sondeo, rastreo, acoso y oráculo de ubicación).
4. `03-features-candidatas.md` — catálogo con prioridad y estado.
5. `transversal/stack-y-arquitectura.md` → `modelo-de-datos.md` → `privacidad-permisos.md` → `diseno-ux.md` → `maquetas.md` → `catalogo-textos.md`.
6. `transversal/contrato-tecnico.md` y `backend/openapi.yaml` (rutas, WebSocket, celdas, valores y errores), después el PRD de cada feature en este orden: F60 → F01 → F40 → F10 → F20 → F30 → F35 → F15 → F51.
7. Referencias: `transversal/spike-spotify.md` y `revision-legal-spotify.md` (Spotify). `F14`, `F16`, `F23` y `revision-youtube.md` son **históricos** (aplazados o retirados, D-040): no se implementan.

**Precedencia:** `02-decisiones.md` > `contrato-tecnico.md` y `openapi.yaml` > `diseno-ux.md` > `maquetas.md` > `catalogo-textos.md`, `privacidad-permisos.md` > PRD > `modelo-de-datos.md` y `stack-y-arquitectura.md` (orientativos).

## 2. Cobertura de features
| Features | PRD | Estado |
|---|---|---|
| F01–F05, F37 (contactos del perfil) | `features/F01-cuenta-perfil-onboarding.md` | Escrito (Must) |
| F10, F17 | `features/F10-editor-de-mood.md` | Escrito (Must; F17 Should, integrada en RF-09) |
| F15 | `features/F15-musica-spotify.md` | Escrito (Must); spike resuelto (D-035), pruebas A3/C3 pendientes |
| F20–F22 (incluye compañía) | `features/F20-descubrimiento.md` | Escrito (Must) |
| F30–F34 | `features/F30-conexion-en-directo.md` | Escrito (Must); incluye "Cortar sintonías" (D-041 §4) |
| F35, F36, F37, F38 | `features/F35-coincidencia-y-encuentro.md` | Escrito (Must); F37 también en F01 |
| F40–F44 | `features/F40-privacidad-y-seguridad.md` | Escrito (Must) |
| F60, F62 | `features/F60-backend-y-beta.md` | Escrito (Must) |
| F51, F61, F63, F64, F66 | `features/F51-plataforma-notificaciones-idiomas-accesibilidad.md` | Escrito (Should) |
| F07, F14 | `features/F14-video-youtube.md` | **Aplazado a v2** (D-040); PRD solo histórico |
| F16 | `features/F16-moods-guardados-y-vista-previa.md` | **Aplazado a v2** (D-040); PRD solo histórico |
| F23, F24, F35 antiguo | `features/F23-descubrimiento-ampliado.md` | **Retirado** (D-040); PRD solo histórico |
| F50, F65 | — | Could: sin PRD (fuera de v1) |
| F26, F27, F53, F54 | — | Won't v1 |

**Recuentos (según `03-features-candidatas.md`):** Must **26** (F01–F05, F10, F15, F20–F22, F30–F34, F35–F38, F40–F44, F60, F62), Should **6** (F17, F51, F61, F63, F64, F66), Could 2 (F50, F65), Won't 4 (F26, F27, F53, F54).

## 3. Comprobaciones de completitud
- [x] Cada Must (26) y Should (6) tiene PRD con requisitos, flujos, datos y criterios de aceptación.
- [x] Modelo de datos, arquitectura, UX y privacidad consolidados (a re-alinear tras D-041, ver "Ronda 3 — resultado").
- [x] Decisiones numeradas con motivo y alternativas descartadas (D-001…D-041).
- [x] Spike de Spotify: parte documental (D-020) y parte con iPhone (D-035). [ ] Pendientes en dispositivo: **A3** (pantalla bloqueada), **C3** (cuenta Free), segundo plano y latencia de cambio de pista.
- [x] Límite de Spotify confirmado: 5 usuarios (D-020). [x] Beta de 5 usuarios (D-030). [ ] Plan de proveedor de música para más de 5 usuarios.
- [x] Análisis de condiciones de Spotify (D-031, `transversal/revision-legal-spotify.md`). [ ] Confirmación escrita de Spotify (5 preguntas) y revisión por abogado. [ ] Política de privacidad y términos.
- [x] Términos de YouTube analizados (D-032); **sin efecto en v1** (aplazado por D-040).
- [x] Maquetas de baja fidelidad (`transversal/maquetas.md`, **13** maquetas numeradas, ver §8; cubren mapa, lista, detalle, mood conectado, Mi mood, editor, coincidencia, contactos, onboarding, ajustes, reportar, cortar sintonías y fantasma). [ ] Alta fidelidad y revisión de accesibilidad por pantalla.
- [ ] Nombre comercial, logotipo y textos legales.
- [ ] Revisión legal y de la política de Apple para encuentros entre desconocidos (R12); calificación por edad; etiqueta de privacidad.
- [x] Reproducibilidad: ronda 1 (66 y 16+22 puntos, D-033); ronda 2 (~80 puntos, D-039); ronda 3 (12 + 10 + 7, D-041). [x] Ronda 4 (D-042; ver "Ronda 4 — resultado"). [ ] **Ronda 5** o empezar a construir (lista priorizada en "Ronda 4 — resultado").

## 4. Decisiones pendientes que bloquean o condicionan la generación
**Ya resueltas (no listar como abiertas):** mecanismo de reproducción Spotify (App Remote + Web API ligera, D-035); celdas H3 res. 10 (D-039); fecha de nacimiento y 18+ (D-040, F01); proveedor de autenticación propio (D-024/D-025); Hide My Email vs allowlist y pesos de similitud (obsoletos por D-040); reincidencia, límite de 3 coincidencias y bloqueo por modo (D-040/D-041).

**Siguen abiertas:**
| Tema | Dónde | Efecto |
|---|---|---|
| PaaS concreto, Redis vs `LISTEN/NOTIFY`, almacenamiento | stack §9 | Infraestructura |
| Proveedor de moderación automática de la frase | F40 §14, F60 §14 | F43 |
| URLs base (API, WS, enlaces profundos) y client IDs (Spotify, Apple, Google) | contrato, openapi (único `x-todo`) | Configuración del proyecto |
| Rotación de `CONTACTS_ENCRYPTION_KEY` | F35 §6, F60 | Seguridad de contactos |
| Revisión legal y política de Apple; calificación por edad (R12) | F40 RF-38, F35 §7 | Lanzamiento público |
| Plan de música para más de 5 usuarios; confirmación escrita de Spotify | spike, R10 | Tras la beta |
| Nombre, logotipo, iconos, tipografía; textos legales | maquetas §10 | Marca y tiendas |
| Medidas antirrastreo y antievasión antes del lanzamiento público (R15) | D-041 §9 | Seguridad pública |
| Exportación de datos (RGPD); responsable del tratamiento | privacidad §6 | Cumplimiento |
| Nombres visibles de las familias y traducciones (por defecto: Calma, Energía, Alegría, Introspección) | F10 §4.1 | Textos |

Los valores por defecto están fijados en `transversal/contrato-tecnico.md`; un agente generador **no debe inventar valores**: si falta alguno, lo anota como decisión nueva. La parte pendiente del spike de Spotify requiere dispositivo físico.

## 5. Prueba de reproducibilidad (a ejecutar)
1. Lanzar un agente nuevo sin historial con solo la carpeta `product/` y la orden "genera el modelo de datos, la API y las pantallas de la v1".
2. Pedirle que liste, antes de escribir código, **todas las ambigüedades** que encuentre.
3. Cada ambigüedad se resuelve en el documento correspondiente (no en el chat) y se registra en `02-decisiones.md`.
4. Repetir hasta que el agente no encuentre ambigüedades bloqueantes.
5. Generar la app dos veces y comparar el comportamiento frente a los criterios de aceptación de los PRD.
Rondas hechas: 1 (2026-12-03), 2, 3 y 4 (2026-12-04). Siguiente: ronda 5 con agentes nuevos tras cerrar la lista priorizada de "Ronda 4 — resultado", o empezar a construir con los pendientes anotados.

## 6. Inconsistencias conocidas
**Resueltas:**
- ✅ Contradicciones del catálogo de textos (D-037) y las de D-041 §12 (H3 res. 10 manda sobre "~120 m"; `uri`/`kind` de OpenAPI; un contacto por tipo; `ghost_cannot_match`; sin `interest.expired*`; `companionship {same, similar}`).
- ✅ `backend/openapi.yaml`: **56 operaciones, 46 rutas, 94 esquemas** (recuento del 2026-12-04 con el script de §8, tras D-042); los 26 `x-todo` se resolvieron. **El único `x-todo` que queda es el de las URLs reales** (servidor y client IDs).
- ✅ `transversal/catalogo-textos.md`: **536 claves únicas** es/en (el script de §8 cuenta 549 filas porque incluye filas repetidas en tablas de referencia; el encabezado del catálogo anuncia 536).
- ✅ Obsoleto y retirado: la referencia a "F30 RF-30" (match en fantasma de la versión anterior); el concepto actual es "fantasma incompatible con `open`" (D-040).

- ✅ F01 RF-12 (cambio de correo) ya alineado con D-041 §10; `modelo-de-datos.md` y `stack-y-arquitectura.md` alineados con D-041/D-042 (verificar en la ronda 5; son orientativos).
- ✅ Retirada la cifra "11 maquetas faltantes" (la ronda 3 contaba 8 maquetas): hay 13; solo falta la maqueta de Bienvenida/login (`maquetas.md` §15).

**Vigentes (a verificar tras las ediciones en curso de D-042):**
- ⚠ Textos "propuesto" del catálogo (§15–§18) por confirmar.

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

## Ronda 3 — tras D-040 (puntos obsoletos y vigentes)
Nuevo concepto (compañía y compatibilidad por niveles, D-040). Todos los documentos listados en D-040 se reescribieron; los puntos (b) y (c) de abajo son el estado **original** de la ronda y se conservan solo en lo que sigue vigente (marcado). El resultado de la ronda y lo que cerró D-041 están en "Ronda 3 — resultado (2026-12-04)". Precedencia sin cambios (ronda 2).

### (a) Puntos de la ronda 2 obsoletos o vigentes
**Obsoletos (retirados por D-040, no hay que resolverlos):** subida y proceso de imágenes y su moderación; YouTube (motivos, caché, IFrame, cuota, F07/F14); metadatos de vídeo; Match espejo y sus cadenas; lista de conectados, marcas Invitado/Match, anónimo y orden del dueño; expulsar y veto de 24 h (`connection_unavailable`); radio configurable; "Similares" y similitud ΔE2000+Jaccard; moods guardados y vista previa de guardados (F16); título y texto largo y su validación; `error.music_video_exclusive`; paginación de la lista del dueño; control "Similares" duplicado; pantalla "Mis moods". También "Hide My Email vs allowlist" y pesos de similitud dejan de bloquear.
**Siguen vigentes:** esquema SQL normativo (con tablas nuevas, ver (b)); efectos de las sanciones de moderación y levantarlas (la moderación ahora solo cubre la **frase**, el nombre y los reportes); trabajos programados con bloqueo entre instancias; límites y tolerancias; sesiones y refresco, correo transaccional, borrado con reautenticación, aceptación de términos, ajustes (PATCH parcial); validación de texto (enlaces, grafemas) solo para la frase; ciclo del WebSocket (reconexión, 15 min, segundo plano); push (registro, carga útil, toque); enlaces profundos e invitación; onboarding con progreso; accesibilidad por pantalla; entornos de compilación; metadatos de música; presencia al cerrar sesión; reportes por usuario.
**Reformulados:** "`canConnect` con motivos" pasa a `canTune` y `canExpressInterest` con motivos; "colores y contraste" pasa a la tabla fija de 12 vibras (F10 §4.1); "precedencia de errores de conexión" pasa a la de F30/F35.

### (b) Puntos nuevos a verificar (estado: 1–9 cubiertos por la ronda 3 y D-041; 10 resuelto salvo lo indicado en §6)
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

### (c) Lista priorizada original (superada por la lista de "Ronda 3 — resultado")
1. **Bloqueantes:** contrato y OpenAPI de F35 §9 (rutas, errores, WebSocket `match.*`); modelo de datos de `Interest`, `Match`, `MatchChoice`, `Contact`; elegibilidad y doble ciego sin filtraciones; cifrado de contactos.
2. **Seguridad y legal:** consejos de seguridad, reportar/bloquear desde la coincidencia, 18+, política de Apple, revisión legal.
3. **Backend:** trabajos de caducidad, límites, compañía agregada, sintonizar sin lista.
4. **Cliente:** editor de vibras, resumen de compañía, flujo de interés y coincidencia, Mis contactos, pushes.
5. **Textos y accesibilidad:** confirmar claves "propuesto" y VoiceOver de la rejilla y el revelado.
6. **Alineación de PRD restantes** (punto 10 de (b)) y actualizar las cifras de las secciones 3 y 6 de este checklist.

## Ronda 3 — resultado (2026-12-04)
Tres auditores independientes (backend, iOS y producto/seguridad) leyeron `product/` tras la reescritura de D-040.

**Qué se encontró:** backend **12 bloqueantes**; iOS **10**; producto/seguridad **7 riesgos críticos** (rastreo, evasión de sanciones, sondeo, acoso por sintonía, retenciones, reincidencia, moderación).

**Qué se cerró en D-041:** (1) doble ciego estricto (`POST /interests` siempre `pending`, coincidencia creada por trabajo con retraso de 1–10 min y revalidación de F35 §4); (2) `agreed` pasa a `ended` a los 7 días, `proximity` solo 2 h, contactos revelados irreversibles; (3) `listenersCount` solo para el dueño; (4) "Cortar sintonías", sintonía que termina a las 2 h fuera de radio, sin sintonías nuevas con fantasma (**`company` no las impide**; corregido en D-041 y D-042 §12); (5) reincidencia (decisión de moderación ≠ `keep`, exclusión de 30 días, `f35ExcludedUntil`); (6) moderación (reporte único, `hiddenByReports`, `warn`/`suspend`/`remove_content`); (7) retenciones (intereses 8 días, `ended` 7 días, par con cooldown y retención de 30 días); (8) fantasma invisible al instante; (9) rastreo y evasión aceptados en beta, medidas obligatorias antes del lanzamiento público (R15); (10) cliente y API (sin cambio de correo, `pending_registrations`, `Music.uri`, push y deep link, reconexión WS, colores por vibra); (11) criterios de la beta y staging con caducidades aceleradas; (12) contradicciones resueltas.

**Qué queda pendiente:** medidas de R15 antes del lanzamiento público; pruebas en dispositivo de Spotify (A3, C3, segundo plano, latencia); vectores de prueba H3; URLs base y client IDs; maquetas (resuelto después: 13, ver §8); revisión legal y de Apple (R12); rotación de la clave de contactos; propagar D-041 a documentos orientativos (`modelo-de-datos.md`, `stack-y-arquitectura.md`) y a F01 RF-12.

**Lista priorizada para la ronda 4:**
1. **Reincidencia y moderación:** esquema SQL de `ModerationDecision`, sanciones y su levantamiento, trabajo que repone cuentas suspendidas.
2. **Retenciones:** tabla única de retenciones y trabajos de purga (intereses 8 días, `ended` 7 días, par 30 días) alineada en modelo de datos, privacidad y trabajos de F60.
3. **Id opaco:** definir el id de sesión por observador en `/nearby` y su efecto en bloqueos, reportes y WS (R15, antes del lanzamiento público).
4. **Evasión de sanciones:** hash de identificador con cooldown, App Attest, señal de edad de Apple.
5. **Spotify en dispositivo:** A3 (pantalla bloqueada), C3 (cuenta Free), segundo plano, latencia de cambio de pista.
6. **Vectores de prueba H3** (res. 10): celdas, anillos y `center` de ejemplo para backend e iOS.
7. **URLs base y client IDs** (único `x-todo` de OpenAPI).
8. ~~11 maquetas faltantes~~ (resuelto: 13 maquetas, §8) y accesibilidad por pantalla.

## Ronda 4 — resultado (2026-12-04)
Tres auditores independientes (backend, iOS, producto/seguridad) leyeron `product/` tras D-041.

**Qué se encontró:** backend **10 bloqueantes + 12 contradicciones**; iOS **7 bloqueantes + 12 contradicciones**; producto/seguridad **9 riesgos críticos** (oráculos por códigos de error y `nearby_seen`, localización por `proximity`, acoso tras cortar sintonías, evasión por borrado de cuenta, reportes maliciosos, retención de coincidencias para reportar, contacto `other` sin moderar, caducidades imposibles de probar, criterios de beta ambiguos).

**Qué se cerró en D-042:** (1) veto oculto de 30 días tras "Cortar sintonías"; (2) límite de 3 de la otra persona: el interés espera hueco; (3) `proximity` instantánea, sin recalcular (R17); (4) sin fugas del motivo de fin y `mood.counter` ≤ 1/min; (5) orden de errores uniforme con `nearby_seen` y sin `expiresAt` ni `target_not_open`/`not_compatible` al cliente; (6) reportes con relación y antigüedad ≥ 24 h, solo `remove_content`/`suspend`/`ban` cuentan, `hiddenByReports` provisional; (7) coincidencias retenidas 30 días y contacto revelado cifrado en `MatchChoice`; (8) contacto `other` moderado; (9) medidas de evasión (hash 30–90 días, 18+ con señal de Apple) añadidas a R15; (10) beta con `TIME_SCALE`, simulados que bloquean/activan fantasma solo en staging, guion de pruebas con 2 dispositivos; (11) `GET /config`, scope `user-read-private`, `contextUri ?? uri`, URLs de contacto, orden de onboarding y demás ajustes de cliente; (12) contradicciones (`interest_not_allowed`, push `match_created|match_agreed`, `out_of_range`, `Interest.status` = `pending`, H3 res. 10 ~66 m, `Entity`/`ProviderAccount` retirados, `uri` solo playlist o pista).

**Qué queda pendiente:** URLs reales (servidor, `termsUrl`, `privacyUrl`) y client IDs (Spotify, Apple, Google); vectores de prueba H3; pruebas de Spotify en dispositivo (**A3** pantalla bloqueada, **C3** cuenta Free, segundo plano, latencia); antes del lanzamiento público (R15): id opaco en `/nearby`, hash de evasión 30–90 días, App Attest, señal de edad de Apple; revisión legal y de Apple (R12); rotación de `CONTACTS_ENCRYPTION_KEY`; proveedor de moderación; exportación de datos y responsable del tratamiento; nombre y marca.

**Lista priorizada para la ronda 5 o para empezar a construir:**
1. **Recontar cifras** (§8) y comprobar que OpenAPI, contrato, catálogo y maquetas reflejan D-042 (orden de errores, `GET /config`, `proximity` instantánea, `ListenerVeto`).
2. **URLs reales y client IDs** (único `x-todo` de OpenAPI).
3. **Vectores de prueba H3** (res. 10) para backend e iOS.
4. **Spotify en dispositivo:** A3, C3, segundo plano, latencia, con el scope `user-read-private`.
5. **Esquema SQL normativo** con `ListenerVeto`, `nearby_seen`, `pending_registrations`, instantánea cifrada de contacto y purgas de 30 días.
6. **Guion de pruebas de la beta** con `TIME_SCALE` y 2 dispositivos reales (bloqueo, fantasma, 18+).
7. **Antes del lanzamiento público:** R15 completo y R12 (revisión legal, Apple).
8. Textos "propuesto" por confirmar y accesibilidad por pantalla.

## 8. Recuento de cifras (script)
Las cifras de OpenAPI, catálogo y maquetas cambian con cada edición: **no copiarlas a mano**. Desde la raíz del repo, ejecutar `sh <ruta-del-script>` con este contenido y reescribir §6 y §3 con la salida:
```sh
python3 - <<'PY'
import re
sec=None;paths=ops=schemas=0;inc=False
for l in open('backend/openapi.yaml').read().split('\n'):
    m=re.match(r'^(\w[\w-]*):',l)
    if m: sec=m.group(1)
    if sec=='paths':
        paths+=bool(re.match(r'^  /',l)); ops+=bool(re.match(r'^    (get|post|put|patch|delete):',l))
    if re.match(r'^  schemas:',l): inc=True; continue
    if inc and re.match(r'^  \S',l): inc=False
    if inc and re.match(r'^    [A-Za-z]\w*:\s*$',l): schemas+=1
print('OpenAPI operaciones',ops,'rutas',paths,'esquemas',schemas)
PY
awk '/^## 19\./{exit} /^\| [a-z][a-z0-9_.]+ \|/{n++} END{print "claves",n+0}' product/transversal/catalogo-textos.md
grep -E '^## [0-9]+\. ' product/transversal/maquetas.md | grep -vE 'Reglas comunes|Flujo resumido|Pendiente' | wc -l
```
**Último recuento (2026-12-04, tras D-042):** 56 operaciones · 46 rutas · 94 esquemas · 536 claves únicas (549 filas según el script, sin §19) · 19 maquetas. El conteo de claves cuenta filas `| clave |` hasta la sección 19; si el catálogo anuncia otra cifra en su encabezado, manda este recuento.

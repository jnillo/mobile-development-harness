# Contrato técnico v1 (API, tiempo real, celdas, sesión y límites)

- **Estado:** Borrador v0.2 · **Última actualización:** 2026-12-04 · **Decisiones:** D-033, D-039 y **D-040** (nuevo concepto: compañía y compatibilidad por niveles)
- **Para qué:** fija los valores y contratos que los PRD dejaban abiertos, para que dos implementaciones sean iguales. Los valores marcados **(por defecto)** son propuestas mías y se pueden cambiar registrando una decisión; los demás vienen de decisiones del usuario.
- **Precedencia:** `02-decisiones.md` manda; después este documento; después los PRD. En JSON los **campos van en `camelCase`** y los **enums en inglés `snake_case`**, aunque los PRD los nombren en español.
- **D-040 (nuevo concepto):** el mood pasa a ser un **estado** (vibra + frase + música + apertura); "conectar" Invitado/Match pasa a **sintonizar**; se añaden **interés, coincidencia y contactos** (F35). Lo que se retira (título/texto, colores libres, imágenes de mood, vídeo/YouTube, guardados, Match espejo, anónimo, lista de conectados, expulsar y veto de 24 h, radio configurable, similitud ΔE2000+Jaccard, aviso "alguien se conectó") **no se borra**: está en `product/backlog-v2.md` y en el commit `e6eed63`. Precedencia en este cambio: F10, F30 y F35 mandan sobre lo que antes decía este contrato.
- **Identificadores:** `userId` (UUID v7) identifica a la persona en todo el contrato y sustituye a `entityRef` (D-040: sin modo anónimo ya no hace falta un identificador opaco distinto; en v1 persona = usuario).

## 1. Convenciones
- API REST bajo `/v1`, JSON UTF-8, ids UUID v7, tiempos RFC 3339 en UTC. La fuente es un **OpenAPI 3.1** en `backend/openapi.yaml` (se genera a partir de la tabla de §2).
- Errores: `{ "code": "validation_failed", "message": "…", "fields": {…}? }`. La app traduce por `code` (F51 RF-17).
- Paginación por cursor opaco: `?cursor=&limit=` (por defecto 50, máx. 100). Respuesta `{ items, nextCursor }`.
- Control optimista del mood: `If-Match: <version>`; si no coincide, `409 version_conflict`.
- Autenticación: `Authorization: Bearer <JWT>` salvo rutas de acceso.

## 2. Catálogo de rutas
| Recurso | Ruta | Notas |
|---|---|---|
| Acceso | `POST /auth/apple`, `/auth/google`, `/auth/password/login`, `/auth/password/register`, `/auth/email/verify`, `/auth/password/forgot`, `/auth/password/reset`, `/auth/refresh`, `/auth/logout` | Verificación y recuperación por **código de 6 dígitos** que la app introduce (sin dominio asociado en beta) |
| Beta | `POST /beta/request-access {email}` | Respuesta neutra siempre |
| Yo | `GET/PATCH /me`, `DELETE /me`, `PUT /me/settings` (fantasma, analítica, idioma, zona horaria, `notifyMatches`), `POST /me/terms-acceptance`, `POST /me/devices` (token APNs) | `DELETE /me` es inmediato. **Sin radio configurable** (D-040: fijo 500 m) |
| Perfil | `PUT /me/avatar` | Imagen vía subida firmada (única imagen de v1) |
| Mood activo | `GET /me/mood`, `PUT /me/mood`, `DELETE /me/mood` (despublicar) | `PUT` reemplaza `{vibe, phrase?, openness, music?}` y exige `If-Match` si existe. `GET` devuelve `listenersCount` |
| Subidas | `POST /uploads {kind=avatar, contentType, size}` → `{uploadUrl, imageId}`; `POST /uploads/{imageId}/complete` | JPEG/PNG/HEIC, máx. 10 MB; **solo avatar** |
| Música | `PUT /me/spotify {spotifyUserId,isPremium}`, `DELETE /me/spotify`; el contenido va en `PUT /me/mood` (`music`); cambios y renovación de música y "ahora suena" en **`PUT /me/mood/music`** (sin `If-Match`, 6/min) | Sin tokens en servidor |
| Presencia | `PUT /presence {cell}` | Ver §4 |
| Cercanos y compañía | `GET /nearby?cursor=&limit=` | Ver §5. Devuelve personas **y** `companionship {same, similar}` (nivel 0) |
| Detalle | `GET /moods/{userId}` | Solo si apareció en `/nearby` en la sesión o hay sintonía; `404` si no |
| **Sintonizar** (nivel 1) | `POST /connections {ownerId, replaceExisting?}`, `GET /connections/current`, `DELETE /connections/current` | Mapeo con las rutas antiguas en "Rutas retiradas" más abajo |
| **Interés** (nivel 2) | `POST /interests {targetUserId}`, `GET /me/interests`, `DELETE /interests/{id}` | Doble ciego; ver §16 |
| **Coincidencias** (niveles 2-3) | `GET /me/matches`, `GET /me/matches/{id}`, `PUT /me/matches/{id}/choice`, `POST /me/matches/{id}/end`, `POST /me/matches/{id}/block`, `POST /me/matches/{id}/report` | Ver §16 |
| **Contactos** | `GET /me/contacts`, `PUT /me/contacts` | Cifrados a nivel de campo (§16.4) |
| Bloqueos | `GET /me/blocks`, `PUT/DELETE /me/blocks/{userId}` | Bloquear termina sintonías y coincidencias entre ambos |
| Reportes | `POST /reports {targetType,targetId,reason,text?}` | `targetId` es el `userId` |
| Analítica | `POST /analytics/events` | Por lotes |
| Admin (interno) | `GET/PUT/DELETE /admin/allowlist`, `GET /admin/reports`, `POST /admin/reports/{id}/decision` | Solo roles `admin` y `moderator` |
| Tiempo real | `GET /ws` (WebSocket) | Ver §6 |

### Rutas retiradas por D-040 (a backlog, no se borran del historial)
| Ruta antigua | Qué pasa |
|---|---|
| `GET/POST /me/saved-moods`, `PATCH/DELETE /me/saved-moods/{id}`, `POST /me/saved-moods/{id}/activate` | **Retiradas** (F16, moods guardados) |
| `POST /uploads` con `kind=mood_image` | **Retirado**; `POST /uploads` solo admite `avatar` |
| `POST /connections {ownerRef, mode}` | **Se conserva la ruta** (sintonizar): el cuerpo pasa a `{ownerId, replaceExisting?}`; desaparece `mode` |
| `PATCH /connections/current {mode}` | **Retirada** (no hay modos Invitado/Match) |
| `GET /me/mood/connections` (lista del dueño) | **Retirada**; el dueño ve solo `listenersCount` en `GET /me/mood` y en `mood.counter` |
| `DELETE /me/mood/connections/{id}` (expulsar) | **Retirada** (sin lista no hay expulsión ni veto de 24 h) |
| `POST /me/mood/connections/{id}/block` y `/report` | **Retiradas**; bloquear y reportar entre personas siguen en `PUT /me/blocks/{userId}` y `POST /reports`, y desde una coincidencia en `POST /me/matches/{id}/block\|report` |
| `GET /nearby?sort=distance\|similarity` | Se retira `sort` (sin similitud ΔE2000+Jaccard) |
| `PUT /me/settings {searchRadius}` | Se retira `searchRadius` (radio fijo de 500 m) |

`userId` identifica a la persona en rutas, cuerpos y WebSocket; sustituye a `entityRef` (D-040).

## 3. Valores globales (por defecto)
| Tema | Valor |
|---|---|
| JWT de acceso | 15 min, EdDSA; claims `sub`, `sid`, `iat`, `exp` |
| Refresh token | 30 días, rotación en cada uso, **reutilización detectada revoca la familia**; máx. 5 sesiones por usuario |
| Contraseñas | mín. 10 caracteres, lista de contraseñas comunes, **argon2id m=64 MiB, t=3, p=2** |
| Código de verificación / recuperación | 6 dígitos, caduca a los 15 min, 5 intentos, reenvío cada 60 s |
| Edad | La app envía la fecha de nacimiento **solo en el alta**; el servidor valida ≥ 18 y guarda `isAdult` y `birthYear`; si es menor, no persiste nada (ni el correo) |
| Tamaños | **frase 60**, nombre 2–30 (3 cambios/30 días), reporte 280, 4 contactos, 100 cercanos |
| Texto | NFC, longitud por grafemas; la frase es de una línea y sin enlaces (se **rechazan** con `validation_failed`); una frase de solo espacios cuenta como vacía. El color lo define la vibra en la app (el servidor no guarda colores) |
| Imágenes | **Solo avatar** (D-040): JPEG/PNG/HEIC ≤ 10 MB; salida JPEG q82, avatar 512×512, miniatura 400 px; lectura por URL firmada de 1 h; huérfanas a las 24 h |
| Moderación | frase y nombre: lista local + clasificador, **síncrono ≤ 5 s**; avatar: **asíncrono**, queda `pending` (no visible para otros) hasta aprobar (≤ 10 s); rechazo ≥ 0,85, dudoso 0,5–0,85 (publica y va a cola); si el proveedor cae: texto solo con lista local, avatar `pending`. Una frase rechazada no impide publicar el resto del mood (F10 RF-11) |
| Reportes | 3 reportantes distintos sobre el mismo objetivo sin límite de ventana mientras el contenido siga publicado oculta (`hidden_by_reports`); "mantener" reinicia el contador; suspensión por defecto 7 días. Varios reportes aceptados contra una persona la excluyen de F35 antes de cualquier suspensión (F35 §7) |
| Música en servidor | URI + metadatos con `expiresAt = updatedAt + 24 h` (renueva el cliente); borrado a las 24 h sin renovación y en ≤ 5 días al desconectar Spotify; "ahora suena" no se actualiza más de 1 vez/10 s; sin renovación se muestra "Sin música ahora" a los 10 min (un trabajo del servidor retira `nowPlaying` y emite `mood.updated`). Se publica y renueva con `PUT /me/mood/music` (6/min, fuera del 30/h; el cliente renueva cada ≤ 5 min en primer plano) |
| Vídeo | **Retirado en D-040** (F14 en backlog); el servidor no guarda vídeo ni usa la API de YouTube |
| Notificaciones | **Solo dos pushes** (F35 RF-11): "coincidencia creada" y "acuerdo alcanzado", **sin nombres ni detalles**; respetan `notifyMatches` y el silencio 23:00–08:00 hora local (`User.timeZone`). Retirado el aviso "alguien se conectó" (`notifyConnections`) |
| Similitud (F24) | **Retirada en D-040** (ΔE2000 + Jaccard, backlog). La compatibilidad es por vibra y familia (§14) |
| Analítica | id pseudónimo `HMAC(userId, secreto)`, retención 90 días, opt-out en `/me/settings` |

### Límites de uso (por usuario salvo que se indique)
General 120 req/min · acceso 5/15 min por correo y por IP · presencia 4/min (tolerancia: mínimo 14 s entre envíos) · música 6/min · reportes 10/h (incluye `/me/matches/{id}/report`) · subidas de avatar 20/h · publicar/editar 30/h · **intereses nuevos 10 cada 24 h** (`429 interest_limit`) · contactos 10/h (por defecto) · solicitudes de acceso 3/h por IP.

## 4. Celdas, presencia y anti-trampas (por defecto)
- **Celdas H3 resolución 10** (D-039; ~66 m de arista, centros vecinos a ~115 m). La app calcula `cell` (15 dígitos hexadecimales en minúscula, sin `0x`) y solo lo envía. El servidor valida el formato y la resolución. Si `gridDistance` falla (pentágonos o celdas lejanas) se trata como fuera de radio.
- **Tramos y radio por anillos (`gridDistance`):** anillos 0–1 = `lt_150`; anillo 2 = `150_300`; anillos 3–4 = `300_500` (campo `ring`). **Radio fijo de 500 m** = `gridDistance ≤ 4` (D-040: sin radio configurable; el 150/300 m de F23 va a backlog). **Sintonizar** y **enviar interés** exigen `gridDistance ≤ 4` al iniciar. Textos visibles: "Menos de 150 m", "150–300 m", "300–500 m".
- `PUT /presence`: mínimo 15 s entre actualizaciones (si no, 429); **velocidad máxima 55 m/s** (~200 km/h): `v = max(0, distancia_entre_centros − 115 m) / dt ≤ 55`, con `dt` = tiempo desde la última presencia válida (si ha caducado, no se valida); si no es plausible → `422 presence_implausible` y se conserva la última celda válida; la primera presencia, o tras caducar, no se valida.
- Presencia caduca a 1 h (`expiresAt = updatedAt + 1h`); purga cada 5 min. **El cliente reenvía la misma celda cada 30 min en primer plano** (latido). Una persona en modo fantasma **también envía presencia** (la necesita para ver y sintonizar).
- **Cliente de ubicación:** exige ubicación precisa (`horizontalAccuracy ≤ 100 m`); con `reducedAccuracy` pide precisión temporal y, si no, muestra `nearby.no_location`. Debounce de 20 s al cambiar de celda; ante 429 espera creciente; ante `422 presence_implausible` conserva la última celda. Los vectores de prueba (lat/lng → celda) se generan con la librería H3 al integrarla (§15).

## 5. `/nearby`, compañía y detalle
- **Cada persona:** `userId`, `displayName`, `avatarUrl?`, **`center {lat,lng}`** (centro de la celda, 5 decimales; la app agrupa por `center` igual y no hay zoom más fino que una celda, D-039), `vibe`, `family`, `phrase?`, `music?` (resumida: `kind`, `title`, `artist?`), `openness`, **`compatibility`** (`same | similar | null`, §14) y **`ring`** (`lt_150 | 150_300 | 300_500`; antes `distanceBand`). Sin imágenes, título, vídeo ni contador de quien sintoniza.
- **Compañía (nivel 0):** la respuesta incluye `companionship {same, similar}` con enteros: `same` = personas cercanas con **mi misma vibra**; `similar` = **misma familia y distinta vibra** (conjuntos disjuntos; la app suma ambos para "N personas sienten algo parecido"). Se calcula sobre **todas** las personas visibles dentro de los 500 m (no solo las 100 devueltas), con las mismas exclusiones que la lista, **excluye a quienes están en modo fantasma y no cuenta al propio usuario**. Si no tengo mood publicado: `{same: 0, similar: 0}`. Solo cifras: nunca ids, nombres ni posiciones. ❓ pendiente (F20): umbral mínimo para no identificar a alguien con cifras muy bajas (1–2).
- **Excluye:** fantasmas, bloqueados mutuos, sin mood publicado, `hidden_by_reports`, suspendidos/baneados, simulados en producción, la propia persona, sin presencia vigente y fuera del radio fijo de 500 m. **Sin filtros por similitud ΔE ni radio configurable.**
- Orden por `ring`; dentro del tramo, **aleatorio estable por sesión** (semilla = `sid` del JWT). **Tope total de 100**; la app pide `limit=100`, sin paginar, y muestra `nearby.limit_notice` si `truncated=true`.
- `GET /moods/{userId}`: devuelve el detalle completo (mood con música como metadatos, sin audio), `compatibility`, `listenersCount` y las banderas calculadas `canTune` y `canExpressInterest`. Una persona que pasó a fantasma tras aparecer sigue siendo visible solo a quien ya la tiene en su sesión.
- **Sintonizar:** el servidor comprueba presencia vigente del solicitante y `gridDistance ≤ 4` al iniciar; error `out_of_range`.

## 6. Tiempo real (WebSocket `/ws`)
- Handshake con `Authorization: Bearer`; si el JWT caduca con el socket abierto, el servidor cierra con **4002** y el cliente renueva y reconecta. Un segundo dispositivo desplaza al primero con **4001**.
- **Cliente → servidor:** `subscribe {userId, lastVersion?}`, `unsubscribe {userId}`, `ping`. El dueño se suscribe a su propio `userId` siempre que la app esté en primer plano; quien sintoniza, al del dueño; un observador, solo mientras ve el detalle.
- **Servidor → cliente:** `subscribed {userId, role, version}` (respuesta a `subscribe`; `error {code, userId?}` si se rechaza, con `not_found` genérico para bloqueado, oculto o desconocido), `mood.updated {userId, version, owner, mood}` (el dueño también lo recibe al cambiar la moderación o al forzarse `openness=company` por fantasma; `owner` lleva el nombre y avatar vigentes), `mood.unpublished {userId}`, `connection.ended {reason}`, **`mood.counter {userId, listenersCount}`** (dueño, oyentes y observadores; máx. 1/s; **solo el número, nunca una lista**), `pong`. **Canal de usuario** (sin `subscribe`, solo a los dos participantes): `match.created {match}`, `match.updated {match}`, `match.ended {matchId}`. Del interés (doble ciego) **no se emite nada** a la otra persona. **Cierres:** 4001 desplazado por otro dispositivo (solo cierra ese socket; la sintonía continúa), 4002 JWT caducado, 4003 sin latido, 4004 mensaje inválido. **Tras reconectar, REST es la fuente de verdad:** `GET /connections/current`, `GET /me/mood` y `GET /me/matches` primero, después `subscribe` con `lastVersion`.
- **Roles de suscripción:** *dueño* (`mood.updated`, `mood.counter`), *oyente* (`mood.updated`, `mood.unpublished`, `connection.ended`, `mood.counter`), *observador* (detalle abierto sin sintonía; `mood.updated`, `mood.unpublished` y `mood.counter`, **suscripción transitoria que se cierra al salir del detalle**). Retirado: `owner.counters` con lista (D-040).
- `ping` cada 30 s; sin latido en 90 s se considera caído el **socket**. La **sintonía (`Connection`) sobrevive 15 min sin socket** (D-033); al reabrir la app dentro del plazo se restaura con `lastVersion`; pasados 15 min termina con `lost`. `listenersCount` **no cuenta** a quien lleva > 90 s sin socket.
- Difusión entre instancias: `LISTEN/NOTIFY` de PostgreSQL (una instancia en beta).

## 7. Sintonía (máquina de estados del servidor)
Estados: `active` → `ended`. **Sin modos** (`guest`/`match` retirados en D-040). Motivos de fin (`endReason`): `user`, `owner_unpublished`, `owner_deleted`, `blocked`, `lost`, `revoked`, `banned`, `replaced` (otro dispositivo o nueva sintonía). **Desaparece `expelled`.** **El texto visible al usuario es siempre el genérico "La conexión terminó"** (D-023); solo `owner_unpublished` muestra "El mood ya no está disponible".
- **Mi mood no cambia al sintonizar**: no hay snapshot, copia ni restauración. Sin `anonymous` (retirado).
- Una sintonía activa por usuario (índice único parcial). `POST /connections` con una activa → `409 already_connected`, salvo `replaceExisting=true` (cierra la anterior con `replaced`).
- Quien está en modo fantasma puede sintonizar y cuenta en `listenersCount` del dueño; si el dueño pasa a fantasma, las sintonías existentes se mantienen y nadie nuevo puede iniciarla.
- Un bloqueo en cualquier sentido, el borrado de cuenta o la suspensión/baneo de cualquiera de los dos termina la sintonía.

## 8. Match espejo (retirado en D-040)
El modo Match (reflejo en vivo por referencia, `MoodSnapshot`, `mirrorOfEntityId`, cadenas, `ghost_cannot_match` por conectar en fantasma y `match_chain`) **se retira a backlog** (`backlog-v2.md`). En adelante "match" en la API significa **coincidencia** de F35 (§16). El código `ghost_cannot_match` se reutiliza con otro significado: el fantasma activo impide `openness=open`.

## 9. Despublicar y borrado de cuenta
- **Despublicar** (`DELETE /me/mood`): estado `unpublished`; termina las sintonías recibidas (`owner_unpublished`), retira los intereses pendientes enviados y **termina las coincidencias activas** (F35 RF-10). Un mood **oculto por reportes sigue oculto tras despublicar** hasta que haya decisión de moderación.
- Pasar de `open` a `company` (o activar fantasma) retira los intereses pendientes y **no** toca las coincidencias existentes.
- Borrado de cuenta (transacción en < 10 s): cierra sintonías propias y ajenas, **termina coincidencias**, borra intereses, **contactos cifrados** y elecciones, bloqueos en ambos sentidos, sesiones, tokens APNs, mood y presencia; encola borrado del avatar (< 24 h); revoca el token de Apple si se guardó el `refresh` de Apple; **conserva anonimizados** `Report` y `ModerationDecision` (`reporterId`/`targetId` pasan a null) y un **hash del identificador** de cuenta baneada. Un reporte de un usuario borrado **sigue contando** para el umbral. El otro participante de una coincidencia ve "Esta coincidencia ya no está disponible".

## 10. Spotify en el contrato
- **Tokens de Spotify solo en el dispositivo** (PKCE, Keychain); el servidor guarda `SpotifyLink{userId, spotifyUserId, isPremium, status}`. La validación de "playlist propia o colaborativa" la hace el cliente con su token; el servidor confía en el cliente.
- **YouTube: retirado en D-040** (F14/F07 a backlog): sin `POST /video/validate`, sin `video_quota`, sin clave de API de YouTube.
- La afinidad musical **no interviene** en la compatibilidad de v1 (D-035: no se pueden leer playlists ajenas).

## 11. Catálogo de errores
`validation_failed` 422 · `version_conflict` 409 · `beta_closed` 403 · `age_restricted` 403 · `terms_required` 403 · `account_suspended` 403 · `out_of_range` 403 · `ghost_cannot_match` 409 (**redefinido por D-040**: el modo fantasma activo impide `openness=open`) · `already_connected` 409 (ya sintonizas con alguien) · `already_reported` 409 · `mood_hidden` 403 · `presence_implausible` 422 · `rate_limited` 429 · `unauthorized` 401 · `not_found` 404 · `account_exists` 409 (el correo ya existe con otro método; solo en rutas sociales) · **nuevos de F35 (D-040):** `interest_not_allowed` 403 · `match_limit` 403 · `not_compatible` 422 · `already_interested` 409 · `interest_limit` 429.
**Retirados en D-040:** `music_video_exclusive`, `video_quota`, `match_chain`, `connection_unavailable` (veto de 24 h por expulsiones; sin expulsión no hay veto) y los usos de `already_connected` para editar/despublicar durante un match.

## 12. Configuración del proyecto
- **Correo de soporte y apelación:** `support@mood.app` (variable `{supportEmail}` de los textos; el dominio debe registrarse antes de la beta).
- **Bundle ID:** `com.jnillo.mood` (por defecto).
- **Entornos y URLs:** `https://api-dev…`, `https://api-staging…`, `https://api…` (se fijan al contratar el PaaS).
- **Capabilities:** Sign in with Apple, Push Notifications. Esquema URL de retorno de Spotify: `mood://spotify-callback`.
- **Repositorio:** monorepo `ios/` y `backend/`; Go 1.23+, `chi`, `pgx`, `goose`, `coder/websocket`, PostgreSQL 16, almacenamiento compatible S3.
- **Variables de entorno obligatorias:** `APP_ENV`, `DATABASE_URL`, `JWT_PRIVATE_KEY`, `MODERATION_API_KEY`, `APNS_KEY`, `HMAC_SECRET`, **`CONTACTS_ENCRYPTION_KEY`** (clave de cifrado de contactos, ver §16.4; sin valor en el repositorio; el servidor **no arranca** sin ella). Retirada `YOUTUBE_API_KEY` (D-040). Con `APP_ENV=production` el generador de simulados **no arranca**.

## 13. Decisiones adoptadas desde el OpenAPI (D-036)
> **D-040:** se han retirado de esta tabla las filas de rutas y esquemas que ya no existen (guardados, vídeo, `mode`, `canConnect`, `notifyConnections`, `PUT /me/settings` con radio) y el error `connection_unavailable`. Las decisiones equivalentes del nuevo modelo están como `x-decision` en `backend/openapi.yaml` (p. ej. `notifyMatches`, `canTune`, `canExpressInterest`, `replaceExisting`, fantasma + `open` → `ghost_cannot_match`).

Los huecos que el contrato dejaba abiertos se resuelven con los valores por defecto elegidos en `backend/openapi.yaml` (marcados `x-decision`). Además: correo de soporte `support@mood.app`; palabra de borrado `BORRAR` (es) / `DELETE` (en).

| Elemento | Decisión |
|---|---|
| `POST /auth/email/verify` | El contrato no define ruta de reenvío del código; se asume repetir register/forgot (respuesta neutra). |
| `POST /auth/refresh` | El contrato no fija el límite de /auth/refresh; se aplica el de acceso por IP. |
| `PATCH /me` | Superar los 3 cambios/30 días devuelve 422 validation_failed con fields.displayName=name_change_limit (el catálogo §11 no tiene código propio). El cambio de correo (F01 RF-12) no tiene ruta en el contrato §2. |
| `DELETE /me` | El contrato no define reautenticación en el servidor para DELETE /me; la doble confirmación es solo de la app (F01 RF-28). |
| `POST /me/devices` | Campo no definido en el contrato; útil para APNs sandbox/production. |
| `PUT /me/avatar` | El contrato no da límite específico para el avatar; se aplica el de publicar/editar. |
| `GET /nearby` | Si el solicitante no tiene presencia vigente se devuelve 200 con items vacío (el contrato no define error). |
| `POST /analytics/events` | El tamaño máximo del lote (100) no está en el contrato; valor por defecto elegido. |
| `GET /admin/allowlist` | El catálogo §11 no tiene código para rol insuficiente; se responde 403 con code=unauthorized. |
| `PUT /admin/allowlist` | El contrato no precisa si moderator puede escribir en la allowlist; se asume solo admin. Superar el tope de 5 usuarios activos -> 422 validation_failed. |
| `DELETE /admin/allowlist` | El correo se pasa por query (?email=) porque DELETE sin cuerpo; el contrato no fija la forma. |
| `schema SocialAuthRequest > properties > authorizationCode` | Contrato §9 dice 'si se guardó el refresh de Apple'; el campo de entrada no está definido. |
| `schema SocialAuthRequest > properties > termsVersion` | El contrato fija POST /me/terms-acceptance; aquí se admite también en el alta para no crear cuenta sin aceptación (F40 RF-33). |
| `schema Me > properties > role` | El contrato nombra los roles admin y moderator pero no cómo se expone ni se guarda el rol (no está en los claims del JWT). |
| `schema Me > properties > onboardingStep` | OnboardingProgress existe en el modelo pero no tiene ruta de escritura en §2; se expone solo como lectura derivada. |

## 14. Modelo del mood, versiones y compatibilidad (D-039, D-040)
- **Mood (F10 §4):** `{vibe, family, phrase?, openness, music?, version}`. `vibe` obligatoria (12 valores), `family` **derivada** (el cliente no la envía), `phrase` ≤ 60 sin enlaces ni saltos de línea, `openness` `company` (por defecto) | `open`, `music` opcional (F15). Desaparecen `title`, `text`, `colorPrimary`, `colorSecondary`, `images[]` y `video`; el color lo fija la app por vibra (F10 §4.1). Un mood con solo vibra es válido.
- El **mood activo** es una fila propia por usuario (sin guardados ni copias). `version` es **monótona por usuario y no se reinicia** al despublicar y volver a publicar; un cliente con `lastVersion` siempre recibe lo nuevo.
- Un mood `unpublished` no exige `If-Match`. Sin `If-Match` cuando existe mood activo → `422 validation_failed` con `fields.ifMatch=required`. Primera publicación → `201`; el resto `200`. `PUT /me/mood/music` no usa `If-Match` y sube `version`.
- Un mood **oculto por reportes sigue oculto tras despublicar** hasta que haya decisión de moderación.
- **Fantasma y apertura:** con el modo fantasma activo, `PUT /me/mood` con `openness=open` → `409 ghost_cannot_match`; activar fantasma con un mood `open` lo pasa a `company` (sube `version`, emite `mood.updated`) y retira los intereses pendientes.

### 14.1 Vibras y familias (normativo)
| `family` | `vibe` |
|---|---|
| `calm` | `calm`, `focused`, `dreamy` |
| `energy` | `energetic`, `driven`, `party` |
| `joy` | `happy`, `romantic`, `social` |
| `reflective` | `melancholic`, `nostalgic`, `tired` |
Colores, textos e iconos por vibra: F10 §4.1 (el servidor no los guarda ni los valida).

### 14.2 Compatibilidad (tabla normativa, D-040)
`compatibility` se calcula **en el servidor** de A respecto a B comparando los moods publicados:
| Condición | `compatibility` | Texto en la app | ¿Puede haber interés (F35)? |
|---|---|---|---|
| `vibe(A) = vibe(B)` | `same` | "Mismo mood" | Sí, si además ambos `open` y se cumple F35 §4 |
| `vibe(A) ≠ vibe(B)` y `family(A) = family(B)` | `similar` | "Mood parecido" | Sí, en las mismas condiciones |
| cualquier otra combinación, o A sin mood publicado | `null` | (nada) | No → `422 not_compatible` |
La relación es simétrica. **No depende de `openness`** (la lista muestra compatibilidad también con personas en `company`; para el interés F35 exige ambos `open`). La afinidad musical **no interviene** (D-035). La compañía de `/nearby` usa la misma regla (`same`, `similar`).

## 15. Cliente: ubicación y Spotify (D-039)
- **H3:** una librería H3 para Swift (por ejemplo un paquete SPM sobre el núcleo C de H3) en el cliente y `h3-go` (cgo) o equivalente en el servidor; ambas deben dar la misma celda para un conjunto de vectores de prueba (lat/lng → celda) que se genera con el núcleo C de H3 y se guarda en el repositorio al integrarlas.
- **Spotify con dos flujos:** (1) PKCE por `ASWebAuthenticationSession` para la Web API (`user-read-currently-playing`, `user-read-playback-state`); (2) App Remote con `authorizeAndPlayURI` (cambio a la app de Spotify y vuelta) para iniciar y pausar. Scopes finales: `user-modify-playback-state`, `user-read-playback-state`, `user-read-currently-playing`, `app-remote-control`, `streaming`; `playlist-read-private` y `playlist-read-collaborative` solo para elegir una playlist propia. Esquema de retorno `mood://spotify-callback`; `LSApplicationQueriesSchemes = [spotify]`; enlazar con `-ObjC`. Los tokens van al Keychain y se **borran al cerrar sesión y al borrar la cuenta**.
- **Reproducción del oyente:** máquina `idle → connecting → playing | paused | muted | unavailable`. Conectar usa `authorizeAndPlay` solo la primera vez; al volver a primer plano **solo `connect()`** (sin reiniciar la playlist). Silenciar = `pause`; activar = `play` del `contextUri` actual desde el inicio (sin sincronizar posición, D-008). El cambio de playlist del dueño aplica un *debounce* final de 10 s. Los eventos de estado se deduplican por (URI, pausa).
- **Borrador sin red:** un solo borrador por cuenta (JSON en Application Support: vibra, frase, apertura y música; sin imágenes); no se publica solo; se conserva al reiniciar y se borra al publicar, cerrar sesión o borrar la cuenta.

## 16. Interés, coincidencia y contactos (F35, D-040)
### 16.1 Reglas y límites
- **Elegibilidad (F35 §4, todas):** ambas personas con mood publicado y `openness=open`, 18+, sin sanción, **sin fantasma**, sin bloqueo, dentro de `gridDistance ≤ 4` al enviar y **compatibles** (§14.2). Incumplimientos: solicitante no elegible u otra persona no abierta → `403 interest_not_allowed`; fuera de radio → `403 out_of_range`; no compatible → `422 not_compatible`; bloqueo o persona no visible → `404 not_found` (no se revela).
- **Interés:** `POST /interests {targetUserId}` → `201 {id, status: pending|matched, matchId?, expiresAt?}`. La otra persona **no recibe nada** (ni push, ni WS). Caduca a las **24 h** en silencio, o antes si se retira, se despublica, pasa a `company`, activa fantasma o hay bloqueo. Si ella ya tenía un interés vigente hacia mí nace la **coincidencia** (`matched`).
- **Límites:** **10 intereses nuevos cada 24 h** por usuario (`429 interest_limit`); un interés vigente hacia la misma persona o menos de **7 días** desde que caducó el anterior → `409 already_interested`. ❓ pendiente (F35 no lo fija): el reenvío tras **retirar** un interés (se propone el mismo plazo de 7 días desde la retirada).
- **Límite de coincidencias:** máximo **3 activas** (`pending_choice` o `agreed`) por persona. Al enviar un interés con 3 activas → `403 match_limit`. Si la otra persona tiene 3, el interés queda `pending` y la coincidencia se crea cuando haya hueco y el interés siga vigente (comprobación en el trabajo de caducidad).
- **Coincidencia:** `pending_choice` **48 h** (`expiresAt`); al acordar pasa a `agreed` (`expiresAt = null`); `ended` (la termina cualquiera, bloqueo, despublicación o borrado de cuenta) o `expired` (48 h sin acuerdo). Una activa por pareja no ordenada. `GET /me/matches/{id}` de una `ended` responde `200` sin datos personales (`other = null`) para mostrar "Esta coincidencia ya no está disponible"; una `expired` responde `404`. ❓ pendiente: cuánto tiempo conserva el servidor el estado `ended` legible por id.
- **Elección (`PUT /me/matches/{id}/choice {meet, shareContact}`):** privada; se valida que el contacto elegido exista (`422 validation_failed`, `fields.shareContact=contact_required`). Revelado: **contacto** cuando ambos eligieron compartir (se revelan a la vez los dos); **quedar** cuando ambos marcaron `meet` (`reveal.meet=true` con `proximity` `near` si ambos tienen presencia de ≤ 30 min y están dentro del radio, `far` si no). **Nunca** se comparte ubicación, celda ni distancia. **Cada modo se bloquea al revelarse** (`meetRevealedAt`, `contactRevealedAt`): cambiar un modo ya revelado responde `422 validation_failed` con `fields.choice=locked`; el modo no revelado sigue editable mientras la coincidencia esté vigente (D-040).
- **Bloquear y reportar** desde la coincidencia: `POST /me/matches/{id}/block` (equivale a `PUT /me/blocks/{userId}`: termina la coincidencia para ambos, retira intereses y cierra sintonías) y `POST /me/matches/{id}/report` (equivale a `POST /reports`; `409 already_reported`).

### 16.2 Trabajos programados
| Trabajo | Frecuencia | Efecto |
|---|---|---|
| Caducidad de intereses | cada ≤ 5 min | `active` → `expired` a las 24 h (en silencio) |
| Caducidad de coincidencias | cada ≤ 5 min | `pending_choice` → `expired` a las 48 h (en silencio, emite `match.ended`); también crea las coincidencias retenidas por el límite de 3 cuando se libera un hueco |
| Retirada de "ahora suena" | según §3 (10 min sin renovación) | `nowPlaying` retirado + `mood.updated` |
| Presencia caducada | cada 5 min | purga a la hora |
| Sintonías perdidas (por defecto) | cada ≤ 1 min | termina con `lost` tras 15 min sin socket |
Ningún estado caducado debe ser visible más de 5 min (F35 §12).

### 16.3 Notificaciones push
Solo dos (F35 RF-11), **sin nombres ni detalles** y respetando `notifyMatches`: "coincidencia creada" (a ambos al nacer) y "acuerdo alcanzado" (a ambos al pasar a `agreed`). No hay push de interés, de rechazo, de caducidad ni de "alguien sintoniza". Terminar una coincidencia no notifica.

### 16.4 Contactos: validación y cifrado a nivel de campo
- **Contactos** (F35 §6): hasta 4, uno por `kind`: `instagram` (1–30 `[A-Za-z0-9._]`, sin `@`), `whatsapp` (E.164: `+` y 7–15 dígitos), `telegram` (5–32 `[A-Za-z0-9_]`, sin `@`), `other` (`label` ≤ 20 y `value` ≤ 60, sin enlaces). `PUT /me/contacts` reemplaza la lista; fallo → `422 validation_failed` con `fields.<kind>`. La app **no verifica** los contactos y lo indica.
- **Cifrado (por defecto, revisable):** el `value` y el `label` se guardan como `valueEncrypted` con **AES-256-GCM** (nonce aleatorio de 96 bits por valor; datos asociados = `userId` + `kind`), con una **clave de datos** tomada de la variable de entorno `CONTACTS_ENCRYPTION_KEY` (32 bytes en base64, sin valor en el repositorio) e identificador de versión de clave (`keyVersion`) para poder rotarla. Los campos descifrados solo existen en memoria durante la petición; **nunca** se escriben en logs, analítica, reportes ni copias de seguridad en claro.
- **Acceso mínimo:** solo se devuelven a su dueño (`GET /me/contacts`) y a la contraparte de una coincidencia **cuando se revelan** (`reveal.contact`). El personal de moderación no ve el valor de los contactos. Se borran con el contacto, al despublicar no (son del perfil) y siempre con la cuenta.
- Se declaran en la política de privacidad y en la etiqueta de privacidad de Apple (F35 §11).


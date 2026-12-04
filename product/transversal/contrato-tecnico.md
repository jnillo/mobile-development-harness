# Contrato técnico v1 (API, tiempo real, celdas, sesión y límites)

- **Estado:** Borrador v0.1 · **Última actualización:** 2026-12-03 · **Decisión:** D-033
- **Para qué:** fija los valores y contratos que los PRD dejaban abiertos, para que dos implementaciones sean iguales. Los valores marcados **(por defecto)** son propuestas mías y se pueden cambiar registrando una decisión; los demás vienen de decisiones del usuario.
- **Precedencia:** `02-decisiones.md` manda; después este documento; después los PRD. En JSON los **campos van en `camelCase`** y los **enums en inglés `snake_case`**, aunque los PRD los nombren en español.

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
| Yo | `GET/PATCH /me`, `DELETE /me`, `PUT /me/settings` (fantasma, radio, analítica, idioma, zona horaria), `POST /me/terms-acceptance`, `POST /me/devices` (token APNs) | `DELETE /me` es inmediato |
| Perfil | `PUT /me/avatar` | Imagen vía subida firmada |
| Mood activo | `GET /me/mood`, `PUT /me/mood`, `DELETE /me/mood` (despublicar) | `PUT` reemplaza y exige `If-Match` si existe |
| Guardados | `GET/POST /me/saved-moods`, `PATCH/DELETE /me/saved-moods/{id}`, `POST /me/saved-moods/{id}/activate` | Máx. 10 |
| Imágenes | `POST /uploads {kind, contentType, size}` → `{uploadUrl, imageId}`; `POST /uploads/{imageId}/complete` | JPEG/PNG/HEIC, máx. 10 MB |
| Vídeo | `POST /video/validate {url}` → `{youtubeId,title,channel,thumbnailUrl}` | Servidor con `videos.list` |
| Música | `PUT /me/spotify {spotifyUserId,isPremium}`, `DELETE /me/spotify`; el contenido va en `PUT /me/mood` (`music`); cambios y renovación de música y "ahora suena" en **`PUT /me/mood/music`** (sin `If-Match`, 6/min) | Sin tokens en servidor |
| Presencia | `PUT /presence {cell}` | Ver §4 |
| Cercanos | `GET /nearby?sort=distance|similarity&cursor=` | Ver §5 |
| Detalle | `GET /moods/{entityRef}` | Solo si apareció en `/nearby` en la sesión o hay conexión; `404` si no |
| Conexión | `POST /connections {ownerRef, mode}`, `GET /connections/current`, `PATCH /connections/current {mode}`, `DELETE /connections/current`, `GET /me/mood/connections` (dueño), `DELETE /me/mood/connections/{id}` (expulsar), `POST /me/mood/connections/{id}/block` y `/report` (bloquear y reportar a un conectado sin revelar su identidad) | |
| Bloqueos | `GET /me/blocks`, `PUT/DELETE /me/blocks/{entityRef}` | |
| Reportes | `POST /reports {targetType,targetRef,reason,text?}` | |
| Analítica | `POST /analytics/events` | Por lotes |
| Admin (interno) | `GET/PUT/DELETE /admin/allowlist`, `GET /admin/reports`, `POST /admin/reports/{id}/decision` | Solo roles `admin` y `moderator` |
| Tiempo real | `GET /ws` (WebSocket) | Ver §6 |

`entityRef` es un **identificador opaco estable por entidad** (UUID distinto del `entityId` interno, con HMAC fijo por entidad); se usa en detalle, conectar, reportar y bloquear.

## 3. Valores globales (por defecto)
| Tema | Valor |
|---|---|
| JWT de acceso | 15 min, EdDSA; claims `sub`, `sid`, `iat`, `exp` |
| Refresh token | 30 días, rotación en cada uso, **reutilización detectada revoca la familia**; máx. 5 sesiones por usuario |
| Contraseñas | mín. 10 caracteres, lista de contraseñas comunes, **argon2id m=64 MiB, t=3, p=2** |
| Código de verificación / recuperación | 6 dígitos, caduca a los 15 min, 5 intentos, reenvío cada 60 s |
| Edad | La app envía la fecha de nacimiento **solo en el alta**; el servidor valida ≥ 18 y guarda `isAdult` y `birthYear`; si es menor, no persiste nada (ni el correo) |
| Tamaños | título 60, texto 280, nombre 2–30 (3 cambios/30 días), reporte 280, 4 imágenes, 10 guardados, 100 cercanos |
| Texto | NFC, longitud por grafemas; título sin saltos de línea; texto sin enlaces (se **rechazan** con `validation_failed`); color `#RRGGBB` mayúsculas; neutro `#9E9E9E` |
| Música y vídeo | `PUT /me/mood` con ambos → `422 music_video_exclusive` |
| Imágenes | JPEG/PNG/HEIC ≤ 10 MB; salida JPEG q82, lado largo 1600 px, miniatura 400 px; avatar 512×512; lectura por URL firmada de 1 h; huérfanas a las 24 h |
| Moderación | texto: lista local + clasificador, **síncrono ≤ 5 s**; imágenes: **asíncrono**, el mood se publica y la imagen queda `pending` (no visible) hasta aprobar (≤ 10 s); rechazo ≥ 0,85, dudoso 0,5–0,85 (publica y va a cola); si el proveedor cae: texto solo con lista local, imágenes `pending` |
| Reportes | 3 reportantes distintos sobre el mismo objetivo sin límite de ventana mientras el contenido siga publicado oculta (`hidden_by_reports`); "mantener" reinicia el contador; suspensión por defecto 7 días |
| Música en servidor | URI + metadatos con `expiresAt = updatedAt + 24 h` (renueva el cliente); borrado a las 24 h sin renovación y en ≤ 5 días al desconectar Spotify; "ahora suena" no se actualiza más de 1 vez/10 s; sin renovación se muestra "Sin música ahora" a los 10 min (un trabajo del servidor retira `nowPlaying` y emite `mood.updated`). Se publica y renueva con `PUT /me/mood/music` (6/min, fuera del 30/h; el cliente renueva cada ≤ 5 min en primer plano) |
| Vídeo en servidor | metadatos con `expiresAt` ≤ 30 días y refresco |
| Notificaciones | primer push a los 60 s del primer evento, luego agrupa en ventana de 10 min; silencio 23:00–08:00 hora local (`User.timeZone`) |
| Similitud (F24) | ΔE2000 normalizado a 0–1 (60 %) + Jaccard de tokens del título sin tildes ni palabras vacías es/en (40 %); ≥ 0,7 "Muy parecido", ≥ 0,4 "Parecido" |
| Analítica | id pseudónimo `HMAC(userId, secreto)`, retención 90 días, opt-out en `/me/settings` |

### Límites de uso (por usuario salvo que se indique)
General 120 req/min · acceso 5/15 min por correo y por IP · presencia 4/min (tolerancia: mínimo 14 s entre envíos) · música 6/min · reportes 10/h · subidas 20/h · publicar/editar 30/h · solicitudes de acceso 3/h por IP.

## 4. Celdas, presencia y anti-trampas (por defecto)
- **Celdas H3 resolución 10** (D-039; ~66 m de arista, centros vecinos a ~115 m). La app calcula `cell` (15 dígitos hexadecimales en minúscula, sin `0x`) y solo lo envía. El servidor valida el formato y la resolución. Si `gridDistance` falla (pentágonos o celdas lejanas) se trata como fuera de radio.
- **Tramos y radio por anillos (`gridDistance`):** anillos 0–1 = `lt_150`; anillo 2 = `150_300`; anillos 3–4 = `300_500`. Radio de búsqueda (F23): 150 m = `gridDistance ≤ 1`; 300 m = `≤ 2`; 500 m = `≤ 4`. **Conectar** exige `gridDistance ≤ 4` y, si el radio está reducido, dentro de él. Textos visibles: "Menos de 150 m", "150–300 m", "300–500 m".
- `PUT /presence`: mínimo 15 s entre actualizaciones (si no, 429); **velocidad máxima 55 m/s** (~200 km/h): `v = max(0, distancia_entre_centros − 115 m) / dt ≤ 55`, con `dt` = tiempo desde la última presencia válida (si ha caducado, no se valida); si no es plausible → `422 presence_implausible` y se conserva la última celda válida; la primera presencia, o tras caducar, no se valida.
- Presencia caduca a 1 h (`expiresAt = updatedAt + 1h`); purga cada 5 min. **El cliente reenvía la misma celda cada 30 min en primer plano** (latido). Una persona en modo fantasma **también envía presencia** (la necesita para ver y conectar).
- **Cliente de ubicación:** exige ubicación precisa (`horizontalAccuracy ≤ 100 m`); con `reducedAccuracy` pide precisión temporal y, si no, muestra `nearby.no_location`. Debounce de 20 s al cambiar de celda; ante 429 espera creciente; ante `422 presence_implausible` conserva la última celda. Los vectores de prueba (lat/lng → celda) se generan con la librería H3 al integrarla (§15).

## 5. `/nearby` y detalle
- Cada ítem: `entityRef`, `displayName`, `avatarUrl?`, **`center {lat,lng}`** (centro de la celda, 5 decimales; la app agrupa por `center` igual y no hay zoom más fino que una celda), `title`, `colorPrimary?`, `hasMusic`, `hasVideo`, `connectedCount`, `distanceBand`, `matchOf?` (`{displayName|null}`; `null` si el origen es fantasma), `similarity?` (`very_similar|similar|null`).
- Excluye: fantasmas, bloqueados mutuos, sin mood publicado, `hidden_by_reports`, suspendidos/baneados, simulados en producción, la propia persona, sin presencia vigente, fuera del radio del solicitante (**radio reducido por F23: lo que no se ve no se conecta**; una conexión existente se mantiene).
- Orden por `distanceBand`; dentro del tramo, **aleatorio estable por sesión** (semilla = `sid` del JWT). **Tope total de 100**; la app pide `limit=100`, sin paginar, y muestra `nearby.limit_notice` si `truncated=true`.
- `GET /moods/{entityRef}`: devuelve el detalle completo (incluido vídeo como miniatura, sin audio). Un dueño que pasó a fantasma tras aparecer sigue siendo visible solo a quien ya lo tiene en su sesión.
- **Conectar:** el servidor comprueba presencia vigente del solicitante y `gridDistance ≤ 4` al iniciar; error `out_of_range`.

## 6. Tiempo real (WebSocket `/ws`)
- Handshake con `Authorization: Bearer`; si el JWT caduca con el socket abierto, el servidor cierra con **4002** y el cliente renueva y reconecta. Un segundo dispositivo desplaza al primero con **4001**.
- **Cliente → servidor:** `subscribe {entityRef, lastVersion?}`, `unsubscribe {entityRef}`, `ping`. El dueño se suscribe a su propio `entityRef` siempre que la app esté en primer plano; un conectado, al del origen; un observador, solo mientras ve el detalle.
- **Servidor → cliente:** `subscribed {entityRef, role, version}` (respuesta a `subscribe`; `error {code, entityRef?}` si se rechaza, con `not_found` genérico para bloqueado, oculto o desconocido), `mood.updated {entityRef, version, owner, mood}` (el dueño también lo recibe al cambiar la moderación; `owner` lleva el nombre y avatar vigentes), `mood.unpublished {entityRef}`, `connection.ended {reason}`, `owner.counters {total, matches, list:[{connectionId, displayName?, avatarUrl?, mode, anonymous}]}` (solo al dueño), `mood.counter {total}` (dueño, conectados y observadores; máx. 1/s), `pong`. **Cierres:** 4001 desplazado por otro dispositivo (solo cierra ese socket; la conexión continúa), 4002 JWT caducado, 4003 sin latido, 4004 mensaje inválido. **Tras reconectar, REST es la fuente de verdad:** `GET /connections/current` y `GET /me/mood` primero, después `subscribe` con `lastVersion`.
- **Roles de suscripción:** *dueño* (recibe `owner.counters` y `mood.counter`), *conectado* (`mood.updated`, `mood.unpublished`, `connection.ended`, `mood.counter`), *observador* (detalle abierto sin conexión; `mood.updated`, `mood.unpublished` y `mood.counter`, **suscripción transitoria que se cierra al salir del detalle**).
- `ping` cada 30 s; sin latido en 90 s se considera caído el **socket**. La **`Connection` sobrevive 15 min sin socket** (D-033); al reabrir la app dentro del plazo se restaura con `lastVersion`; pasados 15 min termina con `lost`. El contador del dueño **no cuenta** a quien lleva > 90 s sin socket.
- Difusión entre instancias: `LISTEN/NOTIFY` de PostgreSQL (una instancia en beta).

## 7. Conexión (máquina de estados del servidor)
Estados: `active` → `ended`. Modos `guest` y `match` conmutables (`PATCH`). Motivos de fin (`endReason`): `user`, `owner_unpublished`, `owner_deleted`, `blocked`, `expelled`, `lost`, `revoked`, `banned`, `replaced` (otro dispositivo o nueva conexión). **El texto visible al usuario es siempre el genérico "La conexión terminó"** (D-023); solo el motivo `owner_unpublished` muestra "El mood ya no está disponible".
- **`anonymous` es inmutable** una vez creada la conexión (el fantasma no la cambia).
- Una conexión activa por usuario (índice único parcial); concurrencia de matches con transacción serializable (regla anti-cadenas, F30 RF-28).
- Cierre en cascada atómico: restaurar `MoodSnapshot` del viewer en la misma transacción que cierra la conexión.

## 8. Match = reflejo en vivo (D-033)
- Al pasar a `match`: se guarda un `MoodSnapshot` del mood del viewer y su mood publicado pasa a **apuntar al contenido del origen** (`mirrorOfEntityId`); imágenes y música **por referencia, sin copiar archivos**.
- Cada cambio del origen emite `mood.updated` también en el canal del viewer (un solo nivel, sin cadenas).
- Si el origen **despublica o se hace fantasma-con-conexiones-existentes**: despublicar termina el match (`owner_unpublished`) y restaura el snapshot; fantasma no lo termina.
- Un reporte sobre un mood en match se dirige al **origen**; el viewer solo muestra "en match con X".
- Mientras está en match el viewer no edita ni despublica su mood (RF-24).

## 9. Despublicar y borrado de imágenes
- **Despublicar no borra imágenes** (cambio de estado). Se borran al **eliminar el mood o el guardado, eliminar el snapshot (al restaurar) o borrar la cuenta**.
- Borrado de cuenta (transacción en < 10 s): cierra conexiones propias y ajenas (restaurando matches), borra bloqueos en ambos sentidos, sesiones, tokens APNs, mood, guardados, snapshots y presencia; encola borrado de imágenes (< 24 h); revoca el token de Apple si se guardó el `refresh` de Apple; **conserva anonimizados** `Report` y `ModerationDecision` (`reporterId`/`targetId` pasan a null) y un **hash del identificador** de cuenta baneada. Un reporte de un usuario borrado **sigue contando** para el umbral.

## 10. Spotify y YouTube en el contrato
- **Tokens de Spotify solo en el dispositivo** (PKCE, Keychain); el servidor guarda `SpotifyLink{userId, spotifyUserId, isPremium, status}`. La validación de "playlist propia o colaborativa" la hace el cliente con su token; el servidor confía en el cliente.
- YouTube: el servidor usa su clave de API; un `videos.list` por validación; si la cuota se agota → `503 video_quota`.

## 11. Catálogo de errores
`validation_failed` 422 · `music_video_exclusive` 422 · `version_conflict` 409 · `beta_closed` 403 · `age_restricted` 403 · `terms_required` 403 · `account_suspended` 403 · `out_of_range` 403 · `ghost_cannot_match` 409 · `match_chain` 409 · `already_connected` 409 · `already_reported` 409 · `mood_hidden` 403 · `presence_implausible` 422 · `rate_limited` 429 · `unauthorized` 401 · `not_found` 404 · `video_quota` 503 · `connection_unavailable` 403 (veto de 24 h tras 3 expulsiones del mismo dueño) · `account_exists` 409 (el correo ya existe con otro método; solo en rutas sociales).

## 12. Configuración del proyecto
- **Correo de soporte y apelación:** `support@mood.app` (variable `{supportEmail}` de los textos; el dominio debe registrarse antes de la beta).
- **Bundle ID:** `com.jnillo.mood` (por defecto; también el `Referer` de YouTube `https://com.jnillo.mood`).
- **Entornos y URLs:** `https://api-dev…`, `https://api-staging…`, `https://api…` (se fijan al contratar el PaaS).
- **Capabilities:** Sign in with Apple, Push Notifications. Esquema URL de retorno de Spotify: `mood://spotify-callback`.
- **Repositorio:** monorepo `ios/` y `backend/`; Go 1.23+, `chi`, `pgx`, `goose`, `coder/websocket`, PostgreSQL 16, almacenamiento compatible S3.
- **Variables de entorno obligatorias:** `APP_ENV`, `DATABASE_URL`, `JWT_PRIVATE_KEY`, `YOUTUBE_API_KEY`, `MODERATION_API_KEY`, `APNS_KEY`, `HMAC_SECRET`. Con `APP_ENV=production` el generador de simulados **no arranca**.

## 13. Decisiones adoptadas desde el OpenAPI (D-036)
Los huecos que el contrato dejaba abiertos se resuelven con los valores por defecto elegidos en `backend/openapi.yaml` (marcados `x-decision`). Además: error `403 connection_unavailable` para el veto de 24 h; correo de soporte `support@mood.app`; palabra de borrado `BORRAR` (es) / `DELETE` (en).

| Elemento | Decisión |
|---|---|
| `POST /auth/email/verify` | El contrato no define ruta de reenvío del código; se asume repetir register/forgot (respuesta neutra). |
| `POST /auth/refresh` | El contrato no fija el límite de /auth/refresh; se aplica el de acceso por IP. |
| `PATCH /me` | Superar los 3 cambios/30 días devuelve 422 validation_failed con fields.displayName=name_change_limit (el catálogo §11 no tiene código propio). El cambio de correo (F01 RF-12) no tiene ruta en el contrato §2. |
| `DELETE /me` | El contrato no define reautenticación en el servidor para DELETE /me; la doble confirmación es solo de la app (F01 RF-28). |
| `PUT /me/settings` | notifyConnections (F51 RF-04, Ajustes -> Notificaciones) no figura en la lista de ajustes del contrato §2; se añade como campo opcional. |
| `POST /me/devices` | Campo no definido en el contrato; útil para APNs sandbox/production. |
| `PUT /me/avatar` | El contrato no da límite específico para el avatar; se aplica el de publicar/editar. |
| `PUT /me/mood` | Editar durante un match activo no tiene código propio en §11; se usa 409 already_connected. Sin mood previo, If-Match se omite. |
| `DELETE /me/mood` | Despublicar en match: 409 already_connected (sin código propio en §11). |
| `POST /me/saved-moods` | El contrato no da código propio para exceder 10 guardados; se usa 422 validation_failed. |
| `POST /me/saved-moods/{id}/activate` | confirmEndMatch no está en el contrato; refleja F16 RF-04. Sin confirmar durante un match -> 409 already_connected. |
| `POST /video/validate` | Los motivos concretos de rechazo en fields.url no están enumerados en el contrato. |
| `GET /nearby` | Si el solicitante no tiene presencia vigente se devuelve 200 con items vacío (el contrato no define error). |
| `POST /connections` | replaceExisting es un campo añadido (F30 RF-03: confirmar y cerrar la anterior, endReason=replaced); sin él, existir una conexión activa devuelve 409 already_connected. El veto de 24 h (F23 RF-15, a validar) responde 404 not_found por no existir código en §11. |
| `POST /analytics/events` | El tamaño máximo del lote (100) no está en el contrato; valor por defecto elegido. |
| `GET /admin/allowlist` | El catálogo §11 no tiene código para rol insuficiente; se responde 403 con code=unauthorized. |
| `PUT /admin/allowlist` | El contrato no precisa si moderator puede escribir en la allowlist; se asume solo admin. Superar el tope de 5 usuarios activos -> 422 validation_failed. |
| `DELETE /admin/allowlist` | El correo se pasa por query (?email=) porque DELETE sin cuerpo; el contrato no fija la forma. |
| `schema SocialAuthRequest > properties > authorizationCode` | Contrato §9 dice 'si se guardó el refresh de Apple'; el campo de entrada no está definido. |
| `schema SocialAuthRequest > properties > termsVersion` | El contrato fija POST /me/terms-acceptance; aquí se admite también en el alta para no crear cuenta sin aceptación (F40 RF-33). |
| `schema Settings > properties > notifyConnections` | Campo añadido; no está en la lista de ajustes del contrato §2. |
| `schema Me > properties > role` | El contrato nombra los roles admin y moderator pero no cómo se expone ni se guarda el rol (no está en los claims del JWT). |
| `schema Me > properties > onboardingStep` | OnboardingProgress existe en el modelo pero no tiene ruta de escritura en §2; se expone solo como lectura derivada. |
| `schema VideoInput` | El contrato no dice qué envía el cliente en PUT /me/mood para el vídeo; se elige solo youtubeId y el servidor revalida con la caché de videos.list. |
| `schema MoodDetail > properties > canConnect` | Campo calculado no definido en el contrato (F20 RF-14); la app puede deducirlo de distanceBand y matchOf. |
| `schema ConnectionCreate > properties > replaceExisting` | Campo añadido (F30 RF-03); el contrato no lo define. |

## 14. Modelo del mood y versiones (D-039)
- El **mood activo** es una fila propia por entidad; activar un guardado crea o reemplaza el activo copiando contenido, con `sourceMoodId` y **copia de las imágenes** (o referencia contada), de modo que borrar un guardado nunca rompe el activo.
- `version` es **monótona por entidad y no se reinicia** al despublicar y volver a publicar; un cliente con `lastVersion` siempre recibe lo nuevo.
- Un mood `unpublished` no exige `If-Match`. Sin `If-Match` cuando existe mood activo → `422 validation_failed` con `fields.ifMatch=required`. Primera publicación → `201`; el resto `200`.
- Un mood **oculto por reportes sigue oculto tras despublicar** hasta que haya decisión de moderación.
- Match: la fila del viewer lleva `mirrorOfEntityId` y su propia `version` monótona; los eventos en su canal usan su `entityRef` y su `version`. Si el origen se oculta, se suspende, se banea o se borra, el espejo **termina** (`endReason` del origen) y se restaura el snapshot. Una conexión `anonymous=true` no puede pasar a match (`409 ghost_cannot_match`).

## 15. Cliente: ubicación y Spotify (D-039)
- **H3:** una librería H3 para Swift (por ejemplo un paquete SPM sobre el núcleo C de H3) en el cliente y `h3-go` (cgo) o equivalente en el servidor; ambas deben dar la misma celda para un conjunto de vectores de prueba (lat/lng → celda) que se genera con el núcleo C de H3 y se guarda en el repositorio al integrarlas.
- **Spotify con dos flujos:** (1) PKCE por `ASWebAuthenticationSession` para la Web API (`user-read-currently-playing`, `user-read-playback-state`); (2) App Remote con `authorizeAndPlayURI` (cambio a la app de Spotify y vuelta) para iniciar y pausar. Scopes finales: `user-modify-playback-state`, `user-read-playback-state`, `user-read-currently-playing`, `app-remote-control`, `streaming`; `playlist-read-private` y `playlist-read-collaborative` solo para elegir una playlist propia. Esquema de retorno `mood://spotify-callback`; `LSApplicationQueriesSchemes = [spotify]`; enlazar con `-ObjC`. Los tokens van al Keychain y se **borran al cerrar sesión y al borrar la cuenta**.
- **Reproducción del oyente:** máquina `idle → connecting → playing | paused | muted | unavailable`. Conectar usa `authorizeAndPlay` solo la primera vez; al volver a primer plano **solo `connect()`** (sin reiniciar la playlist). Silenciar = `pause`; activar = `play` del `contextUri` actual desde el inicio (sin sincronizar posición, D-008). El cambio de playlist del dueño aplica un *debounce* final de 10 s. Los eventos de estado se deduplican por (URI, pausa).
- **Borrador sin red:** un solo borrador por cuenta (JSON + imágenes en Application Support); no se publica solo; se conserva al reiniciar y se borra al publicar, cerrar sesión o borrar la cuenta. Guardar moods requiere red.

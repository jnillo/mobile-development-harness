# F60 — Backend en tiempo real y beta cerrada

- **ID:** F60 (backend con tiempo real y geoconsultas) y F62 (lista de acceso de la beta)
- **Estado:** Borrador · actualizado por **D-040** (nuevo concepto), **D-041** (ronda 3: doble ciego estricto, trabajos nuevos, moderación y beta) y **D-042** (ronda 4: cupo de 3 por espera, `proximity` instantánea, veto de oyente, `GET /config`, trabajos y variables que faltaban, `TIME_SCALE`)
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04

## 1. Objetivo
Proveer el servidor propio que sostiene la app: cuentas y sesiones, publicación del mood (vibra, frase, música, apertura), presencia por celdas, consultas de cercanía y compañía, sintonías en directo con propagación en menos de 2 s, interés (doble ciego), coincidencia retrasada y contactos cifrados (F35), moderación de la frase y almacenamiento del avatar; y controlar quién entra durante la beta cerrada (R10), con datos simulados para poder probar el descubrimiento con pocos usuarios.

## 2. Historias
- Como usuario, quiero que mi mood y mis sintonías respondan casi al instante, y que mis intereses y contactos estén protegidos.
- Como desarrollador, quiero un entorno de pruebas con personas simuladas para validar el mapa sin depender de testers reales.
- Como responsable de la beta, quiero decidir quién puede registrarse y poder retirarle el acceso.
- Como operador, quiero ver errores y métricas básicas del servicio.

## 3. Alcance
**Incluye:** API de la app, autenticación propia (con registro pendiente de verificar), base de datos con geoconsultas por celda, canal en tiempo real, almacenamiento del avatar (única imagen, D-040), trabajos programados (RF-15),  cifrado de contactos, cola de moderación y reportes, lista de acceso, datos simulados en pruebas, observabilidad mínima.
**No incluye:** panel de administración completo (solo herramienta interna mínima de moderación y allowlist), analítica de producto (F61), notificaciones push (F51, usa APNs en su feature), escalado masivo (v1 dimensionada para la beta y un crecimiento inicial).

## 4. Decisiones (D-025)
| Tema | Regla |
|---|---|
| **Enfoque** | **Backend propio** (no servicio gestionado). Reemplaza la opción de BaaS. Resuelve la pendiente de F01: la autenticación también es propia. |
| **Tiempo real** | **Un canal (WebSocket) por mood sintonizado**: quien sintoniza se suscribe solo al canal de ese mood y recibe cambios en menos de 2 s. Además, un **canal de usuario** entrega `match.created|updated|ended` solo a los participantes (D-040), y `mood.counter` va **solo al dueño** (D-041). Un segundo dispositivo cierra solo el socket del primero (4001); la sintonía continúa. El descubrimiento no usa tiempo real (consulta al abrir y al tirar, D-021). |
| **Lista de acceso** | **Correos aprobados** en el backend; el registro solo funciona si el correo (o el correo verificado de Apple/Google) está en la lista. **`beta_closed` no revela la lista**: `register` responde `202` neutro siempre; `403 beta_closed` solo con identidad probada (Apple/Google o credencial correcta). El tope de 5 cuenta **cuentas registradas activas**. |
| **Datos de prueba** | **Usuarios simulados solo en entornos de prueba/staging**; nunca en producción. |
| **Concepto (D-040)** | Mood como estado (vibra de 12, frase ≤ 60, música, apertura); sintonizar en lugar de conectar Invitado/Match; interés de doble ciego, coincidencia y contactos cifrados (F35). Retirados a backlog: imágenes y vídeo del mood, guardados, Match espejo, anónimo, lista de conectados, expulsar, radio configurable y similitud ΔE2000+Jaccard. |

## 5. Requisitos funcionales

### API y datos (F60)
- **RF-01:** API HTTPS con versionado (`/v1`) para: autenticación y sesiones, **configuración pública (`GET /config`: `termsVersion`, `termsUrl`, `privacyUrl`; valor inicial `"1"`, URLs reales pendientes)**, perfil, mood (crear/editar/despublicar), presencia, descubrimiento y compañía, sintonías, intereses, coincidencias, contactos, bloqueos y reportes, ajustes, borrado de cuenta. Catálogo en `contrato-tecnico.md` §2 y `backend/openapi.yaml`.
- **RF-02:** **Autenticación propia**: verificación de identidad de Apple y Google (validación de tokens de identidad) y correo + contraseña con hash robusto; emite token de acceso corto y refresh token rotativo, revocables por dispositivo (máx. 5 sesiones: al crear la sexta se revoca la **más antigua**). **Registro con correo (D-041):** `register` exige fecha de nacimiento y versión de términos (`TERMS_VERSION`), guarda una fila en **`pending_registrations`** (hash de contraseña, `birthYear`/`isAdult`, términos, código; sin fecha completa) y **no crea el `User` hasta verificar el código**; el login con correo sin verificar responde `401` genérico. `409 account_exists` con `fields.provider` en acceso social y `POST /me/auth-providers` para vincular. Valores iniciales: `locale=es`, `timeZone=Europe/Madrid` si el cliente no los envía. **El `sid` del JWT es estable al rotar el refresh y `/auth/refresh` admite 30 por 15 min por IP (D-042).** Un identificador baneado (hash de correo o `sub`) no puede volver a registrarse (contrato §17.5; `register` sigue siendo `202` neutro). El **cambio de correo no existe en v1**. `POST /auth/logout` retira los intereses pendientes y cierra la sintonía.
- **RF-03:** Base de datos relacional con índice por **celda** para consultas de cercanía; ninguna columna guarda latitud/longitud exactas (D-022).
- **RF-04:** **Presencia** efímera: el cliente envía su identificador de celda; se guarda con caducidad de 1 hora (D-022); al caducar o cerrar sesión, deja de aparecer.
- **RF-05:** **Consulta de cercanos:** dada la celda del usuario, devuelve hasta 100 personas (con el centro de su celda, vibra, familia, frase, música resumida, apertura, `compatibility` y `ring`) de las celdas dentro del **radio fijo de 500 m** (`gridDistance ≤ 4`, H3 res. 10), ordenadas por tramo de distancia (orden aleatorio estable dentro del tramo), excluyendo fantasmas, bloqueados mutuos, sin mood publicado, suspendidos y la propia persona (F20, F40). Incluye `companionship {same, similar}` (nivel 0, **sin umbral mínimo**, F20), calculado sobre todas las personas visibles y sin contar al propio usuario ni a los fantasmas. **Límite 6/min; tope total de 100 sin paginación** (`limit` por defecto 100, `truncated`, sin `nextCursor`). Cada persona devuelta se registra en `nearby_seen(sid, userId)` (TTL 1 h), que habilita `GET /moods/{userId}` y es **obligatorio también** para `POST /interests`, `POST /connections` y `POST /reports` (D-042). No devuelve `listenersCount`. Sin filtros por similitud ni radio configurable (D-040).
- **RF-06:** **Validación anti-trampas:** rechaza cambios de celda imposibles por velocidad entre actualizaciones (D-022) y limita la frecuencia de actualizaciones (**mínimo 15 s entre envíos**, `429` si no).
- **RF-07:** **Sintonías:** crear, terminar y consultar (`POST /connections {ownerId}`, `GET/DELETE /connections/current`); garantizar una sola sintonía activa por usuario, la regla de los 500 m al iniciar y las exclusiones de bloqueo (F30–F34, F40). Un dueño en fantasma es invisible: `404` a sintonías nuevas (`company` no lo impide). **Orden de errores uniforme** con `POST /interests` (contrato §5.1). **Cortar sintonías** (`POST /me/mood/listeners/cut`, D-041) termina todas las recibidas con `revoked` (al oyente le llega `ended`) y crea un **veto oculto de 30 días** por oyente (`404` al volver a sintonizar, D-042 §1). Una sintonía **termina a las 2 h** si el oyente está fuera del radio (`out_of_range`, trabajo con presencia). Sin modos Invitado/Match, anónimo, lista de conectados, expulsión ni veto de 24 h (D-040).
- **RF-08:** **Tiempo real:** al editar un mood o cambiar la música "ahora suena", el servidor publica el cambio en el canal del mood y llega a todos los que sintonizan en < 2 s (p95). Los eventos incluyen: cambio de mood (también el de la música sin subir `version`), mood despublicado (siempre **antes** que `connection.ended`), sintonía terminada (**al oyente solo `ended` u `owner_unpublished`**, D-042 §4) y `mood.counter` (solo `listenersCount`, nunca lista, **solo al dueño**, ≤ 1/min). `match.created|updated|ended` se entregan únicamente a los dos participantes. La apertura forzada a `company` (fantasma o exclusión F35) **no emite `mood.updated`**.
- **RF-09:** El canal soporta **reconexión automática** del cliente: al reconectar recibe el estado actual del mood, sin eventos duplicados ni perdidos (versión de estado por mood).
- **RF-10:** El servidor detecta **sockets** caídos (latido cada 30 s; sin latido en 90 s). La **sintonía (`Connection`) sobrevive 15 min sin socket** (D-033; se guarda `lastSocketAt`): si el cliente reabre dentro del plazo se restaura; pasado el plazo termina con `lost`. Un segundo dispositivo cierra solo el socket del primero con 4001 y **no** termina ni reemplaza la sintonía (`replaced` solo con `replaceExisting`); tras 4001 el cliente no se reconecta solo y espera 1, 2, 4, 8, 15, 30 s. `listenersCount` (solo del dueño) no cuenta a quien lleva > 90 s sin socket. Detalle en `transversal/contrato-tecnico.md` §6.
- **RF-11:** **Almacenamiento del avatar** (única imagen de v1; las del mood se retiran en D-040): subida mediante URL firmada de un solo uso; el servidor elimina EXIF, redimensiona (512×512) y genera miniatura; se sirve por URL no listable y se borra al cambiarlo o borrar la cuenta (F01, F05). Sin almacenamiento de imágenes de mood.
- **RF-12:** **Moderación:** integra la moderación automática síncrona de la **frase** del mood y del nombre (≤ 5 s) y asíncrona del avatar (F43), mediante la interfaz **`TextModerator` con adaptador y un stub local** (lista de términos; es el que usan desarrollo, pruebas y staging). "Enlace" en la frase = la regex del contacto `other` más el patrón `dominio.tld`. Registra reportes (**únicos por reportante, tipo y objetivo**, con instantánea y `counted`), activa `Mood.hiddenByReports` con 3 reportantes distintos y expone la cola de revisión **agrupada por objetivo** (`AdminReport`; una decisión se aplica a todos sus reportes abiertos). Efectos de las decisiones: `keep` repone y reinicia; `remove_content` borra la frase; `warn` solo notifica y resuelve **solo ese reporte**; `suspend` fija `suspendedUntil` (por defecto 7 días; repuesta con `openness=company`); `ban` (guarda el hash de baneo); toda sanción y `hiddenByReports` terminan en silencio intereses, coincidencias y sintonías (D-041, D-042 §6). **`POST /reports` exige relación con el objetivo y cuenta de ≥ 24 h.** **Reincidencia F35:** 3 reportes aceptados (solo `remove_content`, `suspend` o `ban`) de personas distintas en 30 días → `User.f35ExcludedUntil` a 30 días. Cola de contenido dudoso (0,5–0,85) en `content_reviews`. Los reportes desde una coincidencia aportan contexto (F35 §7). El proveedor automático se elige aquí (ver sección 14). **Rol admin:** `User.role`; el primer admin se arranca con la variable `ADMIN_BOOTSTRAP_EMAIL` (sin valor real en el repositorio).
- **RF-13:** **Límites de uso** (rate limiting) por usuario y por IP en todas las rutas, con límites estrictos en acceso, reportes y actualizaciones de presencia.
- **RF-14:** **Borrado de cuenta** inmediato (F05): elimina o anonimiza datos según D-024, cierra sintonías y canales del usuario, termina sus coincidencias (con cooldown de pareja de 30 días) y borra sus intereses, **contactos cifrados**, vetos de oyente y token APNs; encola el borrado del avatar (< 24 h) y conserva el hash de baneo si estaba baneada. Los reportes del usuario siguen contando (`counted`).
- **RF-15:** **Tareas programadas** (detalle en `contrato-tecnico.md` §16.2), sin dejar estados caducados visibles más de 5 min (F35 §12):
  - **Coincidencias retrasadas (cada ≤ 1 min, D-041, D-042 §2):** procesa los pares con `matchDueAt` vencido y ambos intereses `pending` y no caducados (retraso aleatorio de 1–10 min fijado una vez), **revalida F35 §4**, crea la coincidencia y envía `match.created` y el push a ambos a la vez; si falla algo estable, el interés caduca en silencio; **el cupo de 3 y la falta de presencia se reintentan en cada pasada** mientras el interés siga vigente; solo caduca por radio con presencia de ambas y `gridDistance > 4`.
  - Caducidad de intereses (24 h) y de coincidencias `pending_choice` (48 h), cada ≤ 5 min, en silencio.
  - **Archivo de `agreed` (≤ 5 min):** `agreed` → `ended` a los 7 días y libera el cupo de 3.
  - **Fin de suspensión** (`suspendedUntil`) **y fin de exclusión F35** (`f35ExcludedUntil`, 30 días), cada ≤ 5 min.
  - **Liberación de pushes retenidos:** los silenciados 23:00–08:00 hora local salen a las 08:00 con tope de **10 por usuario y día**.
  - **Caducidad de la playlist** (24 h sin renovación; emite `mood.updated`) y retirada de "ahora suena" sin renovación (10 min).
  - Cierre de sintonías sin socket tras 15 min (`lost`, con `lastSocketAt`) y **sintonías fuera de radio 2 h** (`out_of_range`, con presencia).
  - **Purga de retenciones:** intereses `expired`/`withdrawn`/`matched` a los 8 días; coincidencias `ended`/`expired` a los 30 días (legibles por id 7 días); `nearby_seen` > 1 h; `pending_registrations` > 24 h.
  - **Retirada de `now_playing`** (`updatedAt + 10 min`, cada ≤ 1 min) y caducidad de la playlist (24 h).
  - Caducidad de presencia (cada 5 min); limpieza de avatares huérfanos (24 h) y **borrado del avatar tras `DELETE /me`** (< 24 h); borrado de metadatos de música (≤ 5 días tras desvincular); **purga de analítica (90 días)**; **purga de vetos de oyente (30 días)** e **instantáneas de `proximity`** (al archivar); eliminación de datos de ubicación de logs (>24 h).
- **RF-16:** **Seguridad:** TLS obligatorio, secretos fuera del código, validación de entrada, autorización por recurso (nadie accede a datos de otros salvo lo que la API expone) y registros de auditoría de acciones de moderación.
- **RF-17:** **Observabilidad:** logs estructurados sin datos personales sensibles, métricas (latencia de API, latencia de propagación en tiempo real, conexiones activas, errores) y alertas básicas.
- **RF-18:** **Entornos:** desarrollo, staging y producción separados, con datos y credenciales independientes; despliegue reproducible desde el repositorio.
- **RF-19:** **Música:** el servidor guarda solo referencias a playlists/pistas y el estado "ahora suena" (sin audio ni contenido de terceros); **los tokens de Spotify no se almacenan en el servidor** (D-033). Metadatos como caché temporal con `expiresAt` (contrato §3). La música no interviene en la compatibilidad (D-035).

### Lista de acceso de la beta (F62)
- **RF-20:** Tabla de **correos aprobados** con estado (`active` | `revoked`), fecha y nota. El registro (F01 RF-09) comprueba que el correo verificado esté activo en la lista; con Apple "Hide My Email" se usa el correo real entregado por Apple si lo hay, o el `sub` de Apple **asociado a un `AccessRequest` aprobado**: un acceso con Apple fuera de la lista guarda `AccessRequest{appleSub}`, el administrador lo aprueba con la herramienta interna y el siguiente acceso con ese `sub` entra y se guarda en `User.appleSub` (D-041).
- **RF-21:** Si el correo no está en la lista: con **Apple/Google** el acceso responde `403 beta_closed` ("Beta cerrada", identidad ya probada) y se ofrece **solicitar acceso**; con **correo y contraseña** `register` responde `202` neutro (no se revela la lista; la app muestra "Revisa tu correo" y ofrece "¿No te llega? Solicitar acceso"). Solicitar acceso envía una solicitud con el correo a la bandeja del equipo, sin crear cuenta. **No hay endpoint de lectura de `AccessRequest`** en v1 (❓ solo si la herramienta de línea de comandos resulta insuficiente).
- **RF-22:** El administrador puede añadir, revocar y listar correos mediante una herramienta interna (línea de comandos o página protegida). Revocar cierra sesiones y despublica el mood del usuario.
- **RF-23:** Límite configurable de usuarios activos en la beta, fijado en **5 usuarios** (D-030): tope del modo desarrollo de Spotify verificado en el spike (D-020). **Cuenta cuentas registradas activas** (no filas de la allowlist, no simuladas, no borradas ni baneadas); el alta nº 6 no se permite. El propietario de la app de Spotify cuenta como tester si usa la app.
- **RF-24:** La lista se comprueba también en cada inicio de sesión para poder expulsar a alguien ya registrado.

### Datos simulados para pruebas (F62)
- **RF-25:** Un script crea en **staging/desarrollo** N personas simuladas con nombres, **vibras variadas (cubriendo las 4 familias, con repeticiones de vibra para producir `same` y `similar`)**, frases cortas y música opcional, ubicadas en celdas alrededor de un punto configurable, **con una parte de ellas en `openness=open`** (mínimo 30 %) para poder probar interés y coincidencia, y con presencia renovada automáticamente.
- **RF-26:** Los simulados pueden cambiar de vibra, de apertura y de música "ahora suena" cada pocos minutos para ejercitar el tiempo real; **sintonizar** con los testers para probar `listenersCount`; y los simulados `open` pueden **enviar interés de vuelta** al tester (con el comportamiento configurable: siempre, nunca o aleatorio) para crear coincidencias (con el mismo retraso aleatorio de 1–10 min; en staging se acortan las caducidades con **`TIME_SCALE`**, que acelera **todas** (24 h, 48 h, 7 d, 30 d y 2 h), y con `INTEREST_TTL` (mínimo 15 min) / `MATCH_TTL`; con `APP_ENV=production` el servidor no arranca si están definidas), elegir modo y terminar. **Solo en staging/desarrollo los simulados pueden reportar, bloquear y activar el modo fantasma** (para probar la cola de moderación, la reincidencia, el bloqueo y la invisibilidad); en producción no existen. Los contactos de los simulados son ficticios y marcados como tales.
- **RF-27:** Los usuarios simulados llevan una marca interna (`isSimulated = true`) y el servidor de **producción** rechaza crearlos y los excluye de toda consulta; una comprobación de arranque impide activar el generador en producción.
- **RF-28:** La app en pruebas permite fijar una ubicación de prueba (simulador de iOS) para visitar la zona de los simulados.

## 6. Flujos
**Mood en vivo:** el dueño edita → API valida y modera la frase → se guarda con nueva versión → se publica en el canal → quienes sintonizan reciben en < 2 s.
**Descubrimiento:** app calcula celda → actualiza presencia → consulta cercanos → servidor filtra, ordena y calcula compatibilidad y compañía → respuesta con tramos.
**Interés y coincidencia:** `POST /interests` → **siempre `pending`** (la otra parte no recibe nada) → si el interés es mutuo, el trabajo de coincidencias (retraso aleatorio 1–10 min) **revalida F35 §4**, crea la coincidencia y emite `match.created` y el push "coincidencia creada" a ambos a la vez → cada uno elige modo → primer revelado: `agreed` + push "acuerdo alcanzado" → a los 7 días `ended`.
**Alta en beta:** correo (o Apple/Google) → comprobación de lista → con correo, `register` neutro + código → verificación crea la cuenta; con Apple/Google, cuenta o "Beta cerrada" → solicitud de acceso.
**Pruebas:** generar simulados en staging → abrir app con ubicación simulada → ver mapa poblado y compañía → sintonizar con un simulado → enviar interés a un simulado `open` → coincidencia.

## 7. Reglas y casos límite
- Dos ediciones simultáneas del mismo mood: la segunda recibe `409 version_conflict` (`If-Match`); el cliente recarga y reintenta.
- Un cliente sin red al editar: conserva el borrador local (F10) y **no publica solo**; el usuario publica al volver la red.
- Si el canal en tiempo real cae, el cliente sigue mostrando el último estado y reintenta; a los 90 s sin latido se desconecta (RF-10).
- Una celda con más de 100 personas devuelve las 100 más cercanas por tramo; el resto no aparece.
- Revocar la beta a un usuario con sintonía activa termina esa sintonía y las de quienes sintonizan con él (`revoked`); despublica su mood, retira sus intereses y termina sus coincidencias.
- Los simulados nunca cuentan para el límite de beta.
- Los simulados no cuentan en la compañía ni en `/nearby` en producción; en staging sí.

## 8. Datos (visión del modelo; detalle en `transversal/modelo-de-datos.md`)
`User` (incluye el perfil público, `role`, `suspendedUntil`, `f35ExcludedUntil`; **sin `Entity`**, D-041), `PendingRegistration`, `PasswordReset`, `Image`, `PendingPush`, `ContentReview`, `AnalyticsEvent`, `BannedIdentifier`, `ListenerVeto`, `Mood` (vibe, family, phrase, openness, music, `hiddenByReports`), `Presence` (cell, expiresAt), `NearbySeen`, `Connection` (sintonía; `lastSocketAt`, `outOfRangeSince`), `Interest` (`matchDueAt`), `Match` (`agreedAt`, `expiresAt`, `proximity` instantánea), `MatchChoice` (con el contacto revelado cifrado), `Contact` (cifrado, uno por tipo), `Block`, `Report` (`counted`), `ModerationDecision`, `SpotifyLink`, `Session`/`RefreshToken`, `AllowlistEntry` (`email`, `status`, `note`, `createdAt`), `AccessRequest` (`email?`, `appleSub?`, `createdAt`, `status`).

## 9. Privacidad y seguridad
- La posición exacta nunca llega al servidor (D-022); la celda se guarda con caducidad de 1 h y se elimina de logs en < 24 h.
- Acceso de personal a datos de usuarios solo para moderación y soporte, con registro de auditoría.
- Datos cifrados en tránsito y, para tokens, secretos y **contactos (cifrado a nivel de campo, clave en `CONTACTS_ENCRYPTION_KEY`)**, en reposo; los valores de contactos nunca aparecen en logs, analítica, reportes ni copias en claro.
- El doble ciego es una garantía de privacidad: la otra persona nunca recibe dato alguno de un interés que no es mutuo.
- Copias de seguridad sin datos de presencia.
- Cumplimiento RGPD: ubicación de los datos en región UE ❓, contrato de encargado con el proveedor de infraestructura.

## 10. Requisitos no funcionales
- **Propagación de mood a quienes sintonizan:** p95 < 2 s, p99 < 4 s.
- **Creación de coincidencia visible para ambos:** < 5 s con red **desde que el trabajo la crea**; el trabajo corre entre 1 y ~11 min después del segundo interés por diseño (doble ciego, D-041).
- **Consulta de cercanos:** p95 < 500 ms con 1000 presencias activas.
- **Disponibilidad:** objetivo 99 % en beta; caídas planificadas avisadas.
- **Escala inicial:** 100 usuarios simultáneos, 200 conexiones de tiempo real; arquitectura que permita crecer sin rediseño (sin estado en los servidores de API, canal con difusión entre instancias).
- **Costes:** infraestructura mínima en beta (decisión de hosting en sección 14).
- **Operabilidad:** despliegue reproducible, rollback en menos de 15 minutos.

## 11. Criterios de aceptación
- [ ] Dado un mood publicado con 3 usuarios sintonizando, cuando el dueño cambia la vibra, entonces los 3 reciben el cambio en < 2 s (p95).
- [ ] Dado un cliente que pierde y recupera la red, cuando se reconecta, entonces recibe el estado actual del mood sin duplicados.
- [ ] Dado un cliente sin latido durante 90 s, entonces deja de contar en `listenersCount` y la sintonía solo termina a los 15 min sin socket.
- [ ] Dada una consulta de cercanos, entonces la respuesta excluye fantasmas, bloqueados, suspendidos y moods ocultos, e incluye `companionship` sin contar al solicitante ni a los fantasmas.
- [ ] Dada una consulta de cercanos, entonces ninguna respuesta ni registro contiene latitud/longitud.
- [ ] Dada una presencia de hace más de 1 hora, entonces el usuario no aparece.
- [ ] Dado un cambio de celda de 5 km en 10 segundos, entonces la actualización se rechaza.
- [ ] Dado un correo fuera de la lista, cuando intenta acceder con Apple/Google, entonces recibe "Beta cerrada" y puede solicitar acceso; con correo y contraseña, `register` responde `202` neutro igual que para un correo en la lista.
- [ ] Dado un correo revocado, cuando tiene sesión activa, entonces su sesión se cierra y su mood se despublica.
- [ ] Dado el entorno de producción, cuando se intenta ejecutar el generador de simulados, entonces falla y no se crea ningún dato.
- [ ] Dado staging con 20 simulados, entonces el mapa muestra a las personas simuladas dentro de los 500 m con vibras de varias familias, al menos 6 están en `open`, y puedo sintonizar con una y enviar interés a otra compatible.
- [ ] Dado un interés mutuo, entonces ambas respuestas de `POST /interests` son `pending` y, entre 1 y 10 min después (+≤ 1 min del trabajo), nace la coincidencia, ambos reciben `match.created` y un push sin nombres a la vez, y nadie más puede leerla.
- [ ] Dado un interés mutuo en el que una de las dos personas pasa a fantasma antes del trabajo, entonces no nace la coincidencia y el interés caduca en silencio.
- [ ] Dada una coincidencia `agreed`, entonces a los 7 días (± 5 min) pasa a `ended` y libera el cupo de 3; `proximity` es una instantánea calculada una sola vez al acordar quedar (no se recalcula, no se devuelve con alguna parte en fantasma y se borra al archivar).
- [ ] Dado un interés mutuo en el que una de las dos personas ya tiene 3 coincidencias activas, entonces el interés espera hueco y el trabajo lo reintenta en cada pasada; si caduca antes, no hay coincidencia y nadie recibe aviso.
- [ ] Dado un dueño que usa "Cortar sintonías", entonces cada oyente recibe `connection.ended {ended}` (nunca `revoked`) y no puede volver a sintonizar con ese dueño en 30 días (`404`).
- [ ] Dado `POST /interests` o `POST /connections` sin `nearby_seen` vigente de la otra persona, entonces responde `404` uniforme.
- [ ] Dado `GET /config`, entonces devuelve `termsVersion` (`"1"` inicial), `termsUrl` y `privacyUrl` sin autenticación.
- [ ] Dado un oyente fuera del radio durante 2 h, entonces su sintonía termina con `out_of_range`; dado un dueño que usa "Cortar sintonías", entonces todas terminan con `revoked`.
- [ ] Dadas 3 decisiones distintas de `keep` sobre reportes de personas distintas en 30 días, entonces `f35ExcludedUntil` queda a 30 días y `POST /interests` responde `403 interest_not_allowed`.
- [ ] Dado un interés sin respuesta, entonces a las 24 h (± 5 min) caduca en silencio; y una coincidencia sin acuerdo caduca a las 48 h (± 5 min).
- [ ] Dados contactos guardados, entonces en la base de datos solo existen cifrados y no aparecen en logs.
- [ ] Dado el arranque sin `CONTACTS_ENCRYPTION_KEY`, entonces el servidor no arranca.
- [ ] Dado un usuario que borra su cuenta, entonces se eliminan sus datos (incluidos intereses, coincidencias y contactos) y se cierran sus canales en < 10 s.
- [ ] Dado el límite de beta alcanzado (5 cuentas registradas activas), entonces un correo aprobado nuevo no puede registrarse hasta liberar plaza.
- [ ] Dada una ráfaga de 100 peticiones de acceso fallidas, entonces el rate limiting las bloquea.
- [ ] Dado un despliegue fallido, entonces puede revertirse en menos de 15 minutos.

## 12. Dependencias
Todos los PRD anteriores (F01–F05, F10, F15, F20, F30, F35, F40) dependen de este. Externas: Spotify Web API, Apple y Google (verificación de identidad), proveedor de moderación (F43), APNs (F51), alojamiento y almacenamiento de objetos.

## 13. Métricas
- Latencia de propagación (p50/p95/p99), latencia de consulta de cercanos, tiempo de creación de coincidencia.
- Conexiones de tiempo real activas, reconexiones por hora.
- Tasa de errores de API (5xx), fallos de moderación.
- Solicitudes de acceso a la beta y tasa de aprobación.
- Embudo de F35: intereses enviados, coincidencias, acuerdos (sin ningún contenido de contactos, F35 §15).

## 14. Preguntas resueltas y abiertas
**Resueltas (D-025):** backend propio; WebSocket por mood sintonizado; allowlist por correo; simulados solo en pruebas. **Resueltas (D-040):** contactos cifrados a nivel de campo con clave en variable de entorno; trabajos de caducidad de intereses y coincidencias cada ≤ 5 min; sin almacenamiento de imágenes de mood. **Resueltas (D-042):** cupo de 3 de la otra persona por espera; `proximity` instantánea; veto oculto de 30 días al cortar sintonías; `GET /config`; `TIME_SCALE`; hash de baneo definido (contrato §17.5). **Resueltas (D-041):** doble ciego estricto con coincidencias retrasadas; archivo de `agreed` a los 7 días; moderación con adaptador y stub; primer admin por `ADMIN_BOOTSTRAP_EMAIL`; Apple "Hide My Email" por `AccessRequest` aprobado; sin endpoint de lectura de `AccessRequest`; el tope de 5 cuenta cuentas registradas.

**Abiertas:**
- ❓ **URLs reales de términos y privacidad** (`TERMS_URL`, `PRIVACY_URL`; placeholders hasta registrar el dominio).
- ❓ **Stack y alojamiento** (lenguaje, framework, base de datos, proveedor cloud, región UE). Decisión de arquitectura en `transversal/stack-y-arquitectura.md`. Requisitos mínimos: base relacional con índice por celda (cabe PostgreSQL), canal WebSocket con difusión entre instancias, almacenamiento de objetos, cola de tareas.
- ❓ **Proveedor de moderación automática** (con F43).
- ✅ **Límite de beta:** 5 usuarios (D-030). ❓ Ampliar exigirá organización y ≥ 250k MAU para el modo ampliado de Spotify, o un segundo proveedor de música.
- ❓ **Escalado más allá de la beta:** fuera del alcance de v1.

## 15. Criterios de éxito de la beta (00-vision §10) y cómo se miden
Con los 5 testers (**el propietario de la app de Spotify cuenta como tester** si usa la app), en 2 semanas (los simulados de staging complementan, F62):
| Criterio de `00-vision` §10 | Cómo lo mide el backend |
|---|---|
| **≥ 4 de 5 testers** publican un mood el primer día (< 10 s) | evento `mood_published` por usuario frente a `app_open`/alta; **"< 10 s" se mide desde que se abre el editor hasta que se publica** (propiedad `durationMs` del evento `mood_published`), no desde el alta |
| **≥ 10 sintonías** reales | conexiones (`Connection`) creadas entre usuarios no simulados (`isSimulated=false` en ambos); los simulados se cuentan aparte |
| **≥ 1 coincidencia completa** (= `agreed`, D-041) | `Match` con `status=agreed` (o `ended` tras `agreed` en el archivo de 7 días, con `agreedAt` no nulo) entre dos testers reales; en staging, con un simulado marcado como tal. Con `INTEREST_TTL`/`MATCH_TTL` acortados solo en staging para ejercitarlo sin esperar 24/48 h |
| **p95 < 2 s** de propagación del mood a quien sintoniza | métrica de latencia de propagación (RF-17) y evento `propagation_latency` |
| **Cero incidentes de privacidad** (nunca posición exacta, ni contacto sin doble aceptación, ni se rompe fantasma o bloqueo) | pruebas automáticas de autorización (contacto solo en `reveal`; coincidencia solo para participantes; `nearby` sin `lat/lng` exactas; fantasma/bloqueo excluyen), auditoría de logs sin contactos ni celdas > 24 h; es un **requisito**, no un objetivo. **"Cero incidentes" = ninguno fuera de los riesgos aceptados de R15** (rastreo y evasión en beta, D-041 §9). **Guion de pruebas con 2 dispositivos reales** (D-042 §10): bloqueo (invisibilidad mutua y fin de sintonía y coincidencia), fantasma (invisibilidad inmediata también para quien ya tenía a la persona en sesión) y 18+ (rechazo de menor sin persistir nada) |
La beta usa el generador de simulados solo en staging (RF-25..RF-27); en producción los cinco testers no ven simulados.

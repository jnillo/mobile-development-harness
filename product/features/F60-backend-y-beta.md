# F60 — Backend en tiempo real y beta cerrada

- **ID:** F60 (backend con tiempo real y geoconsultas) y F62 (lista de acceso de la beta)
- **Estado:** Borrador · actualizado por **D-040** (nuevo concepto)
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04

## 1. Objetivo
Proveer el servidor propio que sostiene la app: cuentas y sesiones, publicación del mood (vibra, frase, música, apertura), presencia por celdas, consultas de cercanía y compañía, sintonías en directo con propagación en menos de 2 s, interés, coincidencia y contactos cifrados (F35), moderación de la frase y almacenamiento del avatar; y controlar quién entra durante la beta cerrada (R10), con datos simulados para poder probar el descubrimiento con pocos usuarios.

## 2. Historias
- Como usuario, quiero que mi mood y mis sintonías respondan casi al instante, y que mis intereses y contactos estén protegidos.
- Como desarrollador, quiero un entorno de pruebas con personas simuladas para validar el mapa sin depender de testers reales.
- Como responsable de la beta, quiero decidir quién puede registrarse y poder retirarle el acceso.
- Como operador, quiero ver errores y métricas básicas del servicio.

## 3. Alcance
**Incluye:** API de la app, autenticación propia, base de datos con geoconsultas por celda, canal en tiempo real, almacenamiento del avatar (única imagen, D-040), tareas de caducidad (presencia, intereses, coincidencias, música), cifrado de contactos, cola de moderación y reportes, lista de acceso, datos simulados en pruebas, observabilidad mínima.
**No incluye:** panel de administración completo (solo herramienta interna mínima de moderación y allowlist), analítica de producto (F61), notificaciones push (F51, usa APNs en su feature), escalado masivo (v1 dimensionada para la beta y un crecimiento inicial).

## 4. Decisiones (D-025)
| Tema | Regla |
|---|---|
| **Enfoque** | **Backend propio** (no servicio gestionado). Reemplaza la opción de BaaS. Resuelve la pendiente de F01: la autenticación también es propia. |
| **Tiempo real** | **Un canal (WebSocket) por mood sintonizado**: quien sintoniza se suscribe solo al canal de ese mood y recibe cambios en menos de 2 s. Además, un **canal de usuario** entrega `match.created|updated|ended` solo a los participantes (D-040). El descubrimiento no usa tiempo real (consulta al abrir y al tirar, D-021). |
| **Lista de acceso** | **Correos aprobados** en el backend; el registro solo funciona si el correo (o el correo verificado de Apple/Google) está en la lista. |
| **Datos de prueba** | **Usuarios simulados solo en entornos de prueba/staging**; nunca en producción. |
| **Concepto (D-040)** | Mood como estado (vibra de 12, frase ≤ 60, música, apertura); sintonizar en lugar de conectar Invitado/Match; interés de doble ciego, coincidencia y contactos cifrados (F35). Retirados a backlog: imágenes y vídeo del mood, guardados, Match espejo, anónimo, lista de conectados, expulsar, radio configurable y similitud ΔE2000+Jaccard. |

## 5. Requisitos funcionales

### API y datos (F60)
- **RF-01:** API HTTPS con versionado (`/v1`) para: autenticación y sesiones, perfil, mood (crear/editar/despublicar), presencia, descubrimiento y compañía, sintonías, intereses, coincidencias, contactos, bloqueos y reportes, ajustes, borrado de cuenta. Catálogo en `contrato-tecnico.md` §2 y `backend/openapi.yaml`.
- **RF-02:** **Autenticación propia**: verificación de identidad de Apple y Google (validación de tokens de identidad) y correo + contraseña con hash robusto; emite token de acceso corto y refresh token rotativo, revocables por dispositivo.
- **RF-03:** Base de datos relacional con índice por **celda** para consultas de cercanía; ninguna columna guarda latitud/longitud exactas (D-022).
- **RF-04:** **Presencia** efímera: el cliente envía su identificador de celda; se guarda con caducidad de 1 hora (D-022); al caducar o cerrar sesión, deja de aparecer.
- **RF-05:** **Consulta de cercanos:** dada la celda del usuario, devuelve hasta 100 personas (con el centro de su celda, vibra, familia, frase, música resumida, apertura, `compatibility` y `ring`) de las celdas dentro del **radio fijo de 500 m** (`gridDistance ≤ 4`, H3 res. 10), ordenadas por tramo de distancia (orden aleatorio estable dentro del tramo), excluyendo fantasmas, bloqueados mutuos, sin mood publicado, suspendidos y la propia persona (F20, F40). Incluye `companionship {same, similar}` (nivel 0), calculado sobre todas las personas visibles y sin contar al propio usuario ni a los fantasmas. Sin filtros por similitud ni radio configurable (D-040).
- **RF-06:** **Validación anti-trampas:** rechaza cambios de celda imposibles por velocidad entre actualizaciones (D-022) y limita la frecuencia de actualizaciones (p. ej. 1 por 15 s).
- **RF-07:** **Sintonías:** crear, terminar y consultar (`POST /connections {ownerId}`, `GET/DELETE /connections/current`); garantizar una sola sintonía activa por usuario, la regla de los 500 m al iniciar y las exclusiones de bloqueo (F30–F34, F40). Sin modos Invitado/Match, anónimo, lista de conectados, expulsión ni veto de 24 h (D-040).
- **RF-08:** **Tiempo real:** al editar un mood o cambiar la música "ahora suena", el servidor publica el cambio en el canal del mood y llega a todos los que sintonizan en < 2 s (p95). Los eventos incluyen: cambio de mood, mood despublicado, sintonía terminada y `mood.counter` (solo `listenersCount`, nunca lista). `match.created|updated|ended` se entregan únicamente a los dos participantes.
- **RF-09:** El canal soporta **reconexión automática** del cliente: al reconectar recibe el estado actual del mood, sin eventos duplicados ni perdidos (versión de estado por mood).
- **RF-10:** El servidor detecta **sockets** caídos (latido cada 30 s; sin latido en 90 s). La **sintonía (`Connection`) sobrevive 15 min sin socket** (D-033): si el cliente reabre dentro del plazo se restaura; pasado el plazo termina con `lost`. `listenersCount` no cuenta a quien lleva > 90 s sin socket. Detalle en `transversal/contrato-tecnico.md` §6.
- **RF-11:** **Almacenamiento del avatar** (única imagen de v1; las del mood se retiran en D-040): subida mediante URL firmada de un solo uso; el servidor elimina EXIF, redimensiona (512×512) y genera miniatura; se sirve por URL no listable y se borra al cambiarlo o borrar la cuenta (F01, F05). Sin almacenamiento de imágenes de mood.
- **RF-12:** **Moderación:** integra la moderación automática síncrona de la **frase** del mood y del nombre (≤ 5 s) y asíncrona del avatar (F43); registra reportes con instantánea, aplica la ocultación a los 3 reportes distintos y expone la cola de revisión (D-023). Los reportes desde una coincidencia aportan contexto (F35 §7). El proveedor automático se elige aquí (ver sección 14).
- **RF-13:** **Límites de uso** (rate limiting) por usuario y por IP en todas las rutas, con límites estrictos en acceso, reportes y actualizaciones de presencia.
- **RF-14:** **Borrado de cuenta** inmediato (F05): elimina o anonimiza datos según D-024, cierra sintonías y canales del usuario, termina sus coincidencias y borra sus intereses y **contactos cifrados**.
- **RF-15:** **Tareas programadas:** caducidad de presencia (cada 5 min); **caducidad de intereses (24 h) y de coincidencias (48 h), cada ≤ 5 min** y sin dejar estados caducados visibles más de 5 min (F35 §12); retirada de "ahora suena" sin renovación (10 min); cierre de sintonías sin socket tras 15 min (`lost`); limpieza de avatares huérfanos (24 h); borrado de metadatos de música (≤ 5 días tras desvincular); eliminación de datos de ubicación de logs (>24 h).
- **RF-16:** **Seguridad:** TLS obligatorio, secretos fuera del código, validación de entrada, autorización por recurso (nadie accede a datos de otros salvo lo que la API expone) y registros de auditoría de acciones de moderación.
- **RF-17:** **Observabilidad:** logs estructurados sin datos personales sensibles, métricas (latencia de API, latencia de propagación en tiempo real, conexiones activas, errores) y alertas básicas.
- **RF-18:** **Entornos:** desarrollo, staging y producción separados, con datos y credenciales independientes; despliegue reproducible desde el repositorio.
- **RF-19:** **Música:** el servidor guarda solo referencias a playlists/pistas y el estado "ahora suena" (sin audio ni contenido de terceros); **los tokens de Spotify no se almacenan en el servidor** (D-033). Metadatos como caché temporal con `expiresAt` (contrato §3). La música no interviene en la compatibilidad (D-035).

### Lista de acceso de la beta (F62)
- **RF-20:** Tabla de **correos aprobados** con estado (activo | revocado), fecha y nota. El registro (F01 RF-09) comprueba que el correo verificado esté activo en la lista; con Apple "Hide My Email" se usa el correo real entregado por Apple si lo hay, o el identificador de Apple previamente asociado por el administrador ❓.
- **RF-21:** Si el correo no está en la lista, el registro termina con "Beta cerrada" y se ofrece **solicitar acceso** (envía una solicitud con el correo a la bandeja del equipo, sin crear cuenta).
- **RF-22:** El administrador puede añadir, revocar y listar correos mediante una herramienta interna (línea de comandos o página protegida). Revocar cierra sesiones y despublica el mood del usuario.
- **RF-23:** Límite configurable de usuarios activos en la beta, fijado en **5 usuarios** (D-030): tope del modo desarrollo de Spotify verificado en el spike (D-020). El propietario de la app de Spotify cuenta como usuario si usa la app.
- **RF-24:** La lista se comprueba también en cada inicio de sesión para poder expulsar a alguien ya registrado.

### Datos simulados para pruebas (F62)
- **RF-25:** Un script crea en **staging/desarrollo** N personas simuladas con nombres, **vibras variadas (cubriendo las 4 familias, con repeticiones de vibra para producir `same` y `similar`)**, frases cortas y música opcional, ubicadas en celdas alrededor de un punto configurable, **con una parte de ellas en `openness=open`** (mínimo 30 %) para poder probar interés y coincidencia, y con presencia renovada automáticamente.
- **RF-26:** Los simulados pueden cambiar de vibra, de apertura y de música "ahora suena" cada pocos minutos para ejercitar el tiempo real; **sintonizar** con los testers para probar `listenersCount`; y los simulados `open` pueden **enviar interés de vuelta** al tester (con el comportamiento configurable: siempre, nunca o aleatorio) para crear coincidencias, elegir modo y terminar. Los contactos de los simulados son ficticios y marcados como tales.
- **RF-27:** Los usuarios simulados llevan una marca interna (`isSimulated = true`) y el servidor de **producción** rechaza crearlos y los excluye de toda consulta; una comprobación de arranque impide activar el generador en producción.
- **RF-28:** La app en pruebas permite fijar una ubicación de prueba (simulador de iOS) para visitar la zona de los simulados.

## 6. Flujos
**Mood en vivo:** el dueño edita → API valida y modera la frase → se guarda con nueva versión → se publica en el canal → quienes sintonizan reciben en < 2 s.
**Descubrimiento:** app calcula celda → actualiza presencia → consulta cercanos → servidor filtra, ordena y calcula compatibilidad y compañía → respuesta con tramos.
**Interés y coincidencia:** `POST /interests` → `pending` (la otra parte no recibe nada) o `matched` (se crea la coincidencia, `match.created` y push "coincidencia creada" a ambos) → cada uno elige modo → acuerdo → `reveal` + push "acuerdo alcanzado".
**Alta en beta:** correo → comprobación de lista → cuenta o "Beta cerrada" → solicitud de acceso.
**Pruebas:** generar simulados en staging → abrir app con ubicación simulada → ver mapa poblado y compañía → sintonizar con un simulado → enviar interés a un simulado `open` → coincidencia.

## 7. Reglas y casos límite
- Dos ediciones simultáneas del mismo mood: la segunda recibe `409 version_conflict` (`If-Match`); el cliente recarga y reintenta.
- Un cliente sin red al editar: conserva el borrador local (F10) y **no publica solo**; el usuario publica al volver la red.
- Si el canal en tiempo real cae, el cliente sigue mostrando el último estado y reintenta; a los 90 s sin latido se desconecta (RF-10).
- Una celda con más de 100 personas devuelve las 100 más cercanas por tramo; el resto no aparece.
- Revocar la beta a un usuario con sintonía activa termina esa sintonía y las de quienes sintonizan con él; despublica su mood, retira sus intereses y termina sus coincidencias.
- Los simulados nunca cuentan para el límite de beta.
- Los simulados no cuentan en la compañía ni en `/nearby` en producción; en staging sí.

## 8. Datos (visión del modelo; detalle en `transversal/modelo-de-datos.md`)
`User`, `Entity`, `Mood` (vibe, family, phrase, openness, music), `Presence` (cell, expiresAt), `Connection` (sintonía), `Interest`, `Match`, `MatchChoice`, `Contact` (cifrado), `Block`, `Report`, `ModerationDecision`, `SpotifyLink`, `Session`/`RefreshToken`, `AllowlistEntry` (`email`, `status`, `note`, `createdAt`), `AccessRequest` (`email`, `createdAt`, `status`).

## 9. Privacidad y seguridad
- La posición exacta nunca llega al servidor (D-022); la celda se guarda con caducidad de 1 h y se elimina de logs en < 24 h.
- Acceso de personal a datos de usuarios solo para moderación y soporte, con registro de auditoría.
- Datos cifrados en tránsito y, para tokens, secretos y **contactos (cifrado a nivel de campo, clave en `CONTACTS_ENCRYPTION_KEY`)**, en reposo; los valores de contactos nunca aparecen en logs, analítica, reportes ni copias en claro.
- El doble ciego es una garantía de privacidad: la otra persona nunca recibe dato alguno de un interés que no es mutuo.
- Copias de seguridad sin datos de presencia.
- Cumplimiento RGPD: ubicación de los datos en región UE ❓, contrato de encargado con el proveedor de infraestructura.

## 10. Requisitos no funcionales
- **Propagación de mood a quienes sintonizan:** p95 < 2 s, p99 < 4 s.
- **Creación de coincidencia visible para ambos:** < 5 s con red (F35 §12).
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
- [ ] Dado un correo fuera de la lista, cuando intenta registrarse, entonces recibe "Beta cerrada" y puede solicitar acceso.
- [ ] Dado un correo revocado, cuando tiene sesión activa, entonces su sesión se cierra y su mood se despublica.
- [ ] Dado el entorno de producción, cuando se intenta ejecutar el generador de simulados, entonces falla y no se crea ningún dato.
- [ ] Dado staging con 20 simulados, entonces el mapa muestra a las personas simuladas dentro de los 500 m con vibras de varias familias, al menos 6 están en `open`, y puedo sintonizar con una y enviar interés a otra compatible.
- [ ] Dado un interés mutuo, entonces nace la coincidencia, ambos reciben `match.created` y un push sin nombres, y nadie más puede leerla.
- [ ] Dado un interés sin respuesta, entonces a las 24 h (± 5 min) caduca en silencio; y una coincidencia sin acuerdo caduca a las 48 h (± 5 min).
- [ ] Dados contactos guardados, entonces en la base de datos solo existen cifrados y no aparecen en logs.
- [ ] Dado el arranque sin `CONTACTS_ENCRYPTION_KEY`, entonces el servidor no arranca.
- [ ] Dado un usuario que borra su cuenta, entonces se eliminan sus datos (incluidos intereses, coincidencias y contactos) y se cierran sus canales en < 10 s.
- [ ] Dado el límite de beta alcanzado, entonces un correo aprobado nuevo no puede registrarse hasta liberar plaza.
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
**Resueltas (D-025):** backend propio; WebSocket por mood sintonizado; allowlist por correo; simulados solo en pruebas. **Resueltas (D-040):** contactos cifrados a nivel de campo con clave en variable de entorno; trabajos de caducidad de intereses y coincidencias cada ≤ 5 min; sin almacenamiento de imágenes de mood.

**Abiertas:**
- ❓ **Stack y alojamiento** (lenguaje, framework, base de datos, proveedor cloud, región UE). Decisión de arquitectura en `transversal/stack-y-arquitectura.md`. Requisitos mínimos: base relacional con índice por celda (cabe PostgreSQL), canal WebSocket con difusión entre instancias, almacenamiento de objetos, cola de tareas.
- ❓ **Proveedor de moderación automática** (con F43).
- ❓ **Apple "Hide My Email"** y la allowlist: ¿asociar el identificador de Apple tras el primer intento o aprobar por solicitud?
- ✅ **Límite de beta:** 5 usuarios (D-030). ❓ Ampliar exigirá organización y ≥ 250k MAU para el modo ampliado de Spotify, o un segundo proveedor de música.
- ❓ **Escalado más allá de la beta:** fuera del alcance de v1.

## 15. Criterios de éxito de la beta (00-vision §10) y cómo se miden
Con los 5 testers, en 2 semanas (los simulados de staging complementan, F62):
| Criterio de `00-vision` §10 | Cómo lo mide el backend |
|---|---|
| **≥ 80 %** publican un mood el primer día (< 10 s) | evento `mood_published` por usuario frente a `app_open`/alta; tiempo desde el alta hasta el primer `PUT /me/mood` |
| **≥ 10 sintonías** reales | conexiones (`Connection`) creadas entre usuarios no simulados (`isSimulated=false` en ambos); los simulados se cuentan aparte |
| **≥ 1 coincidencia completa** | `Match` con `status=agreed` entre dos testers reales (o con un simulado en staging, marcado como tal) |
| **p95 < 2 s** de propagación del mood a quien sintoniza | métrica de latencia de propagación (RF-17) y evento `propagation_latency` |
| **Cero incidentes de privacidad** (nunca posición exacta, ni contacto sin doble aceptación, ni se rompe fantasma o bloqueo) | pruebas automáticas de autorización (contacto solo en `reveal`; coincidencia solo para participantes; `nearby` sin `lat/lng` exactas; fantasma/bloqueo excluyen), auditoría de logs sin contactos ni celdas > 24 h; es un **requisito**, no un objetivo |
La beta usa el generador de simulados solo en staging (RF-25..RF-27); en producción los cinco testers no ven simulados.

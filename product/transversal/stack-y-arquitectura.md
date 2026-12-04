# Stack y arquitectura (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 · **Decisiones:** D-027, D-039, D-040 (nuevo concepto: sin imágenes de mood ni YouTube; contactos cifrados; trabajos de caducidad de F35), D-041 (doble ciego con coincidencias retrasadas, archivo de `agreed`, retenciones, adaptador de moderación de texto y trabajos nuevos) y **D-042** (ronda 4: veto de oyente, `GET /config`, cupo de 3 por espera, `proximity` instantánea, trabajos y variables que faltaban, `TIME_SCALE`)

## 1. Resumen
App iOS nativa (SwiftUI) + backend propio en Go con PostgreSQL, WebSocket para tiempo real y almacenamiento de objetos, alojado en un PaaS de la UE. Integraciones: Spotify (música), Sign in with Apple, Google Sign-In, APNs y un proveedor de moderación automática de texto (frase y nombre) y del avatar. **YouTube se retira en D-040** (backlog).

## 2. Decisiones de stack
| Capa | Elección | Motivo |
|---|---|---|
| App iOS | **Swift + SwiftUI, iOS 17+**, Swift Concurrency, MapKit, CoreLocation | Declarativo, mapa nativo, cubre la mayoría de iPhones activos |
| Arquitectura app | MVVM con `@Observable`, módulos por feature, capa de red y de dominio separadas | Reproducible por agentes y testeable |
| Backend | **Go** (API HTTP + WebSocket) | Muchas conexiones concurrentes con poco coste |
| Base de datos | **PostgreSQL** (índices por celda, TTL por tarea) | Relacional, consultas por celda sin PostGIS |
| Difusión en tiempo real | Redis Pub/Sub (entre instancias) ❓ o `LISTEN/NOTIFY` de Postgres | Escala a varias instancias; con una sola basta Postgres |
| Almacenamiento de imágenes | Almacenamiento de objetos compatible S3 en la UE, **solo para el avatar** (D-040: el mood ya no tiene imágenes); variables `S3_*` (contrato §12); huérfanas a las 24 h | URLs firmadas, borrado por prefijo |
| Correo transaccional | Proveedor por API (variables `MAIL_*`, contrato §12) para códigos de 6 dígitos y avisos `warn`; en desarrollo y pruebas, adaptador local que escribe en el log | D-042 |
| Cifrado de contactos | AES-256-GCM a nivel de campo en la aplicación; clave en la variable de entorno `CONTACTS_ENCRYPTION_KEY` (sin valor en el repositorio) | Datos personales sensibles de F35; contrato §16.4 |
| Hosting | **PaaS en región UE** (Fly.io, Railway o Render; elegir al desplegar) | Despliegue simple y barato para 5 usuarios |
| Autenticación | Propia: verificación de tokens de Apple/Google + correo/contraseña (argon2id), tokens JWT cortos + refresh rotativo | D-025 |
| Moderación | Interfaz **`TextModerator` con adaptador** (frase y nombre): lista local + clasificador del proveedor; **stub local** (lista de términos, determinista) en desarrollo, pruebas y staging. Imagen (avatar): API de terceros, asíncrona (proveedor por decidir) | D-023, D-040, D-041 |
| Notificaciones | APNs (F51, Should): solo "coincidencia creada" (a ambos a la vez) y "acuerdo alcanzado" (primer revelado), sin nombres; `userInfo {type, matchId}` y enlace `mood://match/{id}`; silencio 23:00–08:00 con liberación a las 08:00 y tope de 10/día (D-040, D-041) | |
| Observabilidad | Logs estructurados, métricas Prometheus-compatibles, alertas básicas, registro de errores | F61 |
| CI/CD | Pipeline que compila, prueba y despliega staging; producción manual | RF-18 de F60 |

## 3. Componentes
```
iPhone (SwiftUI)
 ├─ Location (celda H3 res. 10, ~66 m de arista, calculada en el dispositivo; radio fijo 500 m)
 ├─ Network: REST /v1  +  WebSocket /v1/ws
 └─ Music: MusicProvider (SpotifyProvider)  ──►  Spotify (OAuth PKCE, Web API / App Remote)

Backend (Go, sin estado)
 ├─ API REST: auth, perfil, mood (vibra), presencia, descubrimiento y compañía, sintonías, intereses, coincidencias, contactos, bloqueos, reportes, ajustes
 ├─ Hub WebSocket: un canal por mood (oyentes/observadores; el contador `mood.counter` solo va al dueño) y un canal de usuario para `match.*`; un solo socket por usuario (el segundo dispositivo cierra el anterior con 4001 y la sintonía continúa); difusión entre instancias
 ├─ Jobs (contrato §16.2): **coincidencias retrasadas** (cada ≤ 1 min, retraso aleatorio 1–10 min fijado una vez, revalidación de F35 §4; el cupo de 3 y la falta de presencia se **reintentan en cada pasada**), caducidad de presencia, de intereses (24 h) y de coincidencias (48 h) cada ≤ 5 min, **archivo de `agreed` a los 7 días**, **fin de suspensión y de exclusión F35**, **liberación de pushes retenidos a las 08:00**, **caducidad de la playlist (24 h)** y retirada de "ahora suena" (10 min), sintonías perdidas (15 min sin socket) y **fuera de radio (2 h)**, **purga de retenciones** (intereses 8 días, coincidencias 30 días, `nearby_seen`, `pending_registrations`), limpieza de avatares huérfanos (24 h) y de logs de celdas, **borrado de avatar tras `DELETE /me`**, borrado de metadatos de música (≤ 5 días), **purga de analítica (90 días)**, **veto de oyente (30 días)**, retirada de `now_playing` (≤ 1 min) y revisión de contenido dudoso
 ├─ Moderación: cliente al proveedor (frase, nombre, avatar) + cola de revisión humana
 ├─ Cifrado de campos: contactos de F35 (AES-256-GCM, clave por variable de entorno)
 └─ PostgreSQL · Redis (opcional) · Almacenamiento de objetos (avatares)
```

## 4. Contratos clave
> **Superado por `contrato-tecnico.md` y `backend/openapi.yaml`:** los nombres y formas de mensajes de esta sección son orientativos; manda el contrato (D-039).
- **REST** versionado `/v1`; JSON; errores `{code, message}`; paginación por cursor; tiempos en UTC ISO-8601.
- **WebSocket** `/v1/ws`: autenticado con el token de acceso; mensajes `{type, userId, version, …}`. Tipos: `mood.updated`, `mood.unpublished`, `connection.ended`, `mood.counter {listenersCount}` (**solo al dueño**, ≤ 1/min), `connection.ended {reason}` (al oyente solo `ended` u `owner_unpublished`), `match.created|updated|ended` (solo participantes), `ping/pong`. Tras un cierre 4001 el cliente no se reconecta solo; reintentos 1, 2, 4, 8, 15, 30 s. La versión por mood permite reanudar sin duplicados. Retirado `owner.counters` con lista.
- **Descubrimiento:** `PUT /v1/presence {cell}` y `GET /v1/nearby?limit=` (tope total de 100, **sin cursor**; `truncated`) → personas con `ring`, `center` (celda difuminada), vibra, `compatibility` y la compañía agregada `companionship {same, similar}`; sin coordenadas exactas. **`GET /v1/config`** → `{termsVersion, termsUrl, privacyUrl}` (sin autenticación).
- **F35:** `POST /v1/interests` (siempre `pending`), `GET /v1/me/matches`, `PUT /v1/me/matches/{id}/choice`, `GET/PUT /v1/me/contacts`… (contrato §16). **Otros:** `POST /v1/me/mood/listeners/cut` (crea vetos de oyente de 30 días), `POST /v1/me/auth-providers`. `POST /interests` y `POST /connections` exigen `nearby_seen` y siguen un orden de errores uniforme (contrato §5.1).
- **Celdas:** H3 resolución 10 calculadas en el dispositivo (D-039; `contrato-tecnico.md` §4); radio fijo de 500 m.
- **MusicProvider (app):** `connect()`, `disconnect()`, `nowPlaying()`, `playlist(id)`, `play(context)`, `pause()`, `capabilities`; implementación Spotify; futura Apple Music (F15 sección 8).

## 5. Seguridad
TLS en todo; tokens en Keychain; secretos como variables de entorno del PaaS (incluida `CONTACTS_ENCRYPTION_KEY`); rate limiting; validación de entrada; autorización por recurso (una coincidencia solo la lee quien participa; `listenersCount` solo el dueño; `GET /moods/{id}` solo con `nearby_seen` vigente o sintonía); **contactos cifrados a nivel de campo y nunca en logs ni copias en claro**; los tokens de Spotify viven solo en el dispositivo (D-033); datos en la UE; copias sin presencia; auditoría de acciones de moderación; el personal de moderación no ve el valor de los contactos.

## 6. Entornos
| Entorno | Uso | Datos |
|---|---|---|
| Desarrollo | Local (Docker Compose: API, Postgres, Redis) | Simulados |
| Staging | Pruebas y beta técnica | Simulados (**vibras variadas, repartidas por las 4 familias, y varias personas `open`** para ejercitar compatibilidad, interés y coincidencia, F60 RF-25) + testers de prueba. Admite **`TIME_SCALE`** (acelera todas las caducidades: 24 h, 48 h, 7 d, 30 d, 2 h), `INTEREST_TTL` (mínimo 15 min) y `MATCH_TTL` (en producción el servidor no arranca si `TIME_SCALE ≠ 1` o si están definidas) y simulados que pueden **reportar, bloquear y activar fantasma solo en staging** (F60 RF-26) |
| Producción | Beta cerrada de 5 usuarios | Reales, sin simulados |

## 7. Rendimiento y capacidad v1
100 usuarios simultáneos, 200 conexiones WebSocket, p95 < 2 s en propagación, p95 < 500 ms en consulta de cercanos. Una instancia es suficiente; el diseño permite varias.

## 8. Riesgos técnicos
- Mecanismo de reproducción de Spotify: resuelto en D-035 (App Remote primero, Web API de apoyo).
- Masa crítica: con 5 testers la compatibilidad y las coincidencias solo se ejercitan con simulados en staging.
- Seguridad y legal de encuentros (contactos entre desconocidos, política de Apple, edad 18+) → revisión previa al lanzamiento público (F35 §7).
- Reproducción en segundo plano y bloqueo de pantalla de Spotify → spike.
- Latencia del canal en redes móviles inestables → reconexión y versionado.
- Revisión de App Store (UGC, ubicación, Sign in with Apple, apps de encuentros) → cumplimiento 1.2, 4.8, 5.1 y política de encuentros.

## 9. Preguntas abiertas
- ❓ Redis o `LISTEN/NOTIFY` para difusión.
- ❓ Proveedor de PaaS concreto y almacenamiento de objetos (solo avatares).
- ❓ Gestión y rotación de `CONTACTS_ENCRYPTION_KEY` (un único valor por entorno en la beta; KMS del PaaS más adelante).
- ✅ Algoritmo de celdas: H3 res. 10 (D-039).
- ❓ Proveedor de moderación automática (el adaptador `TextModerator` y el stub local ya están definidos; falta elegir proveedor).
- ❓ Estructura exacta del repositorio (monorepo app + backend recomendado).
- ✅ Variables nuevas (D-041, D-042): `ADMIN_BOOTSTRAP_EMAIL` (primer admin, sin valor real), `TERMS_VERSION`, `TERMS_URL`, `PRIVACY_URL`, `S3_*`, `MAIL_*`, `APPLE_CLIENT_ID`, `GOOGLE_CLIENT_ID`, `APNS_KEY_ID`/`APNS_TEAM_ID`/`APNS_TOPIC`, `TIME_SCALE` e `INTEREST_TTL`/`MATCH_TTL` (solo staging); ver contrato §12. CLI interna `moodctl` (allowlist, solicitudes de acceso, roles, reponer suspensión).
- ❓ URLs reales de términos y política (placeholders hasta registrar el dominio).

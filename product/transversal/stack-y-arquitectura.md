# Stack y arquitectura (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-03 · **Decisión:** D-027

## 1. Resumen
App iOS nativa (SwiftUI) + backend propio en Go con PostgreSQL, WebSocket para tiempo real y almacenamiento de objetos, alojado en un PaaS de la UE. Integraciones: Spotify (música), YouTube (enlaces de vídeo), Sign in with Apple, Google Sign-In, APNs y un proveedor de moderación automática.

## 2. Decisiones de stack
| Capa | Elección | Motivo |
|---|---|---|
| App iOS | **Swift + SwiftUI, iOS 17+**, Swift Concurrency, MapKit, CoreLocation | Declarativo, mapa nativo, cubre la mayoría de iPhones activos |
| Arquitectura app | MVVM con `@Observable`, módulos por feature, capa de red y de dominio separadas | Reproducible por agentes y testeable |
| Backend | **Go** (API HTTP + WebSocket) | Muchas conexiones concurrentes con poco coste |
| Base de datos | **PostgreSQL** (índices por celda, TTL por tarea) | Relacional, consultas por celda sin PostGIS |
| Difusión en tiempo real | Redis Pub/Sub (entre instancias) ❓ o `LISTEN/NOTIFY` de Postgres | Escala a varias instancias; con una sola basta Postgres |
| Almacenamiento de imágenes | Almacenamiento de objetos compatible S3 en la UE | URLs firmadas, borrado por prefijo |
| Hosting | **PaaS en región UE** (Fly.io, Railway o Render; elegir al desplegar) | Despliegue simple y barato para 5 usuarios |
| Autenticación | Propia: verificación de tokens de Apple/Google + correo/contraseña (argon2id), tokens JWT cortos + refresh rotativo | D-025 |
| Moderación | API de moderación de texto e imagen de terceros (proveedor por decidir) | D-023 |
| Notificaciones | APNs (F51, Should) | |
| Observabilidad | Logs estructurados, métricas Prometheus-compatibles, alertas básicas, registro de errores | F61 |
| CI/CD | Pipeline que compila, prueba y despliega staging; producción manual | RF-18 de F60 |

## 3. Componentes
```
iPhone (SwiftUI)
 ├─ Location (celda H3 res. 10, ~120 m, calculada en el dispositivo)
 ├─ Network: REST /v1  +  WebSocket /v1/ws
 ├─ Music: MusicProvider (SpotifyProvider)  ──►  Spotify (OAuth PKCE, Web API / App Remote)
 └─ Video: reproductor incrustado de YouTube (enlace)

Backend (Go, sin estado)
 ├─ API REST: auth, perfil, mood, presencia, descubrimiento, conexiones, bloqueos, reportes, ajustes
 ├─ Hub WebSocket: un canal por mood; difusión entre instancias
 ├─ Jobs: caducidad de presencia, limpieza de imágenes y logs, cierre de conexiones inactivas
 ├─ Moderación: cliente al proveedor + cola de revisión humana
 └─ PostgreSQL · Redis (opcional) · Almacenamiento de objetos
```

## 4. Contratos clave
> **Superado por `contrato-tecnico.md` y `backend/openapi.yaml`:** los nombres y formas de mensajes de esta sección son orientativos; manda el contrato (D-039).
- **REST** versionado `/v1`; JSON; errores `{code, message}`; paginación por cursor; tiempos en UTC ISO-8601.
- **WebSocket** `/v1/ws`: autenticado con el token de acceso; mensajes `{type, moodId, version, payload}`. Tipos: `mood.updated`, `mood.unpublished`, `connection.ended`, `owner.counters`, `ping/pong`. La versión por mood permite reanudar sin duplicados.
- **Descubrimiento:** `POST /v1/presence {cell}` y `GET /v1/nearby` → lista con tramo de distancia, sin coordenadas.
- **Celdas:** H3 resolución 10 (~120 m) calculadas en el dispositivo (D-039; `contrato-tecnico.md` §4).
- **MusicProvider (app):** `connect()`, `disconnect()`, `nowPlaying()`, `playlist(id)`, `play(context)`, `pause()`, `capabilities`; implementación Spotify; futura Apple Music (F15 sección 8).

## 5. Seguridad
TLS en todo; tokens en Keychain; secretos como variables de entorno del PaaS; rate limiting; validación de entrada; autorización por recurso; tokens de Spotify cifrados en reposo; datos en la UE; copias sin presencia; auditoría de acciones de moderación.

## 6. Entornos
| Entorno | Uso | Datos |
|---|---|---|
| Desarrollo | Local (Docker Compose: API, Postgres, Redis) | Simulados |
| Staging | Pruebas y beta técnica | Simulados + testers de prueba |
| Producción | Beta cerrada de 5 usuarios | Reales, sin simulados |

## 7. Rendimiento y capacidad v1
100 usuarios simultáneos, 200 conexiones WebSocket, p95 < 2 s en propagación, p95 < 500 ms en consulta de cercanos. Una instancia es suficiente; el diseño permite varias.

## 8. Riesgos técnicos
- Mecanismo de reproducción de Spotify (Web API vs App Remote) → spike D-020.
- Reproducción en segundo plano y bloqueo de pantalla de Spotify → spike.
- Latencia del canal en redes móviles inestables → reconexión y versionado.
- Revisión de App Store (UGC, ubicación, Sign in with Apple) → cumplimiento 1.2, 4.8, 5.1.

## 9. Preguntas abiertas
- ❓ Redis o `LISTEN/NOTIFY` para difusión.
- ❓ Proveedor de PaaS concreto y almacenamiento de objetos.
- ✅ Algoritmo de celdas: H3 res. 10 (D-039).
- ❓ Proveedor de moderación automática.
- ❓ Estructura exacta del repositorio (monorepo app + backend recomendado).

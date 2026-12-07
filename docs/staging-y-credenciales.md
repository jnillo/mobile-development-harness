# Staging y credenciales pendientes

Estado a 2026-12-07. Apps y backend en repos privados: `jnillo/mood-backend`, `jnillo/mood-ios`, `jnillo/mood-android` (D-043, D-044).

## Staging (Fly.io, `mood-backend-staging`)
- Desplegado con migraciones 0001–0006. `TIME_SCALE=24`: el mood dura 1 h (D-046), la coincidencia 2 h.
- Despliegue: `fly deploy -a mood-backend-staging --depot=false` (el builder Depot falla por TLS en esta red; con `SSL_CERT_FILE` apuntando a los certificados del sistema). El builder remoto se recrea solo y conviene destruirlo después (volumen de 50 GB).
- Lista de acceso: `fly ssh console -a mood-backend-staging -C "/moodctl allowlist add correo"`.
- Coste estimado ≈ 5,5 USD/mes (app, Postgres de 1 GB, 2 volúmenes). Avisar > 5, parar en 10.

## Credenciales que faltan (las pega la persona, nunca van al repo)
| Qué | Dónde se configura | Efecto si falta |
|---|---|---|
| APNs: clave `.p8`, Key ID, Team ID | Fly secrets `APNS_KEY`, `APNS_KEY_ID`, `APNS_TEAM_ID` | push iOS solo en log |
| FCM: cuenta de servicio | Fly secret `FCM_SERVICE_ACCOUNT` y 4 `FIREBASE_*` en la app Android | push Android solo en log |
| Google Sign-In: IDs web/iOS, SHA-1 de Android | `GOOGLE_*` en `project.yml` (iOS), `local.properties` (Android), `GOOGLE_CLIENT_ID` (el ID web) en el backend | botón de Google oculto |
| Google Maps | `MAPS_API_KEY` (Android) | mapa de Android sin tiles |
| Spotify (opcional, D-045) | `SPOTIFY_CLIENT_ID` + redirect `mood://spotify-callback` | «ahora suena» y playlists ocultos; el enlace funciona igual |

## Sin verificar
Nada se ha probado en dispositivo ni con credenciales reales (Google, Firebase, APNs, Maps, Spotify). La UI de Android no se ha visto en emulador.

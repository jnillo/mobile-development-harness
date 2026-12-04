# Spike de Spotify (D-020) — informe y protocolo

- **Estado:** parte documental **completada** (2026-12-03); parte con iPhone **parcial** (4-dic-2026, §3b; resuelve D-035). **Última actualización:** 2026-12-04 (D-042). **Pruebas pendientes:** ver §3c.
- **Nota D-040:** el mood ya no incluye imágenes ni vídeo (F14 aplazada, D-040), así que las menciones al mood con imágenes y vídeo de YouTube (§2.1 y similares) son **históricas**; el riesgo III.5/III.6 queda reducido a no sincronizar la música con medios visuales (la vibra es color + icono). Las tablas de §3 y §4 son históricas: manda §3b y D-035.
- **Nota D-042 §11:** las pruebas deben usar el scope `user-read-private`; se reproduce `contextUri ?? uri`; `uri` de un mood de Spotify es solo playlist o pista (el álbum va en `contextUri`); "ahora suena" caduca a los 10 min. Las pruebas **A3** y **C3** siguen pendientes.
- Responde a las 6 preguntas de `features/F15-musica-spotify.md` §11. Fuentes: documentación oficial de Spotify leída el 2026-12-03 (URLs al final).

## 1. Hallazgos verificados en la documentación

### Corrección importante a D-026
| Lo que se creía | Lo que dice la documentación |
|---|---|
| El modo desarrollo sube a **25 usuarios** en julio de 2026 | **Falso.** Julio de 2026 sube a 25 los **Client IDs por desarrollador**, no los usuarios. El límite sigue en **5 usuarios** por app nueva. Las apps anteriores a feb-2026 conservan lo que tenían. |
| Modo ampliado: "~250k MAU, no confirmado" | **Confirmado oficialmente:** exige ser una **organización** (no individuos desde 15-may-2025), servicio ya lanzado, **≥ 250 000 MAU**, mercados clave, viabilidad comercial. Revisión de hasta 6 semanas. |
→ Un desarrollador individual **no puede obtener el modo ampliado**. La beta de **10 usuarios no cabe** en una app en modo desarrollo (máx. 5). Ver §4.

### Web API (reproducción)
- `PUT /me/player/play`: scope `user-modify-playback-state`; **solo Premium**; `context_uri` admite **álbumes, artistas y playlists**; `offset` solo con álbum o playlist; sin `device_id` usa el dispositivo activo. La página no documenta qué ocurre si no hay dispositivo activo (hay que probarlo). El orden de ejecución con otros endpoints del Player no está garantizado.
- Siguen disponibles tras la migración de feb-2026: reproducción, pausa, cola, `currently-playing`, dispositivos.
- `GET /playlists/{id}/items` solo para playlists **propias o colaborativas**; el campo `tracks` pasa a `items` (confirma D-019).
- Búsqueda: máx. 10 resultados (por defecto 5).
- Modo desarrollo: el **propietario de la app** debe tener Premium; cada usuario debe estar en la lista de permitidos (si no, 403); cuota por cuenta de desarrollador (429 `QUOTA_EXCEEDED`).

### iOS App Remote
- Requiere **dispositivo físico** con la **app de Spotify instalada**; **no funciona en el simulador**.
- Reproducción bajo demanda: **Premium**; usuarios Free: solo aleatoria.
- Ejemplo oficial con una **pista**; **no documenta** iniciar una playlist o un álbum concreto (hay que probarlo).
- Ciclo de vida: Spotify **recomienda desconectar App Remote cuando la app queda inactiva** y reconectar al activarse; no dice qué pasa con la pantalla bloqueada. "Hace falta un cambio de app para reanudar si el usuario pausa."
- Suscripción a estado del reproductor mediante `playerAPI.subscribe(toPlayerState:)`.
- Autorización: SPTConfiguration + esquema `spotify`; autorización sin conexión válida 24 h.

### Condiciones de uso (Developer Terms v10 y Policy, 15-may-2025)
- **Almacenamiento:** no guardar contenido de Spotify ni crear bases de datos con él, salvo lo **"estrictamente necesario"**; solo caché **temporal** de metadatos y carátulas; no almacenar indefinidamente; mantener los datos actualizados y borrar los antiguos. Al desconectar un usuario, borrar sus datos personales en **5 días**. No se aclara si guardar IDs y nombres de pistas del mood cuenta como necesario.
- **Atribución:** marcar el contenido como proporcionado por Spotify (Spotify Marks); **enlace de vuelta** a la playlist/álbum en Spotify junto a metadatos y carátulas; no reproducir sin mostrar carátula y metadatos; el nombre de la app no debe empezar por "Spot".
- **Prohibiciones relevantes:** streaming solo para Premium; no comercial (ni ventas, comercio ni anuncios); **no sincronizar grabaciones con medios visuales** (III.6); **no integrar con contenido de otro servicio** (III.5); no analizar el contenido para perfiles o métricas (III.13); no entrenar modelos con él; no mezclar audio; facilitar desconectar la cuenta.

## 2. Riesgos de producto nuevos
1. *(Histórico: imágenes y vídeo retirados por D-040; hoy basta no sincronizar música con medios visuales.)* **III.6 (sincronizar audio con medios visuales)** y **III.5 (mezclar con otro servicio)**: el mood combina música de Spotify con imágenes, colores y **vídeo de YouTube**. Si el vídeo o las imágenes se muestran *a la vez* que suena la playlist, podría interpretarse como sincronización con medio visual. Requiere **revisión legal** (R3) y, como mitigación, **no reproducir el vídeo de YouTube mientras suena la música** (o silenciarlo) y no sincronizar.
2. **Almacenamiento de metadatos (F15 §10, `MoodMusic`):** guardar título, artista y carátula en nuestro servidor debe limitarse a lo estrictamente necesario, temporal y borrable; mejor **no persistir** y pedirlos en el momento (más latencia).
3. **Analítica sobre música (F61; F24 retirada por D-040):** III.13 prohíbe analizar contenido de Spotify; no usar música para similitud ni métricas (refuerza D-029: similitud solo por color y título).
4. **Beta:** tope duro de **5 usuarios** y propietario con Premium.

## 3. Preguntas del spike — estado (HISTÓRICO: tabla del 3-dic; actualizada por §3b y D-035)
| # | Pregunta | Estado | Respuesta |
|---|---|---|---|
| 1 | ¿Web API inicia una playlist y cómo se activa un dispositivo? | Parcial | Sí, `context_uri` con playlists/álbumes, solo Premium y con dispositivo; **sin dispositivo activo falla (404); no despierta Spotify** (§3b) |
| 2 | ¿App Remote inicia una playlist concreta? | **Resuelta** | Sí, también ajenas, álbumes y pistas (§3b) |
| 3 | ¿Suena con pantalla bloqueada o en segundo plano? | **Pendiente (A3)** | Desconexión y reconexión probadas (B2); la pantalla bloqueada **no se ha probado** (§3c) |
| 4 | ¿Fiabilidad y frecuencia de leer "ahora suena"? | Resuelta en parte (C1, B3) | `currently-playing` cada 2 y ~10 s sin 429; App Remote por suscripción (5-6 eventos por cambio). **Latencia de cambio de pista sin medir** (§3c) |
| 5 | ¿Scopes? | Resuelta | `user-modify-playback-state`, `user-read-playback-state`, `user-read-currently-playing`, `playlist-read-private`, `playlist-read-collaborative` y **`user-read-private`** (necesario para `isPremium`; D-042 §11; todos en modo desarrollo; confirmar al probar). Si falta el scope (sesión anterior), la app marca `reconnect_required` en local y pide reconectar |
| 6 | ¿Guardar metadatos en el backend? | Resuelta con reservas | Solo lo estrictamente necesario, temporal y borrable; ver §2.2 |

## 3b. Resultados en iPhone (4-dic-2026, cuenta Premium, ES)
| Prueba | Resultado | Detalle |
|---|---|---|
| Login PKCE | OK | Primer intento KO (`WebAuthenticationSession error 3`, cancelado al volver de la app); el segundo OK. `GET /me` 200 en ~1 s, `product=premium`. |
| A1 Web API play, **sin dispositivo activo** | KO | 404 `NO_ACTIVE_DEVICE` (118 ms). |
| A1 Web API play, **Spotify ya activo** en el iPhone | OK | 204 en 184 ms; `context` = playlist propia. |
| A2 transfer / `device_id` | Parcial | Con el iPhone inactivo: 404 (no aparece activo en `devices`; solo un Mac inactivo). Con el iPhone activo: 204 en 161 ms. La Web API **no despierta** Spotify. |
| B1 App Remote: álbum, pista, playlist propia/ajena | OK | 24-30 ms por orden; suena cada una. La **playlist ajena** (`02TV8…`) suena y `currently-playing` devuelve su `context`. |
| B2 desconectar al quedar inactiva y reconectar | OK | `disconnect` correcto; `authorizeAndPlay` reconecta en ~1 s, sin pedir nada. Con Spotify cerrado, la reconexión lo abre. |
| B3 suscripción de estado | OK | Llega pista, artista, pausa y posición; **5-6 eventos por cambio** (hay que deduplicar). Artista vacío en una pista (por revisar). |
| C1 `currently-playing` cada 2 s y cada ~10 s | OK | 200 en 120-210 ms, sin 429 en ~25 s; 204 si no suena nada. Retraso hasta ver un cambio: no medido. |
| C2 playlist ajena: reproducir | OK | Web API 204 con dispositivo activo; App Remote OK. |
| C2 playlist ajena: leer pistas | KO esperado | `GET /playlists/{id}/items` 403 `Forbidden`. |
| A3 bloqueo de pantalla; C3 cuenta Free | **No probados** | Pendientes. |

**Conclusión:** App Remote es el mecanismo principal (arranca aunque Spotify esté cerrado, reproduce cualquier playlist/álbum/pista y emite el estado). La Web API queda como complemento ligero (lectura de "ahora suena" y reproducción cuando ya hay un dispositivo activo). Ver D-035.

## 3c. Pruebas pendientes (a 2026-12-04)
| Prueba | Qué falta | Por qué importa |
|---|---|---|
| **A3** pantalla bloqueada | Con música sonando, bloquear y cambiar de app: ¿sigue? ¿se cambia de playlist sin abrir Spotify? | Define F32 en segundo plano y si el mood sigue sonando |
| **B2** segundo plano real | Mantener la conexión de App Remote al pasar a segundo plano (solo probado desconectar/reconectar al volver) | Ciclo de vida de la máquina de reproducción |
| **C3** cuenta Free | Confirmar que no inicia reproducción bajo demanda (usuarios Free: solo aleatoria) | Mensaje y estado "no se puede oír" (D-009) |
| **Latencia de cambio de pista** | Medir el retraso hasta ver el cambio en `currently-playing` y en la suscripción de App Remote; artista vacío en una pista | Fiabilidad del "ahora suena" (`PUT /me/mood/music`, D-039) |
Requieren iPhone físico con Spotify; la cuenta Free necesita un segundo usuario permitido en la app (de los 5, D-030). Resultados a anotar aquí y en D-035.

## 4. Consecuencias y decisión (resuelta: beta de 5, D-030)
**Beta:** con una app en modo desarrollo solo caben **5 usuarios** (incluyendo al propietario si usa la app). Opciones:
1. **Volver a 5 usuarios** (recomendado, honesto con la política): se revierte D-026.
2. **Beta de 10 con Spotify solo para 5:** los otros 5 usan la app sin música Spotify (ven el resto del mood). Prueba el descubrimiento y la conexión, no la música.
3. **Varias apps (Client IDs) de Spotify para repartir usuarios:** Spotify permite ahora hasta 25 Client IDs por desarrollador, pero la cuota se cuenta **por cuenta de desarrollador**; parece una forma de eludir el límite de 5 y **no la recomiendo** sin consultar a Spotify.
4. **Adelantar un segundo proveedor (Apple Music/MusicKit)** para no depender del modo ampliado: cambia el alcance (D-008).
**Lanzamiento público con Spotify:** inviable para un individuo (modo ampliado exige organización y 250k MAU). Hay que decidirlo antes de invertir más en F15: seguir con Spotify solo en beta cerrada y plantear **Apple Music** para el lanzamiento (la abstracción `MusicProvider` ya está prevista).

## 5. Protocolo de la parte con dispositivo (30–60 min)
**Requisitos:** iPhone físico con Spotify instalado y sesión **Premium**; cuenta de desarrollador de Spotify con Premium (propietaria); app registrada en modo desarrollo con tu usuario en la lista; Xcode; esquema `spotify` en `LSApplicationQueriesSchemes`. Prototipo SwiftUI mínimo con dos botones por mecanismo.
**Pruebas:**
1. **A1** Web API: iniciar una playlist propia con `PUT /me/player/play {context_uri}` con Spotify abierto y reproduciendo. Anotar resultado.
2. **A2** Igual con Spotify **cerrado**/sin dispositivo activo: anotar el error y si `GET /me/player/devices` lista el iPhone; probar `transfer` y `device_id`.
3. **A3** Con A1 sonando, **bloquear pantalla** y cambiar a otra app: ¿sigue? ¿se puede cambiar la playlist desde la Web API sin abrir Spotify?
4. **B1** App Remote: conectar y reproducir una **playlist** (`play(uri:)`); también un álbum y una pista.
5. **B2** App Remote: al **bloquear pantalla** o pasar a segundo plano, ¿se mantiene la conexión? ¿puedo cambiar de playlist con la app en segundo plano?
6. **B3** App Remote: suscripción a estado del reproductor; latencia al cambiar de pista.
7. **C1** Web API `currently-playing`: sondear cada 2, 5 y 10 s; anotar cuotas (429) y retraso hasta ver el cambio.
8. **C2** Playlist de otro usuario (no propia): confirmar que no se obtiene el contenido pero sí se reproduce por `context_uri`.
9. **C3** Cuenta Free: confirmar que no inicia reproducción bajo demanda.
**Entregable:** tabla de resultados por prueba (OK/KO, tiempos, errores) y recomendación final: mecanismo (A, B o híbrido), scopes y ajustes a F15/F30.

## 6. Fuentes
- https://developer.spotify.com/documentation/web-api/reference/start-a-users-playback
- https://developer.spotify.com/documentation/web-api/concepts/quota-modes
- https://developer.spotify.com/documentation/web-api/tutorials/february-2026-migration-guide
- https://developer.spotify.com/documentation/web-api/references/changes/july-2026 (y feb, mar, may)
- https://developer.spotify.com/documentation/ios/getting-started, `/concepts/application-lifecycle`, `/tutorials/making-remote-calls`
- https://developer.spotify.com/terms y https://developer.spotify.com/policy

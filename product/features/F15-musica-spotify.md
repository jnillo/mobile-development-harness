# F15 — Elemento música (Spotify)

- **ID:** F15 (incluye la parte de música de F03, conexión con Spotify)
- **Estado:** Borrador, con **prueba técnica parcial** (sección 11) · ajustado a **D-040**
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04 (D-042: `uri` solo playlist/pista, `contextUri ?? uri`, scope `user-read-private`, sin `ProviderAccount`/`availability`)
- **Nota D-040:** la música es el elemento opcional del mood (F10). No hay vídeo en v1 (F14 aplazada), así que **ya no existe la exclusión música/vídeo**; se mantiene el resto de D-031. El oyente ahora **sintoniza** (F30) en lugar de conectarse como Invitado/Match, y la música **no interviene en la compatibilidad** (F35 §4).

> **Actualización D-045 / D-046 (2026-12-07) — manda sobre el resto de este documento donde haya contradicción:**
> - **Camino principal sin OAuth (D-045):** la persona pega un enlace de **canción o playlist** de Spotify; la app saca título y portada con el **oEmbed público** (sin artista) y publica `kind=playlist` o `kind=track`. El servidor no llama a Spotify. El oyente **abre el enlace en su propio Spotify** («Abrir en Spotify»); no se usa App Remote ni el SDK (descartado: licencia, Premium y cupo).
> - **La conexión con Spotify (OAuth/PKCE) es opcional** y solo habilita «ahora suena» y «mis playlists». En la beta se despliega **sin `SPOTIFY_CLIENT_ID`** (oculto) por el tope de 5 usuarios del modo desarrollo. Las secciones RF-01 a RF-04 y 7b (App Remote) aplican solo a ese camino opcional y la máquina de reproducción del oyente (7b) queda **sustituida** por el enlace.
> - **Caducidad (D-046):** la música de enlace caduca a las 24 h, pero el mood caduca antes (24 h desde publicarse), así que **no se renueva**; `now_playing` sigue en 10 min.
> - `coverUrl` solo de hosts `*.scdn.co` / `*.spotifycdn.com`. Álbumes, artistas y podcasts no se admiten como música propia (el álbum solo como `contextUri` de «ahora suena»).

## 1. Objetivo
Permitir que un usuario ponga **música** en su mood (una playlist o lo que suena ahora) y que quienes **sintonicen** con ese mood (F30) puedan **escucharla** o, si no pueden, al menos **verla**.

## 2. Historias de usuario
- Como usuario, quiero conectar mi cuenta de Spotify para elegir una de mis playlists como música de mi mood.
- Como usuario, quiero compartir lo que estoy escuchando ahora mismo como música de mi mood.
- Como usuario que sintoniza con otro mood, quiero escuchar su playlist y ver título, carátula y artistas.
- Como usuario sin Spotify o sin Premium, quiero ver qué música tiene un mood aunque no pueda oírla.

## 3. Alcance
**Incluye:** conexión con Spotify (OAuth); elegir una playlist propia o colaborativa; modo "ahora suena"; reproducción en el oyente; estado "ver pero no oír"; desconexión de Spotify.
**No incluye:** estilo o género musical (aplazado, D-015); sincronización al segundo de la canción (D-008); otros proveedores como Apple Music (previsto tras una abstracción de proveedor, ver 8); playlists ajenas o editoriales de Spotify (D-019); crear o editar playlists desde la app.

## 4. Decisiones que fundamentan este PRD
| Decisión | Efecto |
|---|---|
| D-008 | Spotify, sincronización por playlist, cada uno a su ritmo. |
| D-009 | Sin cuenta/suscripción: se ve la música pero no se oye. |
| D-010 | La música del mood es una playlist fija o "ahora suena". |
| D-014 | Spotify no es obligatorio para publicar un mood. |
| D-015 | Sin estilo musical en v1. |
| D-040 | La música es opcional en el mood y no influye en la compatibilidad (no se leen playlists ajenas, D-035); el oyente la oye al **sintonizar**. |
| D-019 | Solo playlists propias o colaborativas; "ahora suena" comparte el contexto o la canción; mecanismo de reproducción por decidir tras prueba técnica. |

## 5. Restricciones conocidas de Spotify (verificadas en su documentación, feb-2026)
Fuentes: [guía de migración](https://developer.spotify.com/documentation/web-api/tutorials/february-2026-migration-guide), [changelog](https://developer.spotify.com/documentation/web-api/references/changes/february-2026), [iniciar reproducción](https://developer.spotify.com/documentation/web-api/reference/start-a-users-playback), [ciclo de vida iOS](https://developer.spotify.com/documentation/ios/guides/application-lifecycle/).
- El **contenido** (canciones) de una playlist solo se devuelve si el usuario es **propietario o colaborador**; de las demás solo hay metadatos.
- Siguen disponibles en modo desarrollo: obtener playlist, **estado de reproducción y "reproduciendo ahora"**, iniciar/reanudar reproducción, transferir reproducción y buscar (con límite reducido a 10 resultados).
- **Iniciar reproducción por la Web API solo funciona para usuarios con Spotify Premium y con un dispositivo activo** (spike: sin él, 404 `NO_ACTIVE_DEVICE`; no despierta la app de Spotify).
- El modo desarrollo exige que el **propietario de la app** tenga Premium, un solo Client ID por desarrollador y un máximo de **5 usuarios** según la documentación de feb-2026 (R10); **verificado en el spike: sigue siendo 5** (julio de 2026 solo subió a 25 los Client IDs; D-020). El modo ampliado exige organización y ≥ 250k MAU.
- Spotify recomienda, con App Remote en iOS, desconectar al pasar a segundo plano y reconectar al volver; en el spike (D-035) App Remote reprodujo playlists, incluidas ajenas, álbumes y pistas, y reconectó en ~1 s; **sigue sin probarse** la pantalla bloqueada y la cuenta Free.
- No verificado: si las condiciones de Spotify permiten guardar en nuestro backend metadatos de canciones (título, artista, carátula) de forma duradera.

## 5b. Condiciones de uso (D-031)
Ver `transversal/revision-legal-spotify.md`. Reglas que se aplican a esta feature: (1) *(sin vídeo en v1, D-040: la antigua exclusión música/vídeo no aplica; si vuelve el vídeo en v2 se reabre)*; (2) **consentimiento explícito** al compartir playlist o "ahora suena"; (3) **atribución**: logo de Spotify, carátula sin modificar ni superponer, metadatos de Spotify y enlace "Abrir en Spotify" en cada vista con música; (4) metadatos guardados solo como **caché temporal** (URI + título/artista/carátula con caducidad) y **borrado en ≤ 5 días** al desconectar; (5) nunca sincronizar la posición de la pista entre usuarios (Policy III.4, D-008); (6) la analítica no registra qué música se usa (Policy III.13); (7) sin monetización mientras la app reproduzca Spotify (Policy IV.2).

## 6. Reglas (D-019)
1. **Origen de la playlist:** solo playlists **propias o colaborativas** del usuario. Se elige desde "mis playlists".
2. **Ahora suena:** se comparte el **contexto** (playlist o álbum) desde el que escucha el usuario; si no hay contexto, se comparte solo la **canción**. Se actualiza mientras la app está abierta.
3. **Reproducción en el oyente:** el mecanismo es **App Remote** para iniciar y pausar (abre Spotify si está cerrado) y la **Web API** solo como apoyo para leer "ahora suena" (D-035).
4. **Sin Premium o sin Spotify:** se ve título, carátula y artistas, no se oye (D-009).
5. Un mood tiene **una sola música** a la vez.

## 7. Requisitos funcionales
**Conectar Spotify (F03)**
- **RF-01:** El usuario puede conectar su cuenta de Spotify desde **Ajustes → Cuentas conectadas → botón "Conectar Spotify"** o desde el editor al añadir música (siempre con la explicación previa de RF-02), mediante **dos flujos** (D-035, `contrato-tecnico.md` §15): PKCE por `ASWebAuthenticationSession` para la Web API y App Remote con `authorizeAndPlayURI` (cambia a la app de Spotify y vuelve) para iniciar y pausar.
- **RF-02:** Se explica **antes** de la autorización (pantalla propia, también cuando se llega desde Ajustes) para qué se usa Spotify y qué datos se leen. **Scopes (D-041, D-042):** el flujo PKCE de la Web API pide solo `user-read-currently-playing`, `user-read-playback-state` y **`user-read-private`** (necesario para leer `isPremium`); **`playlist-read-private` y `playlist-read-collaborative` no se piden al conectar**, solo la primera vez que el usuario abre "Playlist" para elegir una **lista propia** o activa "Ahora suena" con un contexto de playlist (autorización incremental explicada; ver RF-14). El flujo App Remote pide `app-remote-control`, `streaming` y `user-modify-playback-state` (`contrato-tecnico.md` §15). Si el usuario nunca elige una playlist, nunca se le piden los permisos de listas.
- **RF-03:** El usuario puede **desconectar** Spotify en cualquier momento; se borran los tokens y la música de su mood activo se elimina tras confirmación.
- **RF-04:** Si el token caduca o el usuario revoca el acceso, la app lo detecta, avisa y pide reconectar sin perder el resto del mood. El estado **`reconnect_required` es local** (en el dispositivo; el servidor solo guarda `spotifyUserId`, `isPremium` y estado de vínculo).

**Elegir playlist**
- **RF-05:** En el editor (F10), el elemento Música permite elegir **Playlist** o **Ahora suena**.
- **RF-06:** "Playlist" muestra la lista de **mis playlists** (propias y colaborativas), con carátula y nombre, buscable por nombre.
- **RF-07 (D-031/D-033):** Al elegir una playlist, se guarda en el mood solo una **referencia** (`uri` de la playlist, título, carátula); **no se guardan canciones**. Los metadatos son una caché temporal: 24 h de vida con renovación y, al desconectar Spotify, purga en ≤ 5 días (ver sección 10).
- **RF-08:** Si la playlist cambia después, el oyente ve el contenido actual por Spotify; el servidor no refresca ni guarda su contenido (D-031).
- **RF-09:** Si el usuario no tiene playlists, se muestra un estado vacío con instrucciones.

**Ahora suena**
- **RF-10:** "Ahora suena" activa la lectura de la reproducción actual del usuario y publica su contexto (playlist/álbum) o la canción.
- **RF-11:** Se actualiza cuando cambia el contexto o la canción, mientras la app está en primer plano, con un límite de **una actualización cada 10 s**, mediante `PUT /me/mood/music` (6/min, sin `If-Match`, **no sube `version` ni devuelve `409`**; renovación cada ≤ 5 min). El **título mostrado** es el de la **pista** cuando `kind = now_playing` y el de la playlist cuando `kind = playlist`.
- **RF-12:** Si el usuario no está escuchando nada, el mood muestra "Sin música ahora" y se mantiene el último estado **10 minutos**: "ahora suena" **caduca a los 10 min sin renovación** y un trabajo del servidor (cada ≤ 1 min) retira `nowPlaying`.
- **RF-13:** El usuario puede **pausar** el compartir "ahora suena" en cualquier momento, sin perder el resto del mood.
- **RF-14:** Si el contexto es una playlist **ajena o editorial**, no se puede compartir su contenido; se comparte solo la canción actual (regla 1). **Comprobar si el contexto es propio exige `playlist-read-private`** (para leer el propietario de la lista): se pide de forma incremental la primera vez que "Ahora suena" detecta un contexto de playlist, con explicación; **solo sirve para distinguir listas propias** (no se leen playlists ajenas). Si el usuario la rechaza, "Ahora suena" comparte solo la canción.

**Reproducción en el oyente (F32)**
- **RF-15:** Al **sintonizar** con un mood con música, si el oyente tiene Spotify conectado y puede reproducir, la música del mood se inicia en su Spotify mediante App Remote (`authorizeAndPlayURI` con **`contextUri ?? uri`** del mood; D-035, D-042). Se desconecta al pasar la app a inactiva y se reconecta al volver.
- **RF-16:** El oyente ve en la pantalla "Mood conectado" (sintonía): carátula, nombre de la playlist, canción actual y control de **silenciar la música sincronizada** (F30 RF-13).
- **RF-17 (D-035, D-041):** Si el oyente **no** puede reproducir, ve la información de la música con un mensaje que explica el motivo y cómo solucionarlo; el resto de la sintonía funciona. Motivos: **sin cuenta de Spotify conectada**, **app de Spotify no instalada**, **cuenta sin Premium (incluida la cuenta Free)**, autorización rechazada o caducada. **"Sin dispositivo activo" ya no es un motivo de fallo:** App Remote **abre y despierta la app de Spotify** y la activa como dispositivo (solo la Web API necesitaba un dispositivo activo, y es únicamente apoyo). Todos esos motivos llevan la máquina de reproducción al estado `unavailable` (sección 7b).
- **RF-17b (cuenta Free):** Una **cuenta Free** se trata como `unavailable` ("ver pero no oír", D-009). ❓ **Aún sin probar en dispositivo** (spike D-035, pendiente C3): puede que App Remote reproduzca con anuncios o en modo aleatorio; hasta probarlo se asume `unavailable`.
- **RF-18:** Al cambiar el dueño la playlist, la reproducción cambia con aviso (F30 RF-12), respetando el límite de un cambio cada 10 s.
- **RF-19:** Al dejar de sintonizar, la reproducción se detiene.

### 7b. Máquina de reproducción del oyente (D-035, contrato §15)
Estados: `idle → connecting → playing | paused | muted | unavailable`. Conectar usa `authorizeAndPlayURI` solo la primera vez; al volver a primer plano **solo `connect()`** (sin reiniciar la playlist). Silenciar = pausar; activar = reproducir `contextUri ?? uri` actual desde el inicio (sin sincronizar posición, D-008). Los eventos de estado se deduplican por (URI, pausa).

| Estado | Evento | Acción | Estado siguiente |
|---|---|---|---|
| `idle` | Empieza una sintonía con música y puedo reproducir | Conectar App Remote y `authorizeAndPlayURI(contextUri ?? uri)` | `connecting` |
| `idle` | Empieza una sintonía con música y no puedo reproducir (sin Spotify, app ausente, Free/sin Premium) | Mostrar carátula, título y motivo | `unavailable` |
| `connecting` | Conexión y reproducción correctas | Mostrar "Suena" | `playing` |
| `connecting` | Error o autorización rechazada | Mostrar motivo y reintentar o conectar | `unavailable` |
| `playing` | El dueño cambia la música | Aviso y cambio de `contextUri ?? uri` con *debounce* final de 10 s | `playing` |
| `playing` | El usuario silencia | Pausar | `muted` |
| `playing` | Pausa externa desde Spotify | Reflejar pausa, sin reiniciar | `paused` |
| `paused` | El usuario pulsa reproducir | `play` de `contextUri ?? uri` actual | `playing` |
| `muted` | El usuario activa la música | `play` de `contextUri ?? uri` actual desde el inicio | `playing` |
| `muted` | El dueño cambia la música | Actualizar la referencia mostrada, sin sonar | `muted` |
| `playing` / `paused` / `muted` | App inactiva o en segundo plano | Desconectar App Remote (la música puede seguir en Spotify) | igual |
| `playing` / `paused` / `muted` | App vuelve a primer plano | `connect()` sin reiniciar la playlist y consulta de la sintonía (F30 RF-10) | igual, o `idle` si la sintonía acabó |
| cualquiera | Termina la sintonía (usuario, dueño, bloqueo, `lost`, `revoked`, 2 h fuera de radio) | Detener la reproducción; no se restaura lo anterior | `idle` |
| `unavailable` | El usuario conecta Spotify o se hace Premium | Reintentar la conexión | `connecting` |
| cualquiera | El dueño quita la música | Detener | `idle` |

**Mi mood al sintonizar (F30)**
- **RF-20:** Sintonizar **no modifica mi mood** ni mi música publicada (D-040; el reflejo Match espejo queda en backlog). La música del otro suena en mi Spotify solo mientras sintonizo y se detiene al terminar, sin restaurar lo anterior (F30 RF-15).

## 8. Arquitectura de proveedor (diseño)
La música se modela **detrás de una abstracción de proveedor** (`MusicProvider`) con operaciones: autenticar, listar playlists propias, obtener metadatos, leer reproducción actual, reproducir, detener. La v1 implementa Spotify; Apple Music (MusicKit) queda como proveedor futuro sin cambiar el modelo del mood (R10, D-008).

## 9. Flujos y pantallas
**Añadir música (flujo feliz):** Editor → Música → (si no hay Spotify) Conectar Spotify → autorizar → elegir **Playlist** → lista de mis playlists → elegir → vuelve al editor con carátula y nombre → Publicar.

**Ahora suena:** Editor → Música → Ahora suena → (mostrar qué se compartirá) → activar → el mood muestra lo que suena.

**Oyente:** Detalle del mood (F22) → Sintonizar → empieza a sonar la playlist → pantalla del mood conectado con reproductor.

**Alternativos:**
- Autorización rechazada → mensaje y opción de reintentar.
- Sin Premium → "ver pero no oír" con explicación.
- Playlist borrada o privada tras publicarse → el elemento pasa a "No disponible" y el resto del mood se mantiene.
- Pérdida de red → se mantiene lo último y se reintenta.
- Spotify devuelve error de límite de peticiones → se reduce la frecuencia y se informa si persiste.

**Pantallas:** (1) Conectar Spotify, (2) Selector de música (Playlist / Ahora suena), (3) Lista de mis playlists, (4) Reproductor de la sintonía (Mood conectado), (5) Estados de error y "ver pero no oír".

## 10. Datos
Entidad `MoodMusic` (parte de `Mood`):
- `provider` (`spotify`), **`kind`** (`playlist` | `now_playing`) (nombres del OpenAPI; sustituyen a `type` y `trackUri`)
- **`uri`**: URI Spotify **solo `spotify:playlist:…` o `spotify:track:…`** (el álbum **no** va en `uri`); `contextUri` opcional con el contexto (playlist o álbum) cuando "ahora suena" proviene de uno. **Se reproduce `contextUri ?? uri`**.
- `title` (nombre de la playlist o de la canción), `artist?`, `coverUrl`
- (eliminado, D-031/D-033) `trackPreview[]`: no se guardan canciones; solo URI y metadatos.
- **Dos plazos distintos:** el servidor guarda la referencia con **`expiresAt = updatedAt + 24 h`** (la renueva el cliente cada ≤ 5 min en primer plano; sin renovación se borra a las 24 h y "ahora suena" se retira a los 10 min). Los **metadatos de Spotify en cualquier copia o caché (≤ 5 días)** es el máximo para purgarlos tras **desconectar Spotify** o revocar el acceso (condiciones de Spotify, D-031): 24 h es la vida normal de una referencia; 5 días es el límite superior de borrado completo.
- `updatedAt`. **No hay campo `availability`** (retirado, D-042): "No disponible" lo deduce el cliente cuando Spotify no devuelve la referencia o falla la reproducción.
- **Retirado (D-042):** la entidad `ProviderAccount` con "tokens cifrados" (contradecía D-033: los tokens viven solo en el dispositivo). El servidor guarda únicamente `SpotifyLink` (F01: `spotifyUserId`, `isPremium`, estado).

## 11. Prueba técnica previa (spike) — resultado parcial (D-035)
Antes de implementar F15, un prototipo corto debe responder, **con un dispositivo físico**:
1. ¿Se puede iniciar una playlist del oyente vía **Web API** (requiere Premium y dispositivo activo)? ¿Cómo se activa un dispositivo si no hay ninguno?
2. ¿Qué hace **App Remote** y qué requiere (app de Spotify, Premium)? ¿Puede iniciar una playlist concreta?
3. ¿Sigue sonando la música con la **pantalla bloqueada** o la app en segundo plano en cada mecanismo?
4. ¿Qué tan fiable es **leer la reproducción actual** y con qué frecuencia permiten consultarla?
5. ¿Qué permisos (scopes) hacen falta y cuáles aprueba Spotify en modo desarrollo?
6. ¿Pueden guardarse metadatos de canciones en nuestro backend según las condiciones de Spotify?
**Salida del spike (D-035, 4-dic-2026):** mecanismo principal **App Remote** (inicia y pausa; funciona con Spotify cerrado y con playlists ajenas), **Web API de apoyo** (lectura de "ahora suena"; reproducir solo con dispositivo activo). Resultados y pendientes en `transversal/spike-spotify.md` §3b.

## 12. Permisos, privacidad y seguridad
- **Tokens de Spotify solo en el dispositivo (Keychain, PKCE)** (D-033); el servidor solo guarda `spotifyUserId`, `isPremium` y estado; nunca en registros.
- Se piden los permisos mínimos; se explica cada uno.
- La música de un mood es pública para usuarios cercanos: se indica en el editor.
- "Ahora suena" revela hábitos de escucha: se muestra una vista previa de lo que se compartirá y el usuario puede pausarlo.
- Cumplir las condiciones de la plataforma de Spotify (atribución, uso de carátulas, enlace a Spotify); revisión legal (R3).

## 13. Requisitos no funcionales
- Iniciar la reproducción en el oyente en menos de ❓ 5 s tras sintonizar, con buena red.
- Lista de playlists cargada en menos de 2 s para hasta 200 playlists (paginado).
- Respetar límites de peticiones de Spotify con reintentos con espera creciente.
- Accesibilidad: controles y estados anunciados por VoiceOver; carátulas con texto alternativo.
- Textos en español e inglés.

## 14. Criterios de aceptación
- [ ] Dado un usuario sin Spotify conectado, cuando añade música, entonces se le pide conectar Spotify y, al hacerlo, vuelve al editor.
- [ ] Dado un usuario con Spotify conectado, cuando abre "Playlist", entonces ve solo sus playlists propias y colaborativas.
- [ ] Dado que elige una playlist, entonces el mood muestra su carátula y nombre al publicar.
- [ ] Dado un oyente con Premium y Spotify disponible, cuando sintoniza con un mood con playlist, entonces la playlist empieza a sonar (según mecanismo del spike).
- [ ] Dado un oyente sin Premium (incluida cuenta Free ❓ pendiente de probar), cuando sintoniza, entonces el estado es `unavailable` y ve título, carátula y artistas con un mensaje que explica por qué no se oye.
- [ ] Dada una música "ahora suena" con contexto de álbum, `uri` es la pista, `contextUri` es el álbum y el oyente reproduce `contextUri ?? uri`.
- [ ] Dado `kind = now_playing`, el título mostrado es el de la pista.
- [ ] Dado un "ahora suena" sin renovación 10 min, se retira (trabajo ≤ 1 min) y `PUT /me/mood/music` no sube `version` ni devuelve `409`.
- [ ] Dado que conecto Spotify, se pide `user-read-private` y `isPremium` se lee de ahí; `playlist-read-private` solo se pide al abrir "Playlist" o al detectar un contexto de playlist.
- [ ] Dado un oyente con Premium y Spotify cerrado, cuando sintoniza, entonces App Remote abre Spotify y la música suena sin pedir "dispositivo activo".
- [ ] Dado un usuario que solo conecta Spotify, entonces no se le piden los permisos `playlist-read-*` hasta que abre "Playlist".
- [ ] Dado Ajustes → Cuentas conectadas, entonces hay un botón "Conectar Spotify" que muestra primero la explicación.
- [ ] Dado un oyente sin Spotify conectado, cuando sintoniza, entonces ve la música sin oírla y puede conectar Spotify desde el aviso.
- [ ] Dado que el dueño cambia la playlist, entonces la reproducción del oyente cambia con aviso, y no más de una vez cada 10 s.
- [ ] Dado "ahora suena" con un contexto de playlist propia, entonces el mood comparte la playlist, no solo la canción.
- [ ] Dado "ahora suena" con un contexto de playlist ajena, entonces el mood comparte solo la canción actual.
- [ ] Dado que el usuario pausa "ahora suena", entonces la música desaparece o queda fija y el resto del mood no cambia.
- [ ] Dado que el usuario desconecta Spotify, entonces sus tokens se borran y su mood deja de mostrar música tras confirmar.
- [ ] Dado que una playlist deja de estar disponible, entonces el elemento muestra "No disponible" y el resto del mood se mantiene.
- [ ] Dado que el oyente deja de sintonizar, entonces la reproducción se detiene.
- [ ] Dado un usuario sin Spotify, entonces puede publicar y editar un mood completo sin música.
- [ ] Dado que sintonizo con un mood con música, entonces mi mood publicado y su música no cambian.
- [ ] Dado el mood de cualquier usuario, entonces la música no afecta a la etiqueta de compatibilidad ("Mismo mood" / "Mood parecido").

## 15. Dependencias
F01–F03, F10 (editor), F20/F22 (detalle), F30 (sintonizar), F60 (backend), revisión legal de condiciones de Spotify, R10 (límite de usuarios en modo desarrollo).

## 16. Métricas
- % de moods con música.
- % de sintonías en las que la música se reproduce vs. "ver pero no oír".
- Tasa de errores de reproducción por motivo.
- % de usuarios que conectan Spotify.

## 17. Preguntas abiertas
- ✅ Mecanismo definitivo: App Remote + Web API de apoyo (D-035). ❓ Pendientes de prueba: pantalla bloqueada/segundo plano, **cuenta Free (RF-17b, sin probar en dispositivo)**, retraso de cambio de pista, artista vacío en algunas pistas; los eventos de estado llegan 5–6 veces por cambio y se deduplican.
- ❓ Condiciones de Spotify sobre almacenar metadatos (RF-07, RF-08).
- ✅ "Ahora suena" tras dejar de escuchar: 10 min sin renovación (RF-12, contrato §3).
- ❓ Qué pasa si la playlist del dueño es privada: ¿pueden reproducirla otros usuarios?
- ❓ Afinidad musical para compatibilidad: fuera de v1 (D-035 no permite leer playlists ajenas; backlog).
- ✅ Dispositivo inactivo: App Remote abre Spotify y lo activa; la Web API no puede (D-035).
- ❓ "Ahora suena" cuando la app está en segundo plano: no se actualiza (limitación aceptada en v1).

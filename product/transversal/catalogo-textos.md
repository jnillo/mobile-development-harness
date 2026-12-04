# Catálogo de textos (v1, es/en)

- **Estado:** Borrador v0.1 · **Última actualización:** 2026-12-03 · **Decisión:** D-033 (pendiente "catálogo de textos es/en" del checklist)
- **Para qué:** primera versión de todos los textos visibles de la app **Mood**, en español (idioma predeterminado, D-027/F63) e inglés, para volcarlos en `Localizable.xcstrings`, `InfoPlist.xcstrings` y los payloads de APNs. Derivado solo de `product/`; donde no hay fuente la nota dice **"sin fuente: propuesto"**.
- **Precedencia:** `02-decisiones.md` manda; después `contrato-tecnico.md`; después `diseno-ux.md`/`privacidad-permisos.md`; después los PRD. Las contradicciones detectadas están en la sección final.

## Convenciones
- **Claves:** `snake_case` con puntos (`area.pantalla.elemento`); nunca texto en código (F63 RF-14). Los `code` del servidor usan la clave `error.<code>` (F51 RF-17, contrato §1).
- **Variables:** `{name}` (nombre visible de otra persona, sin traducir), `{title}` (título de mood), `{count}` (entero), `{max}`, `{index}`, `{total}`, `{email}`, `{seconds}`, `{version}`, `{provider}`, `{playlist}`, `{channel}`, `{distance}`, `{supportEmail}`. En el String Catalog se mapean a `%@` / `%lld` con argumentos posicionales (`%1$@`).
- **Plurales:** variantes de String Catalog por categoría. Se escriben como `one: … // other: …` (en español `one` = 1; también se rellena `many` igual que `other` si Xcode lo exige). Los números usan formato local (F63 RF-16).
- **Longitud máxima:** las notas indican `máx. N` (caracteres visibles, es/en) cuando el espacio es limitado; sin indicación, puede envolver en varias líneas con Dynamic Type (F64 RF-20).
- **Texto de usuario no se traduce** (F63 RF-18): títulos, textos y nombres de moods.
- **Idioma:** el del sistema si es es/en; si no, inglés; cambio manual en Ajustes (F63 RF-15).
- **Tono:** cercano y breve, sin jerga, tuteo (diseno-ux §8). Sin signos de exclamación salvo celebración.
- **Los textos del Apple/Google Sign In** (botones) los renderiza el sistema/SDK; aquí solo se fija la etiqueta de apoyo.

## 1. Onboarding y acceso
| key | es | en | notes |
|---|---|---|---|
| welcome.tagline | Siente el ambiente de quien tienes cerca. | Feel the vibe of the people around you. | sin fuente: propuesto; máx. 50 |
| auth.continue_apple | Continuar con Apple | Continue with Apple | F01 RF-01; botón del sistema, localizado por Apple |
| auth.continue_google | Continuar con Google | Continue with Google | F01 RF-01 |
| auth.continue_email | Continuar con correo | Continue with email | F01 RF-01 |
| auth.email.label | Correo | Email | |
| auth.password.label | Contraseña | Password | |
| auth.password.hint | Mínimo 10 caracteres. | At least 10 characters. | F01 RF-02; contrato §3 |
| auth.password.too_short | La contraseña debe tener al menos 10 caracteres. | Your password must be at least 10 characters. | F01 criterios; "se rechaza con el motivo" |
| auth.password.too_common | Esa contraseña es muy común. Elige otra. | That password is too common. Pick another one. | F01 RF-02 (lista de comunes) |
| auth.email.sign_in | Iniciar sesión | Log in | sin fuente: propuesto |
| auth.email.create | Crear cuenta | Create account | sin fuente: propuesto |
| auth.password.forgot | ¿Olvidaste tu contraseña? | Forgot your password? | F01 RF-03 |
| auth.failed | No pudimos iniciar sesión. Revisa tus datos. | We couldn't log you in. Check your details. | F01 RF-08: mensaje genérico, no revela si el correo existe |
| auth.locked | Demasiados intentos. Prueba de nuevo en unos minutos. | Too many attempts. Try again in a few minutes. | F01 RF-08 (5 intentos/15 min) |
| auth.verify.title | Verifica tu correo | Verify your email | F01 RF-02; contrato §2 (código de 6 dígitos) |
| auth.verify.body | Te enviamos un código de 6 dígitos a {email}. | We sent a 6-digit code to {email}. | caduca a los 15 min (contrato §3) |
| auth.verify.code_label | Código | Code | |
| auth.verify.resend | Reenviar código | Resend code | |
| auth.verify.resend_wait | Podrás reenviarlo en {seconds} s | You can resend it in {seconds} s | contrato §3 (60 s) |
| auth.verify.invalid | El código no es correcto o ha caducado. | That code is wrong or has expired. | contrato §3 (5 intentos, 15 min); texto propuesto |
| auth.reset.title | Recupera tu contraseña | Reset your password | F01 RF-03 |
| auth.reset.body | Escribe tu correo y te enviaremos un código de 6 dígitos. | Enter your email and we'll send you a 6-digit code. | contrato §2 (reemplaza el enlace de F01 RF-03; ver contradicciones) |
| auth.reset.new_password | Nueva contraseña | New password | |
| auth.reset.done | Contraseña actualizada. Ya puedes iniciar sesión. | Password updated. You can log in now. | sin fuente: propuesto |
| auth.link.title | Ya tienes cuenta | You already have an account | F01 RF-05 |
| auth.link.body | Este correo ya está registrado con {provider}. Inicia sesión con ese método para vincularlos. | This email is already registered with {provider}. Log in with that method to link them. | F01 RF-05; {provider} = Apple, Google o correo |
| auth.birthdate.title | ¿Cuándo naciste? | When were you born? | F40 RF-32 |
| auth.birthdate.body | Mood es solo para mayores de 18 años. No guardamos tu fecha exacta. | Mood is for people 18 and over. We don't store your exact date of birth. | contrato §3: guarda `isAdult` y año |
| auth.underage.title | Aún no puedes usar Mood | You can't use Mood yet | F40 RF-32 "mensaje claro" |
| auth.underage.body | Mood es solo para mayores de 18 años. No hemos guardado ningún dato. | Mood is for people 18 and over. We haven't saved any data. | F40 RF-32; contrato §3 (no persiste ni el correo) |
| auth.terms.title | Términos y privacidad | Terms and privacy | F40 RF-33 |
| auth.terms.accept_terms | Acepto los Términos de uso | I accept the Terms of Use | casilla no premarcada |
| auth.terms.accept_privacy | Acepto la Política de privacidad | I accept the Privacy Policy | casilla no premarcada |
| auth.terms.continue | Continuar | Continue | deshabilitado hasta marcar ambas |
| auth.terms.reaccept.title | Hemos actualizado nuestros términos | We've updated our terms | F40 RF-34 |
| auth.terms.reaccept.body | Para seguir usando Mood, acepta la nueva versión. | To keep using Mood, please accept the new version. | F40 RF-34 |
| onboarding.profile.title | ¿Cómo te llamamos? | What should we call you? | F01 RF-10 |
| onboarding.profile.name_placeholder | Tu nombre | Your name | |
| onboarding.profile.name_hint | Entre 2 y 30 caracteres. | Between 2 and 30 characters. | contrato §3 |
| onboarding.profile.avatar_add | Añadir foto | Add photo | opcional |
| onboarding.profile.avatar_hint | Sin foto, verán tus iniciales. | Without a photo, they'll see your initials. | F01 RF-13 |
| onboarding.profile.name_rejected | Ese nombre no está permitido. Prueba con otro. | That name isn't allowed. Try another one. | F01 §7 (moderación de nombre) |
| onboarding.profile.name_limit | Has cambiado tu nombre demasiadas veces. Inténtalo más adelante. | You've changed your name too many times. Try again later. | F01 §7 (3 cambios/30 días); texto propuesto |
| onboarding.spotify.title | Conecta Spotify | Connect Spotify | F01 RF-14 |
| onboarding.spotify.body | Para oír las playlists de otros y compartir la tuya. | To listen to other people's playlists and share yours. | F01 RF-14 |
| onboarding.spotify.connect | Conectar Spotify | Connect Spotify | |
| onboarding.spotify.skip | Saltar | Skip | F01 RF-14 |
| onboarding.spotify.no_premium | Sin Spotify Premium verás la música, pero no la oirás. | Without Spotify Premium you'll see the music but won't hear it. | F01 RF-18 |
| onboarding.location.title | Tu ubicación, siempre aproximada | Your location, always approximate | F01 RF-21 |
| onboarding.location.body | Usamos tu ubicación solo con la app abierta. Calculamos una zona aproximada en tu móvil y nunca compartimos tu posición exacta. | We only use your location while the app is open. We work out an approximate area on your phone and never share your exact position. | F01 RF-21; D-022 |
| onboarding.location.continue | Continuar | Continue | lanza el diálogo del sistema ("Mientras se usa la app") |
| onboarding.notifications.title | Entérate cuando alguien se conecte | Find out when someone connects | F01 RF-23 |
| onboarding.notifications.body | Te avisamos cuando alguien se conecte a tu mood. Puedes cambiarlo cuando quieras. | We'll let you know when someone connects to your mood. You can change this anytime. | F01 RF-23; privacidad-permisos §2 |
| onboarding.notifications.allow | Activar avisos | Turn on alerts | |
| onboarding.notifications.skip | Ahora no | Not now | la app funciona igual |
| onboarding.first_mood.title | Crea tu primer mood | Create your first mood | F01 RF-25 |
| onboarding.first_mood.body | Cuéntales a los demás cómo estás. | Tell others how you're feeling. | sin fuente: propuesto |
| onboarding.first_mood.skip | Ahora no | Not now | F01 RF-25 |
| onboarding.no_mood_notice | Aún no tienes mood | You don't have a mood yet | F01 RF-25 (aviso en el mapa al saltar) |
| beta.closed.title | Beta cerrada | Closed beta | F01 RF-09; F60 RF-21 |
| beta.closed.body | Mood está en beta privada. Si quieres entrar, pide acceso con tu correo. | Mood is in private beta. If you'd like in, request access with your email. | F60 RF-21 |
| beta.request.button | Pedir acceso | Request access | |
| beta.request.sent | Solicitud enviada. Si hay plaza, te escribiremos. | Request sent. If there's room, we'll get in touch. | contrato §2: respuesta neutra siempre; texto propuesto |
| account.suspended.title | Cuenta suspendida | Account suspended | F01 RF-07; diseno-ux §2b |
| account.suspended.body | Tu cuenta está suspendida y no puedes entrar por ahora. Si crees que es un error, escríbenos a {supportEmail}. | Your account is suspended and you can't log in for now. If you think this is a mistake, write to us at {supportEmail}. | F40 RF-28 (apelación por correo); {supportEmail} ❓ sin definir |
| account.banned.title | Cuenta desactivada | Account disabled | diseno-ux §2b |
| account.banned.body | Tu cuenta ya no puede usar Mood. Si quieres apelar, escríbenos a {supportEmail}. | Your account can no longer use Mood. To appeal, write to us at {supportEmail}. | F40 RF-28; {supportEmail} ❓ |

## 2. Permisos e Info.plist
Los textos `NSxxxUsageDescription` van en `InfoPlist.xcstrings` (es/en). **No se incluye `NSPhotoLibraryUsageDescription`** (se usa PHPicker sin permiso, privacidad-permisos §2) ni claves de ubicación "siempre" o de red local (no se solicitan).

| key | es | en | notes |
|---|---|---|---|
| plist.NSLocationWhenInUseUsageDescription | Para mostrarte moods cerca y que otros te vean si quieres. Solo usamos una zona aproximada. | To show you nearby moods and, if you choose, let others see yours. We only use an approximate area. | privacidad-permisos §2 (texto literal es); clave `NSLocationWhenInUseUsageDescription` |
| plist.NSCameraUsageDescription | Para elegir imágenes para tu mood o tu avatar. | To pick images for your mood or your avatar. | privacidad-permisos §2 (texto único para fototeca/cámara); clave `NSCameraUsageDescription` |
| permission.location.denied.title | Ubicación desactivada | Location is off | F01 RF-22; F20 RF-19 |
| permission.location.denied.body | Sin ubicación puedes editar tu mood, pero no ver a otros ni que te vean. | Without location you can edit your mood, but you can't see others or be seen. | F01 RF-22 |
| permission.location.open_settings | Abrir Ajustes | Open Settings | acceso a Ajustes del sistema |
| permission.location.limited_banner | Modo limitado: activa la ubicación para ver moods cerca. | Limited mode: turn on location to see nearby moods. | F01 §6 (estado "modo limitado"); texto propuesto; máx. 60 |
| permission.camera.denied | Mood no puede usar la cámara. Actívala en Ajustes o elige una foto de tu fototeca. | Mood can't use the camera. Turn it on in Settings or pick a photo from your library. | F10 §6 (sin permiso → mensaje con acceso a Ajustes) |
| permission.notifications.denied | Los avisos están desactivados en el sistema. Puedes activarlos en Ajustes. | Alerts are turned off in system settings. You can turn them on in Settings. | sin fuente: propuesto (F01 RF-23: la app funciona igual) |

## 3. Cerca (mapa, lista y tarjeta)
| key | es | en | notes |
|---|---|---|---|
| nearby.tab | Cerca | Nearby | pestaña 1 (diseno-ux §2); máx. 10 |
| nearby.segment.map | Mapa | Map | control segmentado |
| nearby.segment.list | Lista | List | control segmentado |
| nearby.recenter | Recentrar | Recenter | botón; también a11y |
| nearby.refresh | Actualizar | Refresh | botón; el mapa no se actualiza solo (D-021) |
| nearby.loading | Buscando moods cerca… | Looking for moods nearby… | estado "cargando" (diseno-ux §5); texto propuesto |
| nearby.me_marker | Tú | You | distintivo de mi marcador (F20 RF-05); máx. 8 |
| nearby.ghost_indicator | Modo fantasma: no eres visible | Ghost mode: you're not visible | F20 RF-05; F40 RF-01; icono + texto |
| nearby.cluster | one: {count} persona // other: {count} personas | one: {count} person // other: {count} people | marcador agrupado por celda (F20 RF-04) |
| nearby.connected_count | one: {count} conectado // other: {count} conectados | one: {count} connected // other: {count} connected | tarjeta y detalle; también cero ("0 conectados") |
| nearby.music_indicator | Con música | Has music | indicador en tarjeta (F20 regla 3); icono + texto |
| distance.band_lt_150 | Menos de 150 m | Under 150 m | contrato §4 (`lt_150`) |
| distance.band_150_300 | 150–300 m | 150–300 m | contrato §4 (`150_300`) |
| distance.band_300_500 | 300–500 m | 300–500 m | contrato §4 (`300_500`) |
| nearby.match_of | En match con {name} | In a match with {name} | marca en mapa, lista y detalle (F30 RF-27) |
| nearby.match_of_anonymous | En match con alguien | In a match with someone | origen en modo fantasma (`matchOf` nulo) |
| nearby.limit_notice | Mostramos las 100 personas más cercanas. | Showing the 100 closest people. | F20 §7 "se informa" |
| nearby.low_accuracy | No tenemos tu ubicación con precisión; usamos la última conocida. | We can't get your precise location; using the last known one. | F20 §7 "se informa"; texto propuesto |
| nearby.sort.distance | Cercanía | Distance | F23 RF-10 |
| nearby.sort.similarity | Parecido | Similarity | F23 RF-10 |
| nearby.similar.button | Similares | Similar | F23 RF-05 |
| nearby.similar.very_similar | Muy parecido | Very similar | contrato §3 (≥ 0,7); sin porcentaje (F23 RF-07) |
| nearby.similar.similar | Parecido | Similar | contrato §3 (≥ 0,4) |
| nearby.similar.no_mood.title | Publica tu mood para comparar | Publish your mood to compare | F23 RF-08 "se ofrece publicar uno"; texto propuesto |
| nearby.similar.no_mood.action | Publicar mi mood | Publish my mood | |
| nearby.empty.title | No hay moods cerca ahora | There are no moods nearby right now | F20 RF-10 (texto literal) |
| nearby.empty.publish | Publicar mi mood | Publish my mood | acción de F20 RF-10 |
| nearby.empty.invite | Invitar a alguien | Invite someone | acción de F20 RF-10; abre la hoja de compartir del sistema |
| nearby.empty.retry | Reintentar | Try again | acción de F20 RF-10 |
| nearby.no_location.title | Necesitamos tu ubicación | We need your location | F20 RF-19 (pantalla explicativa) |
| nearby.no_location.body | Sin ella no podemos mostrarte moods cerca ni que te vean. Solo usamos una zona aproximada, y solo con la app abierta. | Without it we can't show you nearby moods or let others see you. We only use an approximate area, and only while the app is open. | F20 RF-19; F40 RF-13 |
| nearby.no_location.action | Abrir Ajustes | Open Settings | |
| nearby.offline_notice | Sin conexión. Te mostramos lo último que cargamos. | You're offline. Showing what we loaded last. | F20 §8 (aviso + reintentar) |

## 4. Detalle de mood
| key | es | en | notes |
|---|---|---|---|
| detail.connect | Conectarme | Connect | F22 RF-14; F30 RF-01; abre las dos opciones |
| detail.connect_guest | Entrar como invitado | Join as guest | F30 RF-01 (diseno-ux §3 dice "Conectar como invitado"; ver contradicciones) |
| detail.connect_match | Hacer match | Match | F30 RF-01 |
| detail.disabled.out_of_range | Estás fuera del radio de este mood, así que no puedes conectarte. | You're outside this mood's range, so you can't connect. | F20 RF-14, criterio; explicación del botón |
| detail.disabled.match_in_match | Este mood ya está en match. Puedes entrar como invitado. | This mood is already in a match. You can join as a guest. | F30 RF-28 |
| detail.disabled.match_ghost | Con el modo fantasma activo solo puedes entrar como invitado. Desactívalo para hacer match. | With ghost mode on you can only join as a guest. Turn it off to match. | F30 RF-30 |
| detail.disabled.match_incoming | Tienes matches entrantes. Desconéctalos o continúa como invitado. | You have incoming matches. Disconnect them or continue as a guest. | F30 RF-28 / §8 |
| detail.menu | Más opciones | More options | ⋯; también a11y |
| detail.report | Reportar | Report | F40 RF-14 |
| detail.block | Bloquear | Block | F40 RF-17 |
| detail.unavailable | Este mood ya no está disponible | This mood is no longer available | F22 RF-17 (mood despublicado mientras se mira) |
| detail.preview_note | Previsualización: la música no suena hasta que te conectes. | Preview: music won't play until you connect. | F22 RF-13; texto propuesto; máx. 70 |
| detail.video.play | Reproducir vídeo | Play video | botón sobre la miniatura (RF-12 F22) |
| detail.video.connect_to_play | Conéctate para reproducir el vídeo. | Connect to play the video. | D-033: el reproductor solo estando conectado; texto propuesto |
| detail.video.unavailable | Vídeo no disponible | Video unavailable | F14 RF-06 |
| detail.video.attribution | {channel} · YouTube | {channel} · YouTube | F14 RF-11 (atribución y canal junto al vídeo) |
| detail.music.none_now | Sin música ahora | No music right now | F15 RF-12; contrato §3 (10 min sin renovar) |
| detail.music.unavailable | No disponible | Unavailable | F15 §9 (playlist borrada o privada) |
| detail.image.in_review | En revisión | In review | marca sobre imagen `pending` (diseno-ux §2b) |
| detail.connect_switch.title | ¿Cambiar de conexión? | Switch connection? | F30 RF-03 |
| detail.connect_switch.body | Ahora estás conectado a {name}. Si sigues, esa conexión se cerrará. | You're connected to {name} right now. If you continue, that connection will close. | F30 RF-03 |
| detail.connect_switch.confirm | Cambiar | Switch | |
| detail.first_connect.title | Antes de conectarte | Before you connect | F30 §10 (informar antes de la primera conexión); texto propuesto |
| detail.first_connect.body | El dueño del mood verá tu nombre y tu avatar. Con el modo fantasma activo te verá como Anónimo. | The mood's owner will see your name and avatar. With ghost mode on, they'll see you as Anonymous. | F30 §10; D-007 |

## 5. Mood conectado (pantalla completa)
| key | es | en | notes |
|---|---|---|---|
| connect.banner | Conectado a {name} | Connected to {name} | banner superior; nunca sobre el reproductor de YouTube (diseno-ux §2) |
| connect.minimize | Minimizar | Minimize | botón en Mood conectado (D-039) |
| connect.minibar | Conectado a {name} · Volver | Connected to {name} · Return | mini-barra sobre la barra de pestañas (D-039) |
| connect.disconnect | Desconectar | Disconnect | F31 RF-06; siempre visible |
| connect.mute_music | Silenciar música | Mute music | diseno-ux §2 |
| connect.unmute_music | Activar música | Unmute music | F30 RF-12 |
| connect.music_muted | Música silenciada | Music muted | estado; icono + texto |
| connect.mode.guest | Invitado | Guest | marca de modo |
| connect.mode.match | Match | Match | marca de modo |
| connect.switch_to_match | Hacer match | Match | desde Invitado (F30 RF-26) |
| connect.switch_to_guest | Pasar a invitado | Switch to guest | desde Match: restaura mi mood sin cerrar (diseno-ux §2b) |
| connect.anonymous_notice | Estás conectado como Anónimo | You're connected as Anonymous | F40 RF-03; texto propuesto |
| connect.reconnecting | Reconectando… | Reconnecting… | F34 RF-20; conserva el último estado |
| connect.reconnect_failed.title | No conseguimos reconectar | We couldn't reconnect | F34 RF-21 (a los 60 s) |
| connect.reconnect_failed.body | Revisa tu conexión. Puedes reintentar o desconectarte. | Check your connection. You can try again or disconnect. | F34 RF-21 |
| connect.reconnect_failed.retry | Reintentar | Try again | |
| connect.ended | La conexión terminó | The connection ended | genérico siempre (D-023, contrato §7): expulsión, bloqueo, borrado, `lost`, `replaced`, `revoked`, `banned`, cierre WS |
| connect.owner_unpublished | El mood ya no está disponible | The mood is no longer available | solo `owner_unpublished` (F30 RF-08) |
| connect.music_changed | {name} cambió la playlist. Ahora suena «{playlist}». | {name} changed the playlist. Now playing "{playlist}". | F30 RF-11 aviso visible; texto propuesto; máx. 80 |
| connect.music.no_spotify | Ves la música, no la oyes | You can see the music, but not hear it | diseno-ux §5; D-009 |
| connect.music.no_spotify_body | Conecta Spotify para oírla. | Connect Spotify to listen. | F30 RF-13 (acceso para conectar) |
| connect.music.no_premium_body | Para oírla necesitas Spotify Premium. | You need Spotify Premium to listen. | F15 RF-17 |
| connect.music.no_device_body | Abre Spotify en este móvil y vuelve a intentarlo. | Open Spotify on this phone and try again. | F15 RF-17 (sin dispositivo activo); texto propuesto |
| connect.music.not_installed_body | Necesitas la app de Spotify para oírla. | You need the Spotify app to listen. | F15 RF-17; botón "Obtener Spotify" |
| connect.music.error | No pudimos reproducir la música. El resto sigue funcionando. | We couldn't play the music. Everything else still works. | F15 §9; texto propuesto |
| connect.music.rate_limited | Spotify va lento. Lo reintentamos en un momento. | Spotify is slow right now. We'll retry shortly. | F15 §9 "se informa si persiste"; texto propuesto |
| spotify.open | Abrir en Spotify | Open in Spotify | diseno-ux §4b |
| spotify.get | Obtener Spotify | Get Spotify | diseno-ux §4b (si no está instalada) |
| spotify.play_pause | Reproducir / Pausar | Play / Pause | solo controles de play/pausa (diseno-ux §4b) |
| match.confirm.title | ¿Hacer match con {name}? | Match with {name}? | diseno-ux §2b |
| match.confirm.body | Tu mood se sustituirá por el de {name} y se restaurará al desconectar. | Your mood will be replaced by {name}'s and restored when you disconnect. | diseno-ux §2b (texto literal) |
| match.confirm.action | Hacer match | Match | |
| match.edit_blocked.title | Estás en match | You're in a match | F30 RF-24 |
| match.edit_blocked.body | Para editar tu mood tienes que salir del match. Se restaurará tu mood anterior. | To edit your mood you need to leave the match. Your previous mood will be restored. | F30 RF-24, RF-25 |
| match.edit_blocked.leave | Salir del match | Leave match | |
| match.unpublish_blocked.body | Despublicar terminará el match y quitará tu mood del mapa. | Unpublishing will end the match and remove your mood from the map. | diseno-ux §2b |
| match.incoming.title | Tienes matches entrantes | You have incoming matches | F30 RF-28 |
| match.incoming.body | Para hacer match con otro mood, antes tienes que desconectar los tuyos. O sigue como invitado. | To match with another mood, first disconnect yours. Or continue as a guest. | F30 §8 ("elegir entre mantener o continuar como invitado") |
| match.incoming.keep | Mantener mis matches | Keep my matches | |
| match.incoming.guest | Continuar como invitado | Continue as guest | |

## 6. Mi mood y editor
| key | es | en | notes |
|---|---|---|---|
| mymood.tab | Mi mood | My mood | pestaña 2 (diseno-ux §2); máx. 10 |
| mymood.ghost.title | Modo fantasma | Ghost mode | interruptor arriba de la pestaña |
| mymood.ghost.subtitle | Ves y te conectas sin aparecer en el mapa. | See and connect without showing on the map. | F40 §4 |
| mymood.status.published | Publicado | Published | |
| mymood.status.unpublished | Sin publicar | Not published | |
| mymood.status.publishing | Publicando… | Publishing… | hasta ≤ 5 s (diseno-ux §2b) |
| mymood.status.in_review | Tu mood está en revisión | Your mood is under review | F40 RF-20 (texto literal) |
| mymood.in_review.body | Lo hemos ocultado mientras lo revisamos. No puedes editarlo, pero sí despublicarlo. | We've hidden it while we review it. You can't edit it, but you can unpublish it. | F40 §7; diseno-ux §2b |
| mymood.edit | Editar | Edit | |
| mymood.preview | Previsualizar | Preview | |
| mymood.unpublish | Despublicar | Unpublish | |
| mymood.saved | Mis moods | My moods | acceso a guardados (F16) |
| mymood.empty.title | Aún no tienes mood | You don't have a mood yet | F01 RF-25 |
| mymood.empty.body | Publica uno para que los demás lo vean y se conecten. | Publish one so others can see it and connect. | sin fuente: propuesto |
| mymood.empty.create | Crear mi mood | Create my mood | sin fuente: propuesto |
| mymood.in_match_with | En match con {name} | In a match with {name} | reutiliza `nearby.match_of` si se prefiere |
| editor.title.new | Nuevo mood | New mood | |
| editor.title.edit | Editar mood | Edit mood | |
| editor.field.title | Título | Title | obligatorio (D-015) |
| editor.field.title_placeholder | Entrenando duro en el gym | Training hard at the gym | ejemplo de F10/D-015; máx. 60 |
| editor.field.title_required | Escribe un título para poder publicar. | Add a title to publish. | F10 RF-03 |
| editor.counter | {count}/{max} | {count}/{max} | contador de título (60) y texto (280); no se puede exceder |
| editor.field.color_primary | Color principal | Main color | F10 RF-10 |
| editor.field.color_secondary | Color secundario | Secondary color | |
| editor.field.text | Texto | Text | máx. 280 |
| editor.field.text_placeholder | Cuéntalo en pocas palabras | Say it in a few words | sin fuente: propuesto |
| editor.field.images | Imágenes | Images | máx. 4 |
| editor.images.add | Añadir imagen | Add image | PHPicker o cámara |
| editor.images.limit | Solo puedes añadir hasta 4 imágenes. | You can add up to 4 images. | F10 criterios ("mensaje claro") |
| editor.images.reorder | Mantén y arrastra para reordenar | Hold and drag to reorder | sin fuente: propuesto |
| editor.images.in_review | En revisión | In review | imagen `pending`; se publica al aprobarse (diseno-ux §2b) |
| editor.images.upload_pending | Subida pendiente | Upload pending | F10 §7 (subida interrumpida) |
| editor.images.retry | Reintentar subida | Retry upload | |
| editor.field.music | Música | Music | |
| editor.field.video | Vídeo | Video | |
| editor.publish | Publicar | Publish | sin mood activo (diseno-ux §2b) |
| editor.save_changes | Guardar cambios | Save changes | editando uno publicado; vuelve a moderar |
| editor.save_as | Guardar como… | Save as… | F16 RF-01 |
| editor.preview | Previsualizar | Preview | F10 RF-07 |
| editor.public_notice | Cualquiera cerca de ti verá el título, el texto, las imágenes y la música. | Anyone near you will see the title, text, images and music. | F10 §9 "el editor lo indica claramente"; texto propuesto |
| editor.contrast.warning | El texto puede no leerse bien sobre este color. | Text may be hard to read on this color. | F10 RF-10; también en vista previa (F16 RF-11) |
| editor.contrast.sample | Así se verá el texto | This is how the text will look | muestra de contraste (diseno-ux §4); texto propuesto |
| editor.discard.title | ¿Descartar cambios? | Discard changes? | F10 RF-11 |
| editor.discard.body | Si sales ahora, perderás los cambios sin guardar. | If you leave now, you'll lose unsaved changes. | |
| editor.discard.confirm | Descartar | Discard | |
| editor.discard.keep_editing | Seguir editando | Keep editing | |
| editor.unpublish.title | ¿Despublicar tu mood? | Unpublish your mood? | F10 §6 (confirmación) |
| editor.unpublish.body | Dejará de verse y quienes estén conectados se desconectarán. | It will disappear and anyone connected will be disconnected. | F10 RF-06 |
| editor.unpublish.confirm | Despublicar | Unpublish | |
| editor.toast.published | Mood publicado | Mood published | sin fuente: propuesto |
| editor.toast.saved | Cambios guardados | Changes saved | sin fuente: propuesto |
| editor.toast.unpublished | Mood despublicado | Mood unpublished | sin fuente: propuesto |
| editor.error.network | Sin conexión. Tu borrador está guardado en el móvil y podrás publicarlo cuando vuelvas a tener red. | You're offline. Your draft is saved on this phone and you can publish it once you're back online. | F10 §6; diseno-ux §2b (`network_error`) |
| editor.error.moderation | No podemos publicar esto porque no cumple las normas de Mood. Edítalo y prueba de nuevo. | We can't publish this because it doesn't follow Mood's rules. Edit it and try again. | F40 RF-25 "motivo genérico" |
| editor.error.element_rejected | Rechazado | Rejected | marca sobre el elemento (diseno-ux §2b `moderation_rejected`) |
| editor.error.other_elements_ok | El resto de tu mood se puede publicar. | The rest of your mood can be published. | F10 RF-12; texto propuesto |
| editor.exclusive.video_over_music.title | ¿Sustituir la música por el vídeo? | Replace the music with the video? | F10 RF-14; F14 RF-00 |
| editor.exclusive.video_over_music.body | Un mood no puede tener música y vídeo a la vez. Si añades el vídeo, se quitará la música. | A mood can't have music and video at once. If you add the video, the music will be removed. | D-031 |
| editor.exclusive.music_over_video.title | ¿Sustituir el vídeo por la música? | Replace the video with the music? | F14 RF-00 |
| editor.exclusive.music_over_video.body | Un mood no puede tener música y vídeo a la vez. Si añades la música, se quitará el vídeo. | A mood can't have music and video at once. If you add the music, the video will be removed. | D-031 |
| editor.exclusive.confirm | Sustituir | Replace | |
| editor.music.type_playlist | Playlist | Playlist | F15 RF-05 |
| editor.music.type_now_playing | Ahora suena | Now playing | F15 RF-05 |
| editor.music.only_own | Solo puedes elegir playlists tuyas o colaborativas. | You can only pick playlists you own or collaborate on. | F15 regla 1; D-019 |
| editor.music.search | Buscar playlist | Search playlists | F15 RF-06 |
| editor.music.no_playlists.title | No tienes playlists | You don't have any playlists | F15 RF-09 |
| editor.music.no_playlists.body | Crea una playlist en Spotify o únete a una colaborativa y vuelve aquí. | Create a playlist in Spotify or join a collaborative one, then come back. | F15 RF-09 ("instrucciones") |
| editor.music.connect_required | Conecta Spotify para añadir música. | Connect Spotify to add music. | F15 criterios; F01 RF-17 |
| editor.music.consent.title | Compartir tu música | Share your music | D-031 consentimiento explícito |
| editor.music.consent.playlist | Cualquiera cerca de ti podrá ver la playlist «{playlist}»: carátula, nombre y artistas. | Anyone near you will be able to see the playlist "{playlist}": cover, name and artists. | F10 RF-14; Terms V.4 |
| editor.music.consent.now_playing | Cualquiera cerca de ti podrá ver lo que escuchas ahora mismo mientras la app esté abierta. | Anyone near you will be able to see what you're listening to while the app is open. | F15 §12 (revela hábitos); F15 RF-11 |
| editor.music.consent.accept | Compartir | Share | |
| editor.music.now_playing_preview | Esto es lo que se compartirá | This is what will be shared | F15 §12 (vista previa de "ahora suena") |
| editor.music.now_playing_track_only | Esta playlist no es tuya, así que solo compartimos la canción actual. | This isn't your playlist, so we only share the current song. | F15 RF-14 |
| editor.music.pause_sharing | Pausar | Pause sharing | F15 RF-13; máx. 20 |
| editor.music.resume_sharing | Reanudar | Resume sharing | |
| editor.music.reconnect | Spotify necesita que vuelvas a conectarlo. | Spotify needs you to reconnect it. | F15 RF-04; F01 §7 ("requiere reconectar") |
| editor.music.auth_denied | No se completó la conexión con Spotify. | The Spotify connection wasn't completed. | F15 §9 (autorización rechazada) |
| editor.video.add | Añadir vídeo | Add video | F14 RF-01 |
| editor.video.paste_placeholder | Pega un enlace de YouTube | Paste a YouTube link | |
| editor.video.remove | Quitar | Remove | F14 RF-04 |
| editor.video.replace | Reemplazar | Replace | F14 RF-04 |
| editor.video.error.invalid | Ese enlace no es de un vídeo de YouTube. | That isn't a YouTube video link. | F14 RF-02; texto propuesto |
| editor.video.error.playlist_or_channel | Pega el enlace de un vídeo, no de una lista ni de un canal. | Paste a video link, not a playlist or channel. | F14 §6 |
| editor.video.error.not_embeddable | Este vídeo no permite reproducirse fuera de YouTube. | This video can't be played outside YouTube. | F14 RF-02, criterios |
| editor.video.error.not_found | No encontramos ese vídeo o es privado. | We couldn't find that video, or it's private. | F14 RF-02 |
| editor.video.error.made_for_kids | Los vídeos para niños no se pueden añadir. | Videos made for kids can't be added. | F14 RF-03b; D-032 |
| editor.video.error.age_restricted | Los vídeos con restricción de edad no se pueden añadir. | Age-restricted videos can't be added. | F14 RF-08 |
| editor.saved.title_duplicate | Ya tienes un mood guardado con este título. | You already have a saved mood with this title. | F16 §7 "aviso" |
| editor.activate_in_match.title | ¿Activar este mood? | Activate this mood? | F16 RF-04 |
| editor.activate_in_match.body | Estás en un match y terminará al activarlo. | You're in a match, and it will end when you activate this. | diseno-ux §2b ("se pide confirmar que terminará") |
| editor.activate_in_match.confirm | Activar y terminar el match | Activate and end match | |

## 7. Mis moods
| key | es | en | notes |
|---|---|---|---|
| saved.title | Mis moods | My moods | F16 RF-02 |
| saved.count | {count} de 10 | {count} of 10 | límite 10 (contrato §3) |
| saved.active_badge | Activo | Active | marca el activo (F16 RF-02) |
| saved.activate | Activar | Activate | F16 RF-03 |
| saved.edit | Editar | Edit | |
| saved.duplicate | Duplicar | Duplicate | |
| saved.delete | Eliminar | Delete | |
| saved.empty.title | Aún no tienes moods guardados | You don't have any saved moods yet | sin fuente: propuesto (estado vacío) |
| saved.empty.body | Guarda tus moods habituales y actívalos con un toque. | Save your usual moods and activate them with one tap. | sin fuente: propuesto (basado en F16 §2) |
| saved.limit.title | Has llegado al límite | You've reached the limit | F16 RF-05 |
| saved.limit.body | Puedes guardar hasta 10 moods. Elimina uno o reemplázalo por este. | You can save up to 10 moods. Delete one or replace it with this one. | F16 RF-05 |
| saved.limit.replace | Reemplazar uno | Replace one | |
| saved.delete.title | ¿Eliminar «{title}»? | Delete "{title}"? | |
| saved.delete.body | Se borrarán también sus imágenes. | Its images will be deleted too. | contrato §9 |
| saved.delete_active.body | Este mood está activo. Si lo eliminas, se despublicará. | This mood is active. If you delete it, it will be unpublished. | F16 RF-08 |
| saved.link_unavailable | Algún enlace de este mood ya no está disponible. Publicaremos el resto. | A link in this mood is no longer available. We'll publish the rest. | F16 RF-06 |
| saved.rejected_before | Un elemento de este mood fue rechazado antes y no se publicará. | An element of this mood was rejected earlier and won't be published. | F16 RF-07 |
| saved.toast.saved | Mood guardado | Mood saved | sin fuente: propuesto |

## 8. Conexiones del dueño
| key | es | en | notes |
|---|---|---|---|
| owner.title | Conectados | Connected | sección en "Mi mood" |
| owner.total | one: {count} conectado // other: {count} conectados | one: {count} connected // other: {count} connected | contador total (F30 RF-29) |
| owner.matches | one: {count} en match // other: {count} en match | one: {count} in a match // other: {count} in matches | contador de matches (F30 RF-29) |
| owner.badge.guest | Invitado | Guest | marca en la lista |
| owner.badge.match | Match | Match | marca en la lista |
| owner.anonymous | Anónimo | Anonymous | F40 RF-03; sin nombre ni avatar |
| owner.empty | Nadie está conectado ahora. | Nobody is connected right now. | sin fuente: propuesto |
| owner.kick | Expulsar | Remove | F23 RF-11 (en es "Expulsar"; en en se propone "Remove" por tono) |
| owner.kick.title | ¿Expulsar a {name}? | Remove {name}? | F23 RF-12 |
| owner.kick.title_anonymous | ¿Expulsar a esta persona? | Remove this person? | F23 RF-11 (aplica a anónimos) |
| owner.kick.body | Se desconectará de tu mood y no sabrá el motivo. | They'll be disconnected from your mood and won't be told why. | F23 RF-12 |
| owner.kick.confirm | Expulsar | Remove | |
| owner.kick.block_prompt.title | ¿Bloquear también? | Block as well? | F23 RF-13 |
| owner.kick.block_prompt.body | Si no la bloqueas, podrá volver a conectarse. | If you don't block them, they can connect again. | F23 RF-13 |
| owner.kick.block_prompt.skip | Ahora no | Not now | |

## 9. Privacidad, fantasma, bloqueo y reportes
| key | es | en | notes |
|---|---|---|---|
| ghost.explainer.title | Modo fantasma | Ghost mode | F40 RF-07 (primer uso) |
| ghost.explainer.sees | Sigues viendo a los demás. | You still see everyone else. | F40 RF-07 |
| ghost.explainer.hidden | Nadie te ve en el mapa ni en la lista. | No one sees you on the map or list. | F40 RF-07 |
| ghost.explainer.owner_counts | Si te conectas a un mood, su dueño cuenta tu conexión, pero te ve como Anónimo. | If you connect to a mood, its owner counts your connection but sees you as Anonymous. | F40 RF-07 |
| ghost.explainer.no_match | No puedes hacer match mientras esté activo; solo entrar como invitado. | You can't match while it's on; you can only join as a guest. | F40 RF-05 |
| ghost.explainer.keeps | Tus conexiones actuales no cambian. | Your current connections don't change. | F40 RF-04 |
| ghost.explainer.activate | Activar | Turn on | |
| ghost.explainer.cancel | Ahora no | Not now | |
| ghost.indicator | Fantasma | Ghost | indicador en UI principal; icono + texto (F40 RF-01) |
| ghost.match_requires_off | Desactiva el modo fantasma para hacer match. | Turn off ghost mode to match. | F30 RF-30 |
| block.confirm.title | ¿Bloquear a {name}? | Block {name}? | F40 RF-17 |
| block.confirm.body | No os veréis en el mapa ni en la lista, y si estáis conectados la conexión terminará. No le avisaremos. | You won't see each other on the map or list, and any connection between you will end. We won't tell them. | F40 §4 |
| block.confirm.action | Bloquear | Block | |
| block.done | Has bloqueado a {name}. | You've blocked {name}. | sin fuente: propuesto |
| blocked.title | Usuarios bloqueados | Blocked users | F40 RF-18 |
| blocked.empty | No has bloqueado a nadie. | You haven't blocked anyone. | sin fuente: propuesto |
| blocked.unblock | Desbloquear | Unblock | F40 RF-18 |
| report.title | Reportar | Report | F40 RF-14 |
| report.prompt | ¿Qué ocurre con este mood? | What's wrong with this mood? | sin fuente: propuesto (en reporte de persona: «con esta persona») |
| report.reason.sexual | Contenido sexual | Sexual content | F40 §4 (`reason`) |
| report.reason.harassment | Acoso u odio | Harassment or hate | F40 §4 |
| report.reason.violence | Violencia | Violence | F40 §4 |
| report.reason.spam | Spam | Spam | F40 §4 |
| report.reason.underage | Menor de edad | Underage person | F40 §4; cola prioritaria |
| report.reason.impersonation | Suplantación | Impersonation | F40 §4 |
| report.reason.other | Otro | Other | F40 §4 |
| report.text_placeholder | Cuéntanos más (opcional) | Tell us more (optional) | máx. 280 (contrato §3) |
| report.submit | Enviar | Send | |
| report.sent | Gracias. Revisaremos tu reporte. | Thanks. We'll review your report. | sin fuente: propuesto |
| report.block_prompt.title | ¿Bloquear también? | Block as well? | F40 RF-16 |
| report.block_prompt.body | No volveréis a veros. | You won't see each other again. | F40 RF-16; texto propuesto |
| moderation.rejected_generic | Esto no cumple las normas de Mood. | This doesn't follow Mood's rules. | F40 RF-25 (motivo genérico) |
| privacy.analytics.title | Ayudar a mejorar Mood | Help improve Mood | F51 RF-11 |
| privacy.analytics.body | Enviamos datos de uso anónimos. Nunca incluyen tu ubicación ni el contenido de tus moods. | We send anonymous usage data. It never includes your location or the content of your moods. | F51 RF-09 |

## 10. Ajustes
| key | es | en | notes |
|---|---|---|---|
| settings.tab | Ajustes | Settings | pestaña 3 |
| settings.profile | Perfil | Profile | F01 RF-26 |
| settings.profile.name | Nombre | Name | 2–30 |
| settings.profile.change_photo | Cambiar foto | Change photo | |
| settings.profile.email | Correo | Email | F01 RF-12 |
| settings.profile.email_confirm | Confirma tu contraseña para cambiar el correo. | Confirm your password to change your email. | F01 RF-12 (o reautenticar con Apple/Google) |
| settings.accounts | Cuentas conectadas | Connected accounts | |
| settings.spotify.status.connected | Conectado | Connected | F01 RF-16 |
| settings.spotify.status.not_connected | No conectado | Not connected | |
| settings.spotify.status.needs_premium | Requiere Premium | Needs Premium | |
| settings.spotify.status.error | Error | Error | |
| settings.spotify.status.reconnect | Reconectar | Reconnect | F01 §7 |
| settings.spotify.disconnect | Desconectar Spotify | Disconnect Spotify | |
| settings.spotify.disconnect.title | ¿Desconectar Spotify? | Disconnect Spotify? | F15 RF-03 |
| settings.spotify.disconnect.body | Se quitará la música de tu mood publicado. | The music will be removed from your published mood. | F01 RF-19; F15 RF-03 |
| settings.spotify.disconnected | Hemos quitado la música de tu mood. | We removed the music from your mood. | F01 RF-19 "con aviso"; texto propuesto |
| settings.privacy | Privacidad | Privacy | |
| settings.blocked | Usuarios bloqueados | Blocked users | |
| settings.radius | Radio de búsqueda | Search radius | F23 RF-01 |
| settings.radius.option | {count} m | {count} m | opciones 150, 300, 500 (predeterminado 500) |
| settings.radius.footer | Solo cambia lo que ves tú, no lo que otros ven de ti. | This only changes what you see, not what others see of you. | F23 RF-01 |
| settings.notifications | Notificaciones | Notifications | |
| settings.notifications.connections | Conexiones a mi mood | Connections to my mood | F51 RF-04 |
| settings.language | Idioma | Language | F63 |
| settings.language.system | Sistema | System | |
| settings.language.es | Español | Español | autónimo; no se traduce |
| settings.language.en | English | English | autónimo; no se traduce |
| settings.appearance | Apariencia | Appearance | F66 |
| settings.appearance.system | Sistema | System | |
| settings.appearance.light | Claro | Light | |
| settings.appearance.dark | Oscuro | Dark | |
| settings.legal | Legal | Legal | |
| settings.legal.terms | Términos de uso | Terms of Use | |
| settings.legal.privacy | Política de privacidad | Privacy Policy | |
| settings.legal.licenses | Licencias | Licenses | |
| settings.support | Soporte | Support | |
| settings.support.contact | Contacto | Contact us | |
| settings.support.report_problem | Reportar un problema | Report a problem | |
| settings.version | Versión {version} | Version {version} | F01 RF-32 |
| settings.sign_out | Cerrar sesión | Log out | |
| settings.sign_out.title | ¿Cerrar sesión? | Log out? | |
| settings.sign_out.body | Dejarás de aparecer en el mapa. Tu mood se guarda y se publicará de nuevo cuando vuelvas a entrar. | You'll stop showing on the map. Your mood is kept and will be published again when you log back in. | F01 RF-27 |
| settings.delete_account | Borrar cuenta | Delete account | |
| settings.delete.step1.title | ¿Borrar tu cuenta? | Delete your account? | F01 RF-28 (doble confirmación) |
| settings.delete.step1.body | Se borrarán ya tu perfil, tu mood, tus imágenes y tus conexiones. No se puede deshacer. | Your profile, mood, images and connections will be deleted right now. This can't be undone. | F01 RF-28; D-024 |
| settings.delete.step2.title | Confirma el borrado | Confirm deletion | |
| settings.delete.step2.body | Escribe {word} para confirmar. | Type {word} to confirm. | F01 RF-28; {word} = BORRAR (es) / DELETE (en) |
| settings.delete.confirm | Borrar mi cuenta | Delete my account | |
| settings.delete.done | Tu cuenta se ha borrado. | Your account has been deleted. | F01 RF-31 |

## 11. Notificaciones push
Se envían con `loc-key`/`loc-args` para que se localicen en el dispositivo. El contenido nunca incluye mood, ubicación ni distancia (F51 RF-07). Primer push a los 60 s; después agrupa en ventana de 10 min; silencio 23:00–08:00 (contrato §3). Tocar abre la lista de conectados (F51 RF-05).

| key | es | en | notes |
|---|---|---|---|
| push.connected.single | {name} se conectó a tu mood | {name} connected to your mood | F51 RF-01; título = "Mood" (nombre de la app) |
| push.connected.anonymous | Alguien se conectó a tu mood | Someone connected to your mood | F51 RF-01; también si el único conectado es anónimo |
| push.connected.group | {count} personas se conectaron a tu mood | {count} people connected to your mood | F51 RF-02; `{count}` ≥ 2; plural: other (es/en) |

## 12. Errores del servidor por code
La app traduce por `code` (contrato §1, F51 RF-17); el `message` del servidor no se muestra. Plantilla: `error.<code>`. Todos los de contrato §11 (18) más el de reserva.

| key | es | en | notes |
|---|---|---|---|
| error.validation_failed | Revisa los datos e inténtalo de nuevo. | Check your details and try again. | 422; si llega `fields`, usa los textos `error.validation.*` por campo |
| error.validation.title_required | Escribe un título. | Add a title. | campo `title` |
| error.validation.too_long | Te has pasado de {max} caracteres. | That's over {max} characters. | títulos (60), texto (280), reporte (280), nombre (30) |
| error.validation.name_length | El nombre debe tener entre 2 y 30 caracteres. | Your name must be 2 to 30 characters. | campo `displayName` |
| error.validation.no_links | El texto no puede incluir enlaces. | The text can't include links. | contrato §3 (se rechazan con `validation_failed`); ver contradicciones |
| error.validation.no_line_breaks | El título no puede tener saltos de línea. | The title can't have line breaks. | contrato §3 |
| error.validation.image_type | Usa una imagen JPEG, PNG o HEIC de hasta 10 MB. | Use a JPEG, PNG or HEIC image up to 10 MB. | contrato §3 |
| error.music_video_exclusive | Un mood no puede tener música y vídeo a la vez. | A mood can't have music and video at the same time. | 422; D-031 |
| error.version_conflict | Tu mood cambió en otro sitio. Cargamos la última versión; vuelve a intentarlo. | Your mood changed somewhere else. We loaded the latest version; try again. | 409; `If-Match`; texto propuesto |
| error.beta_closed | Beta cerrada. Puedes pedir acceso. | Closed beta. You can request access. | 403; pantalla completa en `beta.closed.*` |
| error.age_restricted | Mood es solo para mayores de 18 años. | Mood is for people 18 and over. | 403; pantalla completa en `auth.underage.*` |
| error.terms_required | Para continuar, acepta los Términos de uso y la Política de privacidad. | To continue, accept the Terms of Use and the Privacy Policy. | 403 |
| error.account_suspended | Tu cuenta está suspendida. Si quieres apelar, escríbenos a {supportEmail}. | Your account is suspended. To appeal, write to us at {supportEmail}. | 403; pantalla en `account.suspended.*` |
| error.out_of_range | Estás demasiado lejos para conectarte a este mood. | You're too far away to connect to this mood. | 403 |
| error.ghost_cannot_match | Con el modo fantasma activo solo puedes entrar como invitado. | With ghost mode on you can only join as a guest. | 409 |
| error.match_chain | Aquí no se puede hacer match ahora mismo. Puedes entrar como invitado. | You can't match here right now. You can join as a guest. | 409; cubre mood ya en match y matches entrantes propios (F30 RF-28) |
| error.connection_unavailable | No puedes conectarte a este mood ahora. | You can't connect to this mood right now. | 403; veto de 24 h (D-036); no revela el motivo |
| error.already_connected | Ya estás conectado a otro mood. | You're already connected to another mood. | 409; el cliente muestra antes `detail.connect_switch.*` |
| error.already_reported | Ya reportaste esto. Lo estamos revisando. | You've already reported this. We're looking into it. | 409; ver contradicciones (F40 RF-21 "se ignoran") |
| error.mood_hidden | Tu mood está en revisión y no se puede editar. Puedes despublicarlo. | Your mood is under review and can't be edited. You can unpublish it. | 403 |
| error.presence_implausible | No hemos podido validar tu ubicación. Prueba de nuevo en un momento. | We couldn't verify your location. Try again in a moment. | 422; se conserva la última celda válida |
| error.rate_limited | Vas muy rápido. Espera un momento y vuelve a probar. | You're going too fast. Wait a moment and try again. | 429 |
| error.unauthorized | Tu sesión ha caducado. Inicia sesión de nuevo. | Your session has expired. Log in again. | 401 tras fallar el refresh |
| error.not_found | No encontramos lo que buscas. Puede que ya no esté disponible. | We couldn't find what you're looking for. It may no longer be available. | 404 |
| error.video_quota | Ahora mismo no podemos comprobar vídeos. Inténtalo más tarde. | We can't check videos right now. Try again later. | 503 |
| error.unknown | Algo salió mal. Inténtalo de nuevo. | Something went wrong. Try again. | sin fuente: propuesto (códigos no catalogados y 5xx) |
| error.retry | Reintentar | Try again | botón común |

## 13. Estados vacíos y de red
| key | es | en | notes |
|---|---|---|---|
| network.offline_banner | Sin conexión | No connection | banner global (diseno-ux §2b) |
| network.write_failed | No se pudo completar. Comprueba tu conexión. | We couldn't complete that. Check your connection. | acciones de escritura: desconectar, bloquear, reportar, fantasma, ajustes (diseno-ux §2b); con **Reintentar**, sin cola |
| network.write_retry | Reintentar | Try again | |
| common.loading | Cargando… | Loading… | estado de carga (diseno-ux §5) |
| common.cancel | Cancelar | Cancel | |
| common.ok | Aceptar | OK | |
| common.close | Cerrar | Close | |
| common.done | Listo | Done | |
| common.save | Guardar | Save | |
| common.continue | Continuar | Continue | |
| common.not_now | Ahora no | Not now | |
| common.back | Atrás | Back | |
| common.open_settings | Abrir Ajustes | Open Settings | |
| empty.search_no_results | Sin resultados | No results | búsqueda de playlists; sin fuente: propuesto |
| empty.video_offline | Sin conexión: mostramos la miniatura guardada. | Offline: showing the saved thumbnail. | F14 §6; texto propuesto |
| empty.mood_unavailable | Este mood ya no está disponible | This mood is no longer available | reutiliza `detail.unavailable` |

## 14. Accesibilidad (etiquetas de VoiceOver)
Las etiquetas describen; las pistas (`hint`) dicen el resultado. Los estados nunca van solo por color (F64 RF-22).

| key | es | en | notes |
|---|---|---|---|
| a11y.tab.nearby | Cerca | Nearby | |
| a11y.tab.my_mood | Mi mood | My mood | |
| a11y.tab.settings | Ajustes | Settings | |
| a11y.segment.map | Vista de mapa | Map view | F64 RF-19: la lista es la alternativa |
| a11y.segment.list | Vista de lista | List view | |
| a11y.recenter | Recentrar el mapa en tu posición | Recenter the map on your position | |
| a11y.refresh | Actualizar los moods cercanos | Refresh nearby moods | |
| a11y.map.circle | Radio de búsqueda de {count} metros | Search radius of {count} meters | círculo del mapa |
| a11y.map.marker | {name}, {title}, {distance} | {name}, {title}, {distance} | marcador de persona |
| a11y.map.cluster | {count} personas en este punto | {count} people at this spot | hint: "Toca para ver la lista" / "Tap to see the list" |
| a11y.map.me | Tú. {status} | You. {status} | {status} = "Publicado" / "Modo fantasma, no eres visible" |
| a11y.card | {title}, de {name}, {distance}, {count} conectados | {title}, by {name}, {distance}, {count} connected | tarjeta; añade "con música" si procede; hint: "Abre el detalle" / "Opens details" |
| a11y.avatar | Avatar de {name} | {name}'s avatar | |
| a11y.avatar_initials | Iniciales {initials} | Initials {initials} | sin foto (F01 RF-13) |
| a11y.sheet.grabber | Cambiar tamaño de la hoja | Resize sheet | hoja inferior con detents |
| a11y.detail.connect_hint | Elige entrar como invitado o hacer match | Choose to join as a guest or match | |
| a11y.detail.disabled_reason | No disponible: {reason} | Unavailable: {reason} | {reason} = textos `detail.disabled.*` |
| a11y.images.carousel | Imagen {index} de {total} | Image {index} of {total} | sin avance automático |
| a11y.images.thumb | Imagen {index} de tu mood | Image {index} of your mood | editor |
| a11y.images.remove | Quitar imagen {index} | Remove image {index} | |
| a11y.images.move_earlier | Mover antes | Move earlier | acción personalizada de reordenar |
| a11y.images.move_later | Mover después | Move later | |
| a11y.images.in_review | En revisión, aún no visible | Under review, not visible yet | imagen `pending` |
| a11y.color.primary | Color principal {hex} | Main color {hex} | |
| a11y.color.secondary | Color secundario {hex} | Secondary color {hex} | |
| a11y.counter | {count} de {max} caracteres | {count} of {max} characters | contador de título y texto |
| a11y.cover | Carátula de {name} | Cover art for {name} | F15 §13 (texto alternativo) |
| a11y.spotify_logo | Spotify | Spotify | |
| a11y.video.thumb | Vídeo: {title}, de {channel}. Doble toque para reproducir. | Video: {title}, by {channel}. Double tap to play. | miniatura; en detalle sin conexión: "Conéctate para reproducir" |
| a11y.ghost.switch | Modo fantasma | Ghost mode | valor: "Activado. Nadie te ve en el mapa." / "On. No one sees you on the map." / "Desactivado" / "Off" |
| a11y.connect.banner | Conectado a {name} | Connected to {name} | |
| a11y.connect.disconnect_hint | Termina la conexión y restaura tu vista | Ends the connection and restores your view | |
| a11y.connect.mute_hint | Silencia la música sincronizada sin desconectarte | Mutes the synced music without disconnecting you | |
| a11y.connect.count | {count} personas conectadas | {count} people connected | plural: one "1 persona conectada" // other |
| a11y.owner.row | {name}, {mode} | {name}, {mode} | {mode} = Invitado / Match |
| a11y.announce.reconnecting | Reconectando | Reconnecting | anuncio al cambiar de estado |
| a11y.announce.ended | La conexión terminó | The connection ended | anuncio |
| a11y.announce.mood_changed | El mood de {name} ha cambiado | {name}'s mood changed | anuncio al llegar `mood.updated`; sin spam: solo el último (F30 §8) |
| a11y.announce.music_changed | La playlist ha cambiado | The playlist changed | anuncio |
| a11y.menu.more | Más opciones | More options | ⋯ |
| a11y.badge.match | En match | In a match | icono + texto |
| a11y.status.in_review | Tu mood está en revisión | Your mood is under review | |
| a11y.empty.nearby | No hay moods cerca ahora | There are no moods nearby right now | |

## Contradicciones y huecos detectados entre documentos
1. **Verificación y recuperación de contraseña:** ✅ **Resuelto (D-037)**. F01 RF-02/RF-03 hablan de "correo de verificación" y de un **enlace de un solo uso que caduca a las 60 minutos** (sic); `contrato-tecnico.md` §2/§3 fija un **código de 6 dígitos, 15 min, 5 intentos**. Se siguió el contrato (precedencia). F01 RF-03 debería actualizarse.
2. **Tokens de Spotify:** ✅ **Resuelto (D-037)**. `privacidad-permisos.md` §1 dice "Servidor cifrado" y F01 RF-19/§8 mencionan tokens remotos y `tokens cifrados`; D-033, F15 §12, F60 RF-19 y contrato §10 dicen **solo en el dispositivo**. Afecta al texto de privacidad y a `settings.spotify.disconnect.*`.
3. **Cadencia de pushes:** ✅ **Resuelto (D-037)**. F51 RF-03 (1 push cada 5 min, máx. 10/día; silencio ❓) frente a contrato §3 (primer push a los 60 s, luego agrupa en 10 min; silencio 23:00–08:00 fijo). Afecta a `push.connected.*`; no cambia el texto.
4. **Etiqueta del botón de invitado:** ✅ **Resuelto (D-037)**. F30 RF-01/F22 RF-14 "Entrar como invitado" frente a diseno-ux §3 "Conectar como invitado". Se usó la de los PRD.
5. **Texto de mood despublicado:** ✅ **Resuelto (D-037)**. F22 RF-17 "**Este** mood ya no está disponible" (detalle) frente a F30 RF-08 y contrato §7 "**El** mood ya no está disponible" (conexión). Se mantuvieron dos claves (`detail.unavailable`, `connect.owner_unpublished`).
6. **Reportar dos veces:** ✅ **Resuelto (D-037)**. F40 §4 "una sola vez" y contrato §11 `already_reported` (409) frente a F40 RF-21 "reportes repetidos... se ignoran" (sin error visible). Se mostró un mensaje para `already_reported`.
7. **Enlaces en el texto del mood:** ✅ **Resuelto (D-037)**. F10 §4/§14 (D-014) dicen "texto plano, no clicables" (sugiere permitir texto con URL); contrato §3 los **rechaza** con `validation_failed`. Se siguió el contrato (`error.validation.no_links`).
8. **Valor de `endReason`:** ✅ **Resuelto (D-037)**. F23 RF-12 y §5 usan `expulsado`; contrato §7 y F30 §9 usan `expelled` (no afecta al texto: siempre "La conexión terminó").
9. **Veto de 24 h tras 3 expulsiones** (F23 RF-15): ✅ resuelto en D-036 con `403 connection_unavailable` y el texto `error.connection_unavailable`.
10. **Superficies de "Reportar":** ✅ **Resuelto (D-037)**. diseno-ux §3 solo lo coloca en el ⋯ del detalle; F40 RF-14 también en la lista de conectados y en el perfil (que no tiene pantalla propia en v1).
11. **Correo de soporte/apelación:** ✅ resuelto en D-036: `{supportEmail}` = `support@mood.app`.
12. **Palabra de confirmación de borrado:** ✅ resuelto en D-036: `BORRAR` (es) / `DELETE` (en).
13. **Referencias obsoletas menores:** ✅ **Resuelto (D-037)**. `99-checklist-reproducibilidad.md` aún remite a "D-026 (beta de 10)" cuando D-030 fijó 5; no afecta a textos.
14. **Hueco de copy:** diseno-ux §9 deja ❓ el nombre y logotipo definitivos; el catálogo usa "Mood" (D-028, nombre de trabajo) en `auth.underage.*`, `beta.closed.*`, `plist.*`, `push.*`.

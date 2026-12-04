# Catálogo de textos (v1, es/en)

- **Estado:** Borrador v0.3 · **Última actualización:** 2026-12-04 (D-042) · **Decisiones:** D-033; **D-040** (nuevo concepto: se retiran las claves de título/texto/imágenes/vídeo/color, Invitado/Match, lista de conectados, expulsar y radio configurable, y se añaden las de vibras, compañía, sintonizar, interés, coincidencia, contactos y seguridad); **D-042** (veto oculto tras «Cortar sintonías», motivos de no elegibilidad visibles, `proximity` instantánea, sesión desplazada y caducada, registro neutro, banner de coincidencia en primer plano, contacto por tipo, recorte de avatar); **D-041** (doble ciego sin cuenta atrás, contador solo para el dueño y «Cortar sintonías», compañía en singular/plural, `agreed` sin horas, cambio de correo fuera de v1, claves de onboarding, Spotify y reportes)
- **Contador de claves:** 494 claves reales antes de D-041 (el encabezado anterior decía 493; recuento con script sobre las filas de tabla `| clave |`) → **520** tras D-041 (12 retiradas, 38 nuevas; `report.reason.sexual` y `.harassment` se renombran sin cambiar el recuento) → **536** tras D-042 (6 retiradas, 22 nuevas; recuento con script sobre las filas de tabla, sin contar las cabeceras `| key |`).
- **Para qué:** primera versión de todos los textos visibles de la app **Mood**, en español (idioma predeterminado, D-027/F63) e inglés, para volcarlos en `Localizable.xcstrings`, `InfoPlist.xcstrings` y los payloads de APNs. Derivado solo de `product/`; donde no hay fuente la nota dice **"sin fuente: propuesto"**.
- **Precedencia:** `02-decisiones.md` manda; después `contrato-tecnico.md`; después `diseno-ux.md`/`privacidad-permisos.md`; después los PRD. Las contradicciones detectadas están en la sección final.

## Convenciones
- **Claves:** `snake_case` con puntos (`area.pantalla.elemento`); nunca texto en código (F63 RF-14). Los `code` del servidor usan la clave `error.<code>` (F51 RF-17, contrato §1).
- **Variables:** `{name}` (nombre visible de otra persona, sin traducir), `{vibe}` (nombre de vibra, `vibe.*`), `{family}` (`family.*`), `{count}` (entero), `{hours}` (horas restantes), `{max}`, `{index}`, `{total}`, `{email}`, `{seconds}`, `{version}`, `{provider}`, `{playlist}`, `{distance}`, `{supportEmail}`. (Retiradas por D-040: `{title}`, `{channel}`.) En el String Catalog se mapean a `%@` / `%lld` con argumentos posicionales (`%1$@`).
- **Plurales:** variantes de String Catalog por categoría. Se escriben como `one: … // other: …` (en español `one` = 1; también se rellena `many` igual que `other` si Xcode lo exige). Los números usan formato local (F63 RF-16).
- **Longitud máxima:** las notas indican `máx. N` (caracteres visibles, es/en) cuando el espacio es limitado; sin indicación, puede envolver en varias líneas con Dynamic Type (F64 RF-20).
- **Texto de usuario no se traduce** (F63 RF-18): la frase del mood y los nombres de personas. Los nombres de las 12 vibras **sí** se traducen (`vibe.*`).
- **Idioma:** el del sistema si es es/en; si no, inglés; cambio manual en Ajustes (F63 RF-15).
- **Tono:** cercano y breve, sin jerga, tuteo (diseno-ux §8). Sin signos de exclamación salvo celebración. **Nunca** textos de rechazo hacia quien envía un interés (D-040, F35 §5.2).
- **Secciones nuevas (D-040):** §15 vibras, apertura y editor · §16 compañía, compatibilidad y sintonizar · §17 interés y coincidencia · §18 contactos y seguridad · §19 claves retiradas (D-040 y D-041). Se añaden al final para no renumerar §1–§14; las claves de `connect.*` y `mymood.*` se conservan con texto actualizado.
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
| auth.register.neutral.title | Revisa tu correo | Check your email | respuesta `202` neutra de `register` (D-042; contrato §3.1): **siempre** la misma pantalla, haya o no plaza en la beta o cuenta previa; propuesto |
| auth.register.neutral.body | Si ese correo puede registrarse, recibirás un código de 6 dígitos en unos minutos. Si no llega nada, solicita acceso a la beta. | If that email can sign up, you'll get a 6-digit code in a few minutes. If nothing arrives, request access to the beta. | no confirma ni niega que el correo esté en la allowlist ni que ya exista; propuesto |
| auth.register.neutral.request_access | Solicitar acceso | Request access | botón; abre la solicitud (`beta.request.*`); mismo texto que `beta.request.button` |
| session.displaced.title | Mood está abierto en otro dispositivo | Mood is open on another device | banner por cierre WS 4001 (D-042): el cliente **no** reconecta solo; propuesto |
| session.displaced.action | Usar aquí | Use here | botón del banner; reabre el WebSocket en este dispositivo |
| session.expired | Tu sesión ha caducado. Inicia sesión de nuevo. | Your session has expired. Log in again. | aviso tras fallar el refresh (D-042); mismo texto que `error.unauthorized`; botón = `auth.email.sign_in` |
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
| avatar.sheet.title | Foto de perfil | Profile photo | hoja al tocar el avatar (onboarding y Ajustes → Perfil); D-041; propuesto |
| avatar.take | Hacer foto | Take photo | abre la cámara (`NSCameraUsageDescription`); si está denegada: `permission.camera.denied` |
| avatar.choose | Elegir foto | Choose photo | PHPicker, sin permiso de fototeca (privacidad-permisos §2) |
| avatar.crop.title | Ajusta tu foto | Adjust your photo | pantalla de recorte cuadrado tras Hacer/Elegir foto (D-042); salida 512×512; propuesto |
| avatar.crop.hint | Arrastra y haz zoom para encuadrarla. | Drag and zoom to frame it. | propuesto |
| avatar.crop.confirm | Usar foto | Use photo | botón; «Cancelar» = `common.cancel` |
| onboarding.profile.name_rejected | Ese nombre no está permitido. Prueba con otro. | That name isn't allowed. Try another one. | F01 §7 (moderación de nombre) |
| onboarding.profile.name_limit | Has cambiado tu nombre demasiadas veces. Inténtalo más adelante. | You've changed your name too many times. Try again later. | F01 §7 (3 cambios/30 días); texto propuesto |
| onboarding.spotify.title | Conecta Spotify | Connect Spotify | F01 RF-14 |
| onboarding.spotify.body | Para oír las playlists de otros y compartir la tuya. | To listen to other people's playlists and share yours. | F01 RF-14 |
| onboarding.spotify.connect | Conectar Spotify | Connect Spotify |  · mismo texto que `settings.spotify.connect`; antes de abrir Spotify se muestra `spotify.connect.explain.*` |
| onboarding.spotify.skip | Saltar | Skip | F01 RF-14 |
| onboarding.spotify.no_premium | Sin Spotify Premium verás la música, pero no la oirás. | Without Spotify Premium you'll see the music but won't hear it. | F01 RF-18 |
| spotify.connect.explain.title | Antes de conectar Spotify | Before you connect Spotify | pantalla previa a autorizar (Ajustes, onboarding y editor); D-041; propuesto |
| spotify.connect.explain.body | Pasaremos a Spotify para que des permiso y volverás aquí. Después Spotify se abrirá un momento para poder reproducir. Solo leemos tus playlists y lo que suena; los permisos se guardan en tu móvil. | We'll take you to Spotify to give permission, then bring you back. Spotify will then open briefly so it can play music. We only read your playlists and what's playing; permissions are stored on your phone. | D-033/D-035 (dos flujos: PKCE y App Remote; tokens solo en el dispositivo); propuesto |
| spotify.connect.explain.continue | Continuar a Spotify | Continue to Spotify | botón; lanza `ASWebAuthenticationSession`; «Ahora no» = `common.not_now` |
| onboarding.location.title | Tu ubicación, siempre aproximada | Your location, always approximate | F01 RF-21 |
| onboarding.location.body | Usamos tu ubicación solo con la app abierta. Calculamos una zona aproximada en tu móvil y nunca compartimos tu posición exacta. | We only use your location while the app is open. We work out an approximate area on your phone and never share your exact position. | F01 RF-21; D-022 |
| onboarding.location.continue | Continuar | Continue | lanza el diálogo del sistema ("Mientras se usa la app") |
| onboarding.location.precise_hint | Elige «Precisa» en el aviso del sistema: la necesitamos para calcular tu zona. Nunca la compartimos. | Choose "Precise" in the system prompt: we need it to work out your area. We never share it. | F01 RF-21; F40 RF-13 (ubicación precisa ≤ 100 m); propuesto |
| onboarding.notifications.title | Entérate cuando haya una coincidencia | Find out when you get a match | F01 RF-23; F35 RF-11 (D-040; antes «cuando alguien se conecte») |
| onboarding.notifications.body | Te avisamos cuando alguien cerca también quiera conocerte. Puedes cambiarlo cuando quieras. | We'll let you know when someone nearby also wants to meet you. You can change this anytime. | F01 RF-23; F35 RF-11; privacidad-permisos §2 (D-040) |
| onboarding.notifications.allow | Activar avisos | Turn on alerts | |
| onboarding.notifications.skip | Ahora no | Not now | la app funciona igual |
| onboarding.first_mood.title | Crea tu primer mood | Create your first mood | F01 RF-25 |
| onboarding.first_mood.body | Cuéntales a los demás cómo estás. | Tell others how you're feeling. | sin fuente: propuesto |
| onboarding.first_mood.skip | Ahora no | Not now | F01 RF-25 |
| onboarding.no_mood_notice | Aún no tienes mood | You don't have a mood yet | F01 RF-25 (aviso en el mapa al saltar) |
| onboarding.ladder.1.title | Siente la compañía | Feel the company | escalera de niveles (diseno-ux §2), paso 1 · nivel 0; D-041; propuesto |
| onboarding.ladder.1.body | Publica tu mood y mira cuánta gente cerca siente algo parecido. Sin nombres, sin likes. | Publish your mood and see how many people nearby feel something similar. No names, no likes. | nivel 0 (F20); propuesto |
| onboarding.ladder.2.title | Sintoniza | Tune in | paso 2 · nivel 1 |
| onboarding.ladder.2.body | Toca a alguien cerca para ver su mood y oír su música en directo. Solo sabrá que alguien sintoniza, no que eres tú. | Tap someone nearby to see their mood and hear their music live. They'll only know someone is tuned in, not that it's you. | nivel 1 (F30 RF-06); propuesto |
| onboarding.ladder.3.title | Conoce a alguien, si quieres | Meet someone, if you like | paso 3 · niveles 2 y 3 |
| onboarding.ladder.3.body | Si te abres a conocer, puedes decir «me apetece conocerte». Solo se sabe si es mutuo, y nada se revela sin que los dos aceptéis. | If you open up to meeting people, you can say "I'd like to meet you". It only shows if it's mutual, and nothing is revealed unless you both agree. | niveles 2 y 3 (F35 RF-02); doble ciego; propuesto |
| beta.closed.title | Beta cerrada | Closed beta | F01 RF-09; F60 RF-21 |
| beta.closed.body | Mood está en beta privada. Si quieres entrar, pide acceso con tu correo. | Mood is in private beta. If you'd like in, request access with your email. | F60 RF-21 |
| beta.request.button | Solicitar acceso | Request access | unificado con `auth.register.neutral.request_access` (D-042) |
| beta.request.sent | Solicitud enviada. Si hay plaza, te escribiremos. | Request sent. If there's room, we'll get in touch. | contrato §2: respuesta neutra siempre; texto propuesto |
| account.suspended.title | Cuenta suspendida | Account suspended | F01 RF-07; diseno-ux §2b |
| account.suspended.body | Tu cuenta está suspendida y no puedes entrar por ahora. Si crees que es un error, escríbenos a {supportEmail}. | Your account is suspended and you can't log in for now. If you think this is a mistake, write to us at {supportEmail}. | F40 RF-28 (apelación por correo); {supportEmail} = `support@mood.app` (D-036) |
| account.suspended.until | Tu cuenta vuelve a estar disponible el {date}. | Your account will be available again on {date}. | solo si la suspensión es temporal (`fields.suspendedUntil`); propuesto |
| account.banned.title | Cuenta desactivada | Account disabled | diseno-ux §2b |
| account.banned.body | Tu cuenta ya no puede usar Mood. Si quieres apelar, escríbenos a {supportEmail}. | Your account can no longer use Mood. To appeal, write to us at {supportEmail}. | F40 RF-28; {supportEmail} = `support@mood.app` |

## 2. Permisos e Info.plist
Los textos `NSxxxUsageDescription` van en `InfoPlist.xcstrings` (es/en). **No se incluye `NSPhotoLibraryUsageDescription`** (se usa PHPicker sin permiso, privacidad-permisos §2) ni claves de ubicación "siempre" o de red local (no se solicitan).

| key | es | en | notes |
|---|---|---|---|
| plist.NSLocationWhenInUseUsageDescription | Para mostrarte moods cerca y que otros te vean si quieres. Solo usamos una zona aproximada. | To show you nearby moods and, if you choose, let others see yours. We only use an approximate area. | privacidad-permisos §2 (texto literal es); clave `NSLocationWhenInUseUsageDescription` |
| plist.NSCameraUsageDescription | Para hacerte una foto de perfil. | To take your profile photo. | D-040: el mood ya no lleva imágenes; solo avatar (F01 RF-13); clave `NSCameraUsageDescription` |
| plist.NSLocationTemporaryUsageDescriptionDictionary.NearbyPrecision | Mood necesita tu ubicación precisa para calcular tu zona aproximada y mostrarte moods cerca. Nunca compartimos tu posición exacta. | Mood needs your precise location to work out your approximate area and show you nearby moods. We never share your exact position. | precisión temporal (F40 RF-13, contrato §4); clave `NSLocationTemporaryUsageDescriptionDictionary` con la entrada `NearbyPrecision`; el cliente llama a `requestTemporaryFullAccuracyAuthorization(withPurposeKey: "NearbyPrecision")` si `reducedAccuracy`; D-041; ❓ nombre de la entrada propuesto |
| permission.location.denied.title | Ubicación desactivada | Location is off | F01 RF-22; F20 RF-19 |
| permission.location.denied.body | Sin ubicación puedes editar tu mood, pero no ver a otros ni que te vean. | Without location you can edit your mood, but you can't see others or be seen. | F01 RF-22 |
| permission.location.open_settings | Abrir Ajustes | Open Settings | acceso a Ajustes del sistema |
| permission.location.limited_banner | Modo limitado: activa la ubicación para ver moods cerca. | Limited mode: turn on location to see nearby moods. | F01 §6 (estado "modo limitado"); texto propuesto; máx. 60 |
| permission.camera.denied | Mood no puede usar la cámara. Actívala en Ajustes o elige una foto de tu fototeca. | Mood can't use the camera. Turn it on in Settings or pick a photo from your library. | F01 RF-13 (avatar; D-040: ya no aplica al mood) |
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
| nearby.ghost_indicator | Modo fantasma: no eres visible | Ghost mode: you're not visible | F20 RF-05; F40 RF-01; icono + texto; única clave del indicador (en mapa, lista y Mi mood; se retira `ghost.indicator`, D-041) |
| nearby.cluster | one: {count} persona // other: {count} personas | one: {count} person // other: {count} people | marcador agrupado por celda (F20 RF-04) |
| nearby.cluster.sheet.title | one: {count} persona en este punto // other: {count} personas en este punto | one: {count} person at this spot // other: {count} people at this spot | título de la hoja que abre el toque en un grupo del mapa (D-042); lista las tarjetas del grupo; cada una abre el detalle |
| nearby.open_indicator | Abierto a conocer | Open to meeting people | indicador en tarjeta y detalle; icono + texto; reutiliza `openness.open` (D-040) |
| nearby.music_indicator | Con música | Has music | indicador en tarjeta (F20 regla 3); icono + texto |
| distance.band_lt_150 | Menos de 150 m | Under 150 m | contrato §4 (`lt_150`) |
| distance.band_150_300 | 150–300 m | 150–300 m | contrato §4 (`150_300`) |
| distance.band_300_500 | 300–500 m | 300–500 m | contrato §4 (`300_500`) |
| nearby.limit_notice | Mostramos las 100 personas más cercanas. | Showing the 100 closest people. | F20 §7 "se informa" |
| nearby.low_accuracy | No tenemos tu ubicación con precisión; usamos la última conocida. | We can't get your precise location; using the last known one. | F20 §7 "se informa"; texto propuesto |
| nearby.empty.title | No hay moods cerca ahora | There are no moods nearby right now | F20 RF-10 (texto literal) |
| nearby.empty.publish | Publicar mi mood | Publish my mood | acción de F20 RF-10; «Reintentar» = `common.retry` |
| nearby.empty.invite | Invitar a alguien | Invite someone | acción de F20 RF-10; abre la hoja de compartir del sistema |
| nearby.no_location.title | Necesitamos tu ubicación | We need your location | F20 RF-19 (pantalla explicativa) |
| nearby.no_location.body | Sin ella no podemos mostrarte moods cerca ni que te vean. Solo usamos una zona aproximada, y solo con la app abierta. | Without it we can't show you nearby moods or let others see you. We only use an approximate area, and only while the app is open. | F20 RF-19; F40 RF-13 |
| nearby.no_location.action | Abrir Ajustes | Open Settings | |
| nearby.offline_notice | Sin conexión. Te mostramos lo último que cargamos. | You're offline. Showing what we loaded last. | F20 §8 (aviso + reintentar) |

## 4. Detalle de mood
| key | es | en | notes |
|---|---|---|---|
| detail.disabled.out_of_range | Estás fuera del radio de este mood, así que no puedes sintonizar. | You're outside this mood's range, so you can't tune in. | F30 RF-02; explicación del botón |
| detail.menu | Más opciones | More options | ⋯; también a11y |
| detail.report | Reportar | Report | F40 RF-14 |
| detail.block | Bloquear | Block | F40 RF-17 |
| detail.unavailable | Este mood ya no está disponible | This mood is no longer available | F22 RF-17 (mood despublicado mientras se mira) |
| detail.preview_note | Previsualización: la música no suena hasta que alguien sintonice. | Preview: music won't play until someone tunes in. | F10 RF-09; texto propuesto; máx. 70 |
| detail.music.none_now | Sin música ahora | No music right now | F15 RF-12; contrato §3 (10 min sin renovar) |
| detail.music.unavailable | No disponible | Unavailable | F15 §9 (playlist borrada o privada) |

## 5. Mood conectado (pantalla completa)
| key | es | en | notes |
|---|---|---|---|
| connect.banner | Sintonizando con {name} | Tuned in to {name} | banner superior de «Mood conectado» (F30 §7); la clave se conserva |
| connect.minimize | Minimizar | Minimize | botón en Mood conectado (D-039) |
| connect.minibar | Sintonizando con {name} · Volver | Tuned in to {name} · Return | mini-barra sobre la barra de pestañas (D-039, F30 RF-07) |
| connect.disconnect | Dejar de sintonizar | Stop tuning in | F30 RF-07; siempre visible; la clave se conserva |
| connect.mute_music | Silenciar música | Mute music | diseno-ux §2 |
| connect.unmute_music | Activar música | Unmute music | F30 RF-12 |
| connect.music_muted | Música silenciada | Music muted | estado; icono + texto |
| connect.reconnecting | Reconectando… | Reconnecting… | F34 RF-20; conserva el último estado |
| connect.reconnect_failed.title | No conseguimos reconectar | We couldn't reconnect | F34 RF-21 (a los 60 s) |
| connect.reconnect_failed.body | Revisa tu conexión. Puedes reintentar o dejar de sintonizar. | Check your connection. You can try again or stop tuning in. | F30 RF-21; botón «Reintentar» = `common.retry` |
| connect.ended | La conexión terminó | The connection ended | genérico siempre (F30 RF-09): bloqueo, borrado, `lost`, `replaced`, `revoked` (**Cortar sintonías**, D-041), `banned`, cierre WS, y 2 h del oyente fuera del radio del mood (D-041); al oyente solo se le emite `ended` u `owner_unpublished` (D-042 punto 4): el resto de motivos llega como `ended`; sin expulsión (D-040) |
| connect.owner_unpublished | El mood ya no está disponible | The mood is no longer available | solo `owner_unpublished` (F30 RF-08) |
| connect.music_changed | {name} cambió la música. Ahora suena «{playlist}». | {name} changed the music. Now playing "{playlist}". | F30 RF-12 (aviso visible; cambio ≤ 1 cada 10 s); texto propuesto; máx. 80 |
| connect.music.no_spotify | Ves la música, no la oyes | You can see the music, but not hear it | diseno-ux §5; D-009 |
| connect.music.no_spotify_body | Conecta Spotify para oírla. | Connect Spotify to listen. | F30 RF-13 (acceso para conectar) |
| connect.music.no_premium_body | Para oírla necesitas Spotify Premium. | You need Spotify Premium to listen. | F15 RF-17 |
| connect.music.unavailable | No podemos reproducir con tu cuenta de Spotify. Sigues viendo qué suena. | We can't play music with your Spotify account. You can still see what's playing. | estado `unavailable` (p. ej. cuenta Free); ❓ F15 aún no ha probado la cuenta Free (spike-spotify); propuesto |
| connect.music.paused_on_return | Hemos pausado la música al volver a la app. Pulsa ▶ para seguir. | We paused the music when you came back to the app. Tap ▶ to continue. | Spotify recomienda desconectar App Remote en segundo plano (F15 §9); al volver a primer plano la música queda en pausa; propuesto |
| connect.music.no_device_body | Al pulsar ▶ abriremos Spotify un momento para reproducir y volverás aquí. | When you tap ▶ we'll open Spotify briefly to play the music, and you'll come back here. | D-035: App Remote despierta Spotify si está cerrado (ya no hace falta tener Spotify abierto); se conserva la clave; propuesto |
| connect.music.not_installed_body | Necesitas la app de Spotify para oírla. | You need the Spotify app to listen. | F15 RF-17; botón "Obtener Spotify" |
| connect.music.error | No pudimos reproducir la música. El resto sigue funcionando. | We couldn't play the music. Everything else still works. | F15 §9; texto propuesto |
| connect.music.rate_limited | Spotify va lento. Lo reintentamos en un momento. | Spotify is slow right now. We'll retry shortly. | F15 §9 "se informa si persiste"; texto propuesto |
| spotify.open | Abrir en Spotify | Open in Spotify | diseno-ux §4b |
| spotify.get | Obtener Spotify | Get Spotify | diseno-ux §4b (si no está instalada) |
| spotify.play_pause | Reproducir / Pausar | Play / Pause | solo controles de play/pausa (diseno-ux §4b) |

## 6. Mi mood y editor
| key | es | en | notes |
|---|---|---|---|
| mymood.tab | Mi mood | My mood | pestaña 2 (diseno-ux §2); máx. 10 |
| mymood.ghost.title | Modo fantasma | Ghost mode | interruptor arriba de la pestaña |
| mymood.ghost.subtitle | Ves y sintonizas sin aparecer en el mapa. No puedes estar abierto a conocer ni recibir sintonías nuevas. | See and tune in without showing on the map. You can't be open to meeting people or get new tune-ins. | interruptor en Mi mood (diseno-ux §2); F40 §4; F40 RF-05; D-041 punto 4 (fantasma impide sintonías nuevas); su explicación está en `ghost.explainer.*` |
| mymood.status.published | Publicado | Published | |
| mymood.status.unpublished | Sin publicar | Not published | |
| mymood.status.publishing | Publicando… | Publishing… | hasta ≤ 5 s (diseno-ux §2b) |
| mymood.status.in_review | Tu mood está en revisión | Your mood is under review | F40 RF-20 (texto literal) |
| mymood.in_review.body | Lo hemos ocultado mientras lo revisamos. No puedes editarlo, pero sí despublicarlo. | We've hidden it while we review it. You can't edit it, but you can unpublish it. | F40 §7; diseno-ux §2b |
| mymood.edit | Editar | Edit | |
| mymood.preview | Previsualizar | Preview | |
| mymood.unpublish | Despublicar | Unpublish | |
| mymood.empty.title | Aún no tienes mood | You don't have a mood yet | F01 RF-25 |
| mymood.empty.body | Elige cómo te sientes para que los demás lo vean y sepas cuánta gente siente algo parecido. | Pick how you feel so others can see it and you can find out how many people feel something similar. | sin fuente: propuesto (D-040) |
| mymood.empty.create | Crear mi mood | Create my mood | sin fuente: propuesto |
| editor.title.new | Nuevo mood | New mood | |
| editor.title.edit | Editar mood | Edit mood | |
| editor.counter | {count}/{max} | {count}/{max} | contador de la frase (60); no se puede exceder (F10 RF-03) |
| editor.field.music | Música | Music | |
| editor.publish | Publicar | Publish | sin mood activo (diseno-ux §2b) |
| editor.save_changes | Guardar cambios | Save changes | editando uno publicado; vuelve a moderar |
| editor.preview | Previsualizar | Preview | F10 RF-07 |
| editor.public_notice | Cualquiera cerca de ti verá tu vibra, tu frase y tu música. | Anyone near you will see your vibe, phrase and music. | F10 §9 «el editor lo indica»; texto propuesto |
| editor.discard.title | ¿Descartar cambios? | Discard changes? | F10 RF-11 |
| editor.discard.body | Si sales ahora, perderás los cambios sin guardar. | If you leave now, you'll lose unsaved changes. | |
| editor.discard.confirm | Descartar | Discard | |
| editor.discard.keep_editing | Seguir editando | Keep editing | |
| editor.unpublish.title | ¿Despublicar tu mood? | Unpublish your mood? | F10 §6 (confirmación) |
| editor.unpublish.body | Dejará de verse, se retirarán tus intereses y terminarán tus coincidencias activas. Quienes sintonizan se desconectarán. | It will disappear, your interests will be withdrawn and your active matches will end. Anyone tuned in will be disconnected. | F10 RF-07; F35 RF-08/RF-10 |
| editor.unpublish.confirm | Despublicar | Unpublish | |
| editor.toast.published | Mood publicado | Mood published | sin fuente: propuesto |
| editor.toast.saved | Cambios guardados | Changes saved | sin fuente: propuesto |
| editor.toast.unpublished | Mood despublicado | Mood unpublished | sin fuente: propuesto |
| editor.error.network | Sin conexión. Tu borrador está guardado en el móvil y podrás publicarlo cuando vuelvas a tener red. | You're offline. Your draft is saved on this phone and you can publish it once you're back online. | F10 §6; diseno-ux §2b (`network_error`) |
| editor.error.moderation | No podemos publicar esto porque no cumple las normas de Mood. Edítalo y prueba de nuevo. | We can't publish this because it doesn't follow Mood's rules. Edit it and try again. | F40 RF-25 "motivo genérico" |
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

## 7. Mis moods (retirada, D-040)
Sección retirada: los moods guardados (F16) pasan a backlog. Las claves `saved.*` están listadas en §19.

## 8. Quién sintoniza (contador, sin lista)
El dueño ve **solo cuántas** personas sintonizan, nunca quiénes (F30 §5.5). No hay lista, marcas de modo, expulsión ni veto.

| key | es | en | notes |
|---|---|---|---|
| mymood.listeners | one: {count} persona sintoniza contigo // other: {count} personas sintonizan contigo | one: {count} person is tuned in to you // other: {count} people are tuned in to you | **solo el dueño** (D-041): `GET /me/mood` y WS `mood.counter` al dueño; sin lista; en Mi mood debajo de la compañía |
| mymood.listeners.none | Nadie sintoniza contigo ahora. | Nobody is tuned in to you right now. | estado en cero; propuesto |
| mymood.listeners.note | Solo ves cuántas personas sintonizan, no quiénes. | You only see how many people are tuned in, not who. | F30 RF-16/RF-17; privacidad del dueño; propuesto |
| mymood.listeners.cut | Cortar sintonías | Cut tune-ins | botón del dueño en Mi mood (visible si el contador > 0); `POST /me/mood/listeners/cut`; D-041 |
| mymood.listeners.cut.title | ¿Cortar todas las sintonías? | Cut all tune-ins? | confirmación; propuesto |
| mymood.listeners.cut.body | Terminarán todas las sintonías que recibes ahora. Quien sintonizaba verá que la conexión terminó, sin más explicación, y no podrá volver a sintonizar contigo durante 30 días. Para que no entre nadie nuevo, pasa a modo fantasma. | All the tune-ins you're getting right now will end. Whoever was tuned in will see the connection ended, with no further explanation, and won't be able to tune in to you again for 30 days. To stop new ones, switch to ghost mode. | D-041 punto 4 y **D-042 punto 1** (`endReason=revoked`; **veto oculto de 30 días**: el oyente recibe `404` al intentar sintonizar y no ve texto propio, solo `connect.ended`; el dueño no sabe quiénes eran); solo el fantasma impide sintonías nuevas; propuesto |
| mymood.listeners.cut.confirm | Cortar sintonías | Cut tune-ins | botón destructivo |
| mymood.listeners.cut.done | Sintonías cortadas | Tune-ins cut | toast; propuesto |

## 9. Privacidad, fantasma, bloqueo y reportes
| key | es | en | notes |
|---|---|---|---|
| ghost.explainer.title | Modo fantasma | Ghost mode | F40 RF-07 (primer uso) |
| ghost.explainer.sees | Sigues viendo a los demás. | You still see everyone else. | F40 RF-07 |
| ghost.explainer.hidden | Nadie te ve en el mapa ni en la lista. | No one sees you on the map or list. | F40 RF-07 |
| ghost.explainer.owner_counts | Si sintonizas con un mood, su dueño cuenta tu sintonía, pero no sabe quién eres. | If you tune in to a mood, its owner counts your tune-in but doesn't know who you are. | F30 §5.6; el dueño solo ve el contador (D-041) |
| ghost.explainer.no_match | No puedes estar abierto a conocer mientras esté activo. | You can't be open to meeting people while it's on. | F40 RF-05; F35 §4.2 (D-040) |
| ghost.explainer.keeps | Tus sintonías actuales no cambian. | Your current tune-ins don't change. | F30 §8 (D-040) |
| ghost.explainer.no_new_tunes | Nadie nuevo podrá sintonizar contigo. | No one new will be able to tune in to you. | D-041 punto 4 |
| ghost.explainer.forces_company | Si estabas abierto a conocer, pasarás a Solo compañía y se retirarán tus intereses pendientes. | If you were open to meeting people, you'll switch to Company only and your pending interests will be withdrawn. | contrato §14; F40 RF-05; D-041 punto 8 |
| ghost.explainer.matches | Tus coincidencias siguen, pero ya no indicamos si estáis cerca. | Your matches stay, but we no longer show whether you're nearby. | D-041 punto 8 (`proximity` deja de devolverse) |
| ghost.explainer.activate | Activar | Turn on | |
| ghost.explainer.cancel | Ahora no | Not now | |
| ghost.open_requires_off | Desactiva el modo fantasma para abrirte a conocer. | Turn off ghost mode to be open to meeting people. | F40 RF-05; F10 criterios (sustituye a `ghost.match_requires_off`) |
| block.confirm.title | ¿Bloquear a {name}? | Block {name}? | F40 RF-17 |
| block.confirm.body | No os veréis en el mapa ni en la lista, y cualquier sintonía, interés o coincidencia entre vosotros terminará. No le avisaremos. | You won't see each other on the map or list, and any tune-in, interest or match between you will end. We won't tell them. | F40 §4; F35 RF-09 (D-040) |
| block.confirm.action | Bloquear | Block | |
| block.done | Has bloqueado a {name}. | You've blocked {name}. | sin fuente: propuesto |
| blocked.title | Usuarios bloqueados | Blocked users | F40 RF-18 |
| blocked.empty | No has bloqueado a nadie. | You haven't blocked anyone. | sin fuente: propuesto |
| blocked.unblock | Desbloquear | Unblock | F40 RF-18 |
| report.title | Reportar | Report | F40 RF-14 |
| report.prompt | ¿Qué ocurre con este mood? | What's wrong with this mood? | sin fuente: propuesto; reporte de un mood (desde el detalle); para una persona (coincidencia) `report.prompt.person` |
| report.prompt.person | ¿Qué ocurre con esta persona? | What's wrong with this person? | reporte desde «Esto no va bien» (F35 §5.9); propuesto |
| report.reason.sexual_content | Contenido sexual | Sexual content | F40 §4 (`reason`) · valor del enum `ReportReason`: `sexual_content` (OpenAPI; la clave = valor) |
| report.reason.harassment_hate | Acoso u odio | Harassment or hate | F40 §4 · valor del enum `ReportReason`: `harassment_hate` (OpenAPI; la clave = valor) |
| report.reason.violence | Violencia | Violence | F40 §4 · valor del enum `ReportReason`: `violence` (OpenAPI; la clave = valor) |
| report.reason.spam | Spam | Spam | F40 §4 · valor del enum `ReportReason`: `spam` (OpenAPI; la clave = valor) |
| report.reason.underage | Menor de edad | Underage person | F40 §4; cola prioritaria · valor del enum `ReportReason`: `underage` (OpenAPI; la clave = valor) |
| report.reason.impersonation | Suplantación | Impersonation | F40 §4 · valor del enum `ReportReason`: `impersonation` (OpenAPI; la clave = valor) |
| report.reason.other | Otro | Other | F40 §4 · valor del enum `ReportReason`: `other` (OpenAPI; la clave = valor) |
| report.text_placeholder | Cuéntanos más (opcional) | Tell us more (optional) | máx. 280 (contrato §3) |
| report.submit | Enviar | Send | |
| report.sent | Gracias. Revisaremos tu reporte. | Thanks. We'll review your report. | sin fuente: propuesto; el orden de la hoja es reportar primero y, después, `report.block_prompt.*` (D-041 punto 10) |
| report.block_prompt.title | ¿Bloquear también? | Block as well? | F40 RF-16; se muestra **después** de enviar el reporte («Bloquear y reportar» reporta primero y bloquea después, D-041) |
| report.block_prompt.body | No volveréis a veros. | You won't see each other again. | F40 RF-16; texto propuesto |
| privacy.analytics.title | Ayudar a mejorar Mood | Help improve Mood | F51 RF-11 |
| privacy.analytics.body | Enviamos datos de uso anónimos. Nunca incluyen tu ubicación ni el contenido de tus moods. | We send anonymous usage data. It never includes your location or the content of your moods. | F51 RF-09 |

## 10. Ajustes
| key | es | en | notes |
|---|---|---|---|
| settings.tab | Ajustes | Settings | pestaña 3 |
| settings.profile | Perfil | Profile | F01 RF-26 |
| settings.profile.name | Nombre | Name | 2–30 |
| settings.profile.change_photo | Cambiar foto | Change photo | |
| settings.profile.email_label | Correo | Email | solo lectura en Ajustes → Perfil (D-042); el cambio de correo no existe en v1; con Apple oculto se muestra el correo de retransmisión o se omite la fila |
| settings.profile.email_note | Por ahora no se puede cambiar. | It can't be changed for now. | subtexto de `settings.profile.email_label`; propuesto |
| settings.accounts | Cuentas conectadas | Connected accounts | |
| settings.spotify.connect | Conectar Spotify | Connect Spotify | botón en Ajustes → Cuentas conectadas cuando `status.not_connected`; abre antes `spotify.connect.explain.*`; D-041 |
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
| settings.contacts | Mis contactos | My contacts | F35 §6; fila de Ajustes → privacidad (D-040) |
| settings.how_it_works | Cómo funciona | How it works | fila de Ajustes (diseno-ux §2); reabre la escalera de `onboarding.ladder.*` (D-041) |
| settings.how_it_works.archive | Una coincidencia con acuerdo se archiva a los 7 días y libera uno de tus 3 huecos. Los contactos ya revelados no se pueden retirar. | A match with an agreement is archived after 7 days and frees one of your 3 slots. Contacts that were already revealed can't be taken back. | solo en Cómo funciona; D-041 punto 2; no se muestra en la fila de la coincidencia |
| settings.notifications | Notificaciones | Notifications | |
| settings.notifications.matches | Coincidencias | Matches | F35 RF-11; un único ajuste (D-040) que cubre los dos pushes; `notifyMatches`; sustituye a `settings.notifications.connections` |
| settings.notifications.matches.desc | Te avisamos cuando haya una coincidencia y cuando haya un acuerdo. Sin nombres ni detalles. | We'll let you know when there's a match and when you reach an agreement. No names or details. | F51 RF-05; propuesto |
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
| settings.delete.step1.body | Se borrarán ya tu perfil, tu mood, tus contactos, tus intereses y tus coincidencias. No se puede deshacer. | Your profile, mood, contacts, interests and matches will be deleted right now. This can't be undone. | F01 RF-28; D-024; F35 §11 (D-040) |
| settings.delete.step2.title | Confirma el borrado | Confirm deletion | |
| settings.delete.step2.body | Escribe {word} para confirmar. | Type {word} to confirm. | F01 RF-28; {word} = BORRAR (es) / DELETE (en) |
| settings.delete.confirm | Borrar mi cuenta | Delete my account | |
| settings.delete.done | Tu cuenta se ha borrado. | Your account has been deleted. | F01 RF-31 |

## 11. Notificaciones push
Los textos de los pushes viven en §17 (`push.match.created`, `push.match.agreed`) y se envían solo con `loc-key` (D-042) para localizarse en el dispositivo. No hay claves duplicadas aquí. El contenido nunca incluye mood, ubicación, distancia ni nombres (F51 RF-07, F35 RF-11).
- **Solo dos pushes** (F35 RF-11): coincidencia creada y acuerdo alcanzado. Sintonizar **no** notifica al dueño. La coincidencia se crea unos minutos después del interés mutuo (retraso aleatorio de 1–10 min) y el push llega a **ambas** personas a la vez (D-041). Del interés no se envía nada.
- **Cadencia y horario: manda `contrato-tecnico.md` §3** (D-041): sin agrupación ni cadencia de conexiones (se descartan 60 s / ventana de 10 min); respetan `notifyMatches` y el silencio 23:00–08:00 en la hora local (`User.timeZone`); los retenidos se envían a las 08:00 si siguen vigentes (F51 RF-04).
- **Payload:** `userInfo {type, matchId}` con `type` = `match_created` o `match_agreed` (D-042), y enlace `mood://match/{id}`; tope de 10 pushes/día; tocar abre la pantalla de la coincidencia o, si ya no existe, `match.unavailable` (F51 RF-06). Sin push con la app en primer plano (F51 RF-07): con `match.created` en primer plano se muestra el banner `match.banner.*` (D-042).

## 12. Errores del servidor por code
La app traduce por `code` (contrato §1, F51 RF-17); el `message` del servidor no se muestra. Plantilla: `error.<code>`. Los de contrato §11 vigentes más el de reserva. **D-040:** se retiran 4 códigos (`music_video_exclusive`, `match_chain`, `connection_unavailable`, `video_quota`) y los textos de campo `title_required` e `image_type`, y se añaden los 5 de F35 (`interest_not_allowed`, `not_compatible`, `already_interested`, `interest_limit`, `match_limit`). **`ghost_cannot_match` sigue vigente** con otro significado (el fantasma impide `open`): su texto es el de `ghost.open_requires_off` (ver «Mapa de códigos» al final de esta sección).

| key | es | en | notes |
|---|---|---|---|
| error.validation_failed | Revisa los datos e inténtalo de nuevo. | Check your details and try again. | 422; si llega `fields`, usa los textos `error.validation.*` por campo |
| error.validation.too_long | Te has pasado de {max} caracteres. | That's over {max} characters. | frase (60), reporte (280), nombre (30), etiqueta de contacto (20), valor de contacto (60) |
| error.validation.name_length | El nombre debe tener entre 2 y 30 caracteres. | Your name must be 2 to 30 characters. | campo `displayName` |
| error.validation.no_links | La frase no puede incluir enlaces. | The phrase can't include links. | F10 RF-03: `422 validation_failed` |
| error.validation.no_line_breaks | La frase no puede tener saltos de línea. | The phrase can't have line breaks. | F10 §4 |
| error.version_conflict | Tu mood cambió en otro sitio. Cargamos la última versión; vuelve a intentarlo. | Your mood changed somewhere else. We loaded the latest version; try again. | 409; `If-Match`; texto propuesto |
| error.beta_closed | Beta cerrada. Puedes solicitar acceso. | Closed beta. You can request access. | 403; pantalla completa en `beta.closed.*` |
| error.age_restricted | Mood es solo para mayores de 18 años. | Mood is for people 18 and over. | 403; pantalla completa en `auth.underage.*` |
| error.terms_required | Para continuar, acepta los Términos de uso y la Política de privacidad. | To continue, accept the Terms of Use and the Privacy Policy. | 403 |
| error.account_suspended | Tu cuenta está suspendida. Si quieres apelar, escríbenos a {supportEmail}. | Your account is suspended. To appeal, write to us at {supportEmail}. | 403; pantalla en `account.suspended.*` |
| error.out_of_range | Estás demasiado lejos para sintonizar con este mood. | You're too far away to tune in to this mood. | 403 |
| error.interest_not_allowed | Ahora mismo no puedes mostrar interés por esta persona. | You can't show interest in this person right now. | 403; F35 §9; no revela el motivo (bloqueo, fantasma, sanción, exclusión de 30 días F35, fuera de radio…) |
| error.not_compatible | Vuestros moods no encajan para conoceros ahora. | Your moods don't match for meeting right now. | 422; F35 §4.5 (otra familia); en la práctica el botón no aparece |
| error.already_interested | Ya has mostrado interés por esta persona. | You've already shown interest in this person. | 409; F35 §5.3 (vigente o dentro de los 7 días tras caducar o retirar, D-041) |
| error.interest_limit | Has enviado muchos intereses hoy. Prueba de nuevo más tarde. | You've sent a lot of interests today. Try again later. | 429; F35 §5.3 (10 nuevos cada 24 h); texto propuesto |
| error.match_limit | Ya tienes 3 coincidencias abiertas. Termina alguna para abrir otra. | You already have 3 open matches. End one to open another. | 403; F35 §5.10 (D-040); revisado en D-041: coincide con el contrato (máx. 3 `pending_choice` o `agreed`; un `agreed` libera cupo a los 7 días); se muestra junto a `match.many_active` |
| error.already_reported | Ya reportaste esto. Lo estamos revisando. | You've already reported this. We're looking into it. | 409; ver contradicciones (F40 RF-21 "se ignoran") |
| error.mood_hidden | Tu mood está en revisión y no se puede editar. Puedes despublicarlo. | Your mood is under review and can't be edited. You can unpublish it. | 403 |
| error.presence_implausible | No hemos podido validar tu ubicación. Prueba de nuevo en un momento. | We couldn't verify your location. Try again in a moment. | 422; se conserva la última celda válida |
| error.rate_limited | Vas muy rápido. Espera un momento y vuelve a probar. | You're going too fast. Wait a moment and try again. | 429 |
| error.unauthorized | Tu sesión ha caducado. Inicia sesión de nuevo. | Your session has expired. Log in again. | 401 tras fallar el refresh; la app muestra `session.expired` |
| error.not_found | No encontramos lo que buscas. Puede que ya no esté disponible. | We couldn't find what you're looking for. It may no longer be available. | 404 |
| error.unknown | Algo salió mal. Inténtalo de nuevo. | Something went wrong. Try again. | sin fuente: propuesto (códigos no catalogados y 5xx) |

**Mapa de códigos sin fila propia** (el cliente usa la clave de la derecha):
- `ghost_cannot_match` (409) → `ghost.open_requires_off`: **mapeo, no clave** (solo al publicar o editar con `openness=open` y fantasma activo; para el **interés** con fantasma el servidor devuelve `interest_not_allowed`, D-042 punto 12).
- `already_connected` (409) → **sin texto**: el cliente envía `replaceExisting=true` tras `detail.tune_switch.*`; si llegara, `error.unknown`.
- `target_not_open` y `not_compatible` **nunca llegan** como motivo de no elegibilidad (D-042 punto 5): el botón `interest.cta` no aparece. `error.not_compatible` solo cubre un 422 de carrera.
- Rechazo de un reporte sin relación con el objetivo o con cuenta de < 24 h (D-042 punto 6): ❓ pendiente de código en el contrato; mientras tanto `error.unknown`.
- `account_exists` (409, solo rutas sociales; `fields.provider`) → `auth.link.title` + `auth.link.body` con `{provider}`: **mapeo, no clave** (D-042).
- `validation_failed` con `fields.choice=locked` → `match.choice.locked`; con `fields.shareContact=contact_required` → `match.choice.contact_required`.
- Cualquier código no catalogado y los 5xx → `error.unknown`; el reintento usa `common.retry`.

## 13. Estados vacíos y de red
| key | es | en | notes |
|---|---|---|---|
| network.offline_banner | Sin conexión | No connection | banner global (diseno-ux §2b) |
| network.write_failed | No se pudo completar. Comprueba tu conexión. | We couldn't complete that. Check your connection. | acciones de escritura: dejar de sintonizar, interés, elegir, terminar, bloquear, reportar, fantasma, cortar sintonías, ajustes (diseno-ux §2b); con **Reintentar** (`common.retry`), sin cola |
| common.loading | Cargando… | Loading… | estado de carga (diseno-ux §5) |
| common.cancel | Cancelar | Cancel | |
| common.ok | Aceptar | OK | |
| common.close | Cerrar | Close | |
| common.done | Listo | Done | |
| common.save | Guardar | Save | |
| common.continue | Continuar | Continue | |
| common.not_now | Ahora no | Not now | |
| common.retry | Reintentar | Try again | **única** clave de «Reintentar» (sustituye a `nearby.empty.retry`, `connect.reconnect_failed.retry`, `network.write_retry` y `error.retry`) |
| common.back | Atrás | Back | |
| common.open_settings | Abrir Ajustes | Open Settings | |
| empty.search_no_results | Sin resultados | No results | búsqueda de playlists; sin fuente: propuesto |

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
| a11y.map.marker | {name}, {vibe}, {distance} | {name}, {vibe}, {distance} | marcador de persona; {vibe} = `vibe.*`; añade «abierto a conocer» si procede (D-040); el borde del marcador de bajo contraste es solo visual (F10 §4.1) |
| a11y.map.cluster | {count} personas en este punto | {count} people at this spot | hint: "Toca para ver la lista" / "Tap to see the list" |
| a11y.map.me | Tú. {status} | You. {status} | {status} = "Publicado" / "Modo fantasma, no eres visible" |
| a11y.card | {vibe}, de {name}, {distance} | {vibe}, by {name}, {distance} | tarjeta; añade «con música» y «abierto a conocer» si procede y la compatibilidad (`compat.*`); hint: «Abre el detalle» / «Opens details» (sin contador de conectados) |
| a11y.avatar | Avatar de {name} | {name}'s avatar | |
| a11y.avatar_initials | Iniciales {initials} | Initials {initials} | sin foto (F01 RF-13) |
| a11y.sheet.grabber | Cambiar tamaño de la hoja | Resize sheet | hoja inferior con detents |
| a11y.detail.disabled_reason | No disponible: {reason} | Unavailable: {reason} | {reason} = textos `detail.disabled.*` |
| a11y.counter | {count} de {max} caracteres | {count} of {max} characters | contador de la frase |
| a11y.cover | Carátula de {name} | Cover art for {name} | F15 §13 (texto alternativo) |
| a11y.spotify_logo | Spotify | Spotify | |
| a11y.ghost.switch | Modo fantasma | Ghost mode | valor: "Activado. Nadie te ve en el mapa." / "On. No one sees you on the map." / "Desactivado" / "Off" |
| a11y.connect.banner | Sintonizando con {name} | Tuned in to {name} |  |
| a11y.connect.disconnect_hint | Deja de sintonizar y restaura tu vista | Stops tuning in and restores your view |  |
| a11y.connect.minibar | Sintonizando con {name}. Toca para volver. | Tuned in to {name}. Tap to return. | etiqueta VoiceOver de la mini-barra `connect.minibar` (D-042); rol botón |
| a11y.connect.mute_hint | Silencia la música sincronizada sin desconectarte | Mutes the synced music without disconnecting you | |
| a11y.announce.reconnecting | Reconectando | Reconnecting | anuncio al cambiar de estado |
| a11y.announce.ended | La conexión terminó | The connection ended | anuncio |
| a11y.announce.mood_changed | El mood de {name} ha cambiado | {name}'s mood changed | anuncio al llegar `mood.updated`; sin spam: solo el último (F30 §8) |
| a11y.announce.music_changed | La playlist ha cambiado | The playlist changed | anuncio |
| a11y.menu.more | Más opciones | More options | ⋯ |
| a11y.status.in_review | Tu mood está en revisión | Your mood is under review | |
| a11y.empty.nearby | No hay moods cerca ahora | There are no moods nearby right now | |
| a11y.vibe.item | {vibe}, familia {family} | {vibe}, {family} family | celda de la rejilla del editor (F10 §10); hint: «Toca para elegir esta vibra» / «Tap to pick this vibe» |
| a11y.vibe.selected | Seleccionada | Selected | valor de la celda elegida; el color nunca es la única señal |
| a11y.openness.picker | Apertura: {value} | Openness: {value} | {value} = `openness.company` / `openness.open`; hint: la explicación de `openness.*.desc` |
| a11y.detail.tune_hint | Sintoniza con este mood y lo oyes en directo | Tunes in to this mood and plays it live | botón Sintonizar |
| a11y.company.summary | {summary} | {summary} | {summary} = `company.summary` (y `company.same_vibe`) ya formateados |
| a11y.interest.status | Interés enviado | Interest sent | sin cuenta atrás ni indicar respuesta de la otra persona (D-041) |
| a11y.match.status | Coincidencia con {name}. {status} | Match with {name}. {status} | {status} = estado de la coincidencia |
| a11y.match.choice_hint | Tu elección es privada hasta que coincidáis | Your choice stays private until you both agree | F35 RF-06 |
| a11y.match.not_ok_hint | Abre las opciones de bloquear y reportar | Opens block and report options | botón «Esto no va bien» |
| a11y.announce.match_created | Tienes una coincidencia | You have a match | anuncio al llegar `match.created` |
| a11y.announce.match_ended | La coincidencia ya no está disponible | The match is no longer available | anuncio al llegar `match.ended` |
| a11y.announce.contact_revealed | Contacto revelado | Contact revealed | anuncio al revelarse (F35 §5.6) |
| a11y.onboarding.step | Paso {index} de {total} | Step {index} of {total} | indicador de paso de la escalera (3 pasos, onboarding y Cómo funciona) (D-042) |
| a11y.listeners.cut_hint | Termina todas las sintonías que recibes ahora | Ends all the tune-ins you're getting right now | hint del botón `mymood.listeners.cut` |

## 15. Vibras, familias, apertura y editor (D-040)
Colores y familias: F10 §4.1. Esa tabla define el color, el color del texto (`onColor`), la variante oscura (`colorDark`), el SF Symbol y qué vibras llevan **borde** en el marcador por bajo contraste; aquí solo van los nombres (no se copian valores).

| key | es | en | notes |
|---|---|---|---|
| vibe.calm | Tranquilo | Calm | F10 §4.1; familia `calm`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.focused | Concentrado | Focused | F10 §4.1; familia `calm`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.dreamy | Soñador | Dreamy | F10 §4.1; familia `calm`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.energetic | Enérgico | Energetic | F10 §4.1; familia `energy`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.driven | Motivado | Driven | F10 §4.1; familia `energy`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.party | De fiesta | Party | F10 §4.1; familia `energy`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.happy | Alegre | Happy | F10 §4.1; familia `joy`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.romantic | Romántico | Romantic | F10 §4.1; familia `joy`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.social | Sociable | Social | F10 §4.1; familia `joy`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.melancholic | Melancólico | Melancholic | F10 §4.1; familia `reflective`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.nostalgic | Nostálgico | Nostalgic | F10 §4.1; familia `reflective`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| vibe.tired | Cansado | Tired | F10 §4.1; familia `reflective`; color, `onColor`, `colorDark`, símbolo y borde: F10 §4.1 |
| family.calm | Calma | Calm | F10 §4.1 (`calm`); sin fuente para el nombre visible: propuesto |
| family.energy | Energía | Energy | F10 §4.1 (`energy`); nombre propuesto |
| family.joy | Alegría | Joy | F10 §4.1 (`joy`); nombre propuesto |
| family.reflective | Introspección | Reflective | F10 §4.1 (`reflective`); nombre propuesto |
| openness.company | Solo compañía | Company only | F10 RF-03 (texto literal es); `openness = company`, por defecto; en propuesto |
| openness.open | Abierto a conocer | Open to meeting people | F10 RF-03 (texto literal es); `openness = open`; en propuesto |
| openness.title | ¿Hasta dónde quieres llegar hoy? | How far do you want to go today? | selector del editor; sin fuente: propuesto |
| openness.company.desc | Los demás ven tu mood y tú ves cuánta gente siente algo parecido. Nadie puede mostrarte interés. | Others see your mood and you see how many people feel something similar. Nobody can show interest in you. | F10 RF-03 (línea que explica la opción); texto propuesto |
| openness.open.desc | Además, quien también esté abierto y tenga un mood compatible podrá decir «me apetece conocerte». Solo lo sabréis si es mutuo. | Also, anyone who's open too and has a compatible mood can say "I'd like to meet you". You'll only find out if it's mutual. | F10 RF-03; F35 §5.2; texto propuesto |
| openness.to_company.title | ¿Pasar a solo compañía? | Switch to company only? | F10 RF-08 |
| openness.to_company.body | Se retirarán tus intereses pendientes. Tus coincidencias actuales se conservan. | Your pending interests will be withdrawn. Your current matches stay. | F10 RF-08 (texto propuesto) |
| openness.to_company.confirm | Cambiar | Switch | botón |
| editor.vibe.title | ¿Cómo te sientes? | How are you feeling? | rejilla de 12 vibras; único paso obligatorio (F10 RF-02); texto propuesto |
| editor.vibe.required | Elige una vibra para publicar. | Pick a vibe to publish. | F10 RF-04 / criterios (Publicar deshabilitado sin vibra); texto propuesto |
| editor.field.phrase | Frase | Phrase | opcional; máx. 60 (F10 §4) |
| editor.field.phrase_placeholder | Una frase corta, si quieres | A short phrase, if you like | sin fuente: propuesto |
| editor.phrase.rejected | No podemos publicar esa frase. Puedes publicar tu mood sin ella. | We can't publish that phrase. You can publish your mood without it. | F10 RF-11 (moderación síncrona); texto propuesto |
| editor.preview_card | Así lo verán los demás | How others will see it | vista previa en el editor (F10 RF-09); texto propuesto |

## 16. Compañía, compatibilidad y sintonizar (niveles 0 y 1)

| key | es | en | notes |
|---|---|---|---|
| company.title | Compañía | Company | encabezado del resumen en Cerca y en Mi mood (nivel 0, D-040) |
| company.summary | one: Alguien cerca siente algo parecido // other: {count} personas cerca sienten algo parecido | one: Someone nearby feels something similar // other: {count} people nearby feel something similar | nivel 0; {count} = N = `same` + `similar` (contrato §4, F20 regla 0); **singular** con 1 persona; dato agregado sin nombres; sin umbral mínimo (D-040/F20); va seguido de `company.same_vibe` si M ≥ 1 y N ≥ 2 |
| company.same_vibe | one: {count} exactamente igual // other: {count} exactamente igual | one: {count} exactly the same // other: {count} exactly the same | M = `same` (misma vibra); se une a `company.summary` con «;» → «12 personas cerca sienten algo parecido; 4 exactamente igual» (F20 RF-10b); no se muestra si M = 0 o N = 1 |
| company.none | Aún no hay nadie cerca con un mood parecido. Tu mood ya cuenta para los demás. | There's nobody nearby with a similar mood yet. Your mood already counts for others. | estado vacío de compañía; propuesto |
| company.no_mood | Publica tu mood para ver cuánta gente siente algo parecido. | Publish your mood to see how many people feel something similar. | sin mood propio no hay compañía; acción: `nearby.empty.publish`; propuesto |
| compat.same | Mismo mood | Same mood | F35 RF-01 / §4.5 (`same`): misma vibra |
| compat.similar | Mood parecido | Similar mood | F35 RF-01 / §4.5 (`similar`): otra vibra, misma familia |
| detail.tune | Sintonizar | Tune in | F30 RF-01; botón del detalle; en propuesto |
| detail.tune_switch.title | ¿Cambiar de sintonía? | Switch tune-in? | F30 RF-03 |
| detail.tune_switch.body | Ahora sintonizas con {name}. Si sigues, dejarás de sintonizar con esa persona. | You're tuned in to {name} right now. If you continue, you'll stop tuning in to them. | F30 RF-03 (D-006: una sola sintonía) |
| detail.tune_switch.confirm | Cambiar | Switch | botón |
| detail.first_tune.title | Antes de sintonizar | Before you tune in | F30 RF-06 (primera vez) |
| detail.first_tune.body | La persona sabrá que alguien sintoniza, no que eres tú. | They'll know someone is tuned in, but not that it's you. | F30 RF-06 (texto literal es) |
| detail.first_tune.confirm | Sintonizar | Tune in | botón |
| connect.title | Mood conectado | Connected mood | título de la pantalla completa (F30 §7); en propuesto |

## 17. Interés, coincidencia y revelado (niveles 2 y 3)
Terminología (F35): **coincidencia** (API `match`) = interés mutuo. **Nunca** se muestra un rechazo.

| key | es | en | notes |
|---|---|---|---|
| interest.cta | Me apetece conocerte | I'd like to meet you | F35 RF-01 (texto literal); botón del detalle de una persona abierta y compatible |
| interest.cta.enable_open.title | Ábrete a conocer para mostrar interés | Open yourself to meeting people to show interest | F35 RF-01 (yo no estoy en `open`); propuesto |
| interest.cta.enable_open.action | Abrirme a conocer | Be open to meeting people | acción; lleva a `safety.first_open.*` la primera vez |
| interest.first.title | Solo si es mutuo | Only if it's mutual | F35 RF-02; aviso de doble ciego antes del primer envío |
| interest.first.body | Solo lo sabrá si también se interesa por ti. Si no, no recibirá nada: ni aviso ni rechazo. | They'll only find out if they're interested in you too. If not, they won't get anything: no alert, no rejection. | F35 RF-02 (primera frase literal) y §5.2; segunda frase propuesta; D-041: la coincidencia nace unos minutos después y llega a ambos |
| interest.first.confirm | Enviar interés | Send interest | botón |
| interest.sent.toast | Interés enviado | Interest sent | F35 RF-03; toast; nunca indica respuesta |
| interest.sent.status | Interés enviado | Interest sent | **sin cuenta atrás ni «caduca en X h»** (D-041 doble ciego: el emisor no debe poder distinguir caducidad de rechazo); caduca en silencio y la fila desaparece |
| interest.sent.hint | Si es mutuo, os avisaremos a los dos. | If it's mutual, we'll let you both know. | subtexto bajo `interest.sent.status`; no promete plazo (la coincidencia nace 1–10 min después, D-041); propuesto |
| interest.sent.withdraw | Retirar interés | Withdraw interest | F35 RF-03 |
| interest.cooldown | Tienes una espera con esta persona. | You're on a waiting period with this person. | motivo visible bajo el botón (`interestIneligibleReason`: `interest_exists` sin `myInterest` dentro de los 7 días de reenvío, o cooldown de pareja de 30 días); D-042 punto 5; propuesto |
| interest.active_match | Ya tenéis una coincidencia. | You already have a match. | motivo visible (`already_matched` con coincidencia activa); abre la coincidencia; propuesto |
| interest.withdraw.title | ¿Retirar el interés? | Withdraw your interest? | propuesto |
| interest.withdraw.body | La otra persona no recibirá ningún aviso. | They won't get any alert. | F35 §5.1; propuesto |
| interest.withdraw.confirm | Retirar | Withdraw | botón |
| interest.withdrawn.toast | Interés retirado | Interest withdrawn | toast; propuesto |
| mymood.interests.title | Intereses enviados | Interests sent | sección en «Mi mood» (F35 RF-05/RF-03; diseno-ux §2); filas: nombre + `interest.sent.status` + Retirar |
| mymood.interests.empty | No tienes intereses pendientes. | You have no pending interests. | estado vacío; propuesto |
| mymood.matches.title | Coincidencias | Matches | sección en «Mi mood» (F35 RF-05) |
| mymood.matches.empty | Aún no tienes coincidencias. | You don't have any matches yet. | estado vacío; propuesto |
| mymood.matches.item | {name} · quedan {hours} h | {name} · {hours} h left | variante **pendiente de elección**: tiempo restante (48 h, F35 §5.4) |
| mymood.matches.item.agreed | {name} · Acuerdo alcanzado | {name} · Agreement reached | variante `agreed`: **sin horas** (D-041; se archiva a los 7 días, solo explicado en `settings.how_it_works.archive`) |
| match.created.title | ¡Tenéis una coincidencia! | It's a match! | F35 RF-04; celebración (se admite «!»); llega a ambas personas a la vez unos minutos después del interés (D-041) |
| match.banner.title | Tienes una coincidencia | You have a match | banner en primer plano al llegar `match.created` con la app abierta (D-042; sin push en primer plano); desaparece solo a los 6 s; propuesto |
| match.banner.action | Ver | View | toque del banner → pantalla Coincidencia |
| match.created.body | Los dos queréis conocer a alguien con vuestro mood. Elegid cómo. | You both want to meet someone with your mood. Choose how. | propuesto |
| match.title | Coincidencia | Match | título de la pantalla (F35 RF-06) |
| match.status.pending_choice | Elegid cómo conoceros · quedan {hours} h | Choose how to meet · {hours} h left | F35 §5.4; 48 h |
| match.status.waiting | Elección enviada · esperando a la otra persona · quedan {hours} h | Choice sent · waiting for the other person · {hours} h left | F35 RF-06; no revela la elección de la otra persona; propuesto |
| match.status.agreed | Acuerdo alcanzado | Agreement reached | F35 RF-11 (estado `agreed`) |
| match.choice.meet | Quedar en persona | Meet in person | F35 §5.5 (`meet`); botón «Quedar» en el flujo |
| match.choice.meet_desc | Os diremos si estáis cerca. Nunca compartimos vuestra ubicación. | We'll tell you if you're nearby. We never share your location. | F35 §5.6; propuesto |
| match.choice.share | Compartir contacto | Share contact | F35 §5.5 (`shareContact`) |
| match.choice.share_desc | Elige qué contacto revelas. Se revelan los dos a la vez, solo si los dos queréis. | Choose which contact you reveal. Both are revealed at once, only if you both want to. | F35 §5.6; propuesto |
| match.choice.contact_picker | Contacto que compartes | Contact you share | selector entre mis contactos (F35 RF-06) |
| match.choice.none_saved.title | Aún no tienes ningún contacto | You don't have a contact yet | F35 §6 (ofrecer añadirlo en el momento); propuesto |
| match.choice.none_saved.action | Añadir contacto | Add contact | abre `contacts.add` |
| match.choice.private_note | No verás lo que elige la otra persona hasta que coincidáis. | You won't see what the other person chooses until you both agree. | F35 RF-06; propuesto |
| match.choice.save | Guardar elección | Save choice | botón; cada modo se puede cambiar hasta que se revela (F35 §5.5) |
| match.choice.saved | Elección guardada | Choice saved | toast; propuesto |
| match.choice.locked | Este modo ya se ha revelado y no se puede cambiar. | This option has already been revealed and can't be changed. | `422 validation_failed` con `fields.choice=locked`; D-040 (cada modo se bloquea al revelarse); el otro modo sigue editable |
| match.choice.contact_required | Elige un contacto para compartir. | Pick a contact to share. | `fields.shareContact=contact_required`; propuesto |
| match.reveal.irreversible.title | Esto no se puede deshacer | This can't be undone | F35 §5.7 (aviso antes de confirmar); propuesto |
| match.reveal.irreversible.body | Si los dos elegís compartir contacto, se revelan a la vez y la otra persona lo conservará aunque termines la coincidencia. | If you both choose to share a contact, they're revealed at once and the other person keeps it even if you end the match. | F35 §5.7; propuesto |
| match.reveal.irreversible.confirm | Entendido | Got it | botón |
| match.reveal.contact.title | Contactos revelados | Contacts revealed | F35 §5.6 |
| match.reveal.contact.theirs | Contacto de {name} | {name}'s contact | F35 RF-07; {name} = nombre de la otra persona |
| match.reveal.copy | Copiar | Copy | F35 RF-07; toast `match.reveal.copied` |
| match.reveal.copied | Copiado | Copied | toast; propuesto |
| match.reveal.open.instagram | Abrir Instagram | Open Instagram | abre `https://instagram.com/{usuario}` (D-042 punto 11); sin esquemas propios |
| match.reveal.open.whatsapp | Abrir WhatsApp | Open WhatsApp | abre `https://wa.me/{número}` (E.164 sin `+`) |
| match.reveal.open.telegram | Abrir Telegram | Open Telegram | abre `https://t.me/{usuario}`; el tipo `other` no tiene acción de abrir (solo Copiar) |
| match.reveal.meet.title | Los dos queréis conoceros | You both want to meet | F35 §5.6 (texto literal es); solo si ambos marcan quedar |
| match.near | Ahora estáis cerca | You're nearby right now | `proximity=near` (F35 §5.6; ambos con presencia ≤ 30 min y dentro del radio); **instantánea** (D-042 punto 3): se calcula **una sola vez** cuando ambos han marcado «quedar» y no se recalcula; sin distancia ni ubicación |
| match.far | Ahora no estáis cerca | You're not nearby right now | `proximity=far` (F35 §5.6); mismas reglas que `match.near` |
| match.proximity.hidden | Ya no indicamos si estáis cerca. | We no longer show whether you're nearby. | cuando `proximity` no se devuelve: no hay instantánea (aún no han marcado «quedar») o alguna parte está en fantasma, y se borra al archivar (D-042 punto 3); propuesto |
| match.meet.place_hint | Elegid un lugar público, como una cafetería o una plaza. | Pick a public place, like a café or a square. | F35 §5.6 (sugerencia de lugar público; genérica, la app no propone sitios concretos: backlog); propuesto |
| match.meet.no_location | No compartimos vuestra ubicación ni la distancia exacta. | We don't share your location or exact distance. | F35 §5.6 |
| match.end | Terminar coincidencia | End match | F35 RF-06 / §5.8 |
| match.end.title | ¿Terminar la coincidencia? | End the match? | F35 §5.8 |
| match.end.body | La otra persona verá que ya no está disponible, sin motivo ni aviso. Un contacto ya revelado no se puede recuperar. | They'll see it's no longer available, with no reason and no alert. A contact that's already been revealed can't be taken back. | F35 §5.8, §5.9; propuesto |
| match.end.confirm | Terminar | End | botón |
| match.unavailable | Esta coincidencia ya no está disponible | This match is no longer available | F35 §5.8 y criterios (texto literal es); también si caduca, hay bloqueo o sanción, o `ended` por archivo; sin motivo; lo abre también el push de una coincidencia que ya no existe |
| match.not_ok | Esto no va bien | Something's not right | F35 §5.9 / §7 (texto literal es); botón siempre visible; en propuesto |
| match.not_ok.title | Esto no va bien | Something's not right | hoja de acciones |
| match.not_ok.body | Puedes bloquear a esta persona, reportarla o ambas cosas. La coincidencia terminará. | You can block this person, report them, or both. The match will end. | F35 §5.9; propuesto |
| match.not_ok.block_report | Bloquear y reportar | Block and report | F35 §5.9 («ambos»); «Bloquear» y «Reportar» reutilizan `detail.block` y `detail.report` |
| match.not_ok.revealed_note | Si ya os habéis dado un contacto, no podemos recuperarlo. | If you've already shared a contact, we can't take it back. | F35 §5.9 (se informa) |
| match.many_active | Tienes 3 coincidencias abiertas. Termina alguna para abrir otra. | You have 3 open matches. End one to open another. | F35 §5.10 (límite de 3 activas, D-040); se muestra junto a `error.match_limit` |
| contact.kind.instagram | Instagram | Instagram | F35 §6 (`instagram`); nombre de marca, no se traduce |
| contact.kind.whatsapp | WhatsApp | WhatsApp | F35 §6 (`whatsapp`); nombre de marca |
| contact.kind.telegram | Telegram | Telegram | F35 §6 (`telegram`); nombre de marca |
| contact.kind.other | Otro | Other | F35 §6 (`other`) |
| push.match.created | Alguien cerca también quiere conocerte | Someone nearby wants to meet you too | F35 §5.4 / RF-11 (texto literal es); sin nombre ni detalles; título = «Mood»; llega a **ambas** personas a la vez (D-041); `userInfo {type, matchId}`, enlace `mood://match/{id}` |
| push.match.agreed | Ya podéis conoceros | You can get to know each other now | F35 RF-11 (acuerdo alcanzado); sin nombre; texto propuesto; mismo payload |

## 18. Contactos y seguridad del encuentro

| key | es | en | notes |
|---|---|---|---|
| contacts.title | Mis contactos | My contacts | F35 §6; Ajustes → Mis contactos |
| contacts.subtitle | Solo se comparten con quien tú elijas, cuando los dos aceptáis. | They're only shared with whoever you choose, when you both agree. | F35 §6 y §11; propuesto |
| contacts.add | Añadir contacto | Add contact | máx. 4 (F35 §6) |
| contacts.limit | Puedes guardar hasta 4 contactos. | You can save up to 4 contacts. | F35 §6 |
| contacts.field.instagram | Usuario de Instagram | Instagram username | 1–30 `[A-Za-z0-9._]` (F35 §6) |
| contacts.field.whatsapp | Teléfono de WhatsApp | WhatsApp phone number | E.164 (F35 §6) |
| contacts.field.whatsapp_hint | Con prefijo internacional, por ejemplo +34600000000. | Include the country code, for example +34600000000. | propuesto |
| contacts.field.telegram | Usuario de Telegram | Telegram username | 5–32 `[A-Za-z0-9_]` (F35 §6) |
| contacts.field.other_label | Etiqueta | Label | máx. 20, sin enlaces (F35 §6) |
| contacts.field.other_value | Contacto | Contact | máx. 60, sin enlaces (F35 §6) |
| contacts.whatsapp_notice | Compartirás tu número con quien elijas. | You'll share your number with whoever you choose. | F35 §6 (texto literal es; aviso al guardar WhatsApp) |
| contacts.not_verified | Mood no verifica que un contacto sea real ni que pertenezca a su dueño. | Mood doesn't verify that a contact is real or belongs to its owner. | F35 §6 y D-040 (seguridad); texto propuesto |
| contacts.encrypted_note | Se guardan cifrados y solo se revelan cuando los dos aceptáis. | They're stored encrypted and only revealed when you both agree. | F35 §6 y §11; propuesto |
| contacts.saved | Contacto guardado | Contact saved | toast; propuesto |
| contacts.empty.title | Aún no tienes contactos | You don't have any contacts yet | propuesto |
| contacts.empty.body | Añade uno para poder compartirlo cuando tengas una coincidencia. | Add one so you can share it when you get a match. | propuesto |
| contacts.delete.title | ¿Quitar este contacto? | Remove this contact? | propuesto |
| contacts.delete.body | Si ya lo compartiste, la otra persona lo conserva. | If you've already shared it, the other person keeps it. | F35 §5.7; propuesto |
| contacts.delete.confirm | Quitar | Remove | botón |
| contacts.error.instagram | Usa de 1 a 30 letras, números, puntos o guiones bajos. | Use 1 to 30 letters, numbers, dots or underscores. | validación local; propuesto |
| contacts.error.whatsapp | Escribe el teléfono con prefijo internacional. | Enter the phone number with the country code. | validación local (E.164); propuesto |
| contacts.error.telegram | Usa de 5 a 32 letras, números o guiones bajos. | Use 5 to 32 letters, numbers or underscores. | validación local; propuesto |
| contacts.error.other | Escribe una etiqueta de hasta 20 caracteres y un contacto de hasta 60, sin enlaces ni direcciones web. | Enter a label of up to 20 characters and a contact of up to 60, with no links or web addresses. | validación local para `other` (F35 §6); D-042: misma regla que la frase (sin enlaces ni `dominio.tld`) y pasa por moderación; propuesto |
| safety.first_open.title | Antes de abrirte a conocer | Before you open up to meeting people | F35 §7 (aviso la primera vez que se activa); propuesto |
| safety.first_open.body | Nada se revela sin que los dos aceptéis. Si hay coincidencia, tú decides si quedar o compartir un contacto, y puedes cortar cuando quieras. | Nothing is revealed unless you both agree. If there's a match, you decide whether to meet or share a contact, and you can stop whenever you like. | F35 §5, §7; propuesto |
| safety.first_open.confirm | Entendido, abrirme | Got it, open up | botón |
| safety.meet.title | Para quedar con seguridad | Meeting safely | F35 §7 (aviso al elegir «Quedar») |
| safety.tip.public | Quedad en un lugar público y con gente. | Meet in a public place with other people around. | F35 §7 |
| safety.tip.tell | Avisa a alguien de dónde vas y con quién. | Tell someone where you're going and who with. | F35 §7 |
| safety.tip.pressure | Desconfía de quien te presiona o te pide dinero. | Be wary of anyone who pressures you or asks for money. | F35 §7 («desconfiar de quien presiona»); lo del dinero: propuesto |
| safety.tip.leave | Puedes irte o terminar la coincidencia cuando quieras. | You can leave or end the match whenever you like. | F35 §2, §5.8; propuesto |
| safety.disclaimer | Mood no verifica la identidad de nadie. | Mood doesn't verify anyone's identity. | F35 §3 (no incluye verificación), §6; D-040 |

## 19. Claves retiradas por D-040 y D-041

Se han **eliminado** de las secciones 1–14 y ya no deben volcarse en `Localizable.xcstrings`. La especificación completa está en el commit `e6eed63` (`product/backlog-v2.md`). Cada fila agrupa claves por motivo.

| claves retiradas | retirado (D-040): motivo y sustitución |
|---|---|
| Cerca: contador de conectados, marca de match, orden y botón por similitud: `nearby.connected_count`, `nearby.match_of`, `nearby.match_of_anonymous`, `nearby.sort.distance`, `nearby.sort.similarity`, `nearby.similar.button`, `nearby.similar.very_similar`, `nearby.similar.similar`, `nearby.similar.no_mood.title`, `nearby.similar.no_mood.action` | Sin lista de conectados ni Match espejo ni similitud ΔE2000+Jaccard (D-040). Sustituidas por `company.*`, `compat.*`, `listeners.*`. |
| Detalle: conectarme, modos y vídeo/imagen: `detail.connect`, `detail.connect_guest`, `detail.connect_match`, `detail.disabled.match_in_match`, `detail.disabled.match_ghost`, `detail.disabled.match_incoming`, `detail.video.play`, `detail.video.connect_to_play`, `detail.video.unavailable`, `detail.video.attribution`, `detail.image.in_review`, `detail.connect_switch.title`, `detail.connect_switch.body`, `detail.connect_switch.confirm`, `detail.first_connect.title`, `detail.first_connect.body` | Sin modos de conexión, vídeo ni imágenes (D-040). Sustituidas por `detail.tune*`, `detail.tune_switch.*`, `detail.first_tune.*`. |
| Mood conectado: modos y anonimato: `connect.mode.guest`, `connect.mode.match`, `connect.switch_to_match`, `connect.switch_to_guest`, `connect.anonymous_notice` | Sin modo de conexión ni anonimato (D-040); no hay claves sustitutas. |
| Match espejo (confirmar, editar bloqueado, matches entrantes): `match.confirm.title`, `match.confirm.body`, `match.confirm.action`, `match.edit_blocked.title`, `match.edit_blocked.body`, `match.edit_blocked.leave`, `match.unpublish_blocked.body`, `match.incoming.title`, `match.incoming.body`, `match.incoming.keep`, `match.incoming.guest` | Match como espejo en vivo retirado (D-040). El prefijo `match.*` se reutiliza para la **coincidencia** de F35 (§17), con otro significado. |
| Mi mood: guardados y marca de match: `mymood.saved`, `mymood.in_match_with` | Sin moods guardados (F16) ni match espejo (D-040). |
| Editor: título, color libre, texto largo, imágenes, vídeo, guardar como, contraste, exclusividad música/vídeo, activar en match: `editor.field.title`, `editor.field.title_placeholder`, `editor.field.title_required`, `editor.field.color_primary`, `editor.field.color_secondary`, `editor.field.text`, `editor.field.text_placeholder`, `editor.field.images`, `editor.images.add`, `editor.images.limit`, `editor.images.reorder`, `editor.images.in_review`, `editor.images.upload_pending`, `editor.images.retry`, `editor.field.video`, `editor.save_as`, `editor.contrast.warning`, `editor.contrast.sample`, `editor.exclusive.video_over_music.title`, `editor.exclusive.video_over_music.body`, `editor.exclusive.music_over_video.title`, `editor.exclusive.music_over_video.body`, `editor.exclusive.confirm`, `editor.video.add`, `editor.video.paste_placeholder`, `editor.video.remove`, `editor.video.replace`, `editor.video.error.invalid`, `editor.video.error.playlist_or_channel`, `editor.video.error.not_embeddable`, `editor.video.error.not_found`, `editor.video.error.made_for_kids`, `editor.video.error.age_restricted`, `editor.saved.title_duplicate`, `editor.activate_in_match.title`, `editor.activate_in_match.body`, `editor.activate_in_match.confirm` | Sin título, texto largo, color libre, imágenes ni vídeo (D-040, F10 §3); el contraste de las 12 vibras es fijo (F10 §4.1). Sustituidas por `editor.vibe.*`, `editor.field.phrase*`, `openness.*` (§15). |
| Mis moods (guardados, F16): `saved.title`, `saved.count`, `saved.active_badge`, `saved.activate`, `saved.edit`, `saved.duplicate`, `saved.delete`, `saved.empty.title`, `saved.empty.body`, `saved.limit.title`, `saved.limit.body`, `saved.limit.replace`, `saved.delete.title`, `saved.delete.body`, `saved.delete_active.body`, `saved.link_unavailable`, `saved.rejected_before`, `saved.toast.saved` | Moods guardados y vista previa de guardados retirados (D-040, `backlog-v2.md`). |
| Conexiones del dueño: lista, marcas, expulsar y veto: `owner.title`, `owner.total`, `owner.matches`, `owner.badge.guest`, `owner.badge.match`, `owner.anonymous`, `owner.empty`, `owner.kick`, `owner.kick.title`, `owner.kick.title_anonymous`, `owner.kick.body`, `owner.kick.confirm`, `owner.kick.block_prompt.title`, `owner.kick.block_prompt.body`, `owner.kick.block_prompt.skip` | Sin lista de quien sintoniza ni expulsión (F30 §5, D-040). Sustituidas por el contador `listeners.*` / `mymood.listeners*` (§8). |
| Fantasma: hacer match: `ghost.match_requires_off` | Sustituida por `ghost.open_requires_off` (abrirse a conocer exige no estar en fantasma, F40 RF-05). |
| Ajustes: radio configurable y avisos de conexión: `settings.radius`, `settings.radius.option`, `settings.radius.footer`, `settings.notifications.connections` | Radio fijo de 500 m (D-040); las notificaciones son solo de coincidencia (F35 RF-11). Sustituida por `settings.notifications.matches`. |
| Notificaciones de conexión: `push.connected.single`, `push.connected.anonymous`, `push.connected.group` | Sintonizar no notifica al dueño (F30 §5.5). Sustituidas por `push.match.*` (§17). |
| Errores retirados: `error.validation.title_required`, `error.validation.image_type`, `error.music_video_exclusive`, `error.match_chain`, `error.connection_unavailable`, `error.video_quota` | Sin título, imágenes, vídeo, Match ni veto de 24 h (D-040). `error.ghost_cannot_match` **no** se retira: sigue vigente con otro significado y se mapea a `ghost.open_requires_off` (D-041, §12). |
| Estados vacíos retirados: `empty.video_offline` | Sin vídeo (D-040). |
| Accesibilidad retirada: `a11y.detail.connect_hint`, `a11y.images.carousel`, `a11y.images.thumb`, `a11y.images.remove`, `a11y.images.move_earlier`, `a11y.images.move_later`, `a11y.images.in_review`, `a11y.color.primary`, `a11y.color.secondary`, `a11y.video.thumb`, `a11y.owner.row`, `a11y.badge.match` | Sin imágenes, color libre, vídeo, lista de conectados ni Match (D-040). Sustituidas por `a11y.vibe.*`, `a11y.match.*`, `a11y.detail.tune_hint`. |
| **D-041** · Contador visible al oyente: `listeners.count`, `a11y.connect.count` | `listenersCount` solo lo ve el dueño (D-041 punto 3); «Mood conectado» ya no muestra número. Queda `mymood.listeners*` (§8) y las claves de «Cortar sintonías». |
| **D-041** · Caducidad del interés: `interest.expired`, `interest.expired.retry` | El interés caduca **en silencio**, sin aviso al emisor (D-041 punto 12). |
| **D-041** · «Reintentar» duplicado: `nearby.empty.retry`, `connect.reconnect_failed.retry`, `network.write_retry`, `error.retry` | Unificadas en `common.retry` (§13). |
| **D-041** · Duplicadas u huérfanas: `ghost.indicator`, `empty.mood_unavailable` | `nearby.ghost_indicator` es el único indicador de fantasma; `detail.unavailable` cubre «Este mood ya no está disponible». |
| **D-041** · Cambio de correo: `settings.profile.email`, `settings.profile.email_confirm` | El cambio de correo sale de v1 (D-041 punto 10). D-042 añade `settings.profile.email_label` solo como lectura. |
| **D-042** · Huérfanas o duplicadas: `editor.error.element_rejected`, `editor.error.other_elements_ok`, `moderation.rejected_generic`, `error.already_connected`, `match.choice.title` | Las dos primeras duplican `editor.phrase.rejected`; la tercera no la usa ningún flujo; `already_connected` no llega al cliente (usa `replaceExisting`); `match.choice.title` repite el título de la pantalla (`match.title`). |
| **D-042** · Abrir contacto genérico: `match.reveal.open` | Sustituida por `match.reveal.open.instagram`, `.whatsapp` y `.telegram` (URLs https por tipo). |
| **D-041** · Renombradas (mismo texto): `report.reason.sexual` → `report.reason.sexual_content`, `report.reason.harassment` → `report.reason.harassment_hate` | La clave pasa a coincidir con el valor del enum `ReportReason` de OpenAPI (mapa 1:1). |

## Contradicciones y huecos detectados entre documentos
1. **Verificación y recuperación de contraseña:** ✅ **Resuelto (D-037)**. F01 RF-02/RF-03 hablan de "correo de verificación" y de un **enlace de un solo uso que caduca a las 60 minutos** (sic); `contrato-tecnico.md` §2/§3 fija un **código de 6 dígitos, 15 min, 5 intentos**. Se siguió el contrato (precedencia). F01 RF-03 debería actualizarse.
2. **Tokens de Spotify:** ✅ **Resuelto (D-037)**. `privacidad-permisos.md` §1 dice "Servidor cifrado" y F01 RF-19/§8 mencionan tokens remotos y `tokens cifrados`; D-033, F15 §12, F60 RF-19 y contrato §10 dicen **solo en el dispositivo**. Afecta al texto de privacidad y a `settings.spotify.disconnect.*`.
3. **Cadencia de pushes:** ✅ **Resuelto (D-041)**. Manda `contrato-tecnico.md` §3: solo dos pushes (coincidencia y acuerdo), sin agrupación, `notifyMatches` y silencio 23:00–08:00 hora local; los retenidos salen a las 08:00 (F51 RF-04). Se descartan el primer push a los 60 s y la ventana de 10 min (eran de las conexiones retiradas).
4. **Etiqueta del botón de invitado:** ⛔ **obsoleta (D-040)**; antes ✅ resuelto en D-037. F30 RF-01/F22 RF-14 "Entrar como invitado" frente a diseno-ux §3 "Conectar como invitado". Se usó la de los PRD.
5. **Texto de mood despublicado:** ✅ **Resuelto (D-037)**. F22 RF-17 "**Este** mood ya no está disponible" (detalle) frente a F30 RF-08 y contrato §7 "**El** mood ya no está disponible" (conexión). Se mantuvieron dos claves (`detail.unavailable`, `connect.owner_unpublished`).
6. **Reportar dos veces:** ✅ **Resuelto (D-037)**. F40 §4 "una sola vez" y contrato §11 `already_reported` (409) frente a F40 RF-21 "reportes repetidos... se ignoran" (sin error visible). Se mostró un mensaje para `already_reported`.
7. **Enlaces en el texto del mood:** ✅ **Resuelto (D-037)**. F10 §4/§14 (D-014) dicen "texto plano, no clicables" (sugiere permitir texto con URL); contrato §3 los **rechaza** con `validation_failed`. Se siguió el contrato (`error.validation.no_links`).
8. **Valor de `endReason`:** ⛔ **obsoleta (D-040: `expelled` ya no existe)**; antes ✅ resuelto en D-037. F23 RF-12 y §5 usan `expulsado`; contrato §7 y F30 §9 usan `expelled` (no afecta al texto: siempre "La conexión terminó").
9. **Veto de 24 h tras 3 expulsiones** (F23 RF-15): ⛔ **obsoleta (D-040: sin expulsión ni veto)**; antes ✅ resuelto en D-036 con `403 connection_unavailable` y el texto `error.connection_unavailable`.
10. **Superficies de "Reportar":** ✅ **Resuelto (D-037)**; la superficie «lista de conectados» queda retirada (D-040), se añade «Esto no va bien» en la coincidencia (F35 §5.9). diseno-ux §3 solo lo coloca en el ⋯ del detalle; F40 RF-14 también en la lista de conectados y en el perfil (que no tiene pantalla propia en v1).
11. **Correo de soporte/apelación:** ✅ resuelto en D-036: `{supportEmail}` = `support@mood.app`.
12. **Palabra de confirmación de borrado:** ✅ resuelto en D-036: `BORRAR` (es) / `DELETE` (en).
13. **Referencias obsoletas menores:** ✅ **Resuelto (D-037)**. `99-checklist-reproducibilidad.md` aún remite a "D-026 (beta de 10)" cuando D-030 fijó 5; no afecta a textos.
14. **Hueco de copy:** diseno-ux §9 deja ❓ el nombre y logotipo definitivos; el catálogo usa "Mood" (D-028, nombre de trabajo) en `auth.underage.*`, `beta.closed.*`, `plist.*`, `push.*`.

15. **(D-040) `despublicar`:** F10 RF-08 dice que pasar a `company` no toca coincidencias; F35 RF-10 dice que despublicar sí las termina. El catálogo lo refleja en `editor.unpublish.body` y `openness.to_company.body`.
16. **(D-040) Nombre visible de las 4 familias:** sin fuente; propuestos y marcados (Calma, Energía, Alegría, Introspección).
17. **(D-041) Aviso de interés caducado:** ✅ **Resuelto**. No hay aviso: el interés caduca en silencio y el emisor solo ve «Interés enviado» sin cuenta atrás (se retiran `interest.expired*`).
18. **(D-041) Pendientes de este catálogo:** ❓ `termsUrl` y `privacyUrl` reales (`GET /config`, D-042 punto 11; valor inicial `termsVersion="1"`); ❓ código de error de un reporte rechazado por falta de relación o antigüedad (D-042 punto 6); ❓ pantalla de bienvenida/login sin maqueta (textos en §1); ❓ cuenta Free de Spotify sin probar (`connect.music.unavailable`); ❓ nombre de la entrada `NearbyPrecision` de la precisión temporal.

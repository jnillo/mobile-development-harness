# Diseño y experiencia de usuario (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-03 · **Decisión:** D-027

## 1. Principio rector
**El color del mood es el protagonista.** La interfaz base es neutra y limpia; el color principal de cada mood tiñe su tarjeta, su marcador en el mapa y, al conectarse, la propia app del usuario conectado (D-001). Modo claro y oscuro (F66).

## 2. Navegación (D-033)
Barra inferior con 3 pestañas:
1. **Cerca** (mapa y lista conmutables con un control segmentado; se recuerda la última vista) — F20/F21. Abre el **detalle de mood** como **hoja inferior** con detents (medio y grande). Botones: recentrar y actualizar; tirar para actualizar en la lista.
2. **Mi mood** — es el centro de lo propio: arriba el **interruptor fantasma** y el estado de publicación; después la tarjeta de mi mood con **Editar**, **Previsualizar** y **Despublicar**; **Mis moods** (guardados, F16); y, si hay conectados, **contador y lista de conectados** con marca Invitado/Match y **Expulsar** (F33, F35).
3. **Ajustes** — perfil, cuentas conectadas, privacidad (bloqueados, analítica), radio, notificaciones, idioma, apariencia, legal, soporte, cerrar sesión, borrar cuenta.
**Conectar abre "Mood conectado" a pantalla completa** (fuera de las pestañas): contiene el mood en vivo, un banner superior "Conectado a [nombre]" **que nunca cubre el reproductor de YouTube** (se coloca encima o debajo, no sobre él), botones **Desconectar** y **Silenciar música**, el contador de conectados y, si procede, cambiar entre Invitado y Match. La pantalla se puede **minimizar** (botón `connect.minimize`): la conexión sigue y aparece una **mini-barra** `connect.minibar` sobre la barra de pestañas que la vuelve a abrir; así se alcanzan Mi mood, Editar, Despublicar (con `match.edit_blocked.*`) y la lista de conectados mientras se está conectado. El toque en un push de conexión abre la lista de conectados y minimiza la pantalla si hace falta. La app del conectado se tiñe con el color principal solo **en esa pantalla** (la barra de pestañas vuelve a su color al desconectar).
Otras superficies modales: editor, reportar, onboarding, solicitud de acceso a la beta.

## 2b. Máquinas de estados de la interfaz (D-033)
**Editor / publicación:** `empty → draft → publishing → published`; desde `published`: `editing → saving → published`. `publishing` bloquea el botón hasta que el servidor responde (texto: ≤ 5 s); las imágenes quedan `pending` (marcadas "En revisión") y se publican al aprobarse. Otros estados visibles: `network_error` (borrador local conservado), `moderation_rejected` (elemento marcado), `hidden_by_reports` ("Tu mood está en revisión"; no editable, sí despublicable), `suspended`/`banned` (pantalla con correo de apelación). El botón se llama **Publicar** cuando no hay mood activo y **Guardar cambios** cuando se edita uno publicado; guardar cambios vuelve a moderar y propaga.
**Activar un guardado** publica una copia con `sourceMoodId`; si hay match activo se pide confirmar que terminará.
**Match / Invitado:** desde Invitado, "Hacer match" pide confirmar ("Tu mood se sustituirá por el de [nombre] y se restaurará al desconectar"); desde Match, "Pasar a invitado" restaura el mío sin cerrar la conexión. En Match, "Editar" ofrece salir del match; "Despublicar" también (termina el match y despublica).
**Conexión:** `idle → connecting → connected → reconnecting → ended`. `reconnecting` muestra "Reconectando…" con el último estado; la conexión se conserva **15 min** sin socket (D-033); pasado ese plazo termina con "La conexión terminó".
**Sin red:** banner global "Sin conexión". El borrador del editor se guarda en local; el resto de acciones de escritura (desconectar, bloquear, reportar, fantasma, ajustes) muestran error con **Reintentar**, sin cola.
**Moderación previa:** ver editor; el usuario ve "Publicando…" hasta ≤ 5 s y "En revisión" en imágenes.

## 3. Pantallas clave
| Pantalla | Contenido |
|---|---|
| Bienvenida / registro | Apple, Google, correo; edad y términos |
| Onboarding | Nombre y avatar, Spotify (saltable), ubicación, notificaciones |
| Cerca (mapa) | Marcadores de color agrupados; indicador de fantasma; botón de actualizar |
| Cerca (lista) | Tarjetas ordenadas por tramo; tirar para actualizar |
| Detalle de mood (hoja inferior) | Orden: título, color/carátula de mood, texto, carrusel de imágenes (sin avance automático), vídeo **como miniatura con botón de reproducir** (el reproductor solo estando conectado), música (sin audio hasta conectar), contador de conectados, botón **Conectarme** con las opciones **Entrar como invitado** / **Hacer match**, ⋯ (Reportar, Bloquear) |
| Conectado | Banner persistente "Conectado a [nombre]", botón Desconectar, mute de música, aviso de cambio de playlist |
| Mi mood (editor) | Título, color, texto, imágenes, música, vídeo, previsualizar, publicar |
| Dueño | Contador y lista de conectados con marca Invitado/Match, y acciones Expulsar y ⋯ (Reportar, Bloquear) por conectado |
| Reportar / Bloquear | Hoja de motivos |
| Ajustes | Perfil, cuentas conectadas, fantasma, bloqueados, notificaciones, idioma, legal, borrar cuenta |

## 4. Componentes
Tarjeta de mood, marcador de mapa (color + iniciales/avatar), selector de color con muestra de contraste, contador con límite, carrusel de imágenes, reproductor de música (estado de Spotify), reproductor de vídeo incrustado, hoja de acción (⋯), banner de conexión, estado vacío, aviso de error con reintento.

## 4b. Atribución de Spotify (D-031)
En toda vista con música: logo de Spotify (≥ 70 px; verde solo sobre negro o blanco), carátula **sin recortar, difuminar, animar ni superponer** (esquinas 4/8 px), título/artista/playlist con los metadatos de Spotify, solo controles de play/pausa y enlace "Abrir en Spotify" (o "Obtener Spotify" si no está instalada). El color del mood nunca se aplica sobre la carátula.

## 4c. Reproductor de YouTube (D-032)
Mínimo 200×200 px, sin banners ni elementos sobre el reproductor o sus controles, sin autoplay, atribución de YouTube y canal junto al vídeo, pausa al pasar a segundo plano.

## 5. Estados y mensajes
Siempre diseñar: vacío (nadie cerca), cargando, sin conexión, sin permiso de ubicación, sin Spotify/Premium ("Ves la música, no la oyes"), contenido en revisión, rechazado por moderación, conexión terminada ("La conexión terminó"), beta cerrada.

## 6. Interacción y movimiento
- Cambios de mood del dueño se reflejan con una transición suave de color (≤ 400 ms) y respetan "Reducir movimiento".
- Conectar/desconectar da respuesta háptica ligera.
- Pull-to-refresh en la lista; el mapa no se actualiza solo (D-021).

## 7. Accesibilidad
VoiceOver en todos los controles; Dynamic Type; contraste mínimo AA verificado sobre el color del mood (se ajusta el color del texto automáticamente); el color nunca es la única señal (los estados llevan icono y texto); lista como alternativa accesible al mapa.

## 8. Idioma y tono
Español e inglés (F63). Tono cercano y breve; textos de privacidad claros y sin jerga.

## 9. Pendiente
- ❓ Nombre y logotipo de la app (también en `00-vision.md`).
- ❓ Sistema de iconos y tipografía (propuesta: SF Pro y SF Symbols).
- ✅ Maquetas de baja fidelidad de las 6 pantallas centrales: `transversal/maquetas.md` (D-038). ❓ Alta fidelidad.

# Diseño y experiencia de usuario (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-03 · **Decisión:** D-027

## 1. Principio rector
**El color del mood es el protagonista.** La interfaz base es neutra y limpia; el color principal de cada mood tiñe su tarjeta, su marcador en el mapa y, al conectarse, la propia app del usuario conectado (D-001). Modo claro y oscuro (F66).

## 2. Navegación
Barra inferior con 3 pestañas:
1. **Cerca** (mapa + lista, conmutables) — F20/F21.
2. **Mi mood** — editor y estado de publicación (F10), conexión actual.
3. **Ajustes** — perfil, privacidad, cuentas, legal (F05).
Superficies modales: detalle de mood (hoja inferior), editor, reportar, onboarding.

## 3. Pantallas clave
| Pantalla | Contenido |
|---|---|
| Bienvenida / registro | Apple, Google, correo; edad y términos |
| Onboarding | Nombre y avatar, Spotify (saltable), ubicación, notificaciones |
| Cerca (mapa) | Marcadores de color agrupados; indicador de fantasma; botón de actualizar |
| Cerca (lista) | Tarjetas ordenadas por tramo; tirar para actualizar |
| Detalle de mood | Título, color, texto, carrusel de imágenes, vídeo, música (sin audio hasta conectar), conectados, botón **Conectar** / **Invitado · Match** |
| Conectado | Banner persistente "Conectado a [nombre]", botón Desconectar, mute de música, aviso de cambio de playlist |
| Mi mood (editor) | Título, color, texto, imágenes, música, vídeo, previsualizar, publicar |
| Dueño | Contador y lista de conectados con marca Invitado/Match |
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
- ❓ Maquetas de baja fidelidad de las 6 pantallas centrales.

# Verificación de YouTube (F14, F07) — términos, cuotas y OAuth

- **Estado:** análisis documental del 2026-12-03. **No es asesoramiento legal.** Algunas partes de las páginas se leyeron resumidas y están marcadas (resumen).
- **Fuentes:** YouTube Required Minimum Functionality, Developer Policies y su guía, API Services Terms of Service, IFrame Player API, cuotas de la API v3, ámbitos OAuth de Google.

## 1. Conclusiones
1. **Incrustar enlaces es viable** con el reproductor oficial, cumpliendo reglas de tamaño, sin superposiciones y con identificación por `Referer`.
2. **Las cuotas no son un problema** en la beta: 10 000 unidades diarias y `videos.list` cuesta 1 unidad.
3. **F07 (conectar cuenta de YouTube) añade mucho coste:** verificación de la app por Google para el ámbito `youtube.readonly`, política de privacidad enlazada a la de Google, borrado a 7 y 30 días y revocación. Aporta poco sobre pegar un enlace. **Recomendación: sacar F07 de la v1.**
4. **No se puede reproducir en segundo plano** ni modificar el reproductor; el vídeo solo suena con la app visible y con el reproductor a la vista.
5. No hay que guardar datos de la API más de **30 días**.

## 2. Reglas relevantes y efecto en Mood
| Regla | Efecto |
|---|---|
| Reproductor ≥ **200×200 px** (recomendado 480×270, 16:9) | La tarjeta de detalle reserva al menos ese tamaño; en la vista previa del mapa solo se muestra miniatura, no reproductor. |
| **Sin superposiciones** ni marcos sobre ninguna parte del reproductor, ni sobre los controles | El banner "Conectado a…" y otros elementos no pueden tapar el reproductor; la marca de moderación o reporte va fuera. |
| No modificar el reproductor más allá de la API; no bloquear controles estándar | Sin ocultar controles, ajustes ni enlaces. |
| **Autoplay:** solo si es visible y > 50 % en pantalla, uno por pantalla | En v1 **sin autoplay**: el usuario pulsa reproducir (ya decidido). |
| Identificación: **`Referer`** = `https://<bundle id>` (Error 153 si falta); `WKWebView` o `SFSafariViewController` | Usar `WKWebView` con `loadHTMLString(baseURL:)` con el Bundle ID como base; **verificar en dispositivo** (no hay guía iOS específica). |
| **Sin reproducción en segundo plano** ni descargas | Al pasar la app a segundo plano se pausa el vídeo. |
| No restringir la reproducción (registro, encuesta, suscripción) | El vídeo no se oculta tras ninguna condición propia salvo estar conectado (D-022 permite previsualizar sin audio: solo miniatura). |
| No interferir con anuncios de YouTube; vender publicidad en el reproductor requiere permiso | Coherente con "sin monetización". |
| Atribución: dejar claro que el contenido es de YouTube; no sugerir que otro contenido lo es | Mostrar logo/marca de YouTube y canal junto al vídeo. |
| Contenido **Made for Kids**: comprobar su estado; sin seguimiento | Rechazar en v1 los vídeos marcados "para niños" (app 18+ y sin seguimiento). |
| **Guardar datos de la API ≤ 30 días**; borrar en 7 días tras revocar y en 30 días si se pide borrar | `Mood.video` guarda ID y metadatos con `expiresAt` ≤ 30 días y se refrescan; al borrar cuenta se eliminan. |
| No combinar datos de la API con otros datos con fines de métricas; sin analizar | F61 no cruza datos de YouTube con perfiles. |
| **Política de privacidad** con enlace a la de Google; revocación en `security.google.com/settings/security/permissions` | Añadir a `privacidad-permisos.md` (con F07 sería obligatorio; con solo incrustar, conviene igualmente mencionar a Google/YouTube). |
| No descargar ni cachear audiovisual sin permiso | Solo miniatura que sirve YouTube; no copiamos vídeo ni imágenes. |

## 3. Cuotas
- **10 000 unidades/día** en total; `search.list` 100/día (no se usa). `videos.list` cuesta 1; toda petición cuesta al menos 1.
- Estimación v1: validar un enlace = 1 unidad. Con 5 usuarios es despreciable; incluso con cientos de moods diarios, lejos del límite.
- Ampliación de cuota: formulario + auditoría de cumplimiento (no necesaria en beta).
- **oEmbed:** la página oficial dio 404, no verificado. **Decisión:** validar con **`videos.list` desde el servidor** (clave de API propia), que sí está documentado, en lugar de depender de oEmbed.

## 4. F07: conectar cuenta de YouTube
- Ámbito `youtube.readonly` ("Ver tu cuenta de YouTube"); si la app es pública, Google exige **verificación**. Si es sensible o restringido **no se pudo confirmar** (el indicador solo aparece en la consola de Google Cloud). En modo de pruebas hay límite de testers (**100**, no confirmado en la documentación leída).
- Hay que usar flujo **código de autorización con PKCE** (no implícito).
- Pedir solo los ámbitos que se usan, en contexto.
- Obligaciones añadidas: política de privacidad enlazada a Google, borrado y revocación, almacenamiento ≤ 30 días.
- **Conclusión:** el beneficio (elegir de "mis vídeos") no compensa en la v1; pegar un enlace cubre el caso.

## 5. Cambios aplicados
1. **D-032:** F07 se aplaza fuera de v1 (revisable); F14 solo por enlace, validado en el servidor con `videos.list`.
2. F14: reglas del reproductor, caducidad de metadatos ≤ 30 días, rechazo de vídeos "para niños", pausa al pasar a segundo plano, sin superposiciones, `Referer` por Bundle ID.
3. Diseño: sin elementos sobre el reproductor; atribución de YouTube.
4. Privacidad: mención a YouTube/Google y su política.
5. Preguntas abiertas: comportamiento del `Referer` y reproducción en `WKWebView` en dispositivo; oEmbed; clasificación de edad en vídeos restringidos (no documentado).

## 6. Pruebas pendientes en dispositivo (15 min)
1. `WKWebView` con `loadHTMLString(baseURL: https://<bundle id>)`: ¿carga sin Error 153? ¿reproduce con `playsinline`?
2. Vídeo con "incrustación desactivada" y vídeo restringido por edad: ¿qué devuelve `videos.list` (`status.embeddable`, `contentDetails.contentRating`)?
3. Comportamiento al bloquear pantalla o pasar a segundo plano: debe pausarse.
4. Confirmar `status.madeForKids` en `videos.list`.

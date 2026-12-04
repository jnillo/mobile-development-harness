# F14 — Vídeo de YouTube (y cuenta de YouTube)

> **APLAZADO a v2 por D-040; no forma parte de v1.** El mood de v1 es vibra + frase + música + apertura (F10) y no admite vídeo. Este documento se conserva solo como referencia de la especificación anterior (ver `product/backlog-v2.md`). Los criterios de aceptación de abajo **no se implementan en v1**. La vista previa antes de publicar (F17) ya está cubierta por F10 RF-09.

- **ID:** F14 (elemento vídeo). F07 (cuenta de YouTube) está **aplazada fuera de v1** (D-032)
- **Estado:** APLAZADO a v2 (D-040) · **Prioridad v1:** — (fuera de v1) · **Última actualización:** 2026-12-04

## 1. Objetivo
Permitir añadir a un mood **un vídeo de YouTube** mediante su enlace, que los demás ven incrustado, sin alojar vídeo propio (D-011).

## 2. Historias
- Como usuario, quiero pegar un enlace de YouTube en mi mood para compartir lo que estoy viendo.
- Como usuario conectado, quiero ver el vídeo del mood al que me conecto.

## 3. Alcance
**Incluye:** añadir/quitar un vídeo por enlace, validación, miniatura y título, reproducción incrustada. F07 queda fuera de v1.
**No incluye:** alojar o subir vídeo, listas de reproducción de YouTube, sincronizar el instante de reproducción entre usuarios (cada uno reproduce a su ritmo), otros servicios de vídeo.

## 4. Decisiones (D-029)
- Un **solo vídeo** por mood; **enlace pegado** como método principal; la cuenta de YouTube (F07) es **opcional** y solo añade elegir desde "mis vídeos"/"me gusta"; puede entregarse después de lo demás.
- La **previsualización** (F22) muestra miniatura, título y canal **sin audio** (D-022); al **conectarse**, el vídeo puede reproducirse con el control del usuario (nunca con sonido automático).

## 5. Requisitos funcionales
- **RF-00 (D-031):** un mood no puede tener a la vez **vídeo y música**; añadir un vídeo a un mood con música (o al revés) pide confirmar la sustitución. Motivo: Policy III.5, III.6 y III.7 de Spotify (`transversal/revision-legal-spotify.md`). Se puede relajar si Spotify lo confirma por escrito.
- **RF-01:** El editor (F10) incluye "Añadir vídeo": campo para pegar enlace (`youtube.com/watch`, `youtu.be`, `shorts`).
- **RF-02:** Se extrae el identificador del vídeo y se valida en el servidor con `videos.list` (RF-03b): debe existir, ser público o no listado e **incrustable**. Si no, se muestra el motivo.
- **RF-03:** Se guarda solo el identificador, título, canal y miniatura (no el vídeo), con **caducidad ≤ 30 días** y refresco (políticas de YouTube, D-032).
- **RF-03b (D-032):** La validación la hace el **servidor con `videos.list`** (1 unidad de cuota): existe, es público o no listado, `embeddable` y **no** `madeForKids`. oEmbed no se usa (no verificado).
- **RF-04:** Una vez añadido se muestra miniatura y título con opción de quitar o reemplazar.
- **RF-05:** El detalle del mood (F22) y la conexión (F30) muestran el vídeo incrustado con reproductor oficial de YouTube (WebView/IFrame Player); reproducción solo por acción del usuario, sin autoplay con sonido.
- **RF-06:** Si el vídeo deja de estar disponible (borrado, privado, región), se muestra un aviso "Vídeo no disponible" sin romper el mood.
- **RF-07:** Cambiar el vídeo en un mood publicado se propaga a los conectados en < 2 s (F34).
- **RF-08:** Los vídeos se moderan por reporte (F42/F43); el título y canal del vídeo pasan por el filtro de texto. Un vídeo marcado por YouTube como restringido por edad no se admite.
- **RF-09:** **F07 (aplazada fuera de v1, D-032; ver `transversal/revision-youtube.md`):** "Conectar YouTube" por OAuth (Google) con el permiso de solo lectura mínimo; permite elegir de "mis vídeos" y "vídeos que me gustan". Desconectable desde Ajustes; sin la cuenta, todo lo demás funciona.
- **RF-11 (reproductor, D-032):** mínimo 200×200 px (recomendado 16:9); **sin superposiciones** sobre el reproductor ni sus controles; sin alterar el reproductor; `WKWebView` con `Referer` = `https://<bundle id>`; sin autoplay; **se pausa al pasar a segundo plano**; atribución de YouTube.
- **RF-10:** La app respeta los términos del reproductor incrustado de YouTube (sin ocultar controles ni atribución, sin descarga ni reproducción en segundo plano forzada).

## 6. Casos límite
Enlace de lista o canal → rechazado con mensaje. Enlace acortado con parámetros de tiempo (`t=`) → se ignora el tiempo. Sin red → el vídeo no carga y se muestra la miniatura guardada. Vídeo en directo (live) → admitido si es incrustable.

## 7. Datos
`Mood.videoUrl` pasa a `Mood.video {youtubeId, title, channel, thumbnailUrl}`; (`YouTubeLink` no se implementa en v1: F07 aplazada.)

## 8. Privacidad y seguridad
Solo se guarda el identificador y metadatos públicos. Con F07 se piden permisos de solo lectura y se explica el uso; los tokens se cifran. La incrustación de YouTube puede enviar datos a Google: se informa en la política de privacidad.

## 9. Criterios de aceptación
- [ ] Dado un mood con música, cuando añado un vídeo, entonces se me pide confirmar que sustituirá a la música.
- [ ] Dado un enlace `youtu.be/…` válido e incrustable, cuando lo pego, entonces aparece miniatura y título.
- [ ] Dado un enlace de una lista, cuando lo pego, entonces se rechaza con mensaje.
- [ ] Dado un vídeo no incrustable, entonces se informa y no se añade.
- [ ] Dado un mood con vídeo, cuando alguien lo previsualiza, entonces ve miniatura y título sin reproducción con sonido.
- [ ] Dado un conectado, cuando pulsa reproducir, entonces el vídeo se reproduce incrustado.
- [ ] Dado que el dueño cambia el vídeo, entonces el conectado ve el nuevo en < 2 s.
- [ ] Dado un vídeo eliminado de YouTube, entonces se muestra "Vídeo no disponible" y el mood sigue funcionando.
- [ ] Dado que no conecto YouTube, entonces puedo añadir vídeos por enlace.

## 10. Dependencias
F10, F22, F30/F34, F42/F43. Externas: reproductor incrustado y `videos.list` de YouTube.

## 11. Preguntas abiertas
- ✅ Términos y cuotas verificados en `transversal/revision-youtube.md` (D-032). ❓ Pruebas en dispositivo pendientes (Referer/Error 153, embebido, segundo plano).
- ✅ F07 aplazada fuera de v1 (D-032).

# 00 — Visión del producto

> Estado: **v0.2** · Última actualización: 2026-12-03 · Alineada con D-001 … D-033.

## 1. Nombre
**Mood** (nombre de trabajo, D-028). El nombre comercial se cierra antes del lanzamiento, tras comprobar disponibilidad en App Store y dominios.

## 2. Idea en una frase
Una app iOS para descubrir y compartir el **estado de ánimo (mood)** de las personas que tienes cerca, y poder **conectarte** en directo a ese mood para vivirlo: su música, sus colores, sus textos, sus imágenes y su vídeo.

## 3. Glosario
| Concepto | Definición |
|---|---|
| **Entidad** | Quien tiene un mood. Modelo genérico; en v1 solo **personas**. Los negocios (cafeterías, pubs, gimnasios...) llegan en v2 (D-004). |
| **Mood** | Estado de ánimo de una entidad: **título obligatorio** (≤ 60 caracteres, es el "resumen del mood") más elementos opcionales combinables: **colores** (principal y secundario), **texto** (≤ 280), **imágenes** (≤ 4), **música** (playlist o "ahora suena" de Spotify) y **vídeo** (enlace de YouTube), con música y vídeo **mutuamente excluyentes** (D-031). |
| **Proximidad** | Radio fijo de **500 m** alrededor del usuario, calculado con celdas H3 de ~120 m (resolución 10) en el dispositivo (D-021, D-022). |
| **Conectarse** | Sincronizarse en directo con el mood de otra persona de dos formas (D-017): **Invitado** (veo su mood superpuesto, el mío no cambia) o **Match** (mi mood adopta el suyo, como una *jam*, y se restaura al desconectar). Una conexión a la vez. |
| **Modo fantasma** | Veo y me conecto sin aparecer en el mapa; el dueño me cuenta como "Anónimo" (D-023). |
| **Mood similar** | Mood parecido al mío por colores, título y texto (F24, Should). |
| **Lugar** | Mood agregado de un sitio; **v2** (F26). |

## 4. Problema y propuesta de valor
- Estamos físicamente cerca de gente sin saber nada de su "vibra" ni de lo que escucha.
- No hay un modo ligero de expresarse con música, color y palabras para quien está a tu alrededor, ni de sintonizar con ello.
- **Propuesta:** hacer visible y compartible la atmósfera emocional de las personas cercanas y permitir **sintonizarse** con ella en directo, empezando por la música.

## 5. Usuario objetivo (v1)
**Amantes de la música** adultos (18+) que usan Spotify y coinciden con otras personas en espacios compartidos (gimnasio, cafetería, campus, coworking, evento). **Momento de uso:** abrir la app en un lugar con gente, ver qué mood hay alrededor y conectarse a uno que les atraiga.
**Trabajo a resolver (JTBD):** "Cuando estoy en un sitio con gente, quiero saber qué escucha y cómo se siente la gente cerca y sintonizarme con ello, para sentirme parte del ambiente y descubrir música."
El mood no es solo la playlist (color, texto, imágenes y vídeo lo completan), pero la música es el gancho de v1.

## 6. Alcance v1 (resumen de `03-features-candidatas.md`)
- **Must (25):** cuenta y perfil, onboarding y permisos, ajustes y borrado; editor de mood (título, color, texto, imágenes, música Spotify); mapa, lista y detalle de cercanos; conexión en directo Invitado/Match con tiempo real; privacidad y seguridad (fantasma, ubicación por celdas, reportar y bloquear, moderación, 18+); backend propio y beta cerrada.
- **Should (11):** YouTube (F14; F07 aplazada, D-032), moods guardados, vista previa, radio configurable, moods similares, expulsar conectados, notificaciones de conexión, analítica, idiomas, accesibilidad y modo oscuro.
- **Could (5)** y **Won't (4)** según el documento de features.
- **Plataforma:** iOS 17+, SwiftUI; backend propio en Go y PostgreSQL (D-025, D-027).
- **Distribución:** **beta cerrada de 5 usuarios** (D-030), por la limitación de la API de Spotify (R10, D-020).

## 7. Fuera de alcance de la v1
Monetización (mientras la app reproduzca Spotify, sus condiciones prohíben anuncios, pagos dentro de la app y venta del acceso; D-031); Negocios y lugares con mood agregado (F26, F27, v2); seguidores o favoritos (F53); mensajería privada (F54); pagos, reservas y publicidad; Apple Music y otros proveedores (la abstracción `MusicProvider` lo prepara, D-008); estilo o género musical del mood (aplazado, D-015); compartir fuera de la app y reacciones (Could); versión Android o web.

## 8. Criterios de éxito de la beta v1
Medidos en 2 semanas con los 5 testers:
- **≥ 80 %** publican un mood el primer día tras el onboarding.
- **≥ 10 conexiones en directo** entre testers reales.
- **p95 < 2 s** en la propagación de cambios de mood a los conectados.
- Cero incidentes de privacidad (nunca se expone posición exacta ni se rompe el modo fantasma ni un bloqueo) — requisito, no objetivo.
La decisión de pasar a beta abierta depende además de la respuesta de Spotify sobre el modo ampliado (R10).

## 9. Principios de producto
1. **El mood es el protagonista**: el color y el título definen la experiencia (D-001).
2. **Privacidad por diseño**: nunca la posición exacta; el usuario controla cuándo es visible.
3. **Presencia, no archivo**: el mood es efímero y local; no hay seguidores ni historial público.
4. **Opcional por defecto**: solo el título es obligatorio; Spotify no es requisito para usar la app.
5. **Reproducible**: cada decisión está documentada para regenerar la app desde cero.

## 10. Riesgos conocidos
Ver `01-riesgos-y-preguntas-abiertas.md` (R10 acceso a Spotify, R1 ubicación, R2 contenido, R8 edad).

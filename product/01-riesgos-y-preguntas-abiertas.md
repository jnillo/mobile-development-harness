# 01 — Riesgos y preguntas abiertas

## Riesgos de producto y plataforma (detectados en el brainstorming inicial)

| # | Riesgo | Por qué importa | Línea de mitigación a decidir |
|---|---|---|---|
| R1 | **Privacidad de ubicación** | Mostrar quién está cerca (p. ej. en un gimnasio) puede exponer a personas. | Visibilidad opt-in, ubicación aproximada/difuminada, modo fantasma, nunca mostrar posición exacta. |
| R2 | **Contenido generado por usuarios** | Imágenes, vídeos y texto públicos exigen moderación (App Store Guideline 1.2: reportar, bloquear, filtrar, contacto). | Reportar/bloquear, moderación automática, términos de uso. |
| R3 | **Música y licencias** | No se puede "retransmitir" audio. Hay que enlazar a servicios con sus SDK (Apple Music/MusicKit, Spotify) y el oyente necesita su propia cuenta. | Decidir proveedor(es) de música; compartir referencias, no archivos. |
| R4 | **Vídeos (YouTube)** | Se enlazan vídeos de YouTube (D-011), no se aloja vídeo propio. Dependemos de los términos de YouTube (reproductor incrustado, no extraer ni descargar) y de que el vídeo permita incrustarse; la API de YouTube tiene cuotas diarias. Un vídeo puede borrarse o hacerse privado. | Usar solo el reproductor oficial incrustado; mostrar estado "no disponible"; verificar cuotas y condiciones de la API antes de diseñar F07. |
| R5 | **Arranque en frío** | La app vale poco sin densidad de usuarios en una zona. | Empezar con negocios sembrados, una ciudad o zona piloto. |
| R6 | **Backend obligatorio** | Moods compartidos, geolocalización y "conectarse" requieren servidor y tiempo casi real. | Decidir stack backend y coste. |
| R7 | **Batería y ubicación en segundo plano** | Actualizar posición continuamente es costoso y delicado en App Review. | Ubicación solo en uso, refresco por eventos. |
| R8 | **Menores de edad** | Una app social con geolocalización exige cuidado especial. | Edad mínima, verificación, cumplimiento legal. |
| R9 | **Negocios falsos o suplantación** | Cualquiera podría crear un "negocio". | Verificación de negocios. |
| R10 | **Acceso a la API de Spotify** | En feb-2026 Spotify limita el modo desarrollo a ~5 usuarios y exige Premium al desarrollador; el modo ampliado (usuarios ilimitados) requiere solicitud y revisión, y según foros de la comunidad un umbral de unos 250k usuarios activos mensuales (cifra **no confirmada** oficialmente). Podría impedir lanzar con Spotify como único proveedor. | Verificar criterios actuales en la documentación oficial; **Decisión (D-008): se mantiene Spotify; v1 = beta cerrada hasta lograr el modo ampliado.** Diseñar la música tras una abstracción de proveedor para poder añadir Apple Music (MusicKit) después. |

## Preguntas abiertas (a resolver en brainstorming)

### Producto
- ✅ Conectarse = sincronizar en directo (D-001). Visibilidad pública cercana y persistente (D-002). Foco v1 en personas (D-003).
- ✅ Mood propio se guarda y restaura (D-005). Una conexión a la vez (D-006). El dueño ve contador y lista (D-007). Negocios fuera de v1 (D-004).
- ❓ ¿Puedo previsualizar un mood sin conectarme?
- ❓ ¿Puede el dueño expulsar o bloquear a alguien conectado?
- ❓ Si no tengo cuenta del proveedor de música, ¿qué escucho?
- ❓ ¿Qué ve el dueño de un usuario fantasma conectado?
- ❓ ¿Cómo se sincroniza la música en directo (punto exacto de reproducción) y qué proveedor la permite?
- ❓ "Moods similares": con negocios fuera de v1, ¿sigue la búsqueda de similares en v1 (solo entre personas) o se aplaza?
- ❓ ¿Un usuario puede tener varios moods guardados y alternar, o uno activo?
- ❓ ¿Hay seguidores/amigos o es solo proximidad?
- ❓ ¿Qué significa "ver los vídeos que está viendo" en tiempo real? Es muy intrusivo; ¿pasa a ser "vídeo que elige compartir en su mood"?
- ❓ ¿Cómo se ve el "mood de un lugar" (agregado de los moods de las personas presentes)?

### Negocio
- ❓ ¿Cómo gana dinero? (suscripción para negocios, destacados, publicidad, gratis).
- ❓ ¿Los negocios pagan por verificación y herramientas?

### Técnico
- ❓ iOS solamente, versión mínima de iOS.
- ❓ SwiftUI nativo (asumido) y backend (Firebase / Supabase / propio).
- ❓ Autenticación (Sign in with Apple obligatorio si hay otros logins sociales).

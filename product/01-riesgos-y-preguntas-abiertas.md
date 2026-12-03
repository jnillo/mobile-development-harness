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
| R10 | **Acceso a la API de Spotify** | En feb-2026 Spotify limita el modo desarrollo a ~5 usuarios (verificado en D-020: sigue en 5; el modo ampliado exige **organización y ≥ 250k MAU**, confirmado oficialmente) y exige Premium al desarrollador; el modo ampliado (usuarios ilimitados) requiere solicitud y revisión, y según foros de la comunidad un umbral de unos 250k usuarios activos mensuales (cifra **no confirmada** oficialmente). Podría impedir lanzar con Spotify como único proveedor. | Verificar criterios actuales en la documentación oficial; **Decisión (D-008): se mantiene Spotify; v1 = beta cerrada hasta lograr el modo ampliado.** Diseñar la música tras una abstracción de proveedor para poder añadir Apple Music (MusicKit) después. |

## Preguntas abiertas

> Depurado el 2026-12-03 tras D-001…D-029. Lo resuelto remite a su decisión; lo abierto se detalla en `99-checklist-reproducibilidad.md`.

### Producto (resueltas)
- ✅ Conectarse = sincronizar en directo (D-001); visibilidad pública cercana y persistente (D-002); foco en personas, negocios en v2 (D-003, D-004).
- ✅ Mood propio guardado y restaurado (D-005); una conexión a la vez (D-006); el dueño ve contador y lista (D-007).
- ✅ Previsualizar sin conectar: todo menos el audio (D-022).
- ✅ Expulsar a un conectado: desconecta y ofrece bloquear (D-029, F35).
- ✅ Sin cuenta de Spotify: veo la música pero no la oigo (D-009).
- ✅ Usuario fantasma conectado: "Anónimo" en la lista del dueño; solo Invitado (D-007, D-023).
- ✅ Sincronización de música: playlist al ritmo propio, sin punto exacto (D-008); mecanismo por spike (D-020 pendiente).
- ✅ Moods similares en v1: solo entre personas, por color y título (D-029, F24).
- ✅ Varios moods guardados: hasta 10 (D-029, F16).
- ✅ Seguidores o amigos: no en v1, solo proximidad (D-002, F53 Won't).
- ✅ Vídeo: enlace de YouTube que el usuario elige compartir, no "lo que está viendo" (D-011).
- ✅ Mood de un lugar: fuera de v1 (F26, v2).

### Negocio (abiertas, fuera de v1)
- ❓ Cómo gana dinero; verificación y herramientas de pago para negocios (v2).

### Técnico
- ✅ iOS 17+, SwiftUI (D-027); backend propio en Go y PostgreSQL (D-025, D-027); autenticación propia con Apple, Google y correo (D-024, D-025).
- ❓ Spike de Spotify (D-020), términos y cuotas de YouTube, límite real de usuarios de Spotify, PaaS concreto, algoritmo de celdas, proveedor de moderación (ver checklist).

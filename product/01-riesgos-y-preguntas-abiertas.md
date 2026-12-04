# 01 — Riesgos y preguntas abiertas

> Última actualización: **2026-12-04** · revisado por **D-040** (nuevo concepto: compañía y compatibilidad por niveles). Riesgos nuevos R11–R14.

## Riesgos de producto y plataforma (detectados en el brainstorming inicial)

| # | Riesgo | Por qué importa | Línea de mitigación a decidir |
|---|---|---|---|
| R1 | **Privacidad de ubicación** | Mostrar quién está cerca (p. ej. en un gimnasio) puede exponer a personas. **D-040 lo agrava:** el nivel 3 "quedar" cruza la línea entre digital y físico y se pide ubicación **precisa** (para la celda H3 res. 10, D-039). | Visibilidad opt-in, celdas calculadas en el dispositivo (el servidor nunca recibe coordenadas), `center` difuminado, tramos de distancia, modo fantasma, nunca posición, celda ni distancia exacta en la coincidencia (F35 §5.6); compañía solo con cifras (F20; ❓ umbral mínimo para 1–2 personas). |
| R2 | **Contenido generado por usuarios** | **Reducido por D-040:** ya no hay imágenes ni vídeo en el mood; queda la **frase ≤ 60**, el nombre y el avatar. Sigue vigente App Store Guideline 1.2 (reportar, bloquear, filtrar, contacto). | Reportar/bloquear (también desde coincidencia), moderación síncrona de la frase, moderación del avatar, términos de uso. |
| R3 | **Música y licencias** | No se puede "retransmitir" audio. Hay que enlazar a servicios con sus SDK (Apple Music/MusicKit, Spotify) y el oyente necesita su propia cuenta. | Decidir proveedor(es) de música; compartir referencias, no archivos. |
| R4 | **Vídeos (YouTube)** — *aplazado a v2 por D-040; sin efecto en v1* | Se enlazan vídeos de YouTube (D-011), no se aloja vídeo propio. Dependemos de los términos de YouTube (reproductor incrustado, no extraer ni descargar) y de que el vídeo permita incrustarse; la API de YouTube tiene cuotas diarias. Un vídeo puede borrarse o hacerse privado. | Usar solo el reproductor oficial incrustado; mostrar estado "no disponible"; verificar cuotas y condiciones de la API (F07 aplazada fuera de v1, D-032). |
| R5 | **Arranque en frío** | La app vale poco sin densidad de usuarios en una zona. Con D-040 pesa más: ver R13. | Empezar con una zona piloto; datos simulados en staging (F62); negocios sembrados en v2. |
| R6 | **Backend obligatorio** | Moods compartidos, geolocalización y "conectarse" requieren servidor y tiempo casi real. | Decidir stack backend y coste. |
| R7 | **Batería y ubicación en segundo plano** | Actualizar posición continuamente es costoso y delicado en App Review. | Ubicación solo en uso, refresco por eventos. |
| R8 | **Menores de edad** | Una app social con geolocalización exige cuidado especial; con **encuentros entre desconocidos (D-040)** el riesgo sube. | Edad mínima **18+** obligatoria (F01, F40 RF-32; F35 exige 18+ para `open`), reportes de "menor de edad" en cola prioritaria, calificación de edad 17+/18+ (R12). ❓ verificación más allá de declararla si App Review o la revisión legal lo exigen. |
| R9 | **Negocios falsos o suplantación** | Cualquiera podría crear un "negocio". | Verificación de negocios. |
| R10 | **Acceso a la API de Spotify** | En feb-2026 Spotify limita el modo desarrollo a ~5 usuarios (verificado en D-020: sigue en 5; el modo ampliado exige **organización y ≥ 250k MAU**, confirmado oficialmente) y exige Premium al desarrollador; el modo ampliado (usuarios ilimitados) requiere solicitud y revisión, y un umbral de 250k usuarios activos mensuales y ser organización (**confirmado oficialmente**, D-020). Podría impedir lanzar con Spotify como único proveedor. | Verificar criterios actuales en la documentación oficial; **Decisión (D-008): se mantiene Spotify; v1 = beta cerrada hasta lograr el modo ampliado.** Diseñar la música tras una abstracción de proveedor para poder añadir Apple Music (MusicKit) después. |
| R11 | **Seguridad en encuentros y datos de contacto entre desconocidos** (D-040) | Quedar en persona o intercambiar Instagram/WhatsApp/Telegram con un desconocido puede acabar en acoso, suplantación o agresión; la app **no verifica** a nadie ni sus contactos. WhatsApp expone el teléfono. | **Doble aceptación** explícita y revelado simultáneo; contactos cifrados y solo visibles tras acuerdo; avisos de seguridad (lugar público, avisar a alguien, desconfiar) al activar `open` y al elegir quedar (F40 RF-39–RF-42); "Esto no va bien" visible; bloqueo inmediato que termina la coincidencia; reporte con contexto y **reincidencia** que excluye de F35 (F40); aviso de irreversibilidad al revelar; nunca ubicación ni distancia exacta. |
| R12 | **Política de Apple para apps de encuentros y calificación por edad; revisión legal** (D-040) | Apple trata de forma específica las apps de citas/encuentros (Guidelines 1.1, 1.2, 5.1; calificación 17+/18+). Además, el intercambio de datos de contacto y los encuentros entre desconocidos pueden requerir revisión legal (RGPD, responsabilidad). Riesgo de rechazo en App Review o de obligaciones no previstas. | Comprobar la política vigente y el cuestionario de edad en App Store Connect; actualizar la **etiqueta de privacidad** (contactos, ubicación, contenido de usuario; `transversal/privacidad-permisos.md`); **revisión legal antes del lanzamiento público** (no bloquea la beta cerrada de 5, D-030). Pendiente (F40 RF-38, F35 §7). |
| R13 | **Masa crítica para la compatibilidad** (D-040) | La compañía y la coincidencia exigen varias personas cercanas con mood parecido y `open` a la vez. Con 5 testers (D-030) y radio de 500 m casi nunca habrá nadie compatible; el valor central ("no estoy solo") no se percibiría. | Datos simulados en staging (F62) para validar el flujo; estados vacíos útiles (F20); criterios de éxito de la beta ajustados (visión §10: ≥ 1 coincidencia completa con simulados); zona piloto densa (gimnasio, campus, coworking); **modo virtual/a distancia como paso posterior** (backlog). |
| R14 | **Sondeo de intereses** (D-040) | Enviando intereses a mucha gente cercana, alguien puede deducir quién se interesó por él (o saber quién está abierto) y usarlo para acosar o rastrear. | Doble ciego: sin notificación ni "visto" ni rechazo; límite de **10 intereses/24 h** y espera de 7 días para reenviar (F35 §5.3); exige compatibilidad, `open` mutuo y radio; sin contador de intereses recibidos; bloqueo y reincidencia. Limitación conocida documentada en F35 §11. |

## Preguntas abiertas

> Depurado el 2026-12-03 tras D-001…D-029. Lo resuelto remite a su decisión; lo abierto se detalla en `99-checklist-reproducibilidad.md`.

### Producto (resueltas)
- ✅ Conectarse = sincronizar en directo (D-001); visibilidad pública cercana y persistente (D-002); foco en personas, negocios en v2 (D-003, D-004).
- ✅ Una sintonía a la vez (D-006); el dueño ve **solo el contador** (D-040, sustituye a D-005 y D-007: sin Match espejo ni lista).
- ✅ Ver el detalle sin sintonizar: todo menos el audio (D-022).
- ❌ Expulsar a un conectado: **retirado** (D-040; sin lista no hay a quién expulsar).
- ✅ Sin cuenta de Spotify: veo la música pero no la oigo (D-009).
- ✅ Modo fantasma: veo y sintonizo sin aparecer; **incompatible con estar abierto a conocer** (D-040); sin "Anónimo" ni Invitado.
- ✅ Sincronización de música: playlist al ritmo propio, sin punto exacto (D-008); mecanismo por spike (D-020 pendiente).
- ✅ Compatibilidad: por vibra y familia (D-040); moods similares por color/título y moods guardados quedan en backlog (D-040).
- ✅ Seguidores o amigos: no en v1, solo proximidad (D-002, F53 Won't).
- ✅ Vídeo: aplazado a v2 (D-040).
- ✅ Mood de un lugar: fuera de v1 (F26, v2).

### Negocio (abiertas, fuera de v1)
- ❓ Cómo gana dinero; verificación y herramientas de pago para negocios (v2).

### Técnico
- ✅ iOS 17+, SwiftUI (D-027); backend propio en Go y PostgreSQL (D-025, D-027); autenticación propia con Apple, Google y correo (D-024, D-025).
- ❓ Spike de Spotify (D-020), límite real de usuarios de Spotify, PaaS concreto, algoritmo de celdas, proveedor de moderación (ver checklist).

### Concepto D-040 (abiertas)
- ❓ Revisión legal y política de Apple para encuentros (R12); límite de 3 coincidencias activas (resuelto, D-040); umbral mínimo de la compañía (F20); umbral de reincidencia (resuelto: 3 reportes en 30 días, D-040); qué ve quien ha mostrado interés y no es correspondido (resuelto en F35: nada, caduca en silencio).

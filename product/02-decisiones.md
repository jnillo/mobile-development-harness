# 02 — Registro de decisiones

Formato: ID · fecha · decisión · motivo · alternativas descartadas · documentos afectados.

## D-001 · 2026-12-03 · "Conectarse a un mood" = sincronización en directo
- **Decisión:** conectarse significa sincronizarse en directo con el mood de otra entidad mientras dura la conexión: escucho la misma playlist a la vez y mi mood refleja el suyo (colores, texto, imágenes, vídeos), y se actualiza si el suyo cambia.
- **Motivo:** es la experiencia diferencial de la app.
- **Descartadas para la v1:** consumir sin sincronizar, adoptar/copiar, remezclar. ❓ Queda por decidir si "ver sin conectarme" (previsualizar) existe como paso previo.
- **Implicaciones:** requiere backend con actualizaciones en tiempo casi real; la música depende de que el oyente tenga cuenta en el proveedor (ver R3).

## D-002 · 2026-12-03 · Visibilidad pública cercana y mood persistente
- **Decisión:** el mood es visible para cualquiera dentro del radio de proximidad y persiste hasta que su dueño lo cambie. Modo fantasma opcional.
- **Descartadas:** mood con caducidad automática, audiencias configurables (seguidores/amigos).
- **Implicaciones:** no hay sistema de seguidores en la v1. La privacidad se resuelve con ubicación difuminada y modo fantasma (R1).

## D-003 · 2026-12-03 · Usuario principal de la v1: personas en lugares compartidos
- **Decisión:** la v1 se diseña primero para personas en lugares compartidos (gimnasio, cafetería, pub). Los negocios existen como entidades que publican su mood, de forma ligera (comportamiento "negocio proyecta su ambiente").
- **Refinada por D-004:** los negocios quedan fuera de la v1.

## D-004 · 2026-12-03 · v1 solo personas; negocios en v2
- **Decisión:** en la v1 solo existen usuarios (personas). Los negocios llegan en la v2.
- **Motivo:** reducir alcance, evitar verificación de negocios (R9) y centrarse en validar la experiencia de conexión.
- **Implicación de diseño:** el modelo de datos debe usar un concepto genérico de **Entidad** (tipo = persona) para que añadir negocios no obligue a rehacerlo. La búsqueda por tipo de entidad queda para v2. El "mood del lugar" y los pines fijos en el mapa también se aplazan.

## D-005 · 2026-12-03 · El mood propio se guarda y restaura al conectarse
- **Decisión:** al conectarme a otro mood, el mío se conserva; al desconectarme, se restaura.

## D-006 · 2026-12-03 · Una sola conexión a la vez
- **Decisión:** un usuario puede estar conectado como máximo a una entidad simultáneamente.

## D-007 · 2026-12-03 · La conexión es visible para el mood al que me conecto
- **Decisión:** el dueño del mood ve un contador y la lista de usuarios conectados. Si activo el modo fantasma, me conecto de forma anónima.
- **Pendiente:** qué ve exactamente el dueño de un usuario fantasma (¿cuenta en el contador pero sin nombre?).

## D-008 · 2026-12-03 · Música: Spotify, playlist compartida a ritmo propio
- **Decisión:** proveedor de música de la v1 = **Spotify**. La sincronización es de **playlist**: cada usuario la reproduce a su ritmo (no se sincroniza el punto exacto de la canción).
- **Descartadas:** Apple Music en v1, sincronización a nivel de canción/segundo.
- **Confirmada el 2026-12-03 tras evaluar R10:** se mantiene Spotify como único proveedor en v1, asumiendo el riesgo (ver `01-riesgos-y-preguntas-abiertas.md`). Consecuencia: hasta obtener el modo ampliado de Spotify, la v1 funciona como **beta cerrada** (~5 usuarios en la allowlist). Apple Music queda como alternativa futura; la capa de música debe diseñarse detrás de una abstracción de proveedor.

## D-009 · 2026-12-03 · Sin cuenta de Spotify: ver pero no oír
- **Decisión:** quien no tenga cuenta/suscripción de Spotify ve título, carátula y artista de la playlist, con aviso para suscribirse; el resto del mood (texto, colores, imágenes, vídeos) sí se sincroniza.

## D-010 · 2026-12-03 · Creación de la parte musical: playlist fija o "ahora suena"
- **Decisión:** el usuario elige entre (a) una playlist existente etiquetada con un estilo, o (b) compartir lo que suena en ese momento.
- **Pendiente:** si el "ahora suena" también se sincroniza como playlist o como canción suelta; límites de frecuencia de consulta a la API.

## D-011 · 2026-12-03 · Vídeo = enlaces de YouTube (misma estrategia que la música)
- **Decisión:** el elemento vídeo del mood es un vídeo de YouTube: se pega un enlace o se elige desde la cuenta de YouTube enlazada (opcional). No se aloja vídeo propio.
- **Motivo:** evita coste de almacenamiento y moderación de archivos, y es coherente con el enfoque de música.
- **Descartada:** subida de vídeo propio.
- **Límite conocido:** "ver lo que está viendo ahora" no es viable; solo se comparte lo que el usuario elige poner en su mood.
- **Pendiente:** verificar en la documentación oficial las cuotas de la API de YouTube, los permisos OAuth necesarios (F07) y las condiciones del reproductor incrustado en iOS.

## D-012 · 2026-12-03 · Prioridades MoSCoW de la v1 validadas
- **Decisión:** se aprueba la lista de prioridades de `03-features-candidatas.md` sin cambios (Must 25, Should 12, Could 5, Won't 4), incluyendo F14 (vídeo) y F24 (similares) como Should y F22 (previsualizar) como Must.
- **Siguiente paso:** redactar el PRD de cada feature Must, empezando por el núcleo.

## D-013 · 2026-12-03 · Reglas de composición del mood (F10)
- **Decisión:** un mood necesita al menos 1 elemento de cualquier tipo; colores = 1 principal + 1 secundario; texto ≤ 280 caracteres; hasta 4 imágenes; estilo musical deducido automáticamente de los géneros de Spotify.
- **Pendiente:** verificar que la API de Spotify sigue exponiendo géneros (R10). Plan B: lista cerrada de estilos definida por nosotros.
- **Documento:** `features/F10-editor-de-mood.md`.

## D-014 · 2026-12-03 · Moderación, enlaces y Spotify opcional (F10)
- **Decisión:** moderación automática previa + revisión humana posterior por reportes; texto del mood sin enlaces clicables; publicar un mood no requiere Spotify conectado.
- **Nota sobre D-013:** el estilo musical queda superado por D-015.
- **Fuentes:** [Spotify, guía de migración feb-2026](https://developer.spotify.com/documentation/web-api/tutorials/february-2026-migration-guide), [changelog feb-2026](https://developer.spotify.com/documentation/web-api/references/changes/february-2026).

## D-015 · 2026-12-03 · Título del mood; estilo musical aplazado
- **Decisión:** el mood tiene un **título** (≤ 60 caracteres, ej. "Entrenando duro en el gym") que resume el mood, lo engloba y sirve de referencia para los moods guardados. El **estilo musical se aplaza** a una versión posterior; en v1 la playlist se comparte sin estilo.
- **Reemplaza:** la parte de D-013 sobre estilo automático por géneros de Spotify.
- **Efectos:** F15 sin estilo; F24 (similares) debe basarse en colores y título/texto; F25 (filtros) sin estilo; R10 pierde la dependencia de géneros.
- **Confirmado:** el título es **obligatorio**; un mood con solo título es válido. Sustituye la regla de D-013 de "al menos 1 elemento".

## D-016 · 2026-12-03 · Reglas de la conexión en directo (F30–F34)
- **Decisión:** se inicia la conexión solo dentro del radio, pero permanece al alejarse; se sincronizan título, colores, texto, imágenes, vídeo de YouTube y playlist de Spotify; si el dueño cambia la playlist, la mía cambia sola con aviso (y puedo silenciar la música sin desconectar); al desconectarme, la reproducción se detiene.
- **Documento:** `features/F30-conexion-en-directo.md`.
- **Pendientes:** qué ocurre con mi mood publicado mientras estoy conectado, límites de conectados por mood, reproducción en segundo plano y mecanismo de Spotify (F15).

## D-017 · 2026-12-03 · Conexión con dos modos: Invitado y Match (jam)
- **Decisión:** al conectarse a un mood se elige entre **Invitado** (visito su mood sin cambiar el mío) y **Match** (adopto su mood: mi mood publicado refleja el suyo mientras dure, como una jam, y se restaura el mío al desconectar). En v1 Match es solo entre personas; con negocios (v2) permitirá adoptar su ambiente.
- **Complementa:** D-001, D-005, D-016.
- **Otras decisiones de F30–F34:** un conectado ve solo el contador; sin límite de conectados por mood; si el dueño pasa a modo fantasma las conexiones existentes se mantienen.
- **Documento:** `features/F30-conexion-en-directo.md`.
- **Pendientes:** visibilidad del match para los demás, cadenas de match, mecanismo de Spotify (F15).

## D-018 · 2026-12-03 · Match visible, sin cadenas, lista con marca
- **Decisión:** un mood en match muestra "en match con [nombre]" (sin nombre si el origen está en modo fantasma); no se puede hacer match con alguien que ya está en match (sí entrar como invitado); el dueño ve en su lista quién es Invitado y quién Match.
- **Regla añadida (propuesta mía, a validar):** quien tiene matches entrantes no puede iniciar un match propio sin antes resolverlos, para que no haya cadenas de más de un nivel.
- **Documento:** `features/F30-conexion-en-directo.md`.

## D-019 · 2026-12-03 · Reglas de la música (F15)
- **Decisión:** solo se pueden elegir playlists **propias o colaborativas** (Spotify solo da el contenido de esas); "ahora suena" comparte el **contexto** (playlist/álbum) o, si no hay, la **canción**; el mecanismo de reproducción en el oyente (Web API de Spotify o App Remote) se decide **tras una prueba técnica** con dispositivo físico.
- **Hechos verificados:** iniciar reproducción por la Web API exige Premium en el oyente; el contenido de playlists ajenas no se devuelve; el modo desarrollo exige Premium al propietario y limita a 5 usuarios.
- **Documento:** `features/F15-musica-spotify.md`.
- **Pendiente:** D-020 con el resultado del spike.

## D-021 · 2026-12-03 · Reglas de descubrimiento (F20–F22)
- **Decisión:** radio fijo de 500 m en v1; ubicación en celdas aproximadas (~150 m) con distancia por tramos; tarjeta con color y avatar, título, nombre y distancia aproximada, indicador de música y número de conectados; lista ordenada por cercanía que se actualiza al abrir y al tirar para actualizar (sin tiempo real); máximo de 100 personas.
- **Propuestas mías a validar:** frescura de 3 horas, previsualización completa sin música audible, ubicación solo con la app abierta, agrupación de marcadores por celda.
- **Documento:** `features/F20-descubrimiento.md`. (D-020 queda reservado para el resultado del spike de música, F15.)

## D-022 · 2026-12-03 · Frescura, previsualización, celda y anti-trampas (F20–F22)
- **Decisión:** una persona aparece en el mapa si su ubicación se actualizó en la última **hora**; el detalle se puede previsualizar completo salvo el audio; la **celda se calcula en el dispositivo** (el servidor nunca recibe la posición exacta); se rechazan cambios de celda imposibles por velocidad.
- **Efecto:** sustituye la frescura de 3 horas propuesta en D-021.
- **Riesgo anotado:** con 1 hora y una beta de unos 5 usuarios, el mapa estará casi vacío; planificar datos simulados o modo de prueba (F62).

## D-023 · 2026-12-03 · Privacidad y seguridad (F40–F44)
**Decisión:**
- **Modo fantasma:** no aparezco en mapa ni lista, pero veo a los demás y puedo conectarme; mi conexión es anónima ("Anónimo" en la lista del dueño, cuenta en el contador). Mantiene conexiones existentes (D-007). No permite Match (solo Invitado) mientras esté activo.
- **Bloqueo:** invisibilidad mutua; cierra conexiones activas entre ambos; el bloqueado no recibe aviso.
- **Edad mínima:** 18+, declarada por fecha de nacimiento; términos y privacidad con aceptación explícita.
- **Reportes:** 3 reportes de usuarios distintos ocultan preventivamente el mood o perfil hasta revisión humana; 1–2 entran en cola. Reportes de menor de edad, prioritarios.
- **Moderación:** automática previa (texto e imágenes) + humana posterior (D-014); vídeo y música se moderan por reporte.
**Motivo:** cumplir App Store 1.2 y 5.1, reducir riesgo legal (ubicación entre desconocidos) y abuso de reportes.
**Descartadas:** fantasma solo observador o total; bloqueo unidireccional; edad 13+/16+; ocultar con 1 reporte (abusable); solo revisión humana sin ocultación.
**Pendiente:** proveedor de moderación automática, guardar fecha de nacimiento completa o solo `isAdult`, quién modera en la beta, verificación de edad.

## D-024 · 2026-12-03 · Cuenta, perfil, onboarding y ajustes (F01–F05)
- **Decisión:** acceso con **Apple, Google y correo + contraseña** (Apple siempre ofrecido); perfil = nombre visible (2–30) + avatar opcional, sin bio; Spotify como paso opcional y saltable del onboarding; borrado de cuenta **inmediato e irreversible** con doble confirmación.
- **Motivo:** máxima facilidad de entrada, perfil mínimo (el mood expresa la identidad), menos moderación y fricción.
- **Descartadas:** solo Apple; bio de 140 caracteres; Spotify obligatorio; borrado con 30 días de gracia.
- **Efecto:** el baneo es menos fuerte con varios métodos (ver F01 sección 14); se acepta en beta cerrada.
- **Pendiente:** proveedor de autenticación (con F60), baneo efectivo antes de beta abierta.
- **Documento:** `features/F01-cuenta-perfil-onboarding.md`.

## D-025 · 2026-12-03 · Backend, tiempo real y beta (F60, F62)
- **Decisión:** **backend propio** (también autenticación propia, resuelve la pendiente de D-024); tiempo real por **WebSocket, un canal por mood conectado** (<2 s), con descubrimiento por consulta; **lista de acceso por correos aprobados** con solicitud de acceso; **usuarios simulados solo en staging/desarrollo**, bloqueados en producción.
- **Motivo:** control total del modelo de ubicación por celdas y de la privacidad; la beta con pocos usuarios necesita datos simulados para probar el mapa.
- **Descartadas:** BaaS (Supabase/Firebase); sondeo; códigos de invitación; modo demo dentro de la app; sin simulación.
- **Pendiente:** stack y alojamiento (región UE), proveedor de moderación automática, Hide My Email vs allowlist, límite de beta 5 o 25.
- **Documento:** `features/F60-backend-y-beta.md`.

## D-026 · 2026-12-03 · Beta cerrada de 10 usuarios (F62, R10) — SUSTITUIDA por D-030
- **Decisión:** la beta cerrada admite hasta **10 usuarios activos** (límite configurable en la lista de acceso).
- **Condición:** el modo desarrollo de Spotify limitaba a 5 usuarios; la guía de migración indica 25 desde julio de 2026. Se debe **confirmar en el panel de Spotify** antes de invitar a más de 5. Si el límite real fuese 5, se solicita el modo ampliado o los usuarios 6–10 entrarían sin Spotify.
- **Efecto:** sustituye "~5 usuarios" en F62, F20 y F60; mejora algo la densidad del mapa, que sigue necesitando datos simulados.

## D-027 · 2026-12-03 · Stack técnico y dirección visual
- **Decisión:** backend en **Go + PostgreSQL**; alojamiento en **PaaS de la UE**; app **SwiftUI, iOS 17+**; dirección visual con **el color del mood como protagonista**, interfaz neutra y modo claro/oscuro.
- **Motivo:** concurrencia barata para WebSocket, despliegue simple para 5 usuarios, MapKit y APIs modernas, coherencia con D-001.
- **Descartadas:** Node, Swift/Vapor; AWS/GCP y VPS; iOS 16 y UIKit; estilo siempre oscuro.
- **Pendiente:** PaaS concreto, Redis vs LISTEN/NOTIFY, algoritmo de celdas, proveedor de moderación.
- **Documentos:** `transversal/stack-y-arquitectura.md`, `modelo-de-datos.md`, `diseno-ux.md`, `privacidad-permisos.md`.

## D-028 · 2026-12-03 · Nombre, usuario objetivo y criterios de éxito (visión)
- **Decisión:** nombre de trabajo **Mood** (el comercial se cierra antes del lanzamiento); usuario objetivo **amantes de la música**, adultos que usan Spotify; éxito de la beta: ≥80 % publica mood el primer día, ≥20 conexiones reales entre testers en 2 semanas, p95 de propagación < 2 s.
- **Descartadas:** adultos 18–35 en espacios compartidos (genérico) y asistentes a eventos (exige escala); incluir "sin incidentes de privacidad" como métrica (queda como requisito).
- **Documento:** `00-vision.md` v0.2.

## D-029 · 2026-12-03 · Features Should
- **Decisión (validada por el usuario):** vídeo de YouTube por **enlace pegado**, cuenta de YouTube opcional (F14/F07); hasta **10 moods guardados** con activación de un toque (F16); similitud por **color + título** (F24); expulsar **desconecta y ofrece bloquear** (F35).
- **Propuestas mías por defecto (revisables):** radio reducible a 150/300/500 m sin superar 500 m (F23); push de conexión agrupado, sin identidad de anónimos (F51); analítica propia sin SDK de terceros y sin ubicación ni contenido (F61); español e inglés (F63); WCAG 2.2 AA (F64); modo oscuro que sigue al sistema (F66); veto de 24 h tras 3 expulsiones del mismo dueño (F35, a validar).
- **Pendiente:** términos y cuotas de YouTube, pesos de similitud, horario silencioso de push, proveedor de informes de fallos.
- **Documentos:** `features/F14-video-youtube.md`, `F16-moods-guardados-y-vista-previa.md`, `F23-descubrimiento-ampliado.md`, `F51-plataforma-notificaciones-idiomas-accesibilidad.md`.

## D-020 · 2026-12-03 · Spike de Spotify: parte documental (corrige D-026)
- **Verificado:** el límite del modo desarrollo **sigue siendo 5 usuarios**; julio de 2026 solo subió a 25 los Client IDs por desarrollador. El modo ampliado exige organización y ≥ 250k MAU (ya confirmado oficialmente). Web API reproduce playlists por `context_uri` solo con Premium; App Remote exige iPhone físico con Spotify y no documenta iniciar playlists; Spotify recomienda desconectarlo al quedar la app inactiva. Las condiciones limitan el almacenamiento de metadatos y prohíben sincronizar audio con medios visuales.
- **Efecto:** **D-026 (beta de 10) queda invalidada** hasta decidir (ver `transversal/spike-spotify.md` §4). Pendiente la parte con dispositivo físico.
- **Documento:** `transversal/spike-spotify.md`.
- **Nota (D-026):** se reemplaza el supuesto de 25 usuarios por 5; los documentos F15, F60, R10, F62 y la visión ya reflejan el tope de 5. Decisión de beta pendiente.

## D-030 · 2026-12-03 · Beta cerrada de 5 usuarios (sustituye a D-026)
- **Decisión:** la beta cerrada admite **5 usuarios**, el tope del modo desarrollo de Spotify (D-020). El propietario de la app de Spotify (Premium) cuenta como usuario si la usa.
- **Efecto:** criterios de éxito de la visión ajustados a 5 testers (≥ 80 % publica mood el primer día, ≥ 10 conexiones reales, p95 < 2 s). El mapa estará casi vacío: los datos simulados en staging (F62) pasan a ser imprescindibles.
- **Descartadas:** beta de 10 con Spotify solo para 5; varios Client IDs para repartir usuarios (parece eludir el límite); adelantar Apple Music.
- **Pendiente:** plan de proveedor de música para ir más allá de 5 usuarios (organización + 250k MAU, o Apple Music); parte del spike con iPhone físico.

## D-031 · 2026-12-03 · Revisión de condiciones de Spotify: música o vídeo, no ambos
- **Decisión:** en un mood, **música y vídeo son mutuamente excluyentes** (opción B). Se aplican además: consentimiento explícito al compartir playlist/"ahora suena", atribución y reglas de carátula de Spotify, metadatos solo como caché temporal con borrado en ≤ 5 días, nunca sincronizar la posición de la pista, analítica sin contenido musical, sin monetización mientras se reproduzca Spotify.
- **Motivo:** Policy III.5 (integración con otro servicio), III.6 (sincronizar con medios visuales), III.7 (no mezclar audio) y IV.2 (sin comercio en Streaming SDA); ambigüedad del texto, interpretación prudente.
- **Descartadas:** A (combinables con salvaguardas, riesgo residual por III.5); C (quitar el vídeo de v1).
- **Pendiente:** confirmación escrita de Spotify (5 preguntas), revisión por abogado antes de lanzar públicamente; plan de segundo proveedor y modelo de negocio.
- **Documento:** `transversal/revision-legal-spotify.md`.

## D-032 · 2026-12-03 · Verificación de YouTube (F14, F07)
- **Decisión (por defecto, revisable):** **F07 (cuenta de YouTube) se aplaza fuera de v1**; F14 solo por **enlace**, validado en el servidor con `videos.list`; reproductor oficial en `WKWebView` con `Referer` por Bundle ID, sin superposiciones, sin autoplay, pausa en segundo plano; metadatos de vídeo con caducidad ≤ 30 días; se rechazan vídeos "para niños".
- **Motivo:** las cuotas no son problema (10 000/día), pero F07 exige verificación de Google, política de privacidad enlazada a Google y borrado en 7/30 días, para poco beneficio; oEmbed no se pudo verificar.
- **Pendiente:** pruebas en dispositivo (Referer/Error 153, embebido y segundo plano), confirmar si `youtube.readonly` es sensible o restringido, política de privacidad.
- **Documento:** `transversal/revision-youtube.md`.

## D-033 · 2026-12-03 · Contrato técnico y cierre de ambigüedades (ronda 1 de reproducibilidad)
- **Decisiones del usuario:** navegación de 3 pestañas con **"Mood conectado" a pantalla completa**; la **conexión sobrevive 15 min** sin socket; en **Match el mood es un reflejo en vivo por referencia** (sin copiar archivos); **tokens de Spotify solo en el dispositivo**.
- **Por defecto mías (revisables), en `transversal/contrato-tecnico.md`:** catálogo de rutas, WebSocket por roles, celdas H3 res. 9 y tramos <150/150–300/300–500 m, anti-trampas (55 m/s, 15 s), JWT 15 min y refresh 30 días, argon2id, códigos de verificación de 6 dígitos, límites de uso, moderación (texto síncrono ≤ 5 s, imágenes asíncronas), similitud ΔE2000 + Jaccard, enums en inglés y campos camelCase, borrado de cuenta con reportes anonimizados que siguen contando, Bundle ID `com.jnillo.mood`.
- **Resoluciones de contradicciones:** miniatura de vídeo sin conectar y reproductor solo conectado (F14); lo que no se ve no se conecta (F23); `anonymous` inmutable por conexión; mensaje genérico "La conexión terminó"; veto de 24 h tras 3 expulsiones; orden aleatorio estable por sesión; despublicar no borra imágenes; detalle en vivo mediante suscripción transitoria de observador; cerrar sesión borra presencia y conserva el mood.
- **Estado:** sustituye los "valores por defecto a elegir por el agente"; quedan pendientes OpenAPI, maquetas y catálogo de textos (ver checklist).
- **Documentos:** `transversal/contrato-tecnico.md`, `transversal/diseno-ux.md` (§2, §2b).

## D-034 · 2026-12-03 · OpenAPI y catálogo de textos
- **Entregado:** `backend/openapi.yaml` (OpenAPI 3.1, 50 operaciones, 75 esquemas, mensajes WebSocket como esquemas, 26 puntos `x-todo` donde el contrato era silencioso) y `transversal/catalogo-textos.md` (466 claves es/en, 24 sin fuente marcadas "propuesto"). Prototipo del spike de Spotify en `spikes/spotify-ios/` (no compilado).
- **Contradicciones resueltas:** los tokens de Spotify solo en el dispositivo; código de 6 dígitos en lugar de enlace; ritmo de push del contrato; "Entrar como invitado"; enlaces en el texto del mood rechazados; `expelled`.
- **Pendiente de decidir:** correo de soporte y apelación, palabra de confirmación de borrado en inglés, código de error del veto de 24 h (el OpenAPI devuelve 404 provisional), `notifyConnections` y cambio de correo sin ruta, rol admin/moderador, resto de `x-todo`.

## D-035 · 2026-12-04 · Resultado del spike de Spotify en iPhone (cierra D-020)
- **Decisión:** el **mecanismo principal es App Remote** (iOS SDK) para iniciar y pausar música: funciona con Spotify cerrado (lo abre), reproduce playlists propias y **ajenas**, álbumes y pistas en ~25 ms y emite el estado por suscripción. La **Web API** se usa como complemento: leer `currently-playing` (sin 429 a 2 s) y reproducir solo si ya hay dispositivo activo; sin él devuelve 404 y no despierta Spotify. Los tokens siguen solo en el dispositivo (D-033).
- **Efectos:** F15 y F30 se ajustan a "App Remote primero, Web API de apoyo"; hay que **deduplicar** eventos de estado (5-6 por cambio); desconectar App Remote al pasar a inactiva y reconectar con `authorizeAndPlay`; no se pueden leer las pistas de playlists ajenas (403), solo reproducirlas.
- **Scopes confirmados:** `user-modify-playback-state`, `user-read-playback-state`, `user-read-currently-playing`, `app-remote-control`, `streaming`; `playlist-read-*` solo para listas propias.
- **Pendiente:** probar pantalla bloqueada/segundo plano (A3, B2 en segundo plano), cuenta Free (C3), cuánto tarda en verse un cambio de pista, si `authorizeAndPlay` saca al usuario de la app visiblemente, y el artista vacío en algunas pistas.
- **Documento:** `transversal/spike-spotify.md` §3b.

## D-036 · 2026-12-04 · Decisiones abiertas del contrato y el OpenAPI
- **Decisión (validada por el usuario):** correo de soporte y apelación `support@mood.app`; palabra de confirmación de borrado `BORRAR` (es) / `DELETE` (en); el veto de 24 h tras 3 expulsiones responde `403 connection_unavailable` (código nuevo, sin revelar el motivo); se aceptan como contrato los valores por defecto de los 26 `x-todo` del OpenAPI.
- **Efecto:** `contrato-tecnico.md` §11–§13, `openapi.yaml` (marcas `x-todo` → `x-decision`; queda solo el `x-todo` de las URLs reales), `catalogo-textos.md` (contradicciones 9, 11 y 12 resueltas).
- **Pendiente:** registrar el dominio `mood.app`, URLs reales de los entornos, 9 contradicciones restantes del catálogo.

## D-037 · 2026-12-04 · Contradicciones del catálogo de textos resueltas
- **Decisión:** se resuelven las contradicciones 1–8, 10 y 13 del catálogo siguiendo la precedencia (D > contrato > UX > PRD): F01 RF-02 usa código de 6 dígitos; F40 RF-14/RF-21 y la tabla de reporte pasan a `409 already_reported` y sin reporte desde el perfil (sin pantalla en v1); diseno-ux muestra Expulsar y ⋯ por conectado. Las 3, 4, 5, 7, 8 y 13 ya estaban alineadas.
- **Pendiente:** contradicción 14 (nombre y logotipo definitivos de la app).

## D-038 · 2026-12-04 · Maquetas de baja fidelidad
- **Entregado:** `transversal/maquetas.md` con esquemas de las 6 pantallas centrales (Cerca mapa, Cerca lista, detalle de mood, Mood conectado, Mi mood con lista de conectados, editor), con claves de texto, estados e interacciones. Bienvenida, onboarding, ajustes, Mis moods y reportar siguen `diseno-ux.md` §3 sin maqueta propia.
- **Pendiente:** alta fidelidad, nombre y logotipo, iconos y tipografía; ronda 2 de reproducibilidad con agentes nuevos.

## D-039 · 2026-12-04 · Ronda 2 de reproducibilidad: bloqueantes
- **Decisión (validada por el usuario):** celdas **H3 resolución 10** (~66 m de arista, centros a ~115 m) con anillos ≤1/2/3–4 = 150/300/500 m; la API devuelve el **centro difuminado de la celda** (`center`) de cada persona cercana y la app agrupa por centro; se cierran primero los bloqueantes de la ronda 2.
- **Cambios:** `PUT /me/mood/music` (6/min, fuera del 30/h) para "ahora suena" y renovación; `POST /me/mood/connections/{id}/block` y `/report`; `409 account_exists`; WS con `subscribed`, `error`, cierres 4001–4004, `mood.counter` también a observadores y `owner` en `mood.updated`; modelo de versión monótona, `201` en la primera publicación y `If-Match` obligatorio (422 si falta); ubicación precisa y latido de presencia cada 30 min; Spotify con dos flujos y máquina de reproducción; un borrador local por cuenta que nunca se publica solo; "Mood conectado" minimizable con mini-barra.
- **Efecto en documentos:** `contrato-tecnico.md` §4–§6, §11, §14–§15; `openapi.yaml`; F01, F10, F15, F16, F20, F23, F40, F60; `diseno-ux.md`, `maquetas.md`, `catalogo-textos.md` (+2 claves), `privacidad-permisos.md`, `stack-y-arquitectura.md`, `modelo-de-datos.md` (avisos de "superado").
- **Pendiente (lista priorizada de la ronda 2):** el resto de los ~70 puntos (moderación y efectos de las sanciones, esquema SQL normativo, trabajos programados, simulados, analítica, push y APNs, imágenes, YouTube, deep links, accesibilidad, ajustes, onboarding, vetos y precedencia de errores de conexión, `/nearby`).

## D-040 · 2026-12-04 · Nuevo concepto: compañía y compatibilidad por niveles (aprobada por el usuario; documentos reescritos)
- **Concepto:** Mood es una app social que huye de la recompensa vacía (likes, contadores públicos, seguidores) y conecta a gente **compatible**, física o virtualmente, en **niveles de conexión** que elige cada usuario. El mood deja de ser un contenido que se publica y pasa a ser un **estado**: color/vibra, música opcional (Spotify) y una señal de apertura.
- **Escalera de conexión:**
  - **Nivel 0 · Compañía:** publico mi mood y veo cuánta gente cercana está en un mood parecido (dato agregado, sin interacción). Es la recompensa central: "no estoy solo".
  - **Nivel 1 · Sintonizar:** escucho y veo el mood de otra persona; ella sabe que alguien sintoniza. Sustituye al modo Invitado actual.
  - **Nivel 2 · Abierto a conocer:** señal "hoy me apetece conocer gente", separada del mood. Entre personas abiertas y de mood compatible se puede enviar "me apetece conocerte" con **doble aceptación**: nadie sabe quién se interesó por él hasta que el interés es mutuo, y no hay notificación de rechazo.
  - **Nivel 3 · Conocerse:** tras la coincidencia, cada uno elige modo y ambos deben aceptar el mismo. **En persona:** la app solo indica que están cerca (sin ubicación exacta) y sugiere un lugar público. **Por contacto:** cada uno elige qué contacto compartir (Instagram, WhatsApp, Telegram...) y se revelan a la vez. La app no tiene chat propio y deja de intervenir.
- **Compatibilidad:** mood parecido (color/vibra) más afinidad musical, ambas partes con la señal de apertura activa.
- **Seguridad (obligatoria):** contactos solo tras aceptación mutua explícita; aviso de que la app no verifica los contactos; consejos y lugares públicos para quedar; botón visible "esto no va bien" y bloqueo inmediato; el bloqueo deshace la coincidencia y oculta el contacto; edad mínima 18+ (a confirmar) y revisión de la política de Apple sobre apps de encuentros; revisión legal antes del lanzamiento público.
- **Alcance de v1 (propuesto):** niveles 0–3 en modalidad **física** (celdas H3 y radio hasta 500 m ya definidos). El modo **virtual** (ampliar el radio a ciudad o mundo cuando no hay nadie cerca) queda para después de la beta.
- **Se retiran de v1 (a backlog, no se borran):** título y texto largo del mood, imágenes, vídeo/YouTube (F14, F07), versiones y moderación de contenido propio, moods guardados (F16), chat y mensajes en tiempo real, Match como espejo en vivo, modo anónimo, cadenas de match, expulsar con veto de 24 h, radio configurable y similitud ΔE2000+Jaccard tal como está.
- **Se mantienen:** cuenta y onboarding (F01), música Spotify con App Remote (F15, D-035), geolocalización por celdas (contrato §4), bloquear, reportar, fantasma, borrado de cuenta.
- **Descartadas:** solo compañía sin nivel 2 (quita el motivo para probar la compatibilidad); aceptación unilateral con "quien escribe primero" (presión y acoso); chat propio (coste de moderación y tiempo real sin aportar al concepto).
- **Efecto previsto en documentos (sin tocar todavía):** reescribir `00-vision.md` y F30 (conexión → sintonizar + coincidencia); reducir F10, F14, F16, F20, F23; ampliar F40 (seguridad de encuentros); nueva feature de compatibilidad y coincidencia; revisar `contrato-tecnico.md` §6 y §14, `openapi.yaml`, `maquetas.md`, `catalogo-textos.md` y `99-checklist-reproducibilidad.md`.
- **Resuelto al reescribir (valores por defecto míos, revisables):** compatibilidad **solo por vibra** (`same` = misma vibra, `similar` = misma familia; 12 vibras en 4 familias, F10 §4.1) y sin afinidad musical (Spotify no deja leer playlists ajenas, D-035); edad mínima **18+**; contactos admitidos `instagram`, `whatsapp`, `telegram`, `other` (máx. uno por tipo, cifrados a nivel de campo); intereses 24 h, coincidencias 48 h, 10 intereses/24 h y reenvío a los 7 días; el interés sin respuesta caduca en silencio (nunca rechazo); el dueño ve solo `listenersCount` al sintonizar (sin lista, expulsión ni anónimo); fantasma incompatible con `open`; la compañía se sirve dentro de `GET /v1/nearby` y no cuenta a fantasmas.
- **Documentos reescritos:** `00-vision.md`, F10, F30, nuevo F35, `backlog-v2.md`, F01, F14/F16/F23 (aplazados o retirados), F15, F20, F40, F51, F60, `03-features-candidatas.md`, `01-riesgos…` (R11–R14), `contrato-tecnico.md`, `openapi.yaml` (53 operaciones, 43 rutas, 87 esquemas; YAML válido), `modelo-de-datos.md`, `stack-y-arquitectura.md`, `diseno-ux.md`, `maquetas.md` (8), `catalogo-textos.md` (493 claves), `privacidad-permisos.md`, checklist (ronda 3).
- **Pendiente de decidir:** revisión legal y de la App Store (encuentros entre desconocidos, calificación por edad, etiqueta de privacidad); qué hace la app con una persona excluida de F35 a los 30 días (ver F40); retención de intereses y coincidencias caducados; rotación de `CONTACTS_ENCRYPTION_KEY`; nombres visibles de las familias y traducciones; un solo ajuste "Coincidencias" o dos; orden de la lista por compatibilidad.

### D-040 · ajustes (2026-12-04, validados por el usuario)
- **Sintonizar:** el dueño ve **solo el contador** (sin lista, expulsión ni anónimo).
- **Reincidencia (F40/F35):** **3 reportes aceptados de personas distintas en 30 días** excluyen a alguien del flujo de conocer gente antes de suspenderlo.
- **Coincidencias activas:** **máximo 3** por persona (`pending_choice` o `agreed`); con 3 no se envía interés (`403 match_limit`); si la otra persona tiene 3, la coincidencia espera hueco mientras el interés siga vigente.
- **Elección de modo:** cada modo se bloquea **al revelarse**; el otro sigue editable (`MatchChoice.meetRevealedAt` y `contactRevealedAt`).
- **Por defecto mías:** nombres visibles de familias (Calma, Energía, Alegría, Introspección) y un único ajuste de notificaciones "Coincidencias".

### D-040 · ajuste (2026-12-08, decidido por el usuario): el mood es el núcleo
- **Decisión:** el uso principal de la app es **crear un mood que te representa**; todo lo demás es secundario. El mood es como vestirse para salir: primero eliges el estilo del día y, en función de él, decides qué hacer (presentarlo a una red o salir a la calle, lo social).
- **Pantalla de llegada:** tu mood, con toda su información y dos caminos: crear un mood (crear = empezar la sesión) o continuar el activo (2026-12-10). Lo social (compañía, mapa, sintonizar, conocer, compartir) queda en segundo plano.
- **Sustituye** en el concepto de D-040 la frase "Mood es una app social que conecta a gente compatible" como centro del producto; la escalera de conexión se mantiene como camino secundario a partir del mood.
- **El mood como streaming del día:** vas añadiendo cosas que te pasan durante el día y el mood **evoluciona con todo lo añadido** (no manda solo lo último).
- **Qué se puede añadir:** canción o lista de Spotify (única plataforma por ahora), vídeo como **enlace embebido**, reflexión, frase, una palabra y un color; el objetivo es tener herramientas suficientes para representar cómo me siento. **Fotos y vídeos cortos propios** (tipo stories) pasan a backlog v2 por almacenamiento. Vuelven del backlog de D-040 el color libre, el vídeo y el texto largo (revisar moderación R2 y privacidad).
- **La vibra principal es el ancla:** cada mood tiene siempre una de las 12 vibras, cambiable durante la sesión; el resto de elementos la acompañan y la compañía y la compatibilidad siguen calculándose por ella. Descartadas: mezcla de varias vibras como base del parecido; mood sin vibras.
- **Color:** la vibra trae un color predeterminado, pero el usuario decide el color de su mood (texto sobre el color y borde calculados para cualquier color; la vibra se identifica por icono y nombre).
- **Duración del mood:** la persona puede **cerrarlo cuando quiera** y dura **como máximo 24 h**. **Editar no reinicia las 24 h** (vibra incluida): es el mismo mood. Sustituye a D-002 (mood persistente) y confirma la caducidad a 24 h del código (D-046, pendiente de registrar).
- **Niveles de compartir:** completo (todo el recorrido), actual, solo vibra e invisible, que se llama "Solo para mí" (= el modo fantasma de F40; se retira la palabra "fantasma").
- **Contactos:** dos usuarios quedan en contacto por **petición aceptada** o por **invitación por enlace**; estar en contacto desbloquea ver el mood a cualquier distancia, al nivel del público (2026-12-11). Sustituye a D-002 en "sin audiencias" (sigue sin haber seguidores ni contadores públicos). La lista de canales externos de F35 (antes "Mis contactos") pasa a llamarse **"Mis canales"**; "Mis contactos" son los contactos de Mood.
- **Redes (antes "grupos"):** cada usuario mete a sus contactos en redes propias, que crea y nombra él mismo (una persona puede estar en tantas redes como quiera). Al crear o editar un mood se asigna a cada red un nivel de visibilidad; ninguna red ve el mood por defecto. Lo que ve cada persona depende de sus redes.
- **Público:** la red por defecto de la gente cercana (500 m, la calle). En cada mood se elige público (visible) o "Solo para mí"; si es público, la gente cercana ve **solo vibra** (por defecto; la de los no contactos que me ven en el mapa) o **actual**, a elegir en el mood. **Completo** solo para redes con ese permiso (2026-12-11); un contacto que no está en ninguna de mis redes ve lo mismo que el público pero sin límite de distancia (ser contacto desbloquea la distancia, 2026-12-11).
- **Nivel efectivo:** cada persona ve el mood con el nivel más alto de las redes a las que pertenece (público incluido).
- **Redes privadas:** nadie sabe en qué redes de otro usuario está.
- **Sintonizar a distancia (ajustado 2026-12-11):** todo contacto puede sintonizar a más de 500 m; no es un permiso de red. Es otra ventaja de ser contacto. Motivo: conocer el mood de tus contactos ayuda a mantener una red humana en persona (p. ej. ver que una amiga está triste y contactar para darle apoyo).
- **Contactar a un contacto:** sin chat (D-040); se contacta fuera de la app, con un atajo que abre el canal externo (WhatsApp, Instagram…) que esa persona comparte con sus contactos. Descartados por ahora: gesto de apoyo dentro de la app y chat propio.
- **Interés en doble ciego solo entre no contactos (ajustado 2026-12-11):** ambos con "Abierto a conocer" y cercanos; **si es mutuo, se produce el contacto directamente**. Se elimina la coincidencia como paso intermedio (elección quedar / revelar canal, 48 h, límite de 3); para quedar se usan Mis canales según los permisos de red. F35 debe rehacerse.
- **Permisos de cada red:** nivel de visibilidad del mood (actual o completo) y qué canales externos (WhatsApp, Instagram…) ve para contactarme.
- **Nombre:** los grupos se llaman **redes**.
- **Supuestos confirmados (2026-12-11):** un solo mood activo; elementos borrables; vista previa por nivel; aviso discreto antes del fin; eliminar y bloquear contactos; alertas de mood privadas y limitadas a lo visible; el cambio de vibra queda en el historial; "Quién lo ve" se abre desde el resumen de visibilidad; sin insignia de contactos activos.
- **Moderación fuera de v1 (2026-12-11):** textos y enlaces no se moderan en v1; se implementa más adelante (backlog). Riesgo R2 abierto: solo reportar y bloquear.
- **"Solo vibra" incluye el color (2026-12-11):** quien te ve con ese nivel ve la vibra con el color que has elegido.
- **Navegación (2026-12-11):** sin barra de pestañas. La pantalla de llegada es siempre el mood, a pantalla completa con su color, y desde ella se abre todo: iconos flotantes arriba (perfil y ajustes; Cerca, Mis contactos, Recuerdos) y un botón flotante Añadir. Descartada: barra de pestañas (opción A).
- **Mis contactos (2026-12-11):** lista con dos secciones (con mood activo y el resto). Por contacto se puede activar una **alerta de mood**: todo o solo al crear un mood nuevo.
- **Sin redes predefinidas ni sugeridas (2026-12-11):** todas las crea el usuario; no se supone qué tipo de redes quiere.
- **Nivel actual:** muestra la vibra, el color, la **banda sonora** y lo último publicado (2026-12-10).
- **Añadir elementos (2026-12-11):** "Añadir" es el único punto de entrada (también para la música). Escribir y añadir multimedia son experiencias distintas: el texto se escribe en un editor a pantalla completa y la app clasifica sola palabra / frase / reflexión por longitud; música, vídeo y color tienen flujos propios con vista previa. El vídeo no lleva texto en v1. Añadir un color cambia el color del mood y queda en el historial. El color se elige con los usados recientemente o un selector libre cuyo cambio se ve en vivo en el fondo (sin tonos predefinidos de la vibra); sin restricciones en v1, con contraste del texto ajustado automáticamente.
- **Foto de perfil (2026-12-11):** hay foto de perfil. Mostrarla a quien no es contacto se configura en los ajustes del perfil y por defecto **no se muestra** a no contactos (en su lugar, icono de la vibra o iniciales). Los contactos sí la ven. El nombre de usuario frente a no contactos también es configurable en el perfil (por defecto oculto, confirmado). ❓ Implica almacenar imágenes en v1, que hasta ahora no subía archivos (fotos y vídeos del mood siguen en v2).
- **Banda sonora (2026-12-10):** la última música publicada (canción o lista) queda como banda sonora del mood; si es una lista, la lista es la banda sonora. Se muestra una sola cosa: el título de la canción o el nombre de la lista, nunca los dos (2026-12-11). La vista actual muestra la banda sonora y el último elemento que no sea música (si no hay, solo la banda sonora); el historial, con las publicaciones de música, solo en la vista completa.
- **Vías de contacto (2026-12-11):** invitación por enlace o interés mutuo en doble ciego con alguien cercano en el mapa (ambos con "Abierto a conocer"); sin búsqueda por nombre de usuario.
- **"Abierto a conocer" (2026-12-11, por ahora):** sigue siendo una opción del mood al salir en público; solo así se puede enviar y recibir interés en doble ciego (entre no contactos cercanos). Descartadas por ahora: quitarlo (estar visible = disponible) y moverlo a Ajustes.
- **Nivel por red, visibilidad por mood (2026-12-10):** en el mood solo se elige la visibilidad (qué redes lo ven); el nivel (actual o completo) lo decide cada red en sus permisos.
- **Límites (2026-12-10):** sin límite de elementos por mood; los textos (palabra, frase, reflexión) sí tienen límite de tamaño (palabra ≤ 30, frase ≤ 60 y reflexión ≤ 500 caracteres, 2026-12-11).
- **Crear en < 10 s (2026-12-10):** desde la pantalla inicial hasta tener el mood creado (vibra + Crear mood); añadir elementos o salir no cuenta.
- **Tiempo restante solo para el dueño (2026-12-10):** discreto y nunca visible para los demás.
- **Sin reaccionar ni responder (2026-12-10):** el espectador no tiene esas acciones; se corrigen en las creatividades. **Nivel invisible:** se llama **"Solo para mí"** (no estoy sociable, este mood es solo para mí).
- **Fin del mood y lo social:** las sintonías terminan y los intereses aún no mutuos se retiran en silencio; los contactos no dependen del mood.
- **Crear y salir:** primero se crea el mood y después se decide salir con él; la visibilidad se puede editar en cualquier momento.
- **Tiempo restante:** visible pero discreto.
- **Estadística del mood al terminar:** a v2.
- **Recuerdos:** al terminar la sesión, el mood se guarda como recuerdo de su dueño, para saber cómo fue su mood en un momento determinado. Al cerrarlo a mano se ofrece **eliminarlo o guardarlo como recuerdo**; pasadas las 24 h pasa a recuerdo automáticamente. Son **personales** (solo los ve su dueño, por ahora), **no caducan** y solo desaparecen si su dueño los borra. Se guardan **la hora y el contenido, nunca el lugar**. Sustituye al principio "presencia, no archivo" para el dueño.
- **"Solo para mí" no cuenta en la compañía:** no estás visible ni se puede interactuar contigo.
- **Estado:** modelo conceptual cerrado. Documento de concepto y flujos: `04-concepto-y-flujos.md` (borrador v0.1). Siguiente: revisarlo y maquetas de baja fidelidad; después, alinear `diseno-ux.md`, `maquetas.md`, F10, F20, F35, F40, contrato, modelo de datos y apps.
- **Documentos afectados:** `00-vision.md` (actualizado: §2, §2b, §3, §5, §11–§13). Por alinear cuando se cierren los pendientes: `diseno-ux.md` §2, `maquetas.md`, F10, F20 y las apps iOS y Android.

## D-041 · 2026-12-04 · Ronda 3 de reproducibilidad: cierre de bloqueantes y huecos
**Validadas por el usuario**
1. **Doble ciego estricto:** `POST /interests` responde **siempre `pending`**. Si hay interés mutuo, la coincidencia la crea un trabajo (cada ≤ 1 min) con **retraso aleatorio de 1–10 min** y ambos la reciben a la vez (push y `match.created`). Al crearla se **revalida todo F35 §4** (radio, compatibilidad, `open`, fantasma, bloqueo, sanción, límite de 3); si falla, el interés caduca en silencio.
2. **`agreed` se archiva:** pasa a `ended` a los **7 días** y libera el cupo de 3. `proximity` (`near`/`far`) solo se calcula durante **2 h** desde el acuerdo; después no se devuelve. Los contactos ya revelados no se pueden retirar.
3. **`listenersCount` solo para el dueño** (`GET /me/mood` y WS `mood.counter` al dueño). Se retira de `GET /moods/{id}`, de `/nearby`, del rol de observador y del número visible en "Mood conectado".
4. **Acoso por sintonía:** el dueño tiene **"Cortar sintonías"** (`POST /me/mood/listeners/cut`, termina todas las sintonías recibidas con `endReason=revoked`). Pasar a **fantasma** impide sintonías nuevas (`404`); **`company` (el valor por defecto) no las impide**: con "Solo compañía" se puede sintonizar igual. Tras "Cortar sintonías" el oyente puede volver a sintonizar mientras no lo bloqueen. *(Corregido el mismo día: la primera redacción incluía `company` por error.)* Una sintonía **termina a las 2 h** si el oyente lleva ese tiempo fuera del radio del mood.

**Por defecto mías (revisables)**
5. **Reincidencia F35:** "reporte aceptado" = decisión de moderación distinta de `keep`; la ventana de 30 días cuenta sobre `ModerationDecision.createdAt`; **exclusión de 30 días** (`User.f35ExcludedUntil`, en modelo y `Me`), `403 interest_not_allowed`, `openness` forzado a `company`, intereses y coincidencias terminados en silencio. Un reporte sigue contando como "reportante distinto" aunque el reportante borre su cuenta (`counted`).
6. **Moderación:** reporte único por (`reporterId`, `targetType`, `targetId`); `hiddenByReports` es columna booleana aparte de `Mood.status`; `remove_content` borra la frase; `warn` solo notifica; `suspend` lleva `suspendedUntil` y un trabajo que repone la cuenta; toda sanción termina intereses y coincidencias en silencio.
7. **Retenciones:** intereses caducados o retirados 8 días (reenvío a los 7 días desde la caducidad **o la retirada**); `ended` legible por id 7 días; el par de una coincidencia terminada o caducada queda en **cooldown de 30 días** para nuevos intereses y se retiene 30 días para poder reportar. El límite de 10/24 h cuenta filas creadas (incluidas las retiradas).
8. **Fantasma:** activarlo hace invisible a la persona **al instante** también para quien ya la tenía en sesión (`404`), no emite `mood.updated` por el cambio forzado de apertura y la cercanía de coincidencias vigentes pasa a no devolverse.
9. **Rastreo y evasión:** para la **beta** se aceptan (allowlist de 5, `/nearby` ≤ 6/min). **Antes del lanzamiento público**: id opaco por sesión en `/nearby`, tope de celdas distintas por hora, hash de identificador con cooldown tras sanción o intento de menor, App Attest y señal de edad de Apple (nuevo riesgo R15).
10. **Cliente y API:** el cambio de correo **sale de v1**; el paso de onboarding se guarda en local con un enum; `Music.uri` (`spotify:…`) obligatorio y sin "canción" de una playlist en el detalle; el detalle trae `myInterest {id, expiresAt}` y un motivo de no elegibilidad; "Bloquear y reportar" reporta primero y bloquea después; el registro con correo pide fecha de nacimiento y términos **antes** del alta (`pending_registrations`); push `userInfo {type, matchId}` y enlace `mood://match/{id}`; tras el cierre WS 4001 no se reconecta solo y la espera crece 1, 2, 4, 8, 15, 30 s; iconos SF Symbol y colores `onColor`/`colorDark` por vibra en F10 §4.1 (con borde en marcadores de bajo contraste).
11. **Beta:** una "coincidencia completa" es `agreed`; staging admite acelerar caducidades por configuración (`INTEREST_TTL`, `MATCH_TTL`) y los simulados pueden reportar solo allí; el propietario de Spotify cuenta como tester; criterio de primer día: ≥ 4 de 5 testers.
12. **Contradicciones resueltas:** celda H3 res. 10 manda sobre "~120 m" (D-039); `uri`/`kind` de OpenAPI manda sobre `trackUri`/`type`; un contacto por tipo (D-040); `ghost_cannot_match` vigente (clave `ghost.open_requires_off`); sin `interest.expired*` (caduca en silencio); `companionship {same, similar}` sin umbral y con singular "Alguien cerca siente algo parecido"; el push de coincidencia llega a **ambos**; la lista se ordena por compatibilidad y luego por tramo de distancia.

## D-042 · 2026-12-04 · Ronda 4 de reproducibilidad: cierre de contradicciones y canales laterales
**Validada por el usuario**
1. **Cortar sintonías con veto oculto:** al cortar, los oyentes que estaban sintonizando no pueden volver a sintonizar con ese dueño durante **30 días** (`404`, como si el mood no estuviera). El dueño sigue sin saber quiénes eran.

**Por defecto mías (revisables)**
2. **Límite de 3 en la otra persona (corrige D-041 §1):** el interés **espera hueco** mientras siga vigente; el trabajo lo reintenta en cada pasada y lo caduca en silencio si vence. Si falta presencia vigente de alguna parte, también se reintenta; solo caduca por radio cuando hay presencia de ambas y `gridDistance > 4`.
3. **`proximity` es una instantánea:** `near`/`far` se calcula **una sola vez** cuando ambos han marcado "quedar" y no se recalcula (evita localizar a la otra persona moviendo la propia celda); no se devuelve si alguna parte está en fantasma; se borra al archivar.
4. **Sin fugas del motivo de fin:** al oyente solo se le emite `connection.ended` con `reason` `ended` u `owner_unpublished`; bloqueo, baneo, borrado, `revoked` y `out_of_range` llegan como `ended`. `mood.counter` al dueño como máximo **1 por minuto**.
5. **Orden de errores uniforme** en `POST /interests` y `POST /connections`, y ambas exigen `nearby_seen`: 401/422 → cuenta (términos, suspendido) → **404** (bloqueo, invisible, fantasma, no abierto, veto, mood oculto) → 403 `interest_not_allowed` → 403 `out_of_range` → 422 `not_compatible` → 409 `already_interested` → 403 `match_limit` → 429 `interest_limit`. El cliente **nunca recibe** `target_not_open` ni `not_compatible` como motivo de no elegibilidad: en esos casos el botón no aparece. El interés enviado **no devuelve `expiresAt`** al cliente (sin cuenta atrás).
6. **Reportes más robustos:** `POST /reports` exige relación con el objetivo (haberlo visto en `/nearby` en la sesión, sintonía o coincidencia) y cuenta con ≥ 24 h de antigüedad; solo `remove_content`, `suspend` y `ban` cuentan como **reporte aceptado** (`warn` aplica solo a ese reporte). `hiddenByReports` es **sanción provisional**: termina intereses, coincidencias y sintonías y no permite enviar interés (F35 §4). Una suspensión repuesta devuelve `openness=company`.
7. **Coincidencias retenidas:** `block`, `report` y `end` por `matchId` se aceptan 30 días aunque la coincidencia esté `ended`/`expired`/archivada (el servidor resuelve el `userId`). Al revelar, el contacto se copia **cifrado** en `MatchChoice`; solo lo lee el cliente de la contraparte hasta archivar y moderación por reporte; se borra a los 30 días con el par. Sanción, exclusión y borrado terminan la coincidencia con cooldown de pareja de 30 días.
8. **Contacto `other`:** misma regla que la frase (sin enlaces ni `dominio.tld`) y pasa por moderación.
9. **Antes del lanzamiento público (se suma a R15):** hash retenido 30–90 días por sanción, exclusión o bloqueo recibido para evitar la evasión borrando la cuenta; 18+ con señal de edad de Apple y cooldown tras intento de menor.
10. **Beta:** `TIME_SCALE` único que acelera **todas** las caducidades (24 h, 48 h, 7 d, 30 d, 2 h); `INTEREST_TTL` mínimo 15 min; los simulados pueden bloquear y activar fantasma solo en staging; guion de pruebas de bloqueo, fantasma y 18+ con 2 dispositivos reales; "< 10 s" se mide de abrir el editor a publicar; "cero incidentes" = ninguno fuera de los riesgos aceptados de R15.
11. **API y cliente:** `GET /config {termsVersion, termsUrl, privacyUrl}` (valor inicial `termsVersion="1"`, URLs reales pendientes); scope `user-read-private` para `isPremium` y `reconnect_required` local; reproducir `contextUri ?? uri`; "ahora suena" caduca a los 10 min con trabajo ≤ 1 min y `PUT /me/mood/music` no sube `version` ni da `409`; `sid` estable al rotar el refresh; `/auth/refresh` ≤ 30/15 min por IP; URLs https de contacto por tipo (`instagram.com/{u}`, `wa.me/{n}`, `t.me/{u}`); orden de onboarding perfil → escalera y enum del contrato; el toque en un grupo de mapa abre una hoja con la lista; banner "Usar aquí" para el cierre 4001 y aviso de sesión caducada; el reporte desde un detalle usa `targetType=user`; "Bloquear y reportar" con `409 already_reported` continúa con el bloqueo; `match.created` con la app en primer plano muestra un banner; avisos de "primera vez" por cuenta (se borran al borrar la cuenta).
12. **Contradicciones resueltas:** `interest_not_allowed` (no `ghost_cannot_match`) para fantasma en interés; push `match_created|match_agreed` con tope de 10/día y sin `loc-args`; solo el fantasma impide sintonías nuevas; fin por 2 h fuera de radio = `out_of_range` (visible como `ended`); `Interest.status` `pending`/`active` unificado en `pending`; celda H3 res. 10 (~66 m); `Entity`/`entityId`/`ProviderAccount` retirados de los PRD; spotify `uri` solo playlist o track (el álbum va en `contextUri`).

## D-043 · 2026-12-06 · Repos separados: este repo solo contiene la definición

1. **Este repositorio** (`jnillo/mobile-development-harness`) contiene solo documentación y contratos: `product/`, `docs/`, `backend/openapi.yaml` y las plantillas/agentes. **No se sube aquí código de producto** (backend, app iOS ni otro).
2. **El código vive en repos privados aparte** bajo la cuenta `jnillo`. Primero: `jnillo/mood-backend` (Go + PostgreSQL). La app iOS tendrá el suyo cuando se cree.
3. `backend/openapi.yaml` sigue siendo la fuente de verdad del contrato. El backend la valida con un test de contrato que lee su ruta de `OPENAPI_PATH`; los cambios de contrato se hacen aquí y luego se implementan en el repo de código.

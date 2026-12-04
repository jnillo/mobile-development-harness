# Maquetas de baja fidelidad (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 · **Decisión:** D-038
- Precedencia: `02-decisiones.md` > `contrato-tecnico.md` > `diseno-ux.md` > este documento > PRD. Los textos salen de `catalogo-textos.md` (se citan por clave). Medidas en pt sobre un iPhone de 393×852.
- Son esquemas de estructura, no diseño visual: colores, iconos finos y tipografía se concretan al construir (SF Pro y SF Symbols). Convenciones: `[ ]` botón, `( )` control segmentado, `▒` color del mood, `░` imagen/carátula, `◉` marcador, `…` contenido variable.

## 0. Reglas comunes
- **Barra inferior** de 3 pestañas: Cerca · Mi mood · Ajustes (`nearby.tab`, `mymood.tab`, `settings.tab`). Se oculta en "Mood conectado".
- **Márgenes** 16 pt; espaciado base 8 pt; objetivos táctiles ≥ 44×44 (RF-23 de F51); esquinas de tarjeta 16 pt.
- **Color del mood:** tiñe tarjeta, marcador y, solo en "Mood conectado", la pantalla; el texto sobre él se ajusta a contraste AA (F64).
- **Banner global** "Sin conexión" (`nearby.offline_notice`) bajo la barra de estado; **toasts** abajo sobre la barra de pestañas.
- **Estados** que toda pantalla debe diseñar: cargando, vacío, sin red, error con Reintentar (diseno-ux §5).

---

## 1. Cerca · Mapa
```
┌───────────────────────────────┐
│ ( Mapa | Lista )     [↻] [◎]  │  segmentado · actualizar · recentrar
│ ┌───────────────────────────┐ │
│ │ 👻 Modo fantasma: no eres  │ │  solo si está activo (nearby.ghost_indicator)
│ │ visible                    │ │
│ │                            │ │
│ │       ◉▒    ◉▒ 3           │ │  marcador = color + iniciales/avatar;
│ │   ◉▒          ◉▒           │ │  grupo con contador (nearby.cluster)
│ │        (Tú)                │ │  mi marcador con distintivo "Tú"
│ │   ╌╌ radio 500 m ╌╌        │ │  círculo del radio de búsqueda
│ └───────────────────────────┘ │
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Marcador:** círculo del color principal; iniciales o avatar; icono de nota si hay música (`nearby.music_indicator`); marca "En match con…" (`nearby.match_of`).
- **Interacción:** tocar marcador → hoja de detalle (pantalla 3, detent medio); tocar grupo (personas con el mismo `center`) → acerca el mapa, sin zoom más fino que una celda; el mapa **no se refresca solo** (D-021): [↻] actualiza, [◎] recentra.
- **Estados:** cargando (`nearby.loading`); vacío (`nearby.empty.*` con Publicar mi mood / Invitar / Reintentar); sin ubicación (`nearby.no_location.*` con Abrir Ajustes); precisión baja (`nearby.low_accuracy`); sin red (`nearby.offline_notice`, con lo último cargado).
- **Accesibilidad:** la lista (pantalla 2) es la alternativa al mapa; cada marcador se anuncia con nombre, título y tramo.

## 2. Cerca · Lista
```
┌───────────────────────────────┐
│ ( Mapa | Lista )     [↻]      │
│ Ordenar: ( Cercanía | Parecido )  [Similares]
│ ┌───────────────────────────┐ │
│ │▒▒ Entrenando duro…     ♪  │ │  tarjeta teñida del color principal
│ │▒▒ Ana · < 150 m · 2 conect.│ │  nombre · tramo · contador
│ └───────────────────────────┘ │
│ ┌───────────────────────────┐ │
│ │▒▒ Estudiando       Muy parecido │  indicador de parecido (sin %)
│ │▒▒ Anónimo · 150–300 m     │ │
│ └───────────────────────────┘ │
│  Mostramos las 100 personas…  │  nearby.limit_notice
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Orden:** por tramo (`lt_150`, `150_300`, `300_500`) y, dentro, aleatorio estable; "Parecido" ordena por similitud (F23). Sin mood propio, **Similares** abre `nearby.similar.no_mood.*`.
- **Interacción:** tirar para actualizar; tocar tarjeta → hoja de detalle (pantalla 3). Los anónimos no muestran avatar (`owner.anonymous`).
- **Estados:** como en el mapa, con el vacío en el centro de la lista.

## 3. Detalle de mood (hoja inferior)
```
┌───────────────────────────────┐
│ ━━━                       [⋯] │  detents medio / grande · ⋯ Reportar, Bloquear
│ ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒ │  cabecera del color principal
│ Entrenando duro en el gym     │  título
│ Ana · < 150 m · 2 conectados  │
│ Texto del mood hasta 280…     │
│ ┌────┐┌────┐┌────┐┌────┐      │  carrusel de imágenes (sin avance
│ │░░░░││░░░░││░░░░││░░░░│      │  automático); "En revisión" sobre pending
│ └────┘└────┘└────┘└────┘      │
│ ┌───────────────┐             │  vídeo = miniatura + ▶ (no suena hasta
│ │  ░░░░░  ▶     │ canal·YouTube│  conectar: detail.video.connect_to_play)
│ └───────────────┘             │
│ ♪ Playlist · Spotify  [Abrir] │  carátula sin recortar; sin audio hasta conectar
│ ───────────────────────────── │
│ [        Conectarme        ]  │  → Entrar como invitado | Hacer match
└───────────────────────────────┘
```
- **Música y vídeo son excluyentes** (D-031): se muestra solo uno de los dos bloques.
- **Botón Conectarme:** abre dos opciones, **Entrar como invitado** y **Hacer match**. Estados deshabilitados con motivo: fuera de radio (`detail.disabled.out_of_range`), ya en match (`...match_in_match`), fantasma (`...match_ghost`), matches entrantes (`...match_incoming`). Si ya hay una conexión: `detail.connect_switch.*`. Primera conexión: `detail.first_connect.*`. Hacer match pide `match.confirm.*`.
- **Previsualización** (desde Mi mood): misma hoja con `detail.preview_note` y sin Conectarme.
- **Estados:** mood despublicado (`detail.unavailable`), sin música (`detail.music.none_now`), música no disponible, vídeo no disponible, contenido en revisión, vetado (`error.connection_unavailable`).

## 4. Mood conectado (pantalla completa)
```
┌───────────────────────────────┐
│ Conectado a Ana   [Invitado]  │  banner arriba (connect.banner + marca de modo);
│                               │  nunca cubre el reproductor de YouTube
│ ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒ │  toda la pantalla teñida del color principal
│  Entrenando duro en el gym    │
│  Texto del mood…              │
│  ┌────┐┌────┐┌────┐           │
│  │░░░░││░░░░││░░░░│           │
│  └────┘└────┘└────┘           │
│  ┌───────────────┐            │  vídeo ≥ 200×200, sin nada encima
│  │  reproductor  │            │
│  └───────────────┘            │
│  ♪ ░ Playlist · Spotify ▶/⏸   │  carátula sin tinte; logo ≥ 70 px; solo play/pausa
│  [🔇 Silenciar música]  3 conectados │
│  [Hacer match]  [ Desconectar ]│  Desconectar siempre visible
└───────────────────────────────┘
```
- **Sin barra de pestañas mientras está abierta, pero minimizable** (`connect.minimize`): queda una mini-barra `connect.minibar` sobre la barra de pestañas para volver (D-039). Respuesta háptica ligera al conectar y desconectar; el color transiciona en ≤ 400 ms y respeta "Reducir movimiento".
- **Modo Match:** la marca cambia a `connect.mode.match`; el botón pasa a **Pasar a invitado**; el mood mostrado es el espejo en vivo del dueño. **Anónimo** (fantasma): `connect.anonymous_notice` y solo Invitado.
- **Estados:** `reconnecting` (`connect.reconnecting`, último estado visible; falla a los 60 s con `connect.reconnect_failed.*`; la conexión se conserva 15 min); cambio de playlist (`connect.music_changed`); sin Spotify/Premium/dispositivo (`connect.music.*`: "Ves la música, no la oyes"); mood despublicado (`connect.owner_unpublished`) o conexión terminada/expulsado (`connect.ended`, genérico).

## 5. Mi mood (propio + dueño)
```
┌───────────────────────────────┐
│ Modo fantasma           ( ○ ) │  interruptor arriba (mymood.ghost.*)
│ Publicado · Mood activo       │  estado (mymood.status.*)
│ ┌───────────────────────────┐ │
│ │▒▒ Entrenando duro…     ♪  │ │  tarjeta de mi mood
│ │▒▒ [Editar][Previsualizar] │ │
│ │▒▒ [Despublicar]           │ │
│ └───────────────────────────┘ │
│ Mis moods ›                   │  guardados (F16)
│ ───────── Conectados (3) ──── │  solo si hay conectados (owner.title)
│ ◉ Ana        Invitado  [Expulsar]│  anónimos sin nombre ni avatar
│ ◉ Anónimo    Match     [Expulsar]│
│ 1 en match                    │
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Sin mood:** `mymood.empty.*` y [Crear mi mood]. **En revisión** (`mymood.status.in_review`): no editable, sí despublicable. **Suspendido/baneado:** pantalla con `account.suspended.*` / `account.banned.*` y `support@mood.app`. **En match:** `mymood.in_match_with`; Editar y Despublicar piden `match.edit_blocked.*` / `match.unpublish_blocked.*`.
- **Expulsar:** `owner.kick.*`; después se ofrece **Bloquear** (`owner.kick.block_prompt.*`).

## 6. Editor de mood
```
┌───────────────────────────────┐
│ [Cancelar]  Nuevo mood [Publicar]│  Guardar cambios si se edita uno publicado
│ Título*                 12/60 │  contador; obligatorio
│ [ Entrenando duro en el gym ] │
│ Color principal  ◉▒  Secundario ◉▒ │  selector + muestra de contraste
│  Así se verá el texto         │  editor.contrast.sample / warning
│ Texto                  40/280 │  sin enlaces (D-033)
│ [ Cuéntalo en pocas palabras ]│
│ Imágenes (máx. 4)             │
│ [░][░][ + ]                   │  reordenar con mantener y arrastrar
│ Música | Vídeo                │  una sola opción (D-031)
│ [ Elegir playlist Spotify ]   │  o pegar enlace de YouTube
│ Cualquiera cerca verá…        │  editor.public_notice
│ [Previsualizar] [Guardar como…]│
└───────────────────────────────┘
```
- **Máquina de estados:** `empty → draft → publishing → published` y `editing → saving` (diseno-ux §2b). `publishing` bloquea el botón hasta ≤ 5 s; imágenes "En revisión"; `network_error` conserva el borrador local; `moderation_rejected` marca el elemento.
- **Salir con cambios:** `editor.discard.*`. **Despublicar:** `editor.unpublish.*`. Éxito: `editor.toast.published` / `editor.toast.saved`.
- **Errores de campo:** título obligatorio (`editor.field.title_required`), enlaces en texto (`error.validation.no_links`), música y vídeo a la vez (`music_video_exclusive`), 4 imágenes (`editor.images.limit`).

---

## 7. Flujo resumido
`Bienvenida → Onboarding (nombre/avatar, Spotify opcional, ubicación, notificaciones) → Cerca → Detalle → Conectarme → Mood conectado → Desconectar → Cerca`. Las pantallas de Bienvenida, Onboarding, Ajustes, Mis moods y Reportar siguen la estructura de `diseno-ux.md` §3 y sus claves del catálogo (§1, §7, §9, §10); no tienen maqueta propia en v1.

## 8. Pendiente
- ❓ Nombre y logotipo definitivos; sistema de iconos y tipografía.
- ❓ Maquetas de alta fidelidad y comprobación con VoiceOver y Dynamic Type grande.
- ❓ Distribución exacta de la lista del dueño con muchos conectados (paginación).

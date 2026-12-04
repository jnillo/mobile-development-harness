# Maquetas de baja fidelidad (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 · **Decisiones:** D-038; rehechas por **D-040** (escalera de niveles, 12 vibras, sintonizar, coincidencia).
- Precedencia: `02-decisiones.md` > `contrato-tecnico.md` > `diseno-ux.md` > este documento > PRD. Los textos salen de `catalogo-textos.md` (se citan por clave). Medidas en pt sobre un iPhone de 393×852.
- Son esquemas de estructura, no diseño visual: colores, iconos finos y tipografía se concretan al construir (SF Pro y SF Symbols). Convenciones: `[ ]` botón, `( )` control segmentado, `▒` color de la vibra, `░` carátula, `◉` marcador, `{i}` icono de la vibra, `…` contenido variable.
- Versión anterior (D-038, con Invitado/Match, imágenes, vídeo y lista de conectados): commit `e6eed63`.

## 0. Reglas comunes
- **Barra inferior** de 3 pestañas: Cerca · Mi mood · Ajustes (`nearby.tab`, `mymood.tab`, `settings.tab`). Se oculta en "Mood conectado" y en Coincidencia (modal).
- **Márgenes** 16 pt; espaciado base 8 pt; objetivos táctiles ≥ 44×44 (RF-23 de F51); esquinas de tarjeta 16 pt.
- **Vibra:** color fijo + icono + nombre (`vibe.*`); el texto sobre el color cumple contraste ≥ 4.5:1 y **el color nunca es la única señal**. Tiñe tarjeta y marcador y, solo en "Mood conectado", la pantalla.
- **Banner global** "Sin conexión" (`nearby.offline_notice`) bajo la barra de estado; **toasts** abajo sobre la barra de pestañas.
- **Estados** que toda pantalla debe diseñar: cargando, vacío, sin red, error con Reintentar (diseno-ux §5). **Nunca** un estado de rechazo de un interés.

---

## 1. Cerca · Mapa
```
┌───────────────────────────────┐
│ ( Mapa | Lista )     [↻] [◎]  │  segmentado · actualizar · recentrar
│ ┌───────────────────────────┐ │
│ │ Compañía                  │ │  company.title
│ │ 12 personas cerca sienten │ │  company.summary (plural) · company.same_vibe
│ │ algo parecido · 4 igual   │ │
│ └───────────────────────────┘ │
│ ┌───────────────────────────┐ │
│ │ 👻 Modo fantasma: no eres  │ │  solo si está activo (nearby.ghost_indicator)
│ │ visible                    │ │
│ │     ◉{i}    ◉{i} 3         │ │  marcador = color + icono de vibra + iniciales;
│ │   ◉{i}         ◉{i}♪       │ │  grupo con contador (nearby.cluster); ♪ música
│ │        (Tú)                │ │  mi marcador con distintivo "Tú"
│ │   ╌╌ radio 500 m ╌╌        │ │  círculo del radio fijo
│ └───────────────────────────┘ │
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Marcador:** círculo del color de la vibra con su icono; iniciales o avatar; nota si hay música (`nearby.music_indicator`); marca "Abierto a conocer" (`nearby.open_indicator`).
- **Compañía (nivel 0):** `company.summary` y `company.same_vibe`. Sin mood propio: `company.no_mood` + [Publicar mi mood]. Cero: `company.none`.
- **Interacción:** tocar marcador → hoja de detalle (pantalla 3, detent medio); tocar grupo (personas con el mismo `center`) → acerca el mapa, sin zoom más fino que una celda; el mapa **no se refresca solo** (D-021): [↻] actualiza, [◎] recentra.
- **Estados:** cargando (`nearby.loading`); vacío (`nearby.empty.*`); sin ubicación (`nearby.no_location.*`); precisión baja (`nearby.low_accuracy`); sin red (`nearby.offline_notice`).
- **Accesibilidad:** la lista (pantalla 2) es la alternativa al mapa; cada marcador se anuncia con nombre, vibra y tramo (`a11y.map.marker`).

## 2. Cerca · Lista
```
┌───────────────────────────────┐
│ ( Mapa | Lista )     [↻]      │
│ 12 personas cerca sienten algo│  company.summary
│ parecido                      │
│ ┌───────────────────────────┐ │
│ │▒▒ {i} Concentrado       ♪ │ │  tarjeta teñida; icono + nombre de vibra
│ │▒▒ «Estudiando para el…»   │ │  frase truncada
│ │▒▒ Ana · < 150 m · Abierto │ │  nombre · tramo · apertura
│ └───────────────────────────┘ │
│ ┌───────────────────────────┐ │
│ │▒▒ {i} Tranquilo           │ │
│ │▒▒ Luis · 150–300 m        │ │
│ └───────────────────────────┘ │
│  Mostramos las 100 personas…  │  nearby.limit_notice
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Orden:** por tramo (`lt_150`, `150_300`, `300_500`) y, dentro, aleatorio estable. Se retiran el orden "Parecido" y el botón "Similares" (D-040).
- **Interacción:** tirar para actualizar; tocar tarjeta → hoja de detalle. Sin contador de conectados ni marcas de match.
- **Estados:** como en el mapa, con el vacío en el centro de la lista.

## 3. Detalle de mood (hoja inferior)
```
┌───────────────────────────────┐
│ ━━━                       [⋯] │  detents medio / grande · ⋯ Reportar, Bloquear
│ ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒ │  cabecera del color de la vibra
│ {i} Concentrado               │  vibra.* (icono + nombre)
│ «Estudiando para el examen»   │  frase completa (≤ 60)
│ Ana · < 150 m                 │
│ Abierto a conocer             │  openness.open (si procede)
│ ♪ Playlist · Spotify  [Abrir] │  carátula sin recortar; sin audio hasta sintonizar
│ ───────────────────────────── │
│ [        Sintonizar        ]  │  detail.tune (nivel 1)
│ Mismo mood                    │  compat.same / compat.similar
│ [  Me apetece conocerte    ]  │  interest.cta (nivel 2; solo si elegible)
└───────────────────────────────┘
```
- **Sintonizar:** pasa a "Mood conectado". Deshabilitado con motivo: fuera de radio (`detail.disabled.out_of_range`). Primera vez: `detail.first_tune.*` ("La persona sabrá que alguien sintoniza, no que eres tú"). Si ya sintonizo con otra persona: `detail.tune_switch.*`.
- **Me apetece conocerte:** solo aparece si ambos están abiertos, compatibles (misma vibra o misma familia), dentro del radio, sin fantasma ni bloqueo (F35 §4). Si es elegible pero yo estoy en `company`: `interest.cta.enable_open.*` ofrece abrirme (con `safety.first_open.*` la primera vez). Primera vez que envío: `interest.first.*` (doble ciego). Tras enviar: el botón pasa a "Interés enviado · caduca en X h" (`interest.sent.status`) con [Retirar interés]. Si el otro ya me había mostrado interés, nace la coincidencia (pantalla 7). Errores: `error.interest_not_allowed`, `error.not_compatible`, `error.already_interested`, `error.interest_limit`.
- **Previsualización** (desde Mi mood): misma hoja con `detail.preview_note`, sin Sintonizar ni interés.
- **Estados:** mood despublicado (`detail.unavailable`), sin música (`detail.music.none_now`), música no disponible (`detail.music.unavailable`), sin red.

## 4. Mood conectado (pantalla completa)
```
┌───────────────────────────────┐
│ Sintonizando con Ana   [ _ ]  │  connect.banner · minimizar (connect.minimize)
│ ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒ │  toda la pantalla teñida con la vibra
│        {i}  Concentrado       │
│   «Estudiando para el examen» │
│                               │
│  ♪ ░ Playlist · Spotify ▶/⏸   │  carátula sin tinte; logo ≥ 70 px; solo play/pausa
│  [🔇 Silenciar música]        │
│  3 personas sintonizan        │  listeners.count (sin nombres)
│  [  Dejar de sintonizar    ]  │  connect.disconnect, siempre visible
└───────────────────────────────┘
```
- **Sin barra de pestañas mientras está abierta, pero minimizable:** queda una mini-barra `connect.minibar` sobre la barra de pestañas para volver (D-039). Respuesta háptica ligera al sintonizar y terminar; el color transiciona en ≤ 400 ms y respeta "Reducir movimiento".
- **Mi mood no cambia** al sintonizar (F30 §5.3). No hay modos Invitado/Match, anonimato, lista de quien sintoniza ni expulsar.
- **Estados:** `reconnecting` (`connect.reconnecting`, último estado visible; falla a los 60 s con `connect.reconnect_failed.*`; la sintonía se conserva 15 min); cambio de música (`connect.music_changed`, máx. uno cada 10 s); sin Spotify/Premium/dispositivo (`connect.music.*`: "Ves la música, no la oyes"); mood despublicado (`connect.owner_unpublished`); sintonía terminada (`connect.ended`, genérico).

## 5. Mi mood (propio, intereses y coincidencias)
```
┌───────────────────────────────┐
│ Modo fantasma           ( ○ ) │  interruptor arriba (mymood.ghost.*)
│ Publicado · Mood activo       │  estado (mymood.status.*)
│ ┌───────────────────────────┐ │
│ │▒▒ {i} Concentrado       ♪ │ │  tarjeta de mi mood
│ │▒▒ «Estudiando…»           │ │
│ │▒▒ Abierto a conocer       │ │  openness.*
│ │▒▒ [Editar][Previsualizar] │ │
│ │▒▒ [Despublicar]           │ │
│ └───────────────────────────┘ │
│ 12 personas cerca sienten algo│  company.summary
│ parecido                      │
│ 3 personas sintonizan contigo │  mymood.listeners (sin lista)
│ ── Intereses enviados ─────── │  mymood.interests.title
│ Ana · Interés enviado · 18 h  │  interest.sent.status  [Retirar]
│ ── Coincidencias ──────────── │  mymood.matches.title
│ Marta · quedan 40 h        ›  │  mymood.matches.item → pantalla 7
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Sin mood:** `mymood.empty.*` y [Crear mi mood]. Las secciones de intereses y coincidencias se ocultan si están vacías o muestran `mymood.interests.empty` / `mymood.matches.empty`. **En revisión** (`mymood.status.in_review`): no editable, sí despublicable. **Suspendido/baneado:** `account.suspended.*` / `account.banned.*` y `support@mood.app`.
- **Apertura:** con fantasma activo, `open` no está disponible (`ghost.open_requires_off`). **Despublicar** o pasar a "Solo compañía" retira intereses pendientes (`openness.to_company.*`, `editor.unpublish.*`); despublicar termina además las coincidencias.
- **Intereses enviados:** solo vigentes; nunca se muestra respuesta ni rechazo. Al caducar, la fila desaparece en silencio.
- **Interacción:** tocar una coincidencia abre la pantalla 7; el push `push.match.created` abre la misma pantalla.

## 6. Editor de mood (vibras)
```
┌───────────────────────────────┐
│ [Cancelar]  Nuevo mood [Publicar]│  Guardar cambios si se edita uno publicado
│ ¿Cómo te sientes?             │  editor.vibe.title (obligatorio)
│ ┌──┐┌──┐┌──┐  Calma           │  rejilla 12 vibras, 4 familias
│ │{i}││{i}││{i}│ Tranquilo·Concentrado·Soñador
│ └──┘└──┘└──┘                  │
│ ┌──┐┌──┐┌──┐  Energía         │
│ ┌──┐┌──┐┌──┐  Alegría         │
│ ┌──┐┌──┐┌──┐  Introspección   │  celdas ≥ 44×44; la elegida con ✓
│ Frase (opcional)        12/60 │  editor.field.phrase · editor.counter
│ [ Una frase corta, si quieres ]│
│ Música                        │
│ [ Elegir playlist / Ahora suena ]│  F15; consentimiento editor.music.consent.*
│ ¿Hasta dónde quieres llegar hoy?│  openness.title
│ (Solo compañía | Abierto a conocer)│  openness.company / openness.open
│ Los demás ven tu mood y…      │  openness.*.desc
│ Así lo verán los demás ▒▒▒    │  vista previa (editor.preview_card)
│ Cualquiera cerca verá tu vibra…│  editor.public_notice
└───────────────────────────────┘
```
- **Publicar** se habilita en cuanto hay vibra (`editor.vibe.required` si falta); un mood con solo vibra es válido y queda en "Solo compañía". Flujo feliz ≤ 10 s.
- **Máquina de estados:** `empty → draft → publishing → published` y `editing → saving` (diseno-ux §2b). `network_error` conserva el borrador local (`editor.error.network`); frase rechazada: `editor.phrase.rejected` y el resto se puede publicar.
- **Apertura:** elegir "Abierto a conocer" la primera vez muestra `safety.first_open.*`; con fantasma activo no se puede (`ghost.open_requires_off`).
- **Salir con cambios:** `editor.discard.*`. **Despublicar:** `editor.unpublish.*`. Éxito: `editor.toast.published` / `editor.toast.saved`.
- **Errores de campo:** frase con enlaces (`error.validation.no_links`), exceso de longitud (`error.validation.too_long`). Se retiran título, color libre, texto largo, imágenes y vídeo.

## 7. Coincidencia (elección y revelado)
```
┌───────────────────────────────┐
│ [✕]  Coincidencia   [Esto no va bien]│  match.title · match.not_ok (siempre visible)
│ ¡Tenéis una coincidencia!     │  match.created.title (primera vez)
│ (avatar) Marta                │
│ ▒▒ {i} Concentrado · Mismo mood│  vibra y frase del otro (F35 §5.4)
│ «Estudiando…»                 │
│ Elegid cómo conoceros · 40 h  │  match.status.pending_choice
│ ┌───────────────────────────┐ │
│ │ [✓] Quedar en persona     │ │  match.choice.meet (+ _desc)
│ │ [✓] Compartir contacto    │ │  match.choice.share (+ _desc)
│ │     Contacto: (Instagram ▾)│ │  match.choice.contact_picker
│ └───────────────────────────┘ │
│ No verás lo que elige la otra │  match.choice.private_note
│ [   Guardar elección       ]  │  match.choice.save
│ [ Terminar coincidencia ]     │  match.end
└───────────────────────────────┘
```
**Revelado (mismo modo en ambos):**
```
│ Contactos revelados           │  match.reveal.contact.title
│ Contacto de Marta             │
│ @marta.q · Instagram  [Copiar][Abrir Instagram]
│ ───────────────────────────── │
│ Los dos queréis conoceros     │  match.reveal.meet.title
│ Ahora estáis cerca            │  match.near / match.far (sin distancia ni ubicación)
│ Elegid un lugar público…      │  match.meet.place_hint · safety.tip.*
```
- **Estados:** `pending_choice` (48 h); mi elección guardada pero la otra desconocida (no se revela hasta que coincidan); `agreed` con revelado de contacto y/o de "quedar"; **"Esta coincidencia ya no está disponible"** (`match.unavailable`) si la otra persona termina, hay bloqueo o caduca, sin motivo ni notificación; sin contactos guardados (`match.choice.none_saved.*` → Mis contactos); sin red con Reintentar.
- **Seguridad:** al elegir "Quedar": `safety.meet.title` y `safety.tip.*`, más `safety.disclaimer`. Antes de confirmar compartir contacto: `match.reveal.irreversible.*` (irreversible). **Esto no va bien:** hoja con Bloquear / Reportar / Bloquear y reportar (`match.not_ok.*`, `match.not_ok.revealed_note`); bloquear termina la coincidencia.
- **Terminar:** confirmación `match.end.*`; la otra persona ve `match.unavailable`.
- **Aviso suave** con muchas coincidencias abiertas: `match.many_active` (❓ pendiente, F35 §5.10).
- **Accesibilidad:** VoiceOver anuncia creación, revelado y terminación (`a11y.announce.match_*`, `a11y.announce.contact_revealed`); el estado nunca depende solo del color.

## 8. Mis contactos (Ajustes)
```
┌───────────────────────────────┐
│ ‹ Ajustes   Mis contactos     │  contacts.title
│ Solo se comparten con quien tú│  contacts.subtitle
│ elijas, cuando los dos aceptáis│
│ ┌───────────────────────────┐ │
│ │ Instagram   @ana.q   [✎][🗑]│ │  contact.kind.* (hasta 4)
│ │ WhatsApp    +34…     [✎][🗑]│ │
│ └───────────────────────────┘ │
│ [ + Añadir contacto ]         │  contacts.add · contacts.limit
│ Compartirás tu número con…    │  contacts.whatsapp_notice (al guardar WhatsApp)
│ Mood no verifica que un       │  contacts.not_verified
│ contacto sea real…            │
│ Se guardan cifrados…          │  contacts.encrypted_note
└───────────────────────────────┘
```
- **Alta/edición:** tipo (`contact.kind.*`) y campo (`contacts.field.*`); validación local (`contacts.error.*`): Instagram 1–30 `[A-Za-z0-9._]`, WhatsApp E.164, Telegram 5–32, otro (etiqueta ≤ 20 + valor ≤ 60, sin enlaces).
- **Borrar:** `contacts.delete.*` ("si ya lo compartiste, la otra persona lo conserva"). Éxito: `contacts.saved`.
- **Estados:** vacío (`contacts.empty.*`), límite de 4, sin red con Reintentar. Al borrar la cuenta se eliminan los contactos (`settings.delete.step1.body`).

---

## 9. Flujo resumido
`Bienvenida → Onboarding (nombre/avatar, Spotify opcional, ubicación, notificaciones) → Cerca (compañía) → Detalle → Sintonizar → Mood conectado → Dejar de sintonizar → Cerca`. Y, con apertura activa: `Detalle → Me apetece conocerte → Interés enviado → (interés mutuo) → Coincidencia → elegir Quedar / Compartir contacto → revelado`. Bienvenida, Onboarding, Ajustes y Reportar siguen la estructura de `diseno-ux.md` §3 y sus claves del catálogo (§1, §9, §10); no tienen maqueta propia en v1. Mis moods se retira (D-040).

## 10. Pendiente
- ❓ Nombre y logotipo definitivos; sistema de iconos (un SF Symbol por vibra) y tipografía.
- ❓ Maquetas de alta fidelidad y comprobación con VoiceOver y Dynamic Type grande (en especial la rejilla de vibras).
- ❓ Si se muestra algún aviso de interés caducado (F35 §5.2: no hay rechazo).
- ❓ Si se limitan las coincidencias simultáneas (`match.many_active`, F35 §5.10).

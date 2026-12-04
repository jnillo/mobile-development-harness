# Maquetas de baja fidelidad (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 (D-042) · **Decisiones:** D-038; rehechas por **D-040** (escalera de niveles, 12 vibras, sintonizar, coincidencia); ajustadas por **D-041** (doble ciego sin cuenta atrás, contador solo para el dueño, cortar sintonías, compañía singular/plural) y ampliadas con onboarding, Ajustes, reportar, cortar sintonías y modo fantasma; **D-042** añade bienvenida y registro, verificación, fecha y términos, selector de música, cuenta suspendida o desactivada, recorte de avatar y banners globales (22 secciones, 19 pantallas) y ajusta veto de 30 días tras cortar, motivos de elegibilidad, `proximity` instantánea y orden del onboarding.
- Precedencia: `02-decisiones.md` > `contrato-tecnico.md` > `diseno-ux.md` > este documento > PRD. Los textos salen de `catalogo-textos.md` (se citan por clave). Medidas en pt sobre un iPhone de 393×852.
- Son esquemas de estructura, no diseño visual: colores, iconos finos y tipografía se concretan al construir (SF Pro y SF Symbols). Convenciones: `[ ]` botón, `( )` control segmentado, `▒` color de la vibra, `░` carátula, `◉` marcador (`◉̲` = con borde), `{i}` icono de la vibra, `…` contenido variable.
- Versión anterior (D-038, con Invitado/Match, imágenes, vídeo y lista de conectados): commit `e6eed63`.

## 0. Reglas comunes
- **Barra inferior** de 3 pestañas: Cerca · Mi mood · Ajustes (`nearby.tab`, `mymood.tab`, `settings.tab`). Se oculta en "Mood conectado" y en Coincidencia (modal).
- **Márgenes** 16 pt; espaciado base 8 pt; objetivos táctiles ≥ 44×44 (RF-23 de F51); esquinas de tarjeta 16 pt.
- **Vibra:** color fijo + icono + nombre (`vibe.*`); el texto sobre el color cumple contraste ≥ 4.5:1 y **el color nunca es la única señal**. Tiñe tarjeta y marcador y, solo en "Mood conectado", la pantalla.
- **Banner global** "Sin conexión" (`nearby.offline_notice`) bajo la barra de estado; **toasts** abajo sobre la barra de pestañas. Otros banners globales (sesión desplazada, coincidencia en primer plano): pantalla 19.
- **Colores neutros** (fondo, acento, error, texto) con valores claro/oscuro y contraste: `diseno-ux.md` §1b; los de las vibras, solo F10 §4.1.
- **Estados** que toda pantalla debe diseñar: cargando, vacío, sin red, error con Reintentar (diseno-ux §5). **Nunca** un estado de rechazo de un interés.

---

## 1. Cerca · Mapa
```
┌───────────────────────────────┐
│ ( Mapa | Lista )     [↻] [◎]  │  segmentado · actualizar · recentrar
│ ┌───────────────────────────┐ │
│ │ Compañía                  │ │  company.title
│ │ 12 personas cerca sienten │ │  company.summary (plural) · company.same_vibe
│ │ algo parecido; 4 exactamente igual │  (1 persona: «Alguien cerca siente algo parecido»)
│ └───────────────────────────┘ │
│ ┌───────────────────────────┐ │
│ │ 👻 Modo fantasma: no eres  │ │  solo si está activo (nearby.ghost_indicator; se activa en Mi mood)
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
- **Marcador:** círculo del color de la vibra con su icono; **con borde** (`◉̲`) si la vibra es de bajo contraste con el mapa (regla y valores `onColor`, `colorDark`, símbolo y borde: F10 §4.1, no se copian aquí); iniciales o avatar; nota si hay música (`nearby.music_indicator`); marca "Abierto a conocer" (`nearby.open_indicator`).
- **Compañía (nivel 0):** `company.summary` (singular «Alguien cerca siente algo parecido» / plural «N personas cerca sienten algo parecido») y, si M ≥ 1 y N ≥ 2, `company.same_vibe` («; M exactamente igual»). Sin mood propio: `company.no_mood` + [Publicar mi mood]. Cero: `company.none`.
- **Interacción:** tocar marcador → hoja de detalle (pantalla 3, detent medio); tocar grupo (personas con el mismo `center`) → **hoja con la lista** del grupo (`nearby.cluster.sheet.title`; cada fila abre el detalle, pantalla 3), sin zoom más fino que una celda (D-042); el mapa **no se refresca solo** (D-021): [↻] actualiza, [◎] recentra.
- **Estados:** cargando (`nearby.loading`); vacío (`nearby.empty.*`); sin ubicación (`nearby.no_location.*`); precisión baja (`nearby.low_accuracy`); sin red (`nearby.offline_notice`).
- **Accesibilidad:** la lista (pantalla 2) es la alternativa al mapa; cada marcador se anuncia con nombre, vibra y tramo (`a11y.map.marker`).

## 2. Cerca · Lista
```
┌───────────────────────────────┐
│ ( Mapa | Lista )     [↻]      │
│ 12 personas cerca sienten algo│  company.summary
│ parecido; 4 exactamente igual │  company.same_vibe
│ ┌───────────────────────────┐ │
│ │▒▒ {i} Concentrado       ♪ │ │  tarjeta teñida; icono + nombre de vibra
│ │▒▒ «Estudiando para el…»   │ │  frase truncada
│ │▒▒ Ana · < 150 m · Abierto │ │  nombre · tramo · apertura
│ │▒▒ Mismo mood              │ │  compat.same / compat.similar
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
- **Orden (D-041):** primero por **compatibilidad** (`same`, `similar`, resto) y luego por **tramo** (`lt_150`, `150_300`, `300_500`); a igualdad, aleatorio estable. Se retiran el orden "Parecido" y el botón "Similares" (D-040).
- **Interacción:** tirar para actualizar; tocar tarjeta → hoja de detalle. Sin contador de conectados ni marcas de match.
- **Estados:** como en el mapa, con el vacío en el centro de la lista.

## 3. Detalle de mood (hoja inferior)
```
┌───────────────────────────────┐
│ ━━━                       [⋯] │  detents medio / grande · ⋯ Reportar, Bloquear
│ ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒ │  cabecera del color de la vibra
│ {i} Concentrado               │  vibra.* (icono + nombre)
│ «Estudiando para el examen»   │  frase completa (≤ 60)
│ Ana · < 150 m                 │  distancia (tramo) antes de apertura y música (orden de diseno-ux §3)
│ Abierto a conocer             │  openness.open (si procede)
│ ♪ Playlist · Spotify  [Abrir] │  carátula sin recortar; sin audio hasta sintonizar
│ ───────────────────────────── │
│ [        Sintonizar        ]  │  detail.tune (nivel 1)
│ Mismo mood                    │  compat.same / compat.similar
│ [  Me apetece conocerte    ]  │  interest.cta (nivel 2; solo si elegible)
└───────────────────────────────┘
```
- **Sintonizar:** pasa a "Mood conectado". Deshabilitado con motivo: fuera de radio (`detail.disabled.out_of_range`). Primera vez: `detail.first_tune.*` ("La persona sabrá que alguien sintoniza, no que eres tú"). Si ya sintonizo con otra persona: `detail.tune_switch.*`.
- **Me apetece conocerte:** el botón solo aparece si es elegible (F35 §4). **`target_not_open` y `not_compatible` no llegan nunca al cliente: en esos casos el botón no está** (D-042). Motivos visibles bajo el botón, según `interestIneligibleReason`: `self_not_open` → ver abajo; `self_ghost` → `ghost.open_requires_off`; `self_excluded` → `error.interest_not_allowed`; `out_of_range` → `detail.disabled.out_of_range`; `interest_limit` → `error.interest_limit`; `match_limit` → `error.match_limit`; `interest_exists` → "Interés enviado" (o `interest.cooldown` si no hay `myInterest`); `already_matched` → `interest.active_match` (o `interest.cooldown` si ya terminó). Lo que revelaría el estado ajeno (bloqueo, fantasma, veto, mood oculto) da `404` y no tiene texto. Si es elegible pero yo estoy en `company`: `interest.cta.enable_open.*` ofrece abrirme (con `safety.first_open.*` la primera vez). Primera vez que envío: `interest.first.*` (doble ciego). Tras enviar: el botón pasa a "Interés enviado" (`interest.sent.status`, **sin cuenta atrás ni "caduca en X h"**, D-041; el envío no devuelve `expiresAt`, D-042) con `interest.sent.hint` y [Retirar interés]; si el interés es mutuo, la coincidencia nace unos minutos después y llega a ambas personas (pantalla 7). El detalle **no muestra ningún contador** de quien sintoniza. Errores: `error.interest_not_allowed`, `error.already_interested`, `error.interest_limit`, `error.match_limit`. El reporte desde el ⋯ usa `targetType=user` (pantalla 11).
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
│  ♪ ░ Playlist · Spotify ▶/⏸   │  carátula sin tinte; logo ≥ 70 px mono; solo play/pausa
│  [🔇 Silenciar música]        │
│  [  Dejar de sintonizar    ]  │  connect.disconnect, siempre visible
└───────────────────────────────┘
```
- **Sin barra de pestañas mientras está abierta, pero minimizable:** queda una mini-barra `connect.minibar` sobre la barra de pestañas para volver (D-039). La mini-barra usa `surface` y `text` neutros (`diseno-ux.md` §1b) con icono, nombre de la vibra y una franja de su color; etiqueta VoiceOver `a11y.connect.minibar`.
- **Barra de estado y controles** (minimizar, Dejar de sintonizar, Silenciar): usan el `onColor` de la vibra (negro o blanco, F10 §4.1) para mantener el contraste ≥ 4.5:1 sobre el fondo teñido. Respuesta háptica ligera al sintonizar y terminar; el color transiciona en ≤ 400 ms y respeta "Reducir movimiento".
- **Sin contador** de quien sintoniza (D-041: solo lo ve el dueño en Mi mood). **Logo de Spotify** sobre el fondo teñido: monocromo **negro o blanco según el `onColor` de la vibra** (F10 §4.1), no verde; la carátula nunca se tiñe (diseno-ux §4b).
- **Mi mood no cambia** al sintonizar (F30 §5.3). No hay modos Invitado/Match, anonimato, lista de quien sintoniza ni expulsar.
- **Estados:** `reconnecting` (`connect.reconnecting`, último estado visible; falla a los 60 s con `connect.reconnect_failed.*` y [Reintentar] (`common.retry`); la sintonía se conserva 15 min); cambio de música (`connect.music_changed`, máx. uno cada 10 s); sin Spotify/Premium (`connect.music.*`: "Ves la música, no la oyes"); Spotify cerrado: al pulsar ▶ se abre un momento (`connect.music.no_device_body`, App Remote, D-035); `unavailable`, p. ej. cuenta Free (`connect.music.unavailable`); música en pausa al volver a primer plano (`connect.music.paused_on_return`); mood despublicado (`connect.owner_unpublished`); sintonía terminada (`connect.ended`, genérico): **también** tras «Cortar sintonías» del dueño, a las 2 h fuera del radio, bloqueo o sanción; el servidor solo emite `ended` u `owner_unpublished` (D-042), sin motivo (pantalla 12). Cierre WS 4001: banner de sesión desplazada (pantalla 19).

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
│ parecido; 4 exactamente igual │  company.same_vibe
│ 3 personas sintonizan contigo │  mymood.listeners (solo el dueño; sin lista)
│ [ Cortar sintonías ]          │  mymood.listeners.cut → pantalla 12 (oculto con 0)
│ ── Intereses enviados ─────── │  mymood.interests.title
│ Ana · Interés enviado         │  interest.sent.status (sin horas)  [Retirar]
│ ── Coincidencias ──────────── │  mymood.matches.title
│ Marta · quedan 40 h        ›  │  mymood.matches.item (pendiente) → pantalla 7
│ Leo · Acuerdo alcanzado    ›  │  mymood.matches.item.agreed (sin horas)
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Sin mood:** `mymood.empty.*` y [Crear mi mood]. Las secciones de intereses y coincidencias se ocultan si están vacías o muestran `mymood.interests.empty` / `mymood.matches.empty`. **En revisión** (`mymood.status.in_review`): no editable, sí despublicable. **Suspendido/baneado:** `account.suspended.*` / `account.banned.*` y `support@mood.app`.
- **Fantasma:** el interruptor vive aquí (no en Ajustes); la primera vez abre la explicación (pantalla 13). Activarlo fuerza `company` **sin `mood.updated`**: tras el ajuste el cliente refresca `GET /me/mood` para pintar la apertura real. El contador de sintonías se actualiza como máximo 1 vez por minuto (D-042); **Cortar sintonías** se oculta con 0.
- **Apertura:** con fantasma activo, `open` no está disponible (`ghost.open_requires_off`; el código `ghost_cannot_match` solo se **mapea** a ese texto, no es una clave). **Despublicar** o pasar a "Solo compañía" retira intereses pendientes (`openness.to_company.*`, `editor.unpublish.*`); despublicar termina además las coincidencias.
- **Intereses enviados:** solo vigentes y **sin tiempo restante**; nunca se muestra respuesta ni rechazo. Al caducar, la fila desaparece en silencio (sin `interest.expired`). **Coincidencias:** pendiente → tiempo restante; `agreed` → sin horas (se archiva a los 7 días; solo se explica en Cómo funciona).
- **Interacción:** tocar una coincidencia abre la pantalla 7; el push `push.match.created` (llega a ambas personas a la vez) abre la misma pantalla.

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
│ Elegid cómo conoceros · 40 h  │  match.status.pending_choice (tras guardar: match.status.waiting)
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
│ @marta.q · Instagram  [Copiar][Abrir Instagram]  match.reveal.open.instagram → https://instagram.com/{u}; WhatsApp → wa.me/{n}; Telegram → t.me/{u}; «otro» solo Copiar
│ ───────────────────────────── │
│ Los dos queréis conoceros     │  match.reveal.meet.title
│ Ahora estáis cerca            │  match.near / match.far (`proximity` instantánea, se calcula una vez al marcar «quedar» ambos; sin ella, match.proximity.hidden)
│ Elegid un lugar público…      │  match.meet.place_hint · safety.tip.*
```
- **Estados:** `pending_choice` (48 h, con tiempo restante); **elección enviada, a la espera** (`match.status.waiting`; la otra elección no se revela hasta que coincidan); modo ya revelado: `match.choice.locked` (el otro modo sigue editable); `agreed` con revelado de contacto y/o de "quedar" y **sin horas** (se archiva a los 7 días; la instantánea `proximity` se borra al archivar); **"Esta coincidencia ya no está disponible"** (`match.unavailable`) si la otra persona termina, hay bloqueo o caduca, sin motivo ni notificación; sin contactos guardados (`match.choice.none_saved.*` → Mis contactos); sin red con Reintentar.
- **Seguridad:** al elegir "Quedar": `safety.meet.title` y `safety.tip.*`, más `safety.disclaimer`. Antes de confirmar compartir contacto: `match.reveal.irreversible.*` (irreversible). **Esto no va bien:** hoja con Bloquear / Reportar / Bloquear y reportar (`match.not_ok.*`, `match.not_ok.revealed_note`; detalle en pantalla 11); bloquear termina la coincidencia.
- **Terminar:** confirmación `match.end.*`; la otra persona ve `match.unavailable`.
- **Llegada con la app abierta:** `match.created` en primer plano no genera push, sino el banner `match.banner.title` + `match.banner.action` (pantalla 19).
- **Límite de 3 coincidencias activas:** `match.many_active` y `error.match_limit` (F35 §5.10, D-040).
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
- **Alta/edición:** tipo (`contact.kind.*`) y campo (`contacts.field.*`); validación local (`contacts.error.instagram|whatsapp|telegram|other`; máximo uno por tipo, D-040): Instagram 1–30 `[A-Za-z0-9._]`, WhatsApp E.164, Telegram 5–32, otro (etiqueta ≤ 20 + valor ≤ 60, sin enlaces).
- **Borrar:** `contacts.delete.*` ("si ya lo compartiste, la otra persona lo conserva"). Éxito: `contacts.saved`.
- **Estados:** vacío (`contacts.empty.*`), límite de 4, sin red con Reintentar. Al borrar la cuenta se eliminan los contactos (`settings.delete.step1.body`).

---

## 9. Onboarding (escalera y permisos)
**A · Nombre y avatar** (tras fecha y términos; contrato: `birth_terms → profile → ladder`)
```
│ ¿Cómo te llamamos?            │  onboarding.profile.title
│  (  avatar / iniciales  )     │  tocar → hoja de avatar
│ [ Tu nombre            ]      │  onboarding.profile.name_placeholder · name_hint
│ Sin foto, verán tus iniciales.│  onboarding.profile.avatar_hint
│ ┌ Foto de perfil ───────────┐ │  avatar.sheet.title (hoja inferior)
│ │ [ Hacer foto ]            │ │  avatar.take (cámara: NSCameraUsageDescription)
│ │ [ Elegir foto ]           │ │  avatar.choose (PHPicker, sin permiso)
│ │ [ Cancelar ]              │ │  common.cancel
│ └───────────────────────────┘ │
```
   → tras Hacer/Elegir foto: pantalla de **recorte** (ver abajo)
**Recorte de avatar** (D-042)
```
┌───────────────────────────────┐
│ [Cancelar]  Ajusta tu foto    │  common.cancel · avatar.crop.title
│ ┌───────────────────────────┐ │
│ │      ╭───────────╮        │ │  imagen movible bajo una máscara cuadrada
│ │      │   foto    │        │ │  arrastrar para mover, pellizcar para zoom
│ │      ╰───────────╯        │ │
│ └───────────────────────────┘ │
│ Arrastra y haz zoom…          │  avatar.crop.hint
│ [        Usar foto         ]  │  avatar.crop.confirm → salida 512×512 (contrato §3)
└───────────────────────────────┘
```
- Mismo recorte desde Ajustes → Perfil → Cambiar foto. Foto rechazada: `error.validation_failed`. Sin red: `network.write_failed` + Reintentar.

**B · Escalera de niveles** (tras nombre y avatar; se reabre desde Ajustes → Cómo funciona, pantalla 10)
```
┌───────────────────────────────┐
│                      [Ahora no]│  common.not_now (la escalera es saltable)
│  ① Siente la compañía         │  onboarding.ladder.1.title
│  Publica tu mood y mira cuánta│  onboarding.ladder.1.body
│  gente cerca siente algo…     │
│  ② Sintoniza                  │  onboarding.ladder.2.title / .body
│  ③ Conoce a alguien, si quieres│ onboarding.ladder.3.title / .body
│                               │
│  ● ○ ○                        │  indicador de paso (`a11y.onboarding.step`: «Paso 1 de 3»)
│ [        Continuar         ]  │  common.continue
└───────────────────────────────┘
```
**C · Spotify (saltable), ubicación y notificaciones**
```
│ Conecta Spotify               │  onboarding.spotify.title / .body
│ [ Conectar Spotify ] [Saltar] │  onboarding.spotify.connect / .skip
│   ↓ antes de abrir Spotify:   │
│ Antes de conectar Spotify     │  spotify.connect.explain.title / .body
│ [ Continuar a Spotify ]       │  spotify.connect.explain.continue
│ ───────────────────────────── │
│ Tu ubicación, siempre aproximada│ onboarding.location.title / .body
│ Elige «Precisa»…              │  onboarding.location.precise_hint
│ [ Continuar ]                 │  lanza el diálogo del sistema (NSLocationWhenInUseUsageDescription)
│   si concede solo aproximada: │  precisión temporal del sistema
│   «Mood necesita tu ubicación │  NSLocationTemporaryUsageDescriptionDictionary
│   precisa…»                   │  (`plist.NSLocationTemporaryUsageDescriptionDictionary.NearbyPrecision`)
│ ───────────────────────────── │
│ Entérate cuando haya una      │  onboarding.notifications.title / .body
│ coincidencia                  │
│ [ Activar avisos ] [Ahora no] │  onboarding.notifications.allow / .skip
│ ───────────────────────────── │
│ Crea tu primer mood           │  onboarding.first_mood.title / .body · [Ahora no]
```
- **Orden (enum `onboardingStep` del contrato, D-042):** fecha y términos → **nombre y avatar → escalera** → Spotify → ubicación → notificaciones → primer mood (F01 RF-24). Cada paso es una pantalla; la barra de pestañas no aparece hasta el final.
- **Sin música ni notificaciones** la app funciona igual (`onboarding.spotify.no_premium`, `permission.notifications.denied`). Si se rechaza la precisión: `nearby.no_location.*` y `permission.location.denied.*`.
- **Cámara denegada:** `permission.camera.denied` (sigue disponible "Elegir foto").
- **Antes del onboarding:** bienvenida, registro, verificación, fecha de nacimiento y términos (pantallas 14–16).

## 10. Ajustes
```
┌───────────────────────────────┐
│ Ajustes                       │  settings.tab
│ ── Perfil ─────────────────── │  settings.profile
│ (avatar) Ana          [Cambiar foto]│  settings.profile.name · settings.profile.change_photo → avatar.sheet.* → recorte
│ Correo  ana@…                 │  settings.profile.email_label (solo lectura) · settings.profile.email_note
│ ── Cuentas conectadas ─────── │  settings.accounts
│ Spotify · No conectado        │  settings.spotify.status.*
│ [ Conectar Spotify ]          │  settings.spotify.connect → spotify.connect.explain.*
│ (conectado: [Desconectar Spotify])│ settings.spotify.disconnect
│ ── Mis contactos ───────────›─ │  settings.contacts → pantalla 8
│ ── Privacidad ─────────────── │  settings.privacy
│ Usuarios bloqueados        ›  │  settings.blocked
│ Ayudar a mejorar Mood   ( ● ) │  privacy.analytics.title / .body (analítica, diseno-ux §2)
│ ── Notificaciones ─────────── │  settings.notifications
│ Coincidencias           ( ● ) │  settings.notifications.matches / .desc (un solo ajuste)
│ ── Idioma · Apariencia ────── │  settings.language · settings.appearance
│ ── Cómo funciona ───────────› │  settings.how_it_works → escalera (pantalla 9B) + .archive
│ ── Legal · Soporte ────────── │  settings.legal · settings.support
│ Versión 1.0                   │  settings.version
│ [ Cerrar sesión ]             │  settings.sign_out
│ [ Borrar cuenta ]             │  settings.delete_account (doble confirmación)
├───────────────────────────────┤
│  Cerca    Mi mood    Ajustes  │
└───────────────────────────────┘
```
- **Correo en solo lectura** (D-042; el cambio sale de v1, D-041; se retiran `settings.profile.email` y `email_confirm`), **sin** radio configurable y **sin** fantasma (vive en Mi mood).
- **Cómo funciona:** muestra la escalera de 3 pasos (`onboarding.ladder.*`) y, debajo, `settings.how_it_works.archive` (coincidencia con acuerdo archivada a los 7 días).
- **Notificaciones:** si el sistema las tiene desactivadas, `permission.notifications.denied` con [Abrir Ajustes] (`common.open_settings`).
- **Legal:** las URLs de términos y privacidad llegan por `GET /config` (❓ valores reales pendientes).
- **Estados:** Spotify `needs_premium` / `error` / `reconnect` (`settings.spotify.status.*`); sin red con Reintentar (`common.retry`); desconectar Spotify pide confirmación (`settings.spotify.disconnect.*`).

## 11. Reportar y "Esto no va bien" (reportar primero, bloquear después)
**Desde el detalle (⋯ → Reportar)**
```
┌───────────────────────────────┐
│ Reportar                  [✕] │  report.title
│ ¿Qué ocurre con este mood?    │  report.prompt
│ ( ) Contenido sexual          │  report.reason.sexual_content
│ ( ) Acoso u odio              │  report.reason.harassment_hate
│ ( ) Violencia                 │  report.reason.violence
│ ( ) Spam                      │  report.reason.spam
│ ( ) Menor de edad             │  report.reason.underage (cola prioritaria)
│ ( ) Suplantación              │  report.reason.impersonation
│ ( ) Otro                      │  report.reason.other
│ [ Cuéntanos más (opcional) ]  │  report.text_placeholder · ≤ 280
│ [          Enviar          ]  │  report.submit
└───────────────────────────────┘
   → toast «Gracias. Revisaremos…» (report.sent) → ¿Bloquear también? (report.block_prompt.*)
```
**Desde la coincidencia (Esto no va bien)**
```
┌───────────────────────────────┐
│ Esto no va bien               │  match.not_ok.title / .body
│ [ Bloquear ]                  │  detail.block → block.confirm.*
│ [ Reportar ]                  │  detail.report → hoja de arriba (report.prompt.person)
│ [ Bloquear y reportar ]       │  match.not_ok.block_report
│ Si ya os habéis dado un contacto,│ match.not_ok.revealed_note
│ no podemos recuperarlo.       │
└───────────────────────────────┘
```
- **Orden (D-041, D-042):** "Bloquear y reportar" **reporta primero** (elige motivo y se envía) y **después bloquea**; si el reporte falla, no se bloquea y se ofrece `common.retry`; **si responde `409 already_reported`, se continúa con el bloqueo** (sin mostrar el error). Desde el detalle el reporte usa `targetType=user`; exige haber visto a la persona, sintonía o coincidencia y una cuenta de ≥ 24 h (❓ código de error pendiente en el contrato). En "Reportar" a secas, tras enviar aparece `report.block_prompt.*` ("¿Bloquear también?").
- Los motivos son los 7 valores del enum `ReportReason` (la clave `report.reason.*` = el valor). El reporte es **único** por persona y objetivo: repetirlo muestra `error.already_reported` (salvo dentro de "Bloquear y reportar").
- Bloquear termina sintonías, intereses y coincidencias sin avisar (`block.confirm.body`); la persona bloqueada ve `match.unavailable` o `connect.ended`.
- **Estados:** sin red con Reintentar (`network.write_failed`); texto > 280 (`error.validation.too_long`).

## 12. Cortar sintonías
**Dueño (Mi mood, pantalla 5)**
```
│ 3 personas sintonizan contigo │  mymood.listeners · nota: mymood.listeners.note
│ [ Cortar sintonías ]          │  mymood.listeners.cut (a11y.listeners.cut_hint); oculto con 0
        ↓
┌───────────────────────────────┐
│ ¿Cortar todas las sintonías?  │  mymood.listeners.cut.title
│ Terminarán todas las sintonías│  mymood.listeners.cut.body (incluye el veto y cómo evitar
│ que recibes ahora…            │  sintonías nuevas: fantasma; veto de 30 días a quienes sintonizaban)
│ [ Cortar sintonías ]          │  mymood.listeners.cut.confirm (destructivo)
│ [ Cancelar ]                  │  common.cancel
└───────────────────────────────┘
   → toast «Sintonías cortadas» (mymood.listeners.cut.done) · el contador vuelve a 0 (mymood.listeners.none)
```
**Oyente (Mood conectado)**
```
┌───────────────────────────────┐
│        La conexión terminó    │  connect.ended (genérico; `revoked`), anuncio a11y.announce.ended
│ [          Cerrar          ]  │  common.close → vuelve a Cerca
└───────────────────────────────┘
```
- `POST /me/mood/listeners/cut` termina **todas** las sintonías recibidas (`endReason=revoked`). El botón se oculta o se deshabilita con 0 sintonías. Sin red: `network.write_failed` + Reintentar.
- El oyente **no sabe** que fue un corte ni quién lo hizo: es el mismo aviso (`ended`) que bloqueo, baneo, borrado, pérdida de conexión o 2 h fuera del radio. No se avisa al resto de oyentes.
- **Veto oculto (D-042):** quienes sintonizaban **no pueden volver a sintonizar con ese dueño durante 30 días**: el intento da `404`, como si el mood no estuviera, sin texto propio; el dueño no sabe quiénes eran. Para que no entre nadie nuevo, el dueño usa el modo fantasma (solo el fantasma lo impide; `company` no).

## 13. Modo fantasma (interruptor y explicación)
```
┌───────────────────────────────┐
│ Modo fantasma           ( ○ ) │  mymood.ghost.title / .subtitle (Mi mood, arriba)
        ↓ primera vez que se activa
┌───────────────────────────────┐
│ Modo fantasma                 │  ghost.explainer.title
│ ✓ Sigues viendo a los demás.  │  ghost.explainer.sees
│ ✓ Nadie te ve en el mapa ni   │  ghost.explainer.hidden
│   en la lista.                │
│ ✓ Si sintonizas, su dueño     │  ghost.explainer.owner_counts
│   cuenta tu sintonía, no sabe │
│   quién eres.                 │
│ ✓ Tus sintonías actuales no   │  ghost.explainer.keeps
│   cambian; nadie nuevo podrá  │  ghost.explainer.no_new_tunes
│   sintonizar contigo.         │
│ ✓ No puedes estar abierto a   │  ghost.explainer.no_match
│   conocer; pasarás a Solo     │  ghost.explainer.forces_company
│   compañía.                   │
│ ✓ Tus coincidencias siguen,   │  ghost.explainer.matches
│   sin indicar cercanía.       │
│ [ Activar ]   [ Ahora no ]    │  ghost.explainer.activate / .cancel
└───────────────────────────────┘
```
- **Efecto inmediato:** la persona deja de ser visible al instante, también para quien ya la tenía en sesión (`404`); no se emite `mood.updated` por el cambio forzado de apertura, así que el cliente refresca `GET /me/mood`. Los intereses pendientes se retiran y `proximity` deja de devolverse (D-041 punto 8).
- Con fantasma activo: indicador `nearby.ghost_indicator` en Cerca y en Mi mood; el selector "Abierto a conocer" lo bloquea con `ghost.open_requires_off` (el código `ghost_cannot_match`, 409, solo se mapea a este texto).
- VoiceOver: `a11y.ghost.switch` con valor "Activado. Nadie te ve en el mapa." La explicación solo se muestra la primera vez; después el interruptor actúa directamente y el subtítulo `mymood.ghost.subtitle` recuerda las reglas.
- **Estados:** sin red con Reintentar (`network.write_failed`).

---

## 14. Bienvenida y registro (D-042)
```
┌───────────────────────────────┐
│          (logotipo ❓)         │
│ Siente el ambiente de quien   │  welcome.tagline
│ tienes cerca.                 │
│ [  Continuar con Apple     ]  │  auth.continue_apple (botón del sistema)
│ [  Continuar con Google    ]  │  auth.continue_google
│ [  Continuar con correo    ]  │  auth.continue_email
└───────────────────────────────┘
        ↓ correo
│ Correo        [ ana@…      ]  │  auth.email.label
│ Contraseña    [ ••••••••••  ]  │  auth.password.label · auth.password.hint
│ ( Iniciar sesión | Crear cuenta )│ auth.email.sign_in / auth.email.create
│ ¿Olvidaste tu contraseña?     │  auth.password.forgot (recuperación: ❓ sin maqueta)
        ↓ Crear cuenta → fecha y términos (pantalla 16) → respuesta neutra
┌───────────────────────────────┐
│ Revisa tu correo              │  auth.register.neutral.title
│ Si ese correo puede registrarse│ auth.register.neutral.body
│ recibirás un código…          │
│ [ Introducir código ]         │  → pantalla 15
│ [ Solicitar acceso ]          │  auth.register.neutral.request_access → beta.request.*
└───────────────────────────────┘
```
- **Respuesta neutra:** `register` responde siempre `202` y esta misma pantalla, **esté o no el correo en la allowlist** o exista ya una cuenta; nunca se confirma ni se niega nada. Con la cuenta ya existente por otro método (Apple/Google), el acceso social muestra `auth.link.*` (mapeo de `account_exists`, con `{provider}`).
- **Errores:** `auth.failed` (genérico), `auth.locked`, `auth.password.too_short|too_common`, `network.write_failed` + Reintentar. Beta cerrada en acceso social: `beta.closed.*`.

## 15. Verificación de correo (D-042)
```
┌───────────────────────────────┐
│ ‹                             │
│ Verifica tu correo            │  auth.verify.title
│ Te enviamos un código de 6    │  auth.verify.body ({email})
│ dígitos a ana@…               │
│ [ _ _ _ _ _ _ ]               │  auth.verify.code_label (teclado numérico)
│ [        Continuar         ]  │  common.continue
│ Reenviar código               │  auth.verify.resend · auth.verify.resend_wait (60 s)
└───────────────────────────────┘
```
- Código de 6 dígitos, caduca a los 15 min, 5 intentos: `auth.verify.invalid`. Al verificar se crea la cuenta y empieza el onboarding (`profile`, pantalla 9A). Sin red: `network.write_failed` + Reintentar.

## 16. Fecha de nacimiento y términos (D-042)
```
┌───────────────────────────────┐
│ ¿Cuándo naciste?              │  auth.birthdate.title
│ Mood es solo para mayores de 18│ auth.birthdate.body
│ [ día ▾ ][ mes ▾ ][ año ▾ ]   │  selector de fecha (no se guarda la fecha exacta)
│ ───────────────────────────── │
│ Términos y privacidad         │  auth.terms.title
│ [ ] Acepto los Términos de uso│  auth.terms.accept_terms → settings.legal.terms (URL de GET /config)
│ [ ] Acepto la Política de privacidad│ auth.terms.accept_privacy → settings.legal.privacy
│ [        Continuar         ]  │  auth.terms.continue (deshabilitado hasta marcar ambas)
└───────────────────────────────┘
```
- Con correo, se pide **antes del alta** (va en `register`, `pending_registrations`); con Apple/Google, tras la primera autenticación. Casillas **no premarcadas**. Si es menor: `auth.underage.*` (no se guarda nada). Versión desactualizada: `auth.terms.reaccept.*`. ❓ `termsUrl` y `privacyUrl` reales pendientes.

## 17. Selector de música del editor (D-042)
```
┌───────────────────────────────┐
│ [Cancelar]  Música            │  editor.field.music
│ ( Playlist | Ahora suena )    │  editor.music.type_playlist / type_now_playing
│ [ 🔍 Buscar playlist ]        │  editor.music.search
│ ┌───────────────────────────┐ │
│ │ ░ Mi playlist       ›     │ │  carátula sin recortar; solo tuyas o colaborativas
│ │ ░ Estudio           ›     │ │  editor.music.only_own (pie)
│ └───────────────────────────┘ │
│ Solo puedes elegir playlists… │  editor.music.only_own
└───────────────────────────────┘
        ↓ elegir → consentimiento
│ Compartir tu música           │  editor.music.consent.title
│ Cualquiera cerca de ti podrá…  │  editor.music.consent.playlist · .now_playing
│ [ Compartir ] [ Cancelar ]    │  editor.music.consent.accept · common.cancel
```
- **Sin Spotify:** `editor.music.connect_required` + [Conectar Spotify] (antes `spotify.connect.explain.*`). **Sin playlists:** `editor.music.no_playlists.*`. Reconectar: `editor.music.reconnect`; autorización rechazada: `editor.music.auth_denied`. Playlist ajena (de otra persona): solo la canción actual (`editor.music.now_playing_track_only`).
- **Ahora suena:** vista previa `editor.music.now_playing_preview` antes de compartir; se puede **pausar** y **reanudar** (`editor.music.pause_sharing` / `resume_sharing`); caduca a los **10 min** sin renovar (`detail.music.none_now`); `PUT /me/mood/music` no sube `version` ni da `409` (D-042).
- Atribución de Spotify (logo, carátula intacta): `diseno-ux.md` §4b.

## 18. Cuenta suspendida o desactivada (D-042)
```
┌───────────────────────────────┐
│            ⛔                  │
│ Cuenta suspendida             │  account.suspended.title   (baneada: account.banned.title)
│ Tu cuenta está suspendida y no│  account.suspended.body ({supportEmail}); baneada: account.banned.body
│ puedes entrar por ahora…      │
│ Disponible de nuevo el 12 dic │  account.suspended.until (solo temporal; `suspendedUntil`)
│ [ Escribir a soporte ]        │  settings.support.contact → support@mood.app
│ [ Cerrar sesión ]             │  settings.sign_out
└───────────────────────────────┘
```
- Pantalla completa, sin barra de pestañas; sin acceso a mapa ni mood. Al reponerse una suspensión, la cuenta vuelve con `openness=company` (D-042 punto 6). Misma maqueta para baneo, sin fecha y con texto de apelación (`account.banned.*`).

## 19. Banners globales (D-042)
```
┌───────────────────────────────┐
│ Mood está abierto en otro     │  session.displaced.title (cierre WS 4001; sin reconexión automática)
│ dispositivo      [ Usar aquí ]│  session.displaced.action → reabre el socket aquí
├───────────────────────────────┤
│ Tienes una coincidencia [ Ver ]│ match.banner.title · match.banner.action (app en primer plano; 6 s)
└───────────────────────────────┘
```
- Ambos van bajo la barra de estado, encima del contenido, con `surface` y `text` (`diseno-ux.md` §1b) y se anuncian a VoiceOver (`a11y.announce.match_created`). Sesión caducada (refresh fallido): pantalla de acceso con `session.expired`.
- Tocar `match.banner.action` abre la pantalla 7; sin red, el banner de sesión espera y reintenta al pulsar [Usar aquí] (`common.retry`).

---

## 20. Flujo resumido
`Bienvenida y registro (14) → Verificación (15) → Fecha y términos (16) → Onboarding (nombre/avatar con recorte, escalera, Spotify opcional, ubicación, notificaciones) → Cerca (compañía) → Detalle → Sintonizar → Mood conectado → Dejar de sintonizar → Cerca`. Y, con apertura activa: `Detalle → Me apetece conocerte → Interés enviado → (interés mutuo; 1–10 min después, a ambas personas) → Coincidencia → elegir Quedar / Compartir contacto → revelado → (7 días) archivada`. Desde Mi mood: `Cortar sintonías` (veto de 30 días a quienes sintonizaban) y fantasma. Desde Ajustes: Mis contactos, Conectar Spotify, Cómo funciona. Mis moods se retira (D-040).

## 21. Pendiente
- ❓ Maquetas aún sin dibujar: **recuperación de contraseña**, **"ahora suena"** (más allá del selector), **bloqueados**, **Cómo funciona** (solo descrita en 9B y 10) y **mini-barra** (descrita en pantalla 4).
- ❓ Nombre y logotipo definitivos; sistema de iconos (un SF Symbol por vibra, F10 §4.1) y tipografía.
- ❓ Maquetas de alta fidelidad y comprobación con VoiceOver y Dynamic Type grande (en especial la rejilla de vibras y el borde de los marcadores).

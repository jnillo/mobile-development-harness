# Diseño y experiencia de usuario (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 (D-042) · **Decisiones:** D-027, D-033; reescrito por **D-040** (escalera de niveles, 12 vibras, sintonizar, coincidencia); ajustado por **D-041** (doble ciego sin cuenta atrás, contador solo para el dueño, «Cortar sintonías», `agreed` archivado, cambio de correo fuera de v1); ajustado por **D-042** (veto oculto de 30 días tras «Cortar sintonías», motivos de no elegibilidad visibles, `proximity` instantánea, sesión desplazada/caducada, tokens neutros de color, recorte de avatar, hoja de grupo del mapa).
- Versión anterior (color libre, imágenes, vídeo, Invitado/Match, lista de conectados): commit `e6eed63`, ver `product/backlog-v2.md`.

## 1. Principio rector
**La vibra es la protagonista.** El mood es un **estado**, no contenido: se elige una de **12 vibras** (F10 §4.1) y cada una tiene un **color fijo y un icono propio**. La interfaz base es neutra y limpia; el color de la vibra tiñe la tarjeta, el marcador del mapa y, solo mientras se sintoniza, la pantalla "Mood conectado". Las vibras de bajo contraste con el fondo del mapa llevan **borde** en el marcador (regla y valores en F10 §4.1: `onColor`, `colorDark`, símbolo y borde). Modo claro y oscuro (F66).
- **El color nunca es la única señal:** cada vibra va siempre con su icono y su nombre (o etiqueta de accesibilidad). Aplica a mapa, lista, detalle, editor y coincidencias.
- **Contraste ≥ 4.5:1** del texto sobre el color de cada vibra; el color del texto (`onColor`, negro o blanco) y la variante oscura (`colorDark`) se definen por vibra en la tabla de F10 §4.1 (no se copian aquí); ya no hay selector libre de color ni aviso de contraste.
- **Sin recompensa vacía** (D-040): no hay likes, seguidores, listas de quien sintoniza ni contadores públicos. Solo dos números agregados: **compañía** (cuánta gente cerca siente algo parecido; singular con 1 persona, plural con "M exactamente igual") y **cuántas personas sintonizan, que solo ve el dueño** en Mi mood (D-041); nadie más ve ese número: ni quien sintoniza, ni el detalle, ni Cerca.
- **Cada persona decide su nivel** y puede bajar o cortar sin explicaciones ni avisos de rechazo.

## 1b. Tokens de color neutros (D-042)
Los colores de las **vibras** (color, `onColor`, `colorDark`, borde) viven solo en F10 §4.1 y no se copian aquí. La interfaz base usa estos tokens neutros; el **acento no se parece a ninguna vibra** y nunca se usa en marcadores. Contraste calculado según WCAG 2.1 (texto normal ≥ 4.5:1).

| Token | Claro | Oscuro | Uso y contraste |
|---|---|---|---|
| `bg` (fondo) | `#FFFFFF` | `#0B0B0F` | fondo de pantalla y hojas |
| `surface` | `#F2F2F7` | `#1C1C1E` | tarjetas neutras, mini-barra, banners |
| `text` | `#1C1C1E` | `#F2F2F7` | texto principal: 17.0:1 / 17.6:1 sobre `bg`; 15.3:1 sobre `surface` en ambos modos |
| `textSecondary` | `#5C5C66` | `#A1A1AA` | subtextos y notas: 6.6:1 / 7.7:1 sobre `bg`; 5.9:1 / 6.6:1 sobre `surface` |
| `accent` (acento) | `#4F46E5` | `#A5A0FF` | botones primarios, enlaces, selección: 6.3:1 / 8.5:1 sobre `bg`; 5.6:1 / 7.4:1 sobre `surface` |
| `onAccent` | `#FFFFFF` | `#0B0B0F` | texto sobre botón de acento: 6.3:1 / 8.5:1 |
| `error` | `#C62828` | `#FF7B7B` | errores y acciones destructivas: 5.6:1 / 7.8:1 sobre `bg`; 5.0:1 / 6.8:1 sobre `surface` |
| `onError` | `#FFFFFF` | `#0B0B0F` | texto sobre botón destructivo relleno: 5.6:1 / 7.8:1 |

El estado nunca depende solo del color: el error lleva icono y texto. Mientras se sintoniza, los controles de "Mood conectado" (**Dejar de sintonizar**, **Silenciar música**, minimizar) y la **barra de estado** usan el `onColor` de la vibra (negro o blanco; F10 §4.1), no estos tokens. La **mini-barra** va fuera de esa pantalla y usa `surface` con `text`, el icono y el nombre de la vibra y una franja del color de la vibra (el texto no depende del contraste de la vibra).

## 2. Escalera de niveles y navegación (D-033, D-040)
Cada nivel es opcional y tiene su superficie:

| Nivel | Qué hace el usuario | Dónde vive |
|---|---|---|
| **0 · Compañía** | Publica su mood y ve cuánta gente cerca siente algo parecido | Resumen **Compañía** arriba de Cerca (mapa y lista) y en Mi mood |
| **1 · Sintonizar** | Ve y oye el mood de otra persona | Detalle → **Sintonizar** → "Mood conectado" |
| **2 · Abierto a conocer** | Activa la apertura y dice **"Me apetece conocerte"** a alguien compatible (doble aceptación) | Selector de apertura en el editor; botón en el detalle; **Intereses enviados** en Mi mood |
| **3 · Conocerse** | Elige quedar y/o compartir contacto | **Coincidencias** en Mi mood → pantalla Coincidencia |

**Barra inferior con 3 pestañas (D-033, sin cambios):**
1. **Cerca** (mapa y lista conmutables con un control segmentado; se recuerda la última vista) — F20/F21. Encabezado con el resumen **Compañía** (`company.summary` + `company.same_vibe`: "Alguien cerca siente algo parecido" / "N personas cerca sienten algo parecido; M exactamente igual"; con estados vacío y sin mood propio). Abre el **detalle de mood** como **hoja inferior** con detents (medio y grande). El toque en un **grupo del mapa** (personas de la misma celda) abre una **hoja con la lista** de esas personas (`nearby.cluster.sheet.title`); cada fila abre su detalle (D-042). Botones: recentrar y actualizar; tirar para actualizar en la lista. Orden de la lista (D-041): **por compatibilidad** (`same`, `similar`, resto) y, dentro, **por tramo de distancia**; a igualdad, aleatorio estable (se retiran "Parecido" y "Similares").
2. **Mi mood** — centro de lo propio, de arriba abajo: interruptor **fantasma** (vive aquí, no en Ajustes; su explicación se abre desde el interruptor) y estado de publicación; **tarjeta de mi mood** (vibra, frase, música, apertura) con **Editar**, **Previsualizar** y **Despublicar**; **Compañía** y **contador "N personas sintonizan contigo"** (solo el dueño, sin lista; se actualiza como máximo 1 vez por minuto, D-042) con el botón **Cortar sintonías** (confirmación; **oculto con 0 sintonías**); sección **Intereses enviados** (sin tiempo restante); sección **Coincidencias** (pendiente de elección con tiempo restante; `agreed` sin horas).
3. **Ajustes** — perfil (nombre y foto; el **correo se muestra en solo lectura**, sin cambio en v1), cuentas conectadas (incluye **Conectar Spotify**), **Mis contactos**, privacidad (bloqueados, analítica), notificaciones (un solo ajuste, *Coincidencias*), idioma, apariencia, **Cómo funciona**, legal, soporte, cerrar sesión, borrar cuenta. El **fantasma no está en Ajustes**: vive en Mi mood. Se retira el radio configurable (radio fijo de 500 m).

> **Dónde viven intereses y coincidencias:** como **secciones de "Mi mood"**, no como pestaña nueva. Justificación: son lo propio y efímero (≤ 24 h y ≤ 48 h), no justifican una cuarta pestaña (D-033) y el mood y la apertura que los habilitan están en esa misma pantalla. El toque en el push "Alguien cerca también quiere conocerte" abre directamente la pantalla Coincidencia.

**Sintonizar abre "Mood conectado" a pantalla completa** (fuera de las pestañas): el mood en vivo (vibra, frase, música), **Dejar de sintonizar** (siempre visible) y **Silenciar música**. Se puede **minimizar** (`connect.minimize`): la sintonía sigue y aparece una **mini-barra** `connect.minibar` sobre la barra de pestañas que la reabre (D-039); es un botón con etiqueta VoiceOver `a11y.connect.minibar` y colores neutros (§1b). La app se tiñe con el color de la vibra **solo en esa pantalla**; al terminar vuelve a la vista normal y **mi mood no ha cambiado** (F30 §5.3). **Sin ningún contador** de quien sintoniza (D-041), sin lista, Invitado/Match ni expulsar. Si el dueño usa **Cortar sintonías**, o el oyente lleva 2 h fuera del radio del mood, la sintonía termina con el aviso genérico "La conexión terminó" (al oyente solo le llega `ended` u `owner_unpublished`: bloqueo, baneo, borrado, corte y fuera de radio se ven igual, D-042). **Tras un corte, esas personas no pueden volver a sintonizar con ese dueño durante 30 días** (`404`, como si el mood no estuviera): el oyente no ve texto propio y el dueño no sabe quiénes eran. El logo de Spotify de esta pantalla va en **negro o blanco monocromo según el `onColor` de la vibra** (F10 §4.1), nunca verde sobre fondo teñido.

**Sesión desplazada y caducada (D-042):** si el servidor cierra el WebSocket con **4001** (se abrió Mood en otro dispositivo), el cliente **no reconecta solo** y muestra un **banner** `session.displaced.title` con **Usar aquí** (`session.displaced.action`), que reabre el socket. Si el refresh falla, aviso `session.expired` y vuelta al acceso. Con `match.created` y la app en **primer plano** no hay push: aparece el **banner** `match.banner.title` + **Ver** (se oculta solo a los 6 s). Los avisos de "primera vez" (fantasma, abrirse a conocer, sintonizar, interés, revelado) se recuerdan **por cuenta** y se borran al borrar la cuenta.

**Otras superficies modales:** editor, Coincidencia (elección y revelado), Mis contactos (detalle), reportar y "Esto no va bien" (**reportar primero y bloquear después**), **Cortar sintonías** (confirmación), explicación del **modo fantasma**, avisos de seguridad, onboarding (nombre y avatar con **recorte**, escalera de niveles y permisos), **Cómo funciona**, solicitud de acceso a la beta.

## 2b. Máquinas de estados de la interfaz (D-033, D-040)
**Editor / publicación:** `empty → draft → publishing → published`; desde `published`: `editing → saving → published`. `publishing` bloquea el botón hasta que el servidor responde (frase: ≤ 5 s). Otros estados: `network_error` (**un borrador local por cuenta**, nunca se publica solo), `phrase_rejected` (el resto del mood puede publicarse), `hidden_by_reports` ("Tu mood está en revisión"; no editable, sí despublicable), `suspended`/`banned` (pantalla con correo de apelación). El botón se llama **Publicar** sin mood activo y **Guardar cambios** al editar uno publicado. Cambiar la **vibra** de un mood publicado no desconecta a nadie (F10 RF-06).
**Apertura:** `company ⇄ open`. Pasar a `open` muestra el aviso de seguridad la primera vez (`safety.first_open.*`); no es posible con fantasma activo (`ghost.open_requires_off`). **Activar el fantasma fuerza `company` sin emitir `mood.updated`**: tras el ajuste el cliente **refresca `GET /me/mood`** para mostrar la apertura real. Pasar a `company` retira los intereses pendientes y conserva las coincidencias (F10 RF-08); despublicar termina además las coincidencias activas (F35 RF-10).
**Sintonía:** `idle → connecting → connected → reconnecting → ended`. `reconnecting` muestra "Reconectando…" con el último estado; se conserva **15 min** sin socket (F30 RF-10); pasado ese plazo, "La conexión terminó". Máximo una sintonía; sintonizar con otra pide confirmar (`detail.tune_switch.*`).
**Interés (nivel 2):** `none → sent (pending) → matched | expired | withdrawn`. Desde el emisor solo se ve **"Interés enviado"** (`interest.sent.status`), **sin cuenta atrás ni "caduca en X h"** (D-041: así no se distingue caducar de ser rechazado; D-042: el envío **no devuelve `expiresAt`** al cliente y el detalle solo trae `myInterest.id`); si el interés es mutuo, la coincidencia **nace unos minutos después** (1–10 min) y llega **a ambas personas a la vez** (push y `match.created`); `expired` desaparece **en silencio** (sin `interest.expired`): **nunca** hay rechazo, "visto" ni respuesta (F35 §5.2).
**Coincidencia (nivel 3):** `pending_choice (48 h, con tiempo restante) → agreed | ended | expired`. `agreed` **no muestra horas**: pasa a `ended` a los 7 días y libera el cupo de 3 (solo se explica en Ajustes → Cómo funciona). `proximity` (`near`/`far`) es una **instantánea** (D-042): se calcula **una sola vez** cuando ambos han marcado "quedar", no se recalcula, no se devuelve si alguna parte está en fantasma y se borra al archivar (`match.proximity.hidden` cuando falta). Dentro: mi elección `meet` / `shareContact` es privada hasta que coincidan; el revelado es simultáneo. `ended` y `expired` se muestran como **"Esta coincidencia ya no está disponible"**, sin motivo.
**Elegibilidad del interés en el detalle (D-042):** si `canExpressInterest=false`, el detalle muestra, según `interestIneligibleReason`, solo motivos **propios o ya conocidos**: `self_not_open` → `interest.cta.enable_open.*`; `self_ghost` → `ghost.open_requires_off`; `self_excluded` → `error.interest_not_allowed`; `out_of_range` → `detail.disabled.out_of_range`; `interest_limit` → `error.interest_limit`; `match_limit` → `error.match_limit`; `interest_exists` → `interest.sent.status` si hay `myInterest`, si no `interest.cooldown`; `already_matched` → `interest.active_match` (o `interest.cooldown` si la coincidencia ya terminó). **`target_not_open` y `not_compatible` no llegan nunca como motivo: el botón simplemente no aparece**, y los motivos que revelarían el estado ajeno (bloqueo, fantasma, veto, mood oculto) devuelven `404` y no tienen texto. ❓ El contrato debería separar `already_matched` del cooldown; hasta entonces el cliente decide por su lista local de coincidencias.
**Reportar y bloquear (D-042):** el reporte desde el ⋯ de un detalle usa `targetType=user`. En **Bloquear y reportar** se reporta primero y se bloquea después; si el reporte responde `409 already_reported`, **se continúa con el bloqueo**. Un reporte exige haber visto a la persona en Cerca durante la sesión, sintonía o coincidencia, y una cuenta de ≥ 24 h (❓ código de error sin fijar en el contrato).
**Sin red:** banner global "Sin conexión". El borrador del editor se guarda en local; las acciones de escritura (dejar de sintonizar, interés, elegir, terminar, bloquear, reportar, fantasma, ajustes) muestran error con **Reintentar**, sin cola.

## 3. Pantallas clave
| Pantalla | Contenido |
|---|---|
| Bienvenida / registro | Apple, Google, correo; con correo, fecha de nacimiento (18+) y términos **antes** del alta, respuesta neutra y verificación por código (maquetas 14–16) |
| Cuenta suspendida / desactivada | Pantalla completa con fecha de fin si es temporal y correo de apelación (maqueta 18) |
| Onboarding | Orden del contrato (`onboardingStep`: `birth_terms → profile → ladder → spotify → location → notifications → first_mood`): nombre y avatar (Hacer foto / Elegir foto, con **pantalla de recorte** cuadrado: arrastrar y zoom, `avatar.crop.*`, salida 512×512), **escalera de niveles** (3 pasos, VoiceOver `a11y.onboarding.step`), Spotify (saltable, con explicación previa), ubicación (precisa; precisión temporal si hace falta), notificaciones, primer mood (saltable) |
| Cerca (mapa) | **Resumen de compañía**; marcadores del **color + icono de la vibra** (más iniciales/avatar; **con borde** si la vibra es de bajo contraste, F10 §4.1), agrupados por celda; indicador "Abierto a conocer" y de música; indicador de fantasma; botones de actualizar y recentrar |
| Cerca (lista) | Resumen de compañía; tarjetas teñidas con vibra (icono + nombre), frase truncada, apertura, compatibilidad, música y tramo; **ordenadas por compatibilidad y luego por tramo**; tirar para actualizar |
| Detalle de mood (hoja inferior) | Orden: cabecera de vibra (color + icono + nombre), frase completa, nombre y **distancia (tramo)**, apertura, música (sin audio hasta sintonizar), **Sintonizar**, y —si es elegible— **Me apetece conocerte** con su compatibilidad (**Mismo mood** / **Mood parecido**) o el motivo visible de la elegibilidad (§2b); ⋯ (Reportar, Bloquear) |
| Mood conectado | Pantalla completa teñida con la vibra; frase, música, **Dejar de sintonizar**, **Silenciar música**, minimizar; sin contador |
| Mi mood | Fantasma, estado, tarjeta de mi mood, compañía, contador de quien sintoniza (solo el dueño) y **Cortar sintonías**, **Intereses enviados**, **Coincidencias** |
| Cortar sintonías (hoja) | Confirmación del dueño (botón oculto con 0 sintonías): termina todas las sintonías recibidas, avisa de que esas personas no podrán volver a sintonizar durante 30 días y de que solo el modo fantasma impide sintonías nuevas |
| Modo fantasma (explicación) | Hoja al activar por primera vez: qué se ve y qué no, sin sintonías nuevas, pasa a "Solo compañía", coincidencias sin cercanía |
| Editor | **Rejilla de 12 vibras** (obligatoria), frase ≤ 60 (opcional), música (opcional), **apertura** (Solo compañía / Abierto a conocer), vista previa, publicar |
| Interés (hoja) | Aviso de doble ciego la primera vez ("Solo lo sabrá si también se interesa por ti") y confirmación; luego estado "Interés enviado" (sin cuenta atrás) |
| Coincidencia | Persona (nombre, avatar, vibra, frase); elegir **Quedar** y/o **Compartir contacto** (con selector de contacto); estado privado; revelado; **Terminar**; **Esto no va bien** |
| Mis contactos (Ajustes) | Hasta 4 contactos (Instagram, WhatsApp, Telegram, otro); avisos de WhatsApp y de no verificación |
| Avisos de seguridad | Primera apertura; elegir "Quedar" (consejos y lugar público); aviso de revelado irreversible; "Esto no va bien" |
| Reportar / Bloquear | Hoja de motivos (7, = enum `ReportReason`; `targetType=user`); desde detalle (⋯) y desde la coincidencia ("Esto no va bien"). **Reportar primero y, después, ofrecer bloquear** (en "Bloquear y reportar" se reporta y luego se bloquea) |
| Ajustes | Perfil (correo en solo lectura), cuentas conectadas (**Conectar Spotify**), **Mis contactos**, privacidad (bloqueados, analítica), notificaciones (**Coincidencias**), idioma, apariencia, **Cómo funciona**, legal, soporte, cerrar sesión, borrar cuenta (el fantasma vive en Mi mood) |

## 4. Componentes
Tarjeta de mood (vibra: color + icono + nombre), **rejilla de vibras** (12 celdas ≥ 44×44 con icono y nombre, agrupadas por familia), marcador de mapa (color + icono + iniciales/avatar), **resumen de compañía**, insignia de apertura, insignia de compatibilidad (Mismo mood / Mood parecido, con icono), contador "N personas sintonizan contigo" (solo en Mi mood) con botón **Cortar sintonías**, reproductor de música (estado de Spotify), hoja de acción (⋯), **mini-barra** de sintonía, fila de interés (nombre, "Interés enviado" y Retirar; sin tiempo restante ni `expiresAt`), fila de coincidencia (con tiempo restante si está pendiente; "Acuerdo alcanzado" si `agreed`), escalera de niveles (onboarding y Cómo funciona), hoja de avatar y **pantalla de recorte**, hoja de grupo del mapa, banner de sesión desplazada y banner de coincidencia, tarjeta de contacto revelado (copiar y abrir con URL https por tipo: `instagram.com/{u}`, `wa.me/{n}`, `t.me/{u}`; `other` solo copia), **selector de contacto**, banner de seguridad, banner de conexión, estado vacío, aviso de error con reintento.
**Retirados (D-040):** selector de color con muestra de contraste, contador de caracteres de título y texto largo, carrusel de imágenes, reproductor de vídeo, lista de conectados con acciones Expulsar.

## 4b. Atribución de Spotify (D-031)
En toda vista con música: logo de Spotify (≥ 70 px; verde solo sobre negro o blanco; **sobre un fondo teñido por la vibra, logo monocromo negro o blanco según el `onColor` de la vibra**, F10 §4.1), carátula **sin recortar, difuminar, animar ni superponer** (esquinas 4/8 px), título/artista/playlist con los metadatos de Spotify, solo controles de play/pausa y enlace "Abrir en Spotify" (o "Obtener Spotify" si no está instalada). El color de la vibra nunca se aplica sobre la carátula.

## 4c. Reproductor de YouTube — retirado (D-040)
El vídeo de YouTube (F14, F07) pasa a backlog (`backlog-v2.md`). Los requisitos de D-032 se conservan allí para v2.

## 5. Estados y mensajes
Siempre diseñar: vacío (nadie cerca; sin compañía), cargando, sin conexión, sin permiso de ubicación, sin Spotify/Premium ("Ves la música, no la oyes"), frase rechazada, mood en revisión, mood no disponible, sintonía terminada ("La conexión terminó", también tras Cortar sintonías, o "El mood ya no está disponible"), **interés enviado** (sin cuenta atrás), música no reproducible (`unavailable`, p. ej. cuenta Free) y "música en pausa al volver a la app", **coincidencia pendiente de elección**, **elección enviada, a la espera** (sin revelar la de la otra persona), **contacto revelado**, **"Los dos queréis conoceros"** (cercana / no cercana), **"Esta coincidencia ya no está disponible"**, sin contactos guardados, límite de intereses, beta cerrada. **Nunca** diseñar un estado de rechazo para quien envía un interés.

## 6. Interacción y movimiento
- Los cambios de vibra del dueño se reflejan en quien sintoniza con una transición suave de color (≤ 400 ms) y respetan "Reducir movimiento".
- Sintonizar y dejar de sintonizar dan respuesta háptica ligera; la **creación de una coincidencia** tiene una animación breve y respuesta háptica (se omite con "Reducir movimiento").
- La rejilla de vibras responde al toque con selección inmediata (el editor se tiñe con la vibra elegida) y permite publicar en < 10 s.
- Pull-to-refresh en la lista; el mapa no se actualiza solo (D-021).
- El revelado de contactos muestra ambos a la vez; no hay cuenta atrás ni presión (sin "escribe primero").

## 7. Accesibilidad
VoiceOver en todos los controles; Dynamic Type; contraste ≥ 4.5:1 sobre el color de cada vibra; **el color nunca es la única señal** (icono + nombre de vibra; estados con icono y texto; compatibilidad y apertura con texto); la **rejilla de vibras es operable sin ver** (cada celda anuncia vibra, familia y selección); la lista es la alternativa accesible al mapa; los anuncios de coincidencia, revelado y terminación se emiten a VoiceOver; acciones destructivas (terminar, bloquear) con confirmación; el contenido de los contactos revelados es seleccionable y copiable.

## 8. Idioma y tono
Español e inglés (F63). Tono cercano y breve; textos de privacidad claros y sin jerga. En el flujo de interés y coincidencia el tono es **neutro y sin juicio**: nada de "rechazado", "no te ha elegido" ni "visto". Los textos viven en `catalogo-textos.md` (claves nuevas en §15–§18; retiradas en §19).

## 9. Pendiente
- ❓ Nombre y logotipo de la app (también en `00-vision.md`).
- ❓ Sistema de iconos (un SF Symbol por vibra) y tipografía (propuesta: SF Pro y SF Symbols); animación de cada vibra (F10 §14).
- ❓ Maquetas de alta fidelidad; comprobar la rejilla de vibras con VoiceOver y Dynamic Type grande.
- ✅ Maquetas de baja fidelidad (D-038), rehechas para D-040: `transversal/maquetas.md` (22 secciones, 19 pantallas; D-041 añade onboarding, Ajustes, reportar, cortar sintonías y fantasma; D-042 añade bienvenida/registro, verificación, fecha y términos, selector de música, suspendido/baneado, recorte de avatar y banners).
- ✅ Aviso de "interés caducado": no existe (caduca en silencio, D-041).
- ✅ Orden de la lista: compatibilidad y luego tramo de distancia (D-041).
- ❓ Maquetas aún sin dibujar: recuperación de contraseña, "ahora suena" (editor), bloqueados, Cómo funciona y mini-barra (descritas en texto en §1b, §2 y §3).
- ❓ `termsUrl` y `privacyUrl` reales (llegan por `GET /config`; valor inicial `termsVersion="1"`).

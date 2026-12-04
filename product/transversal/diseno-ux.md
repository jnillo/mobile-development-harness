# Diseño y experiencia de usuario (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 · **Decisiones:** D-027, D-033; reescrito por **D-040** (escalera de niveles, 12 vibras, sintonizar, coincidencia).
- Versión anterior (color libre, imágenes, vídeo, Invitado/Match, lista de conectados): commit `e6eed63`, ver `product/backlog-v2.md`.

## 1. Principio rector
**La vibra es la protagonista.** El mood es un **estado**, no contenido: se elige una de **12 vibras** (F10 §4.1) y cada una tiene un **color fijo y un icono propio**. La interfaz base es neutra y limpia; el color de la vibra tiñe la tarjeta, el marcador del mapa y, solo mientras se sintoniza, la pantalla "Mood conectado". Modo claro y oscuro (F66).
- **El color nunca es la única señal:** cada vibra va siempre con su icono y su nombre (o etiqueta de accesibilidad). Aplica a mapa, lista, detalle, editor y coincidencias.
- **Contraste ≥ 4.5:1** del texto sobre el color de cada vibra; el color del texto (negro o blanco) se calcula por vibra y se verifica en la tabla de F10 §4.1; ya no hay selector libre de color ni aviso de contraste.
- **Sin recompensa vacía** (D-040): no hay likes, seguidores, listas de quien sintoniza ni contadores públicos. Solo dos números agregados: **compañía** (cuánta gente cerca siente algo parecido) y **cuántas personas sintonizan**.
- **Cada persona decide su nivel** y puede bajar o cortar sin explicaciones ni avisos de rechazo.

## 2. Escalera de niveles y navegación (D-033, D-040)
Cada nivel es opcional y tiene su superficie:

| Nivel | Qué hace el usuario | Dónde vive |
|---|---|---|
| **0 · Compañía** | Publica su mood y ve cuánta gente cerca siente algo parecido | Resumen **Compañía** arriba de Cerca (mapa y lista) y en Mi mood |
| **1 · Sintonizar** | Ve y oye el mood de otra persona | Detalle → **Sintonizar** → "Mood conectado" |
| **2 · Abierto a conocer** | Activa la apertura y dice **"Me apetece conocerte"** a alguien compatible (doble aceptación) | Selector de apertura en el editor; botón en el detalle; **Intereses enviados** en Mi mood |
| **3 · Conocerse** | Elige quedar y/o compartir contacto | **Coincidencias** en Mi mood → pantalla Coincidencia |

**Barra inferior con 3 pestañas (D-033, sin cambios):**
1. **Cerca** (mapa y lista conmutables con un control segmentado; se recuerda la última vista) — F20/F21. Encabezado con el resumen **Compañía** (`company.summary`, plural; con estados vacío y sin mood propio). Abre el **detalle de mood** como **hoja inferior** con detents (medio y grande). Botones: recentrar y actualizar; tirar para actualizar en la lista. Orden de la lista: por tramo de distancia y, dentro, aleatorio estable (se retiran "Parecido" y "Similares").
2. **Mi mood** — centro de lo propio, de arriba abajo: interruptor **fantasma** y estado de publicación; **tarjeta de mi mood** (vibra, frase, música, apertura) con **Editar**, **Previsualizar** y **Despublicar**; **Compañía** y **contador "N personas sintonizan contigo"** (sin lista); sección **Intereses enviados**; sección **Coincidencias** (con tiempo restante).
3. **Ajustes** — perfil, cuentas conectadas, **Mis contactos**, privacidad (bloqueados, analítica), notificaciones (incluye *Coincidencias y acuerdos*), idioma, apariencia, legal, soporte, cerrar sesión, borrar cuenta. Se retira el radio configurable (radio fijo de 500 m).

> **Dónde viven intereses y coincidencias:** como **secciones de "Mi mood"**, no como pestaña nueva. Justificación: son lo propio y efímero (≤ 24 h y ≤ 48 h), no justifican una cuarta pestaña (D-033) y el mood y la apertura que los habilitan están en esa misma pantalla. El toque en el push "Alguien cerca también quiere conocerte" abre directamente la pantalla Coincidencia.

**Sintonizar abre "Mood conectado" a pantalla completa** (fuera de las pestañas): el mood en vivo (vibra, frase, música), el contador "N personas sintonizan" (`listeners.count`), **Dejar de sintonizar** (siempre visible) y **Silenciar música**. Se puede **minimizar** (`connect.minimize`): la sintonía sigue y aparece una **mini-barra** `connect.minibar` sobre la barra de pestañas que la reabre (D-039). La app se tiñe con el color de la vibra **solo en esa pantalla**; al terminar vuelve a la vista normal y **mi mood no ha cambiado** (F30 §5.3). No hay lista de quien sintoniza, ni Invitado/Match, ni expulsar.

**Otras superficies modales:** editor, Coincidencia (elección y revelado), Mis contactos (detalle), reportar y "Esto no va bien", avisos de seguridad, onboarding, solicitud de acceso a la beta.

## 2b. Máquinas de estados de la interfaz (D-033, D-040)
**Editor / publicación:** `empty → draft → publishing → published`; desde `published`: `editing → saving → published`. `publishing` bloquea el botón hasta que el servidor responde (frase: ≤ 5 s). Otros estados: `network_error` (**un borrador local por cuenta**, nunca se publica solo), `phrase_rejected` (el resto del mood puede publicarse), `hidden_by_reports` ("Tu mood está en revisión"; no editable, sí despublicable), `suspended`/`banned` (pantalla con correo de apelación). El botón se llama **Publicar** sin mood activo y **Guardar cambios** al editar uno publicado. Cambiar la **vibra** de un mood publicado no desconecta a nadie (F10 RF-06).
**Apertura:** `company ⇄ open`. Pasar a `open` muestra el aviso de seguridad la primera vez (`safety.first_open.*`); no es posible con fantasma activo (`ghost.open_requires_off`). Pasar a `company` retira los intereses pendientes y conserva las coincidencias (F10 RF-08); despublicar termina además las coincidencias activas (F35 RF-10).
**Sintonía:** `idle → connecting → connected → reconnecting → ended`. `reconnecting` muestra "Reconectando…" con el último estado; se conserva **15 min** sin socket (F30 RF-10); pasado ese plazo, "La conexión terminó". Máximo una sintonía; sintonizar con otra pide confirmar (`detail.tune_switch.*`).
**Interés (nivel 2):** `none → sent (pending, ≤ 24 h) → matched | expired | withdrawn`. Desde el emisor solo se ve **"Interés enviado · caduca en X h"**; `expired` desaparece **en silencio**: **nunca** hay rechazo, "visto" ni respuesta (F35 §5.2).
**Coincidencia (nivel 3):** `pending_choice (48 h) → agreed | ended | expired`. Dentro: mi elección `meet` / `shareContact` es privada hasta que coincidan; el revelado es simultáneo. `ended` y `expired` se muestran como **"Esta coincidencia ya no está disponible"**, sin motivo.
**Sin red:** banner global "Sin conexión". El borrador del editor se guarda en local; las acciones de escritura (dejar de sintonizar, interés, elegir, terminar, bloquear, reportar, fantasma, ajustes) muestran error con **Reintentar**, sin cola.

## 3. Pantallas clave
| Pantalla | Contenido |
|---|---|
| Bienvenida / registro | Apple, Google, correo; edad (18+) y términos |
| Onboarding | Nombre y avatar, Spotify (saltable), ubicación, notificaciones, primer mood (saltable) |
| Cerca (mapa) | **Resumen de compañía**; marcadores del **color + icono de la vibra** (más iniciales/avatar), agrupados por celda; indicador "Abierto a conocer" y de música; indicador de fantasma; botones de actualizar y recentrar |
| Cerca (lista) | Resumen de compañía; tarjetas teñidas con vibra (icono + nombre), frase truncada, apertura, música y tramo; tirar para actualizar |
| Detalle de mood (hoja inferior) | Orden: cabecera de vibra (color + icono + nombre), frase completa, apertura, música (sin audio hasta sintonizar), distancia (tramo), **Sintonizar**, y —si es elegible— **Me apetece conocerte** con su compatibilidad (**Mismo mood** / **Mood parecido**); ⋯ (Reportar, Bloquear) |
| Mood conectado | Pantalla completa teñida con la vibra; frase, música, "N personas sintonizan", **Dejar de sintonizar**, **Silenciar música**, minimizar |
| Mi mood | Fantasma, estado, tarjeta de mi mood, compañía, contador de quien sintoniza, **Intereses enviados**, **Coincidencias** |
| Editor | **Rejilla de 12 vibras** (obligatoria), frase ≤ 60 (opcional), música (opcional), **apertura** (Solo compañía / Abierto a conocer), vista previa, publicar |
| Interés (hoja) | Aviso de doble ciego la primera vez ("Solo lo sabrá si también se interesa por ti") y confirmación; luego estado "Interés enviado" |
| Coincidencia | Persona (nombre, avatar, vibra, frase); elegir **Quedar** y/o **Compartir contacto** (con selector de contacto); estado privado; revelado; **Terminar**; **Esto no va bien** |
| Mis contactos (Ajustes) | Hasta 4 contactos (Instagram, WhatsApp, Telegram, otro); avisos de WhatsApp y de no verificación |
| Avisos de seguridad | Primera apertura; elegir "Quedar" (consejos y lugar público); aviso de revelado irreversible; "Esto no va bien" |
| Reportar / Bloquear | Hoja de motivos; desde detalle (⋯) y desde la coincidencia |
| Ajustes | Perfil, cuentas conectadas, fantasma, **Mis contactos**, bloqueados, notificaciones, idioma, legal, borrar cuenta |

## 4. Componentes
Tarjeta de mood (vibra: color + icono + nombre), **rejilla de vibras** (12 celdas ≥ 44×44 con icono y nombre, agrupadas por familia), marcador de mapa (color + icono + iniciales/avatar), **resumen de compañía**, insignia de apertura, insignia de compatibilidad (Mismo mood / Mood parecido, con icono), contador "N personas sintonizan", reproductor de música (estado de Spotify), hoja de acción (⋯), **mini-barra** de sintonía, fila de interés (con tiempo restante y Retirar), fila de coincidencia (con tiempo restante), tarjeta de contacto revelado (copiar y abrir), **selector de contacto**, banner de seguridad, banner de conexión, estado vacío, aviso de error con reintento.
**Retirados (D-040):** selector de color con muestra de contraste, contador de caracteres de título y texto largo, carrusel de imágenes, reproductor de vídeo, lista de conectados con acciones Expulsar.

## 4b. Atribución de Spotify (D-031)
En toda vista con música: logo de Spotify (≥ 70 px; verde solo sobre negro o blanco), carátula **sin recortar, difuminar, animar ni superponer** (esquinas 4/8 px), título/artista/playlist con los metadatos de Spotify, solo controles de play/pausa y enlace "Abrir en Spotify" (o "Obtener Spotify" si no está instalada). El color de la vibra nunca se aplica sobre la carátula.

## 4c. Reproductor de YouTube — retirado (D-040)
El vídeo de YouTube (F14, F07) pasa a backlog (`backlog-v2.md`). Los requisitos de D-032 se conservan allí para v2.

## 5. Estados y mensajes
Siempre diseñar: vacío (nadie cerca; sin compañía), cargando, sin conexión, sin permiso de ubicación, sin Spotify/Premium ("Ves la música, no la oyes"), frase rechazada, mood en revisión, mood no disponible, sintonía terminada ("La conexión terminó" o "El mood ya no está disponible"), **interés enviado**, **coincidencia pendiente de elección**, **elección enviada, a la espera** (sin revelar la de la otra persona), **contacto revelado**, **"Los dos queréis conoceros"** (cercana / no cercana), **"Esta coincidencia ya no está disponible"**, sin contactos guardados, límite de intereses, beta cerrada. **Nunca** diseñar un estado de rechazo para quien envía un interés.

## 6. Interacción y movimiento
- Los cambios de vibra del dueño se reflejan en quien sintoniza con una transición suave de color (≤ 400 ms) y respetan "Reducir movimiento".
- Sintonizar y dejar de sintonizar dan respuesta háptica ligera; la **creación de una coincidencia** tiene una animación breve y respuesta háptica (se omite con "Reducir movimiento").
- La rejilla de vibras responde al toque con selección inmediata (el editor se tiñe con la vibra elegida) y permite publicar en < 10 s.
- Pull-to-refresh en la lista; el mapa no se actualiza solo (D-021).
- El revelado de contactos muestra ambos a la vez; no hay cuenta atrás ni presión (sin "escribe primero").

## 7. Accesibilidad
VoiceOver en todos los controles; Dynamic Type; contraste ≥ 4.5:1 sobre el color de cada vibra; **el color nunca es la única señal** (icono + nombre de vibra; estados con icono y texto; compatibilidad y apertura con texto); la **rejilla de vibras es operable sin ver** (cada celda anuncia vibra, familia y selección); la lista es la alternativa accesible al mapa; los anuncios de coincidencia, revelado y terminación se emiten a VoiceOver; acciones destructivas (terminar, bloquear) con confirmación; el contenido de los contactos revelados es seleccionable y copiable.

## 8. Idioma y tono
Español e inglés (F63). Tono cercano y breve; textos de privacidad claros y sin jerga. En el flujo de interés y coincidencia el tono es **neutro y sin juicio**: nada de "rechazado", "no te ha elegido" ni "visto". Los textos viven en `catalogo-textos.md` (claves nuevas en §15–§18).

## 9. Pendiente
- ❓ Nombre y logotipo de la app (también en `00-vision.md`).
- ❓ Sistema de iconos (un SF Symbol por vibra) y tipografía (propuesta: SF Pro y SF Symbols); animación de cada vibra (F10 §14).
- ❓ Maquetas de alta fidelidad; comprobar la rejilla de vibras con VoiceOver y Dynamic Type grande.
- ✅ Maquetas de baja fidelidad (D-038), rehechas para D-040: `transversal/maquetas.md` (8 pantallas).
- ❓ Si se muestra algún aviso de "interés caducado" al emisor (F35 §5.2 dice que no hay rechazo; ver pregunta abierta en `catalogo-textos.md`).
- ❓ Orden de las tarjetas por compatibilidad en la lista (F35 define compatibilidad, no el orden); por ahora, tramo de distancia.

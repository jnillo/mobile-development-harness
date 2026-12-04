# F51 — Plataforma: notificaciones, analítica, idiomas, accesibilidad y modo oscuro

- **ID:** F51 (notificaciones de coincidencia), F61 (analítica y errores), F63 (idiomas), F64 (accesibilidad), F66 (modo oscuro)
- **Estado:** Borrador · actualizado por **D-040** · **Prioridad v1:** Should · **Última actualización:** 2026-12-04 (D-042: `type` `match_created|match_agreed`, tope 10/día, banner en primer plano, borde de marcador)

## 1. Objetivo
Completar la experiencia de plataforma de la v1: avisar de **coincidencias y acuerdos** (F35), medir el uso y los errores respetando la privacidad, y asegurar que la app es accesible, bilingüe y usable en claro y oscuro.

## 2. Decisiones por defecto (D-029; revisables)
- **F51 (D-040):** solo **dos** notificaciones push, ambas de F35 y **sin nombres**: "coincidencia creada" (a **ambas** personas a la vez) y "acuerdo alcanzado" (al primer revelado); configurables con **un único ajuste "Coincidencias"** (`notifyMatches`). **Se retiran** las notificaciones de "alguien se conectó/sintoniza a tu mood" y las agrupadas (el dueño solo ve el contador en la app, F30).
- **F61:** analítica **propia en el servidor** (sin SDK de terceros), sin ubicación ni contenido de moods.
- **F63:** **español e inglés**, según el idioma del sistema, con opción manual.
- **F64:** cumplimiento **WCAG 2.2 AA** en lo aplicable y soporte nativo de VoiceOver y Dynamic Type.
- **F66:** modo oscuro **sigue al sistema** con opción manual (claro/oscuro/sistema).

## 3. F51 · Notificaciones de coincidencia (F35 RF-11)
- **RF-01:** Si el usuario concedió notificaciones, recibe un push cuando **nace una coincidencia**: "Alguien cerca también quiere conocerte". La crea un trabajo con retraso de 1–10 min (F35 §5.2) y el push sale a **ambas** personas **a la vez**; si una tiene la app en primer plano se le muestra un **banner dentro de la app** (RF-07, F35 RF-15).
- **RF-02:** Recibe un segundo push cuando **ambos han elegido el mismo modo** (contacto o quedar) por primera vez, es decir, en **el primer revelado** (la coincidencia pasa a `agreed`): "Ya podéis conoceros". Llega a ambas personas; un segundo revelado en la misma coincidencia **no** genera otro push.
- **RF-02b (payload APNs, D-041):** Cada push lleva, además de `aps`, un `userInfo` con **`type`** (`match_created` | `match_agreed`, con guion bajo, igual que el contrato §3) y **`matchId`**, y nada más (ni nombre, vibra, contacto, ubicación o distancia). Estructura: `aps.alert = {title: <nombre de la app>, loc-key: "push.match.created" | "push.match.agreed"}` (sin `loc-args`; el texto se localiza en el dispositivo con el catálogo), `aps.category = "MATCH"` (categoría única; sin acciones en v1), `aps.sound = "default"`, `aps.interruption-level = "active"`.
- **RF-03:** **No hay más pushes**: ni "alguien sintoniza", ni intereses recibidos, ni rechazos, ni caducidades, ni agrupados (D-040). Los pushes **nunca incluyen nombre, vibra, mood, contacto, ubicación ni distancia**.
- **RF-04:** **Cadencia: manda el contrato (§3), no el catálogo.** **Silencio de 23:00 a 08:00** en la hora local del usuario (`User.timeZone`); los pushes retenidos por silencio se envían a las 08:00 si la coincidencia sigue vigente. **No hay retardo ni agrupación; el tope es de 10 pushes al día por usuario (manda el contrato, D-042)**: pasado el tope no se envían más ese día y la coincidencia sigue visible en la app. La antigua cadencia de conexiones (primer push a los 60 s, agrupar en 10 min, 1 cada 5 min) **no se aplica**.
- **RF-05:** Ajustes → Notificaciones tiene **un único ajuste "Coincidencias"** (`notifyMatches`) que cubre ambos pushes. Desactivarlo no impide ver la coincidencia en la app.
- **RF-06 (enlace profundo):** Tocar el push abre **`mood://match/{id}`** (pantalla de la coincidencia, F35 RF-06) usando `matchId` de `userInfo`. Casos: **sin sesión** (o sesión caducada) la app muestra la bienvenida/acceso, **conserva el destino** y, tras iniciar sesión, abre la coincidencia; **coincidencia terminada, caducada, archivada o inexistente** (`ended` o `404`), o de otra cuenta, muestra "Esta coincidencia ya no está disponible" sin más detalle; con la app en primer plano no hay push (RF-07). El mismo enlace funciona desde fuera de la app (esquema `mood://`).
- **RF-07 (decidido, D-042):** el **servidor envía siempre el push** (salvo ajuste desactivado, silencio o tope de 10/día) porque no sabe si la app está en primer plano; **con la app en primer plano el cliente lo suprime** (`willPresent` sin presentación del sistema) y muestra un **banner dentro de la app** cuando llega `match.created` por WebSocket, también dentro de "Mood conectado"; el banner y el push se deduplican por `matchId`. Usa APNs con token de dispositivo almacenado por sesión y eliminado al cerrar sesión (la app avisa antes, F01 RF-27) o borrar cuenta.

## 4. F61 · Analítica básica y errores
- **RF-08:** El cliente envía eventos mínimos a un endpoint propio: apertura de app, paso de onboarding, mood publicado, sintonía iniciada/terminada, interés enviado, coincidencia creada y acuerdo (solo contadores, sin identidades), latencia de propagación, errores.
- **RF-09:** Los eventos van asociados a un identificador de usuario pseudónimo; **nunca** incluyen celdas, coordenadas, frases, contactos ni música de los moods.
- **RF-10:** Informes de fallos y errores de red con trazas anonimizadas (sin datos personales).
- **RF-11:** La analítica se puede desactivar en Ajustes → Privacidad; se explica en la política.
- **RF-12:** Se calculan las métricas de éxito de la beta (visión sección 8) y las de cada PRD.
- **RF-13:** Los datos de analítica se conservan 90 días y se borran con la cuenta.

## 5. F63 · Idiomas
- **RF-14:** Todos los textos de la app están en **español** (predeterminado) e **inglés**, con catálogos de cadenas (String Catalog), sin texto en código.
- **RF-15:** Se usa el idioma del sistema si es es/en; si no, inglés. Cambio manual en Ajustes.
- **RF-16:** Fechas, números y plurales con formatos locales.
- **RF-17:** Los mensajes del servidor visibles al usuario (errores) llevan un código que la app traduce.
- **RF-18:** Las frases de los moods son de los usuarios y no se traducen; los nombres de las vibras sí (F10 §4.1).

## 6. F64 · Accesibilidad
- **RF-19:** VoiceOver: etiquetas, valores y orden lógico en todos los controles; el mapa tiene alternativa en lista (F21); el resumen de compañía se lee completo (F20).
- **RF-20:** Dynamic Type hasta los tamaños de accesibilidad sin truncar acciones clave; con AX1 o mayor la rejilla de vibras del editor pasa a lista vertical (F10 RF-02).
- **RF-21:** Contraste AA (4.5:1 texto normal); el texto sobre el color del mood se ajusta automáticamente.
- **RF-22:** Información nunca solo por color: **cada vibra se identifica por color + icono (`symbol`, F10 §4.1) + nombre** (marcador, tarjeta, detalle y editor); la compatibilidad ("Mismo mood" / "Mood parecido") y la apertura se expresan con texto e icono; VoiceOver anuncia vibra, familia y apertura.
- **RF-23:** "Reducir movimiento" y "Reducir transparencia" respetados; objetivos táctiles ≥ 44×44 pt.
- **RF-24:** Todas las pantallas se revisan con VoiceOver y Accessibility Inspector antes de la beta.

## 7. F66 · Modo oscuro
- **RF-25:** Colores definidos como tokens semánticos con variantes clara y oscura; sin colores fijos en vistas.
- **RF-26:** La app sigue el modo del sistema; ajuste manual claro/oscuro/sistema en Ajustes → Apariencia.
- **RF-27:** El color de la vibra se adapta (no se altera el valor guardado, que es la `vibe`) usando **`colorDark`** y **`onColorDark`** de **F10 §4.1** en modo oscuro (fondo `#1C1C1E`; color solo ≥ 3:1 y texto ≥ 4.5:1) y `onColor` en modo claro; **todos los marcadores del mapa llevan el borde** de F10 §4.1 (claro: anillo 2 pt `#3A3A3C`; oscuro: anillo 1,5 pt blanco, calculados contra las teselas) y las vibras con contraste < 3:1 sobre blanco llevan además el borde de tarjeta y chip en modo claro. Esta tabla es la única fuente de los valores (no se redefinen aquí).

## 8. Criterios de aceptación
- [ ] Dada una coincidencia creada, entonces ambas personas reciben a la vez (con la app en segundo plano) un push "Alguien cerca también quiere conocerte" sin nombre ni datos de ubicación y con `userInfo {type: "match_created", matchId}`.
- [ ] Dado un acuerdo alcanzado (mismo modo) por primera vez, entonces ambos reciben "Ya podéis conoceros" sin nombre ni contacto y con `type: "match_agreed"`; un segundo revelado no genera otro push.
- [ ] Dado un push tocado con sesión iniciada y la coincidencia vigente, entonces se abre `mood://match/{id}`; sin sesión, se pide acceso y después se abre; con la coincidencia terminada, se ve "Esta coincidencia ya no está disponible".
- [ ] Dado Ajustes → Notificaciones, entonces hay un solo ajuste "Coincidencias".
- [ ] Dado que alguien sintoniza con mi mood, entonces no recibo ningún push (solo el contador en la app).
- [ ] Dado un interés enviado o caducado, entonces la otra persona no recibe ningún push.
- [ ] Dada la app en primer plano, el push no se presenta y se muestra un banner dentro de la app (también dentro de "Mood conectado"), sin duplicados.
- [ ] Dado un usuario con 10 pushes enviados en el día, el siguiente no se envía y la coincidencia sigue visible en la app.
- [ ] Dada una coincidencia entre las 23:00 y las 08:00, entonces el push se envía a las 08:00 si sigue vigente (sin agrupación; tope de 10/día).
- [ ] Dado "Coincidencias" desactivado, entonces no llegan pushes y la coincidencia sigue visible en la app.
- [ ] Dada la analítica, entonces ningún evento contiene celdas, coordenadas, frases ni contactos.
- [ ] Dada la analítica desactivada, entonces no se envían eventos.
- [ ] Dado el sistema en inglés, entonces toda la interfaz aparece en inglés; en francés, en inglés (respaldo).
- [ ] Dado el cambio manual de idioma a español, entonces la app cambia sin reiniciarse.
- [ ] Dado VoiceOver activo, entonces puedo completar el flujo registrarme → publicar mood → sintonizar.
- [ ] Dada cualquier vibra, entonces se distingue sin ver el color (icono `symbol` y nombre) y el texto sobre ella cumple AA.
- [ ] Dado el texto del sistema al máximo, entonces las acciones clave siguen visibles.
- [ ] Dado cualquier marcador del mapa, lleva borde con contraste ≥ 3:1 contra las teselas clara y oscura (F10 §4.1).
- [ ] Dado el modo oscuro, entonces todas las pantallas son legibles (AA) y cada vibra usa `colorDark` (≥ 3:1 sobre `#1C1C1E`) con `onColorDark` (≥ 4.5:1).

## 9. Dependencias
F35 (coincidencia y acuerdo), F04 (permiso de notificaciones), F05 (ajustes), F60 (backend y APNs), F10 (vibras, contraste e iconos). **Abiertas:** ❓ horario silencioso por defecto; ❓ proveedor de informes de fallos (propio frente a servicio); ❓ localización de la política legal.

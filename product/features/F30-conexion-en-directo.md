# F30–F34 — Conexión en directo a un mood

- **IDs:** F30 conectarse · F31 desconectarse y restaurar · F32 reproducción de la playlist · F33 contador y lista de conectados · F34 actualización en tiempo real
- **Estado:** Borrador
- **Prioridad v1:** Must (todas)
- **Última actualización:** 2026-12-03

## 1. Objetivo
Permitir que un usuario **sintonice** con el mood de otra persona cercana: ve su título, colores, texto, imágenes y vídeo, escucha su playlist y recibe sus cambios en directo, hasta que decide desconectarse. Es la experiencia diferencial de la app.

## 2. Historias de usuario
- Como usuario, quiero conectarme al mood de alguien cercano para vivir su ambiente (música, colores, contenido).
- Como usuario conectado, quiero ver los cambios de su mood al instante sin recargar.
- Como usuario conectado, quiero desconectarme cuando quiera y que todo vuelva a ser como antes.
- Como dueño de un mood, quiero saber cuántas personas y quiénes están conectadas.

## 3. Alcance
**Incluye:** iniciar y terminar la conexión; sincronización en tiempo real de título, colores, texto, imágenes, vídeo y playlist; control de la música sincronizada; contador y lista de conectados; desconexión automática por causas externas.
**No incluye:** expulsar o bloquear conectados (F35, Should); chat o reacciones; conectarse a varias entidades (D-006); sincronización al segundo de la canción (D-008); notificación "alguien se conectó" (F51, Should); conexión a negocios (v2).

## 4. Decisiones que fundamentan este PRD
| Decisión | Efecto |
|---|---|
| D-001 | Conectarse = sincronizar en directo. |
| D-005 | Mi mood se conserva y se restaura al desconectarme (aplica al modo Match). |
| D-006 | Máximo **una** conexión a la vez. |
| D-007 | El dueño ve contador y lista; con modo fantasma me conecto de forma anónima. |
| D-008/D-009 | Música con Spotify, a ritmo propio; sin Spotify veo la música pero no la oigo. |
| D-016, D-017 (nuevas) | Ver sección 5. |

## 5. Reglas de la conexión (D-016)
1. **Proximidad:** solo se puede **iniciar** la conexión si el usuario está dentro del radio del mood. Una vez conectado, la conexión **permanece aunque se aleje**, hasta que se desconecte o el dueño despublique. No se requiere ubicación continua para mantenerla.
2. **Qué se sincroniza:** título, colores, texto, imágenes, vídeo de YouTube y playlist de Spotify del mood al que estoy conectado.
3. **Música:** al conectarme empieza a sonar la playlist del dueño en mi Spotify. Si el dueño la cambia, **mi reproducción cambia sola con un aviso**; puedo **silenciar la sincronización de música** sin desconectarme.
4. **Al desconectarme**, la reproducción de su playlist **se detiene**.
5. **Vídeo:** se reproduce de forma individual (no sincronizada entre usuarios).
6. **Dos modos de conexión (D-017):** al conectarme elijo:
   - **Invitado:** visito el mood del otro sin cambiar el mío. Veo y oigo su mood como una **vista local**; mi mood publicado no se modifica.
   - **Match:** **adopto** su mood, como en una *jam*: mi mood publicado es un **reflejo en vivo del suyo, por referencia y sin copiar archivos** (D-033), que pasa a reflejar el suyo (título, colores, texto, imágenes, vídeo, playlist) mientras dure el match y se mantiene sincronizado con sus cambios. Al desconectarme, **se restaura mi mood anterior** (D-005).
   - Se puede pasar de Invitado a Match (y al revés) sin desconectarse.
   - En v1 Match es solo **entre personas**; con negocios (v2) permitirá adoptar el ambiente de un local.

## 6. Requisitos funcionales
**F30 — Conectarse**
- **RF-01:** En el detalle de un mood (F22) hay un botón **Conectarme** que ofrece dos opciones: **Entrar como invitado** o **Hacer match**.
- **RF-02:** El botón solo está activo si el usuario está dentro del radio del mood y el mood sigue publicado.
- **RF-03:** Si ya hay una conexión activa, al conectarme a otra se pide confirmación y la anterior se cierra (una sola conexión, D-006).
- **RF-04:** No se puede conectar a uno mismo ni a un usuario que me haya bloqueado.
- **RF-05:** Al conectar, el servidor registra la conexión (con su modo) y el cliente empieza a recibir el estado del mood.
- **RF-22 (Match):** Al hacer match, se **guarda una copia de mi mood actual** y mi mood publicado pasa a ser un reflejo del mood del otro. Los demás usuarios ven mi mood con el contenido adoptado y la marca **"en match con [nombre]"** (RF-27).
- **RF-23 (Match):** Mientras estoy en match, mi mood se actualiza automáticamente cuando el otro cambia el suyo (F34).
- **RF-24 (Match):** Mientras estoy en match **no puedo editar** mi mood; si pulso editar, se ofrece salir del match para hacerlo.
- **RF-25 (Match):** Al desconectarme (o por desconexión automática), se **restaura mi mood anterior** tal y como estaba, incluidas imágenes y música; si no tenía mood publicado, quedo sin mood.
- **RF-27 (Match visible):** Mientras estoy en match, mi mood muestra en el mapa, la lista y el detalle la marca "en match con [nombre]". Si la persona de origen está en modo fantasma, la marca aparece sin nombre ("en match con alguien").
- **RF-28 (Sin cadenas):** No se puede **hacer match** con un mood que está en match; la opción aparece desactivada con explicación. Sí se puede entrar como **invitado**. Además, quien tiene matches entrantes no puede iniciar un match propio mientras los conserve (ver casos límite).
- **RF-26:** Se puede cambiar entre Invitado y Match sin cerrar la conexión; pasar a Match guarda mi mood (RF-22) y pasar a Invitado lo restaura.
- **RF-30 (Match y modo fantasma):** Un usuario con **modo fantasma activo** solo puede conectarse como **Invitado** (anónimo); para hacer **Match**, que muestra su nombre en la marca "en match con [nombre]", debe desactivar antes el modo fantasma (F40 RF-05, D-023). Si activa el modo fantasma estando en match, el match se mantiene (las conexiones existentes se conservan, D-007) y la identidad de las conexiones existentes **no cambia** (`anonymous` es inmutable en la conexión, D-033) y la marca de match sigue mostrando el nombre; no puede iniciar otro match mientras el modo fantasma esté activo.

**F31 — Desconectarse y restaurar**
- **RF-06:** Hay un botón **Desconectar** visible en todo momento mientras hay conexión (barra o banner persistente).
- **RF-07:** Al desconectar, se restaura mi vista normal (tema, contenido) y, si estaba en Match, mi mood anterior (RF-25), y se detiene la reproducción de su playlist.
- **RF-08:** Desconexión **automática** cuando: el dueño despublica su mood (aviso "El mood ya no está disponible"), el dueño borra su cuenta, el dueño me bloquea o me expulsa (F35) o el usuario cierra sesión o borra la cuenta. Salvo el caso de despublicación, el texto visible es siempre el genérico **"La conexión terminó"** (D-023).
- **RF-09:** Si la app se cierra o iOS la suspende, la **conexión se conserva 15 min sin socket** (D-033); al reabrirla dentro de ese plazo se restaura el estado conectado; pasado el plazo la conexión termina (`lost`) y se vuelve a la vista normal con el aviso "La conexión terminó".

**F32 — Reproducción de la playlist**
- **RF-10:** Si el usuario tiene Spotify conectado y puede reproducir, la playlist del dueño empieza a sonar al conectar.
- **RF-11:** Si el dueño cambia la playlist, la reproducción cambia a la nueva con un aviso visible.
- **RF-12:** El usuario puede **silenciar/activar la música sincronizada** sin salir de la conexión.
- **RF-13:** Si el usuario **no** tiene Spotify o no puede reproducir (sin Premium, sin dispositivo activo), ve título, carátula y artista de la playlist con un aviso y un acceso para conectar Spotify; el resto de la conexión funciona (D-009).
- **RF-14:** Si el dueño no tiene música en su mood, no se reproduce nada.
- **RF-15:** Si el usuario ya estaba escuchando algo, su reproducción es sustituida por la playlist del mood; al desconectar se detiene sin intentar restaurar lo anterior.

**F33 — Contador y lista de conectados**
- **RF-16:** El dueño ve en su pantalla de mood un **contador** de conectados en este momento y puede abrir la **lista**.
- **RF-29:** Cada conectado en la lista del dueño lleva una marca **Invitado** o **Match**, y se muestran por separado el contador total y el de matches.
- **RF-17:** La lista muestra nombre y avatar de cada conectado, salvo los que estén en **modo fantasma**, que cuentan en el contador pero aparecen como "Anónimo" (D-007).
- **RF-18:** Un usuario conectado ve **solo el contador** de conectados del mood al que está conectado, nunca la lista de nombres (decidido).

**F34 — Tiempo real**
- **RF-19:** Los cambios del dueño (título, colores, texto, imágenes, vídeo, playlist) llegan al conectado en **menos de 2 s** en condiciones normales de red.
- **RF-20:** Si se pierde la red, la app muestra el estado "Reconectando…", conserva el último estado conocido y reintenta con espera creciente; al recuperarse, sincroniza el estado actual.
- **RF-21:** Si la conexión no puede restablecerse en 60 s, se informa y se puede reintentar o desconectar.

## 7. Flujos y pantallas
**Flujo feliz:** Mapa/lista → detalle del mood (F22) → **Conectarme** → pantalla de **mood conectado** (tema teñido con sus colores, título, texto, carrusel de imágenes, vídeo, reproductor de música) → cambios en vivo → **Desconectar** → vista normal.

**Alternativos:**
- Fuera del radio → botón desactivado con explicación.
- Ya conectado a otro → confirmación de cambio.
- El dueño despublica → aviso "Este mood ya no está disponible" y vuelta a la vista normal.
- Sin Spotify / sin Premium → modo "ver pero no oír" (RF-13).
- Sin red → "Reconectando…".
- Spotify no disponible (app no instalada, sin dispositivo) → aviso con instrucciones.

**Pantallas:** (1) Detalle del mood con botón conectar (F22), (2) Mood conectado, (3) Banner persistente de conexión con Desconectar y silenciar música, (4) Lista de conectados del dueño, (5) Avisos y estados de error.

**Estados de la conexión:** desconectado, conectando, conectado, reconectando, finalizada (con motivo).

## 8. Reglas de negocio y casos límite
- Un usuario en **modo fantasma** puede conectarse; no aparece por nombre en la lista del dueño (RF-17).
- Si el dueño pasa a modo fantasma estando otros conectados, las conexiones existentes **se mantienen** y nadie nuevo puede iniciar conexión (decidido).
- **Cadenas de match:** no se permite hacer match con alguien que ya está en match (RF-28). Caso límite: si C hizo match con A y luego A entra en match con B, **C pasa a reflejar el mood de B a través de A**; para evitarlo, A **no puede iniciar un match mientras tenga matches entrantes**, y se le pide desconectar a sus matches o continuar como invitado. Así no hay cadenas de más de un nivel.
- Si hago match con alguien y esa persona deja el match o cambia su mood, mi mood sigue reflejando su mood actual.
- Si el dueño edita muchas veces seguidas, el cliente aplica solo el último estado (sin cola de animaciones).
- Cambios de playlist demasiado frecuentes: el cliente limita el cambio de reproducción a **uno cada 10 s** para no saturar a Spotify ni al usuario.
- Un usuario no puede tener dos dispositivos conectados simultáneamente; el segundo desplaza al primero.
- **No hay límite de conectados simultáneos** por mood (decidido). Hay que dimensionar el backend y el coste de tiempo real (sección 11).
- La conexión no da acceso a datos privados del dueño (ubicación, cuenta, historial).

## 9. Datos
Entidad `Connection` (a incorporar a `transversal/modelo-de-datos.md`):
- `id`, `viewerEntityId`, `ownerEntityId` (nombres según `transversal/modelo-de-datos.md`)
- `startedAt`, `endedAt`, `endReason` (`user | owner_unpublished | owner_deleted | blocked | expelled | lost | revoked | banned | replaced`, ver `transversal/contrato-tecnico.md` §7)
- `mode` (invitado | match)
- `previousMoodSnapshotId` (solo en match: copia de mi mood para restaurar)
- `anonymous` (bool, según modo fantasma)
- `musicSyncEnabled` (bool)
Índices: conexión activa por usuario (única); conectados activos por mood (para contador y lista).

## 10. Permisos, privacidad y seguridad
- Ubicación **solo al iniciar** la conexión (verificar radio), no de forma continua.
- El dueño nunca ve la ubicación de los conectados; solo nombre/avatar o "Anónimo".
- Conectarse revela mi identidad al dueño salvo en modo fantasma: el usuario debe ser informado antes de la primera conexión.
- Bloqueos entre usuarios impiden iniciar y mantener la conexión.
- Spotify: se piden los permisos mínimos de reproducción. Ver PRD F15 y R10.

## 11. Requisitos no funcionales
- Latencia de propagación < 2 s (P95) en buena red.
- Sin límite funcional de conectados por mood; objetivo de diseño inicial: ❓ cientos por mood con la latencia indicada. Fanout de tiempo real y coste a dimensionar con el backend (F60).
- Consumo de batería controlado: sin ubicación continua; conexión de tiempo real eficiente.
- La conexión de tiempo real se suspende de forma ordenada si la app va a segundo plano durante mucho tiempo; la música puede seguir según las reglas de Spotify ❓.
- Accesibilidad: cambios de tema respetan contraste; los avisos se anuncian con VoiceOver.

## 12. Criterios de aceptación
- [ ] Dado un mood a menos del radio, cuando pulso Conectarme y elijo "Entrar como invitado", entonces paso al estado conectado, veo su título y colores y mi mood publicado no cambia.
- [ ] Dado un mood a menos del radio, cuando elijo "Hacer match", entonces mi mood publicado pasa a reflejar el suyo.
- [ ] Dado que estoy en match, cuando el otro cambia su mood, entonces mi mood publicado se actualiza en menos de 2 s.
- [ ] Dado que estoy en match, cuando me desconecto, entonces se restaura mi mood anterior exactamente como estaba.
- [ ] Dado que estoy en match, cuando intento editar mi mood, entonces se me ofrece salir del match antes.
- [ ] Dado que estoy en match con X, entonces otros usuarios ven mi mood con la marca "en match con X".
- [ ] Dado que estoy en match con alguien en modo fantasma, entonces la marca no muestra el nombre.
- [ ] Dado que tengo el modo fantasma activo, cuando intento hacer match, entonces se me indica que debo desactivarlo y solo puedo conectarme como Invitado.
- [ ] Dado un mood que está en match, cuando otro usuario abre su detalle, entonces la opción de hacer match está desactivada y la de invitado disponible.
- [ ] Dado que tengo matches entrantes, cuando intento hacer match con otro mood, entonces se me pide que elija entre mantener mis matches o continuar como invitado.
- [ ] Dado que tenía un mood con 4 imágenes y música, cuando hago match y me desconecto, entonces recupero las 4 imágenes y la música.
- [ ] Dado un mood fuera del radio, entonces el botón Conectarme está desactivado y se explica el motivo.
- [ ] Dado que estoy conectado y me alejo del radio, entonces la conexión se mantiene.
- [ ] Dado que estoy conectado y el dueño cambia el color principal, entonces mi pantalla refleja el cambio en menos de 2 s sin recargar.
- [ ] Dado que estoy conectado y el dueño cambia su playlist, entonces mi reproducción cambia a la nueva y veo un aviso.
- [ ] Dado que estoy conectado, cuando silencio la música sincronizada, entonces la conexión sigue y la playlist deja de sonar.
- [ ] Dado que estoy conectado como invitado, cuando pulso Desconectar, entonces vuelvo a mi vista normal y la reproducción se detiene.
- [ ] Dado que estoy conectado, entonces veo el número de conectados pero no sus nombres.
- [ ] Dado que estoy conectado a un mood, cuando el dueño lo despublica, entonces recibo un aviso y vuelvo a la vista normal.
- [ ] Dado que estoy conectado a un mood, cuando intento conectarme a otro, entonces se pide confirmación y la primera conexión se cierra.
- [ ] Dado que no tengo Spotify conectado, cuando me conecto, entonces veo título, carátula y artista de la playlist, no se reproduce audio y el resto se sincroniza.
- [ ] Dado un usuario conectado en modo fantasma, entonces el contador del dueño lo incluye y la lista lo muestra como "Anónimo".
- [ ] Dado que pierdo la red mientras estoy conectado, entonces veo "Reconectando…" y, al recuperarla, mi vista refleja el estado actual del mood.
- [ ] Dado que cierro y reabro la app con una conexión vigente, entonces vuelvo al estado conectado.
- [ ] Dado un usuario que me ha bloqueado, entonces no puedo conectarme a su mood.

## 13. Dependencias
F01–F03 (cuenta, perfil, Spotify), F10 (mood), F15 (música), F14 (vídeo), F20–F22 (descubrimiento y detalle), F40–F42 (fantasma, difuminado, bloqueo), F60 (backend con tiempo real).

## 14. Métricas
- % de usuarios que se conectan al menos una vez en su primera semana.
- Duración mediana de una conexión.
- % de conexiones con música reproducida vs. "ver pero no oír".
- Latencia de propagación P50/P95.
- Tasa de desconexión por error o pérdida de red.

## 15. Preguntas resueltas y abiertas
**Resueltas:**
- ✅ Mi mood mientras estoy conectado: depende del modo, Invitado (no cambia) o Match (adopto el suyo) — D-017.
- ✅ Un usuario conectado ve solo el contador.
- ✅ Sin límite de conectados por mood.
- ✅ Si el dueño activa modo fantasma, las conexiones existentes se mantienen.

**Resueltas (D-018, D-023):**
- ✅ **Match visible** con nombre, salvo origen en modo fantasma (RF-27, D-018).
- ✅ **Sin cadenas de match** en v1 (RF-28, D-018).
- ✅ **El dueño distingue** invitados y matches en su lista (RF-29, D-018).
- ✅ **Fantasma y match:** el modo fantasma solo permite Invitado anónimo (RF-30, D-023).

**Abiertas:**
- ❓ **Spotify en iOS:** App Remote controla la app de Spotify instalada en el mismo dispositivo (hay que tener la app de Spotify), requiere dispositivo físico para probar y recomienda desconectar al pasar a segundo plano. Sin verificar: si exige Premium, cómo iniciar la reproducción de una playlist concreta y qué pasa con la pantalla bloqueada. Se cierra en el PRD de F15.
- ❓ **Segundo plano:** comportamiento de la reproducción al bloquear el teléfono o cambiar de app.
- ❓ **Escala:** al no haber límite de conectados, definir cuántos esperamos por mood y el coste del tiempo real.

# F35 — Abierto a conocer, coincidencia y encuentro (niveles 2 y 3)

- **IDs:** F35 interés y coincidencia · F36 elegir cómo conocerse · F37 contactos · F38 seguridad del encuentro
- **Estado:** Borrador · nuevo por **D-040** (no existe versión anterior; el antiguo F35 "expulsar conectados" se retira)
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04 (D-042)

> **Terminología.** "Match" ya no significa copiar el mood de otro (eso se retira). En adelante **coincidencia** (API: `match`) es el momento en que **dos personas se han interesado mutuamente**.

## 1. Objetivo
Dar un camino seguro, opcional y de **doble aceptación** para pasar de "sentir compañía" a "conocer a alguien compatible", **en persona o por contacto** (Instagram, WhatsApp...), sin construir un chat propio. La app presenta y se retira.

## 2. Historias de usuario
- Como usuario, hoy quiero conocer gente con mi mismo mood, y quiero decirlo sin exponerme a quien no me interesa.
- Como usuario, quiero mostrar interés en alguien sin que sepa que fui yo salvo que él también se interese.
- Como usuario con una coincidencia, quiero elegir si quedamos en persona, nos damos un contacto, o ambas cosas.
- Como usuario, quiero poder cortar en cualquier momento sin dar explicaciones y sin que me llegue un rechazo.

## 3. Alcance
**Incluye:** señal "abierto a conocer", compatibilidad por vibra, enviar y retirar interés, coincidencia con doble aceptación, elegir modo (quedar / compartir contacto), contactos del perfil, avisos de seguridad, bloquear y reportar desde la coincidencia.
**No incluye (backlog):** chat dentro de la app, conocer a distancia (ampliar radio a ciudad o mundo), compatibilidad por gusto musical, quedar en un lugar concreto sugerido por la app, grupos, verificación de identidad.

## 4. Elegibilidad y compatibilidad
Dos personas A y B pueden entrar en este flujo solo si **todas** se cumplen:
1. Ambas tienen **mood publicado** con `openness = open`, cuenta verificada, **18+**, sin sanción y **sin `hiddenByReports`** (mood oculto por reportes = sanción provisional, F40).
2. Ninguna está en **modo fantasma** (abrirse a conocer exige ser visible; F40 RF-05).
3. Ninguna ha bloqueado a la otra ni existe un reporte que lo impida.
4. Están **dentro del radio** (≤ 500 m: `gridDistance ≤ 4` entre sus celdas H3 res. 10) en el momento de enviar el interés **y de crear la coincidencia** (§5.2). Si falta presencia vigente de alguna de las dos partes al crear la coincidencia, **no se caduca**: el trabajo reintenta; solo caduca por radio cuando hay presencia de ambas y `gridDistance > 4`.
5. Son **compatibles** por vibra:
   - `same` (**"Mismo mood"**): misma `vibe`.
   - `similar` (**"Mood parecido"**): distinta `vibe`, misma `family`.
   - Cualquier otra combinación: no compatible, **no se puede enviar interés** (`422 not_compatible`, en v1; ver D-040).
6. Ninguna tiene una **exclusión por reincidencia** vigente (§7) ni **cooldown de pareja** entre ambas (§5.8) ni **coincidencia activa** entre ambas.
La afinidad musical **no interviene** en v1 (Spotify no permite leer las playlists ajenas, D-035, y su uso para emparejar queda pendiente de revisión legal).

## 5. Reglas del interés y la coincidencia
1. **Interés (`interest`):** A envía interés a B (solo si se cumple la sección 4). B **no recibe nada**: ni notificación, ni indicio. Caduca a las **24 h** o antes, **en silencio**, si: A lo retira, despublica, pasa a `company`, activa fantasma, bloquea o es bloqueada, o recibe una **sanción** (incluida la provisional `hiddenByReports`); o si **B cambia de estado** (pasa a `company`, activa fantasma, despublica o recibe una sanción): el interés entrante de A hacia B caduca en la siguiente revalidación del trabajo. Es decir: **pasar a `company` retira mis intereses enviados y hace caducar también los recibidos** (F10 RF-08). A solo ve que el interés desaparece de "Interés enviado"; nunca el motivo. **El cliente no recibe `expiresAt` del interés** (no hay cuenta atrás).
2. **Doble ciego estricto (D-041):** `POST /interests` responde **siempre `pending`**, también si B ya tenía un interés vigente hacia A: la respuesta nunca revela si hay reciprocidad. Cuando existen dos intereses vigentes cruzados, la **coincidencia la crea un trabajo** (cada ≤ 1 min) con un **retraso aleatorio de 1–10 min** desde que el segundo interés se envió; **ambas personas la reciben a la vez** (push y `match.created`). Al crearla, el trabajo **revalida toda la sección 4** (radio, compatibilidad, `open`, fantasma, bloqueo, sanción, `hiddenByReports`, exclusión, cooldown) **y el límite de 3 coincidencias activas**; si algo falla, los intereses **caducan en silencio** (salvo el límite de 3 y la falta de presencia: ver 5.10 y §4, donde el trabajo **espera y reintenta** en cada pasada mientras el interés siga vigente). Un interés sin respuesta **caduca en silencio**: no hay "rechazo", ni "visto", ni contador de interés.
3. **Límites:**
   - Hasta **10 intereses nuevos cada 24 h** por usuario (`429 interest_limit`). El límite **cuenta las filas creadas, incluidas las retiradas**, así que retirar y reenviar no lo esquiva.
   - No se puede reenviar a la misma persona hasta **7 días después de que el interés anterior caduque o se retire** (`409 already_interested` mientras haya un interés vigente **o una coincidencia activa** con esa persona). Los intereses caducados o retirados se retienen 8 días para aplicar esta regla.
   - **Cooldown de pareja:** tras terminar o caducar una coincidencia, la pareja no puede enviarse intereses durante **30 días** (§5.8).
4. **Coincidencia (`match`):** al nacer, **ambas personas** reciben a la vez una notificación **sin nombre ni detalles** ("Alguien cerca también quiere conocerte") y la ven en su pestaña. Pasa a `pending_choice` durante **48 h** (se muestra el **tiempo restante**, en horas **redondeadas hacia arriba**; con menos de 1 h, "menos de 1 h"). Desde ese momento A y B ven nombre, avatar, vibra y frase del otro.
5. **Elegir cómo conocerse.** Cada uno marca, en privado:
   - **Quedar en persona** (`meet = true`).
   - **Compartir contacto** (`shareContact = instagram | whatsapp | telegram | other`): el contacto que yo decido revelar (uno por tipo, F01 RF-33).
   - Ambas a la vez, una sola o ninguna. Cada modo se **bloquea cuando se revela** (el de contacto al revelarse los contactos, el de quedar al confirmarse que ambos queréis); el modo que aún no se reveló sigue editable mientras la coincidencia esté vigente. **Cerrar sesión no cambia nada** en una coincidencia ni en sus elecciones.
6. **Revelado (solo con acuerdo en el mismo modo):**
   - **Contacto:** cuando **ambos** han elegido compartir contacto, se revelan **a la vez** los dos contactos elegidos. Es el "acuerdo alcanzado": la coincidencia pasa a `agreed` y ambos reciben el segundo push.
   - **Quedar:** cuando **ambos** han marcado quedar, se muestra "Los dos queréis conoceros" con la **cercanía** (`proximity`: `near` si ambos tienen presencia con ≤ 30 min y están dentro del radio; `far` si no), consejos de seguridad y sugerencia de lugar público. **`proximity` es una instantánea (D-042)**: se calcula **una sola vez**, cuando ambos han marcado "quedar", y **no se recalcula** (así nadie puede localizar a la otra persona moviendo su propia celda); se devuelve como mucho 2 h desde el acuerdo y se borra al archivar. **Nunca se comparte ubicación, celda ni distancia exacta.** Si cualquiera de las dos está en modo fantasma, no se devuelve.
7. **Irreversible:** un contacto revelado no se puede "des-revelar" (el otro ya lo tiene). La app lo avisa antes de confirmar.
8. **Terminar y archivar:**
   - Cualquiera puede **terminar** la coincidencia en cualquier momento; el otro ve "Esta coincidencia ya no está disponible", sin motivo ni notificación. El motivo real (sanción, bloqueo, borrado) **nunca** se distingue. Si pasan 48 h sin acuerdo, `expired` y desaparece en silencio.
   - Una coincidencia en `agreed` **se archiva a los 7 días** (`ended`, sin notificación) y **libera el cupo** de las 3 activas. `ended` es legible por id 7 días; los contactos ya revelados siguen en poder de la otra persona.
   - **Cooldown de 30 días** de la pareja tras terminar o caducar una coincidencia, **y también tras una sanción, una exclusión o el borrado de cuenta de cualquiera de las dos**: no pueden enviarse nuevos intereses. El **par queda retenido 30 días** y durante ese tiempo **`block`, `report` y `end` por `matchId` se aceptan aunque la coincidencia esté `ended`, `expired` o archivada** (el servidor resuelve el `userId` de la otra parte; el reporte conserva `matchId` como contexto).
9. **Bloquear / reportar:** desde la coincidencia hay "Esto no va bien" → bloquear, reportar o ambos. Un bloqueo termina la coincidencia y desaparece para ambos; el contacto ya revelado no se puede recuperar (se informa). "Bloquear y reportar" **reporta primero y bloquea después** (el reporte necesita la coincidencia como contexto, y el bloqueo la terminaría).
10. **Una sola coincidencia por pareja** a la vez y **máximo 3 coincidencias activas** (`pending_choice` o `agreed`) por persona (D-040). Con 3 activas no se puede enviar interés (`403 match_limit`, "Termina alguna para abrir otra"). Si la otra persona tiene ya 3 cuando el trabajo va a crear la coincidencia (D-042 §2, corrige D-041), el interés **espera hueco mientras siga vigente**: queda `pending` sin que lo sepas, el trabajo lo reintenta en cada pasada y la coincidencia nace en cuanto se libere un hueco; si el interés vence antes, caduca en silencio.
11. **Sanciones:** **toda sanción** (advertencia no; suspensión, baneo o exclusión por reincidencia, §7) **termina en silencio** los intereses y las coincidencias de la persona sancionada; la otra parte ve solo "Esta coincidencia ya no está disponible". Lo mismo hace `hiddenByReports` (sanción provisional) mientras dure, y **no permite enviar interés** (§4). Una **suspensión repuesta** devuelve `openness = company`; la persona debe volver a activar `open`.

## 6. Contactos del perfil (F37)
- En Ajustes → "Mis contactos" el usuario guarda hasta 4, **uno por tipo** (incluido `other`, D-040): `instagram` (usuario, 1–30 `[A-Za-z0-9._]`), `whatsapp` (teléfono E.164), `telegram` (usuario, 5–32 `[A-Za-z0-9_]`), `other` (etiqueta ≤ 20 + valor ≤ 60, **con la misma regla que la frase del mood**: sin enlaces ni `dominio.tld`; pasa por moderación). Al abrir un contacto, la app construye una URL https por tipo (`instagram.com/{u}`, `wa.me/{n}`, `t.me/{u}`); `other` solo se copia.
- Aviso al guardar WhatsApp: "Compartirás tu número con quien elijas".
- Se guardan **cifrados a nivel de campo** en el servidor; solo se devuelven a su dueño (`GET /me/contacts`) y a la contraparte de una coincidencia cuando se revelan. **Al revelar, el contacto se copia cifrado en `MatchChoice`**; solo lo lee el cliente de la contraparte hasta archivar, y moderación si hay reporte; se borra a los 30 días con el par. Se borran también con el contacto o con la cuenta.
- La app **no verifica** que el contacto sea real ni que pertenezca a la persona; se dice en la interfaz.
- Para compartir contacto hay que tener al menos uno guardado; si no, se ofrece añadirlo en el momento.

## 7. Seguridad del encuentro (F38)
- Aviso la primera vez que se activa "Abierto a conocer" y al elegir "Quedar": lugar público, avisar a alguien, desconfiar de quien presiona.
- Botón "Esto no va bien" siempre visible en la coincidencia y tras revelar.
- Reportar siguiendo F40 (motivos y moderación); la coincidencia aporta contexto al reporte.
- **Reincidencia (D-040, D-041 §5, D-042 §6):** un **reporte aceptado** es una decisión de moderación `remove_content`, `suspend` o `ban` (`warn` aplica solo a ese reporte). **3 reportes aceptados de personas distintas en 30 días** (ventana sobre `ModerationDecision.createdAt`) **excluyen 30 días** a la persona de este flujo (`User.f35ExcludedUntil`) antes de cualquier suspensión: `403 interest_not_allowed`, `openness` forzado a `company`, y sus intereses y coincidencias terminan en silencio. Conserva la compañía y la sintonía. Un reporte sigue contando como "reportante distinto" aunque el reportante borre su cuenta.
- **Antes del lanzamiento público**: revisión legal (encuentros entre desconocidos, datos de contacto), política de Apple para este tipo de apps y calificación por edad en App Store Connect.

## 8. Requisitos funcionales
- **RF-01:** En el detalle de una persona abierta y compatible aparece **"Me apetece conocerte"**, con su compatibilidad ("Mismo mood" / "Mood parecido"). Si no es elegible, **el botón no aparece** y **nunca se indica que la otra persona no está abierta o es incompatible** (no se revela su estado; el cliente no recibe `target_not_open` ni `not_compatible` como motivo). Solo se explican motivos **propios** (F20 RF-12); si lo es pero yo no estoy en `open` se ofrece activarlo. Si ya envié un interés, el detalle muestra "Interés enviado" con la acción de retirarlo (`myInterest`).
- **RF-02:** Antes del primer envío se explica el doble ciego: "Solo lo sabrá si también se interesa por ti".
- **RF-03:** Tras enviar, la sección "Intereses enviados" de Mi mood muestra **"Interés enviado"** con opción de retirar, **sin contador de tiempo restante** (así no se revela cuándo vence ni se puede deducir nada). Nunca aparece rechazo.
- **RF-04:** Si hay interés mutuo, **ninguna de las dos personas lo sabe al enviar** (la respuesta es siempre `pending`): la coincidencia la crea el trabajo con retraso de 1–10 min y **ambas la reciben a la vez** (push y `match.created`); no hay "primero" y "segundo".
- **RF-05:** La pestaña "Mi mood" (sección Coincidencias) lista las coincidencias activas; las `pending_choice` muestran el **tiempo restante** (48 h).
- **RF-06:** La pantalla de coincidencia muestra a la otra persona, las opciones "Quedar" y "Compartir contacto" (con selector del contacto), el estado de cada una (sin revelar la elección del otro hasta que coincidan) y "Terminar" / "Esto no va bien".
- **RF-07:** El revelado de contacto y el de quedar siguen la sección 5.6; el contacto se muestra con acción de copiar y de abrir la app correspondiente.
- **RF-08:** Un usuario con sanción, en fantasma, sin mood o en `company` no puede enviar interés (`403 interest_not_allowed`, también con fantasma; `ghost_cannot_match` queda retirado). Pasar a `company` o activar fantasma **conserva** las coincidencias ya creadas hasta que terminen o caduquen (salvo la cercanía con fantasma, §5.6); una **sanción** las termina (§5.11).
- **RF-09:** Bloquear o ser bloqueado retira intereses vigentes y termina coincidencias entre ambos.
- **RF-10:** Despublicar el mood o borrar la cuenta termina coincidencias activas.
- **RF-11:** Las notificaciones de este flujo son solo dos: "coincidencia creada" (a **ambas** personas a la vez) y "ya podéis conoceros" (acuerdo alcanzado, a ambas); respetan los ajustes (F51) y no incluyen nombres.
- **RF-12:** **Cerrar sesión** retira mis intereses pendientes pero **no cambia** las coincidencias (`pending_choice` ni `agreed`) ni mis elecciones (F01 RF-27). Como borra el token APNs, la app **avisa antes** de que no recibirá avisos de coincidencias hasta volver a entrar.
- **RF-13:** Un interés hacia una persona que **no está abierta**, no es visible, está en fantasma, tiene su mood oculto, me ha vetado ("Cortar sintonías") o no existe responde **`404`** (igual que un bloqueo), para no revelar su apertura ni su estado.
- **RF-14 (orden de errores, D-042 §5):** `POST /interests` y `POST /connections` aplican el mismo orden: 401/422 → cuenta (términos, suspendido) → **404** → 403 `interest_not_allowed` → 403 `out_of_range` → 422 `not_compatible` → 409 `already_interested` → 403 `match_limit` → 429 `interest_limit`. Ambas exigen `nearby_seen` (haber visto a la persona en `/nearby` en la sesión).
- **RF-15:** `match.created` con la app en primer plano muestra un banner (F51).

## 9. API y tiempo real (resumen; el detalle va en contrato y OpenAPI)
| Operación | Ruta | Notas |
|---|---|---|
| Compañía (nivel 0) | dentro de `GET /v1/nearby` | `companionship {same, similar}`, `similar` excluye a `same` (F20) |
| Enviar interés | `POST /v1/interests` `{targetUserId}` | `201 {id, status: pending}` **siempre `pending`**, sin `expiresAt` (nunca `matched`, nunca `matchId`); exige `nearby_seen`; errores en el orden de RF-14: `404` (bloqueos, ocultos, fantasma, veto, mood oculto o **no abierto**), `403 interest_not_allowed`, `403 out_of_range`, `422 not_compatible`, `409 already_interested`, `403 match_limit`, `429 interest_limit` |
| Mis intereses | `GET /v1/me/interests` | solo enviados vigentes; sin tiempo restante visible |
| Retirar interés | `DELETE /v1/interests/{id}` | |
| Coincidencias | `GET /v1/me/matches` · `GET /v1/me/matches/{id}` | el contacto de la otra parte solo en estado revelado; `proximity` solo 2 h tras el acuerdo; `ended` legible 7 días |
| Elegir modo | `PUT /v1/me/matches/{id}/choice` `{meet: bool, shareContact: kind\|null}` | `If-Match` no necesario |
| Terminar | `POST /v1/me/matches/{id}/end` | |
| Bloquear / reportar | `POST /v1/me/matches/{id}/block` · `/report` | como en `/me/mood/connections/{id}/…` de D-039; se aceptan 30 días aunque la coincidencia esté terminada; `409 already_reported` en "Bloquear y reportar" continúa con el bloqueo |
| Mis contactos | `GET /v1/me/contacts` · `PUT /v1/me/contacts` | cifrados |
| WS | `match.created`, `match.updated`, `match.ended` | solo a los participantes; `match.created` llega a ambas a la vez |
| Trabajos | creación de coincidencias (cada ≤ 1 min, retraso 1–10 min), caducidad de intereses (24 h) y coincidencias (48 h), archivado de `agreed` (7 días), cada ≤ 5 min | |
Vocabulario de errores: `interest_not_allowed`, `out_of_range`, `not_compatible`, `already_interested`, `interest_limit`, `match_limit`, `already_reported`.

## 10. Datos
- `Interest`: `id`, `fromUserId`, `toUserId`, `createdAt`, `expiresAt`, `status` (`pending | withdrawn | expired | matched`; `active` queda unificado en `pending`, D-042); sin `expiresAt` hacia el cliente; caducados y retirados se retienen 8 días.
- `Match`: `id`, `userAId`, `userBId`, `createdAt`, `expiresAt`, `status` (`pending_choice | agreed | ended | expired`), `agreedAt?`, `endedBy?`; el par se retiene 30 días tras terminar o caducar (cooldown y reporte).
- `MatchChoice`: `matchId`, `userId`, `meet`, `shareContactKind?`, `updatedAt`, `meetRevealedAt?`, `contactRevealedAt?`, `revealedContactEncrypted?` (copia cifrada al revelar; se borra con el par a los 30 días).
- `Contact`: `userId`, `kind`, `valueEncrypted`, `label?`, `updatedAt` (uno por `kind`).
- `User.f35ExcludedUntil` (exclusión por reincidencia, F40).
- Reglas de unicidad: un interés activo por par dirigido; una coincidencia activa por par no ordenado.

## 11. Permisos, privacidad y seguridad
- Sin permisos nuevos de iOS. La app no lee contactos del teléfono.
- Principio: lo que el otro no ha aceptado, no se revela (identidad en coincidencia, contacto, cercanía, apertura).
- Los contactos son datos personales sensibles: cifrado, mínimo acceso, borrado con la cuenta; se declaran en la política de privacidad y en la etiqueta de privacidad de Apple.
- Limitación conocida: enviar muchos intereses permite sondear quién se interesó por mí; se mitiga con la respuesta siempre `pending`, el retraso aleatorio de 1–10 min, el `404` ante quien no está abierto, el límite de 10/24 h (cuenta retirados), el cooldown y la exigencia de compatibilidad, radio y `nearby_seen`; el cliente nunca recibe motivos que revelen el estado ajeno.

## 12. Requisitos no funcionales
La coincidencia es visible para ambas personas **entre 1 y 10 min después** del segundo interés (retraso deliberado, no un fallo) y en < 5 s desde su creación con red; los trabajos de caducidad no dejan estados caducados visibles más de 5 min; accesibilidad: VoiceOver describe estados y acciones; ninguna información depende solo del color.

## 13. Criterios de aceptación
- [ ] Dado que mi mood es `open` y veo a alguien abierto con la misma vibra, aparece "Me apetece conocerte" con "Mismo mood".
- [ ] Dado alguien abierto de otra vibra de la misma familia, aparece "Mood parecido"; de otra familia, no aparece el botón.
- [ ] Dado que envío un interés, la respuesta es siempre `pending` (también si la otra persona ya se había interesado) y ella no recibe nada.
- [ ] Dados dos intereses cruzados vigentes, la coincidencia nace entre 1 y 10 min después, y ambas personas la reciben a la vez (push y `match.created`).
- [ ] Dada una coincidencia a punto de crearse en la que una de las dos ya no cumple la sección 4 (radio, `open`, fantasma, bloqueo, sanción), entonces no se crea y los intereses caducan en silencio.
- [ ] Dado un interés sin respuesta, a las 24 h desaparece y ninguna de las dos personas ve un rechazo.
- [ ] Dado un interés enviado, la lista muestra "Interés enviado" sin tiempo restante y la respuesta no incluye `expiresAt`.
- [ ] Dada una persona no abierta o incompatible, el botón no aparece y ningún texto indica el motivo.
- [ ] Dado que la otra persona ya tiene 3 coincidencias, mi interés espera hueco mientras siga vigente y caduca en silencio si vence; si falta presencia de alguna parte, se reintenta y solo caduca por radio con presencia de ambas y `gridDistance > 4`.
- [ ] Dado que el receptor pasa a `company`, activa fantasma, despublica o es sancionado (o su mood queda oculto por reportes), entonces mi interés hacia él caduca en silencio; y si yo paso a `company`, mis intereses enviados se retiran y los recibidos caducan.
- [ ] Dado que he enviado 10 intereses en 24 h (incluidos los retirados), el siguiente responde `429 interest_limit`.
- [ ] Dado que retiré un interés o caducó, no puedo reenviarlo hasta pasados 7 días (`409 already_interested` mientras haya interés vigente o coincidencia activa).
- [ ] Dado un interés hacia alguien que no está abierto, la respuesta es `404`.
- [ ] Dada una coincidencia, solo veo el contacto del otro cuando ambos hemos elegido compartir contacto, y ambos se revelan a la vez.
- [ ] Dada una coincidencia, "Los dos queréis conoceros" aparece solo si ambos marcamos quedar, sin ubicación ni distancia exacta; la cercanía se calcula una sola vez al marcar ambos "quedar", no se recalcula, se devuelve como mucho 2 h y no se devuelve si alguna parte está en fantasma.
- [ ] Dada una coincidencia `agreed`, a los 7 días pasa a `ended` y libera el cupo de las 3 activas.
- [ ] Dado que termino o caduca una coincidencia, la otra persona ve "Esta coincidencia ya no está disponible" sin notificación, y la pareja no puede enviarse interés en 30 días; durante 30 días se puede reportar por esa coincidencia.
- [ ] Dada una coincidencia terminada o caducada hace menos de 30 días, `block`, `report` y `end` por `matchId` siguen aceptándose; tras una sanción, exclusión o borrado hay cooldown de pareja de 30 días.
- [ ] Dado un contacto `other` con enlace o `dominio.tld`, se rechaza.
- [ ] Dado que cierro sesión, la app me avisa de que no recibiré avisos de coincidencias.
- [ ] Dado que bloqueo desde una coincidencia, esta termina para ambos y el otro no puede volver a verme ni enviarme interés.
- [ ] Dado "Bloquear y reportar" desde una coincidencia, el reporte se crea primero (con `matchId`) y después se bloquea.
- [ ] Dada una coincidencia sin acuerdo a las 48 h, desaparece en silencio.
- [ ] Dado que cierro sesión con una coincidencia `agreed`, esta y mis elecciones no cambian; mis intereses pendientes se retiran.
- [ ] Dado que activo el modo fantasma, no puedo estar en `open`, mis intereses pendientes se retiran y mis coincidencias vigentes se conservan sin cercanía.
- [ ] Dada una sanción, mis intereses y coincidencias terminan en silencio.
- [ ] Dados 3 reportes aceptados de personas distintas en 30 días, la persona queda excluida 30 días (`403 interest_not_allowed`, `openness = company`).
- [ ] Dado que ya tengo 3 coincidencias activas, el siguiente interés responde `403 match_limit`.
- [ ] Dado que no tengo ningún contacto guardado, al elegir compartir contacto se me ofrece añadirlo.
- [ ] Dado que borro mi cuenta, mis contactos, intereses y coincidencias se eliminan.
- [ ] Dado un usuario menor de 18 años, no puede activar `open` ni acceder a F35 (por el filtro de edad de F01).

## 14. Dependencias
F01 (cuenta, edad, ajustes de contactos), F10 (vibra y apertura), F20 (descubrimiento y detalle), F40 (fantasma, bloqueo, reporte, moderación, reincidencia), F51 (notificaciones), F60 (backend, trabajos).

## 15. Métricas
% de usuarios que activan `open`; intereses enviados por usuario y día; tasa de coincidencia; % de coincidencias con acuerdo ("coincidencia completa" = `agreed`); reportes por coincidencia; tiempo desde `match.created` hasta la elección. No se registra ningún contenido de contactos.

## 16. Preguntas resueltas y abiertas
**Resueltas (D-040, D-041, D-042):** doble aceptación; sin chat propio; compatibilidad solo por vibra; edad 18+; contactos admitidos `instagram`, `whatsapp`, `telegram`, `other` (uno por tipo); interés sin respuesta caduca en silencio; **máximo 3 coincidencias activas** (límite decidido); doble ciego estricto con retraso 1–10 min; archivado de `agreed` a los 7 días; cercanía 2 h; cooldown de pareja 30 días; reincidencia 3 reportes aceptados (`remove_content`, `suspend` o `ban`) en 30 días con exclusión de 30 días; el límite de 3 de la otra parte espera hueco; `proximity` instantánea.
**Abiertas:** revisión legal y de la App Store (sección 7); modalidad a distancia (backlog); compatibilidad por música cuando Spotify lo permita (backlog).

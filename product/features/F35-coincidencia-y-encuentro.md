# F35 — Abierto a conocer, coincidencia y encuentro (niveles 2 y 3)

- **IDs:** F35 interés y coincidencia · F36 elegir cómo conocerse · F37 contactos · F38 seguridad del encuentro
- **Estado:** Borrador · nuevo por **D-040** (no existe versión anterior; el antiguo F35 "expulsar conectados" se retira)
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04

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
1. Ambas tienen **mood publicado** con `openness = open`, cuenta verificada, **18+** y sin sanción.
2. Ninguna está en **modo fantasma** (abrirse a conocer exige ser visible; F40 RF-05).
3. Ninguna ha bloqueado a la otra ni existe un reporte que lo impida.
4. Están **dentro del radio** (≤ 500 m, anillos de celdas ≤ 4) en el momento de enviar el interés.
5. Son **compatibles** por vibra:
   - `same` (**"Mismo mood"**): misma `vibe`.
   - `similar` (**"Mood parecido"**): distinta `vibe`, misma `family`.
   - Cualquier otra combinación: no compatible, **no se puede enviar interés** (en v1; ver D-040).
La afinidad musical **no interviene** en v1 (Spotify no permite leer las playlists ajenas, D-035, y su uso para emparejar queda pendiente de revisión legal).

## 5. Reglas del interés y la coincidencia
1. **Interés (`interest`):** A envía interés a B (solo si se cumple la sección 4). B **no recibe nada**: ni notificación, ni indicio. Caduca a las **24 h** o antes si A lo retira, despublica, pasa a `company`, activa fantasma o se bloquea.
2. **Doble ciego:** la respuesta al enviar es siempre `pending` salvo que B ya tuviera un interés vigente hacia A; entonces nace la **coincidencia** y la respuesta es `matched`. Un interés sin respuesta **caduca en silencio**: no hay "rechazo", ni "visto", ni contador de interés.
3. **Límites:** hasta **10 intereses nuevos cada 24 h** por usuario (`429 interest_limit`); no se puede reenviar a la misma persona hasta **7 días** después de que caduque (`409 already_interested` mientras esté vigente).
4. **Coincidencia (`match`):** al nacer, ambos reciben una notificación **sin nombre ni detalles** ("Alguien cerca también quiere conocerte") y la ven en su pestaña. Pasa a `pending_choice` durante **48 h**. Desde ese momento A y B ven nombre, avatar, vibra y frase del otro.
5. **Elegir cómo conocerse.** Cada uno marca, en privado:
   - **Quedar en persona** (`meet = true`).
   - **Compartir contacto** (`shareContact = instagram | whatsapp | telegram | other`): el contacto que yo decido revelar.
   - Ambas a la vez, una sola o ninguna. Cada modo se **bloquea cuando se revela** (el de contacto al revelarse los contactos, el de quedar al confirmarse que ambos queréis); el modo que aún no se reveló sigue editable mientras la coincidencia esté vigente.
6. **Revelado (solo con acuerdo en el mismo modo):**
   - **Contacto:** cuando **ambos** han elegido compartir contacto, se revelan **a la vez** los dos contactos elegidos.
   - **Quedar:** cuando **ambos** han marcado quedar, se muestra "Los dos queréis conoceros" con la **cercanía** actual (`near` si ambos tienen presencia con ≤ 30 min y están dentro del radio; `far` si no), consejos de seguridad y sugerencia de lugar público. **Nunca se comparte ubicación, celda ni distancia exacta.**
7. **Irreversible:** un contacto revelado no se puede "des-revelar" (el otro ya lo tiene). La app lo avisa antes de confirmar.
8. **Terminar:** cualquiera puede **terminar** la coincidencia en cualquier momento; el otro ve "Esta coincidencia ya no está disponible", sin motivo ni notificación. Si pasan 48 h sin acuerdo, `expired` y desaparece en silencio.
9. **Bloquear / reportar:** desde la coincidencia hay "Esto no va bien" → bloquear, reportar o ambos. Un bloqueo termina la coincidencia y desaparece para ambos; el contacto ya revelado no se puede recuperar (se informa).
10. **Una sola coincidencia por pareja** a la vez y **máximo 3 coincidencias activas** (`pending_choice` o `agreed`) por persona (D-040). Con 3 activas no se puede enviar interés (`403 match_limit`, "Termina alguna para abrir otra"). Si la otra persona tiene ya 3, el interés queda `pending` sin que lo sepas y la coincidencia nace, si el interés sigue vigente, en cuanto se libere un hueco (la comprueba el trabajo de caducidad, ≤ 5 min).

## 6. Contactos del perfil (F37)
- En Ajustes → "Mis contactos" el usuario guarda hasta 4: `instagram` (usuario, 1–30 `[A-Za-z0-9._]`), `whatsapp` (teléfono E.164), `telegram` (usuario, 5–32 `[A-Za-z0-9_]`), `other` (etiqueta ≤ 20 + valor ≤ 60, sin enlaces).
- Aviso al guardar WhatsApp: "Compartirás tu número con quien elijas".
- Se guardan **cifrados a nivel de campo** en el servidor; solo se devuelven a su dueño (`GET /me/contacts`) y a la contraparte de una coincidencia cuando se revelan. Se borran con el contacto o con la cuenta.
- La app **no verifica** que el contacto sea real ni que pertenezca a la persona; se dice en la interfaz.
- Para compartir contacto hay que tener al menos uno guardado; si no, se ofrece añadirlo en el momento.

## 7. Seguridad del encuentro (F38)
- Aviso la primera vez que se activa "Abierto a conocer" y al elegir "Quedar": lugar público, avisar a alguien, desconfiar de quien presiona.
- Botón "Esto no va bien" siempre visible en la coincidencia y tras revelar.
- Reportar siguiendo F40 (motivos y moderación); la coincidencia aporta contexto al reporte.
- Reincidencia: varios reportes aceptados contra una persona la excluyen de este flujo antes de cualquier suspensión (efectos en F40).
- **Antes del lanzamiento público**: revisión legal (encuentros entre desconocidos, datos de contacto), política de Apple para este tipo de apps y calificación por edad en App Store Connect.

## 8. Requisitos funcionales
- **RF-01:** En el detalle de una persona abierta y compatible aparece **"Me apetece conocerte"**, con su compatibilidad ("Mismo mood" / "Mood parecido"). Si no es elegible no aparece, y si lo es pero yo no estoy en `open` se ofrece activarlo.
- **RF-02:** Antes del primer envío se explica el doble ciego: "Solo lo sabrá si también se interesa por ti".
- **RF-03:** Tras enviar, la pestaña muestra "Interés enviado · caduca en X h" con opción de retirar. Nunca aparece rechazo.
- **RF-04:** Si hay interés mutuo se crea la coincidencia y se muestra de inmediato al segundo en enviar; al primero llega notificación sin detalles.
- **RF-05:** La pestaña "Mi mood" (o una sección propia) lista las coincidencias activas con tiempo restante.
- **RF-06:** La pantalla de coincidencia muestra a la otra persona, las opciones "Quedar" y "Compartir contacto" (con selector del contacto), el estado de cada una (sin revelar la elección del otro hasta que coincidan) y "Terminar" / "Esto no va bien".
- **RF-07:** El revelado de contacto y el de quedar siguen la sección 5.6; el contacto se muestra con acción de copiar y de abrir la app correspondiente.
- **RF-08:** Un usuario con sanción, en fantasma, sin mood o en `company` no puede enviar interés; las coincidencias existentes se conservan hasta que terminen o caduquen.
- **RF-09:** Bloquear o ser bloqueado retira intereses vigentes y termina coincidencias entre ambos.
- **RF-10:** Despublicar el mood o borrar la cuenta termina coincidencias activas.
- **RF-11:** Las notificaciones de este flujo son solo dos: "coincidencia creada" y "ya podéis conoceros" (acuerdo alcanzado); ambas respetan los ajustes (F51) y no incluyen nombres.

## 9. API y tiempo real (resumen; el detalle va en contrato y OpenAPI)
| Operación | Ruta | Notas |
|---|---|---|
| Compañía (nivel 0) | dentro de `GET /v1/nearby` | `companionship {same, similar}`, `similar` excluye a `same` (F20) |
| Enviar interés | `POST /v1/interests` `{targetUserId}` | `201 {status: pending\|matched, matchId?}`; `403 interest_not_allowed`, `403 match_limit`, `404` (bloqueos, para no revelarlos), `409 already_interested`, `429 interest_limit`, `422 not_compatible` |
| Mis intereses | `GET /v1/me/interests` | solo enviados vigentes |
| Retirar interés | `DELETE /v1/interests/{id}` | |
| Coincidencias | `GET /v1/me/matches` · `GET /v1/me/matches/{id}` | el contacto de la otra parte solo en estado revelado |
| Elegir modo | `PUT /v1/me/matches/{id}/choice` `{meet: bool, shareContact: kind\|null}` | `If-Match` no necesario |
| Terminar | `POST /v1/me/matches/{id}/end` | |
| Bloquear / reportar | `POST /v1/me/matches/{id}/block` · `/report` | como en `/me/mood/connections/{id}/…` de D-039 |
| Mis contactos | `GET /v1/me/contacts` · `PUT /v1/me/contacts` | cifrados |
| WS | `match.created`, `match.updated`, `match.ended` | solo a los participantes |
| Trabajos | caducidad de intereses (24 h) y coincidencias (48 h), cada ≤ 5 min | |
Vocabulario de errores nuevos: `interest_not_allowed`, `not_compatible`, `already_interested`, `interest_limit`, `match_limit`.

## 10. Datos
- `Interest`: `id`, `fromUserId`, `toUserId`, `createdAt`, `expiresAt`, `status` (`active | withdrawn | expired | matched`).
- `Match`: `id`, `userAId`, `userBId`, `createdAt`, `expiresAt`, `status` (`pending_choice | agreed | ended | expired`), `endedBy?`.
- `MatchChoice`: `matchId`, `userId`, `meet`, `shareContactKind?`, `updatedAt`, `meetRevealedAt?`, `contactRevealedAt?`.
- `Contact`: `userId`, `kind`, `valueEncrypted`, `label?`, `updatedAt`.
- Reglas de unicidad: un interés activo por par dirigido; una coincidencia activa por par no ordenado.

## 11. Permisos, privacidad y seguridad
- Sin permisos nuevos de iOS. La app no lee contactos del teléfono.
- Principio: lo que el otro no ha aceptado, no se revela (identidad en coincidencia, contacto, cercanía).
- Los contactos son datos personales sensibles: cifrado, mínimo acceso, borrado con la cuenta; se declaran en la política de privacidad y en la etiqueta de privacidad de Apple.
- Limitación conocida: enviar muchos intereses permite sondear quién se interesó por mí; se mitiga con el límite de 10/24 h y la exigencia de compatibilidad y radio.

## 12. Requisitos no funcionales
Creación de coincidencia visible para ambos en < 5 s con red; los trabajos de caducidad no dejan estados caducados visibles más de 5 min; accesibilidad: VoiceOver describe estados y acciones; ninguna información depende solo del color.

## 13. Criterios de aceptación
- [ ] Dado que mi mood es `open` y veo a alguien abierto con la misma vibra, aparece "Me apetece conocerte" con "Mismo mood".
- [ ] Dado alguien abierto de otra vibra de la misma familia, aparece "Mood parecido"; de otra familia, no aparece el botón.
- [ ] Dado que envío un interés y la otra persona no se ha interesado, mi respuesta es `pending` y ella no recibe nada.
- [ ] Dado que la otra persona ya tenía un interés hacia mí, mi envío crea la coincidencia y ambos la vemos.
- [ ] Dado un interés sin respuesta, a las 24 h desaparece y ninguna de las dos personas ve un rechazo.
- [ ] Dado que he enviado 10 intereses en 24 h, el siguiente responde `429 interest_limit`.
- [ ] Dada una coincidencia, solo veo el contacto del otro cuando ambos hemos elegido compartir contacto, y ambos se revelan a la vez.
- [ ] Dada una coincidencia, "Los dos queréis conoceros" aparece solo si ambos marcamos quedar, sin ubicación ni distancia exacta.
- [ ] Dado que termino una coincidencia, la otra persona ve "Esta coincidencia ya no está disponible" y no recibe notificación.
- [ ] Dado que bloqueo desde una coincidencia, esta termina para ambos y el otro no puede volver a verme ni enviarme interés.
- [ ] Dada una coincidencia sin acuerdo a las 48 h, desaparece en silencio.
- [ ] Dado que activo el modo fantasma, no puedo estar en `open` y mis intereses pendientes se retiran.
- [ ] Dado que no tengo ningún contacto guardado, al elegir compartir contacto se me ofrece añadirlo.
- [ ] Dado que borro mi cuenta, mis contactos, intereses y coincidencias se eliminan.
- [ ] Dado un usuario menor de 18 años, no puede activar `open` ni acceder a F35 (por el filtro de edad de F01).

## 14. Dependencias
F01 (cuenta, edad, ajustes de contactos), F10 (vibra y apertura), F20 (descubrimiento y detalle), F40 (fantasma, bloqueo, reporte, moderación), F51 (notificaciones), F60 (backend, trabajos).

## 15. Métricas
% de usuarios que activan `open`; intereses enviados por usuario y día; tasa de coincidencia; % de coincidencias con acuerdo; reportes por coincidencia; tiempo desde `match.created` hasta la elección. No se registra ningún contenido de contactos.

## 16. Preguntas resueltas y abiertas
**Resueltas (D-040):** doble aceptación; sin chat propio; compatibilidad solo por vibra; edad 18+; contactos admitidos `instagram`, `whatsapp`, `telegram`, `other`; interés sin respuesta caduca en silencio.
**Abiertas:** revisión legal y de la App Store (sección 7); si limitar coincidencias simultáneas; modalidad a distancia (backlog); compatibilidad por música cuando Spotify lo permita.

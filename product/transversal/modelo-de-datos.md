# Modelo de datos (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 · actualizado por **D-040** (mood como estado, sintonizar, interés/coincidencia/contactos) y **D-041** (doble ciego estricto, archivo de `agreed`, reincidencia, moderación, retenciones, registro pendiente). Lo marcado **Superado** o **Retirado** se conserva solo como referencia histórica (commit `e6eed63`; `backlog-v2.md`).
- Consolida las entidades de los PRD. Tipos orientativos (PostgreSQL). Todo `id` es UUID; marcas de tiempo en UTC. **Precedencia:** `02-decisiones.md` > `contrato-tecnico.md`/`openapi.yaml` > PRD > este documento. Los enums van **igual que en el OpenAPI** (inglés `snake_case`).

## 1. Entidades

### User
`id`, `email?`, `emailVerified`, `passwordHash?`, `authProviders[]` (`apple|google|password`), `appleSub?`, `googleSub?`, `isAdult`, `birthYear`, `termsAcceptedVersion`, `termsAcceptedAt`, `status` (`active|suspended|banned`), **`suspendedUntil?`** (solo con `suspended`), **`f35ExcludedUntil?`** (reincidencia F35, D-041), `role` (`user|moderator|admin`, por defecto `user`; no va en el JWT), `ghostMode`, `notifyMatches`, `locale` (`es|en`), `timeZone` (IANA), `analyticsOptOut`, `nameChangedAt[]`, `isSimulated`, `createdAt`.
**Perfil público (antes `Entity`, D-041):** `displayName` (2–30), `avatarUrl?`, `avatarModerationStatus` (`pending|approved|rejected`; el avatar es la única imagen de v1 y reutiliza el flujo de subida firmada). **La entidad `Entity` y `activeMoodId` desaparecen:** persona = usuario (D-040) y el mood activo se obtiene por `Mood.userId` (1:1).
~~`searchRadius`~~ *(superado: radio fijo de 500 m, D-040)*. Sin `email` cambiable (el cambio de correo sale de v1).

### PendingRegistration (`pending_registrations`, D-041)
Registro con correo **antes** de verificar el código; el `User` solo se crea al verificar. `email` (PK), `passwordHash` (argon2id), `birthYear`, `isAdult` (**no** se guarda la fecha completa; si es menor no se crea la fila), `termsVersion`, `termsAcceptedAt`, `displayName?`, `locale`, `timeZone`, `codeHash`, `codeExpiresAt` (15 min), `attempts` (máx. 5), `lastSentAt` (reenvío cada 60 s), `createdAt`. Se borra al verificar y por purga a las 24 h.

### Mood (simplificada, D-040, D-041)
`id`, `userId`, `status` (`active|unpublished`), **`hiddenByReports`** (booleano aparte de `status`, D-041: 3 reportantes distintos lo activan; solo una decisión de moderación lo repone; sigue `true` tras despublicar y volver a publicar), `vibe` (enum de 12: `calm, focused, dreamy, energetic, driven, party, happy, romantic, social, melancholic, nostalgic, tired`), `family` (`calm|energy|joy|reflective`, **derivada** de `vibe`), `phrase?` (≤ 60), `openness` (`company|open`, por defecto `company`), `music?` (ver MoodMusic), `version` (entero monótono por usuario, no se reinicia), `lastPresenceAt` (F20), `createdAt`, `updatedAt`. Un único mood por usuario (1:1; actualización en sitio).
Reglas: `openness=open` exige `User.ghostMode=false`, 18+ y `User.f35ExcludedUntil` nulo o pasado. La compatibilidad se calcula con `vibe` y `family` (contrato §14.2). **`listenersCount` no se guarda en `Mood`**: se calcula desde `Connection` y solo se devuelve al dueño.

> **Superado por D-040 (mood anterior):** `title`, `colorPrimary`, `colorSecondary`, `text`, `video`, `sourceMoodId`, `lastUsedAt`, `mirrorOfEntityId`, estado `saved`, y las entidades **MoodImage** (imágenes del mood) y **MoodSnapshot**. El estado `hidden_by_reports` de `Mood.status` queda **superado por D-041** (ahora `hiddenByReports`). El avatar sigue guardándose como imagen de perfil (F01). Ver `backlog-v2.md`.

### MoodMusic
`moodId`, `provider` (`spotify`), `kind` (`playlist|now_playing`), **`uri`** (URI completo `spotify:playlist:…` o `spotify:track:…`, obligatorio, es lo persistente), `externalId` (id de 22 caracteres contenido en `uri`), `contextUri?` (playlist/álbum de la canción en `now_playing`; nulo en `playlist`), `title`, `artist?`, `coverUrl?`, `updatedAt`, `expiresAt` (= `updatedAt + 24 h`). Sin audio ni contenido de terceros. Metadatos (`title`, `artist`, `coverUrl`) solo como **caché temporal** con `expiresAt` y borrado en ≤ 5 días al desconectar Spotify (D-031). Un trabajo retira la música a las 24 h sin renovación y emite `mood.updated`. *(OpenAPI manda sobre los nombres `trackUri`/`type` de F15; ya no es excluyente con vídeo, que se retira.)*

### Presence (efímera)
`userId`, `cell` (identificador de celda H3 res. 10), `updatedAt`, `expiresAt` (= updatedAt + 1 h, D-022). Nunca latitud/longitud.

### NearbySeen (`nearby_seen`, D-041)
`sid` (sesión del JWT), `userId` (persona devuelta por `/nearby`), `seenAt`. PK (`sid`, `userId`); **TTL 1 h**. Habilita `GET /moods/{userId}` sin sintonía.

### Connection (sintonía, simplificada, D-040, D-041)
`id`, `listenerId`, `ownerId`, `startedAt`, `endedAt?`, `endReason` (`user|owner_unpublished|owner_deleted|blocked|lost|revoked|banned|replaced|out_of_range`), `lastSocketAt` (último instante con socket abierto del oyente; la sintonía termina con `lost` a los 15 min), `outOfRangeSince?` (inicio del tramo seguido fuera del radio; a las 2 h termina con `out_of_range`), `musicSyncEnabled` (reservado: en v1 el silenciado es local en la app, contrato §15; sin ruta).
Una sintonía activa por oyente (índice único parcial); índice de activas por `ownerId` para `listenersCount`. Sin cadenas, sin modos. `replaced` solo lo produce `replaceExisting=true` (no abrir otro dispositivo, que solo cierra el socket). `revoked` = "Cortar sintonías" del dueño.

> **Superado por D-040:** `viewerEntityId/ownerEntityId` (ahora `listenerId/ownerId`), `mode` (invitado|match), `previousMoodSnapshotId`, `anonymous` y el motivo `expelled`; la entidad **MoodSnapshot**; el veto de 24 h (que se calculaba sobre expulsiones).

### Interest (F35)
`id`, `fromUserId`, `toUserId`, `createdAt`, `expiresAt` (= `createdAt + 24 h`; `INTEREST_TTL` en staging), `status` (`active|withdrawn|expired|matched`), **`matchDueAt?`** (D-041: cuando el par es mutuo, ambos intereses reciben `ahora + aleatorio 1–10 min`; el trabajo de coincidencias retrasadas procesa los vencidos), `endedAt?` (retirada o caducidad, para el reenvío y la retención).
Reglas: un interés `active` por par dirigido (índice único parcial); reenvío a los **7 días desde la caducidad o la retirada** (`endedAt`); como máximo 10 **filas creadas** (incluidas las retiradas) por usuario en 24 h. La API de respuesta **nunca** devuelve `matched`. La otra parte nunca lee esta tabla por API (doble ciego).

### Match (coincidencia, F35)
`id`, `userAId`, `userBId` (par ordenado por id para la unicidad), `createdAt`, `agreedAt?` (primer revelado), `expiresAt` (**no nulo en `pending_choice` y en `agreed`**: 48 h desde `createdAt` en `pending_choice`; `agreedAt + 7 días` en `agreed`), `status` (`pending_choice|agreed|ended|expired`), `endedAt?`, `endedBy?` (**solo interno**: la API no lo expone), `compatibility` (`same|similar`, **fijada al crear**, tras revalidar F35 §4; no se recalcula si cambian las vibras).
Reglas: una coincidencia no terminada por par no ordenado (índice único parcial); solo `userAId` y `userBId` pueden leerla; un trabajo pasa `agreed` a `ended` a los 7 días y libera el cupo de 3. `ended` legible por id **7 días** (`other=null`); la fila (el par) se retiene **30 días** tras `ended`/`expired` y dura el **cooldown** de 30 días para nuevos intereses.

### MatchChoice (F35)
`matchId`, `userId`, `meet` (bool), `shareContactKind?` (`instagram|whatsapp|telegram|other`), `updatedAt`, `meetRevealedAt?`, `contactRevealedAt?` (cada uno bloquea solo su modo). PK (`matchId`, `userId`). La elección de una parte nunca se devuelve a la otra hasta que coincidan. `proximity` **no se guarda**: se calcula en cada lectura y solo durante 2 h desde `meetRevealedAt`.

### Contact (F35/F37)
`userId`, `kind` (`instagram|whatsapp|telegram|other`), `valueEncrypted`, `labelEncrypted?`, `keyVersion`, `updatedAt`. **PK (`userId`, `kind`): un contacto por tipo**, máx. 4 por usuario. **Cifrado AES-256-GCM a nivel de campo** con la clave de `CONTACTS_ENCRYPTION_KEY` (contrato §16.4); nunca en claro en la base de datos, logs ni copias. Se borran con la cuenta.

### Block
`blockerId`, `blockedId`, `createdAt`.

### Report
`id`, `reporterId?` (nulo si el reportante borró su cuenta), `targetType` (`user|mood`; `targetId` es el `userId`), `targetId`, `matchId?` (contexto si viene de una coincidencia), `snapshot`, `reason` (`sexual_content|harassment_hate|violence|spam|underage|impersonation|other`), `text?`, `status` (`open|resolved`), **`counted`** (bool, D-041: cuenta como reportante distinto para el umbral de ocultación y la reincidencia; sigue `true` aunque el reportante borre su cuenta; pasa a `false` solo si se resuelve con `keep`), `createdAt`.
**Único por (`reporterId`, `targetType`, `targetId`)** (un `user` y un `mood` de la misma persona son filas distintas pero un solo reportante). **`AdminReport` no es tabla**: agrupa por objetivo (`targetId`) los reportes `open` para la cola.

### ModerationDecision
`id`, `reportId?` (el reporte de referencia del grupo), `appliedReportIds[]` (todos los reportes abiertos del objetivo que se resolvieron), `contentId?`, `moderatorId`, `action` (`keep|remove_content|warn|suspend|ban`), `reason`, `suspendedUntil?` (solo `suspend`), `createdAt`. Toda acción distinta de `keep` es un **reporte aceptado** (reincidencia F35: 3 reportantes distintos en 30 días sobre `createdAt` → `User.f35ExcludedUntil = ahora + 30 días`). Efectos: `keep` repone `hiddenByReports` y reinicia el contador; `remove_content` borra la frase; `warn` solo notifica; `suspend` fija `User.status=suspended` y `suspendedUntil`; `ban` fija `banned`. **Toda sanción (`suspend`, `ban`, exclusión F35) termina en silencio los intereses y coincidencias de la persona.**

### SpotifyLink
`userId`, `spotifyUserId`, `isPremium`, `status` (`connected|reconnect_required`), `linkedAt`. **Sin tokens en el servidor** (solo en el Keychain del dispositivo, D-033).

### Session / RefreshToken
`id`, `userId`, `deviceId`, `tokenHash`, `createdAt`, `expiresAt`, `revokedAt?`. Máx. 5 sesiones activas por usuario; al crear la sexta se revoca la de menor `createdAt`.

### AllowlistEntry · AccessRequest
`AllowlistEntry`: `email`, `status` (`active|revoked`), `note`, `createdAt`. `AccessRequest`: `id`, `email?`, `appleSub?`, `status` (`pending|approved|rejected`), `createdAt` (D-041: un intento de acceso con Apple fuera de la lista guarda el `sub`; al aprobarlo el administrador se permite el siguiente acceso con ese `sub` y se asocia a `User.appleSub`). Sin endpoint de lectura en v1 (herramienta interna).

### ~~OnboardingProgress~~ (retirada, D-041)
El paso de onboarding es **local en el dispositivo** (contrato §15), sin tabla ni campo en `Me`.

## 2. Relaciones
User 0..1 Mood (1:1 por `userId`) · Mood 0..1 MoodMusic · User 0..1 Connection como oyente · User 1—N Connection como dueño · User N—N User (Interest, dirigido) · Match N—1 pareja de User, Match 1—2 MatchChoice · User 1—≤4 Contact (uno por `kind`) · User N—N User (Block) · User 1—N Report · Report N—1 ModerationDecision (por grupo de objetivo) · User 0..1 SpotifyLink · Session N—1 User · NearbySeen N—1 Session.

## 3. Índices y reglas
- `Presence(cell)` + `expiresAt` para consultas de cercanos.
- `Connection(listenerId)` único donde `endedAt is null`; `Connection(ownerId)` donde `endedAt is null` para el contador; `Connection(lastSocketAt)` y `Connection(outOfRangeSince)` para los trabajos.
- `Interest(fromUserId,toUserId)` único donde `status='active'`; `Interest(fromUserId,createdAt)` para el límite de 10/24 h (cuenta también las retiradas); `Interest(expiresAt)`, `Interest(matchDueAt)` y `Match(expiresAt)` para los trabajos.
- `Match(least(userAId,userBId), greatest(userAId,userBId))` único donde `status in ('pending_choice','agreed')`; índice por par para el cooldown de 30 días.
- `Report(reporterId, targetType, targetId)` único; `Report(targetId, status)` para agrupar la cola.
- `NearbySeen(sid,userId)` PK; `NearbySeen(seenAt)` para la purga.
- `Block` consultado en ambos sentidos.
- `Mood.version` incrementa de forma atómica y no se reinicia; los eventos del canal llevan esa versión. La apertura forzada a `company` (fantasma o exclusión F35) sube `version` **sin emitir `mood.updated`**.
- Borrado de cuenta: borra físicamente todo lo del usuario (incluidos `Interest`, `Match`, `MatchChoice` y `Contact`); conserva `Report` y `ModerationDecision` anonimizados (D-024; `counted` se mantiene).
- **Retenciones (D-041 §7):** presencia 1 h; `nearby_seen` 1 h; `pending_registrations` 24 h; logs con celda < 24 h; instantáneas de reportes mientras haya revisión abierta; `Interest` caducado o retirado **8 días**; `Match` `ended` legible por id **7 días**; el par de una `Match` `ended`/`expired` se retiene **30 días** (cooldown y contexto de reporte). Una purga por hora aplica estos plazos.

> **Convención (D-033):** en el contrato JSON los enums van en inglés `snake_case` y los campos en `camelCase`; ver `transversal/contrato-tecnico.md` (rutas, errores, WebSocket y valores).

## 4. Esquema de eventos en tiempo real
> **Superado por `contrato-tecnico.md` §6 y `backend/openapi.yaml`** (D-039, D-040, D-041). Resumen vigente: `mood.updated {userId, version, owner, mood}` · `mood.unpublished {userId}` (antes que `connection.ended`) · `connection.ended {reason}` · `mood.counter {userId, listenersCount}` (**solo al dueño**) · `match.created|updated {match}` y `match.ended {matchId}` (solo a participantes). **Retirados:** `owner.counters` con lista, `entityRef`, el modo y `anonymous`.

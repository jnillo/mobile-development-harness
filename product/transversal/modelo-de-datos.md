# Modelo de datos (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 · actualizado por **D-040** (mood como estado, sintonizar, interés/coincidencia/contactos). Lo marcado **Superado** se conserva solo como referencia histórica (commit `e6eed63`; `backlog-v2.md`).
- Consolida las entidades de los PRD. Tipos orientativos (PostgreSQL). Todo `id` es UUID; marcas de tiempo en UTC.

## 1. Entidades

### User
`id`, `email?`, `emailVerified`, `passwordHash?`, `authProviders[]` (apple|google|password), `appleSub?`, `googleSub?`, `isAdult`, `birthYear`, `termsAcceptedVersion`, `termsAcceptedAt`, `status` (`active|suspended|banned`), `ghostMode`, ~~`searchRadius` (150|300|500)~~ *(superado: radio fijo de 500 m, D-040)*, `notifyMatches`, `locale`, `timeZone` (IANA), `analyticsOptOut`, `nameChangedAt[]`, `isSimulated`, `createdAt`.

### Entity (persona en v1, D-004)
`id`, `userId` (1:1 en v1), `type` (person; futuro business), `displayName` (2–30), `avatarUrl?`, `avatarModerationStatus` (`pending|approved|rejected`; el avatar es la única imagen de v1 y reutiliza el flujo de subida firmada), `activeMoodId?`. En la API la persona se identifica por **`userId`**; el `entityRef` opaco queda **superado** (D-040: sin modo anónimo).

### Mood (simplificada, D-040)
`id`, `userId`, `status` (`active|unpublished|hidden_by_reports`), `vibe` (enum de 12: `calm, focused, dreamy, energetic, driven, party, happy, romantic, social, melancholic, nostalgic, tired`), `family` (`calm|energy|joy|reflective`, **derivada** de `vibe`), `phrase?` (≤ 60), `openness` (`company|open`, por defecto `company`), `music?` (ver MoodMusic), `version` (entero monótono por usuario, no se reinicia), `lastPresenceAt` (F20), `createdAt`, `updatedAt`. Un único mood por usuario (1:1; actualización en sitio).
Reglas: `openness=open` exige `User.ghostMode=false` y 18+; la compatibilidad se calcula con `vibe` y `family` (contrato §14.2).

> **Superado por D-040 (mood anterior):** `title`, `colorPrimary`, `colorSecondary`, `text`, `video`, `sourceMoodId`, `lastUsedAt`, `mirrorOfEntityId`, estado `saved`, y las entidades **MoodImage** (imágenes del mood) y **MoodSnapshot**. El avatar sigue guardándose como imagen de perfil (F01). Ver `backlog-v2.md`.

### MoodMusic
`moodId`, `provider` (spotify), `kind` (playlist|nowPlaying), `externalId`, `contextUri?`, `title`, `artist?`, `coverUrl?`, `updatedAt`, `expiresAt`. Sin audio ni contenido de terceros. Metadatos (`title`, `artist`, `coverUrl`) solo como **caché temporal** con `expiresAt` y borrado en ≤ 5 días al desconectar Spotify (D-031); lo persistente es la URI. *(Ya no es excluyente con vídeo: el vídeo se retira, D-040.)*

### Presence (efímera)
`entityId`, `cell` (identificador de celda), `updatedAt`, `expiresAt` (= updatedAt + 1 h, D-022). Nunca latitud/longitud.

### Connection (sintonía, simplificada, D-040)
`id`, `listenerId`, `ownerId`, `startedAt`, `endedAt?`, `endReason` (`user|owner_unpublished|owner_deleted|blocked|lost|revoked|banned|replaced`), `musicSyncEnabled` (reservado: en v1 el silenciado es local en la app, contrato §15; sin ruta).
Una sintonía activa por oyente (índice único parcial); índice de activas por `ownerId` para `listenersCount`. Sin cadenas, sin modos.

> **Superado por D-040:** `viewerEntityId/ownerEntityId` (ahora `listenerId/ownerId`), `mode` (invitado|match), `previousMoodSnapshotId`, `anonymous` y el motivo `expelled`; la entidad **MoodSnapshot**; el veto de 24 h (que se calculaba sobre expulsiones).

### Interest (F35)
`id`, `fromUserId`, `toUserId`, `createdAt`, `expiresAt` (= `createdAt + 24 h`), `status` (`active|withdrawn|expired|matched`).
Reglas: un interés `active` por par dirigido (índice único parcial); reenvío tras ≥ 7 días desde la caducidad (❓ también desde la retirada); como máximo 10 creados por usuario en 24 h. La otra parte nunca lee esta tabla por API (doble ciego).

### Match (coincidencia, F35)
`id`, `userAId`, `userBId` (par ordenado por id para la unicidad), `createdAt`, `expiresAt?` (48 h solo en `pending_choice`), `status` (`pending_choice|agreed|ended|expired`), `endedBy?` (**solo interno**: la API no lo expone), `compatibility` (`same|similar`, fijada al crear).
Reglas: una coincidencia no terminada por par no ordenado (índice único parcial); solo `userAId` y `userBId` pueden leerla.

### MatchChoice (F35)
`matchId`, `userId`, `meet` (bool), `shareContactKind?` (`instagram|whatsapp|telegram|other`), `updatedAt`, `meetRevealedAt?`, `contactRevealedAt?` (cada uno bloquea solo su modo). PK (`matchId`, `userId`). La elección de una parte nunca se devuelve a la otra hasta que coincidan.

### Contact (F35/F37)
`userId`, `kind` (`instagram|whatsapp|telegram|other`), `valueEncrypted`, `labelEncrypted?`, `keyVersion`, `updatedAt`. PK (`userId`, `kind`); máx. 4 por usuario. **Cifrado AES-256-GCM a nivel de campo** con la clave de `CONTACTS_ENCRYPTION_KEY` (contrato §16.4); nunca en claro en la base de datos, logs ni copias. Se borran con la cuenta.

### Block
`blockerId`, `blockedId`, `createdAt`.

### Report
`id`, `reporterId`, `targetType` (user|mood; `targetId` es el `userId`), `targetId`, `snapshot`, `reason`, `text?`, `status` (abierto|resuelto), `createdAt`. Único por (reporterId, targetId).

### ModerationDecision
`id`, `reportId?`, `contentId?`, `moderatorId`, `action` (mantener|eliminar|advertir|suspender|banear), `reason`, `createdAt`.

### SpotifyLink
`userId`, `spotifyUserId`, `isPremium`, `status` (connected|reconnect_required), `linkedAt`. **Sin tokens en el servidor** (solo en el Keychain del dispositivo, D-033).

### Session / RefreshToken
`id`, `userId`, `deviceId`, `tokenHash`, `expiresAt`, `revokedAt?`.

### AllowlistEntry · AccessRequest
`email`, `status` (activo|revocado), `note`, `createdAt` · `email`, `status`, `createdAt`.

### OnboardingProgress
`userId`, `step`, `updatedAt`.

## 2. Relaciones
User 1—1 Entity · User 1—0..1 Mood · Mood 0..1 MoodMusic · User 0..1 Connection como oyente · User 1—N Connection como dueño · User N—N User (Interest, dirigido) · Match N—1 pareja de User, Match 1—2 MatchChoice · User 1—≤4 Contact · User N—N User (Block) · User 1—N Report · Report 1—N ModerationDecision · User 0..1 SpotifyLink.

## 3. Índices y reglas
- `Presence(cell)` + `expiresAt` para consultas de cercanos.
- `Connection(listenerId)` único donde `endedAt is null`; `Connection(ownerId)` donde `endedAt is null` para el contador.
- `Interest(fromUserId,toUserId)` único donde `status='active'`; `Interest(fromUserId,createdAt)` para el límite de 10/24 h; `Interest(expiresAt)` y `Match(expiresAt)` para los trabajos de caducidad (≤ 5 min).
- `Match(least(userAId,userBId), greatest(userAId,userBId))` único donde `status in ('pending_choice','agreed')`.
- `Block` consultado en ambos sentidos.
- `Mood.version` incrementa de forma atómica y no se reinicia; los eventos del canal llevan esa versión.
- Borrado de cuenta: borra físicamente todo lo del usuario (incluidos `Interest`, `Match`, `MatchChoice` y `Contact`); conserva `Report` y `ModerationDecision` anonimizados (D-024).
- Retención: presencia 1 h; logs con celda < 24 h; instantáneas de reportes mientras haya revisión abierta; `Interest` caducado y `Match` terminado/caducado: ❓ pendiente de fijar el plazo de retención (no se exponen por API; se necesitan para el reenvío tras 7 días y para el contexto de reportes).

> **Convención (D-033):** en el contrato JSON los enums van en inglés `snake_case` y los campos en `camelCase`; ver `transversal/contrato-tecnico.md` (rutas, errores, WebSocket y valores).

## 4. Esquema de eventos en tiempo real
> **Superado por `contrato-tecnico.md` §6 y `backend/openapi.yaml`** (D-039, D-040). Resumen vigente: `mood.updated {userId, version, owner, mood}` · `mood.unpublished {userId}` · `connection.ended {reason}` · `mood.counter {userId, listenersCount}` · `match.created|updated {match}` y `match.ended {matchId}` (solo a participantes). **Retirados:** `owner.counters` con lista, `entityRef`, el modo y `anonymous`.

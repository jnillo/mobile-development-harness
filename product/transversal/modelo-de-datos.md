# Modelo de datos (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-03
- Consolida las entidades de los PRD. Tipos orientativos (PostgreSQL). Todo `id` es UUID; marcas de tiempo en UTC.

## 1. Entidades

### User
`id`, `email?`, `emailVerified`, `passwordHash?`, `authProviders[]` (apple|google|password), `appleSub?`, `googleSub?`, `isAdult`, `birthYear`, `termsAcceptedVersion`, `termsAcceptedAt`, `status` (`active|suspended|banned`), `ghostMode`, `searchRadius` (150|300|500), `locale`, `timeZone` (IANA), `analyticsOptOut`, `nameChangedAt[]`, `isSimulated`, `createdAt`.

### Entity (persona en v1, D-004)
`id`, `userId` (1:1 en v1), `type` (person; futuro business), `displayName` (2–30), `avatarUrl?`, `activeMoodId?`.

### Mood
`id`, `entityId`, `status` (`active|saved|unpublished|hidden_by_reports`), `lastUsedAt?`, `sourceMoodId?`, `title` (≤60, obligatorio), `colorPrimary?`, `colorSecondary?` (hex), `text?` (≤280), `music?` (ver MoodMusic), `video?` ({youtubeId, title, channel, thumbnailUrl}, F14), `version` (entero que sube en cada cambio), `mirrorOfEntityId?` (si es reflejo de un match, D-033), `createdAt`, `updatedAt`.
`music` y `video` son mutuamente excluyentes (D-031). Un único mood activo por entidad en v1 (F16 guardados es Should).

### MoodImage
`id`, `moodId`, `url`, `order` (1–4), `moderationStatus` (pendiente|aprobada|rechazada).

### MoodMusic
`moodId`, `provider` (spotify), `kind` (playlist|nowPlaying), `externalId`, `contextUri?`, `title`, `artist?`, `coverUrl?`, `updatedAt`. Sin audio ni contenido de terceros. Metadatos (`title`, `artist`, `coverUrl`) solo como **caché temporal** con `expiresAt` y borrado en ≤ 5 días al desconectar Spotify (D-031); lo persistente es la URI.

### Presence (efímera)
`entityId`, `cell` (identificador de celda), `updatedAt`, `expiresAt` (= updatedAt + 1 h, D-022). Nunca latitud/longitud.

### Connection
`id`, `viewerEntityId`, `ownerEntityId`, `mode` (invitado|match), `previousMoodSnapshotId?`, `anonymous`, `musicSyncEnabled`, `startedAt`, `endedAt?`, `endReason` (usuario|dueño_despublicó|bloqueo|perdida|borrado|revocada|…).
Una conexión activa por viewer. Sin cadenas de match.

### MoodSnapshot
`id`, `entityId`, `payload` (copia del mood antes del match), `createdAt`. Se borra al restaurar.

### Block
`blockerId`, `blockedId`, `createdAt`.

### Report
`id`, `reporterId`, `targetType` (user|mood), `targetId`, `snapshot`, `reason`, `text?`, `status` (abierto|resuelto), `createdAt`. Único por (reporterId, targetId).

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
User 1—1 Entity 1—N Mood (1 activo) 1—N MoodImage · Mood 0..1 MoodMusic · Entity 0..1 Connection como viewer · Entity 1—N Connection como owner · User N—N User (Block) · User 1—N Report · Report 1—N ModerationDecision · User 0..1 SpotifyLink.

## 3. Índices y reglas
- `Presence(cell)` + `expiresAt` para consultas de cercanos.
- `Connection(viewerEntityId)` único donde `endedAt is null`.
- `Block` consultado en ambos sentidos.
- `Mood.version` incrementa de forma atómica; los eventos del canal llevan esa versión.
- Borrado de cuenta: borra físicamente todo lo del usuario; conserva `Report` y `ModerationDecision` anonimizados (D-024).
- Retención: presencia 1 h; logs con celda < 24 h; snapshots de reportes mientras haya revisión abierta.

> **Convención (D-033):** en el contrato JSON los enums van en inglés `snake_case` y los campos en `camelCase`; ver `transversal/contrato-tecnico.md` (rutas, errores, WebSocket y valores).

## 4. Esquema de eventos en tiempo real
> **Superado por `contrato-tecnico.md` §6 y `backend/openapi.yaml`** (`entityRef`, enums en inglés, `owner.counters {total, matches, list}`). Esta sección es solo orientativa (D-039).
`mood.updated {moodId, version, mood}` · `mood.unpublished {moodId}` · `connection.ended {reason}` · `owner.counters {connected, list[{name?, mode, anonymous}]}`.

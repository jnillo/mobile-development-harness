# F40 — Privacidad y seguridad

- **ID:** F40 (agrupa F41 ubicación difuminada, F42 reportar y bloquear, F43 moderación de contenido, F44 edad mínima y consentimiento)
- **Estado:** Borrador
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-03

## 1. Objetivo
Garantizar que descubrir y conectarse a personas cercanas sea seguro: el usuario controla cuándo es visible, nunca se expone su posición exacta, puede protegerse de otros usuarios y de contenido abusivo, y solo usan la app adultos que han aceptado las condiciones. Cumple App Store Guideline 1.2 (contenido generado por usuarios) y mitiga R1, R2 y R8.

## 2. Historias de usuario
- Como usuario, quiero activar el **modo fantasma** para ver y conectarme a moods sin aparecer en el mapa de nadie.
- Como usuario, quiero que nadie pueda saber mi posición exacta.
- Como usuario, quiero **reportar** un mood o a una persona que me incomoda y **bloquearla** para no volver a cruzarme con ella.
- Como usuario, quiero que el contenido ofensivo no llegue a verse.
- Como usuario, quiero entender qué se comparte de mí antes de aceptar los términos.

## 3. Alcance
**Incluye:** modo fantasma (F40), ubicación difuminada (F41), reportar y bloquear (F42), moderación automática y humana (F43), edad mínima 18+, términos y política de privacidad (F44).
**No incluye:** expulsar a un conectado de mi mood (F35, Should), verificación de identidad, controles parentales (no aplican por 18+), panel de moderación completo (herramienta interna, ver sección 11).

## 4. Decisiones del modelo (D-023)
| Tema | Regla |
|---|---|
| **Modo fantasma** | Interruptor en Ajustes y en la pantalla principal. Activo: no aparezco en mapa ni lista de nadie. **Sigo viendo a los demás y puedo conectarme**. Al conectarme, el dueño me cuenta en el contador y en su lista figuro como **"Anónimo"** (sin nombre ni avatar). Mantiene las conexiones existentes (D-007). Mi mood publicado se conserva pero no es visible. |
| **Ubicación** | Solo celdas H3 de ~120 m calculadas en el dispositivo (D-022, D-039); el servidor nunca recibe latitud/longitud exacta ni la guarda. Distancia mostrada en tramos. Sin ubicación en segundo plano. |
| **Bloqueo** | **Invisibilidad mutua**: ni él me ve ni yo a él en mapa, lista o detalle; las conexiones activas entre ambos se cierran; ninguno puede conectarse al otro. El bloqueado no recibe aviso. Reversible desde Ajustes. |
| **Reporte** | Desde el detalle de mood y la lista de conectados (el perfil no tiene pantalla propia en v1). Motivos: contenido sexual, acoso/odio, violencia, spam, menor de edad, suplantación, otro (texto opcional ≤ 280). Un usuario puede reportar el mismo objetivo una sola vez. |
| **Umbral** | **3 reportes de usuarios distintos** ocultan preventivamente el mood o perfil hasta revisión humana. 1–2 reportes solo entran en cola de revisión. Reportes de "menor de edad" van siempre a cola prioritaria. |
| **Moderación** | **Automática previa** a publicar (texto e imágenes, segundos) + **humana posterior** por reportes (D-014). Vídeo y música son enlaces externos (YouTube, Spotify): se moderan por reporte; no se aloja contenido de terceros. |
| **Edad mínima** | **18+**, declarada al registrarse (fecha de nacimiento) y aceptada en términos. Si la fecha indica < 18, se rechaza el registro y no se guardan más datos. |
| **Términos** | Aceptación explícita (no premarcada) de Términos de uso y Política de privacidad antes de crear la cuenta; versión aceptada y fecha se guardan. |

## 5. Requisitos funcionales

### Modo fantasma (F40)
- **RF-01:** Un interruptor activa/desactiva el modo fantasma; el estado se refleja de inmediato en el servidor (efecto < 2 s) y es visible en la UI principal con un indicador.
- **RF-02:** Activo, el usuario no se devuelve en ninguna consulta de descubrimiento de otros usuarios (mapa, lista, búsqueda de similares).
- **RF-03:** Activo, el usuario puede ver el mapa/lista y conectarse a moods; en la conexión aparece como "Anónimo" (campo `anonymous = true` de `Connection`).
- **RF-04:** Activar el modo fantasma **no** cierra conexiones existentes; las ya iniciadas mantienen su identidad hasta terminar. Las conexiones **nuevas** hechas en modo fantasma son anónimas.
- **RF-05:** Un usuario en modo fantasma no puede hacer **match** (modo Match muestra "en match con [nombre]"), solo **Invitado** anónimo. Para hacer match debe desactivar el modo fantasma. (recogido en F30 RF-30).
- **RF-06:** Al desactivar el modo, el usuario reaparece en su siguiente actualización de celda o de inmediato si ya tiene ubicación vigente.
- **RF-07:** El primer uso explica con una pantalla qué hace y qué no hace el modo (sigues viendo, otros no te ven, el dueño sí cuenta tu conexión).

### Ubicación difuminada (F41)
- **RF-08:** La app calcula el identificador de celda en el dispositivo y solo lo envía al servidor; nunca envía ni guarda coordenadas exactas (D-022).
- **RF-09:** La distancia a otro usuario se muestra en tramos (p. ej. "< 150 m", "150–300 m", "300–500 m"), nunca un valor exacto, para evitar trilateración.
- **RF-10:** La API no devuelve el índice de celda de otros usuarios ni coordenadas exactas: solo el tramo de distancia, el **centro difuminado de su celda** (`center`) y un identificador opaco por usuario cercano (D-039).
- **RF-11:** Los resultados se ordenan por tramo; dentro de un mismo tramo el orden es aleatorio y estable por sesión (para no filtrar posición con el orden).
- **RF-12:** Los registros de actividad (logs) no contienen identificadores de celda asociados a un usuario más allá de 24 horas, salvo reportes abiertos.
- **RF-13:** Solo se pide ubicación "al usar la app" (When In Use). Se exige **ubicación precisa** (≤ 100 m): con precisión reducida la app pide precisión temporal y, si el usuario la rechaza, muestra la pantalla de ubicación necesaria (D-039).

### Reportar y bloquear (F42)
- **RF-14:** Hay acción "Reportar" en el detalle de un mood y en la lista de conectados; abre una hoja con motivo y texto opcional.
- **RF-15:** El reporte guarda: reportante, objetivo (usuario o mood, con **instantánea** del contenido en ese momento), motivo, texto, fecha.
- **RF-16:** Tras reportar, la app ofrece **bloquear** al usuario en el mismo flujo.
- **RF-17:** Bloquear desde el detalle de un mood o desde la lista de conectados (`POST /me/mood/connections/{id}/block`, sin revelar identidad); confirmación breve. Efectos según sección 4.
- **RF-18:** Ajustes → "Usuarios bloqueados" lista a los bloqueados con opción de desbloquear.
- **RF-19:** El bloqueo es mutuo en descubrimiento: el servidor excluye a ambos en consultas. No se revela al bloqueado que fue bloqueado.
- **RF-20:** Al alcanzar 3 reportes distintos sobre el mismo objetivo, este se oculta preventivamente y se avisa al propietario ("Tu mood está en revisión").
- **RF-21:** Un usuario no puede reportarse ni bloquearse a sí mismo. Un reporte repetido del mismo usuario al mismo objetivo se rechaza con `409 already_reported` y la app muestra "Ya reportaste esto".
- **RF-22:** Reportes maliciosos masivos (un usuario que reporta a muchos objetivos sin que se confirmen) se señalan en la herramienta de moderación para revisar al reportante.

### Moderación de contenido (F43)
- **RF-23:** Todo texto (título, texto del mood, nombre visible) pasa por un filtro automático antes de hacerse visible (lista de términos + clasificación de toxicidad).
- **RF-24:** Toda imagen (mood y avatar) pasa por detección automática de contenido explícito/violento antes de hacerse visible.
- **RF-25:** Contenido rechazado: no se publica, se informa al usuario con el motivo genérico y se puede editar y reintentar. El resto del mood sí puede publicarse (F10 RF-12).
- **RF-26:** Contenido dudoso (puntuación intermedia) se publica pero entra en cola de revisión humana.
- **RF-27:** La revisión humana posterior se activa por reportes (umbral de la sección 4) y por cola de dudosos. Resultados: **mantener**, **eliminar contenido**, **advertir**, **suspender** (temporal) o **banear** (permanente).
- **RF-28:** Un usuario suspendido o baneado no puede publicar y su mood se oculta (F10 sección 7). Puede apelar por correo de soporte.
- **RF-29:** Las decisiones de moderación quedan registradas (quién, cuándo, motivo, contenido instantáneo) para auditoría.
- **RF-30:** Los enlaces de vídeo (YouTube) y música (Spotify) se validan por formato y dominio; no se descarga contenido de terceros. Se moderan solo por reporte.
- **RF-31:** El tiempo objetivo de revisión humana de reportes es de 24 horas en beta; los reportes de "menor de edad" se priorizan.

### Edad mínima y consentimiento (F44)
- **RF-32:** El registro solicita **fecha de nacimiento**; si es < 18 años se rechaza con mensaje claro y no se crea cuenta ni se guardan más datos.
- **RF-33:** Antes de crear la cuenta se muestran Términos de uso y Política de privacidad con casillas **no premarcadas**; sin aceptar ambas no se puede continuar.
- **RF-34:** Se guarda versión del documento aceptado y fecha. Si cambian los términos, se pide re-aceptación al abrir la app.
- **RF-35:** Los permisos del sistema (ubicación, notificaciones) se solicitan en contexto con explicación previa (ver F04).
- **RF-36:** La política de privacidad describe: qué datos (celda, mood, cuenta Spotify/YouTube), con quién se comparten (Spotify, YouTube, proveedor de moderación), cuánto se guardan y cómo borrarlos (F05).
- **RF-37:** El usuario puede borrar su cuenta dentro de la app (F05); se eliminan mood, imágenes y vinculaciones; los reportes realizados se **anonimizan y siguen contando** para el umbral (D-033). Los reportes recibidos y decisiones de moderación se conservan anonimizados el tiempo mínimo legal.
- **RF-38:** Etiqueta de edad en App Store Connect: 17+ / 18+ (contenido generado por usuarios, ubicación) según el cuestionario de Apple.

## 6. Flujos y pantallas
**Fantasma:** Ajustes o Inicio → interruptor → (primer uso) pantalla explicativa → confirmar → indicador activo.
**Reporte:** Detalle de mood → ⋯ → Reportar → motivo (+ texto) → Enviar → "¿Bloquear también?" → confirmación.
**Bloqueo:** ⋯ → Bloquear → confirmar → desaparece de mapa/lista; conexiones entre ambos cerradas.
**Registro (F44):** fecha de nacimiento → (≥18) términos y privacidad → crear cuenta; (<18) pantalla de rechazo.
**Moderación humana (interna):** cola de reportes → ver contenido instantáneo + historial → decisión → notificar al afectado.

**Pantallas:** interruptor y explicación de fantasma; hoja de reporte; usuarios bloqueados; pantalla de contenido en revisión; fecha de nacimiento; términos y privacidad; herramienta interna de moderación (fuera de la app).

**Estados:** mood activo, oculto por fantasma, oculto por revisión, rechazado por moderación, usuario suspendido o baneado.

## 7. Reglas de negocio y casos límite
- Bloquear a alguien con quien estoy conectado cierra la conexión y restaura mi mood (D-005) si estaba en match.
- Si un dueño bloquea a alguien conectado, esa persona se desconecta con el aviso genérico "La conexión terminó".
- Si el usuario en modo fantasma es reportado, el reporte aplica igual; los moderadores ven su identidad real, nunca el dueño ni otros usuarios.
- El "Anónimo" cuenta en el contador del dueño; no se puede identificar por patrón porque no se muestra hora ni distancia exactas.
- Un usuario baneado no puede volver a registrarse con la misma cuenta de Apple (identificador de Sign in with Apple).
- Cambiar la fecha de nacimiento tras el registro no está permitido; si hay duda de edad, se gestiona por soporte.
- Un mood oculto por reportes no se puede editar hasta que se resuelva; sí puede despublicarse.
- Los usuarios sin ubicación autorizada no aparecen ni ven a nadie (F04).

## 8. Datos
- `User.ghostMode` (bool), `User.birthDate` (solo para validar; se guarda como mayoría de edad `isAdult` y año de nacimiento, no fecha exacta ❓), `User.termsAcceptedVersion`, `User.termsAcceptedAt`, `User.status` (activo | suspendido | baneado).
- `Block`: `blockerId`, `blockedId`, `createdAt`.
- `Report`: `id`, `reporterId`, `targetType` (user|mood), `targetId`, `snapshot`, `reason`, `text`, `status` (abierto | resuelto), `createdAt`.
- `ModerationDecision`: `reportId` o `contentId`, `moderatorId`, `action`, `reason`, `createdAt`.
- `Connection.anonymous` (ya definido en F30).
- La celda de ubicación se guarda en `Presence` efímera con TTL de 1 hora (D-022).

## 9. Permisos, privacidad y seguridad
- Ubicación "al usar la app", precisión aproximada permitida; nunca en segundo plano.
- Datos de moderación y reportes accesibles solo para el personal autorizado; acceso auditado.
- Cumplimiento: RGPD (base legal: consentimiento y ejecución del contrato; derecho de acceso y borrado), App Store 1.2 (filtro, reportar, bloquear, contacto del desarrollador publicado), 5.1 (privacidad y borrado de cuenta).
- Proveedor de moderación automática: ❓ por decidir (ver sección 14); no debe retener imágenes más allá del análisis.

## 10. Requisitos no funcionales
- Activar/desactivar fantasma efectivo en < 2 s.
- Moderación automática previa en < 5 s para texto y < 10 s para imágenes.
- Bloqueo efectivo en consultas en < 2 s.
- Disponibilidad de la cola de reportes: sin pérdida de reportes aunque el servicio de moderación falle (se encolan y reintentan).
- Accesibilidad: VoiceOver en reportar/bloquear; no depender solo del color para el indicador de fantasma.

## 11. Criterios de aceptación
- [ ] Dado el modo fantasma activo, cuando otro usuario cercano abre el mapa o la lista, entonces yo no aparezco.
- [ ] Dado el modo fantasma activo, cuando me conecto a un mood, entonces el dueño me cuenta en el contador y me ve como "Anónimo" en su lista.
- [ ] Dado que activo el modo fantasma con una conexión existente, entonces la conexión sigue activa.
- [ ] Dado el modo fantasma activo, cuando intento hacer match, entonces se me indica que debo desactivarlo.
- [ ] Dado que un usuario consulta usuarios cercanos, entonces la respuesta nunca contiene coordenadas, solo tramos de distancia.
- [ ] Dado el tráfico de la app, entonces ninguna petición contiene latitud/longitud exactas.
- [ ] Dado que reporto un mood, entonces se crea un reporte con instantánea del contenido y se me ofrece bloquear.
- [ ] Dado que bloqueo a un usuario, entonces ninguno de los dos ve al otro en mapa/lista y las conexiones entre ambos se cierran.
- [ ] Dado que un usuario bloqueado intenta conectarse a mí, entonces no puede (no aparezco en su descubrimiento).
- [ ] Dado un mood con 3 reportes de usuarios distintos, entonces se oculta y el dueño ve "Tu mood está en revisión".
- [ ] Dado un mood con 2 reportes del mismo usuario, entonces cuenta como 1.
- [ ] Dado un texto con términos prohibidos, cuando intento publicar, entonces se rechaza y se me indica editarlo.
- [ ] Dada una imagen explícita, cuando intento subirla, entonces se rechaza y el resto del mood puede publicarse.
- [ ] Dado un registro con fecha de nacimiento que da 17 años, entonces se rechaza y no se crea cuenta.
- [ ] Dado el registro, cuando no acepto los términos, entonces no puedo crear la cuenta.
- [ ] Dado que borro mi cuenta, entonces mi mood, imágenes y vínculos se eliminan.
- [ ] Dado un usuario baneado, cuando intenta publicar, entonces se le impide y se le indica cómo apelar.

## 12. Dependencias
F01 (cuenta, Sign in with Apple), F04 (permisos), F05 (borrado de cuenta), F10 (editor, moderación RF-12), F20–F22 (descubrimiento), F30–F34 (conexión, anonimato), F35 (expulsar/bloquear conectados, Should), F60 (backend), F62 (allowlist de beta). Herramienta interna de moderación (cola de reportes) necesaria para operar la beta.

## 13. Métricas
- % de usuarios con modo fantasma activo.
- Reportes por 1000 usuarios activos y tiempo mediano de resolución.
- % de contenido rechazado por moderación automática y falsos positivos detectados en revisión.
- Bloqueos por usuario.
- Registros rechazados por edad.

## 14. Preguntas resueltas y abiertas
**Resueltas (D-023):**
- ✅ Fantasma: ver y conectarme sin ser visto; anónimo en conexiones; mantiene conexiones existentes (D-007).
- ✅ Bloqueo: invisibilidad mutua y cierre de conexiones.
- ✅ Edad mínima 18+.
- ✅ Ocultación automática tras 3 reportes distintos; revisión humana posterior.

**Abiertas:**
- ❓ **Proveedor de moderación automática** (texto/imágenes): servicio gestionado de terceros vs. API de visión del proveedor cloud vs. modelo propio. Evaluar coste, latencia y retención de imágenes al diseñar el backend (F60).
- ✅ **Match en modo fantasma:** prohibido (RF-05); coherente con F30 RF-30.
- ❓ **Almacenar fecha de nacimiento completa vs. solo mayoría de edad:** minimizar datos (recomendado: solo `isAdult` y año) frente a necesidad legal de demostrar verificación.
- ❓ **Quién modera en beta:** el equipo de desarrollo con herramienta interna mínima (cola en panel simple).
- ❓ **Apelaciones:** por correo en v1; flujo in-app en versión posterior.
- ❓ **Verificación de edad más allá de declararla:** v1 solo declaración; evaluar verificación (p. ej. por Apple) si App Review lo exige.

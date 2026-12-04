# F40 — Privacidad y seguridad

- **ID:** F40 (agrupa F41 ubicación difuminada, F42 reportar y bloquear, F43 moderación de contenido, F44 edad mínima y consentimiento)
- **Estado:** Borrador · actualizado por **D-040** (fantasma vs. abierto a conocer, bloqueo/reporte desde coincidencia, moderación de la frase, seguridad de encuentros)
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04

## 1. Objetivo
Garantizar que descubrir, sintonizar y **conocer a personas cercanas (F35)** sea seguro: el usuario controla cuándo es visible, nunca se expone su posición exacta ni un contacto sin aceptación mutua, puede protegerse de otros usuarios y de contenido abusivo, y solo usan la app adultos que han aceptado las condiciones. Cumple App Store Guideline 1.2 (contenido generado por usuarios) y mitiga R1, R2, R8 y los riesgos nuevos de D-040 (R11–R14).

## 2. Historias de usuario
- Como usuario, quiero activar el **modo fantasma** para ver y sintonizar moods sin aparecer en el mapa de nadie.
- Como usuario, quiero que nadie pueda saber mi posición exacta.
- Como usuario, quiero **reportar** una frase o a una persona que me incomoda, **también desde una coincidencia**, y **bloquearla** para no volver a cruzarme con ella.
- Como usuario que va a conocer a alguien, quiero consejos de seguridad y un botón visible "Esto no va bien".
- Como usuario, quiero que el contenido ofensivo no llegue a verse.
- Como usuario, quiero entender qué se comparte de mí antes de aceptar los términos.

## 3. Alcance
**Incluye:** modo fantasma (F40), ubicación difuminada (F41), reportar y bloquear incluyendo desde la coincidencia (F42), moderación de la **frase** y del nombre/avatar, automática y humana (F43), edad mínima 18+, términos y política de privacidad (F44), **avisos de seguridad en encuentros y efectos de reincidencia sobre F35**.
**No incluye:** expulsar a quien sintoniza, veto de 24 h y modo anónimo en conexiones (retirados por D-040: no hay lista de quien sintoniza), verificación de identidad, controles parentales (no aplican por 18+), panel de moderación completo (herramienta interna, ver sección 11).

## 4. Decisiones del modelo (D-023)
| Tema | Regla |
|---|---|
| **Modo fantasma** | Interruptor en Ajustes y en la pantalla principal. Activo: no aparezco en mapa, lista ni en la compañía de nadie. **Sigo viendo a los demás y puedo sintonizar**; el dueño solo ve que el contador sube (nunca hay lista, D-040). Mantiene las sintonías existentes. Mi mood publicado se conserva pero no es visible. **Es incompatible con `openness = open`** (RF-05): para abrirme a conocer debo ser visible. |
| **Ubicación** | Solo celdas H3 de ~120 m calculadas en el dispositivo (D-022, D-039); el servidor nunca recibe latitud/longitud exacta ni la guarda. Distancia mostrada en tramos. Sin ubicación en segundo plano. |
| **Bloqueo** | **Invisibilidad mutua**: ni él me ve ni yo a él en mapa, lista o detalle; las sintonías, intereses y **coincidencias** entre ambos terminan; ninguno puede sintonizar ni mostrar interés al otro. El bloqueado no recibe aviso. Un contacto ya revelado no se puede recuperar (F35 §5.7). Reversible desde Ajustes. |
| **Reporte** | Desde el detalle de mood y desde la **coincidencia** ("Esto no va bien", F35 §5.9); el perfil no tiene pantalla propia en v1. Motivos: contenido sexual, acoso/odio, violencia, spam, menor de edad, suplantación, otro (texto opcional ≤ 280). Un usuario puede reportar el mismo objetivo una sola vez. |
| **Umbral** | **3 reportes de usuarios distintos** ocultan preventivamente el mood o perfil hasta revisión humana. 1–2 reportes solo entran en cola de revisión. Reportes de "menor de edad" van siempre a cola prioritaria. |
| **Moderación** | **Automática previa** de la **frase** del mood (síncrona ≤ 5 s) y del nombre/avatar + **humana posterior** por reportes (D-014). **No hay imágenes ni vídeo en el mood** (D-040); la música es una referencia de Spotify y se modera por reporte; no se aloja contenido de terceros. |
| **Reincidencia (F35)** | Varios reportes **aceptados** contra una persona la excluyen de interés y coincidencia **antes** de cualquier suspensión (umbral decidido, D-040: **3 reportes aceptados de personas distintas en 30 días**). Un reporte desde una coincidencia pesa igual que los demás pero aporta su contexto (sin revelar el contacto al reportado). |
| **Edad mínima** | **18+**, declarada al registrarse (fecha de nacimiento) y aceptada en términos. Si la fecha indica < 18, se rechaza el registro y no se guardan más datos. |
| **Términos** | Aceptación explícita (no premarcada) de Términos de uso y Política de privacidad antes de crear la cuenta; versión aceptada y fecha se guardan. |

## 5. Requisitos funcionales

### Modo fantasma (F40)
- **RF-01:** Un interruptor activa/desactiva el modo fantasma; el estado se refleja de inmediato en el servidor (efecto < 2 s) y es visible en la UI principal con un indicador.
- **RF-02:** Activo, el usuario no se devuelve en ninguna consulta de descubrimiento de otros usuarios (mapa, lista, compañía de otros).
- **RF-03:** Activo, el usuario puede ver el mapa/lista y **sintonizar** (F30); cuenta en el contador del dueño como cualquier otro, sin identidad.
- **RF-04:** Activar el modo fantasma **no** cierra sintonías existentes; nadie nuevo puede iniciar una con el usuario como dueño mientras sea invisible.
- **RF-05 (D-040):** **El modo fantasma es incompatible con `openness = open`.** Con fantasma activo no se puede elegir "Abierto a conocer" (se explica por qué, F10) ni enviar interés (F35 RF-08). Si el usuario está en `open` al activar fantasma, se avisa y se pasa a `company` (se retiran sus intereses pendientes; las coincidencias existentes se conservan). Para abrirse a conocer debe desactivar el fantasma.
- **RF-06:** Al desactivar el modo, el usuario reaparece en su siguiente actualización de celda o de inmediato si ya tiene ubicación vigente.
- **RF-07:** El primer uso explica con una pantalla qué hace y qué no hace el modo (sigues viendo, otros no te ven, tu sintonía cuenta en el contador del dueño y no puedes estar abierto a conocer).

### Ubicación difuminada (F41)
- **RF-08:** La app calcula el identificador de celda en el dispositivo y solo lo envía al servidor; nunca envía ni guarda coordenadas exactas (D-022).
- **RF-09:** La distancia a otro usuario se muestra en tramos (p. ej. "< 150 m", "150–300 m", "300–500 m"), nunca un valor exacto, para evitar trilateración.
- **RF-10:** La API no devuelve el índice de celda de otros usuarios ni coordenadas exactas: solo el tramo de distancia, el **centro difuminado de su celda** (`center`) y un identificador opaco por usuario cercano (D-039); la compañía (F20) devuelve solo cifras.
- **RF-11:** Los resultados se ordenan por tramo; dentro de un mismo tramo el orden es aleatorio y estable por sesión (para no filtrar posición con el orden).
- **RF-12:** Los registros de actividad (logs) no contienen identificadores de celda asociados a un usuario más allá de 24 horas, salvo reportes abiertos.
- **RF-13:** Solo se pide ubicación "al usar la app" (When In Use). Se exige **ubicación precisa** (≤ 100 m): con precisión reducida la app pide precisión temporal y, si el usuario la rechaza, muestra la pantalla de ubicación necesaria (D-039).

### Reportar y bloquear (F42)
- **RF-14:** Hay acción "Reportar" en el detalle de un mood y en la **pantalla de coincidencia** ("Esto no va bien" → bloquear, reportar o ambos; F35 §5.9 y §7); abre una hoja con motivo y texto opcional.
- **RF-15:** El reporte guarda: reportante, objetivo (usuario o mood, con **instantánea** del contenido en ese momento; si viene de una coincidencia, `matchId` como contexto), motivo, texto, fecha.
- **RF-16:** Tras reportar, la app ofrece **bloquear** al usuario en el mismo flujo.
- **RF-17:** Bloquear desde el detalle de un mood o desde una coincidencia (`POST /v1/me/matches/{id}/block`, F35 §9); confirmación breve. Efectos según sección 4: termina la coincidencia y se retiran intereses.
- **RF-18:** Ajustes → "Usuarios bloqueados" lista a los bloqueados con opción de desbloquear.
- **RF-19:** El bloqueo es mutuo en descubrimiento: el servidor excluye a ambos en consultas. No se revela al bloqueado que fue bloqueado.
- **RF-20:** Al alcanzar 3 reportes distintos sobre el mismo objetivo, este se oculta preventivamente y se avisa al propietario ("Tu mood está en revisión").
- **RF-21:** Un usuario no puede reportarse ni bloquearse a sí mismo. Un reporte repetido del mismo usuario al mismo objetivo se rechaza con `409 already_reported` y la app muestra "Ya reportaste esto".
- **RF-21b (D-040):** Reportar desde una coincidencia, o varios reportes aceptados, aplican la **reincidencia** de la sección 4 sobre F35; el reportado no recibe aviso del reportante.
- **RF-22:** Reportes maliciosos masivos (un usuario que reporta a muchos objetivos sin que se confirmen) se señalan en la herramienta de moderación para revisar al reportante.

### Moderación de contenido (F43)
- **RF-23:** La **frase** del mood (≤ 60, sin enlaces) y el nombre visible pasan por un filtro automático síncrono (≤ 5 s) antes de hacerse visibles (lista de términos + clasificación de toxicidad). Los textos de contacto (F35 §6) no se publican a terceros y no se moderan automáticamente; se revisan solo por reporte.
- **RF-24:** El **avatar** pasa por detección automática de contenido explícito/violento antes de hacerse visible. **El mood no tiene imágenes** (D-040).
- **RF-25:** Contenido rechazado: no se publica, se informa al usuario con el motivo genérico y se puede editar y reintentar. El resto del mood sí puede publicarse (F10 RF-12).
- **RF-26:** Contenido dudoso (puntuación intermedia) se publica pero entra en cola de revisión humana.
- **RF-27:** La revisión humana posterior se activa por reportes (umbral de la sección 4) y por cola de dudosos. Resultados: **mantener**, **eliminar contenido**, **advertir**, **suspender** (temporal) o **banear** (permanente).
- **RF-28:** Un usuario suspendido o baneado no puede publicar y su mood se oculta (F10 sección 7). Puede apelar por correo de soporte.
- **RF-29:** Las decisiones de moderación quedan registradas (quién, cuándo, motivo, contenido instantáneo) para auditoría.
- **RF-30:** Las referencias de música (Spotify) se validan por formato y dominio; no se descarga contenido de terceros. Se moderan solo por reporte. (Sin vídeo en v1, D-040.)
- **RF-31:** El tiempo objetivo de revisión humana de reportes es de 24 horas en beta; los reportes de "menor de edad" se priorizan.

### Edad mínima y consentimiento (F44)
- **RF-32:** El registro solicita **fecha de nacimiento**; si es < 18 años se rechaza con mensaje claro y no se crea cuenta ni se guardan más datos.
- **RF-33:** Antes de crear la cuenta se muestran Términos de uso y Política de privacidad con casillas **no premarcadas**; sin aceptar ambas no se puede continuar.
- **RF-34:** Se guarda versión del documento aceptado y fecha. Si cambian los términos, se pide re-aceptación al abrir la app.
- **RF-35:** Los permisos del sistema (ubicación, notificaciones) se solicitan en contexto con explicación previa (ver F04).
- **RF-36:** La política de privacidad describe: qué datos (celda, mood, **contactos para encuentros**, cuenta Spotify), con quién se comparten (Spotify, proveedor de moderación; los contactos solo con la coincidencia que los acepta), cuánto se guardan y cómo borrarlos (F05).
- **RF-37:** El usuario puede borrar su cuenta dentro de la app (F05); se eliminan mood, contactos, intereses, coincidencias y vinculaciones; los reportes realizados se **anonimizan y siguen contando** para el umbral (D-033). Los reportes recibidos y decisiones de moderación se conservan anonimizados el tiempo mínimo legal.
- **RF-38:** Etiqueta de edad en App Store Connect: 17+ / 18+ según el cuestionario de Apple. ❓ **Pendiente de revisión legal y de App Store:** la app facilita que desconocidos se conozcan y se intercambien contactos; hay que comprobar la política de Apple para apps de encuentros y la calificación por edad, y obtener revisión legal **antes del lanzamiento público** (R12, F35 §7). No bloquea la beta cerrada.

### Seguridad de encuentros (F38, D-040)
- **RF-39:** La primera vez que se activa "Abierto a conocer" y al elegir "Quedar" se muestra un aviso: quedar en lugar público, avisar a alguien de confianza, desconfiar de quien presione o pida dinero, y que **la app no verifica a nadie ni sus contactos**.
- **RF-40:** El botón **"Esto no va bien"** es visible en la coincidencia y tras revelar el contacto o el acuerdo de quedar; bloquea de inmediato y ofrece reportar.
- **RF-41:** La sugerencia de quedar propone siempre un **lugar público**; la app nunca comparte ubicación, celda ni distancia exacta (F35 §5.6).
- **RF-42:** Se avisa antes de revelar un contacto de que **es irreversible** (F35 §5.7).

## 6. Flujos y pantallas
**Fantasma:** Ajustes o Inicio → interruptor → (primer uso) pantalla explicativa → confirmar → indicador activo.
**Reporte:** Detalle de mood o coincidencia → ⋯ / "Esto no va bien" → Reportar → motivo (+ texto) → Enviar → "¿Bloquear también?" → confirmación.
**Bloqueo:** ⋯ → Bloquear → confirmar → desaparece de mapa/lista; sintonías, intereses y coincidencias entre ambos terminados.
**Registro (F44):** fecha de nacimiento → (≥18) términos y privacidad → crear cuenta; (<18) pantalla de rechazo.
**Moderación humana (interna):** cola de reportes → ver contenido instantáneo + historial → decisión → notificar al afectado.

**Pantallas:** interruptor y explicación de fantasma; aviso de seguridad de encuentro; hoja de reporte (también desde coincidencia); usuarios bloqueados; pantalla de contenido en revisión; fecha de nacimiento; términos y privacidad; herramienta interna de moderación (fuera de la app).

**Estados:** mood activo, oculto por fantasma, oculto por revisión, frase rechazada por moderación, usuario suspendido o baneado.

## 7. Reglas de negocio y casos límite
- Bloquear a alguien a quien sintonizo o que sintoniza conmigo cierra la sintonía con el aviso genérico "La conexión terminó"; bloquear en una coincidencia la termina (el otro ve "Esta coincidencia ya no está disponible").
- Si el usuario en modo fantasma es reportado, el reporte aplica igual; los moderadores ven su identidad real, nunca el dueño ni otros usuarios.
- Quien sintoniza en fantasma cuenta en el contador del dueño; nunca se muestran nombres ni horas.
- Enviar muchos intereses permite sondear quién se interesó por mí; mitigado con los límites de F35 §5.3 y la exigencia de compatibilidad y radio (R14).
- Un usuario baneado no puede volver a registrarse con la misma cuenta de Apple (identificador de Sign in with Apple).
- Cambiar la fecha de nacimiento tras el registro no está permitido; si hay duda de edad, se gestiona por soporte.
- Un mood oculto por reportes no se puede editar hasta que se resuelva; sí puede despublicarse. Una persona excluida de F35 por reincidencia sigue pudiendo usar la compañía y sintonizar.
- Los usuarios sin ubicación autorizada no aparecen ni ven a nadie (F04).

## 8. Datos
- `User.ghostMode` (bool), `User.birthDate` (solo para validar; se guarda como mayoría de edad `isAdult` y año de nacimiento, no fecha exacta ❓), `User.termsAcceptedVersion`, `User.termsAcceptedAt`, `User.status` (activo | suspendido | baneado).
- `Block`: `blockerId`, `blockedId`, `createdAt`.
- `Report`: `id`, `reporterId`, `targetType` (user|mood), `targetId`, `matchId?`, `snapshot`, `reason`, `text`, `status` (abierto | resuelto), `createdAt`.
- `ModerationDecision`: `reportId` o `contentId`, `moderatorId`, `action`, `reason`, `createdAt`.
- `User.f35ExcludedUntil` (exclusión por reincidencia, F35).
- Los contactos de F35 (`Contact`) son datos sensibles: cifrados a nivel de campo (ver `transversal/privacidad-permisos.md`).
- La celda de ubicación se guarda en `Presence` efímera con TTL de 1 hora (D-022).

## 9. Permisos, privacidad y seguridad
- Ubicación "al usar la app" con **precisión exacta** (necesaria para la celda H3 res. 10, D-039); el servidor solo recibe la celda; nunca en segundo plano.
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
- [ ] Dado el modo fantasma activo, cuando sintonizo con un mood, entonces el dueño solo ve que su contador sube, sin lista ni nombre.
- [ ] Dado que activo el modo fantasma con una sintonía existente, entonces la sintonía sigue activa.
- [ ] Dado el modo fantasma activo, cuando intento elegir "Abierto a conocer" o enviar interés, entonces se me indica que debo desactivar el fantasma.
- [ ] Dado que estoy en `open` y activo el fantasma, entonces paso a `company`, mis intereses pendientes se retiran y mis coincidencias existentes se conservan.
- [ ] Dado el modo fantasma activo, entonces no cuento en la compañía de nadie.
- [ ] Dado que un usuario consulta usuarios cercanos, entonces la respuesta nunca contiene coordenadas, solo tramos de distancia.
- [ ] Dado el tráfico de la app, entonces ninguna petición contiene latitud/longitud exactas.
- [ ] Dado que reporto un mood, entonces se crea un reporte con instantánea del contenido y se me ofrece bloquear.
- [ ] Dado que bloqueo a un usuario, entonces ninguno de los dos ve al otro en mapa/lista y las sintonías, intereses y coincidencias entre ambos terminan.
- [ ] Dado que un usuario bloqueado intenta sintonizar o mostrarme interés, entonces no puede (no aparezco en su descubrimiento).
- [ ] Dada una coincidencia, cuando pulso "Esto no va bien" → bloquear, entonces termina para ambos y el otro no recibe aviso del motivo.
- [ ] Dada una coincidencia, cuando reporto, entonces el reporte lleva el `matchId` y se me ofrece bloquear.
- [ ] Dado que una persona acumula el umbral de reportes aceptados, entonces queda excluida de interés y coincidencia sin otras sanciones, y conserva la compañía y la sintonía.
- [ ] Dada la primera activación de "Abierto a conocer" y la elección de "Quedar", entonces se muestra el aviso de seguridad.
- [ ] Dado un mood con 3 reportes de usuarios distintos, entonces se oculta y el dueño ve "Tu mood está en revisión".
- [ ] Dado un mood con 2 reportes del mismo usuario, entonces cuenta como 1.
- [ ] Dada una frase con términos prohibidos, cuando intento publicar, entonces se rechaza, se informa y el resto del mood puede publicarse sin ella.
- [ ] Dado un avatar explícito, cuando intento subirlo, entonces se rechaza.
- [ ] Dado un registro con fecha de nacimiento que da 17 años, entonces se rechaza y no se crea cuenta.
- [ ] Dado el registro, cuando no acepto los términos, entonces no puedo crear la cuenta.
- [ ] Dado que borro mi cuenta, entonces mi mood, contactos, intereses, coincidencias y vínculos se eliminan.
- [ ] Dado un usuario baneado, cuando intenta publicar, entonces se le impide y se le indica cómo apelar.

## 12. Dependencias
F01 (cuenta, Sign in with Apple), F04 (permisos), F05 (borrado de cuenta), F10 (editor, moderación RF-12), F20–F22 (descubrimiento y compañía), F30 (sintonizar), F35 (interés, coincidencia, encuentro), F51 (notificaciones), F60 (backend), F62 (allowlist de beta). Herramienta interna de moderación (cola de reportes) necesaria para operar la beta.

## 13. Métricas
- % de usuarios con modo fantasma activo.
- Reportes por 1000 usuarios activos y tiempo mediano de resolución.
- % de contenido rechazado por moderación automática y falsos positivos detectados en revisión.
- Bloqueos por usuario.
- Reportes por coincidencia y personas excluidas de F35 por reincidencia.
- Registros rechazados por edad.

## 14. Preguntas resueltas y abiertas
**Resueltas (D-023):**
- ✅ Fantasma: ver y sintonizar sin ser visto; incompatible con `open` (D-040); mantiene sintonías existentes.
- ✅ Bloqueo: invisibilidad mutua; termina sintonías, intereses y coincidencias.
- ✅ Sin expulsar, veto de 24 h ni anónimo en conexiones (D-040).
- ✅ Edad mínima 18+.
- ✅ Ocultación automática tras 3 reportes distintos; revisión humana posterior.

**Abiertas:**
- ❓ **Proveedor de moderación automática** (texto/imágenes): servicio gestionado de terceros vs. API de visión del proveedor cloud vs. modelo propio. Evaluar coste, latencia y retención de imágenes al diseñar el backend (F60).
- ✅ **Umbral de reincidencia sobre F35** (RF-21b): 3 reportes aceptados de personas distintas en 30 días (D-040).
- ❓ **Revisión legal y política de Apple para apps de encuentros / calificación por edad** (RF-38): pendiente antes de lanzar públicamente.
- ❓ **Almacenar fecha de nacimiento completa vs. solo mayoría de edad:** minimizar datos (recomendado: solo `isAdult` y año) frente a necesidad legal de demostrar verificación.
- ❓ **Quién modera en beta:** el equipo de desarrollo con herramienta interna mínima (cola en panel simple).
- ❓ **Apelaciones:** por correo en v1; flujo in-app en versión posterior.
- ❓ **Verificación de edad más allá de declararla:** v1 solo declaración; evaluar verificación (p. ej. por Apple) si App Review lo exige.

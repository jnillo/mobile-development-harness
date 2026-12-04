# F30 — Sintonizar con un mood (nivel 1)

- **IDs:** F30 sintonizar · F31 dejar de sintonizar · F32 reproducción de la música · F33 contador de quien sintoniza · F34 tiempo real
- **Estado:** Borrador · reescrito por **D-040** (sustituye a "Conexión en directo" con Invitado/Match)
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04
- **Versión anterior:** Invitado/Match, lista de conectados, anónimo y expulsar están en el commit `e6eed63` y pasan a backlog (`product/backlog-v2.md`).

## 1. Objetivo
Permitir que un usuario **sintonice** con el mood de otra persona cercana: ve su vibra y su frase, escucha su música y recibe sus cambios en directo. Es **asimétrico y sin presión**: el dueño sabe cuántas personas sintonizan con él, no quiénes. Es el nivel 1 de la escalera (D-040); el nivel 2 (querer conocerse) es F35.

## 2. Historias de usuario
- Como usuario, quiero sintonizar con alguien cercano para vivir su ambiente (color y música) sin tener que hablar con nadie.
- Como usuario que sintoniza, quiero ver sus cambios al instante y dejar de sintonizar cuando quiera.
- Como dueño de un mood, quiero saber **cuánta gente** sintoniza conmigo, sin que me llegue una lista de desconocidos.

## 3. Alcance
**Incluye:** iniciar y terminar la sintonía; sincronización en tiempo real de vibra, frase y música; control de la música sincronizada; contador agregado; desconexión automática.
**No incluye:** conocerse (F35); chat o reacciones; sintonizar con varias personas a la vez (D-006); sincronización al segundo (D-008); mood propio que copia al otro (Match espejo, backlog); lista de quien sintoniza, expulsar y modo anónimo (backlog); negocios (v2).

## 4. Decisiones que fundamentan este PRD
| Decisión | Efecto |
|---|---|
| D-001 | Sintonizar = sincronizarse en directo con el mood de otro. |
| D-006 | Máximo **una** sintonía a la vez. |
| D-008/D-009/D-035 | Música con Spotify (App Remote) a ritmo propio; sin Spotify se ve pero no se oye. |
| D-016 | Solo se **inicia** dentro del radio; una vez iniciada se mantiene aunque me aleje. |
| **D-040** | Mi mood **no cambia** al sintonizar. El dueño ve **solo el contador**, nunca la lista. No hay expulsión ni modo anónimo: sin lista, no hacen falta. |

## 5. Reglas de la sintonía
1. **Proximidad:** iniciar exige estar dentro del radio del mood (mismo criterio de celdas que F20); mantenerla no exige ubicación continua.
2. **Qué se sincroniza:** vibra (color), frase y música del mood al que sintonizo.
3. **Mi mood no se modifica.** La pantalla se tiñe con el color de su vibra solo mientras sintonizo; al terminar vuelve a mi vista normal. No hay copia ni restauración.
4. **Música:** al sintonizar suena su playlist o "ahora suena" en mi Spotify (App Remote primero, D-035). Si cambia, mi reproducción cambia con un aviso; puedo **silenciar** la sincronización sin dejar de sintonizar. Al terminar, se detiene.
5. **Privacidad del dueño:** recibe un contador agregado (`listenersCount`). No hay lista ni nombres ni "alguien se ha conectado".
6. **Fantasma:** un usuario en modo fantasma puede sintonizar; cuenta en el contador del dueño como cualquier otro.

## 6. Requisitos funcionales
**F30 — Sintonizar**
- **RF-01:** El detalle de un mood (F20) tiene el botón **Sintonizar**.
- **RF-02:** Activo solo si el usuario está dentro del radio y el mood sigue publicado; si no, se explica el motivo.
- **RF-03:** Si ya sintonizo con otra persona, se pide confirmación y la anterior se cierra.
- **RF-04:** No se puede sintonizar con uno mismo ni con quien me ha bloqueado (o a quien he bloqueado).
- **RF-05:** Al sintonizar, el servidor registra la conexión y el cliente recibe el estado del mood por WebSocket.
- **RF-06:** La primera vez se muestra un aviso: "La persona sabrá que alguien sintoniza, no que eres tú".

**F31 — Dejar de sintonizar**
- **RF-07:** Mientras sintonizo, la vista "Mood conectado" tiene siempre un botón **Dejar de sintonizar**; se puede minimizar a una mini-barra (contrato §15).
- **RF-08:** Al terminar, se restaura mi vista normal y se detiene la música de ese mood.
- **RF-09:** Terminación **automática** cuando: el dueño despublica (aviso "El mood ya no está disponible"), borra la cuenta, me bloquea o es suspendido/baneado, o yo cierro sesión o borro la cuenta. Salvo despublicación, el texto es el genérico **"La conexión terminó"**.
- **RF-10:** Con la app cerrada o suspendida la sintonía **se conserva 15 min sin socket**; pasado el plazo termina (`lost`) con el aviso genérico.

**F32 — Música**
- **RF-11:** Con Spotify conectado y Premium, la música del mood empieza al sintonizar (App Remote; abre Spotify si estaba cerrado).
- **RF-12:** Si el dueño cambia de música, la mía cambia con aviso; el cambio se limita a **uno cada 10 s**.
- **RF-13:** Puedo silenciar/activar la música sincronizada sin salir de la sintonía.
- **RF-14:** Sin Spotify o sin poder reproducir, veo título, carátula y artista con un aviso y acceso para conectar; el resto funciona (D-009).
- **RF-15:** Si el mood no tiene música, no suena nada. Mi reproducción previa se sustituye y al terminar se detiene sin restaurar lo anterior.

**F33 — Contador**
- **RF-16:** El dueño ve en "Mi mood" cuántas personas sintonizan **en este momento** ("3 personas sintonizan contigo").
- **RF-17:** Quien sintoniza ve también ese número. Nadie ve nombres.
- **RF-18:** El contador se actualiza en tiempo real (`mood.counter`, también a quien está observando).

**F34 — Tiempo real**
- **RF-19:** Los cambios del dueño (vibra, frase, música) llegan en **< 2 s** (P95).
- **RF-20:** Sin red: "Reconectando…", último estado conservado, reintentos con espera creciente; al volver, se sincroniza el estado actual (REST es la fuente de verdad tras reconectar).
- **RF-21:** Si no se restablece en 60 s se informa y se puede reintentar o dejar de sintonizar.

## 7. Flujos y pantallas
**Flujo feliz:** Cerca (mapa/lista) → detalle del mood → **Sintonizar** → "Mood conectado" (teñido con su vibra, frase, música, número de personas) → cambios en vivo → **Dejar de sintonizar** → vista normal.
**Alternativos:** fuera de radio; cambio de sintonía con confirmación; el dueño despublica; sin Spotify; sin red.
**Pantallas:** detalle (F20), Mood conectado (+ mini-barra), avisos de estado. **Desaparecen:** elegir Invitado/Match, lista de conectados, expulsar.
**Estados:** sin sintonía, conectando, sintonizando, reconectando, finalizada (con motivo).

## 8. Reglas de negocio y casos límite
- Sintonizar no revela nada del que sintoniza más allá del número.
- Si el dueño pasa a modo fantasma, las sintonías existentes se mantienen y nadie nuevo puede iniciarla.
- Un usuario solo en un dispositivo a la vez; el segundo desplaza al primero.
- Sin límite de personas sintonizando por mood; objetivo de diseño: cientos con la latencia indicada.
- Un bloqueo posterior termina la sintonía con "La conexión terminó".
- Los límites de ritmo y el veto de 24 h por expulsiones **ya no existen** (no hay expulsión).

## 9. Datos
Entidad `Connection`: `id`, `listenerId`, `ownerId`, `startedAt`, `endedAt`, `endReason` (`user | owner_unpublished | owner_deleted | blocked | lost | revoked | banned | replaced`), `musicSyncEnabled`. Índices: una conexión activa por usuario; conexiones activas por mood (para el contador). Desaparecen `mode`, `previousMoodSnapshotId`, `anonymous` y el motivo `expelled`.

## 10. Permisos, privacidad y seguridad
Ubicación solo al iniciar. El dueño nunca ve ubicación ni identidad de quien sintoniza. Los bloqueos impiden iniciar y mantener. Spotify: permisos mínimos (F15).

## 11. Requisitos no funcionales
Latencia < 2 s (P95); sin ubicación continua; consumo de batería controlado; accesibilidad (cambios de tema con contraste, avisos con VoiceOver).

## 12. Criterios de aceptación
- [ ] Dado un mood dentro del radio, cuando pulso Sintonizar, veo su vibra, frase y número de personas, y mi mood publicado no cambia.
- [ ] Dado que sintonizo y el dueño cambia de vibra, mi pantalla cambia de color en < 2 s.
- [ ] Dado que sintonizo y el dueño cambia de música, mi reproducción cambia con un aviso.
- [ ] Dado que silencio la música sincronizada, la sintonía sigue y la música deja de sonar.
- [ ] Dado que pulso Dejar de sintonizar, vuelvo a mi vista normal y la música se detiene.
- [ ] Dado que el dueño abre "Mi mood", ve cuántas personas sintonizan, pero ninguna lista de nombres.
- [ ] Dado que sintonizo estando en modo fantasma, cuento en su contador y no aparezco en ninguna lista.
- [ ] Dado un mood fuera del radio, el botón está desactivado con explicación.
- [ ] Dado que me alejo, la sintonía continúa.
- [ ] Dado que el dueño despublica, recibo "El mood ya no está disponible" y vuelvo a la vista normal.
- [ ] Dado que el dueño me bloquea, la sintonía termina con "La conexión terminó".
- [ ] Dado que sintonizo con otra persona, se pide confirmación y la primera sintonía se cierra.
- [ ] Dado que no tengo Spotify, veo título, carátula y artista y no se reproduce audio.
- [ ] Dado que pierdo la red, veo "Reconectando…" y al volver mi vista refleja el estado actual.
- [ ] Dado que cierro y reabro la app dentro de 15 min, sigo sintonizando.

## 13. Dependencias
F01, F10, F15, F20, F40 (fantasma, bloqueo), F60 (WebSocket).

## 14. Métricas
% de usuarios que sintonizan al menos una vez en la primera semana; duración mediana; % con música reproducida vs. "ver pero no oír"; latencia P50/P95; % de sintonías que llevan a un interés (F35).

## 15. Preguntas resueltas y abiertas
**Resueltas (D-040):** contador sin lista; sin Match espejo, sin anónimo, sin expulsión; mi mood no cambia al sintonizar.
**Abiertas (heredadas):** comportamiento de la música con pantalla bloqueada/segundo plano y con cuenta Free (spike D-035: A3, C3); escala del tiempo real.

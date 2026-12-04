# F20–F22 — Descubrimiento de moods cercanos y compañía

- **IDs:** F20 mapa de personas cercanas · F21 lista de cercanos · F22 detalle de un mood · **F20-C compañía (nivel 0)**
- **Estado:** Borrador · actualizado por **D-040**
- **Prioridad v1:** Must (todas)
- **Última actualización:** 2026-12-04 (D-042: motivos de no elegibilidad con precedencia, grupo = hoja con lista, `Presence.userId`, `nearby_seen`)
- **Versión anterior:** la versión con título, imágenes, vídeo, Invitado/Match y similitud por color está en el commit `e6eed63` (`product/backlog-v2.md`).

## 1. Objetivo
Que un usuario **sienta compañía** (cuánta gente cercana está en un mood parecido, nivel 0), vea **qué moods hay a su alrededor** (mapa y lista), entienda de un vistazo cómo es cada uno (vibra, frase, música, apertura, compatibilidad) y pueda **abrir su detalle** para sintonizar (F30) o, si procede, mostrar interés (F35), sin comprometer la ubicación exacta de nadie.

## 2. Historias de usuario
- Como usuario, quiero ver en un mapa los moods de las personas cercanas para sentir el ambiente del sitio donde estoy.
- Como usuario, quiero una lista ordenada por cercanía como alternativa al mapa.
- Como usuario, quiero saber cuántas personas cerca de mí sienten algo parecido a lo mío, aunque no vea quiénes son.
- Como usuario, quiero abrir el detalle de un mood y verlo antes de sintonizar.
- Como usuario, quiero estar seguro de que nadie ve mi posición exacta.

## 3. Alcance
**Incluye:** **compañía** (nivel 0, resumen agregado); mapa y lista de moods cercanos; tarjeta resumen; detalle de un mood; estados vacíos y de error; protección de la ubicación mediante celdas; acciones desde el detalle (**Sintonizar** F30, **Me apetece conocerte** F35, reportar, bloquear).
**No incluye (backlog v2, D-040):** radio configurable; moods similares por color/título (ΔE2000 + Jaccard); filtros avanzados; imágenes, texto largo y vídeo en el detalle; mood agregado de un lugar y negocios (v2); modo fantasma y su configuración (F40); mensajería.

## 4. Decisiones que fundamentan este PRD
| Decisión | Efecto |
|---|---|
| D-002 | El mood es público para quien esté cerca y persiste. |
| D-004 | Solo personas en v1. |
| D-015 (superada por D-040) | Ya no hay título; el resumen visible es la **vibra** (color + icono) y la **frase** opcional. |
| D-017/D-018 (retiradas por D-040) | Ya no hay Invitado ni Match espejo; el detalle ofrece Sintonizar (F30). |
| D-021 | Radio fijo de 500 m, celdas aproximadas, lista por cercanía sin tiempo real. |
| D-039 | Celdas H3 res. 10, anillos ≤1/2/3–4 = 150/300/500 m, `center` difuminado, presencia con latido cada 30 min. |
| **D-040** | Nivel 0 **Compañía** como recompensa central; tarjeta y detalle sin imágenes ni texto largo; compatibilidad por vibra/familia. |

## 5. Reglas (D-021, D-039, D-040)
0. **Nivel 0 · Compañía.** Encima del mapa y de la lista hay un **resumen agregado**: "**N personas cerca sienten algo parecido; M exactamente igual**" (con N = 1: "**Alguien cerca siente algo parecido**", singular). M = personas cercanas con mi misma `vibe`; N = personas cercanas de mi misma `family` (incluye a las M). Reglas: solo cuenta a quien aparecería en el mapa (mood publicado, presencia vigente, sin bloqueo, **sin modo fantasma**) y **excluye al propio usuario**; no se muestran cuentas ni nombres de personas concretas; requiere que yo tenga mood publicado (si no, se invita a publicar uno). Sin nadie: mensaje de estado vacío ("Ahora mismo no hay nadie cerca con un mood parecido; tu mood sigue visible para quien llegue"). **Decidido:** sin umbral mínimo (no se muestran nombres ni posiciones). **API:** viene en `GET /v1/nearby` como `companionship {same, similar}` con `similar` = misma familia y distinta vibra (excluyente); la interfaz calcula N = `same` + `similar` y M = `same`. **"Mi mood"** muestra la compañía reutilizando la misma respuesta de `GET /v1/nearby` (no hay endpoint propio).
1. **Radio fijo de 500 m** en v1 (no hay radio configurable, D-040).
2. **Ubicación en celdas aproximadas:** el mundo se divide en celdas H3 de resolución 10 (~66 m de arista, centros a ~115 m, D-039); cada persona se muestra en el **centro de su celda** (la API lo devuelve como `center`), nunca en su punto exacto. La distancia se muestra por **tramos** ("menos de 150 m", "300–500 m"), nunca en metros exactos.
3. **Tarjeta de cada persona** (mapa y lista): **vibra (color + icono)**, avatar y nombre, **frase** (truncada), indicador de música, **apertura** (icono "abierto a conocer" si `open`), **compatibilidad** con mi mood ("Mismo mood" / "Mood parecido"; nada si no es compatible o no tengo mood) y tramo de distancia. Sin imágenes, texto largo, vídeo ni contador de quien sintoniza (ese número solo lo ve el dueño, F30). **Que aparezca una persona en `/nearby` queda registrado como `nearby_seen` de la sesión**: es el requisito para enviar interés, sintonizar o reportar (F35 RF-14, F40).
4. **Lista ordenada por compatibilidad y luego por tramo de distancia:** primero "Mismo mood", después "Mood parecido", después el resto; dentro de cada grupo, por tramo de distancia y, dentro del tramo, **orden aleatorio estable por sesión** (anti-triangulación, F40 RF-11). Se actualiza al abrir y con "tirar para actualizar"; no hay actualización en vivo.
5. **Quién aparece:** solo usuarios con un mood **publicado**, visibles (no en modo fantasma), no bloqueados por mí ni que me hayan bloqueado, **sin `hiddenByReports`** (mood oculto por reportes) y con **presencia vigente** (caduca a 1 h sin latido; el cliente reenvía la celda cada 30 min en primer plano, D-039; ver 7).

## 6. Requisitos funcionales
**F20 — Mapa**
- **RF-01:** La pestaña principal muestra un mapa centrado en mi posición aproximada con un círculo de 500 m.
- **RF-02:** Cada persona cercana se representa con un **marcador** con su avatar, teñido con el color de su vibra e incluyendo su **icono** (el color no es la única señal).
- **RF-03:** Al tocar un marcador se abre directamente el **detalle** como hoja inferior (F22, detent medio); la tarjeta (regla 3) es la de la lista.
- **RF-04:** Si varias personas comparten celda (mismo `center`), se **agrupan** en un marcador con número. **Como el zoom mínimo (RF-06) no puede separarlas, tocar el grupo abre una hoja con la lista de esas personas** (la tarjeta de la regla 3 de cada una); tocar una abre su detalle.
- **RF-05:** Mi propio marcador se muestra con mi mood y un distintivo, en el **centro de mi celda**, rotulado **"Mi posición aproximada"** (VoiceOver y etiqueta del marcador), nunca en mi punto exacto; si estoy en modo fantasma, se indica que **no soy visible**.
- **RF-06:** El mapa limita el zoom: la **distancia mínima de cámara es 250 m** (`MKMapView.CameraZoomRange(minCenterCoordinateDistance: 250)`), que deja visible como mínimo unas 2 celdas de ancho (centros a ~115 m) y evita sugerir posiciones más finas que la celda; el zoom máximo muestra el círculo de 500 m completo.
- **RF-07:** Se muestra un máximo de **100 personas** (las más cercanas) para controlar coste y legibilidad.

**F21 — Lista**
- **RF-08:** Existe un modo lista (alternable con el mapa) que muestra las mismas personas con la tarjeta de la regla 3.
- **RF-09:** Orden por compatibilidad y luego por tramo de distancia (regla 4); "tirar para actualizar" refresca mapa y lista.
- **RF-10:** Estado vacío: "No hay moods cerca ahora" con acciones: publicar mi mood, invitar a alguien, reintentar. El resumen de compañía muestra su propio estado vacío (regla 0).
- **RF-10b (compañía):** El resumen de compañía (regla 0) se muestra sobre el mapa y la lista, se recalcula al abrir y con "tirar para actualizar", y es accesible por VoiceOver ("12 personas cerca sienten algo parecido; 3 exactamente igual").
- **RF-11:** La lista es accesible por VoiceOver y ofrece el mismo contenido que el mapa.

**F22 — Detalle**
- **RF-12:** El detalle muestra: nombre y avatar, **vibra (color + icono)** con el fondo teñido, **frase** completa, música (carátula y nombre de la playlist o de la canción compartida; **sin "canción" suelta cuando la música es una playlist**, porque no se leen las pistas de playlists ajenas; sin audio), **apertura** y **compatibilidad** ("Mismo mood" / "Mood parecido"). **No** muestra imágenes, texto largo, vídeo, lista ni **contador** de quien sintoniza (solo lo ve el dueño, F30). Si ya envié un interés a esa persona, muestra **mi interés vigente** ("Interés enviado", `myInterest {id}`, con opción de retirarlo, sin cuenta atrás, F35 RF-03); si no puedo enviarlo por una causa **solo mía o de nuestra relación ya conocida**, indica el **motivo de no elegibilidad** según la tabla de RF-12b. **Nunca** indica que la otra persona no está abierta o es incompatible (F35 RF-13): en ese caso el botón simplemente no aparece. El cliente **nunca recibe** `target_not_open` ni `not_compatible` como motivo; el interés enviado **no trae `expiresAt`** (sin cuenta atrás) y `myInterest` es `{id}`.
- **RF-12b (D-042, motivo de no elegibilidad → qué se ve):** se evalúa **de arriba abajo y se aplica la primera fila que coincida**; las filas que revelarían el estado de la otra persona ocultan el botón sin texto.

| # | Situación | Qué ve el usuario |
|---|---|---|
| 1 | La otra persona no está abierta, es incompatible, está en fantasma, me ha bloqueado, me ha vetado o tiene su mood oculto, o tiene 3 coincidencias | **Botón oculto, sin texto** (el detalle puede incluso responder `404`: "Este mood ya no está disponible") |
| 2 | Yo estoy sancionado, excluido por reincidencia o con fantasma | Texto propio genérico ("Ahora no puedes conocer gente"); el botón no aparece |
| 3 | Yo no estoy en `open` | Se ofrece "Activa «Abierto a conocer»" |
| 4 | Yo tengo 3 coincidencias activas (`match_limit`) | "Termina una coincidencia para abrir otra" |
| 5 | Cooldown o coincidencia activa con esta persona | "Tienes una espera con esta persona" / "Ya tenéis una coincidencia" |
| 6 | Fuera del radio | Botón desactivado con explicación ("Acércate") |

La precedencia garantiza que ningún texto confirme algo ajeno: si coincide la fila 1, no se muestran las demás.
- **RF-13:** **Ver el detalle no requiere sintonizar:** se ve todo lo anterior; la **música no suena** hasta sintonizar (D-022).
- **RF-14:** Botón **Sintonizar** (F30): se desactiva con explicación si estoy fuera del radio. Si la persona está abierta (`open`), yo también, somos compatibles y se cumple F35 §4, aparece además **Me apetece conocerte** (F35 RF-01); si yo no estoy en `open` se ofrece activarlo (F10).
- **RF-16:** Un menú **···** permite **reportar** o **bloquear** al usuario (F40). El reporte desde un detalle usa **`targetType=user`** (la instantánea incluye la frase y el mood vistos); requiere haber visto a la persona en `/nearby` en la sesión.
- **RF-17:** Si el mood se despublica mientras lo veo, se muestra "Este mood ya no está disponible".
- **RF-18:** El detalle se actualiza en tiempo real mientras está abierto mediante una **suscripción transitoria de observador** (solo `mood.updated` y `mood.unpublished`), que se cierra al salir; no requiere estar sintonizando (D-033, `transversal/contrato-tecnico.md` §6).

**Permisos, ubicación y actualización**
- **RF-19:** La primera vez se pide permiso de ubicación **"al usar la app"** con una explicación clara; sin permiso, la pestaña muestra una pantalla explicativa y acceso a Ajustes.
- **RF-20:** La app envía mi celda al servidor al **abrir la app, al volver a primer plano, cuando cambio de celda y cada 30 min en primer plano (latido, D-039)**; no se usa ubicación en segundo plano en v1. Se pide ubicación **precisa** (hace falta para calcular la celda H3 res. 10).

## 7. Reglas de negocio y casos límite
- **Caducidad por presencia:** una persona solo aparece (y solo cuenta en la compañía) si su presencia se actualizó en la última **hora** (D-022, D-039); pasado ese tiempo desaparece aunque su mood siga publicado. Reabrir la app la hace visible de nuevo.
- **Cómo se evalúa "estar dentro del radio":** el servidor guarda solo la **celda** de cada usuario (no la posición exacta) y compara celdas: **está dentro del radio si `gridDistance ≤ 4`** (anillos H3 res. 10 de 150/300/500 m); el radio efectivo es 500 m ± medio tamaño de celda, y esa tolerancia es la regla de producto.
- Usuarios sin mood publicado no aparecen.
- Un usuario no se ve a sí mismo en la lista ni cuenta en su propia compañía (sí en el mapa, RF-05).
- **Posición falsa (GPS simulado):** el servidor **rechaza cambios de celda imposibles** según la velocidad (p. ej. cientos de kilómetros en pocos minutos) y mantiene la última celda válida (D-022). No se recoge información adicional del dispositivo.
- Sin ubicación disponible o con baja precisión: se informa y se usa la última celda conocida durante un tiempo máximo.
- Si hay más de 100 personas, se muestran las 100 más cercanas y se informa.
- Los bloqueos son bidireccionales: ninguno ve al otro.
- Cambio de zona horaria o viaje: la celda se recalcula; no se guarda historial de posiciones.

## 8. Flujos y pantallas
**Flujo feliz:** abrir app → resumen de compañía + mapa con personas cercanas → tocar marcador → detalle → **Sintonizar** (F30) o **Me apetece conocerte** (F35).
**Alternativo lista:** alternar a lista → tirar para actualizar → tocar persona → detalle.
**Sin permiso de ubicación:** pantalla explicativa → Ajustes → vuelve y carga.
**Sin personas cerca:** estado vacío con acciones y compañía vacía.
**Sin red:** se muestra lo último cargado con un aviso y botón reintentar.
**Pantallas:** (0) Resumen de compañía, (1) Mapa, (2) Lista, (3) Tarjeta resumen, (4) Detalle del mood, (5) Estados vacío/sin permiso/sin red.

## 9. Datos
Entidad `Presence` (efímera, por usuario):
- `userId`, `cellId` (celda aproximada), `updatedAt`. **No hay `visible` ni `entityId`** (D-042): la visibilidad se evalúa al consultar (fantasma, bloqueo, `hiddenByReports`, mood publicado).
- No se almacena latitud/longitud exactas ni historial.
Consulta de cercanos: usuarios con `Presence` vigente, no en fantasma, sin `hiddenByReports`, mood publicado, a ≤ 500 m (anillos ≤ 4), ordenados por tramo de distancia; resultado limitado a 100. **Compañía:** agregado `companionship {same, similar}` calculado en servidor sobre los mismos criterios, excluyendo al solicitante; no devuelve identificadores.

## 10. Privacidad y seguridad
- **Nunca** se expone la posición exacta de nadie ni el historial de posiciones.
- **La celda se calcula en el dispositivo:** el servidor recibe solo el identificador de la celda, nunca latitud ni longitud exactas (D-022).
- Para impedir **triangulación** (mover el dispositivo para deducir posiciones), los tramos de distancia son gruesos y se limita la frecuencia de consultas.
- La compañía devuelve solo cifras: nunca ids, nombres ni posiciones.
- Cumplimiento de privacidad: finalidad clara de la ubicación, política de privacidad y declaración en App Store (R1, R8).
- Los bloqueos y el modo fantasma se aplican en el servidor, no solo en el cliente.

## 11. Requisitos no funcionales
- Carga de mapa y lista en menos de 3 s con buena red.
- Consumo de batería bajo: sin ubicación continua ni en segundo plano.
- Accesibilidad: lista equivalente al mapa, colores con contraste y alternativa no solo cromática, VoiceOver, Dynamic Type.
- Textos en español e inglés.

## 12. Criterios de aceptación
- [ ] Dado que concedí permiso de ubicación, cuando abro la app, entonces veo un mapa con un círculo de 500 m y los moods cercanos.
- [ ] Dado un usuario a 300 m con mood publicado, entonces aparece en mi mapa y en mi lista.
- [ ] Dado un usuario a 800 m, entonces no aparece.
- [ ] Dado un usuario en modo fantasma, entonces no aparece.
- [ ] Dado un usuario que me bloqueó o que bloqueé, entonces no aparece.
- [ ] Dado un usuario sin mood publicado, entonces no aparece.
- [ ] Dado un usuario cuya presencia caducó (> 1 h sin latido), entonces no aparece ni cuenta en la compañía.
- [ ] Dado un cambio de celda imposible por velocidad, entonces el servidor lo rechaza y mantiene la última celda válida.
- [ ] Dada cualquier petición al servidor, entonces no contiene latitud ni longitud exactas.
- [ ] Dado cualquier marcador, entonces su posición es el centro de una celda, no la posición exacta, y la distancia se muestra por tramos.
- [ ] Dadas tres personas en la misma celda, entonces el mapa las agrupa en un marcador con el número 3 y, al tocarlo, abre una hoja con la lista de las tres.
- [ ] Dado el motivo de no elegibilidad, si la otra persona no está abierta, es incompatible o está en fantasma, no aparece botón ni texto; si yo no estoy en `open` o tengo 3 coincidencias, veo el texto propio (precedencia de RF-12b).
- [ ] Dado el detalle de una persona, reportar crea un reporte con `targetType=user`.
- [ ] Dado el modo lista, entonces las personas aparecen ordenadas por compatibilidad ("Mismo mood", "Mood parecido", resto) y, dentro, por tramo de distancia.
- [ ] Dado que hago "tirar para actualizar", entonces se recargan mapa y lista.
- [ ] Dado que abro el detalle de un mood sin sintonizar, entonces veo vibra (color e icono), frase, apertura, compatibilidad y la información de la música sin que esta suene, y ninguna imagen, texto largo ni vídeo.
- [ ] Dado un mood a más de 500 m, entonces el botón Sintonizar está desactivado con una explicación.
- [ ] Dada una persona abierta y compatible, entonces el detalle muestra además "Me apetece conocerte"; si no es compatible, no aparece.
- [ ] Dadas 5 personas cercanas de mi familia, 2 con mi misma vibra, entonces la compañía dice "5 personas cerca sienten algo parecido; 2 exactamente igual", sin nombres; con 1 persona dice "Alguien cerca siente algo parecido".
- [ ] Dado que ya envié un interés a una persona, su detalle muestra "Interés enviado" con opción de retirarlo y, si no puedo enviarlo, el motivo.
- [ ] Dado el mapa, no se puede acercar la cámara por debajo de 250 m y "Mi posición aproximada" es el centro de mi celda.
- [ ] Dada una persona en modo fantasma o yo mismo, entonces no contamos en la compañía.
- [ ] Dado que no hay nadie cerca de mi familia, entonces la compañía muestra su mensaje de estado vacío.
- [ ] Dada cualquier vibra, entonces su marcador y tarjeta llevan icono además de color.
- [ ] Dado que el dueño despublica su mood mientras lo miro, entonces veo "Este mood ya no está disponible".
- [ ] Dado que denegué el permiso de ubicación, entonces veo una pantalla explicativa y el acceso a Ajustes.
- [ ] Dado que no hay nadie cerca, entonces veo el estado vacío con las acciones indicadas.
- [ ] Dado más de 100 personas cercanas, entonces veo las 100 más cercanas.

## 13. Dependencias
F01–F02, F10 (vibras y apertura), F15 (música), F30 (sintonizar), F35 (interés y coincidencia), F40 (fantasma, bloqueo, moderación de la frase), F60 (backend con geoconsultas).

## 14. Métricas
- % de aperturas con al menos un mood cercano visible (densidad).
- % de detalles abiertos que terminan en sintonía o interés.
- Tiempo desde la apertura hasta la primera sintonía.
- % de aperturas con compañía > 0.
- % de usuarios que conceden permiso de ubicación.
- Uso mapa vs. lista.

## 15. Preguntas resueltas y abiertas
**Resueltas (D-022, D-039, D-040):**
- ✅ Caducidad por presencia de **1 hora** con latido cada 30 min.
- ✅ Detalle: todo salvo el audio sin sintonizar.
- ✅ Celdas H3 res. 10 y anillos (D-039); radio fijo 500 m (D-040).
- ✅ La celda se calcula en el dispositivo.
- ✅ Anti-trampas: límite de velocidad entre celdas.

**Resueltas (D-042):** tabla de motivos con precedencia; grupo de celda = hoja con lista; `Presence.userId`; sin `expiresAt` en `myInterest`; `hiddenByReports` excluido de `/nearby`; las horas restantes de coincidencias se redondean hacia arriba (F35).

**Abiertas:**
- ❓ Con el veto de "Cortar sintonías" (F30), si `/nearby` también omite a ese dueño para el oyente vetado o solo `404` al sintonizar: pendiente de confirmar con el contrato; el cliente trata cualquier `404` como "Este mood ya no está disponible".
- ✅ Umbral mínimo de la compañía: **ninguno** (singular con 1 persona). Endpoint: dentro de `GET /v1/nearby` (`companionship`); "Mi mood" lo reutiliza.
- ✅ N incluye a la misma vibra (N = `same` + `similar`, N ⊇ M).
- Notificar al dueño de que alguien abrió su detalle: no existe (solo contador de sintonía, F30).
- ❓ **Densidad en la beta:** con 5 usuarios, el mapa estará casi vacío. Hará falta un modo de prueba o datos simulados en la beta (ver F62).

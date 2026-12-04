# F20–F22 — Descubrimiento de moods cercanos

- **IDs:** F20 mapa de personas cercanas · F21 lista de cercanos · F22 detalle de un mood (con previsualización)
- **Estado:** Borrador
- **Prioridad v1:** Must (las tres)
- **Última actualización:** 2026-12-03

## 1. Objetivo
Que un usuario vea **qué moods hay a su alrededor** (en un mapa y en una lista), entienda de un vistazo cómo es cada uno y pueda **abrir su detalle** para decidir si conectarse, sin comprometer la ubicación exacta de nadie.

## 2. Historias de usuario
- Como usuario, quiero ver en un mapa los moods de las personas cercanas para sentir el ambiente del sitio donde estoy.
- Como usuario, quiero una lista ordenada por cercanía como alternativa al mapa.
- Como usuario, quiero abrir el detalle de un mood y previsualizarlo antes de conectarme.
- Como usuario, quiero estar seguro de que nadie ve mi posición exacta.

## 3. Alcance
**Incluye:** mapa y lista de moods cercanos; tarjeta resumen; detalle y previsualización de un mood; estados vacíos y de error; protección de la ubicación mediante celdas; acciones desde el detalle (conectar, reportar, bloquear).
**No incluye:** radio configurable (F23, Should); búsqueda de similares (F24) y filtros (F25); mood agregado de un lugar y negocios (v2); modo fantasma y su configuración (F40, PRD aparte); mensajería.

## 4. Decisiones que fundamentan este PRD
| Decisión | Efecto |
|---|---|
| D-002 | El mood es público para quien esté cerca y persiste. |
| D-004 | Solo personas en v1. |
| D-015 | El título del mood es el resumen visible. |
| D-017/D-018 | Se distingue Invitado y Match; un mood en match muestra "en match con [nombre]". |
| D-021 (nueva) | Radio fijo de 500 m, celdas aproximadas, tarjeta con cuatro datos, lista por cercanía sin tiempo real. |

## 5. Reglas (D-021)
1. **Radio fijo de 500 m** en v1 (F23 lo hace configurable más adelante).
2. **Ubicación en celdas aproximadas:** el mundo se divide en celdas H3 de unos **120 m** (resolución 10, D-039); cada persona se muestra en el **centro de su celda** (la API lo devuelve como `center`), nunca en su punto exacto. La distancia se muestra por **tramos** ("menos de 150 m", "300–500 m"), nunca en metros exactos.
3. **Tarjeta de cada persona** (mapa y lista): color principal del mood y avatar, título del mood, nombre y tramo de distancia, indicador de música y número de conectados.
4. **Lista ordenada por cercanía** (tramo de distancia y, dentro del tramo, **orden aleatorio estable por sesión** (anti-triangulación, F40 RF-11)). Se actualiza al abrir y con "tirar para actualizar"; no hay actualización en vivo.
5. **Quién aparece:** solo usuarios con un mood **publicado**, visibles (no en modo fantasma), no bloqueados por mí ni que me hayan bloqueado, y con ubicación **reciente**, de menos de **1 hora** (ver 7).

## 6. Requisitos funcionales
**F20 — Mapa**
- **RF-01:** La pestaña principal muestra un mapa centrado en mi posición aproximada con un círculo de 500 m.
- **RF-02:** Cada persona cercana se representa con un **marcador** con su avatar y teñido con el color principal de su mood.
- **RF-03:** Al tocar un marcador se abre directamente el **detalle** como hoja inferior (F22, detent medio); la tarjeta con título, nombre, tramo, música y conectados es la de la lista.
- **RF-04:** Si varias personas comparten celda, se **agrupan** en un marcador con número; al tocarlo se acerca el mapa; no hay zoom más fino que una celda (límite de cámara de MapKit).
- **RF-05:** Mi propio marcador se muestra con mi mood y un distintivo; si estoy en modo fantasma, se indica que **no soy visible**.
- **RF-06:** El mapa no permite acercarse más allá del nivel que revele posiciones más finas que la celda.
- **RF-07:** Se muestra un máximo de **100 personas** (las más cercanas) para controlar coste y legibilidad.

**F21 — Lista**
- **RF-08:** Existe un modo lista (alternable con el mapa) que muestra las mismas personas con la tarjeta de la regla 3.
- **RF-09:** Orden por cercanía (regla 4); "tirar para actualizar" refresca mapa y lista.
- **RF-10:** Estado vacío: "No hay moods cerca ahora" con acciones: publicar mi mood, invitar a alguien, reintentar.
- **RF-11:** La lista es accesible por VoiceOver y ofrece el mismo contenido que el mapa.

**F22 — Detalle y previsualización**
- **RF-12:** El detalle muestra: título, nombre y avatar, colores (fondo teñido), texto, carrusel de imágenes, vídeo de YouTube (**miniatura con botón de reproducir; el reproductor solo estando conectado**, D-033), música (carátula, nombre, canción) y número de conectados.
- **RF-13:** **Previsualizar es posible sin conectarse:** se ve todo el contenido (título, colores, texto, imágenes, miniatura del vídeo e información de la música); la **música no suena** hasta conectarse (D-022).
- **RF-14:** El botón **Conectarme** ofrece "Entrar como invitado" o "Hacer match" (F30). Se desactiva con explicación si estoy fuera del radio o el mood está en match (solo el match).
- **RF-15:** Si el mood está en match, muestra "en match con [nombre]" (F30, RF-27).
- **RF-16:** Un menú **···** permite **reportar** el mood o **bloquear** al usuario (F42).
- **RF-17:** Si el mood se despublica mientras lo veo, se muestra "Este mood ya no está disponible".
- **RF-18:** El detalle se actualiza en tiempo real mientras está abierto mediante una **suscripción transitoria de observador** (solo `mood.updated` y `mood.unpublished`), que se cierra al salir; no requiere estar conectado (D-033, `transversal/contrato-tecnico.md` §6).

**Permisos, ubicación y actualización**
- **RF-19:** La primera vez se pide permiso de ubicación **"al usar la app"** con una explicación clara; sin permiso, la pestaña muestra una pantalla explicativa y acceso a Ajustes.
- **RF-20:** La app envía mi celda al servidor al **abrir la app, al volver a primer plano y cuando cambio de celda con la app abierta**; no se usa ubicación en segundo plano en v1.

## 7. Reglas de negocio y casos límite
- **Frescura:** una persona solo aparece si su celda se actualizó en la última **hora** (D-022); pasado ese tiempo desaparece del mapa aunque su mood siga publicado (D-002). Reabrir la app la hace visible de nuevo.
- **Cómo se evalúa "estar dentro del radio":** el servidor guarda solo la **celda** de cada usuario (no la posición exacta) y compara celdas con una tolerancia de una celda; el radio efectivo es 500 m ± tamaño de celda ❓.
- Usuarios sin mood publicado no aparecen.
- Un usuario no se ve a sí mismo en la lista (sí en el mapa, RF-05).
- **Posición falsa (GPS simulado):** el servidor **rechaza cambios de celda imposibles** según la velocidad (p. ej. cientos de kilómetros en pocos minutos) y mantiene la última celda válida (D-022). No se recoge información adicional del dispositivo.
- Sin ubicación disponible o con baja precisión: se informa y se usa la última celda conocida durante un tiempo máximo.
- Si hay más de 100 personas, se muestran las 100 más cercanas y se informa.
- Los bloqueos son bidireccionales: ninguno ve al otro.
- Cambio de zona horaria o viaje: la celda se recalcula; no se guarda historial de posiciones.

## 8. Flujos y pantallas
**Flujo feliz:** abrir app → mapa con personas cercanas → tocar marcador → tarjeta → detalle → previsualizar → **Conectarme** (F30).
**Alternativo lista:** alternar a lista → tirar para actualizar → tocar persona → detalle.
**Sin permiso de ubicación:** pantalla explicativa → Ajustes → vuelve y carga.
**Sin personas cerca:** estado vacío con acciones.
**Sin red:** se muestra lo último cargado con un aviso y botón reintentar.
**Pantallas:** (1) Mapa, (2) Lista, (3) Tarjeta resumen, (4) Detalle del mood, (5) Estados vacío/sin permiso/sin red.

## 9. Datos
Entidad `Presence` (efímera, por usuario):
- `entityId`, `cellId` (celda aproximada), `updatedAt`, `visible` (según modo fantasma)
- No se almacena latitud/longitud exactas ni historial.
Consulta de cercanos: usuarios con `Presence` reciente, `visible = true`, mood publicado, a ≤ 500 m (por celdas), ordenados por tramo de distancia; resultado limitado a 100.

## 10. Privacidad y seguridad
- **Nunca** se expone la posición exacta de nadie ni el historial de posiciones.
- **La celda se calcula en el dispositivo:** el servidor recibe solo el identificador de la celda, nunca latitud ni longitud exactas (D-022).
- Para impedir **triangulación** (mover el dispositivo para deducir posiciones), los tramos de distancia son gruesos y se limita la frecuencia de consultas.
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
- [ ] Dado un usuario cuya ubicación se actualizó hace más de 1 hora, entonces no aparece.
- [ ] Dado un cambio de celda imposible por velocidad, entonces el servidor lo rechaza y mantiene la última celda válida.
- [ ] Dada cualquier petición al servidor, entonces no contiene latitud ni longitud exactas.
- [ ] Dado cualquier marcador, entonces su posición es el centro de una celda, no la posición exacta, y la distancia se muestra por tramos.
- [ ] Dadas tres personas en la misma celda, entonces el mapa las agrupa en un marcador con el número 3.
- [ ] Dado el modo lista, entonces las personas aparecen ordenadas por tramo de distancia.
- [ ] Dado que hago "tirar para actualizar", entonces se recargan mapa y lista.
- [ ] Dado que abro el detalle de un mood sin conectarme, entonces veo título, colores, texto, imágenes, miniatura del vídeo y la información de la música sin que esta suene.
- [ ] Dado un mood a más de 500 m, entonces el botón Conectarme está desactivado con una explicación.
- [ ] Dado un mood en match, entonces el detalle muestra "en match con [nombre]" y la opción de hacer match está desactivada.
- [ ] Dado que el dueño despublica su mood mientras lo miro, entonces veo "Este mood ya no está disponible".
- [ ] Dado que denegué el permiso de ubicación, entonces veo una pantalla explicativa y el acceso a Ajustes.
- [ ] Dado que no hay nadie cerca, entonces veo el estado vacío con las acciones indicadas.
- [ ] Dado más de 100 personas cercanas, entonces veo las 100 más cercanas.

## 13. Dependencias
F01–F02, F10 (moods), F15 (música), F30–F34 (conexión y tiempo real), F40–F42 (fantasma, difuminado y bloqueo), F43 (moderación), F60 (backend con geoconsultas).

## 14. Métricas
- % de aperturas con al menos un mood cercano visible (densidad).
- % de detalles abiertos que terminan en conexión.
- Tiempo desde la apertura hasta la primera conexión.
- % de usuarios que conceden permiso de ubicación.
- Uso mapa vs. lista.

## 15. Preguntas resueltas y abiertas
**Resueltas (D-022):**
- ✅ Frescura de **1 hora**.
- ✅ Previsualización: todo salvo el audio.
- ✅ La celda se calcula en el dispositivo.
- ✅ Anti-trampas: límite de velocidad entre celdas.

**Abiertas:**
- ❓ **Tamaño de celda** (150 m propuesto) y su relación con el radio de 500 m: afecta al margen de error de "estar dentro del radio". A fijar al diseñar el backend (F60) con pruebas reales.
- ❓ **Cómo se evalúa "dentro del radio"** al conectar con celdas: con tolerancia de una celda. A validar junto al punto anterior.
- ❓ Notificar al dueño de que alguien abrió su detalle: no incluido en v1 (F51 cubre solo conexiones).
- ❓ **Densidad en la beta:** con frescura de 1 hora y solo 5 usuarios, el mapa estará casi vacío. Hará falta un modo de prueba o datos simulados en la beta (ver F62).

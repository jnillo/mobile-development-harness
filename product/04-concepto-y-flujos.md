# 04 — Concepto y flujos del mood (versión inicial)

> Estado: **v0.3 revisado con el usuario** · 2026-12-11 (v0.1: 2026-12-08; v0.2: 2026-12-10) · Basado en el ajuste de D-040 del 2026-12-08 (`02-decisiones.md`) y en `00-vision.md` §2b.
> Solo texto: **sin diseño ni maquetas**. Describe qué hace la persona y qué pasa, no cómo se ve.
> Convenciones: ✅ decidido por el usuario · 🟡 **supuesto mío** para que la descripción sea completa (revisar) · ❓ pregunta abierta.

---

## 1. La idea en tres frases
1. **Crear tu mood es el centro de la app:** como elegir qué ponerte para salir, eliges cómo estás hoy y lo vas completando durante el día. ✅
2. **Primero te vistes, después decides si sales:** el mood nace para ti y luego eliges quién lo ve y cuánto. ✅
3. **Lo que vives se queda contigo:** al terminar, el mood pasa a tus recuerdos privados. ✅

## 2. Vocabulario
| Término | Qué es |
|---|---|
| **Mood** | Lo que te representa hoy. Tiene una **vibra principal** (1 de 12, el ancla), un **color** (el de la vibra por defecto, cambiable) y los **elementos** que vas añadiendo. ✅ |
| **Sesión** | La vida de un mood: empieza al crearlo y termina cuando lo cierras o, como máximo, a las **24 h**. Editar no reinicia el tiempo. ✅ |
| **Elemento** | Algo que añades al mood: canción o lista de Spotify, vídeo (enlace embebido), reflexión, frase, palabra o color. Fotos y vídeos propios: v2. ✅ |
| **Salir con el mood** | Decidir que otras personas lo vean (público y/o redes). ✅ |
| **Nivel de visibilidad** | Cuánto ve alguien: **Completo** (todo el recorrido), **Actual** (vibra + color + banda sonora + lo último publicado), **Solo vibra**, **Solo para mí** (nada). ✅ |
| **Público** | La red por defecto: la gente cercana (500 m, la calle). En el mood eliges **Solo vibra** (por defecto) o **Actual**; nunca Completo. ✅ |
| **Banda sonora** | La última música publicada (canción o lista de Spotify; si es una lista, la lista); ocupa su propio sitio en el mood. Se muestra una sola cosa: el título de la canción o el nombre de la lista, nunca ambos. ✅ |
| **Mis contactos** | Personas de Mood con las que tienes relación (petición aceptada o invitación por enlace). Ser contacto desbloquea la distancia: ver el mood y **sintonizar** a cualquier distancia. ✅ |
| **Redes** | Grupos privados en los que organizas a tus contactos; las creas y nombras tú. Cada red tiene **permisos**: nivel de visibilidad (Actual o Completo) y qué canales ve. ✅ |
| **Mis canales** | Tus vías externas (WhatsApp, Instagram, Telegram, otro) para que te contacten fuera de Mood. ✅ |
| **Recuerdo** | Un mood terminado: privado, con la hora y el contenido (nunca el lugar), sin caducidad, borrable. ✅ |
| **Compañía, sintonizar, interés** | Lo social de la calle, ahora secundario. El interés mutuo crea un contacto (ya no hay coincidencia). ✅ |

## 3. Ciclo de vida del mood
```
[Sin mood] ──crear──▶ [Activo · Solo para mí] ──salir──▶ [Activo · compartido]
                              ▲                                │
                              └──────── volver a "Solo para mí" ┘
[Activo] ──cerrar a mano──▶ ¿Guardar o eliminar? ──▶ [Recuerdo] o [Eliminado]
[Activo] ──24 h──────────▶ [Recuerdo] (automático)
```
- ✅ Un mood nuevo **empieza como "Solo para mí"** (confirmado en las creatividades: "Empieza en Solo para mí").
- ✅ Solo hay **un mood activo** a la vez; para crear otro hay que cerrar el actual.
- ✅ Al terminar (cierre o 24 h): las sintonías terminan y los intereses no mutuos se retiran en silencio. Los contactos no dependen del mood.

---

## 4. Flujos

### F1 · Abrir la app (pantalla de llegada)
- **Sin mood activo:** la llegada invita a **crear tu mood de hoy**. 🟡 También da acceso a los recuerdos.
- **Con mood activo:** la llegada es **tu mood**: vibra, color, el recorrido de elementos, con quién lo compartes y, discreto, el **tiempo que le queda** (solo lo ve el dueño). ✅ Desde aquí: añadir un elemento, editar, salir o cambiar quién lo ve, cerrar.
- **Navegación integrada en el mood, sin pestañas** ✅ (2026-12-11, opción B de las maquetas): la pantalla entera toma el color del mood y arriba flotan iconos: **perfil y ajustes** a un lado; **Cerca**, **Mis contactos** y **Recuerdos** al otro. Abajo, un botón flotante **Añadir**. La llegada es siempre el mood; todo lo demás se abre desde él. ✅ El resumen de visibilidad es un botón que abre "Quién lo ve". **Sin insignia** con el número de contactos activos: esa información se ve al entrar en Mis contactos.
- **Crear el mood = empezar la sesión.** En la llegada solo hay dos caminos: crear (sin mood activo) o continuar (con mood activo). ✅

### F2 · Crear el mood
1. Elegir la **vibra principal** (obligatoria, 1 de 12). ✅
2. El color se pone solo con el de la vibra; se puede **cambiar**. ✅
3. 🟡 Opcional: añadir ya un primer elemento (frase, canción…).
4. Confirmar (**Crear mood**) → el mood queda **activo, "Solo para mí"**, y empieza la cuenta de 24 h. ✅
- **Objetivo: < 10 s desde la pantalla inicial hasta tener el mood creado** (elegir vibra + Crear mood). Añadir elementos o salir con él no cuenta. ✅

### F3 · Añadir un elemento (el streaming del día)
1. Desde tu mood, **añadir** (único punto de entrada para todo, también la música). ✅ (2026-12-11)
   - **Texto:** se abre un editor a pantalla completa con el teclado listo. Un solo campo: la app clasifica sola según lo escrito: una palabra (≤ 30) → **palabra**; ≤ 60 → **frase**; ≤ 500 → **reflexión**. ✅
   - **Multimedia:** música, vídeo y color tienen cada uno su propio flujo adaptado, distinto del de escribir. ✅
     - **Música:** pegar enlace de Spotify (canción o lista) → vista previa (portada, título, artista o nombre de la lista) → poner como banda sonora. 🟡 Fragmento reproducible si Spotify lo permite.
     - **Vídeo:** pegar enlace → vista previa embebida → publicar. Sin texto que lo acompañe en v1. ✅
     - **Color:** elegir color → **cambia el color del mood** y queda en el historial. ✅ Selector: **colores usados recientemente** y **selector libre** (tono, saturación, luminosidad); el fondo cambia en vivo mientras se mueve el selector. Sin tonos predefinidos de la vibra; se puede volver al color de la vibra. Sin restricciones de color en v1; texto e iconos se ajustan solos (claro/oscuro) para mantener el contraste. ✅ (2026-12-11)
2. Completarlo (pegar enlace, escribir…) y **publicarlo en tu mood**.
3. El elemento se suma al recorrido con su **hora**; el mood **evoluciona** con todo lo añadido. ✅
4. Si es música, pasa a ser la **banda sonora** del mood; la anterior queda en el historial. ✅
- ✅ Cada elemento se puede **borrar** mientras el mood está activo.
- ✅ **Sin moderación en v1:** la moderación de textos y enlaces se implementa más adelante (`backlog-v2.md`). ⚠️ Riesgo R2 abierto mientras tanto: depende de reportar y bloquear.
- **Sin límite de elementos** por mood. ✅ **Los textos sí tienen límite de tamaño** ✅; **reflexión ≤ 500 caracteres** ✅ (2026-12-11); **palabra ≤ 30** (una sola palabra) y **frase ≤ 60** ✅.

### F4 · Editar el mood
- Cambiar la **vibra principal** o el **color** en cualquier momento; no reinicia las 24 h. ✅
- ✅ El cambio de vibra queda también en el historial (forma parte de cómo evolucionó el día).
- Quien te sintoniza ve los cambios en directo. ✅ (D-040)

### F5 · Salir con el mood (decidir quién lo ve)
1. Desde tu mood, **salir** o **cambiar quién lo ve**. ✅ (editable en cualquier momento)
2. **Público o "Solo para mí":** se elige en el mood. Si es público, la gente cercana ve **Solo vibra** (por defecto) o **Actual**. ✅
3. **Redes:** elegir qué redes lo ven; ninguna lo ve por defecto. ✅
4. Confirmar. Cada persona ve el **nivel más alto** de las redes en que está (público incluido). ✅
- **El nivel lo fija la red; el mood solo decide la visibilidad.** ✅ (2026-12-10) En cada mood eliges **quién lo ve** (qué redes); cada red decide en sus permisos si ve **Actual** o **Completo**. El mood no cambia el nivel de una red.
- **"Abierto a conocer" sigue siendo una opción del mood** ✅ (2026-12-11, "por ahora"): al salir en público eliges también si hoy estás abierto a conocer gente; solo así puedes enviar y recibir interés en doble ciego (entre no contactos cercanos). No disponible en "Solo para mí".

### F6 · Ver cómo me ven
- ✅ Antes o después de salir, puedo **previsualizar** mi mood tal como lo ve cada nivel (público, cada red).

### F7 · Mis contactos
- **Invitar por enlace** → quien lo abre y acepta queda en contacto. ✅
- **Por interés mutuo en el mapa** → os hacéis contactos directamente (ver F10). ✅
- Estar en contacto **desbloquea la distancia**: un contacto fuera de mis redes ve lo mismo que el público (Solo vibra o Actual), esté cerca o lejos. Todo contacto puede además **sintonizar a distancia**. Las redes dan más nivel (Completo) y acceso a mis canales. ✅ (2026-12-11)
- ✅ Se puede **eliminar** y **bloquear** un contacto.
- **Vías para crear contacto** ✅ (2026-12-11): **invitación por enlace** o **interés mutuo en doble ciego** con alguien cercano en el mapa (ambos con "Abierto a conocer"). **Sin búsqueda por nombre de usuario** en v1. Si el interés no es mutuo, caduca en silencio.

### F8 · Redes
- **Crear una red** (nombre libre, lo elige el usuario) y **añadir contactos**; una persona puede estar en varias. ✅
- **Permisos de la red:** nivel de visibilidad (**Actual** o **Completo**) y **qué canales míos** ve. ✅ (Sintonizar a distancia ya no es permiso de red: lo tiene todo contacto.)
- **Privadas:** nadie sabe en qué redes tuyas está. ✅
- **Sin redes predefinidas ni sugeridas** ✅ (2026-12-11): todas las crea el usuario. No suponemos qué tipo de redes quiere (sugerir "Familia" o "Amigos" puede no encajar con cómo usa la app).

### F9 · Ver el mood de un contacto y contactarle
1. Veo el mood de un contacto con el nivel que **él** me da. ✅
2. Como contacto, puedo **sintonizar a distancia**. ✅
3. **Contactar:** un botón abre el canal externo que me deja ver (WhatsApp, Instagram…); no hay chat. ✅
- **Mis contactos** ✅ (2026-12-11): lista con **dos secciones**: contactos **con mood activo** (con lo que me dejan ver) y **el resto**.
- **Alerta de mood por contacto** ✅ (2026-12-11): en Mis contactos puedo activar, para cada contacto, una alerta con dos opciones: **todo** (cualquier actividad de su mood) o **solo al crear un mood nuevo**. Sirve para estar atento cuando alguien de mi gente tiene actividad. ✅ Solo avisa de lo que ese contacto me deja ver (nada si su mood es "Solo para mí") y el contacto no sabe que tengo la alerta activada.

### F10 · La calle (secundario)
- **Compañía:** cuántas personas cerca sienten algo parecido (por vibra principal). "Solo para mí" no cuenta. ✅
- **Sintonizar** a alguien cercano. ✅
- **Interés en doble ciego**, solo entre **no contactos** cercanos con "Abierto a conocer": si es mutuo, **os hacéis contactos directamente** (ya no hay coincidencia, elección de quedar/canal ni límite de 3). ✅ (2026-12-11)
- 🟡 Sin cambios respecto a F20 y F30 salvo lo anterior. F35 se rehace.

### F11 · Cerrar el mood
- **A mano:** cerrar → elegir **guardar como recuerdo** o **eliminar**. ✅
- **A las 24 h:** pasa a recuerdo **automáticamente**. ✅
- ✅ Cerca del final, un aviso discreto de que el mood está a punto de terminar.
- Tras cerrar, la llegada vuelve al estado "sin mood" (F1). 🟡

### F12 · Recuerdos
- Lista privada de moods terminados, con hora y contenido; **sin lugar**. ✅
- Abrir un recuerdo para ver cómo fue ese día; **borrarlo**. ✅
- ❓ Cómo se consultan (calendario, línea de tiempo…). La estadística del mood es v2. ✅

---


### Foto de perfil ✅ (2026-12-11)
- Hay foto de perfil. En los ajustes del perfil se elige si la ven quienes no son contactos; **por defecto, no**. Sin permiso se muestra el icono de la vibra o las iniciales. Los contactos siempre la ven.
- ✅ El **nombre de usuario** frente a no contactos también se configura en los ajustes del perfil. Por defecto oculto, igual que la foto ✅: sin permiso, quien no es contacto solo ve la vibra y el color.
## 5. Qué ve cada persona
| Quién me mira | Qué ve |
|---|---|
| Yo | Todo |
| Contacto en una o varias de mis redes | El **nivel más alto** de esas redes (público incluido) |
| Contacto fuera de mis redes (cerca o lejos) | El nivel del público elegido en el mood (Solo vibra o Actual), **sin límite de distancia**: ser contacto desbloquea la distancia |
| Desconocido cercano (< 500 m), en el mapa | El nivel del público elegido en el mood: Solo vibra (por defecto) o Actual |
| Desconocido lejano | Nada |
| Cualquiera, con mi mood en "Solo para mí" | Nada (y no cuento en la compañía) |

| Nivel | Vibra | Color | Banda sonora | Último elemento | Recorrido completo (incl. músicas anteriores) |
|---|---|---|---|---|---|
| Completo | ✓ | ✓ | ✓ | ✓ | ✓ |
| Actual | ✓ | ✓ | ✓ | ✓ | — |
| Solo vibra | ✓ | ✓ | — | — | — |
| Solo para mí | — | — | — | — | — |

- **Vista actual:** banda sonora + el último elemento que no sea música; si no hay ninguno, solo la banda sonora. El **historial** (con las publicaciones de música) solo está en la vista completa. ✅
- Nadie salvo el dueño ve el tiempo restante. Quien mira no puede **reaccionar ni responder**. ✅

## 6. Resumen de preguntas abiertas
1. ~~¿"Empezar sesión" y "crear mood" son lo mismo?~~ ✅ Sí: crear = empezar la sesión.
2. ~~¿Mantenemos la meta de crear el mood en < 10 s?~~ ✅ Sí, desde la pantalla inicial hasta el mood creado.
3. ~~¿Límite de elementos y de longitud?~~ ✅ Sin límite de elementos; los textos sí tienen límite (palabra 30, frase 60, reflexión 500 ✅).
4. ~~¿Quién fija el nivel?~~ ✅ La red (Actual o Completo); el mood solo elige la visibilidad.
5. ~~¿Qué pasa con "Abierto a conocer"?~~ ✅ Sigue como opción del mood al salir en público (por ahora).
6. ~~¿Dónde se pide contacto?~~ ✅ Invitación por enlace o interés mutuo en el mapa; sin búsqueda por nombre.
7. ~~¿Redes predefinidas?~~ ✅ No: todas las crea el usuario.
8. ~~¿Dónde veo los moods de mis contactos?~~ ✅ En Mis contactos (con mood activo / resto), con alerta de mood opcional por contacto (todo o solo mood nuevo).
9. ~~¿Cómo llego a lo social?~~ ✅ Iconos flotantes arriba, integrados en el mood; sin pestañas.
10. ~~¿"Solo vibra" incluye el color?~~ ✅ Sí: la vibra se ve con el color elegido por el usuario.
11. ~~Supuestos~~ ✅ Confirmados (2026-12-11): un mood activo a la vez, elementos borrables, vista previa por nivel, aviso de fin, eliminar y bloquear contactos, alertas privadas, cambio de vibra en el historial, botón "Quién lo ve". Moderación: no en v1. Sin insignia de contactos.

**Quedan como supuestos menores 🟡:** acceso a recuerdos desde la llegada sin mood; añadir un primer elemento al crear; tras cerrar, la llegada vuelve a "sin mood"; F20 y F30 sin más cambios.

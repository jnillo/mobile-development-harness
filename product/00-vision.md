# 00 — Visión del producto

> Estado: **v0.4** · Última actualización: 2026-12-08 (ajuste de D-040: el mood es el núcleo) · Alineada con D-001 … D-042 (concepto nuevo en **D-040**; D-041 y D-042 cierran las rondas 3 y 4).
> ⚠️ El ajuste del 2026-12-08 cambia la jerarquía del producto: **primero el mood, después lo social**. Las features, `diseno-ux.md` y `maquetas.md` aún no están alineadas con él (ver §13).

## 1. Nombre
**Mood** (nombre de trabajo, D-028). El nombre comercial se cierra antes del lanzamiento, tras comprobar disponibilidad en App Store y dominios.

## 2. Idea en una frase
Una app para **crear el mood que te representa hoy**, como quien elige qué ponerse para salir, y, **solo si quieres**, llevarlo a lo social: sentir compañía, que alguien sintonice contigo o conocer a personas compatibles, sin recompensa vacía (likes, contadores públicos, seguidores).

## 2b. El mood es el núcleo (ajuste de D-040, 2026-12-08)
- **El mood es como vestirse para salir:** lo primero es elegir el estilo que te representa ese día. En función de él decides después qué hacer: presentarlo a una red o salir a la calle (lo social).
- **Crear el mood es el uso principal de la app; todo lo demás es secundario.** Lo social (compañía, mapa, sintonizar, conocer, compartir) depende del mood y queda **en segundo plano**.
- **Pantalla de llegada = tu mood.** Al abrir la app se ve el mood propio y toda su información, con dos caminos: **crear un mood** (que es empezar la sesión) si no hay ninguno activo, o **continuar el mood activo** (confirmado 2026-12-10). Cerca, el mapa y las conexiones no son la pantalla de inicio.
- Sustituye a la idea anterior de D-040 de que Mood es, ante todo, "una app social que conecta a personas compatibles": la conexión sigue existiendo (escalera, §5), pero como consecuencia del mood, no como su centro.
- **El mood es un streaming de tu día (decidido 2026-12-08):** no es un estado fijo que se elige una vez, sino algo vivo que **va cambiando según añades cosas que te pasan** durante el día. Cada cosa añadida hace evolucionar el mood. Choca con el principio "se elige, no se redacta" (§11) y con "un solo mood = un estado" de F10; se revisan al cerrar los pendientes.
- **Duración (decidido 2026-12-08):** el mood **se puede cerrar en cualquier momento y dura como máximo 24 h**. **Editarlo (vibra incluida) no reinicia las 24 h: sigue siendo el mismo mood.** Sustituye a D-002 ("persiste hasta que su dueño lo cambie") y coincide con la caducidad a 24 h que ya aplica el código (D-046, sin registrar).
- **Qué se puede añadir (decidido 2026-12-08):** todo lo que ayude a representar cómo me siento: **foto, vídeo, canción o lista de Spotify** (por ahora la única plataforma de música), **reflexión** (texto), **frase**, **una palabra**, **un color**. La persona debe tener herramientas suficientes para expresarse. **Vídeo:** en v1, **enlaces embebidos** (p. ej. YouTube; ver `transversal/revision-youtube.md`); los **vídeos cortos propios** tipo stories quedan para una versión posterior por almacenamiento (`backlog-v2.md`). **Fotos:** también pasan a `backlog-v2.md` por almacenamiento; en v1 no se suben fotos al mood. Recupera elementos que D-040 había llevado al backlog (color libre, imágenes, vídeo, texto largo) y obliga a revisar moderación de contenido (R2), privacidad y almacenamiento.
- **Cómo cambia (decidido 2026-12-08):** el mood **evoluciona con todo lo que se va añadiendo** a lo largo del día o de la sesión; no manda solo el último elemento, el mood es el conjunto acumulado que te representa.
- **La vibra es el ancla (decidido 2026-12-08):** cada mood tiene siempre **una vibra principal** de las 12 (F10 §4.1), que se puede cambiar durante la sesión; el resto de elementos (música, vídeo, texto, color) la acompañan. **Compañía y compatibilidad (F20, F35) siguen calculándose por la vibra principal.** Descartadas: varias vibras mezcladas como base del parecido y un mood sin vibras.
- **Color del mood (decidido 2026-12-08):** cada vibra trae un **color predeterminado** (F10 §4.1), pero **el color lo decide el usuario** y puede cambiarlo. El color ya no identifica la vibra: la vibra se reconoce siempre por su icono y nombre. Obliga a calcular en la app el texto sobre el color (`onColor`) y el borde para cualquier color, no solo para los 12 de la tabla.
- **Niveles de compartir (decidido 2026-12-08):** la persona elige qué ven los demás de su mood: **completo** (todo el recorrido de la sesión), **actual** (la vibra, el color, la **banda sonora** y lo último publicado), **solo vibra** e **invisible** ("Solo para mí"). **"Invisible" es el modo fantasma (F40)** y lo sustituye como nombre: **se retira la palabra "fantasma"** de la interfaz y en la interfaz se llama **"Solo para mí"** (hoy no estoy sociable, este mood es solo para mí). 
- **Crear y salir son dos actos (decidido 2026-12-08):** primero se crea el mood y **después se decide salir con él** (compartirlo); su visibilidad se puede editar en cualquier momento.
- **Tiempo restante (decidido 2026-12-08):** se muestra, pero **de forma discreta**, nada evidente, y **solo a su dueño**: los demás no ven cuánto le queda (2026-12-10).
- **Banda sonora (decidido 2026-12-10):** la última música publicada (canción o lista de Spotify) queda como **banda sonora** del mood, en una posición propia. La ven los niveles actual y completo. Si la última música es una lista, **la lista es la banda sonora**. **Vista actual:** vibra, color, banda sonora y el último elemento que no sea música; si no hay ninguno, solo la banda sonora. **Vista completa:** además, el **historial** del día (solo aquí), con las publicaciones de música incluidas.
- **Sin reacciones ni respuestas (confirmado 2026-12-10):** quien ve un mood no puede reaccionar ni responder dentro de la app (sin recompensa vacía y sin chat, D-040).
- **Creatividades:** bocetos del usuario en Google Drive (carpeta "creatividades" del proyecto). Las vibras y el nombre `@usuario` que aparecen en ellas son de ejemplo.
- **Estadística del mood al terminar:** se guardará una estadística de cada mood; queda para **v2** (`backlog-v2.md`).
- **Contactos (decidido 2026-12-08):** dos usuarios pasan a estar **en contacto** mediante una **invitación por enlace** o por **interés mutuo en doble ciego** con alguien cercano en el mapa (ambos con "Abierto a conocer"; si los dos quieren conoceros por el mood, se produce el contacto); **sin búsqueda por nombre** (2026-12-11). Estar en contacto desbloquea ver el mood a cualquier distancia (al nivel del público); más nivel y permisos los dan las redes. Sustituye a D-002 en lo de "sin audiencias": ahora hay red propia (sin seguidores ni contadores públicos). ⚠️ Choque de nombre con "Mis contactos" de F35 (Instagram, WhatsApp… que se revelan en una coincidencia): esa lista pasa a llamarse **"Mis canales"**; "Mis contactos" queda para los contactos de Mood.
- **Navegación (decidido 2026-12-11):** **sin pestañas**. El mood ocupa la pantalla con su color y es el corazón de la app: desde él se abre todo con **iconos flotantes arriba** (perfil y ajustes; Cerca, Mis contactos, Recuerdos) y un botón flotante **Añadir**.
- **Mis contactos (decidido 2026-12-11):** lista con los contactos **con mood activo** y **el resto**; por contacto, **alerta de mood** opcional (todo o solo al crear un mood nuevo) para estar atento a la actividad de tu gente.
- **Redes (antes "grupos", decidido 2026-12-08):** cada usuario organiza a sus contactos en **redes propias**, que crea él mismo (no hay redes predefinidas ni sugeridas, 2026-12-11) y puede poner a una misma persona en **tantas redes como quiera**. Cada red decide en sus permisos si ve el mood **actual** o **completo**; al crear o editar un mood solo se decide **qué redes lo ven** (ajuste 2026-12-10); un mood es visible para una red **solo si se decide así, nunca por defecto**. Lo que ve cada persona depende de las redes en los que está. Cada red configura sus **permisos**: nivel de visibilidad del mood (actual o completo) y **qué canales** míos ("Mis canales": WhatsApp, Instagram…) ve para contactarme.
- **Público (decidido 2026-12-08):** es la red por defecto de **la gente cercana (500 m, la calle)**; no llega a usuarios lejanos. **En cada mood se elige si es público (visible) o "Solo para mí"** y, si es público, qué ve la gente cercana: **solo vibra** (con el color elegido; por defecto; lo que ven en el mapa los no contactos cercanos) o **actual**. **Completo es exclusivo de las redes** con ese permiso (2026-12-11). Un contacto que no está en ninguna de mis redes ve lo mismo que el público, **esté cerca o lejos: ser contacto desbloquea la distancia** (2026-12-11).
- **Qué ve cada persona (decidido 2026-12-08):** el **nivel más alto** entre las redes a las que pertenece (público incluido). Ej.: si está en una red con "completo" y en otra con "solo vibra", ve el mood completo.
- **Redes privadas (decidido 2026-12-08):** nadie sabe en qué redes de otra persona está.
- **Sintonizar a distancia (ajustado 2026-12-11):** **todo contacto puede sintonizar a distancia** (a más de 500 m); no es un permiso de red. Es otra ventaja de aceptar a alguien como contacto frente a no serlo.
- **Por qué importa entre contactos (decidido 2026-12-08):** conocer el mood de tus contactos ayuda a **mantener una red humana en persona**: p. ej., saber que una amiga está triste y lo expresa en su mood os puede llevar a contactar y que le des apoyo. **Cómo se contacta (decidido 2026-12-08):** la app sigue **sin chat** (D-040). El contacto se hace **fuera de la app** (A) y, como atajo, un botón abre el canal externo (WhatsApp, Instagram…) que esa persona haya decidido compartir con sus contactos (C). Descartados por ahora: gesto de apoyo dentro de la app y chat propio.
- **"Abierto a conocer" (decidido 2026-12-11, por ahora):** sigue siendo una opción del mood al salir en público; solo con ella se puede enviar y recibir interés.
- **Interés en doble ciego solo entre no contactos; si es mutuo, os hacéis contactos (decidido 2026-12-11):** es la forma de **crear contacto entre desconocidos** cercanos (ambos con "Abierto a conocer"). **Desaparece la coincidencia** como paso intermedio (elegir quedar o revelar un canal, 48 h, máximo 3 activas): al ser mutuo, el contacto nace directamente y para quedar se usan los canales según los permisos de red. Hay que rehacer F35.
- **Recuerdos (decidido 2026-12-08):** al terminar la sesión (cerrada o a las 24 h), el mood **se guarda como recuerdo** de su dueño. Es información valiosa para saber cómo fue tu mood en un momento determinado. **Al cerrar el mood a mano**, la app pregunta si **eliminarlo** o **guardarlo como recuerdo**; al caducar a las 24 h **pasa a recuerdo automáticamente**. **Los recuerdos son personales: solo los ve su dueño** (por ahora; compartirlos queda para más adelante). **No caducan:** se conservan hasta que su dueño los borre, y se pueden borrar en cualquier momento. Se guardan **la hora y el contenido, nunca el lugar**.
- **Fin del mood y lo social (decidido 2026-12-08, ajustado 2026-12-11):** al cerrarse o caducar el mood, **las sintonías terminan** y **los intereses aún no mutuos se retiran en silencio**. Los contactos ya creados no dependen del mood.
- **"Solo para mí" no cuenta en la compañía (decidido 2026-12-08):** no estás visible ni se puede interactuar contigo, así que tampoco sumas en la compañía de los demás.
- ✅ Modelo conceptual del mood cerrado (2026-12-08). Siguiente paso: documento de concepto con los flujos en texto y, después, maquetas de baja fidelidad.

## 3. Por qué alguien crea y comparte su mood
- **Que mi gente sepa cómo estoy:** que mis contactos vean mi mood y puedan acercarse si lo necesito (red de apoyo en persona).
- **Expresar cómo estoy hoy (el motivo principal):** elegir un mood que me representa, igual que elijo mi ropa, aunque todavía no lo enseñe a nadie.
- **Ser visto y sentir compañía:** saber que hay gente alrededor con un mood parecido o igual al mío.
- **Que alguien sintonice conmigo:** que otra persona viva mi ambiente (color y música) sin tener que hablar.
- **Conocer gente compatible, cuando me apetece:** hay días en que quiero conocer a alguien con mi mismo mood; otros solo quiero compañía.
Compartir tiene que costar **menos de 10 segundos** y verse bien sin esfuerzo (como un filtro): se elige una vibra, no se redacta contenido.

## 4. Glosario
| Concepto | Definición |
|---|---|
| **Entidad** | Quien tiene un mood. En v1 solo **personas**; los negocios llegan en v2 (D-004). |
| **Mood** | **Estado** de una persona: una **vibra** de un conjunto cerrado de 12 (que define el color), una **frase** opcional (≤ 60), una **música** opcional de Spotify y una **apertura** (`company` = solo compañía, `open` = abierto a conocer). Sin título largo, texto, imágenes ni vídeo (backlog). |
| **Sesión de mood** | El tiempo que una persona lleva un mood (ajuste de D-040, 2026-12-08), como un streaming de su día al que va añadiendo cosas: se empieza al crearlo, se puede continuar mientras esté activa y **termina cuando la persona lo cierra o, como máximo, a las 24 h**. ❓ Resto sin definir (§2b). |
| **Vibra y familia** | 12 vibras agrupadas en 4 familias (`calm`, `energy`, `joy`, `reflective`); base de la compatibilidad (F10 §4.1, F35 §4). |
| **Proximidad** | Radio fijo de **500 m** con celdas H3 resolución 10 calculadas en el dispositivo (D-021, D-022, D-039). |
| **Compañía** | Dato agregado: cuántas personas cercanas tienen mi misma vibra o una de mi familia (nivel 0). |
| **Sintonizar** | Ver y escuchar en directo el mood de otra persona sin cambiar el mío; ella solo sabe **cuántas** personas sintonizan (nivel 1, F30) y puede **cortar sintonías**: los oyentes cortados no pueden volver a sintonizar con ella durante 30 días, sin que ella sepa quiénes eran (D-042 §1). |
| **Interés** | Con ambas partes "Abiertas a conocer", cercanas y sin ser contactos, "me apetece conocerte" es **doble ciego**: solo si es mutuo **os hacéis contactos** (ajuste 2026-12-11; ya no hay coincidencia). |
| **Conocerse** | Una vez en contacto, quedar o hablar fuera de la app usando **Mis canales** según los permisos de red. La app no tiene chat. |
| **Modo fantasma** | Veo y sintonizo sin aparecer en el mapa; incompatible con estar abierto a conocer (D-023, D-040). Impide sintonías nuevas hacia mí; `company` no (D-041 §4, D-042 §12). |
| **Lugar** | Mood agregado de un sitio; v2 (F26). |

## 5. Escalera de conexión (D-040)
| Nivel | Qué es | Qué se siente |
|---|---|---|
| 0 · Compañía | Publico mi mood y veo cuánta gente cerca está en un mood parecido | "No estoy solo" |
| 1 · Sintonizar | Veo y oigo el mood de otra persona | "Entro en su mundo / alguien me escucha" |
| 2 · Abierto a conocer | Interés con doble aceptación entre personas compatibles | "Esta persona también quiere" |
| 3 · Conocerse | Quedar y/o compartir contacto; fuera de la app | Conocer de verdad |
Cada nivel es opcional y el usuario decide hasta dónde sube. **La escalera es secundaria (ajuste 2026-12-08):** se recorre a partir de un mood ya creado y vive fuera de la pantalla de llegada. Conectar a distancia (virtual) es la ampliación natural del nivel 2 y queda para después de la beta.

## 6. Problema y propuesta de valor
- Estamos cerca de gente sin saber nada de su estado ni de lo que escucha, y las apps sociales reparten reacciones vacías en lugar de compañía o conexión real.
- **Propuesta:** hacer visible, sin presión, el estado emocional de quienes tenemos cerca y ofrecer un camino **seguro y consentido** para conocer a quien conecta contigo.

## 7. Usuario objetivo (v1)
Adultos (**18+**) que usan Spotify y comparten espacios (gimnasio, cafetería, campus, coworking, eventos). **JTBD:** "Cuando estoy en un sitio con gente, quiero sentir que no estoy solo y, si hoy me apetece, conocer a alguien que esté en mi onda."

## 8. Alcance v1
- **Must:** cuenta, perfil y contactos; onboarding y permisos; mood (vibra + frase + música + apertura); descubrimiento (mapa, lista, detalle, compañía); sintonizar; interés, coincidencia y encuentro; privacidad y seguridad (fantasma, ubicación por celdas, bloquear, reportar, moderación de la frase, 18+); backend y beta cerrada.
- **Should:** notificaciones de coincidencia, analítica, idiomas, accesibilidad y modo oscuro.
- **Backlog (no se borra, ver `backlog-v2.md`):** título y texto largos, selector de color libre, imágenes, vídeo/YouTube, versiones y moods guardados, Match espejo, anónimo, lista de quien sintoniza y expulsar, radio configurable, similitud por color, conocer a distancia, compatibilidad por gusto musical.
- **Plataforma:** iOS 17+, SwiftUI; backend Go y PostgreSQL (D-025, D-027). **Distribución:** beta cerrada de 5 usuarios (D-030).

## 9. Fuera de alcance de la v1
Monetización (condiciones de Spotify, D-031); negocios y lugares (v2); seguidores; mensajería propia; pagos, reservas y publicidad; Apple Music y otros proveedores (la abstracción `MusicProvider` lo prepara); Android y web.

## 10. Criterios de éxito de la beta v1
Con los 5 testers, en 2 semanas:
- **≥ 80 %** publican un mood el primer día; criterio de primer día: ≥ 4 de 5 testers (D-041 §11). Los "< 10 s" se miden **desde la pantalla inicial hasta tener el mood creado** (ajuste 2026-12-10; antes, de abrir el editor a publicar, D-042 §10).
- **≥ 10 sintonías** reales y **≥ 1 coincidencia completa** (= coincidencia en estado `agreed`, D-041 §11). Staging usa datos simulados (F62) y puede acelerar **todas** las caducidades con `TIME_SCALE` (D-042 §10); **producción no tiene usuarios simulados**.
- **p95 < 2 s** de propagación del mood a quien sintoniza.
- Cero incidentes de privacidad (nunca se expone posición exacta, ni un contacto sin doble aceptación, ni se rompe fantasma o bloqueo) — requisito, no objetivo. "Cero incidentes" = ninguno **fuera de los riesgos aceptados de R15** (rastreo y evasión en la beta, D-041 §9, D-042 §9).

## 11. Principios de producto
1. **El mood es lo primero:** la app abre en tu mood; lo social está en segundo plano y depende de él (ajuste 2026-12-08).
2. **Sin recompensa vacía:** no hay likes, seguidores ni contadores públicos de reacciones; solo compañía agregada y conexiones mutuas.
3. **Expresarse cuesta casi nada:** se elige, no se redacta.
4. **Privacidad y consentimiento por diseño:** nunca la posición exacta; nada se revela sin aceptación mutua.
5. **Cada persona decide su nivel** y puede bajar o salir sin explicaciones.
6. **Presente para los demás, recuerdo para ti:** el mood activo es efímero y local para los demás (máximo 24 h); al terminar, su dueño lo conserva como recuerdo (ajuste 2026-12-08).
7. **Reproducible:** cada decisión está documentada.

## 12. Riesgos conocidos
Ver `01-riesgos-y-preguntas-abiertas.md`. Nuevos con D-040: seguridad en encuentros y datos de contacto entre desconocidos, política de Apple para apps de encuentros, masa crítica para que la compatibilidad funcione, y revisión legal antes de lanzar. Con el ajuste del 2026-12-08: que el mood sin compartir no aporte valor suficiente por sí solo (❓ §2b).

## 13. Pendiente tras el ajuste del 2026-12-08
- ✅ Preguntas de §2b cerradas (2026-12-08).
- Después, alinear: navegación de `diseno-ux.md` §2 (hoy la app abre en Cerca y "Mi mood" es una pestaña más), `maquetas.md`, F10 (editor), F20 (descubrimiento), el criterio de éxito de §10 y las apps (iOS abre en Cerca y tiene 4 pestañas).
- Registrar en `02-decisiones.md` D-044, D-045 (música por enlace) y D-046 (caducidad del mood a 24 h), aplicadas en el código pero no documentadas. La duración máxima de 24 h ya está decidida (§2b); falta alinear D-002, F10 RF-05 y la "presencia" de F20.

# F10 — Mood: estado, vibra y música

- **ID:** F10 (sustituye al antiguo editor con color, texto, imágenes y vídeo; delega la música en F15)
- **Estado:** Borrador · reescrito por **D-040**
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04 (D-042)
- **Versión anterior:** la versión con título, dos colores, texto de 280, imágenes y vídeo está en el commit `e6eed63` y se conserva como backlog (`product/backlog-v2.md`).

## 1. Objetivo
Que publicar un mood tarde **menos de 10 segundos** y que el resultado se vea bien sin esfuerzo, como un filtro: el usuario elige **cómo se siente** (una vibra), puede añadir una frase corta y una música, y decide **hasta dónde quiere llegar** con los demás (solo compañía o abierto a conocer).

## 2. Historias de usuario
- Como usuario, quiero expresar cómo me siento en un toque, sin rellenar campos.
- Como usuario, quiero añadir una frase corta y mi música si me apetece.
- Como usuario, quiero marcar si hoy solo quiero compañía o si estoy abierto a conocer gente, y cambiarlo cuando quiera.
- Como usuario, quiero cambiar o quitar mi mood en cualquier momento.

## 3. Alcance
**Incluye:** elegir vibra, frase opcional, música opcional (F15), apertura, publicar, editar, despublicar y borrador local.
**No incluye (backlog v2, D-040):** título y texto largo, selector libre de color, imágenes, vídeo (F14), varias versiones y moods guardados (F16), compartir fuera de la app.

## 4. Modelo del mood
| Elemento | Regla |
|---|---|
| **Vibra (`vibe`)** | **Obligatoria.** Una de 12 de un conjunto cerrado (tabla 4.1). Define el color del mood en el mapa y en toda la interfaz. |
| **Familia (`family`)** | Derivada de la vibra (4 familias). Se usa para la compatibilidad (F35). No se elige. |
| **Frase (`phrase`)** | Opcional, hasta **60 caracteres**, texto plano, sin saltos de línea, **sin enlaces** (`validation_failed`). Moderada de forma síncrona (≤ 5 s). |
| **Música** | Opcional: una playlist de Spotify o "ahora suena" (F15). Sin Spotify el mood se publica igual. |
| **Apertura (`openness`)** | `company` (**solo compañía**, por defecto) o `open` (**abierto a conocer**). Cambiarla no reinicia el mood. `open` no es compatible con el modo fantasma (F40 RF-05). |

### 4.1 Vibras (conjunto cerrado, v1)
| `vibe` | es | en | `family` | Color (hex) | `symbol` (SF Symbol) | `onColor` (contraste sobre el color) | Borde de marcador | `colorDark` (contraste vs `#1C1C1E`) | `onColorDark` |
|---|---|---|---|---|---|---|---|---|---|
| `calm` | Tranquilo | Calm | `calm` | `#6FB7C9` | `leaf` | negro `#000000` (9,29) | **sí** (2,26 vs blanco) | `#6FB7C9` (7,53) | negro (9,29) |
| `focused` | Concentrado | Focused | `calm` | `#3F5EA8` | `scope` | blanco `#FFFFFF` (6,22) | no (6,22) | **`#4B68AD`** (3,15) | blanco (5,41) |
| `dreamy` | Soñador | Dreamy | `calm` | `#A98BDB` | `moon.stars` | negro (7,40) | **sí** (2,84) | `#A98BDB` (6,00) | negro (7,40) |
| `energetic` | Enérgico | Energetic | `energy` | `#FF6B2C` | `bolt` | negro (7,39) | **sí** (2,84) | `#FF6B2C` (5,99) | negro (7,39) |
| `driven` | Motivado | Driven | `energy` | `#E63946` | `flame` | negro (5,04) | no (4,17) | `#E63946` (4,08) | negro (5,04) |
| `party` | De fiesta | Party | `energy` | `#E83FA5` | `party.popper` | negro (5,69) | no (3,69) | `#E83FA5` (4,61) | negro (5,69) |
| `happy` | Alegre | Happy | `joy` | `#FFC83D` | `sun.max` | negro (13,58) | **sí** (1,55) | `#FFC83D` (11,00) | negro (13,58) |
| `romantic` | Romántico | Romantic | `joy` | `#F27C9B` | `heart` | negro (8,13) | **sí** (2,58) | `#F27C9B` (6,59) | negro (8,13) |
| `social` | Sociable | Social | `joy` | `#4CC38A` | `person.2` | negro (9,48) | **sí** (2,22) | `#4CC38A` (7,68) | negro (9,48) |
| `melancholic` | Melancólico | Melancholic | `reflective` | `#5C6B8A` | `cloud.rain` | blanco (5,35) | no (5,35) | `#5C6B8A` (3,18) | blanco (5,35) |
| `nostalgic` | Nostálgico | Nostalgic | `reflective` | `#C08A5B` | `clock.arrow.circlepath` | negro (7,03) | **sí** (2,99) | `#C08A5B` (5,69) | negro (7,03) |
| `tired` | Cansado | Tired | `reflective` | `#8E8E93` | `zzz` | negro (6,44) | no (3,26) | `#8E8E93` (5,22) | negro (6,44) |

**Cómo se calcularon los valores (luminancia relativa WCAG 2.x, relación (L1+0,05)/(L2+0,05)):**
- **`symbol`:** nombre de un SF Symbol existente (todos disponibles desde iOS 16 como máximo, verificado en `name_availability.plist` de CoreGlyphs; `party.popper` es el más reciente, iOS 16); distintos entre sí. El **color nunca es la única señal**: cada vibra se identifica por color + `symbol` + nombre.
- **`onColor`:** color del texto o icono **sobre** el color de la vibra: el de mayor contraste entre negro y blanco; todos ≥ 4,5:1 (el mínimo es `driven`, 5,04:1).
- **Borde de marcador (contraste no textual < 3:1 sobre blanco, WCAG 1.4.11):** las vibras marcadas "sí" en la tabla (`calm`, `dreamy`, `energetic`, `happy`, `romantic`, `social`, `nostalgic`) llevan en **marcador, tarjeta y chip** un **borde de 2 pt `#3A3A3C`** (contraste 11,35:1 sobre blanco). Las demás no lo necesitan. **Marcador sobre el mapa (D-042, contraste calculado también contra las teselas):** el fondo del mapa no es `#FFFFFF`/`#1C1C1E`, así que se contrasta contra teselas de referencia: claro `#E5E3DF` (tierra más oscura de Apple Maps) y oscuro `#2C2C2E`. Contra `#E5E3DF` fallan (< 3:1) también `tired` (2,54) y `party` (2,88), y en oscuro `focused` (2,24 con `#4B68AD`) y `melancholic` (2,60) contra `#2C2C2E`. Por eso **todos los marcadores del mapa, sin excepción, llevan borde**: en **claro**, anillo de **2 pt `#3A3A3C`** (8,85:1 contra `#E5E3DF`, 11,35:1 contra blanco); en **oscuro**, anillo de **1,5 pt blanco `#FFFFFF`** (13,94:1 contra `#2C2C2E`, 17,01:1 contra `#1C1C1E`). La tabla "Borde de marcador" solo rige para **tarjeta y chip** sobre el fondo de la app (blanco / `#1C1C1E`); en oscuro estos no llevan borde (todas ≥ 3:1 sobre `#1C1C1E`).
- **`colorDark` (modo oscuro, fondo `#1C1C1E`):** variante para el color solo con contraste ≥ 3:1; solo `focused` se aclara (`#3F5EA8` daba 2,74:1); el resto conserva el hex base. `onColorDark` es el texto sobre `colorDark` con contraste ≥ 4,5:1 (en todos los casos cumple). El valor guardado y enviado al servidor es siempre la vibra (`vibe`); el color lo resuelve la app (F51 RF-27). **`onColorDark` es idéntico a `onColor` en las 12 vibras de forma intencionada:** `colorDark` solo cambia en `focused` (más claro, `#4B68AD`) y su texto blanco sigue dando 5,41:1; en las demás `colorDark` = color base, así que el mejor texto (negro o blanco) no cambia.

## 5. Requisitos funcionales
- **RF-01:** Desde la pestaña "Mi mood" el usuario abre el editor. Qué carga: **si existe un borrador local, el borrador** (aunque haya un mood publicado; se indica "Borrador sin publicar" con opción de descartarlo y volver al publicado); si no hay borrador, el mood publicado; si no hay ninguno, el editor vacío.
- **RF-02:** El editor muestra primero la **rejilla de 12 vibras**; elegir una la selecciona y tiñe la vista previa. Es el único paso obligatorio. **Con tamaños de texto de accesibilidad (AX1 o mayor) la rejilla pasa a una lista vertical de una columna** (fila = icono + nombre + familia, a ancho completo), para que el nombre no se trunque.
- **RF-03:** Debajo hay, todos opcionales: campo de **frase** con contador (60), sección **Música** (F15) y selector **Apertura** ("Solo compañía" / "Abierto a conocer") con una línea que explica qué implica cada una.
- **RF-04:** **Publicar** se habilita en cuanto hay vibra y los elementos añadidos son válidos. Un mood con solo vibra es válido.
- **RF-05:** Al publicar, el mood es el **mood activo**: visible para personas cercanas (según fantasma, F40) y cuenta en la "compañía" de los demás (F20). **Caduca a las 24 h de publicarse (D-046)**; antes, hasta que se cambie o se despublique (con la caducidad por presencia de F20).
- **RF-06:** Editar un mood publicado propaga el cambio en tiempo real a quien sintoniza (F30). Cambiar la **vibra** no desconecta a nadie.
- **RF-07:** **Despublicar** deja al usuario sin mood: deja de mostrarse, de contar en la compañía y de poder recibir interés (F35), y **termina las coincidencias activas** (F35 RF-10); quien sintonizaba es desconectado con aviso "El mood ya no está disponible".
- **RF-08 (alineado con F35 §5.1):** Pasar de `open` a `company` (o activar fantasma, o despublicar) **retira los intereses enviados aún pendientes** y **hace caducar en silencio los recibidos** en la siguiente revalidación del trabajo; no afecta a coincidencias ya creadas (F35).
- **RF-09:** **Vista previa** del mood tal como lo ve otra persona (tarjeta de detalle) antes de publicar y en el editor.
- **RF-10:** Si el usuario sale con cambios sin guardar se pide confirmación. Sin red: **un borrador local por cuenta** (sobrevive al reinicio; se borra al publicar, cerrar sesión o borrar la cuenta); **nunca se publica solo**.
- **RF-11:** La frase pasa por moderación síncrona; si se rechaza, se informa y el resto del mood puede publicarse sin ella.
- **RF-12:** Con música añadida se muestra el **consentimiento explícito** de compartir playlist o "ahora suena" con personas cercanas (F15).

## 6. Flujos y pantallas
**Flujo feliz (≤ 10 s):** Mi mood → tocar una vibra → (opcional) frase / música / apertura → Publicar → vuelta a "Mi mood" con el mood activo y la compañía del entorno.
**Alternativos:** editar; despublicar con confirmación; sin red (borrador); frase rechazada; usuario sancionado (no puede publicar, F40).
**Pantallas:** (1) Editor (rejilla de vibras + frase + música + apertura), (2) Vista previa, (3) Selección de música (F15). Se retiran selector de color, selector de imágenes y editor de texto largo.
**Estados:** vacío, con borrador, publicando, error de red, frase rechazada, publicado.

## 7. Reglas de negocio y casos límite
- Un solo mood activo por usuario.
- La frase con solo espacios se considera vacía. Emojis permitidos; el límite cuenta caracteres visibles (grafemas).
- `phrase` se muestra truncada en mapa y lista, completa en el detalle.
- La **versión** del mood (`version`, monótona, `If-Match`, `201` en la primera publicación, `422` si falta `If-Match`; contrato §14) se mantiene.
- Un usuario con sanción activa no puede publicar.
- Cambiar de vibra no cambia por sí mismo `openness` ni la música.

## 8. Datos
Entidad `Mood` (1 por usuario, clave `userId`): `id`, `status` (`active | unpublished`), `vibe`, `family` (derivada), `phrase?`, `openness` (`company | open`), `music?` (F15), `version`, `createdAt`, `updatedAt`, `hiddenByReports` (bool aparte de `status`, F40). La presencia (`Presence`, F20) y su `lastPresenceAt` **no son campos del `Mood`**. Desaparecen `colorPrimary`, `colorSecondary`, `title`, `text`, `images[]`, `video`.

## 9. Permisos, privacidad y seguridad
- Sin permisos de fototeca ni cámara para el mood (siguen para el avatar, F01).
- La frase y la vibra son públicas para personas cercanas: el editor lo indica.
- Moderación síncrona de la frase (R2); el borrado de cuenta elimina el mood.

## 10. Requisitos no funcionales
- Publicar en < 2 s con buena conexión.
- Accesibilidad: VoiceOver anuncia vibra, familia y apertura; Dynamic Type; el color no es la única señal; el selector de vibra es operable sin ver.
- Textos en español e inglés (F63).

## 11. Criterios de aceptación
- [ ] Dado un editor sin vibra, "Publicar" está deshabilitado.
- [ ] Dado que elijo solo una vibra, cuando publico, el mood se publica con apertura "Solo compañía".
- [ ] Dada una frase de 61 caracteres, no se permite escribirla y el contador muestra el límite.
- [ ] Dada una frase con un enlace, el servidor responde `422 validation_failed`.
- [ ] Dado un mood con música, la vibra y la frase siguen visibles en mapa, lista y detalle.
- [ ] Dado que cambio la vibra de un mood publicado, quien sintoniza ve el color nuevo en < 2 s sin desconectarse.
- [ ] Dado que paso de "Abierto a conocer" a "Solo compañía", mis intereses pendientes se retiran y mis coincidencias existentes se conservan.
- [ ] Dado que despublico, quien sintoniza recibe "El mood ya no está disponible".
- [ ] Dado el modo fantasma activo, no puedo elegir "Abierto a conocer" y se explica por qué.
- [ ] Dado que no hay red, mi borrador se conserva y no se publica hasta que yo lo pida.
- [ ] Dada cualquier vibra, el texto sobre su color cumple contraste ≥ 4.5:1 (`onColor`) y la vibra tiene un `symbol` propio; las 7 vibras con contraste < 3:1 sobre blanco llevan el borde en tarjeta y chip; en modo oscuro `colorDark` cumple ≥ 3:1 sobre `#1C1C1E`.
- [ ] Dado cualquier marcador sobre el mapa, lleva borde (claro: 2 pt `#3A3A3C`; oscuro: 1,5 pt blanco) con contraste ≥ 3:1 contra `#E5E3DF` y `#2C2C2E` respectivamente.
- [ ] Dado un tamaño de texto AX1 o mayor, la selección de vibra se muestra como lista vertical sin truncar nombres.
- [ ] Dado que paso a "Solo compañía", los intereses recibidos hacia mí caducan en silencio en la siguiente revalidación.
- [ ] Dado un borrador local y un mood publicado, al abrir el editor se carga el borrador y puedo descartarlo para volver al publicado.

## 12. Dependencias
F01 (cuenta), F15 (música), F20 (descubrimiento y compañía), F30 (sintonizar), F35 (coincidencia), F40 (fantasma, moderación), F60 (backend).

## 13. Métricas
% de usuarios que publican un mood el primer día; tiempo desde el registro hasta el primer mood; reparto de vibras; % con música; % en `open`.

## 14. Preguntas resueltas y abiertas
**Resueltas (D-040):** mood como estado (vibra cerrada + frase + música + apertura); sin selector libre de color.
**Resueltas (D-042):** `onColorDark` = `onColor` intencionado; borde del marcador de mapa para todas las vibras calculado contra teselas; rejilla → lista en tamaños AX; `Mood` sin `ownerId`/`lastPresenceAt`; RF-08 alineado con F35.
**Resueltas (D-041):** iconos SF Symbol, `onColor`, `colorDark` y borde de marcador definidos en §4.1; el editor carga el borrador local si existe.
**Abiertas:** animación de cada vibra; revisar el reparto de familias tras la beta.

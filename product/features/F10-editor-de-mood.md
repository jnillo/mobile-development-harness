# F10 — Mood: estado, vibra y música

- **ID:** F10 (sustituye al antiguo editor con color, texto, imágenes y vídeo; delega la música en F15)
- **Estado:** Borrador · reescrito por **D-040**
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04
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
| `vibe` | es | en | `family` | Color (hex) |
|---|---|---|---|---|
| `calm` | Tranquilo | Calm | `calm` | `#6FB7C9` |
| `focused` | Concentrado | Focused | `calm` | `#3F5EA8` |
| `dreamy` | Soñador | Dreamy | `calm` | `#A98BDB` |
| `energetic` | Enérgico | Energetic | `energy` | `#FF6B2C` |
| `driven` | Motivado | Driven | `energy` | `#E63946` |
| `party` | De fiesta | Party | `energy` | `#E83FA5` |
| `happy` | Alegre | Happy | `joy` | `#FFC83D` |
| `romantic` | Romántico | Romantic | `joy` | `#F27C9B` |
| `social` | Sociable | Social | `joy` | `#4CC38A` |
| `melancholic` | Melancólico | Melancholic | `reflective` | `#5C6B8A` |
| `nostalgic` | Nostálgico | Nostalgic | `reflective` | `#C08A5B` |
| `tired` | Cansado | Tired | `reflective` | `#8E8E93` |

Cada vibra tiene además un icono propio (SF Symbol, a definir en alta fidelidad) para que **el color nunca sea la única señal** (accesibilidad). El texto sobre el color de una vibra usa el color de texto que cumpla contraste ≥ 4.5:1 (negro o blanco, calculado).

## 5. Requisitos funcionales
- **RF-01:** Desde la pestaña "Mi mood" el usuario abre el editor; si ya tiene mood, carga el actual.
- **RF-02:** El editor muestra primero la **rejilla de 12 vibras**; elegir una la selecciona y tiñe la vista previa. Es el único paso obligatorio.
- **RF-03:** Debajo hay, todos opcionales: campo de **frase** con contador (60), sección **Música** (F15) y selector **Apertura** ("Solo compañía" / "Abierto a conocer") con una línea que explica qué implica cada una.
- **RF-04:** **Publicar** se habilita en cuanto hay vibra y los elementos añadidos son válidos. Un mood con solo vibra es válido.
- **RF-05:** Al publicar, el mood es el **mood activo**: visible para personas cercanas (según fantasma, F40) y cuenta en la "compañía" de los demás (F20). Persiste hasta que se cambie o se despublique (con la caducidad por presencia de F20).
- **RF-06:** Editar un mood publicado propaga el cambio en tiempo real a quien sintoniza (F30). Cambiar la **vibra** no desconecta a nadie.
- **RF-07:** **Despublicar** deja al usuario sin mood: deja de mostrarse, de contar en la compañía y de poder recibir interés (F35), y **termina las coincidencias activas** (F35 RF-10); quien sintonizaba es desconectado con aviso "El mood ya no está disponible".
- **RF-08:** Pasar de `open` a `company` (o despublicar) **retira los intereses enviados aún pendientes** y no afecta a coincidencias ya creadas (F35).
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
Entidad `Mood` (1 por usuario): `id`, `ownerId`, `status` (`active | unpublished`), `vibe`, `family` (derivada), `phrase?`, `openness` (`company | open`), `music?` (F15), `version`, `createdAt`, `updatedAt`, `lastPresenceAt` (F20). Desaparecen `colorPrimary`, `colorSecondary`, `title`, `text`, `images[]`, `video`.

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
- [ ] Dada cualquier vibra, el texto sobre su color cumple contraste ≥ 4.5:1 y la vibra tiene un icono propio.

## 12. Dependencias
F01 (cuenta), F15 (música), F20 (descubrimiento y compañía), F30 (sintonizar), F35 (coincidencia), F40 (fantasma, moderación), F60 (backend).

## 13. Métricas
% de usuarios que publican un mood el primer día; tiempo desde el registro hasta el primer mood; reparto de vibras; % con música; % en `open`.

## 14. Preguntas resueltas y abiertas
**Resueltas (D-040):** mood como estado (vibra cerrada + frase + música + apertura); sin selector libre de color.
**Abiertas:** iconos y animación de cada vibra (alta fidelidad); revisar el reparto de familias tras la beta.

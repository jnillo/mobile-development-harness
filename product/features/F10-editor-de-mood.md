# F10 — Editor de mood

- **ID:** F10 (agrupa F11 color, F12 texto, F13 imágenes; delega F14 vídeo y F15 música en sus propios PRD)
- **Estado:** Borrador
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-03

## 1. Objetivo
Permitir que un usuario cree y publique su **mood** combinando libremente elementos (color, texto, imágenes, música, vídeo), de modo que quien esté cerca lo vea y pueda conectarse a él.

## 2. Historias de usuario
- Como usuario, quiero componer mi mood eligiendo solo los elementos que me apetezcan, para expresar cómo me siento sin rellenar campos obligatorios.
- Como usuario, quiero ver una previsualización de cómo se verá mi mood antes de publicarlo.
- Como usuario, quiero editar o reemplazar mi mood en cualquier momento y que los cambios lleguen a quien esté conectado.

## 3. Alcance
**Incluye:** crear, editar y publicar el mood activo; añadir, quitar y reordenar elementos; validaciones y límites; publicar y despublicar (mood vacío).
**No incluye:** moods guardados y alternar entre varios (F16, Should); contenido de vídeo (F14) y música (F15), que se especifican aparte; compartir fuera de la app (F50).

## 4. Modelo del mood (decisiones)
| Elemento | Regla |
|---|---|
| **Composición** | Un mood es válido con **título obligatorio (D-015)**; los demás elementos (color, texto, imágenes, música, vídeo) son opcionales y combinables, **salvo música y vídeo, que son mutuamente excluyentes (D-031)**. Un mood con solo título es válido. |
| **Título (nuevo, D-015)** | Texto corto, hasta **60 caracteres** (ej. "Entrenando duro en el gym"). Es el **resumen del mood**, lo engloba todo y sirve de **referencia/nombre** en los moods guardados (F16). Se muestra en el mapa, la lista y el detalle. **Obligatorio.** |
| **Colores (F11)** | **1 color principal + 1 color secundario**, elegidos con selector. El principal representa al mood en el mapa y tiñe la app del usuario conectado. El secundario es complementario. Si no hay colores, se usa un color neutro por defecto. |
| **Texto (F12)** | Hasta **280 caracteres**. Texto plano (sin formato). **Los enlaces se rechazan** con `validation_failed` (D-033); los vídeos se comparten con el elemento de vídeo. |
| **Imágenes (F13)** | Hasta **4 imágenes** por mood, en orden (carrusel). |
| **Música (F15)** | Una playlist de Spotify o "ahora suena". **Sin estilo musical en v1** (D-015): el título del mood engloba el ambiente. Detalles en el PRD de F15. |
| **Vídeo (F14)** | Un vídeo de YouTube. Detalles en el PRD de F14. |

## 5. Requisitos funcionales
- **RF-01:** El usuario puede abrir el editor desde la pantalla principal; si ya tiene mood publicado, el editor carga su contenido actual.
- **RF-02:** El editor muestra una sección por tipo de elemento (color, texto, imágenes, música, vídeo), cada una **opcional** y añadible/quitable.
- **RF-03:** El botón **Publicar** se habilita solo si el **título es válido** (no vacío, ≤ 60 caracteres, sin solo espacios) y todos los elementos añadidos son válidos.
- **RF-04:** Al publicar, el mood pasa a ser el **mood activo** del usuario y es visible para usuarios cercanos (según D-002 y modo fantasma, F40). Persiste hasta que el usuario lo cambie o lo despublique.
- **RF-05:** El usuario puede **editar** un mood publicado; al guardar, el cambio se propaga en tiempo real a los usuarios conectados (F34).
- **RF-06:** El usuario puede **despublicar** su mood (quedar sin mood); deja de mostrarse a otros y los conectados son desconectados con aviso.
- **RF-07:** Hay una **previsualización** que muestra el mood como lo vería otro usuario (tarjeta de detalle, F22).
- **RF-14 (Música o vídeo, D-031):** el editor no permite tener a la vez música y vídeo: al añadir uno se avisa de que sustituirá al otro (condiciones de Spotify, ver `transversal/revision-legal-spotify.md`). Al añadir música se muestra el **consentimiento explícito** de compartir la playlist o "ahora suena" con las personas cercanas.
- **RF-13:** **Título:** campo de texto de hasta 60 caracteres con contador; no admite saltos de línea; se modera igual que el texto (RF-12).
- **RF-08:** **Texto:** contador de caracteres visible; no se puede exceder 280.
- **RF-09:** **Imágenes:** se seleccionan desde la fototeca o la cámara; máximo 4; se pueden reordenar y eliminar. Se comprimen y redimensionan antes de subir.
- **RF-10:** **Colores:** selector para principal y secundario; se muestra una muestra de contraste con texto para avisar si el texto resultaría ilegible sobre el color elegido.
- **RF-11:** Si el usuario sale del editor con cambios sin guardar, se pide confirmación para descartarlos.
- **RF-12:** Todo texto e imagen pasa por moderación (F43) antes o justo después de ser visible; si es rechazado se informa al usuario y no se publica ese elemento.

## 6. Flujos y pantallas
**Flujo feliz:** Inicio → "Mi mood" → Editor (vacío) → añadir color → añadir texto → (opcional) imágenes/música/vídeo → Previsualizar → Publicar → Inicio con mood activo visible.

**Alternativos:**
- Editar un mood existente → cambiar elementos → Guardar → propagación en tiempo real.
- Despublicar → confirmación → sin mood activo.
- Sin permiso de fototeca/cámara → mensaje explicativo con acceso a Ajustes del sistema.
- Moderación rechaza una imagen/texto → aviso, elemento marcado, el resto del mood se puede publicar.
- Sin conexión → el borrador se conserva en local (**un borrador por cuenta**, JSON + imágenes en Application Support; sobrevive al reinicio; se borra al publicar, cerrar sesión o borrar la cuenta) y se avisa de que no se puede publicar hasta recuperar red; **nunca se publica solo**.

**Pantallas:** (1) Editor de mood, (2) Selector de color, (3) Selector de imágenes y orden, (4) Previsualización. Música y vídeo tienen sus propias pantallas (PRD F15 y F14).

**Estados del editor:** vacío, con borrador, publicando, error de red, error de moderación, publicado.

## 7. Reglas de negocio y casos límite
- Solo existe **un mood activo** por usuario en v1 (la gestión de varios moods guardados es F16).
- Un mood con **solo título** es válido; en el mapa usa el color neutro por defecto.
- Texto con solo espacios o saltos de línea se considera vacío.
- Caracteres especiales y emojis permitidos; el límite cuenta caracteres visibles (Unicode graphemes).
- Si el usuario cambia el color principal, los usuarios conectados ven el cambio en tiempo real.
- Subida de imágenes interrumpida: se reintenta; si falla, el elemento queda marcado como pendiente y no bloquea el resto.
- Un usuario no puede publicar mientras tenga una **sanción o bloqueo** de moderación activo.

## 8. Datos
Entidad `Mood` (referenciada en `transversal/modelo-de-datos.md`, pendiente):
- `id`, `ownerEntityId`, `status` (activo | despublicado), `createdAt`, `updatedAt`
- `colorPrimary`, `colorSecondary` (hex, opcionales)
- `title` (≤ 60)
- `text` (≤ 280, opcional)
- `images[]` (≤ 4: `url`, `order`, `moderationStatus`)
- `music` (ref. a F15), `video` (ref. a F14)
El modelo usa **Entidad** genérica (tipo = persona en v1) para permitir negocios en v2 (D-004).

## 9. Permisos, privacidad y seguridad
- Permisos de iOS: fototeca y/o cámara, solo cuando el usuario añade imágenes.
- Las imágenes y textos son públicos para usuarios cercanos: el editor lo indica claramente.
- Moderación obligatoria (R2). Eliminar el mood o la cuenta elimina sus imágenes del almacenamiento.
- Las imágenes se limpian de metadatos (EXIF, incluida la ubicación) antes de subirse.

## 10. Requisitos no funcionales
- Publicar un mood sin imágenes en menos de 2 s con buena conexión; con 4 imágenes, menos de 8 s.
- Borrador local persistente si la app se cierra.
- Accesibilidad: VoiceOver en todos los controles, Dynamic Type, contraste verificado; el color nunca es la única forma de transmitir información.
- Textos en español e inglés (F63).

## 11. Criterios de aceptación
- [ ] Dado un mood con música, cuando intento añadir un vídeo, entonces se me avisa de que sustituirá a la música y no pueden coexistir.
- [ ] Dado un editor sin título, entonces "Publicar" está deshabilitado aunque haya otros elementos.
- [ ] Dado un editor con solo un título válido, cuando pulso Publicar, entonces el mood se publica.
- [ ] Dado un título de 61 caracteres, entonces no se permite escribirlo y el contador muestra el límite.
- [ ] Dado un mood con título, entonces el título aparece en el mapa/lista y en el detalle del mood.
- [ ] Dado un texto de 281 caracteres, entonces no se permite escribirlo y el contador muestra el límite.
- [ ] Dado un mood con 4 imágenes, cuando intento añadir una quinta, entonces se rechaza con un mensaje claro.
- [ ] Dado un mood publicado, cuando cambio el color principal y guardo, entonces un usuario conectado ve el cambio sin recargar.
- [ ] Dado un mood publicado, cuando lo despublico, entonces deja de aparecer a otros usuarios y los conectados reciben aviso de desconexión.
- [ ] Dado que subo una foto con ubicación en EXIF, entonces la imagen publicada no contiene metadatos de ubicación.
- [ ] Dado que una imagen es rechazada por moderación, entonces el resto del mood puede publicarse y el usuario ve qué elemento fue rechazado.
- [ ] Dado que no hay red, entonces mi borrador se conserva y se avisa de que no se puede publicar.
- [ ] Dado el color principal y un texto con contraste insuficiente, entonces se muestra un aviso de legibilidad.

## 12. Dependencias
F01–F02 (cuenta y perfil), F15 (música), F14 (vídeo), F22 (previsualización), F34 (tiempo real), F40 (modo fantasma), F43 (moderación), F60 (backend).

## 13. Métricas
- % de usuarios que publican un mood tras el onboarding.
- Mediana de elementos por mood.
- % de moods con música, imágenes, vídeo.
- Tiempo desde el registro hasta el primer mood publicado.

## 14. Preguntas resueltas y abiertas
**Resueltas (D-014):**
- ✅ **Enlaces en el texto:** texto plano; el servidor **rechaza** las URL (D-033, supersede "no clicables" de D-014). Los vídeos se comparten con el elemento de vídeo (F14).
- ✅ **Moderación:** automática **previa** a publicar (segundos) + revisión humana **posterior** activada por reportes (F42/F43). Un elemento rechazado no se publica y se informa al usuario (RF-12).
- ✅ **Spotify no obligatorio:** se puede publicar un mood sin Spotify conectado; solo se necesita para añadir u oír música.

**Abiertas:**
- ✅ **Estilo musical:** aplazado a una versión posterior (D-015). Se elimina de la v1.
- ✅ **Título obligatorio** (D-015).

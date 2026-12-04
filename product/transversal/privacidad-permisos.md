# Privacidad y permisos (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 · revisado por **D-040** y **D-041** (ronda 3)
- Recoge de forma única lo que repiten los PRD (F01, F20, F40, F60). Precedencia: `02-decisiones.md`, después `transversal/contrato-tecnico.md`, después los PRD.

## 1. Datos que trata la app
| Dato | Finalidad | Dónde | Retención |
|---|---|---|---|
| Correo / ID de Apple o Google | Cuenta y acceso | Servidor | Hasta borrar la cuenta |
| Nombre visible, avatar | Mostrarme a otros | Servidor + almacenamiento | Hasta borrar |
| Fecha de nacimiento → `isAdult`, año | Edad 18+ | Servidor | Hasta borrar |
| Mood (vibra, frase ≤ 60, música de Spotify como referencia, apertura `company`/`open`) | Producto | Servidor | Mientras esté publicado o hasta borrar |
| **Contactos para encuentros** (hasta 4: Instagram, WhatsApp, Telegram, otro) — **dato sensible** (F35 §6) | Compartirlos solo tras coincidencia y acuerdo mutuo | Servidor, **cifrados a nivel de campo**; solo se devuelven a su dueño y, una vez revelados, a la contraparte | Hasta que el usuario los borre o borre la cuenta. **Una vez revelados a la contraparte no se pueden retirar** (irreversible, D-041 §2); se avisa antes de revelar |
| Intereses y coincidencias (F35) | Doble aceptación | Servidor | **Intereses:** vigentes 24 h, pero **retenidos 8 días** tras caducar o ser retirados (para el reenvío a los 7 días). **Coincidencias pendientes:** 48 h. **`agreed`:** pasa a `ended` a los **7 días** (legible por id 7 días); `proximity` solo se calcula 2 h desde el acuerdo. **Par** de una coincidencia terminada o caducada: **cooldown de 30 días** para nuevos intereses y retención de 30 días para poder reportar. Se borran con la cuenta (D-041 §2, §7) |
| Celda de ubicación (H3 res. 10: ~66 m de arista, centros a ~115 m, D-039) | Descubrimiento | Servidor (Presence) | 1 hora; < 24 h en logs |
| Tokens de Spotify | Música | **Solo en el dispositivo (Keychain)**; el servidor guarda `spotifyUserId`, `isPremium` y estado (D-033) | Hasta desconectar o borrar |
| Reportes y decisiones de moderación | Seguridad y reincidencia (ventana de 30 días) | Servidor | Tiempo legal mínimo, anonimizados; un reporte sigue contando como "reportante distinto" aunque el reportante borre su cuenta (D-041 §5) |
| Contador de sintonías (`listenersCount`) | Mostrar al dueño cuánta gente sintoniza | Servidor | Solo se devuelve **al dueño** (no en `/nearby` ni en el detalle de otros, D-041 §3) |
| Aceptación de términos | Cumplimiento | Servidor | Hasta borrar |

**Nunca se recoge:** latitud/longitud exactas, ubicación en segundo plano, **la agenda de contactos del teléfono** (los "contactos" de F35 son los que el usuario escribe a mano), identificadores publicitarios.

## 2. Permisos de iOS
| Permiso | Cuándo | Texto de uso | Si se deniega |
|---|---|---|---|
| Ubicación (mientras se usa), **precisa** | Onboarding, tras pantalla explicativa | "Para mostrarte moods cerca y que otros te vean si quieres. Solo usamos una zona aproximada." | Modo limitado: editar mood, sin ver ni ser visto |
| Notificaciones (opcional) | Onboarding, tras explicación | "Para avisarte cuando haya una coincidencia o un acuerdo." | La app funciona igual |
| Fototeca (PHPicker, **sin permiso**) / cámara (con permiso) | Solo al elegir el **avatar** (contextual) | "Para elegir tu foto de perfil." | No se puede cambiar el avatar (se usan iniciales) |
| Red local / otros | No se solicitan | | |

**El mood no usa fototeca ni cámara** (sin imágenes, D-040): el permiso solo se pide, de forma contextual, para el avatar. Se exige ubicación **precisa** (≤ 100 m, necesaria para la celda H3 res. 10); con precisión reducida se pide **precisión temporal** (`requestTemporaryFullAccuracyAuthorization`, RF-13 de F40, D-039): es un permiso puntual, no permanente, y puede volver a pedirse. Se envía un latido de presencia cada 30 min y nunca se recoge ubicación en segundo plano.

## 3. Controles del usuario
Modo fantasma (F40; incompatible con estar abierto a conocer; **invisible al instante**, también para quien ya tenía a la persona en sesión, D-041 §8), "Cortar sintonías" (el dueño termina todas las sintonías recibidas, D-041 §4), bloqueo y reporte (F42, también desde una coincidencia), apertura `company`/`open`, "Mis contactos" (añadir, editar, borrar), terminar una coincidencia (los contactos ya revelados no se retiran), despublicar mood, desconectar Spotify, borrar cuenta inmediato (F05), exportar datos ❓ (RGPD; por definir si se ofrece en v1 o por solicitud al soporte).

## 4. Cumplimiento
- **App Store:** 1.2 (UGC: filtro, reportar, bloquear, contacto), 4.8 (Sign in with Apple), 5.1 (privacidad, borrado de cuenta), etiquetas de privacidad y clasificación de edad 17+/18+. ❓ **La etiqueta de privacidad de Apple hay que revisarla por D-040:** añadir *Contact Info / Other User Contact Info* (los contactos de encuentros), ubicación (precisa en el dispositivo, solo celda en el servidor), contenido de usuario (frase), identificadores y datos de uso; vinculados al usuario, no usados para seguimiento. Y política de Apple para apps de encuentros (R12).
- **RGPD:** consentimiento explícito para términos y privacidad; derechos de acceso, rectificación y supresión; encargados de tratamiento (alojamiento, moderación, Spotify) con contrato; datos en la UE.
- **Spotify:** cumplir sus términos de desarrollador (no almacenar contenido, mostrar atribución, límites de uso); revisión legal pendiente (R3). (YouTube: aplazado a v2.)
- **Contactos entre desconocidos (D-040):** tratamiento como dato personal sensible: **cifrado a nivel de campo, acceso mínimo** (solo el dueño y la contraparte tras el acuerdo; el personal de moderación solo por reporte y con acceso auditado), **no se registran en logs ni en analítica**, **borrado** con el contacto, al terminar la cuenta y a petición; base legal: consentimiento explícito en cada revelado. Revisión legal antes del lanzamiento público.

## 4b. YouTube (D-032) — **aplazado a v2 por D-040; sin efecto en v1**
La incrustación del reproductor puede enviar datos a YouTube/Google: se informa en la política de privacidad, con enlace a la política de Google. Los metadatos de vídeo se guardan ≤ 30 días. F07 (cuenta de YouTube) queda fuera de v1.

## 5. Textos requeridos
Política de privacidad, Términos de uso, textos de uso de permisos (`Info.plist`), pantallas explicativas de ubicación y notificaciones, aviso de modo fantasma, aviso de contenido en revisión, **avisos de seguridad de encuentros** (F40 RF-39–RF-42) y aviso al guardar un contacto ("La app no verifica los contactos"; WhatsApp: "Compartirás tu número con quien elijas").

## 6. Pendiente
- ❓ **Rastreo y evasión (R15):** id opaco por sesión en `/nearby`, tope de celdas por hora, hash de identificador con cooldown, App Attest y señal de edad de Apple: obligatorios **antes del lanzamiento público**; la beta los acepta (D-041 §9). El hash de identificador y App Attest añadirán datos a la etiqueta de privacidad.
- ❓ Rotación de `CONTACTS_ENCRYPTION_KEY`.
- ❓ Exportación de datos del usuario.
- ❓ Responsable del tratamiento y correo de contacto de privacidad.
- ❓ Revisión legal de términos de Spotify y de la política (R3); revisión legal y de App Store de los encuentros (R12); etiqueta de privacidad de Apple (sección 4).

# Privacidad y permisos (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-04 (D-042) · revisado por **D-040**, **D-041** (ronda 3) y **D-042** (ronda 4)
- Recoge de forma única lo que repiten los PRD (F01, F20, F40, F60). Precedencia: `02-decisiones.md`, después `transversal/contrato-tecnico.md`, después los PRD.

## 1. Datos que trata la app
| Dato | Finalidad | Dónde | Retención |
|---|---|---|---|
| Correo / ID de Apple o Google | Cuenta y acceso | Servidor | Hasta borrar la cuenta |
| Nombre visible, avatar | Mostrarme a otros | Servidor + almacenamiento | Hasta borrar |
| Fecha de nacimiento → `isAdult`, año | Edad 18+ | Servidor | Hasta borrar |
| Mood (vibra, frase ≤ 60, música de Spotify como referencia, apertura `company`/`open`) | Producto | Servidor | Mientras esté publicado o hasta borrar |
| **Contactos para encuentros** (hasta 4: Instagram, WhatsApp, Telegram, otro) — **dato sensible** (F35 §6) | Compartirlos solo tras coincidencia y acuerdo mutuo | Servidor, **cifrados a nivel de campo**; solo se devuelven a su dueño y, una vez revelados, a la contraparte | Hasta que el usuario los borre o borre la cuenta. **Una vez revelados a la contraparte no se pueden retirar** (irreversible, D-041 §2); se avisa antes de revelar. El contacto `other` sigue la misma regla que la frase (sin enlaces ni `dominio.tld`) y **pasa por moderación** (D-042 §8) |
| Intereses y coincidencias (F35) | Doble aceptación | Servidor | **Intereses:** vigentes 24 h, pero **retenidos 8 días** tras caducar o ser retirados (para el reenvío a los 7 días). **Coincidencias pendientes:** 48 h. **`agreed`:** pasa a `ended` a los **7 días** (legible por id 7 días); `proximity` (`near`/`far`) es una **instantánea** calculada **una sola vez** cuando ambos marcan "quedar"; no se recalcula, no se devuelve si alguna parte está en fantasma y se borra al archivar (D-042 §3; sustituye la ventana de 2 h de D-041 §2). `block`, `report` y `end` por `matchId` se aceptan 30 días aunque esté `ended`/`expired`/archivada (D-042 §7). **Par** de una coincidencia terminada o caducada: **cooldown de 30 días** para nuevos intereses y retención de 30 días para poder reportar. Se borran con la cuenta (D-041 §2, §7) |
| Celda de ubicación (H3 res. 10: ~66 m de arista, centros a ~115 m, D-039) | Descubrimiento | Servidor (Presence) | 1 hora; < 24 h en logs |
| Tokens de Spotify | Música | **Solo en el dispositivo (Keychain)**; el servidor guarda `spotifyUserId`, `isPremium` y estado (D-033) | Hasta desconectar o borrar |
| Reportes y decisiones de moderación | Seguridad y reincidencia (ventana de 30 días). **Reporte aceptado** = `remove_content`, `suspend` o `ban` (`warn` aplica solo a ese reporte, D-042 §6) | Servidor | Tiempo legal mínimo, anonimizados; un reporte sigue contando como "reportante distinto" aunque el reportante borre su cuenta (D-041 §5). **Moderación accede a un contacto revelado solo por reporte**, con acceso auditado (D-042 §7) |
| Contador de sintonías (`listenersCount`) | Mostrar al dueño cuánta gente sintoniza | Servidor | Solo se devuelve **al dueño** (no en `/nearby` ni en el detalle de otros, D-041 §3) |
| Aceptación de términos (`termsVersion`; `GET /config` da `termsVersion`, `termsUrl`, `privacyUrl`) | Cumplimiento | Servidor | Hasta borrar |
| **`pending_registrations`** (registro con correo: fecha de nacimiento y términos antes del alta, D-041 §10) | Completar el alta con 18+ y términos | Servidor | Hasta confirmar el correo o caducar; se purga al caducar (TTL a fijar en el contrato) |
| **`nearby_seen`** (qué personas vio cada observador en `/nearby` en la sesión) | Exigido para enviar interés, sintonizar y reportar (relación con el objetivo, D-042 §5, §6) | Servidor | Solo la sesión/ventana necesaria; se borra con la sesión o la cuenta (valor exacto en el contrato) |
| **`ListenerVeto`** (veto oculto tras "Cortar sintonías", D-042 §1) | Impedir que los oyentes cortados vuelvan a sintonizar con ese dueño | Servidor | **30 días**; nunca se devuelve al dueño ni al oyente; se borra con la cuenta de cualquiera de las dos partes |
| **Instantánea cifrada del contacto revelado** (copia en `MatchChoice`, D-042 §7) | Que la contraparte vea el contacto aunque el original cambie | Servidor, **cifrada a nivel de campo** | Solo la lee el cliente de la contraparte hasta archivar la coincidencia (`agreed` → `ended`, 7 días) y, **por reporte**, moderación (acceso auditado); se **borra a los 30 días** junto con el par |
| **Hash de baneo/evasión** (R15; **solo antes del lanzamiento público**, D-042 §9) | Evitar que una sanción, exclusión o bloqueo recibido se evada borrando la cuenta; cooldown tras intento de menor | Servidor | **30–90 días** por sanción, exclusión o bloqueo recibido; no se usa en la beta. Añade datos a la etiqueta de privacidad |
| **Token APNs** y preferencia de notificaciones "Coincidencias" | Enviar el push de coincidencia/acuerdo (`match_created`, `match_agreed`; ≤ 10/día, sin `loc-args`, D-042 §12) | Servidor | Hasta cerrar sesión, desactivar o borrar la cuenta |
| **Identificador de analítica** (F61) | Medir uso y errores | Servidor/proveedor | Seudónimo; sin contactos ni frases; se borra con la cuenta |
| Avisos de "primera vez" vistos | No repetir explicaciones | Servidor (por cuenta) | Se borran al borrar la cuenta (D-042 §11) |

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
Modo fantasma (F40; incompatible con estar abierto a conocer; **invisible al instante**, también para quien ya tenía a la persona en sesión, D-041 §8), "Cortar sintonías" (el dueño termina todas las sintonías recibidas y los oyentes quedan vetados 30 días sin que el dueño sepa quiénes eran, D-041 §4, D-042 §1), bloqueo y reporte (F42, también desde una coincidencia), apertura `company`/`open`, "Mis contactos" (añadir, editar, borrar), terminar una coincidencia (los contactos ya revelados no se retiran), despublicar mood, desconectar Spotify, borrar cuenta inmediato (F05), exportar datos ❓ (RGPD; por definir si se ofrece en v1 o por solicitud al soporte).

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
- ❓ **Rastreo y evasión (R15):** id opaco por sesión en `/nearby`, tope de celdas por hora, hash de identificador retenido 30–90 días con cooldown, App Attest y señal de edad de Apple (18+ real): obligatorios **antes del lanzamiento público**; la beta los acepta (D-041 §9, D-042 §9). El hash de identificador y App Attest añadirán datos a la etiqueta de privacidad.
- ❓ URLs reales de términos y privacidad (`termsUrl`, `privacyUrl` de `GET /config`; `termsVersion="1"` inicial, D-042 §11).
- ❓ Rotación de `CONTACTS_ENCRYPTION_KEY`.
- ❓ Exportación de datos del usuario.
- ❓ Responsable del tratamiento y correo de contacto de privacidad.
- ❓ Revisión legal de términos de Spotify y de la política (R3); revisión legal y de App Store de los encuentros (R12); etiqueta de privacidad de Apple (sección 4).

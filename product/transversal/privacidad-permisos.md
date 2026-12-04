# Privacidad y permisos (v1)

- **Estado:** Borrador · **Última actualización:** 2026-12-03
- Recoge de forma única lo que repiten los PRD (F01, F20, F40, F60). Precedencia: `02-decisiones.md`, después `transversal/contrato-tecnico.md`, después los PRD.

## 1. Datos que trata la app
| Dato | Finalidad | Dónde | Retención |
|---|---|---|---|
| Correo / ID de Apple o Google | Cuenta y acceso | Servidor | Hasta borrar la cuenta |
| Nombre visible, avatar | Mostrarme a otros | Servidor + almacenamiento | Hasta borrar |
| Fecha de nacimiento → `isAdult`, año | Edad 18+ | Servidor | Hasta borrar |
| Mood (título, color, texto, imágenes, enlaces) | Producto | Servidor + almacenamiento | Mientras esté publicado o hasta borrar |
| Celda de ubicación (H3 res. 10, ~120 m) | Descubrimiento | Servidor (Presence) | 1 hora; < 24 h en logs |
| Tokens de Spotify | Música | **Solo en el dispositivo (Keychain)**; el servidor guarda `spotifyUserId`, `isPremium` y estado (D-033) | Hasta desconectar o borrar |
| Reportes y decisiones | Seguridad | Servidor | Tiempo legal mínimo, anonimizados |
| Aceptación de términos | Cumplimiento | Servidor | Hasta borrar |

**Nunca se recoge:** latitud/longitud exactas, ubicación en segundo plano, contactos, identificadores publicitarios.

## 2. Permisos de iOS
| Permiso | Cuándo | Texto de uso | Si se deniega |
|---|---|---|---|
| Ubicación (mientras se usa) | Onboarding, tras pantalla explicativa | "Para mostrarte moods cerca y que otros te vean si quieres. Solo usamos una zona aproximada." | Modo limitado: editar mood, sin ver ni ser visto |
| Notificaciones | Onboarding, tras explicación | "Para avisarte cuando alguien se conecte a tu mood." | La app funciona igual |
| Fototeca (PHPicker, **sin permiso**) / cámara (con permiso) | Al añadir imagen o avatar | "Para elegir imágenes para tu mood o tu avatar." | No se pueden añadir imágenes |
| Red local / otros | No se solicitan | | |

Se exige ubicación **precisa** (≤ 100 m); con precisión reducida se pide precisión temporal (RF-13 de F40, D-039).

## 3. Controles del usuario
Modo fantasma (F40), bloqueo (F42), despublicar mood, desconectar Spotify, borrar cuenta inmediato (F05), exportar datos ❓ (RGPD; por definir si se ofrece en v1 o por solicitud al soporte).

## 4. Cumplimiento
- **App Store:** 1.2 (UGC: filtro, reportar, bloquear, contacto), 4.8 (Sign in with Apple), 5.1 (privacidad, borrado de cuenta), etiquetas de privacidad (datos de ubicación aproximada, contenido de usuario, identificadores) y clasificación de edad 17+/18+.
- **RGPD:** consentimiento explícito para términos y privacidad; derechos de acceso, rectificación y supresión; encargados de tratamiento (alojamiento, moderación, Spotify) con contrato; datos en la UE.
- **Spotify y YouTube:** cumplir sus términos de desarrollador (no almacenar contenido, mostrar atribución, límites de uso); revisión legal pendiente (R3).

## 4b. YouTube (D-032)
La incrustación del reproductor puede enviar datos a YouTube/Google: se informa en la política de privacidad, con enlace a la política de Google. Los metadatos de vídeo se guardan ≤ 30 días. F07 (cuenta de YouTube) queda fuera de v1.

## 5. Textos requeridos
Política de privacidad, Términos de uso, textos de uso de permisos (`Info.plist`), pantallas explicativas de ubicación y notificaciones, aviso de modo fantasma, aviso de contenido en revisión.

## 6. Pendiente
- ❓ Exportación de datos del usuario.
- ❓ Responsable del tratamiento y correo de contacto de privacidad.
- ❓ Revisión legal de términos de Spotify/YouTube y de la política (R3).

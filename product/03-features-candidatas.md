# 03 — Features candidatas y prioridad propuesta (v1)

> Estado: **v0.2, prioridades VALIDADAS por el usuario (D-012).**
> Parte de las decisiones D-001 a D-010: v1 solo personas, conexión en directo a una entidad, mood público cercano y persistente, música con Spotify, beta cerrada.
> Prioridad: **M**ust · **S**hould · **C**ould · **W**on't (v1)

## A. Cuenta y perfil
| ID | Feature | Prio | Notas |
|---|---|---|---|
| F01 | Registro e inicio de sesión | M | Sign in with Apple obligatorio si se ofrecen otros logins sociales. |
| F02 | Perfil básico (nombre visible y avatar; sin bio, D-024) | M | |
| F03 | Conectar cuenta de Spotify (OAuth) | M | Necesaria para oír y para crear la parte musical. |
| F07 | Conectar cuenta de YouTube (opcional) | S → **aplazada fuera de v1 (D-032)** | D-011. Solo para elegir vídeos de mi cuenta; pegar un enlace no la requiere. |
| F04 | Onboarding y solicitud de permisos (ubicación, notificaciones) | M | Con explicación clara del uso de la ubicación. |
| F05 | Ajustes y borrado de cuenta | M | Borrado in-app exigido por App Store. |

## B. Crear y editar mi mood
| ID | Feature | Prio | Notas |
|---|---|---|---|
| F10 | Editor de mood (título + combinar elementos) | M | Pantalla central de creación. Título obligatorio que resume el mood (D-015). |
| F11 | Elemento: paleta de colores | M | |
| F12 | Elemento: texto | M | Hasta 280 caracteres (D-013). |
| F13 | Elemento: imágenes | M | Subida y moderación (R2). |
| F14 | Elemento: vídeo de YouTube (excluyente con la música, D-031), se pega un enlace | S | D-011. Reproducción incrustada, sin alojar vídeo propio; **solo por enlace** (F07 aplazada). Sin moderación de archivos, pero el contenido sigue sujeto a reportes (R4). |
| F15 | Elemento: música (playlist o "ahora suena") | M | D-010. Sin estilo en v1 (D-015). |
| F16 | Moods guardados y alternar entre ellos | S | Se identifican por su título (D-015). |
| F17 | Vista previa de mi mood antes de publicar | S | |

## C. Descubrimiento
| ID | Feature | Prio | Notas |
|---|---|---|---|
| F20 | Mapa de personas cercanas con su mood (color/avatar) | M | Con ubicación difuminada (F41). |
| F21 | Lista de cercanos | M | Alternativa accesible al mapa. |
| F22 | Detalle de un mood (previsualización) | M | Previsualizar sin conectar: sí, todo menos el audio (D-022) |
| F23 | Radio de proximidad configurable | S | |
| F24 | Búsqueda de moods similares (solo entre personas) | S | Sin estilo musical: similitud por colores y título/texto. ❓ criterio a definir. |
| F25 | Filtros (colores, título/texto; estilo musical en versión posterior) | C | |
| F26 | Mood agregado de un lugar | W | Con negocios, v2. |
| F27 | Búsqueda por tipo de entidad (negocios) | W | v2 (D-004). |

## D. Conexión en directo
| ID | Feature | Prio | Notas |
|---|---|---|---|
| F30 | Conectarse a un mood | M | Núcleo (D-001, D-006). |
| F31 | Desconectarse y restaurar mi mood | M | D-005. |
| F32 | Reproducción de la playlist conectada vía Spotify | M | Ver D-008/D-009. |
| F33 | Contador y lista de conectados (para el dueño) | M | D-007. |
| F34 | Actualización en tiempo real del mood al que estoy conectado | M | Requiere backend en tiempo real. |
| F35 | Expulsar o bloquear a un conectado | S | |

## E. Privacidad y seguridad
| ID | Feature | Prio | Notas |
|---|---|---|---|
| F40 | Modo fantasma | M | No aparezco en el mapa; me conecto como "Anónimo" (D-023). |
| F41 | Ubicación difuminada | M | Nunca posición exacta (R1). |
| F42 | Reportar y bloquear usuarios | M | App Store Guideline 1.2. |
| F43 | Moderación de contenido (imágenes/texto) | M | Automática y/o manual. |
| F44 | Edad mínima y consentimiento | M | R8; términos y política de privacidad. |

## F. Compartir y notificaciones
| ID | Feature | Prio | Notas |
|---|---|---|---|
| F50 | Compartir mi mood (enlace o imagen) | C | |
| F51 | Notificación: alguien se conectó a mi mood | S | |
| F52 | Notificación: un mood cercano cambió | C | |
| F53 | Favoritos o seguir a una persona | W | Sin sistema de seguidores en v1 (D-002). |
| F54 | Chat o mensajes privados | W | |
| F55 | Reacciones a un mood | C | |

## G. Plataforma y extras
| ID | Feature | Prio | Notas |
|---|---|---|---|
| F60 | Backend con tiempo real y geoconsultas | M | R6. |
| F61 | Analítica básica y registro de errores | S | |
| F62 | Lista de acceso (allowlist) de beta | M | Tope de 5 usuarios con Spotify en modo desarrollo (D-020, que corrige D-026). |
| F63 | Idiomas (es/en) | S | |
| F64 | Accesibilidad (VoiceOver, Dynamic Type, contraste) | S | Importante por el uso de colores. |
| F65 | Widget / Live Activity / Dynamic Island | C | |
| F66 | Modo oscuro | S | |

## Resumen propuesto para la v1
- **Must (25):** F01–F05, F10–F13, F15, F20–F22, F30–F34, F40–F44, F60, F62.
- **Should (11):** F14, F16, F17, F23, F24, F35, F51, F61, F63, F64, F66.
- **Could (5):** F25, F50, F52, F55, F65.
- **Won't v1 (4):** F26, F27, F53, F54.

## Puntos de duda sobre el alcance (resueltos)
1. Vídeo: enlaces de YouTube (D-011), se mantiene como Should.
2. Moods similares entre personas (F24): se mantiene como Should.
3. Previsualizar un mood sin conectarse (F22): se mantiene como Must.

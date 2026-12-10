# 03 — Features candidatas y prioridad (v1)

> Estado: **v0.5 · Última actualización: 2026-12-04 (D-042).** Revisado por **D-040** (nuevo concepto: compañía y compatibilidad por niveles), **D-041** (ronda 3) y **D-042** (ronda 4). Las prioridades de D-012 siguen siendo la base; la columna **Estado D-040** indica lo que cambia.
> Prioridad: **M**ust · **S**hould · **C**ould · **W**on't (v1). Estados: **Vigente** · **Reducida** (cambia de alcance) · **Aplazada por D-040** (a v2, ver `backlog-v2.md`) · **Retirada** (no vuelve salvo nueva decisión).
> Qué se retira y por qué: `backlog-v2.md`. La especificación anterior está en el commit `e6eed63`.

## A. Cuenta y perfil
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F01 | Registro e inicio de sesión | M | Vigente | Sign in with Apple obligatorio si se ofrecen otros logins sociales. 18+ obligatorio; con correo, fecha de nacimiento y términos **antes** del alta (D-041 §10). **El cambio de correo sale de v1** (D-041 §10). |
| F02 | Perfil básico (nombre visible y avatar; sin bio, D-024) | M | Vigente | Se añade "Mis contactos" en Ajustes (F37). |
| F03 | Conectar cuenta de Spotify (OAuth) | M | Vigente | Necesaria para oír y para la parte musical (App Remote, D-035). |
| F07 | Conectar cuenta de YouTube | — | Aplazada por D-040 (ya fuera de v1, D-032) | Sin vídeo en v1. |
| F04 | Onboarding y permisos (ubicación precisa, notificaciones opcionales) | M | Reducida | Explica la escalera de niveles en pocas pantallas; sin fototeca para moods. |
| F05 | Ajustes y borrado de cuenta | M | Vigente | Borrado in-app; borra también contactos, intereses y coincidencias. |

## B. Mi mood (estado)
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F10 | Mood: vibra (12 cerradas) + frase ≤ 60 + música + apertura (`company`/`open`) | M | Reducida | Sustituye al editor con título y combinación libre de elementos. Se publica en < 10 s. |
| F11 | Paleta de colores libre (principal + secundario) | — | Retirada (sustituida por vibras con color fijo) | Backlog. |
| F12 | Texto largo (280) y título | — | Retirada (sustituido por la frase de 60, F10) | Backlog. |
| F13 | Imágenes del mood y su moderación | — | Retirada | Backlog v2. El avatar sigue (F01). |
| F14 | Vídeo de YouTube | — | **Aplazada por D-040** | PRD marcado como aplazado. |
| F15 | Música (playlist o "ahora suena") | M | Vigente | App Remote (D-035), consentimiento de compartir; sin exclusión con vídeo (no hay vídeo). |
| F16 | Moods guardados y alternar entre ellos | — | **Aplazada por D-040** | Un mood activo basta. PRD marcado como aplazado. |
| F17 | Vista previa de mi mood antes de publicar | S | Vigente | Integrada en F10 (RF-09). |
| F18 | Asistente "¿Te ayudo a conectar con tu vibra?" | — | **Experimento** (2026-12-10) | Idea del usuario en sus creatividades: un asistente que ayuda a elegir la vibra al crear el mood. Sin definir; se estudiará más adelante. |

## C. Descubrimiento
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F20 | Mapa de personas cercanas (vibra, icono, frase) y **compañía (nivel 0)** | M | Reducida + ampliada | Resumen "N parecido, M igual"; celdas H3 res. 10 (D-039). |
| F21 | Lista de cercanos | M | Vigente | Alternativa accesible al mapa. |
| F22 | Detalle de un mood | M | Reducida | Vibra, frase, música, apertura, compatibilidad; botones Sintonizar / Me apetece conocerte. Sin imágenes ni vídeo. |
| F23 | Radio de proximidad configurable | — | Retirada (aplazada a v2) | Radio fijo de 500 m. |
| F24 | Moods similares por color y título (ΔE2000 + Jaccard) | — | Retirada (sustituida por compatibilidad por vibra y familia, F35) | Backlog. |
| F25 | Filtros (colores, título/texto) | — | Retirada | Sin título ni texto largo. |
| F26 | Mood agregado de un lugar | W | Aplazada (v2) | Con negocios. |
| F27 | Búsqueda por tipo de entidad (negocios) | W | Aplazada (v2) | D-004. |

## D. Sintonizar (nivel 1)
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F30 | **Sintonizar** con un mood (antes "Conectarse", Invitado/Match) | M | Reducida | Sin Invitado/Match, sin anónimo; mi mood no cambia. Incluye **"Cortar sintonías"** (el dueño termina todas las recibidas, D-041 §4) con **veto oculto de 30 días** para los oyentes cortados (`404`, D-042 §1) y caducidad a las 2 h fuera de radio (`out_of_range`, visible como `ended`). `POST /connections` exige `nearby_seen` y sigue el mismo orden de errores que los intereses (D-042 §5). |
| F31 | Dejar de sintonizar | M | Reducida | Sin restaurar mi mood (no se modifica). |
| F32 | Reproducción de la música del mood vía Spotify | M | Vigente | D-008/D-009/D-035. |
| F33 | **Contador** de quien sintoniza (sin lista) | M | Reducida | Solo cifra y **solo para el dueño** (`listenersCount`, D-041 §3); la lista de conectados se retira. |
| F34 | Actualización en tiempo real | M | Vigente | |
| F35 (antiguo) | Expulsar o bloquear a un conectado; veto de 24 h | — | **Retirada** | Sin lista de quien sintoniza no hay a quién expulsar. El número F35 se reutiliza (sección H). |

## E. Privacidad y seguridad
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F40 | Modo fantasma | M | Reducida | Ver y sintonizar sin aparecer; **incompatible con `open`**; ya no hay "Anónimo". |
| F41 | Ubicación difuminada (celdas H3 res. 10) | M | Vigente | Nunca posición exacta (R1). |
| F42 | Reportar y bloquear usuarios | M | Ampliada | También desde la coincidencia ("Esto no va bien"). |
| F43 | Moderación de contenido | M | Reducida | Solo la **frase** (síncrona) y nombre/avatar; sin imágenes de mood. |
| F44 | Edad mínima 18+ y consentimiento | M | Vigente | R8; términos y política de privacidad. |

## F. Compartir y notificaciones
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F50 | Compartir mi mood (enlace o imagen) | C | Vigente (Could) | Sin cambios; no entra en v1 salvo holgura. ❓ revisar si encaja con "sin recompensa vacía". |
| F51 | Notificaciones: **coincidencia creada** y **acuerdo alcanzado** (sin nombres) | S | Reducida | Se retira "alguien se conectó" y las agrupadas. |
| F52 | Notificación: un mood cercano cambió | — | Retirada | Presión y ruido; contrario al concepto. |
| F53 | Favoritos o seguir a una persona | W | Vigente (Won't) | Sin seguidores (D-002). |
| F54 | Chat o mensajes privados | W | Vigente (Won't) | La app presenta y se retira (D-040). Backlog solo si hay demanda. |
| F55 | Reacciones a un mood | — | Retirada | Recompensa vacía: contrario al principio 1 de la visión. |

## G. Plataforma y extras
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F60 | Backend con tiempo real y geoconsultas | M | Ampliada | Se añaden intereses, coincidencias, contactos cifrados y trabajos de caducidad. D-042: `GET /config {termsVersion, termsUrl, privacyUrl}`, `TIME_SCALE` en staging, "ahora suena" caduca a 10 min. |
| F61 | Analítica básica y registro de errores | S | Vigente | Sin contactos ni frases; avisos de "primera vez" por cuenta (D-042 §11). |
| F62 | Lista de acceso (allowlist) de beta y datos simulados | M | Vigente | Tope de 5 usuarios (D-030); simulados imprescindibles. |
| F63 | Idiomas (es/en) | S | Vigente | |
| F64 | Accesibilidad | S | Vigente | Vibra = color + icono + nombre. |
| F65 | Widget / Live Activity / Dynamic Island | C | Vigente | |
| F66 | Modo oscuro | S | Vigente | |

## H. Abierto a conocer, coincidencia y encuentro (nuevo, D-040)
| ID | Feature | Prio | Estado D-040 | Notas |
|---|---|---|---|---|
| F35 | **Interés y coincidencia** (doble ciego estricto, compatibilidad por vibra) | M | Nueva | `features/F35-coincidencia-y-encuentro.md`. D-041: respuesta siempre `pending`, coincidencia con retraso de 1–10 min, `agreed` archivado a los 7 días. D-042: sin `expiresAt` al cliente, límite de 3 de la otra persona espera hueco, orden de errores uniforme con `nearby_seen`, `proximity` como instantánea. |
| F36 | **Elegir cómo conocerse** (quedar en persona / compartir contacto) | M | Nueva | Ambas a la vez, revelado simultáneo. |
| F37 | **Contactos del perfil** (hasta 4, cifrados) | M | Nueva | Ajustes → "Mis contactos" (F01). |
| F38 | **Seguridad del encuentro** (avisos, "Esto no va bien", bloqueo, reincidencia) | M | Nueva | Con F40; exclusión de 30 días por reincidencia (D-041 §5); solo `remove_content`, `suspend` y `ban` cuentan como reporte aceptado y `hiddenByReports` es sanción provisional (D-042 §6); coincidencias retenidas 30 días para bloquear/reportar (D-042 §7); revisión legal/App Store pendiente. R15 (rastreo y evasión) obligatorio antes del lanzamiento público. |

## Resumen para la v1 (tras D-040 y D-041)
- **Must (26):** F01–F05 (excepto F07), F10, F15, F20–F22, F30–F34, F35–F38, F40–F44, F60, F62.
- **Should (6):** F17, F51, F61, F63, F64, F66.
- **Could (2):** F50, F65.
- **Won't v1 / v2 (4):** F26, F27, F53, F54.
- **Aplazadas por D-040:** F07, F14, F16 (más las retiradas con destino backlog: F11, F12, F13, F23, F24, F25, F35 antiguo, F52, F55).

## Puntos de duda sobre el alcance
1. La compatibilidad por **gusto musical** queda fuera de v1 (D-035; backlog).
2. **Conocer a distancia** (ampliar radio a ciudad o mundo) queda para después de la beta.
3. Revisión legal y de la política de Apple sobre apps de encuentros antes del lanzamiento público (R12).

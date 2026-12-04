# 00 — Visión del producto

> Estado: **v0.3** · Última actualización: 2026-12-04 (D-042) · Alineada con D-001 … D-042 (concepto nuevo en **D-040**; D-041 y D-042 cierran las rondas 3 y 4).

## 1. Nombre
**Mood** (nombre de trabajo, D-028). El nombre comercial se cierra antes del lanzamiento, tras comprobar disponibilidad en App Store y dominios.

## 2. Idea en una frase
Una app iOS social que **huye de la recompensa vacía** (likes, contadores públicos, seguidores) y conecta a personas **compatibles por su mood**, en la vida real o por contacto, en **niveles de conexión que elige cada una**: desde sentirse acompañado hasta conocerse.

## 3. Por qué alguien comparte su mood
- **Ser visto y sentir compañía:** saber que hay gente alrededor con un mood parecido o igual al mío.
- **Que alguien sintonice conmigo:** que otra persona viva mi ambiente (color y música) sin tener que hablar.
- **Conocer gente compatible, cuando me apetece:** hay días en que quiero conocer a alguien con mi mismo mood; otros solo quiero compañía.
Compartir tiene que costar **menos de 10 segundos** y verse bien sin esfuerzo (como un filtro): se elige una vibra, no se redacta contenido.

## 4. Glosario
| Concepto | Definición |
|---|---|
| **Entidad** | Quien tiene un mood. En v1 solo **personas**; los negocios llegan en v2 (D-004). |
| **Mood** | **Estado** de una persona: una **vibra** de un conjunto cerrado de 12 (que define el color), una **frase** opcional (≤ 60), una **música** opcional de Spotify y una **apertura** (`company` = solo compañía, `open` = abierto a conocer). Sin título largo, texto, imágenes ni vídeo (backlog). |
| **Vibra y familia** | 12 vibras agrupadas en 4 familias (`calm`, `energy`, `joy`, `reflective`); base de la compatibilidad (F10 §4.1, F35 §4). |
| **Proximidad** | Radio fijo de **500 m** con celdas H3 resolución 10 calculadas en el dispositivo (D-021, D-022, D-039). |
| **Compañía** | Dato agregado: cuántas personas cercanas tienen mi misma vibra o una de mi familia (nivel 0). |
| **Sintonizar** | Ver y escuchar en directo el mood de otra persona sin cambiar el mío; ella solo sabe **cuántas** personas sintonizan (nivel 1, F30) y puede **cortar sintonías**: los oyentes cortados no pueden volver a sintonizar con ella durante 30 días, sin que ella sepa quiénes eran (D-042 §1). |
| **Interés / coincidencia** | Con ambas partes abiertas y compatibles, "me apetece conocerte" es **doble ciego**: solo si es mutuo nace la **coincidencia** (nivel 2, F35). |
| **Conocerse** | Tras la coincidencia cada persona elige **quedar en persona** y/o **compartir un contacto** (Instagram, WhatsApp...). La app no tiene chat (nivel 3, F35). |
| **Modo fantasma** | Veo y sintonizo sin aparecer en el mapa; incompatible con estar abierto a conocer (D-023, D-040). Impide sintonías nuevas hacia mí; `company` no (D-041 §4, D-042 §12). |
| **Lugar** | Mood agregado de un sitio; v2 (F26). |

## 5. Escalera de conexión (D-040)
| Nivel | Qué es | Qué se siente |
|---|---|---|
| 0 · Compañía | Publico mi mood y veo cuánta gente cerca está en un mood parecido | "No estoy solo" |
| 1 · Sintonizar | Veo y oigo el mood de otra persona | "Entro en su mundo / alguien me escucha" |
| 2 · Abierto a conocer | Interés con doble aceptación entre personas compatibles | "Esta persona también quiere" |
| 3 · Conocerse | Quedar y/o compartir contacto; fuera de la app | Conocer de verdad |
Cada nivel es opcional y el usuario decide hasta dónde sube. Conectar a distancia (virtual) es la ampliación natural del nivel 2 y queda para después de la beta.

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
- **≥ 80 %** publican un mood el primer día; criterio de primer día: ≥ 4 de 5 testers (D-041 §11). Los "< 10 s" se miden **de abrir el editor a publicar** (D-042 §10).
- **≥ 10 sintonías** reales y **≥ 1 coincidencia completa** (= coincidencia en estado `agreed`, D-041 §11). Staging usa datos simulados (F62) y puede acelerar **todas** las caducidades con `TIME_SCALE` (D-042 §10); **producción no tiene usuarios simulados**.
- **p95 < 2 s** de propagación del mood a quien sintoniza.
- Cero incidentes de privacidad (nunca se expone posición exacta, ni un contacto sin doble aceptación, ni se rompe fantasma o bloqueo) — requisito, no objetivo. "Cero incidentes" = ninguno **fuera de los riesgos aceptados de R15** (rastreo y evasión en la beta, D-041 §9, D-042 §9).

## 11. Principios de producto
1. **Sin recompensa vacía:** no hay likes, seguidores ni contadores públicos de reacciones; solo compañía agregada y conexiones mutuas.
2. **Expresarse cuesta casi nada:** se elige, no se redacta.
3. **Privacidad y consentimiento por diseño:** nunca la posición exacta; nada se revela sin aceptación mutua.
4. **Cada persona decide su nivel** y puede bajar o salir sin explicaciones.
5. **Presencia, no archivo:** el mood es efímero y local.
6. **Reproducible:** cada decisión está documentada.

## 12. Riesgos conocidos
Ver `01-riesgos-y-preguntas-abiertas.md`. Nuevos con D-040: seguridad en encuentros y datos de contacto entre desconocidos, política de Apple para apps de encuentros, masa crítica para que la compatibilidad funcione, y revisión legal antes de lanzar.

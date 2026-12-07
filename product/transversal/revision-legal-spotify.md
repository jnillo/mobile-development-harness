# Revisión de condiciones de Spotify (R3) — análisis para el producto

- **Estado:** análisis documental del 2026-12-03. **No es asesoramiento legal.** Interpreta el texto publicado; lo ambiguo debe confirmarse **por escrito con Spotify** y/o con un abogado antes de lanzar públicamente.
- **Fuentes:** Developer Terms v10 y Developer Policy (15-may-2025), Design & Branding Guidelines, Widget Terms v2.0 (2014).
- **Cláusulas** citadas como "Policy III.x" / "Terms IV.x".

> **Nota D-045 (2026-12-07):** el camino principal pasa a **enlace + oEmbed + «Abrir en Spotify»**: cada oyente reproduce en su propia app y cuenta, sin que Mood use la API de reproducción. Se mantienen consentimiento, atribución y metadatos temporales. **Pendiente de confirmar con Spotify/abogado:** que guardar título y portada obtenidos por oEmbed cumple la política de almacenamiento.

## 1. Resumen ejecutivo
1. **Vídeo de YouTube + música de Spotify en el mismo mood es el riesgo mayor** (Policy III.5 y III.6). El texto es ambiguo; la lectura más prudente lo desaconseja.
2. **Un Spotify "Streaming SDA" no puede monetizarse** (sin anuncios, pagos dentro de la app ni venta del acceso; Policy IV.2). Compromete el modelo de negocio y refuerza la idea de **Apple Music para el lanzamiento**.
3. **Compartir lo que escucha una persona con otras** exige consentimiento explícito de esa persona (Terms V.4) y obliga a **cada oyente a reproducir con su propia cuenta Premium y a su ritmo** (Policy III.4): el diseño D-008/D-009 ya lo cumple.
4. **Atribución y diseño obligatorios:** logo de Spotify, enlace de vuelta, carátula sin modificar (nada de superponer, difuminar ni recortar).
5. **Almacenamiento:** solo lo estrictamente necesario y temporal; borrado en 5 días al desconectar.

## 2. Cláusula por cláusula
| Cláusula | Qué dice (resumen) | Efecto en Mood | Riesgo |
|---|---|---|---|
| **Policy III.6** | "No sincronizar ninguna grabación con ningún medio visual" (incluye anuncios, cine, TV, presentaciones, vídeo). "Medio visual" no está definido. | Un mood puede mostrar a la vez música + **carrusel de imágenes** (presentación) + **vídeo** + colores. Si suenan a la vez de forma coordinada, podría interpretarse como sincronización. | **Alto** (vídeo), **Medio** (imágenes) |
| **Policy III.5** | "No crear ningún producto integrado con streams o contenido de otro servicio." | Combinar Spotify con **YouTube** en un mismo producto/pantalla podría leerse como integración con otro servicio. | **Alto** |
| **Policy III.4** | No una app que reproduzca contenido de una única fuente a varios oyentes simultáneos. | **Match/Invitado con "ahora suena"**: si sincronizáramos la posición de la pista entre todos sería emisión. D-008 (misma playlist, cada uno a su ritmo, cuenta propia) lo evita. | Bajo si se respeta D-008 |
| **Policy III.7** | No mezclar ni solapar contenido de Spotify con otro audio. | El audio de un vídeo de YouTube **no debe sonar a la vez** que Spotify. | Alto si ambos suenan |
| **Policy III.10 y IV.2** | Uso personal y no comercial; en Streaming SDA, **no vender la app o el acceso, ni comercio dentro de la app, ni vender publicidad o patrocinios.** | Sin suscripciones, compras ni anuncios en una app con reproducción Spotify. Los **negocios (v2)** que pongan música "en público" chocan con el uso personal. | **Alto** para modelo de negocio y v2 |
| **Terms V.4** | Datos personales de Spotify (playlists, lo que escucho) solo con consentimiento explícito del usuario para cada uso. | Publicar mi playlist o "ahora suena" para otros requiere un **consentimiento explícito** claro en el editor. | Medio (se resuelve con diseño) |
| **Terms IV.3.1 / IV.3.2** | Guardar solo lo "estrictamente necesario"; solo caché temporal de metadatos y carátulas; no indefinido. | `MoodMusic` guarda título, artista y carátula: **limitar a URI + metadatos con caducidad** y refrescar. | Medio |
| **Terms V.8 y Apéndice A.5** | Desconexión fácil; borrar datos personales en 5 días tras desconectar. | F01 RF-16/19 ya prevé desconectar; añadir borrado en ≤ 5 días. | Bajo |
| **Policy II.4 y II.5** | Atribuir a Spotify con su marca; enlace de vuelta a la playlist/álbum; no reproducir sin mostrar carátula y metadatos. | Todo lugar con música muestra logo, carátula, metadatos y "Abrir en Spotify". | Bajo (diseño) |
| **Design Guidelines** | Carátula sin animar, deformar, recortar, difuminar ni superponer; esquinas 4/8 px; solo controles de play/pausa; verde solo sobre negro o blanco. | La tarjeta del mood no puede tintar ni difuminar la carátula; no usar la carátula como fondo con efecto. | Bajo (diseño) |
| **Policy III.13** | No analizar contenido ni crear perfiles de usuarios con él. | F61: no medir qué música se escucha; solo si un mood tiene el elemento música. F24 sin música (ya decidido). | Bajo |
| **Policy III.14, Terms IV.2.2.a** | No usar contenido de Spotify para entrenar IA. | Ningún modelo ni moderación puede ingerir su contenido. | Bajo |
| **Policy III.11** | No imitar el núcleo de la experiencia de Spotify. | La reproducción se delega en Spotify; no replicamos un reproductor completo. | Bajo |
| **Policy VI y Branding** | El nombre no debe empezar por "Spot" ni incluir "Spotify". | "Mood" es válido. | Ninguno |
| **Terms V.14** | Contenido de terceros: DMCA y aviso y retirada. | Imágenes de usuarios: necesitamos agente designado y procedimiento de retirada (aplica con o sin Spotify). | Medio |
| **Widget Terms (2014)** | Reproductor incrustado, sin ads, sin sincronizar. | No usarlo; documento antiguo. | n/a |

## 3. Qué significa para el diseño
**Opciones para vídeo + música (decisión de producto):**
- **A. Combinable con salvaguardas:** se mantiene como en F10, pero el vídeo se muestra con **audio silenciado cuando suena música**, **sin autoplay**, el carrusel **no avanza automáticamente al ritmo de la música**, y se pide confirmación escrita a Spotify. Menor cambio, riesgo residual por III.5.
- **B. Mutuamente excluyentes:** un mood puede tener **música o vídeo, no ambos**. Elimina el riesgo directo de III.5/III.6/III.7 con vídeo; mantiene imágenes y colores.
- **C. Sin vídeo en v1:** F14 sale de v1; se retoma tras aclarar con Spotify o con otro proveedor de música.

**Cambios seguros que se aplican igualmente:**
1. Consentimiento explícito al añadir playlist o "ahora suena" (F15/F10).
2. Metadatos de música con caducidad; guardar URI y pedir lo demás en el momento; borrado en ≤ 5 días al desconectar (F15, F01, modelo de datos).
3. Atribución y reglas de carátula en `diseno-ux.md`; enlace "Abrir en Spotify" en cada vista con música.
4. Prohibido sincronizar posición de pista entre usuarios (reafirma D-008).
5. F61 no registra contenido musical; solo presencia del elemento.
6. Procedimiento DMCA y agente designado (F43/F40).
7. Monetización: **ninguna** mientras la app transmita Spotify; documentarlo en la visión.

## 4. Preguntas para enviar a Spotify (soporte de desarrolladores, por escrito)
1. ¿Mostrar imágenes del usuario o un vídeo incrustado de YouTube **en la misma pantalla** que una playlist en reproducción se considera "sincronizar con medios visuales" (III.6) o "integrar con otro servicio" (III.5)?
2. ¿Compartir con otros usuarios de la app **la playlist o la pista actual** de un usuario, con su consentimiento, y permitir que cada uno la reproduzca con su cuenta Premium, es un uso permitido?
3. ¿Qué se considera "estrictamente necesario" para guardar IDs y nombres de pistas/playlists en nuestro backend?
4. ¿Una app **gratuita y sin anuncios** con cuentas de negocio de pago (v2) estaría permitida?
5. ¿Hay un camino para apps de organizaciones pequeñas hacia el modo ampliado por debajo de 250 000 usuarios?

## 5. Conclusiones
- Con **Spotify**, la v1 es viable **como beta cerrada de 5 usuarios, sin monetización**, siempre que se resuelva la combinación música + vídeo y se apliquen los cambios seguros.
- Para **lanzamiento público y negocio de pago** hay que prever un **segundo proveedor** (Apple Music/MusicKit) y revisar sus condiciones con el mismo método antes de comprometerlo.
- Recomendación: **opción B** (música o vídeo, no ambos) en v1: es la más segura y se puede relajar si Spotify confirma por escrito.

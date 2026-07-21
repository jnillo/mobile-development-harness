# 🔄 Flujo: Nuevo juego mobile (idea → lanzamiento)

Recorrido de referencia para un videojuego mobile, con las diferencias clave frente a una app de utilidad (más peso de Diseño de Juegos, Game Developer y QA Manual).

## Fase 1 — Concepto
1. **Usuario** describe el concepto de juego al **Orquestador Jefe**.
2. **Diseño de Juegos** desarrolla el concepto en un GDD inicial: mecánica principal, game loop, público objetivo.
3. **Modelo de Negocio** define el modelo de monetización (IAP, anuncios, híbrido, battle pass) coherente con el género.
4. **Branding** propone naming, tono visual/narrativo y estilo artístico general.

*Checkpoint: concepto de juego, género y modelo de monetización aprobados.*

## Fase 2 — Diseño detallado
5. **Diseño de Juegos** completa el GDD: progresión, dificultad, economía interna.
6. **Arquitecto Mobile** decide el motor (Unity, Godot u otro) y la arquitectura del proyecto.
7. **Diseño UX/UI** diseña menús, HUD y pantallas no-jugables (tienda, ajustes, perfil).
8. **Cobros y Pagos** define los productos de pago (monedas, packs, suscripción/battle pass).
9. **Legal** revisa implicaciones de la economía interna (posibles mecanismos tipo loot box) y empieza los documentos legales.

*Checkpoint: GDD y economía interna aprobados antes de producción a gran escala.*

## Fase 3 — Producción
10. **Game Developer** implementa las mecánicas, niveles y sistemas descritos en el GDD.
11. **Backend/API** implementa el backend si el juego requiere cuentas, guardado en la nube, leaderboards o multijugador.
12. **QA Automatización** cubre la lógica de juego crítica y sistemas de economía con tests automatizados.
13. **DevOps/CI-CD** configura builds de prueba (TestFlight / Internal Testing) para playtesting recurrente.

## Fase 4 — Playtesting
14. **QA Manual** realiza playtesting con distintos perfiles de jugador, evaluando específicamente: dificultad percibida, sensación de progreso, y si la monetización se siente justa o agresiva.
15. **Diseño de Juegos** ajusta el balanceo según los hallazgos de playtesting.
16. **Legal** finaliza documentos legales y verifica cumplimiento de clasificación de edad y avisos de compras integradas.

*Checkpoint: el juego "se siente bien" según playtesting real, no solo funciona técnicamente.*

## Fase 5 — Lanzamiento
17. **Marketing/ASO** prepara ficha de la store, vídeo de gameplay y estrategia de soft launch por mercado si aplica.
18. **DevOps/CI-CD** sube la build final a las stores.
19. **Gestor de Proyecto** coordina el calendario de soft launch → lanzamiento global.

*Checkpoint final: aprobación explícita del usuario antes de enviar a revisión y lanzar campañas.*

## Fase 6 — Live ops (post-lanzamiento)
20. **Finanzas** y **Modelo de Negocio** monitorizan ARPDAU, retención D1/D7/D30 y LTV reales.
21. **Diseño de Juegos** y **Game Developer** planifican nuevo contenido/eventos en vivo.
22. **Marketing/ASO** itera campañas de adquisición según los datos de retención reales.

# 🔄 Flujo: Nueva app de utilidad (idea → lanzamiento)

Recorrido de referencia de cómo el harness colabora para llevar una app que resuelve una necesidad diaria del usuario desde la idea hasta el lanzamiento en las stores.

## Fase 1 — Definición
1. **Usuario** describe la idea y la necesidad que resuelve al **Orquestador Jefe**.
2. **Modelo de Negocio** propone el modelo de monetización (freemium, suscripción, pago único) y el posicionamiento frente a comparables.
3. **Finanzas** valida que el modelo es sostenible dado el presupuesto/plazo del usuario.
4. **Branding** propone naming, tono y sistema visual básico.

*Checkpoint de validación humana: nombre, modelo de negocio y presupuesto aprobado.*

## Fase 2 — Diseño y arquitectura
5. **Arquitecto Mobile** decide el stack (nativo/multiplataforma) y la arquitectura.
6. **Diseño UX/UI** diseña los flujos clave y las pantallas, aplicando la marca de Branding.
7. **Legal** revisa qué datos/permisos implicará el diseño y empieza el borrador de Política de Privacidad.
8. **Cobros y Pagos** define la estructura de productos de pago si aplica.

*Checkpoint: flujos de usuario y arquitectura aprobados antes de escribir código de producción.*

## Fase 3 — Construcción
9. **Backend/API** implementa la capa de servidor.
10. **Dev iOS** y **Dev Android** implementan las pantallas y lógica sobre la arquitectura definida.
11. **QA Automatización** construye la suite de tests en paralelo al desarrollo, no al final.
12. **DevOps/CI-CD** configura los pipelines y builds de prueba (TestFlight / Internal Testing).

## Fase 4 — Validación
13. **QA Manual** simula distintos perfiles de usuario sobre la build de prueba y reporta hallazgos.
14. Los hallazgos se resuelven con el departamento de Ingeniería correspondiente.
15. **Legal** finaliza Política de Privacidad y Términos, y verifica declaraciones de privacidad de las stores.

*Checkpoint: build estable, documentos legales listos, sin bugs bloqueantes.*

## Fase 5 — Lanzamiento
16. **Marketing/ASO** prepara la ficha de la store (textos, capturas) y el plan de lanzamiento.
17. **DevOps/CI-CD** sube la build final a App Store Connect / Google Play Console.
18. **Gestor de Proyecto** coordina el calendario de publicación y las campañas iniciales de Marketing.

*Checkpoint final: el usuario aprueba explícitamente el envío a revisión de las stores y el inicio de campañas de pago.*

## Fase 6 — Post-lanzamiento
19. **Finanzas** y **Modelo de Negocio** monitorizan las métricas reales frente a las hipótesis iniciales.
20. **QA Manual/Automatización** siguen cubriendo nuevas versiones.
21. **Marketing/ASO** itera campañas según CAC/retención reales.

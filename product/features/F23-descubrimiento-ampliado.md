# F23 — Descubrimiento ampliado (RETIRADO de v1 por D-040)

- **ID:** F23 (radio configurable), F24 (moods similares), F35 antiguo (expulsar a un conectado)
- **Estado:** **APLAZADO / RETIRADO** (D-040) · **Prioridad v1:** — (fuera de v1) · **Última actualización:** 2026-12-04

> **Este PRD ya no forma parte de v1.** D-040 retira todo su contenido y no queda ningún requisito vigente aquí. La especificación completa está en el commit `e6eed63` (`git show e6eed63:product/features/F23-descubrimiento-ampliado.md`) y la tabla de retiradas en `product/backlog-v2.md`.

| Parte original | Destino | Motivo |
|---|---|---|
| F23 · Radio configurable (150/300/500 m, `User.searchRadius`) | Backlog v2 | El radio es **fijo de 500 m** (F20). Complejidad de celdas sin valor claro en la beta. |
| F24 · Moods similares (color + título, ΔE2000 + Jaccard) | Sustituido | La compatibilidad es por **vibra y familia** ("Mismo mood" / "Mood parecido"), ver F10 §4 y F35 §4. Similitud ΔE/Jaccard en backlog. |
| F35 antiguo · Expulsar a un conectado y veto de 24 h | Retirado | No hay lista de quien sintoniza (F30); solo contador. Si surge acoso, se reevalúa. El número F35 pasa a "Abierto a conocer, coincidencia y encuentro". |

## Reglas que se mantienen (ya recogidas en otros PRD)
- **Orden y agrupación** de la lista y el mapa: por tramo de distancia con orden aleatorio estable por sesión, y agrupación por centro de celda → F20 §5 y RF.
- **"Lo que no se ve no se conecta":** solo se puede iniciar una sintonía (F30) o un interés (F35) con quien aparece en mapa/lista dentro del radio fijo; una sintonía ya iniciada se mantiene aunque la persona se aleje (F30 RF-02, D-016).

## Criterios de aceptación
Ninguno en v1. Los de la versión anterior se descartan.

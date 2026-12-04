# F23 — Descubrimiento ampliado: radio, similares y expulsar

- **ID:** F23 (radio configurable), F24 (moods similares), F35 (expulsar a un conectado)
- **Estado:** Borrador · **Prioridad v1:** Should · **Última actualización:** 2026-12-03

## 1. Objetivo
Dar al usuario más control sobre qué ve (radio y similitud) y sobre quién está conectado a su mood (expulsar), sobre la base de F20–F22 y F30–F34.

## 2. Alcance
**Incluye:** reducir el radio de descubrimiento, ordenar/filtrar por similitud, expulsar a un conectado.
**No incluye:** ampliar más de 500 m, filtros avanzados (F25, Could), similitud por música (pendiente del spike), moods similares de negocios (v2).

## 3. Decisiones (D-029)
- **F23:** el radio máximo sigue siendo **500 m** (D-021); el usuario puede **reducirlo** a 150, 300 o 500 m. No se puede aumentar (limitación de celdas y privacidad).
- **F24:** similitud por **color principal + palabras del título** (decisión del usuario); solo entre personas cercanas.
- **F35:** expulsar **desconecta** y se ofrece **bloquear** (flujo F42); **veto de 24 h tras 3 expulsiones del mismo dueño** (RF-15, D-029, a validar).

## 4. Requisitos funcionales
### F23 · Radio configurable
- **RF-01:** Ajustes → "Radio de búsqueda": 150, 300 o 500 m (predeterminado 500). El cambio filtra mapa y lista; no cambia lo que otros ven de mí.
- **RF-02:** Se aplica por anillos H3 (resolución 10): 150 m = `gridDistance ≤ 1`, 300 m = `≤ 2`, 500 m = `≤ 4` (`contrato-tecnico.md` §4).
- **RF-03:** La preferencia se guarda en la cuenta y se aplica de inmediato sin reiniciar la app.
- **RF-04:** **Lo que no se ve no se conecta:** con un radio reducido solo se puede iniciar conexión con quien aparece en mapa/lista (D-021, D-033); una **conexión ya iniciada se mantiene** aunque el radio se reduzca o la persona se aleje.

### F24 · Moods similares
- **RF-05:** En el detalle de mi mood o desde "Cerca" se activa **Similares**, que ordena los cercanos por parecido a mi mood activo.
- **RF-06:** Parecido = media ponderada de (a) distancia entre colores principales en espacio perceptual (p. ej. CIELAB) y (b) coincidencia de palabras del título normalizadas (sin tildes, mayúsculas ni palabras vacías). Pesos iniciales 60 % color / 40 % título; configurables en servidor.
- **RF-07:** Se muestra un indicador de parecido (p. ej. "Muy parecido", "Parecido") sin porcentaje exacto.
- **RF-08:** Si no tengo mood activo, se ofrece publicar uno; los cercanos sin color usan el neutro.
- **RF-09:** La búsqueda se calcula en el servidor sobre los mismos cercanos de F20 (máx. 100) y respeta fantasma, bloqueos y filtros.
- **RF-10:** El usuario puede ordenar la lista por cercanía (predeterminado) o por parecido.

### F35 · Expulsar a un conectado
- **RF-11:** En la lista del dueño (F33), cada conectado tiene "Expulsar". Aplica también a anónimos.
- **RF-12:** Expulsar cierra la conexión con `endReason = expelled`; la persona ve "La conexión terminó" (mensaje genérico, sin saber el motivo).
- **RF-13:** Tras expulsar se ofrece **Bloquear** (F42); sin bloqueo, la persona puede volver a conectarse.
- **RF-14:** El dueño en Match también puede expulsar; las conexiones Match del expulsado restauran su mood previo (D-005).
- **RF-15:** Un usuario expulsado repetidamente (≥ 3 veces por el mismo dueño en 24 h) no puede reconectarse a ese dueño durante 24 h ❓ (anti-acoso, a validar).
- **RF-16:** Las expulsiones se registran para moderación (no son un reporte).

## 5. Datos
`User.searchRadius` (150|300|500); cálculo de similitud sin almacenar; `Connection.endReason` incluye `expelled`.

## 6. Criterios de aceptación
- [ ] Dado un radio de 150 m, entonces solo veo cercanos del primer tramo.
- [ ] Dado un radio reducido, cuando me conecto a alguien a 400 m, entonces no puedo (fuera de mi radio visible) y no aparece.
- [ ] Dados dos cercanos, uno de color parecido y título parecido, entonces aparece antes en "Similares".
- [ ] Dado que no tengo mood, cuando abro Similares, entonces se me ofrece publicar uno.
- [ ] Dado un conectado, cuando lo expulso, entonces se desconecta y ve "La conexión terminó".
- [ ] Dado el flujo de expulsar, entonces se me ofrece bloquear.
- [ ] Dado un conectado anónimo, cuando lo expulso, entonces se desconecta igual.
- [ ] Dado que expulso a alguien en match, entonces su mood previo se restaura.

## 7. Dependencias
F20–F22, F30–F34, F40, F42. **Abiertas:** ❓ pesos de similitud y umbrales de "parecido" (se afinan con datos de beta); ❓ regla anti-acoso RF-15; ❓ similitud musical tras el spike.

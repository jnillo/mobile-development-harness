# F51 — Plataforma: notificaciones, analítica, idiomas, accesibilidad y modo oscuro

- **ID:** F51 (notificación de conexión), F61 (analítica y errores), F63 (idiomas), F64 (accesibilidad), F66 (modo oscuro)
- **Estado:** Borrador · **Prioridad v1:** Should · **Última actualización:** 2026-12-03

## 1. Objetivo
Completar la experiencia de plataforma de la v1: avisar al dueño de nuevas conexiones, medir el uso y los errores respetando la privacidad, y asegurar que la app es accesible, bilingüe y usable en claro y oscuro.

## 2. Decisiones por defecto (D-029; revisables)
- **F51:** notificación push cuando alguien se conecta a mi mood, **agrupadas** y sin revelar identidad de anónimos; configurable.
- **F61:** analítica **propia en el servidor** (sin SDK de terceros), sin ubicación ni contenido de moods.
- **F63:** **español e inglés**, según el idioma del sistema, con opción manual.
- **F64:** cumplimiento **WCAG 2.2 AA** en lo aplicable y soporte nativo de VoiceOver y Dynamic Type.
- **F66:** modo oscuro **sigue al sistema** con opción manual (claro/oscuro/sistema).

## 3. F51 · Notificaciones de conexión
- **RF-01:** Si el dueño concedió notificaciones, recibe un push "[Nombre] se conectó a tu mood" (o "Alguien se conectó a tu mood" si es anónimo o hay agrupación).
- **RF-02:** Se agrupan: si hay más de una conexión en 10 minutos, un solo push "N personas se conectaron a tu mood".
- **RF-03:** El **primer push se envía a los 60 s** del primer evento y los posteriores se agrupan en ventanas de 10 min (RF-02); máximo 10 pushes al día; **silencio de 23:00 a 08:00** en la hora local del usuario (`User.timeZone`) (D-033).
- **RF-04:** Ajustes → Notificaciones permite activar/desactivar "Conexiones a mi mood".
- **RF-05:** Tocar el push abre la lista de conectados (F33).
- **RF-06:** No se envían pushes si la app está abierta en primer plano (se actualiza el contador).
- **RF-07:** El contenido del push nunca incluye mood, ubicación o distancia. Usa APNs con token de dispositivo almacenado por sesión y eliminado al cerrar sesión o borrar cuenta.

## 4. F61 · Analítica básica y errores
- **RF-08:** El cliente envía eventos mínimos a un endpoint propio: apertura de app, paso de onboarding, mood publicado, conexión iniciada/terminada, latencia de propagación, errores.
- **RF-09:** Los eventos van asociados a un identificador de usuario pseudónimo; **nunca** incluyen celdas, coordenadas, textos o imágenes de moods.
- **RF-10:** Informes de fallos y errores de red con trazas anonimizadas (sin datos personales).
- **RF-11:** La analítica se puede desactivar en Ajustes → Privacidad; se explica en la política.
- **RF-12:** Se calculan las métricas de éxito de la beta (visión sección 8) y las de cada PRD.
- **RF-13:** Los datos de analítica se conservan 90 días y se borran con la cuenta.

## 5. F63 · Idiomas
- **RF-14:** Todos los textos de la app están en **español** (predeterminado) e **inglés**, con catálogos de cadenas (String Catalog), sin texto en código.
- **RF-15:** Se usa el idioma del sistema si es es/en; si no, inglés. Cambio manual en Ajustes.
- **RF-16:** Fechas, números y plurales con formatos locales.
- **RF-17:** Los mensajes del servidor visibles al usuario (errores) llevan un código que la app traduce.
- **RF-18:** Los textos de los moods son de los usuarios y no se traducen.

## 6. F64 · Accesibilidad
- **RF-19:** VoiceOver: etiquetas, valores y orden lógico en todos los controles; el mapa tiene alternativa en lista (F21).
- **RF-20:** Dynamic Type hasta los tamaños de accesibilidad sin truncar acciones clave.
- **RF-21:** Contraste AA (4.5:1 texto normal); el texto sobre el color del mood se ajusta automáticamente.
- **RF-22:** Información nunca solo por color (iconos y texto en estados).
- **RF-23:** "Reducir movimiento" y "Reducir transparencia" respetados; objetivos táctiles ≥ 44×44 pt.
- **RF-24:** Todas las pantallas se revisan con VoiceOver y Accessibility Inspector antes de la beta.

## 7. F66 · Modo oscuro
- **RF-25:** Colores definidos como tokens semánticos con variantes clara y oscura; sin colores fijos en vistas.
- **RF-26:** La app sigue el modo del sistema; ajuste manual claro/oscuro/sistema en Ajustes → Apariencia.
- **RF-27:** El color del mood se adapta (no se altera el valor guardado) para mantener contraste en ambos modos.

## 8. Criterios de aceptación
- [ ] Dado un dueño con notificaciones, cuando alguien se conecta, entonces recibe un push sin datos de ubicación.
- [ ] Dadas 3 conexiones en 10 minutos, entonces recibe un push agrupado "3 personas…".
- [ ] Dado un anónimo, entonces el push no incluye nombre.
- [ ] Dada la app en primer plano, entonces no llega push y el contador se actualiza.
- [ ] Dada la analítica, entonces ningún evento contiene celdas, coordenadas ni contenido de mood.
- [ ] Dada la analítica desactivada, entonces no se envían eventos.
- [ ] Dado el sistema en inglés, entonces toda la interfaz aparece en inglés; en francés, en inglés (respaldo).
- [ ] Dado el cambio manual de idioma a español, entonces la app cambia sin reiniciarse.
- [ ] Dado VoiceOver activo, entonces puedo completar el flujo registrarme → publicar mood → conectarme.
- [ ] Dado el texto del sistema al máximo, entonces las acciones clave siguen visibles.
- [ ] Dado el modo oscuro, entonces todas las pantallas son legibles (AA) y el color del mood mantiene contraste.

## 9. Dependencias
F33 (lista de conectados), F04 (permiso de notificaciones), F05 (ajustes), F60 (backend y APNs), F10 (contraste). **Abiertas:** ❓ horario silencioso por defecto; ❓ proveedor de informes de fallos (propio frente a servicio); ❓ localización de la política legal.

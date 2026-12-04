# F60 — Backend en tiempo real y beta cerrada

- **ID:** F60 (backend con tiempo real y geoconsultas) y F62 (lista de acceso de la beta)
- **Estado:** Borrador
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-03

## 1. Objetivo
Proveer el servidor propio que sostiene la app: cuentas y sesiones, publicación de moods, presencia por celdas, consultas de cercanía, conexiones en directo con propagación en menos de 2 s, moderación y almacenamiento de imágenes; y controlar quién entra durante la beta cerrada (R10), con datos simulados para poder probar el descubrimiento con pocos usuarios.

## 2. Historias
- Como usuario, quiero que mi mood y mis conexiones respondan casi al instante.
- Como desarrollador, quiero un entorno de pruebas con personas simuladas para validar el mapa sin depender de testers reales.
- Como responsable de la beta, quiero decidir quién puede registrarse y poder retirarle el acceso.
- Como operador, quiero ver errores y métricas básicas del servicio.

## 3. Alcance
**Incluye:** API de la app, autenticación propia, base de datos con geoconsultas por celda, canal en tiempo real, almacenamiento de imágenes, tareas de caducidad (presencia), cola de moderación y reportes, lista de acceso, datos simulados en pruebas, observabilidad mínima.
**No incluye:** panel de administración completo (solo herramienta interna mínima de moderación y allowlist), analítica de producto (F61), notificaciones push (F51, usa APNs en su feature), escalado masivo (v1 dimensionada para la beta y un crecimiento inicial).

## 4. Decisiones (D-025)
| Tema | Regla |
|---|---|
| **Enfoque** | **Backend propio** (no servicio gestionado). Reemplaza la opción de BaaS. Resuelve la pendiente de F01: la autenticación también es propia. |
| **Tiempo real** | **Un canal (WebSocket) por mood conectado**: el cliente conectado se suscribe solo al canal del mood al que está conectado y recibe cambios en menos de 2 s. El descubrimiento no usa tiempo real (consulta al abrir y al tirar, D-021). |
| **Lista de acceso** | **Correos aprobados** en el backend; el registro solo funciona si el correo (o el correo verificado de Apple/Google) está en la lista. |
| **Datos de prueba** | **Usuarios simulados solo en entornos de prueba/staging**; nunca en producción. |

## 5. Requisitos funcionales

### API y datos (F60)
- **RF-01:** API HTTPS con versionado (`/v1`) para: autenticación y sesiones, perfil, mood (crear/editar/despublicar), presencia, descubrimiento, conexiones, bloqueos y reportes, ajustes, borrado de cuenta.
- **RF-02:** **Autenticación propia**: verificación de identidad de Apple y Google (validación de tokens de identidad) y correo + contraseña con hash robusto; emite token de acceso corto y refresh token rotativo, revocables por dispositivo.
- **RF-03:** Base de datos relacional con índice por **celda** para consultas de cercanía; ninguna columna guarda latitud/longitud exactas (D-022).
- **RF-04:** **Presencia** efímera: el cliente envía su identificador de celda; se guarda con caducidad de 1 hora (D-022); al caducar o cerrar sesión, deja de aparecer.
- **RF-05:** **Consulta de cercanos:** dada la celda del usuario, devuelve hasta 100 personas (con el centro de su celda) de las celdas dentro de los 500 m (`gridDistance ≤ 4`, H3 res. 10), ordenadas por tramo de distancia (orden aleatorio estable dentro del tramo), excluyendo fantasmas, bloqueados mutuos, sin mood publicado, suspendidos y la propia persona (F20, F40).
- **RF-06:** **Validación anti-trampas:** rechaza cambios de celda imposibles por velocidad entre actualizaciones (D-022) y limita la frecuencia de actualizaciones (p. ej. 1 por 15 s).
- **RF-07:** **Conexiones:** crear, terminar y consultar; garantizar una sola conexión activa por usuario, la regla de los 500 m al iniciar, la prohibición de cadenas de match y las exclusiones de bloqueo (F30–F34, F40).
- **RF-08:** **Tiempo real:** al editar un mood o cambiar la música "ahora suena", el servidor publica el cambio en el canal del mood y llega a todos los conectados en < 2 s (p95). Los eventos incluyen: cambio de mood, mood despublicado, conexión terminada, contadores del dueño (conectados, lista, marca Invitado/Match).
- **RF-09:** El canal soporta **reconexión automática** del cliente: al reconectar recibe el estado actual del mood, sin eventos duplicados ni perdidos (versión de estado por mood).
- **RF-10:** El servidor detecta **sockets** caídos (latido cada 30 s; sin latido en 90 s). La **`Connection` sobrevive 15 min sin socket** (D-033): si el cliente reabre dentro del plazo se restaura; pasado el plazo termina con `lost`. El contador del dueño no cuenta a quien lleva > 90 s sin socket. Detalle en `transversal/contrato-tecnico.md` §6.
- **RF-11:** **Almacenamiento de imágenes:** subida mediante URL firmada de un solo uso; el servidor elimina EXIF, redimensiona y genera miniaturas; las imágenes se sirven por URL no listable y se borran al despublicar o borrar cuenta (F10, F05).
- **RF-12:** **Moderación:** integra la moderación automática previa de texto e imágenes (F43); registra reportes con instantánea, aplica la ocultación a los 3 reportes distintos y expone la cola de revisión (D-023). El proveedor automático se elige aquí (ver sección 14).
- **RF-13:** **Límites de uso** (rate limiting) por usuario y por IP en todas las rutas, con límites estrictos en acceso, reportes y actualizaciones de presencia.
- **RF-14:** **Borrado de cuenta** inmediato (F05): elimina o anonimiza datos según D-024 y cierra conexiones y canales del usuario.
- **RF-15:** **Tareas programadas:** caducidad de presencia, limpieza de imágenes huérfanas, eliminación de datos de ubicación de logs (>24 h), cierre de conexiones inactivas.
- **RF-16:** **Seguridad:** TLS obligatorio, secretos fuera del código, validación de entrada, autorización por recurso (nadie accede a datos de otros salvo lo que la API expone) y registros de auditoría de acciones de moderación.
- **RF-17:** **Observabilidad:** logs estructurados sin datos personales sensibles, métricas (latencia de API, latencia de propagación en tiempo real, conexiones activas, errores) y alertas básicas.
- **RF-18:** **Entornos:** desarrollo, staging y producción separados, con datos y credenciales independientes; despliegue reproducible desde el repositorio.
- **RF-19:** **Música:** el servidor guarda solo referencias a playlists/pistas y el estado "ahora suena" (sin audio ni contenido de terceros); **los tokens de Spotify no se almacenan en el servidor** (D-033). El detalle de qué metadatos se guardan queda pendiente del spike (D-020).

### Lista de acceso de la beta (F62)
- **RF-20:** Tabla de **correos aprobados** con estado (activo | revocado), fecha y nota. El registro (F01 RF-09) comprueba que el correo verificado esté activo en la lista; con Apple "Hide My Email" se usa el correo real entregado por Apple si lo hay, o el identificador de Apple previamente asociado por el administrador ❓.
- **RF-21:** Si el correo no está en la lista, el registro termina con "Beta cerrada" y se ofrece **solicitar acceso** (envía una solicitud con el correo a la bandeja del equipo, sin crear cuenta).
- **RF-22:** El administrador puede añadir, revocar y listar correos mediante una herramienta interna (línea de comandos o página protegida). Revocar cierra sesiones y despublica el mood del usuario.
- **RF-23:** Límite configurable de usuarios activos en la beta, fijado en **5 usuarios** (D-030): tope del modo desarrollo de Spotify verificado en el spike (D-020). El propietario de la app de Spotify cuenta como usuario si usa la app.
- **RF-24:** La lista se comprueba también en cada inicio de sesión para poder expulsar a alguien ya registrado.

### Datos simulados para pruebas (F62)
- **RF-25:** Un script crea en **staging/desarrollo** N personas simuladas con nombres, colores, títulos y moods variados, ubicadas en celdas alrededor de un punto configurable, con presencia renovada automáticamente.
- **RF-26:** Los simulados pueden cambiar de mood y de música "ahora suena" cada pocos minutos para ejercitar el tiempo real, y aceptar/terminar conexiones.
- **RF-27:** Los usuarios simulados llevan una marca interna (`isSimulated = true`) y el servidor de **producción** rechaza crearlos y los excluye de toda consulta; una comprobación de arranque impide activar el generador en producción.
- **RF-28:** La app en pruebas permite fijar una ubicación de prueba (simulador de iOS) para visitar la zona de los simulados.

## 6. Flujos
**Mood en vivo:** el dueño edita → API valida y modera → se guarda con nueva versión → se publica en el canal → los conectados reciben en < 2 s.
**Descubrimiento:** app calcula celda → actualiza presencia → consulta cercanos → servidor filtra y ordena → respuesta con tramos.
**Alta en beta:** correo → comprobación de lista → cuenta o "Beta cerrada" → solicitud de acceso.
**Pruebas:** generar simulados en staging → abrir app con ubicación simulada → ver mapa poblado → conectar a un simulado.

## 7. Reglas y casos límite
- Dos ediciones simultáneas del mismo mood: la segunda recibe `409 version_conflict` (`If-Match`); el cliente recarga y reintenta.
- Un cliente sin red al editar: conserva el borrador local (F10) y **no publica solo**; el usuario publica al volver la red.
- Si el canal en tiempo real cae, el cliente sigue mostrando el último estado y reintenta; a los 90 s sin latido se desconecta (RF-10).
- Una celda con más de 100 personas devuelve las 100 más cercanas por tramo; el resto no aparece.
- Revocar la beta a un usuario con conexión activa termina esa conexión y la de los conectados a él.
- Los simulados nunca cuentan para el límite de beta.

## 8. Datos (visión del modelo; detalle en `transversal/modelo-de-datos.md`)
`User`, `Entity`, `Mood`, `MoodImage`, `Presence` (cell, expiresAt), `Connection`, `Block`, `Report`, `ModerationDecision`, `SpotifyLink`, `Session`/`RefreshToken`, `AllowlistEntry` (`email`, `status`, `note`, `createdAt`), `AccessRequest` (`email`, `createdAt`, `status`).

## 9. Privacidad y seguridad
- La posición exacta nunca llega al servidor (D-022); la celda se guarda con caducidad de 1 h y se elimina de logs en < 24 h.
- Acceso de personal a datos de usuarios solo para moderación y soporte, con registro de auditoría.
- Datos cifrados en tránsito y, para tokens y secretos, en reposo.
- Copias de seguridad sin datos de presencia.
- Cumplimiento RGPD: ubicación de los datos en región UE ❓, contrato de encargado con el proveedor de infraestructura.

## 10. Requisitos no funcionales
- **Propagación de mood a conectados:** p95 < 2 s, p99 < 4 s.
- **Consulta de cercanos:** p95 < 500 ms con 1000 presencias activas.
- **Disponibilidad:** objetivo 99 % en beta; caídas planificadas avisadas.
- **Escala inicial:** 100 usuarios simultáneos, 200 conexiones de tiempo real; arquitectura que permita crecer sin rediseño (sin estado en los servidores de API, canal con difusión entre instancias).
- **Costes:** infraestructura mínima en beta (decisión de hosting en sección 14).
- **Operabilidad:** despliegue reproducible, rollback en menos de 15 minutos.

## 11. Criterios de aceptación
- [ ] Dado un mood publicado con 3 usuarios conectados, cuando el dueño cambia el color, entonces los 3 reciben el cambio en < 2 s (p95).
- [ ] Dado un cliente que pierde y recupera la red, cuando se reconecta, entonces recibe el estado actual del mood sin duplicados.
- [ ] Dado un cliente sin latido durante 90 s, entonces su conexión se cierra y el dueño ve el contador actualizado.
- [ ] Dada una consulta de cercanos, entonces la respuesta excluye fantasmas, bloqueados, suspendidos y moods ocultos.
- [ ] Dada una consulta de cercanos, entonces ninguna respuesta ni registro contiene latitud/longitud.
- [ ] Dada una presencia de hace más de 1 hora, entonces el usuario no aparece.
- [ ] Dado un cambio de celda de 5 km en 10 segundos, entonces la actualización se rechaza.
- [ ] Dado un correo fuera de la lista, cuando intenta registrarse, entonces recibe "Beta cerrada" y puede solicitar acceso.
- [ ] Dado un correo revocado, cuando tiene sesión activa, entonces su sesión se cierra y su mood se despublica.
- [ ] Dado el entorno de producción, cuando se intenta ejecutar el generador de simulados, entonces falla y no se crea ningún dato.
- [ ] Dado staging con 20 simulados, entonces el mapa muestra a las personas simuladas dentro de los 500 m y puedo conectarme a una.
- [ ] Dado un usuario que borra su cuenta, entonces se eliminan sus datos y se cierran sus canales en < 10 s.
- [ ] Dado el límite de beta alcanzado, entonces un correo aprobado nuevo no puede registrarse hasta liberar plaza.
- [ ] Dada una ráfaga de 100 peticiones de acceso fallidas, entonces el rate limiting las bloquea.
- [ ] Dado un despliegue fallido, entonces puede revertirse en menos de 15 minutos.

## 12. Dependencias
Todos los PRD anteriores (F01–F05, F10, F15, F20, F30, F40) dependen de este. Externas: Spotify Web API, Apple y Google (verificación de identidad), proveedor de moderación (F43), APNs (F51), alojamiento y almacenamiento de objetos.

## 13. Métricas
- Latencia de propagación (p50/p95/p99), latencia de consulta de cercanos.
- Conexiones de tiempo real activas, reconexiones por hora.
- Tasa de errores de API (5xx), fallos de moderación.
- Solicitudes de acceso a la beta y tasa de aprobación.

## 14. Preguntas resueltas y abiertas
**Resueltas (D-025):** backend propio; WebSocket por mood conectado; allowlist por correo; simulados solo en pruebas.

**Abiertas:**
- ❓ **Stack y alojamiento** (lenguaje, framework, base de datos, proveedor cloud, región UE). Decisión de arquitectura en `transversal/stack-y-arquitectura.md`. Requisitos mínimos: base relacional con índice por celda (cabe PostgreSQL), canal WebSocket con difusión entre instancias, almacenamiento de objetos, cola de tareas.
- ❓ **Proveedor de moderación automática** (con F43).
- ❓ **Apple "Hide My Email"** y la allowlist: ¿asociar el identificador de Apple tras el primer intento o aprobar por solicitud?
- ✅ **Límite de beta:** 5 usuarios (D-030). ❓ Ampliar exigirá organización y ≥ 250k MAU para el modo ampliado de Spotify, o un segundo proveedor de música.
- ❓ **Escalado más allá de la beta:** fuera del alcance de v1.

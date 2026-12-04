# F01 — Cuenta, perfil, onboarding y ajustes

- **ID:** F01 (agrupa F02 perfil, F03 conectar Spotify, F04 onboarding y permisos, F05 ajustes y borrado de cuenta, **F37 contactos del perfil**)
- **Estado:** Borrador · actualizado por **D-040** (contactos, onboarding de la escalera, sin fototeca para el mood)
- **Prioridad v1:** Must
- **Última actualización:** 2026-12-04 (D-042: `GET /config`, enum de onboarding del contrato, correo solo lectura, avisos por cuenta, `Entity` retirada)

## 1. Objetivo
Permitir que una persona adulta (18+) cree su cuenta, defina cómo se muestra, entienda en pocas pantallas la **escalera de conexión** (compañía, sintonizar, abierto a conocer, conocerse; D-040), conecte Spotify si quiere, guarde los contactos que podría compartir y conceda los permisos necesarios entendiendo para qué sirven, y que pueda gestionar y borrar su cuenta dentro de la app.

## 2. Historias de usuario
- Como persona nueva, quiero registrarme con Apple, Google o correo y contraseña, para usar el método que prefiera.
- Como usuario, quiero un nombre y un avatar para que me reconozcan si hay una coincidencia.
- Como usuario, quiero entender desde el principio qué niveles de conexión existen y que yo decido hasta dónde llego.
- Como usuario, quiero guardar mis contactos (Instagram, WhatsApp...) y saber que solo se revelan si ambos aceptamos.
- Como usuario, quiero conectar Spotify durante el onboarding o más tarde, sin que sea obligatorio.
- Como usuario, quiero entender por qué se pide la ubicación antes de concederla.
- Como usuario, quiero borrar mi cuenta y mis datos desde la app.

## 3. Alcance
**Incluye:** registro e inicio de sesión (Apple, Google, correo), recuperación de contraseña, perfil (nombre y avatar), **Mis contactos (F37)**, conexión de Spotify (OAuth), onboarding (con explicación de la escalera), permisos de ubicación precisa y notificaciones, pantalla de ajustes, cierre de sesión, borrado de cuenta.
**No incluye:** conexión de YouTube (F07, aplazada fuera de v1, D-032 y D-040), radio de búsqueda configurable (retirado, D-040), permiso de fototeca para el mood, verificación de identidad, bio, nombre de usuario único, **cambio de correo (fuera de v1, D-041; el correo de la cuenta es fijo y para cambiarlo se contacta con soporte)**, segundo factor (v2).

## 4. Decisiones (D-024)
| Tema | Regla |
|---|---|
| **Métodos de acceso** | **Sign in with Apple, Google y correo + contraseña** (los tres). Con Google o correo se ofrece Apple obligatoriamente (guideline 4.8). |
| **Identidad** | Una cuenta = un usuario; si el mismo correo llega por varios métodos, se vinculan a la misma cuenta tras verificación. |
| **Perfil** | **Nombre visible (2–30 caracteres) + avatar opcional.** Sin avatar: iniciales sobre el color de la vibra del mood. Sin bio. |
| **Contactos (D-040)** | Hasta 4 en Ajustes → "Mis contactos" (F35 §6); opcionales; cifrados; solo se revelan tras coincidencia y acuerdo mutuo. |
| **Spotify** | **Paso opcional y saltable del onboarding**; si se salta, se solicita al añadir o escuchar música. |
| **Borrado** | **Inmediato e irreversible** con doble confirmación. |
| **Edad y términos** | Fecha de nacimiento 18+ y aceptación de términos antes de crear la cuenta (D-023, F44). **18+ también condiciona F35** (abierto a conocer). |

## 5. Requisitos funcionales

### Registro e inicio de sesión (F01)
- **RF-01:** La pantalla de bienvenida ofrece "Continuar con Apple", "Continuar con Google" y "Continuar con correo".
- **RF-02:** Con correo: la **misma pantalla de registro** pide correo, contraseña (mín. 10 caracteres, no en lista de contraseñas comunes), **fecha de nacimiento y aceptación de términos y privacidad (F44) antes del alta**: el servidor guarda el intento como registro pendiente (`pending_registrations`) y **no crea la cuenta ni persiste datos de cuenta** hasta verificar el correo (si es < 18 no se guarda ningún dato personal, ni el correo; ver F40 sobre el cooldown por hash del lanzamiento público). Los **Términos y la Política de privacidad** se muestran con la versión y las URLs que devuelve **`GET /config {termsVersion, termsUrl, privacyUrl}`** (valor inicial `termsVersion="1"`; ❓ pendiente: las URLs reales). **Registro neutro (`202`):** si el correo no está en la allowlist de beta la respuesta es la misma, el usuario se queda en la pantalla de verificación y el texto "¿No te llega? Solicitar acceso" (RF-09) le ofrece pedir acceso; no se revela que no esté en la lista. Se envía un **código de 6 dígitos** al correo (caduca a los 15 min, 5 intentos, reenvío cada 60 s) y no se puede continuar hasta introducirlo (D-033, `contrato-tecnico.md` §3).
- **RF-03:** Recuperar contraseña por correo con un **código de 6 dígitos** que se introduce en la app: caduca a los 15 min, 5 intentos y reenvío cada 60 s (D-033, `contrato-tecnico.md` §3).
- **RF-04:** Tras la primera autenticación (cualquier método), si no hay cuenta, se pasa a pedir fecha de nacimiento y aceptación de términos (F44). Si es < 18, se rechaza (D-023). **Secuencia:** con Apple/Google la app llama sin `birthDate`; si no hay cuenta, el servidor responde `422 fields.birthDate=required`, la app lo pide y **repite la llamada con el mismo token** (válido para un único reintento dentro de su caducidad). Con correo, `birthDate` y `termsVersion` van en `register`. `displayName` es opcional en el alta (marcador `Usuario` + 4 caracteres hasta el onboarding) y su primer ajuste no cuenta para el límite de 3 cambios/30 días.
- **RF-05:** Si el correo ya existe con otro método, las rutas sociales responden `409 account_exists {provider}` y la app muestra `auth.link.*` para entrar por el método original y vincular (no se duplican cuentas); `register` por correo mantiene la respuesta neutra.
- **RF-06:** La sesión persiste en el dispositivo (token seguro en Keychain) y se renueva sin pedir credenciales mientras sea válida. Cerrar sesión borra el token local.
- **RF-07:** Cuentas suspendidas o baneadas ven un mensaje y no pueden entrar (F40). El baneo se asocia al identificador de la cuenta de Apple/Google/correo y al dispositivo (limitado, ver sección 14).
- **RF-08:** Se limita el número de intentos de acceso fallidos (5 por 15 min por correo/IP) con mensaje genérico para no revelar si el correo existe.
- **RF-09:** Allowlist de beta (F62): con Apple/Google, si el identificador no está en la lista, se muestra "Beta cerrada" y se ofrece pedir acceso. **Con correo** el `register` responde `202` neutro para todos: quien no está en la lista permanece en verificación y ve "¿No te llega? Solicitar acceso".

### Perfil (F02)
- **RF-10:** El onboarding pide **nombre visible** (2–30 caracteres, sin saltos de línea) y, opcionalmente, **avatar** desde fototeca o cámara (recorte cuadrado, EXIF eliminado). Se modera igual que el contenido (F43).
- **RF-11:** El nombre y el avatar se muestran en el mapa/lista (si no estoy en fantasma), en el detalle del mood y, tras una coincidencia, a la otra persona (F35). Quien sintoniza nunca aparece con nombre ante el dueño (F30).
- **RF-12:** El usuario puede cambiar nombre y avatar en Ajustes → Perfil; el cambio se propaga a mi mood visible y a las coincidencias activas. **El cambio de correo sale de v1 (D-041):** Ajustes → Perfil muestra el correo **solo de lectura** (decidido, D-042) y no hay pantalla ni endpoint de cambio; quedan retiradas del catálogo las claves `settings.profile.email` y `settings.profile.email_confirm`. **Nota para textos (no se edita aquí):** hace falta una clave nueva de solo lectura, p. ej. `settings.profile.email_readonly` ("Correo de la cuenta" + "Para cambiarlo, contacta con soporte").
- **RF-13:** Sin avatar se muestran las iniciales sobre el color de mi vibra (o el neutro si no tengo mood).

### Conectar Spotify (F03)
- **RF-14:** El onboarding incluye un paso "Conecta Spotify" con explicación (para oír las playlists de otros y compartir la tuya) y botón **Saltar**.
- **RF-15:** La conexión usa OAuth con PKCE mediante `ASWebAuthenticationSession`; solo se piden los permisos necesarios (ver F15 sección 5). Tokens guardados en Keychain; el servidor solo guarda lo imprescindible.
- **RF-16:** El estado de Spotify (conectado / no conectado / requiere Premium / error) se muestra en Ajustes → Cuentas conectadas, con **Desconectar**.
- **RF-17:** Si el usuario salta el paso, al añadir o escuchar música se le ofrece conectar en ese momento (D-014).
- **RF-18:** Si el usuario no es Premium, se informa de que verá la música pero no la oirá (D-009).
- **RF-19:** Desconectar Spotify elimina los tokens del dispositivo y el vínculo en el servidor (`SpotifyLink`) y retira la música del mood publicado con aviso.

### Onboarding y permisos (F04)
- **RF-20:** Flujo (**orden normativo del contrato §15: perfil → escalera**, manda sobre `diseno-ux.md` y `maquetas.md`): bienvenida → acceso/registro → fecha de nacimiento (18+) y términos (con correo ya se pidieron en el registro, RF-02) → nombre y avatar → **explicación de la escalera de conexión (3 pantallas, RF-20b)** → Spotify (opcional) → **ubicación precisa** → notificaciones (opcionales) → crear primer mood (o saltar). Contactos no se piden en el onboarding: se ofrecen cuando hacen falta (F35 §6).
- **RF-20b (D-040, D-041; manda `diseno-ux.md` §2):** La escalera son **3 pantallas** (claves `onboarding.ladder.1…3`) con ilustración: (1) **Siente la compañía** (nivel 0) — "mira cuánta gente cerca siente algo parecido; sin nombres, sin likes"; (2) **Sintoniza** (nivel 1) — "ves y oyes su mood; solo sabrá que alguien sintoniza, no que eres tú"; (3) **Conoce a alguien, si quieres** (niveles 2 y 3) — "solo se sabe si es mutuo y nada se revela sin que los dos aceptéis; tú eliges contacto o quedar; la app no tiene chat". Se dice que cada nivel es opcional y que se puede bajar en cualquier momento. Se pueden saltar y se **reabren desde Ajustes → "Cómo funciona"** (`settings.how_it_works`), que reutiliza las mismas 3 pantallas y añade que una coincidencia con acuerdo se archiva a los 7 días y libera uno de los 3 huecos (los contactos ya revelados no se pueden retirar).
- **RF-21:** Antes del diálogo del sistema de ubicación, una pantalla propia explica: se usa solo con la app abierta, se calcula una zona aproximada en el dispositivo y no se comparte la posición exacta (D-022). Se pide "Mientras se usa la app" y **ubicación precisa** (necesaria para calcular la celda; si el usuario concede solo aproximada se pide precisión temporal, F40 RF-13, D-039).
- **RF-22:** Si deniega la ubicación, la app queda en modo limitado: puede editar su mood pero no ver ni ser visto; pantalla con explicación y acceso directo a Ajustes del sistema.
- **RF-23:** Las notificaciones son **opcionales** y se piden con una pantalla previa que explica que solo avisan de una **coincidencia** o un **acuerdo** (F51, sin nombres); si deniega, la app funciona igual.
- **RF-24:** El onboarding se puede interrumpir y se retoma en el paso pendiente al reabrir la app. **El paso se guarda en local** (UserDefaults, por cuenta; el servidor no tiene ruta de escritura para él) como el enum del contrato §15: `welcome | auth | birthdate_terms | profile | ladder | spotify | location | notifications | first_mood | done`. Si se reinstala la app, se reanuda desde `profile` si el **perfil está vacío** y, si no, se considera `done`. **"Perfil vacío" se detecta por un flag explícito** (`profileCompleted`, que el servidor deriva de que el usuario haya confirmado el paso de nombre y avatar), **no por el valor de `displayName`** (que ya trae el marcador `Usuario` + 4 caracteres).
- **RF-25:** El primer mood se ofrece al final del onboarding con el editor (F10); saltarlo lleva al mapa con un aviso "Aún no tienes mood".

### Ajustes y borrado de cuenta (F05)
- **RF-26:** Ajustes agrupa: Perfil; **Mis contactos**; Cuentas conectadas (Spotify, con botón "Conectar Spotify" y explicación previa, F15 RF-01); Privacidad (usuarios bloqueados, analítica; **el modo fantasma no está en Ajustes: vive en "Mi mood"**, F40, `diseno-ux.md` §2); Notificaciones (un único ajuste "Coincidencias", F51); Cómo funciona; Idioma (F63); Apariencia (F66); Legal (términos, privacidad, licencias); Soporte (contacto, reportar un problema); Cerrar sesión; Borrar cuenta. **No hay ajustes de radio** (fijo de 500 m, D-040) **ni de fototeca para el mood**.
- **RF-27:** **Cerrar sesión** vuelve a la bienvenida, cierra la conexión activa y **borra la presencia** (deja de aparecer en el mapa y de contar en la compañía); el **mood sigue guardado** y se vuelve a publicar al iniciar sesión. **Los intereses pendientes se retiran**; las coincidencias (`pending_choice` y `agreed`) y las elecciones **no cambian** y se conservan hasta terminar o caducar (F35 RF-12). Como cerrar sesión **borra el token APNs**, antes de confirmar la app avisa: "No recibirás avisos de coincidencias hasta que vuelvas a entrar".
- **RF-28:** **Borrar cuenta** requiere doble confirmación (aviso de consecuencias + escribir "BORRAR" o reautenticar). Al confirmar, se elimina **de inmediato**: perfil, mood, **contactos, intereses y coincidencias**, presencia, sintonías, bloqueos propios, tokens de Spotify y registros vinculados, y se revoca el acceso a Apple (revocación de token) y Spotify cuando existan.
- **RF-29:** Se conservan, anonimizados, los reportes recibidos y decisiones de moderación el tiempo legal mínimo (D-023). Un usuario baneado que borra su cuenta mantiene el baneo sobre su identificador.
- **RF-30:** Las sintonías activas del usuario que borra y de quienes sintonizan con él se cierran con el aviso genérico "La conexión terminó"; las coincidencias activas terminan (la otra persona ve "Esta coincidencia ya no está disponible").
- **RF-31:** Tras borrar, la app muestra confirmación y vuelve a la bienvenida; se puede volver a registrar con el mismo método como cuenta nueva.
- **RF-32:** Ajustes muestra la versión de la app y un enlace a la política de privacidad (URL de `GET /config`).
- **RF-32b (D-042):** Los avisos de **"primera vez"** (F35 RF-02, aviso de seguridad, explicación de fantasma, "alguien sintoniza" de F30) se recuerdan **por cuenta** (no por dispositivo) y **se borran al borrar la cuenta**; en cuenta nueva vuelven a aparecer.

### Mis contactos (F37, D-040)
- **RF-33:** Ajustes → "Mis contactos" permite guardar hasta **4** contactos con las validaciones de F35 §6: `instagram` (usuario, 1–30 `[A-Za-z0-9._]`), `whatsapp` (teléfono E.164), `telegram` (usuario, 5–32 `[A-Za-z0-9_]`), `other` (etiqueta ≤ 20 + valor ≤ 60, **misma regla que la frase del mood**: sin enlaces ni `dominio.tld`; pasa por moderación). **Un contacto por tipo, incluido `other`** (D-040: como máximo uno de cada `kind`, así que 4 es el tope).
- **RF-34:** Al guardar, avisos: **"La app no verifica los contactos"**; en WhatsApp, **"Compartirás tu número con quien elijas"**; y que solo se revelan si ambos aceptáis compartir contacto en una coincidencia, y que **un contacto revelado no se puede recuperar**.
- **RF-35:** Se pueden editar y borrar en cualquier momento (también si hay una coincidencia activa; el cambio no afecta a lo ya revelado). Se guardan **cifrados a nivel de campo**, se devuelven solo a su dueño (`GET/PUT /v1/me/contacts`) y se borran con la cuenta.
- **RF-36:** Compartir contacto en F35 exige tener al menos uno guardado; si no, se ofrece añadirlo en el momento. No se lee la agenda del teléfono.

## 6. Flujos y pantallas
**Feliz:** bienvenida → Continuar con Apple → fecha de nacimiento + términos → nombre y avatar → escalera de conexión (3 pantallas) → Spotify (conectar) → ubicación precisa (explicación + diálogo) → notificaciones (opcional) → editor de mood (F10) → mapa con compañía.
**Alternativos:** correo → verificación → continúa; denegar ubicación → modo limitado; saltar Spotify; menor de 18 → rechazo; correo ya existente por otro método → vincular; olvido de contraseña; borrar cuenta.
**Pantallas:** bienvenida, correo/contraseña, verificación de correo, recuperar contraseña, fecha de nacimiento, términos, nombre y avatar, **escalera de conexión (3)**, conectar Spotify, explicación de ubicación, explicación de notificaciones, ajustes (y subpantallas, incluida **Mis contactos**), confirmación de borrado.
**Estados de sesión:** sin sesión, registrando, onboarding incompleto, activo, en modo limitado (sin ubicación), suspendido, baneado.

## 7. Reglas de negocio y casos límite
- Un correo sin verificar no puede crear cuenta ni vincularse a otra.
- Si Apple oculta el correo ("Hide My Email"), se usa el relé de Apple como correo de la cuenta; los avisos por correo llegan al relé.
- Si el nombre visible es rechazado por moderación, se pide otro; no se crea la cuenta sin nombre válido.
- Un usuario puede cambiar su nombre un máximo de 3 veces cada 30 días (anti-suplantación).
- Si el token de Spotify expira o se revoca desde Spotify, el estado pasa a "requiere reconectar" sin perder el mood; la música muestra aviso.
- Si el usuario borra la app sin borrar cuenta, la cuenta y su mood siguen existiendo, pero deja de aparecer cuando la presencia caduca (1 h sin latido, D-022, D-039); no es borrado.
- Borrado de cuenta mientras hay una operación de moderación en curso: el contenido se elimina, pero el reporte se conserva anonimizado.

## 8. Datos
- `User`: `id`, `email` (opcional si Apple lo oculta), `emailVerified`, `authProviders[]` (apple|google|password), `displayName`, `avatarUrl`, `isAdult`, `birthYear`, `termsAcceptedVersion`, `termsAcceptedAt`, `status`, `ghostMode`, `locale`, `createdAt`, `deletedAt` (nulo; se borra físicamente).
- `Contact` (F35 §10): `userId`, `kind`, `valueEncrypted`, `label?`, `updatedAt`.
- `SpotifyLink`: `userId`, `spotifyUserId`, estado, `isPremium`, `linkedAt` (sin tokens en el servidor, D-033).
- `Session`/`RefreshToken`: dispositivo, caducidad, revocación.
- `onboardingStep`: **solo en el dispositivo** (enum de RF-24); no hay entidad `OnboardingProgress` en el servidor ni ruta de escritura (`Me.onboardingStep` **no existe** en el esquema; el enum local es el de RF-24, D-041/D-042).

## 9. Permisos, privacidad y seguridad
- Permisos: ubicación precisa (When In Use), notificaciones (opcional), fototeca/cámara **solo para el avatar** (contextual; el mood no usa imágenes, D-040).
- Los contactos de F35 son datos sensibles: cifrado, acceso mínimo, borrado (`transversal/privacidad-permisos.md`).
- Contraseñas con hash robusto (argon2/bcrypt) en el servidor; nunca en registros.
- Tokens en Keychain; cierre de sesión revoca el refresh token.
- Borrado cumple App Store 5.1.1(v) y RGPD (supresión); se documenta qué se conserva y por qué.
- No se muestra el correo a otros usuarios.

## 10. Requisitos no funcionales
- Registro con Apple/Google en menos de 30 s sin contar el onboarding.
- Sesión persistente; reapertura de la app sin pedir login mientras el refresh token sea válido.
- Borrado de cuenta completado en menos de 10 s para el usuario; limpieza del almacenamiento del **avatar** (la única imagen de la app) completada en menos de 24 h con registro.
- Accesibilidad: VoiceOver y Dynamic Type en todo el onboarding; no depender solo del color (la vibra lleva icono y nombre).
- Textos en español e inglés (F63).

## 11. Criterios de aceptación
- [ ] Dada la bienvenida, entonces aparecen Apple, Google y correo, y Apple siempre está disponible.
- [ ] Dado un registro con correo sin verificar, entonces no puedo continuar al onboarding.
- [ ] Dada una contraseña de 6 caracteres, entonces se rechaza con el motivo.
- [ ] Dado un registro con fecha de nacimiento de menor de 18, entonces se rechaza y no se crea cuenta.
- [ ] Dado un correo ya registrado con Apple, cuando intento crear cuenta con Google con el mismo correo verificado, entonces se me pide vincular, no se crea una cuenta duplicada.
- [ ] Dado un nombre de 1 carácter o de 31, entonces no se acepta.
- [ ] Dado un perfil sin avatar, entonces se muestran iniciales sobre el color de la vibra.
- [ ] Dado el onboarding, entonces veo 3 pantallas que explican compañía, sintonizar y abierto a conocer/conocerse, y puedo saltarlas y recuperarlas desde Ajustes → Cómo funciona.
- [ ] Dado el registro con correo, entonces se piden fecha de nacimiento y términos antes de enviar el código y, si soy menor de 18, no se guarda nada.
- [ ] Dado Ajustes → Perfil, entonces el correo se muestra solo de lectura y no hay opción de cambiarlo.
- [ ] Dado un correo fuera de la allowlist, el `register` responde `202` igual que a cualquiera y veo "¿No te llega? Solicitar acceso".
- [ ] Dado el registro, los Términos y la Privacidad usan `termsVersion` y las URLs de `GET /config`.
- [ ] Dado un perfil sin completar tras reinstalar, el onboarding se reanuda en `profile` (flag explícito, no `displayName`).
- [ ] Dado que cierro sesión, veo el aviso de que no recibiré avisos de coincidencias.
- [ ] Dado un aviso de "primera vez" visto, no reaparece en otro dispositivo de la misma cuenta; tras borrar la cuenta y registrar otra, vuelve a aparecer.
- [ ] Dado Ajustes → Mis contactos, cuando añado un segundo contacto del mismo tipo (incluido `other`), entonces se rechaza.
- [ ] Dado que cierro sesión con intereses pendientes, entonces se retiran y mis coincidencias no cambian.
- [ ] Dado el permiso de ubicación, entonces se pide precisa; si concedo solo aproximada, se me pide precisión temporal.
- [ ] Dadas las notificaciones, cuando deniego, entonces la app funciona igual.
- [ ] Dado Ajustes → Mis contactos, cuando intento un contacto fuera de formato o un tipo repetido, entonces se rechaza; un usuario de Instagram de 31 caracteres o con caracteres no permitidos se rechaza; un teléfono sin formato E.164 se rechaza.
- [ ] Dado que guardo un WhatsApp, entonces veo "Compartirás tu número con quien elijas" y que la app no verifica los contactos.
- [ ] Dado Ajustes, entonces no hay ajuste de radio ni permiso de fototeca para el mood.
- [ ] Dado el paso de Spotify, cuando pulso Saltar, entonces continúo y más tarde se me ofrece al añadir música.
- [ ] Dado un usuario sin Premium, cuando conecta Spotify, entonces se le informa de que no oirá la música.
- [ ] Dada la explicación de ubicación, cuando acepto, entonces aparece el diálogo del sistema; si deniego, la app queda en modo limitado con acceso a Ajustes.
- [ ] Dado que interrumpo el onboarding, cuando reabro la app, entonces continúo en el paso pendiente.
- [ ] Dado que cierro sesión, entonces dejo de aparecer en el mapa de otros.
- [ ] Dado que confirmo el borrado de cuenta, entonces mi perfil, mood, contactos, intereses, coincidencias y tokens se eliminan y me desconecto.
- [ ] Dado el borrado de cuenta, entonces quienes sintonizan con mi mood se desconectan con aviso y mis coincidencias terminan.
- [ ] Dado un correo fuera de la allowlist de beta, entonces veo "Beta cerrada" y puedo solicitar acceso.
- [ ] Dados 5 intentos fallidos, entonces se bloquea el acceso temporalmente con mensaje genérico.

## 12. Dependencias
F40–F44 (edad, términos, fantasma, baneo), F10 (primer mood), F15 y F03 (Spotify), F35 (contactos, coincidencias), F43 (moderación de nombre y avatar), F60 (backend de autenticación), F62 (allowlist), F63 (idiomas), F66 (modo oscuro).

## 13. Métricas
- Conversión por paso del onboarding.
- % que conecta Spotify en el onboarding y después.
- % que concede ubicación (precisa) y notificaciones.
- % que completa o salta las pantallas de la escalera; % con al menos un contacto guardado.
- Tiempo del registro al primer mood.
- Cuentas borradas.

## 14. Preguntas resueltas y abiertas
**Resueltas (D-024, D-041, D-042):** métodos Apple, Google y correo; perfil nombre + avatar; Spotify opcional saltable; borrado inmediato; cambio de correo fuera de v1; `onboardingStep` local.

**Abiertas:**
- ✅ **Proveedor de autenticación:** autenticación **propia** en el backend propio (resuelto en D-025).
- ❓ **Baneo efectivo:** con tres métodos, un usuario baneado puede crear otra cuenta con otro correo; aceptable en beta cerrada (allowlist), revisar antes de abrir la beta.
- ✅ Correo de soporte `support@mood.app` (D-036); ❓ dominio para correos de verificación.
- ❓ Revisión legal/App Store de los contactos entre desconocidos (R12) antes del lanzamiento público.
- ❓ **Nombre visible duplicado:** permitido en v1 (sin nombre único).

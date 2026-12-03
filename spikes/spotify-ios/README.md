# Spike de Spotify (D-020) — prototipo para iPhone físico

Prototipo SwiftUI mínimo para responder las preguntas del spike (`product/transversal/spike-spotify.md` §5). Pasa la comprobación de tipos pero **no se ha ejecutado** (necesita tu cuenta y un iPhone): puede necesitar ajustes menores. No es código de producción.

## Preparación
**Ya hecho por el generador del proyecto** (pasos de Xcode): proyecto `MoodSpike.xcodeproj` creado con XcodeGen (`project.yml`), iOS 17, Bundle ID `com.jnillo.moodspike`, SDK de Spotify añadido como paquete (`spotify/ios-sdk`, rama `master`), `-ObjC` en el enlazador, `LSApplicationQueriesSchemes = [spotify]` y el esquema URL `mood-spike`. Se comprobó que **el código pasa la comprobación de tipos contra el SDK de iOS y el SDK de Spotify** (`swiftc -typecheck`). No se ha podido ejecutar ni compilar completo porque en este Mac no está instalada la plataforma iOS 26.5 de Xcode.

**Te toca a ti (10 min):**
1. **Spotify Developer Dashboard** (cuenta con Premium): crea una app, copia el *Client ID*, añade el Redirect URI `mood-spike://spotify-callback`, marca **iOS** con el Bundle ID `com.jnillo.moodspike` y añade tu usuario en *User Management*.
2. Abre `MoodSpike.xcodeproj` en Xcode. Si falta la plataforma: *Xcode → Settings → Components → iOS 26.5*. En *Signing & Capabilities* elige tu equipo (Apple ID personal sirve).
3. Edita `Sources/Config.swift` con tu Client ID y los URIs de una playlist propia, una ajena, un álbum y una pista.
4. Instala Spotify en el iPhone, inicia sesión con la cuenta **Premium**, conecta el iPhone y ejecuta la app en el **dispositivo físico** (no en el simulador).
Si cambias `project.yml`, regenera con `xcodegen generate`.

## Pruebas (marca OK/KO y copia el registro)
| # | Prueba | Cómo |
|---|---|---|
| A1 | Web API inicia playlist | Login → abre Spotify y reproduce algo → vuelve → "A1 play" |
| A2 | Sin dispositivo activo | Cierra Spotify del todo → "A2 devices" → "A2 play sin dispositivo" → anota error; prueba con `transfer` |
| A3 | Pantalla bloqueada | Con A1 sonando, bloquea; lanza otra acción desde otro dispositivo o vuelve y cambia de playlist con la app en segundo plano |
| B1 | App Remote playlist/álbum/pista | "B1 autorizar y reproducir" → debe abrir Spotify y volver → "B1 álbum/pista/otra playlist" |
| B2 | Segundo plano y bloqueo | Con la opción de desconectar **activada** y **desactivada**: bloquea pantalla 1 min; ¿sigue sonando? ¿sigue conectada? ¿puedes cambiar de playlist al volver? |
| B3 | Estado del reproductor | Observa `[B3-state]` al cambiar de pista: latencia |
| C1 | `currently-playing` | Sondeos de 2, 5 y 10 s; busca `HTTP 429` y el retraso al cambiar de pista |
| C2 | Playlist ajena | "play" funciona pero "items" debe fallar (403/404) |
| C3 | Cuenta Free | Repite A1 y B1 con una cuenta gratuita (si dispones de una) |
Anota también: ¿pide Spotify cambiar de app para reproducir? ¿cuántos segundos tarda en empezar a sonar? ¿Qué errores aparecen?

## Entregable
Pega el registro y una tabla OK/KO en la sección "Resultados" de `product/transversal/spike-spotify.md`; con eso decidimos el mecanismo (Web API, App Remote o híbrido) y cerramos D-020.

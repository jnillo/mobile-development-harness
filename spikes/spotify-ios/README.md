# Spike de Spotify (D-020) — prototipo para iPhone físico

Prototipo SwiftUI mínimo para responder las preguntas del spike (`product/transversal/spike-spotify.md` §5). **No se ha compilado** (el entorno donde se escribió no tiene el SDK de Spotify ni tu cuenta): puede necesitar ajustes menores. No es código de producción.

## Preparación (15 min)
1. **Spotify Developer Dashboard** (cuenta con Premium): crea una app, copia el *Client ID*, añade el Redirect URI `mood-spike://spotify-callback`, marca **iOS** y pon el Bundle ID de tu proyecto (p. ej. `com.jnillo.moodspike`) y añade tu usuario en *User Management*.
2. **Xcode:** File → New → Project → iOS App (SwiftUI), iOS 17, Bundle ID anterior. Arrastra la carpeta `Sources/` al proyecto (sin copiar el `@main` por defecto: borra el `...App.swift` generado).
3. **SDK:** File → Add Package Dependencies → `https://github.com/spotify/ios-sdk` (rama `master` o la última versión).
4. **Info.plist:** `LSApplicationQueriesSchemes` = `["spotify"]` y `CFBundleURLTypes` con esquema `mood-spike`. En *Build Settings* añade `-ObjC` a *Other Linker Flags*.
5. Edita `Sources/Config.swift` con tu Client ID y URIs de una playlist propia, otra ajena, un álbum y una pista.
6. Instala Spotify en el iPhone, inicia sesión con la cuenta **Premium** y ejecuta la app en el **dispositivo físico** (no en el simulador).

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

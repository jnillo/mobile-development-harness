import Foundation
import SpotifyiOS   // Swift Package: https://github.com/spotify/ios-sdk

/// App Remote: requiere la app de Spotify instalada en el iPhone físico.
final class AppRemoteController: NSObject, ObservableObject, SPTAppRemoteDelegate, SPTAppRemotePlayerStateDelegate {
    var log: (String, String) -> Void = { _, _ in }
    private let config = SPTConfiguration(clientID: Config.clientID, redirectURL: URL(string: Config.redirectURI)!)
    private lazy var remote: SPTAppRemote = {
        let r = SPTAppRemote(configuration: config, logLevel: .debug)
        r.delegate = self
        return r
    }()
    private var pendingURI: String?
    private var lastStateAt = Date()

    /// B1: abre Spotify, autoriza y reproduce el URI (playlist/álbum/pista).
    func authorizeAndPlay(_ uri: String) {
        pendingURI = uri
        remote.authorizeAndPlayURI(uri) { [weak self] spotifyInstalled in
            self?.log("B-authorize", spotifyInstalled ? "app Spotify instalada" : "KO Spotify no instalada")
        }
    }
    /// B1b: con conexión ya establecida, cambia de contexto sin salir de la app.
    func play(_ uri: String, label: String) {
        guard remote.isConnected else { log(label, "KO sin conexión App Remote"); return }
        let t0 = Date()
        remote.playerAPI?.play(uri, callback: { [weak self] _, err in
            self?.log(label, err == nil ? "OK en \(Int(Date().timeIntervalSince(t0) * 1000)) ms" : "KO \(err!.localizedDescription)")
        })
    }
    func pause() { remote.playerAPI?.pause(nil) }

    func handle(url: URL) {
        guard let params = remote.authorizationParameters(from: url) else { return }
        if let token = params[SPTAppRemoteAccessTokenKey] { remote.connectionParameters.accessToken = token; remote.connect(); log("B-token", "token recibido, conectando") }
        else if let err = params[SPTAppRemoteErrorDescriptionKey] { log("B-token", "KO \(err)") }
    }
    func appBecameActive() { if remote.connectionParameters.accessToken != nil, !remote.isConnected { remote.connect() } }
    /// Spotify recomienda desconectar al quedar inactiva. B2 prueba qué pasa con y sin esto.
    var disconnectOnResign = true
    func appWillResignActive() { log("B2", "app inactiva; conectado=\(remote.isConnected)"); if disconnectOnResign, remote.isConnected { remote.disconnect() } }

    // MARK: Delegates
    func appRemoteDidEstablishConnection(_ appRemote: SPTAppRemote) {
        log("B-connect", "OK conectado")
        appRemote.playerAPI?.delegate = self
        appRemote.playerAPI?.subscribe(toPlayerState: { [weak self] _, err in self?.log("B3-subscribe", err == nil ? "OK suscrito" : "KO \(err!.localizedDescription)") })
    }
    func appRemote(_ appRemote: SPTAppRemote, didFailConnectionAttemptWithError error: Error?) { log("B-connect", "KO \(error?.localizedDescription ?? "?")") }
    func appRemote(_ appRemote: SPTAppRemote, didDisconnectWithError error: Error?) { log("B-disconnect", "desconectado \(error?.localizedDescription ?? "")") }
    func playerStateDidChange(_ s: SPTAppRemotePlayerState) {
        let dt = Int(Date().timeIntervalSince(lastStateAt) * 1000); lastStateAt = Date()
        log("B3-state", "\(s.track.name) · \(s.contextTitle) · pausa=\(s.isPaused) · +\(dt) ms")
    }
}

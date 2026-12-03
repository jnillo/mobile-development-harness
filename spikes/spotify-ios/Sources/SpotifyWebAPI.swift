import Foundation
import AuthenticationServices
import CryptoKit
import UIKit

/// PKCE + llamadas a la Web API. Mide tiempos y registra cada resultado.
@MainActor
final class SpotifyWebAPI: NSObject, ASWebAuthenticationPresentationContextProviding {
    private(set) var accessToken: String?
    var log: (String, String) -> Void = { _, _ in }   // (prueba, resultado)

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first ?? ASPresentationAnchor()
    }

    func login() async {
        let verifier = Self.randomString(64)
        let challenge = Data(SHA256.hash(data: Data(verifier.utf8))).base64URL
        var comps = URLComponents(string: "https://accounts.spotify.com/authorize")!
        comps.queryItems = [
            .init(name: "client_id", value: Config.clientID),
            .init(name: "response_type", value: "code"),
            .init(name: "redirect_uri", value: Config.redirectURI),
            .init(name: "scope", value: Config.scopes.joined(separator: " ")),
            .init(name: "code_challenge_method", value: "S256"),
            .init(name: "code_challenge", value: challenge),
        ]
        do {
            let callback: URL = try await withCheckedThrowingContinuation { cont in
                let s = ASWebAuthenticationSession(url: comps.url!, callbackURLScheme: "mood-spike") { url, err in
                    if let url { cont.resume(returning: url) } else { cont.resume(throwing: err ?? URLError(.badURL)) }
                }
                s.presentationContextProvider = self
                s.start()
            }
            guard let code = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "code" })?.value else {
                log("login", "KO sin code"); return
            }
            var req = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
            req.httpMethod = "POST"
            req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            req.httpBody = "grant_type=authorization_code&code=\(code)&redirect_uri=\(Config.redirectURI)&client_id=\(Config.clientID)&code_verifier=\(verifier)".data(using: .utf8)
            let (data, _) = try await URLSession.shared.data(for: req)
            accessToken = (try JSONSerialization.jsonObject(with: data) as? [String: Any])?["access_token"] as? String
            log("login", accessToken == nil ? "KO sin token" : "OK token obtenido")
        } catch { log("login", "KO \(error.localizedDescription)") }
    }

    /// A1/A2: iniciar contexto por Web API. Si deviceID es nil usa el dispositivo activo.
    func play(contextURI: String, deviceID: String? = nil, label: String) async {
        var comps = URLComponents(string: "https://api.spotify.com/v1/me/player/play")!
        if let deviceID { comps.queryItems = [.init(name: "device_id", value: deviceID)] }
        await call(label: label, method: "PUT", url: comps.url!, body: ["context_uri": contextURI])
    }
    func devices() async { await call(label: "devices", method: "GET", url: URL(string: "https://api.spotify.com/v1/me/player/devices")!) }
    func transfer(to id: String) async { await call(label: "transfer", method: "PUT", url: URL(string: "https://api.spotify.com/v1/me/player")!, body: ["device_ids": [id], "play": true]) }
    func currentlyPlaying() async { await call(label: "currently-playing", method: "GET", url: URL(string: "https://api.spotify.com/v1/me/player/currently-playing")!) }
    func playlistItems(_ id: String, label: String) async { await call(label: label, method: "GET", url: URL(string: "https://api.spotify.com/v1/playlists/\(id)/items?limit=3")!) }
    func me() async { await call(label: "me (product=premium?)", method: "GET", url: URL(string: "https://api.spotify.com/v1/me")!) }

    private func call(label: String, method: String, url: URL, body: [String: Any]? = nil) async {
        guard let token = accessToken else { log(label, "KO sin login"); return }
        var req = URLRequest(url: url); req.httpMethod = method
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        if let body { req.setValue("application/json", forHTTPHeaderField: "Content-Type"); req.httpBody = try? JSONSerialization.data(withJSONObject: body) }
        let t0 = Date()
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? -1
            let ms = Int(Date().timeIntervalSince(t0) * 1000)
            let text = String(data: data, encoding: .utf8)?.prefix(300) ?? ""
            log(label, "HTTP \(code) en \(ms) ms \(text)")
        } catch { log(label, "KO \(error.localizedDescription)") }
    }

    private static func randomString(_ n: Int) -> String {
        let chars = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~")
        return String((0..<n).map { _ in chars.randomElement()! })
    }
}

private extension Data {
    var base64URL: String { base64EncodedString().replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "") }
}

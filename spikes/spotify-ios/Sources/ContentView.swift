import SwiftUI

@MainActor
final class SpikeModel: ObservableObject {
    let web = SpotifyWebAPI()
    let remote = AppRemoteController()
    @Published var lines: [String] = []
    /// Registro en orden cronológico, listo para copiar o compartir.
    var exportText: String { lines.reversed().joined(separator: "\n") }
    private var currentPoll: Task<Void, Never>?
    init() {
        let sink: (String, String) -> Void = { [weak self] k, v in
            let line = "\(Date().formatted(date: .omitted, time: .standard)) [\(k)] \(v)"
            DispatchQueue.main.async { self?.lines.insert(line, at: 0) }
            print(line)
        }
        web.log = sink; remote.log = sink
    }
    /// C1: sondea currently-playing cada `seconds` durante 60 s.
    func poll(every seconds: Double) {
        currentPoll?.cancel()
        currentPoll = Task { for _ in 0..<Int(60 / seconds) { if Task.isCancelled { break }; await web.currentlyPlaying(); try? await Task.sleep(nanoseconds: UInt64(seconds * 1e9)) } }
    }
}

struct ContentView: View {
    @EnvironmentObject var m: SpikeModel
    var body: some View {
        NavigationStack {
            List {
                Section("Web API (A1–A3, C1–C3)") {
                    Button("Login (PKCE)") { Task { await m.web.login() } }
                    Button("/me (¿Premium?)") { Task { await m.web.me() } }
                    Button("A1 play playlist propia (dispositivo activo)") { Task { await m.web.play(contextURI: Config.ownPlaylistURI, label: "A1") } }
                    Button("A2 devices") { Task { await m.web.devices() } }
                    Button("A2 play sin dispositivo (cerrar Spotify antes)") { Task { await m.web.play(contextURI: Config.ownPlaylistURI, label: "A2-nodevice") } }
                    Button("C2 play playlist ajena") { Task { await m.web.play(contextURI: Config.otherPlaylistURI, label: "C2-play") } }
                    Button("C2 leer items playlist ajena") { Task { await m.web.playlistItems(Config.otherPlaylistURI.components(separatedBy: ":").last ?? "", label: "C2-items") } }
                    Button("C1 sondeo cada 2 s (60 s)") { m.poll(every: 2) }
                    Button("C1 sondeo cada 5 s (60 s)") { m.poll(every: 5) }
                    Button("C1 sondeo cada 10 s (60 s)") { m.poll(every: 10) }
                }
                Section("App Remote (B1–B3)") {
                    Button("B1 autorizar y reproducir playlist") { m.remote.authorizeAndPlay(Config.ownPlaylistURI) }
                    Button("B1 reproducir álbum") { m.remote.play(Config.albumURI, label: "B1-album") }
                    Button("B1 reproducir pista") { m.remote.play(Config.trackURI, label: "B1-track") }
                    Button("B1 cambiar a playlist ajena") { m.remote.play(Config.otherPlaylistURI, label: "B1-other") }
                    Toggle("Desconectar al quedar inactiva (recomendado por Spotify)", isOn: Binding(get: { m.remote.disconnectOnResign }, set: { m.remote.disconnectOnResign = $0 }))
                    Button("Pausar") { m.remote.pause() }
                }
                Section("Registro (copia y pega en spike-spotify.md)") {
                    HStack {
                        Button("Copiar registro") { UIPasteboard.general.string = m.exportText }
                        Spacer()
                        ShareLink(item: m.exportText) { Label("Compartir", systemImage: "square.and.arrow.up") }
                        Spacer()
                        Button("Borrar", role: .destructive) { m.lines.removeAll() }
                    }.buttonStyle(.borderless)
                    ForEach(m.lines, id: \.self) { Text($0).font(.caption.monospaced()).textSelection(.enabled) }
                }
            }
            .navigationTitle("Spike Spotify")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Copiar") { UIPasteboard.general.string = m.exportText }
                    ShareLink(item: m.exportText) { Image(systemName: "square.and.arrow.up") }
                    Button("Borrar", role: .destructive) { m.lines.removeAll() }
                }
            }
        }
    }
}

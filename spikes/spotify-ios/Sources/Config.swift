import Foundation

/// Rellena estos valores con tu app registrada en https://developer.spotify.com/dashboard
enum Config {
    static let clientID = "TU_CLIENT_ID"
    /// Debe coincidir EXACTAMENTE con un Redirect URI del dashboard y con CFBundleURLTypes.
    static let redirectURI = "mood-spike://spotify-callback"
    /// Playlist propia (o colaborativa) para las pruebas, y una ajena (pública de otra persona).
    static let ownPlaylistURI = "spotify:playlist:PON_AQUI_UNA_PROPIA"
    static let otherPlaylistURI = "spotify:playlist:PON_AQUI_UNA_AJENA"
    static let albumURI = "spotify:album:PON_AQUI_UN_ALBUM"
    static let trackURI = "spotify:track:20I6sIOMTCkB6w7ryavxtO"
    static let scopes = [
        "user-modify-playback-state", "user-read-playback-state", "user-read-currently-playing",
        "playlist-read-private", "playlist-read-collaborative", "user-read-private",
        "app-remote-control", "streaming",
    ]
}

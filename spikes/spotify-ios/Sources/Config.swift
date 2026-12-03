import Foundation

/// Rellena estos valores con tu app registrada en https://developer.spotify.com/dashboard
enum Config {
    static let clientID = "e9c2a568218f49499e9de9fed1912414"
    /// Debe coincidir EXACTAMENTE con un Redirect URI del dashboard y con CFBundleURLTypes.
    static let redirectURI = "mood-spike://spotify-callback"
    /// Playlist propia (o colaborativa) para las pruebas, y una ajena (pública de otra persona).
    static let ownPlaylistURI = "spotify:playlist:2q6vvjHRvMBBXQcJDZ1cvD"
    static let otherPlaylistURI = "spotify:playlist:02TV8FOp652E8Sz82z128F"
    static let albumURI = "spotify:album:4MfkaSrzy4rALiHjgmzso2"
    static let trackURI = "spotify:track:6ux2llhjAuhSLggEaBoaLY"
    static let scopes = [
        "user-modify-playback-state", "user-read-playback-state", "user-read-currently-playing",
        "playlist-read-private", "playlist-read-collaborative", "user-read-private",
        "app-remote-control", "streaming",
    ]
}

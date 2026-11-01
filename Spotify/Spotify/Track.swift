import Foundation

struct Track {
    let title: String
    let artist: String
    let fileName: String
    let coverImageName: String
}

enum TrackLibrary {
    static let tracks: [Track] = [
        Track(title: "Midnight Drive", artist: "Studio Sessions • Original Demo", fileName: "track1", coverImageName: "cover1"),
        Track(title: "Green Horizon", artist: "Studio Sessions • Original Demo", fileName: "track2", coverImageName: "cover2"),
        Track(title: "Soft Focus", artist: "Studio Sessions • Original Demo", fileName: "track3", coverImageName: "cover3"),
        Track(title: "After Hours", artist: "Studio Sessions • Original Demo", fileName: "track4", coverImageName: "cover4"),
        Track(title: "Ocean Air", artist: "Studio Sessions • Original Demo", fileName: "track5", coverImageName: "cover5"),
        Track(title: "City Lights", artist: "Studio Sessions • Original Demo", fileName: "track6", coverImageName: "cover6"),
        Track(title: "Golden Hour", artist: "Studio Sessions • Original Demo", fileName: "track7", coverImageName: "cover7"),
        Track(title: "Slow Motion", artist: "Studio Sessions • Original Demo", fileName: "track8", coverImageName: "cover8"),
        Track(title: "Neon Rain", artist: "Studio Sessions • Original Demo", fileName: "track9", coverImageName: "cover9"),
        Track(title: "Home Again", artist: "Studio Sessions • Original Demo", fileName: "track10", coverImageName: "cover10"),
    ]
}

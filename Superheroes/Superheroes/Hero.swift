

import UIKit



struct Hero: Decodable {
    let id: Int
    let name: String
    let powerstats: PowerStats
    let appearance: Appearance
    let biography: Biography
    let work: Work
    let images: HeroImages
}

struct PowerStats: Decodable {
    let intelligence: Int
    let strength: Int
    let speed: Int
    let durability: Int
    let power: Int
    let combat: Int
}

/// Everything that can be null or "-" in the real data is Optional.
struct Appearance: Decodable {
    let gender: String?
    let race: String?          // null for some heroes
    let height: [String]?      // ["6'8", "203 cm"]
    let weight: [String]?      // ["980 lb", "441 kg"]
    let eyeColor: String?
    let hairColor: String?
}

struct Biography: Decodable {
    let fullName: String?
    let placeOfBirth: String?
    let firstAppearance: String?
    let publisher: String?     // null for some heroes
    let alignment: String?
}

struct Work: Decodable {
    let occupation: String?
    let base: String?
}

struct HeroImages: Decodable {
    let md: String
    let lg: String
}

// MARK: - Messy data

/// Turns the "empty" values of the API into nil, so the UI can show "Unknown".
/// Examples: nil, "", "-", "null", "0 cm", "0 kg".
func clean(_ value: String?) -> String? {
    guard let text = value?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
    let emptyValues: Set<String> = ["", "-", "null", "0 cm", "0 kg", "0 lb", "- lb", "- kg"]
    return emptyValues.contains(text.lowercased()) ? nil : text
}

extension Hero {
    var imageURL: URL? { URL(string: images.lg) }

    var gender: Gender { Gender(apiValue: appearance.gender) }
    var alignment: Alignment { Alignment(apiValue: biography.alignment) }

    /// The metric value is the second element: ["6'8", "203 cm"] -> "203 cm".
    var height: String? { clean(appearance.height?.last) }
    var weight: String? { clean(appearance.weight?.last) }
}

// MARK: - Gender

enum Gender {
    case male, female, unknown

    init(apiValue: String?) {
        switch clean(apiValue)?.lowercased() {
        case "male": self = .male
        case "female": self = .female
        default: self = .unknown
        }
    }

    var title: String {
        switch self {
        case .male: return "Male"
        case .female: return "Female"
        case .unknown: return "Unknown"
        }
    }

    var symbolName: String {
        switch self {
        case .male: return "figure.stand"
        case .female: return "figure.stand.dress"
        case .unknown: return "questionmark"
        }
    }

    var color: UIColor {
        switch self {
        case .male: return .systemBlue
        case .female: return .systemPink
        case .unknown: return .systemGray
        }
    }
}

// MARK: - Alignment

enum Alignment {
    case good, bad, neutral, unknown

    init(apiValue: String?) {
        switch clean(apiValue)?.lowercased() {
        case "good": self = .good
        case "bad": self = .bad
        case "neutral": self = .neutral
        default: self = .unknown
        }
    }

    var title: String {
        switch self {
        case .good: return "Hero"
        case .bad: return "Villain"
        case .neutral: return "Neutral"
        case .unknown: return "Unknown side"
        }
    }

    var symbolName: String {
        switch self {
        case .good: return "shield.lefthalf.filled"
        case .bad: return "flame.fill"
        case .neutral: return "circle.lefthalf.filled"
        case .unknown: return "questionmark.circle"
        }
    }

    var color: UIColor {
        switch self {
        case .good: return .systemGreen
        case .bad: return .systemRed
        case .neutral: return .systemOrange
        case .unknown: return .systemGray
        }
    }
}

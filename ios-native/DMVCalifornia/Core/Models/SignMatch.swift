import Foundation

// MARK: - Road Sign Match

/// A road sign and what it means, in each study language.
struct MatchSign: Decodable, Equatable {
    let id: Int
    let image: String
    /// Language code to meaning.
    let meanings: [String: String]

    /// "/images/traffic-signs/stop.webp" to "traffic-signs/stop"
    var bundleImageName: String {
        let path = image.replacingOccurrences(of: "/images/", with: "")
        return (path as NSString).deletingPathExtension
    }

    func meaning(in language: String) -> String {
        meanings[language] ?? meanings["en"] ?? ""
    }
}

/// One card on the board. Every sign has two: its picture and its meaning.
struct MatchCard: Identifiable, Equatable {
    enum Face: Equatable {
        case picture
        case meaning
    }

    let sign: MatchSign
    let face: Face

    var id: String { "\(sign.id)-\(face)" }
}

/// The rules of the game, without any timing or drawing.
struct MatchBoard {
    static let pairs = 6

    enum Turn: Equatable {
        case ignored
        case first
        case matched
        case missed
    }

    let cards: [MatchCard]
    private(set) var matched: Set<Int> = []
    /// Cards face up now that are not matched yet, at most two.
    private(set) var open: [MatchCard] = []
    private(set) var tries = 0

    init(signs: [MatchSign], pairs: Int = MatchBoard.pairs) {
        let chosen = signs.shuffled().prefix(pairs)
        cards = chosen.flatMap { [MatchCard(sign: $0, face: .picture), MatchCard(sign: $0, face: .meaning)] }.shuffled()
    }

    var isSolved: Bool { !cards.isEmpty && matched.count * 2 == cards.count }
    var pairsFound: Int { matched.count }
    var pairsTotal: Int { cards.count / 2 }

    func isFaceUp(_ card: MatchCard) -> Bool {
        matched.contains(card.sign.id) || open.contains(card)
    }

    mutating func flip(_ card: MatchCard) -> Turn {
        // Two missed cards still showing go back down first.
        if open.count == 2 { open = [] }
        guard !isFaceUp(card) else { return .ignored }

        open.append(card)
        guard open.count == 2 else { return .first }

        tries += 1
        guard open[0].sign.id == open[1].sign.id else { return .missed }
        matched.insert(card.sign.id)
        open = []
        return .matched
    }

    mutating func hideMissed() {
        if open.count == 2 { open = [] }
    }
}

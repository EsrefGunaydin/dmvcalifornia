import SwiftUI

// Shared pieces of the 2026 look: the sunset header with a wave edge, the
// teal accent, the round quiz icons, and the two pictures shared with the
// website (the highway photo and the success seal, both in Assets.xcassets).

// MARK: - Palette

extension Color {
    static let dmvNavy = Color(hex: "13203B")
    static let dmvTealDeep = Color(hex: "0C8F9A")
    static let dmvTealSoft = Color(hex: "DDF4F0")
    static let dmvCanvas = Color(hex: "F3F6FA")
    static let dmvSunsetStart = Color(hex: "FF9A1F")
    static let dmvSunsetEnd = Color(hex: "E5330F")
}

extension LinearGradient {
    /// Orange header gradient, left to right, so a nav bar and the wave strip
    /// under it line up without a seam.
    static let dmvSunset = LinearGradient(
        colors: [.dmvSunsetStart, Color(hex: "F4511E"), .dmvSunsetEnd],
        startPoint: .leading,
        endPoint: .trailing
    )

    /// Same colors on the diagonal, for cards.
    static let dmvSunsetCard = LinearGradient(
        colors: [.dmvSunsetStart, Color(hex: "F4511E"), .dmvSunsetEnd],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let dmvLagoon = LinearGradient(
        colors: [Color(hex: "17C3A6"), .dmvTealDeep],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Shapes

/// A rectangle whose bottom edge is a soft S-curve: lower on the left,
/// rising to the right.
struct WaveBottom: Shape {
    var depth: CGFloat = 18

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - depth))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY - depth * 0.35),
            control1: CGPoint(x: rect.minX + rect.width * 0.60, y: rect.maxY - depth * 1.9),
            control2: CGPoint(x: rect.minX + rect.width * 0.34, y: rect.maxY + depth * 0.95)
        )
        path.closeSubpath()
        return path
    }
}

// MARK: - Shared artwork

/// The highway photo from the website's homepage, cropped to fill whatever
/// it is placed behind. Decorative, so hidden from VoiceOver.
struct HighwayPhoto: View {
    /// Which part of the photo stays in view when it is cropped.
    var alignment: Alignment = .center

    var body: some View {
        GeometryReader { geo in
            Image("HeroHighway")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: geo.size.width, height: geo.size.height, alignment: alignment)
                .clipped()
        }
        .accessibilityHidden(true)
    }
}

/// The "100% Success" seal from the website's homepage.
struct SuccessSeal: View {
    var size: CGFloat = 104

    var body: some View {
        Image("SuccessSeal")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .shadow(color: Color(hex: "0F2557").opacity(0.30), radius: 8, x: 0, y: 5)
            .accessibilityLabel("100% success seal")
    }
}

/// The orange header behind a navigation bar. It is laid out as a thin
/// strip under the bar, and its fill runs up to the top of the screen, so
/// the bar, the status bar and the wave edge are one continuous shape.
struct SunsetWaveStrip: View {
    var height: CGFloat = 18

    var body: some View {
        Color.clear
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .background(
                WaveBottom(depth: height * 0.8)
                    .fill(LinearGradient.dmvSunset)
                    .ignoresSafeArea(edges: .top)
            )
            .accessibilityHidden(true)
    }
}

// MARK: - Small controls

/// Round chevron used as the "go" affordance on cards.
struct CircleChevron: View {
    var fill: Color = .dmvTealSoft
    var tint: Color = .dmvTealDeep
    var size: CGFloat = 30

    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: size * 0.42, weight: .bold))
            .foregroundColor(tint)
            .frame(width: size, height: size)
            .background(Circle().fill(fill))
            .accessibilityHidden(true)
    }
}

/// Section title with the short teal rule under it.
struct BrandSectionTitle: View {
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(.dmvNavy)
            Capsule()
                .fill(LinearGradient.dmvLagoon)
                .frame(width: 38, height: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Quiz icons

struct QuizIconSpec: Equatable {
    enum Art { case symbol, stopSign, trafficLight }

    let symbol: String
    let tint: Color
    /// Stop signs and traffic lights are drawn, since no system symbol fits.
    var art: Art = .symbol
}

enum QuizIcon {
    /// Picks an icon from whatever describes the quiz or question: title,
    /// category and slug. Falls back to a document.
    static func spec(title: String, category: String? = nil, slug: String = "") -> QuizIconSpec {
        let text = "\(title) \(category ?? "") \(slug)".lowercased()
        func has(_ words: String...) -> Bool { words.contains { text.contains($0) } }

        let blue = Color.dmvBlue
        let teal = Color.dmvTealDeep
        let orange = Color(hex: "F4511E")
        let purple = Color(hex: "7C5CD6")
        let green = Color(hex: "2E9E5B")

        // Whole words only: "signal" and "designation" are not signs. A quiz
        // about signs and signals gets the sign.
        let words = Set(text.components(separatedBy: CharacterSet.letters.inverted))
        let signWords: Set<String> = ["sign", "signs", "señal", "señales", "senal", "senales", "işaret", "işaretleri", "isaret", "isaretleri"]
        if !words.isDisjoint(with: signWords) {
            return QuizIconSpec(symbol: "octagon.fill", tint: Color(hex: "E02424"), art: .stopSign)
        }
        if has("signal", "traffic light") {
            return QuizIconSpec(symbol: "circle.fill", tint: Color(hex: "3B4658"), art: .trafficLight)
        }

        // Who the quiz is for
        if has("motorcycle") { return QuizIconSpec(symbol: "scooter", tint: orange) }
        if has("commercial", "cdl", "class a", "class b") { return QuizIconSpec(symbol: "box.truck.fill", tint: blue) }
        if has("boat", "vessel") { return QuizIconSpec(symbol: "sailboat.fill", tint: blue) }
        if has("teen", "provisional", "permit") { return QuizIconSpec(symbol: "graduationcap.fill", tint: purple) }
        if has("senior") { return QuizIconSpec(symbol: "person.fill", tint: purple) }
        if has("veteran", "military") { return QuizIconSpec(symbol: "star.circle.fill", tint: blue) }
        if has("disab", "placard") { return QuizIconSpec(symbol: "figure.roll", tint: blue) }
        if has("new to california", "residency") { return QuizIconSpec(symbol: "house.fill", tint: green) }

        // What the quiz is about. Order matters where words overlap:
        // "emergency" contains "merg", and "safety" shows up in many titles.
        if has("pedestrian", "bicycl", "bike", "crosswalk") { return QuizIconSpec(symbol: "bicycle", tint: green) }
        if has("right-of-way", "right of way", "intersection") {
            return QuizIconSpec(symbol: "arrow.triangle.branch", tint: blue)
        }
        if has("parking") { return QuizIconSpec(symbol: "parkingsign.circle.fill", tint: blue) }
        if has("speed") { return QuizIconSpec(symbol: "speedometer", tint: orange) }
        if has("dui", "alcohol", "drug") { return QuizIconSpec(symbol: "wineglass.fill", tint: purple) }
        if has("emergenc", "accident", "collision") { return QuizIconSpec(symbol: "cross.case.fill", tint: Color(hex: "E02424")) }
        if has("equipment", "registration") { return QuizIconSpec(symbol: "wrench.and.screwdriver.fill", tint: blue) }
        if has("safe", "defensive") { return QuizIconSpec(symbol: "checkmark.shield.fill", tint: teal) }
        if has("sharing") { return QuizIconSpec(symbol: "road.lanes", tint: green) }
        if has("turn", "lane", "passing") { return QuizIconSpec(symbol: "arrow.turn.up.right", tint: blue) }
        if has("freeway", "merging", "highway") { return QuizIconSpec(symbol: "arrow.triangle.merge", tint: blue) }
        if has("lighting", "headlight") { return QuizIconSpec(symbol: "lightbulb.fill", tint: orange) }
        if has("weather", "adverse", "special driving") { return QuizIconSpec(symbol: "cloud.rain.fill", tint: blue) }
        if has("night") { return QuizIconSpec(symbol: "moon.stars.fill", tint: purple) }
        if has("railroad", "school") { return QuizIconSpec(symbol: "exclamationmark.triangle.fill", tint: orange) }
        if has("simulat", "simulador", "simulación", "simulacion") { return QuizIconSpec(symbol: "car.fill", tint: blue) }
        if has("mixed", "review", "hardest", "marathon") { return QuizIconSpec(symbol: "square.grid.2x2.fill", tint: teal) }
        if has("practice", "test", "examen", "quiz") { return QuizIconSpec(symbol: "list.clipboard.fill", tint: teal) }
        return QuizIconSpec(symbol: "doc.text.fill", tint: teal)
    }
}

/// Round tinted badge holding a quiz icon.
struct QuizIconBadge: View {
    let spec: QuizIconSpec
    var size: CGFloat = 50

    var body: some View {
        ZStack {
            Circle().fill(spec.tint.opacity(0.14))
            switch spec.art {
            case .stopSign:
                Image(systemName: "octagon.fill")
                    .font(.system(size: size * 0.66))
                    .foregroundColor(spec.tint)
                Text("STOP")
                    .font(.system(size: size * 0.17, weight: .heavy))
                    .foregroundColor(.white)
            case .trafficLight:
                VStack(spacing: size * 0.045) {
                    ForEach(["EF4444", "F59E0B", "22C55E"], id: \.self) { hex in
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: size * 0.15, height: size * 0.15)
                    }
                }
                .padding(.vertical, size * 0.07)
                .padding(.horizontal, size * 0.08)
                .background(RoundedRectangle(cornerRadius: size * 0.09).fill(spec.tint))
            case .symbol:
                Image(systemName: spec.symbol)
                    .font(.system(size: size * 0.44, weight: .semibold))
                    .foregroundColor(spec.tint)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Navigation bar tint

/// Colors the system back button on a screen with an orange navigation bar.
/// The app's accent is orange, so without this the back arrow disappears
/// into the bar. Restores the earlier tint when the screen goes away, and
/// keeps the swipe-back gesture (a custom back button would lose it).
private struct NavigationBarTintSetter: UIViewControllerRepresentable {
    let color: UIColor

    func makeUIViewController(context: Context) -> Controller { Controller(color: color) }
    func updateUIViewController(_ controller: Controller, context: Context) {}

    final class Controller: UIViewController {
        private let color: UIColor
        private var previous: UIColor?
        private var captured = false

        init(color: UIColor) {
            self.color = color
            super.init(nibName: nil, bundle: nil)
        }

        required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            apply()
        }

        override func didMove(toParent parent: UIViewController?) {
            super.didMove(toParent: parent)
            if parent != nil { apply() }
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            guard captured, let bar = navigationController?.navigationBar else { return }
            bar.tintColor = previous
            captured = false
        }

        private func apply() {
            guard let bar = navigationController?.navigationBar else { return }
            if !captured {
                previous = bar.tintColor
                captured = true
            }
            bar.tintColor = color
        }
    }
}

extension View {
    /// Orange wave header with a white title and a white back button. The
    /// system bar itself is made see-through and the header is drawn behind
    /// it, which looks the same on every iOS version the app supports.
    func sunsetNavigationBar(title: String) -> some View {
        self
            .safeAreaInset(edge: .top, spacing: 0) {
                SunsetWaveStrip()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .accessibilityAddTraits(.isHeader)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .background(NavigationBarTintSetter(color: .white).frame(width: 0, height: 0))
    }
}

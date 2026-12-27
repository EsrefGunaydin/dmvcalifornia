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

    /// A little deeper on the left than the bar gradient, so white text on it
    /// is easy to read.
    static let dmvHeader = LinearGradient(
        colors: [Color(hex: "F58A1E"), Color(hex: "F0591B"), Color(hex: "DF3A10")],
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

/// The outline of California, drawn from map coordinates.
struct CaliforniaShape: Shape {
    /// Width divided by height.
    static let aspectRatio: CGFloat = 0.863

    /// Fractions of the frame, clockwise from the northwest corner.
    private static let outline: [(x: CGFloat, y: CGFloat)] = [
        (0.019, 0.001), (0.115, 0.001), (0.198, 0.000), (0.328, 0.002), (0.429, 0.002), (0.430, 0.184),
        (0.429, 0.318), (0.554, 0.413), (0.673, 0.506), (0.766, 0.582), (0.833, 0.638), (0.951, 0.740),
        (0.951, 0.753), (0.967, 0.771), (0.981, 0.798), (1.000, 0.813), (0.988, 0.827), (0.973, 0.834),
        (0.961, 0.853), (0.965, 0.877), (0.962, 0.893), (0.942, 0.908), (0.949, 0.947), (0.962, 0.948),
        (0.967, 0.968), (0.962, 0.977), (0.943, 0.981), (0.814, 0.991), (0.709, 1.000), (0.697, 0.986),
        (0.697, 0.964), (0.689, 0.938), (0.675, 0.920), (0.645, 0.894), (0.606, 0.871), (0.599, 0.877),
        (0.584, 0.873), (0.586, 0.862), (0.569, 0.841), (0.546, 0.846), (0.505, 0.830), (0.499, 0.817),
        (0.472, 0.802), (0.441, 0.802), (0.416, 0.795), (0.383, 0.798), (0.366, 0.784), (0.370, 0.755),
        (0.364, 0.750), (0.368, 0.729), (0.342, 0.714), (0.341, 0.692), (0.332, 0.691), (0.316, 0.673),
        (0.304, 0.669), (0.300, 0.657), (0.262, 0.614), (0.245, 0.601), (0.241, 0.567), (0.248, 0.570),
        (0.255, 0.550), (0.241, 0.531), (0.224, 0.534), (0.202, 0.517), (0.194, 0.503), (0.196, 0.491),
        (0.184, 0.474), (0.184, 0.446), (0.203, 0.446), (0.195, 0.408), (0.187, 0.412), (0.186, 0.431),
        (0.166, 0.435), (0.143, 0.420), (0.140, 0.395), (0.125, 0.376), (0.105, 0.364), (0.094, 0.350),
        (0.066, 0.323), (0.070, 0.314), (0.057, 0.279), (0.063, 0.260), (0.054, 0.230), (0.029, 0.201),
        (0.005, 0.185), (0.000, 0.166), (0.025, 0.120), (0.029, 0.104), (0.025, 0.092), (0.034, 0.060),
        (0.026, 0.031), (0.015, 0.024)
    ]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addLines(Self.outline.map {
            CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height)
        })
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
        // Clipping hides the rest of the photo but it would still take taps,
        // and so cover buttons above and below.
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The header art of the main tabs: our orange, with the palms and skyline
/// showing through on the right, and the wave edge at the bottom.
struct SkylineBackdrop: View {
    var waveDepth: CGFloat = 20

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomTrailing) {
                LinearGradient.dmvHeader

                Image("Skyline")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: min(geo.size.width * 0.78, 460), height: geo.size.height, alignment: .bottomTrailing)
                    .clipped()
                    .mask(LinearGradient(
                        stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.75)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ))

                // The same orange over the photo, thinner toward the right.
                LinearGradient(
                    stops: [
                        .init(color: .white, location: 0.15),
                        .init(color: Color(hex: "F0672E"), location: 0.62),
                        .init(color: Color(hex: "EE7C4C"), location: 1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .blendMode(.multiply)
                .opacity(0.55)

                LinearGradient(
                    colors: [Color(hex: "E5431A").opacity(0), Color(hex: "E5431A").opacity(0.38)],
                    startPoint: UnitPoint(x: 0.2, y: 0.5),
                    endPoint: UnitPoint(x: 0.7, y: 0.5)
                )
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .clipShape(WaveBottom(depth: waveDepth))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The header of the main tabs: a large white title over the skyline art.
struct SkylineHeader: View {
    let title: String
    let subtitle: String

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal)
        .padding(.top, DMVTheme.Spacing.md)
        .padding(.bottom, 36)
        .frame(maxWidth: .infinity, alignment: .leading)
        // The sides matter on iPhone Duo, where the tabs stand beside the page.
        .background(SkylineBackdrop().ignoresSafeArea(edges: [.top, .horizontal]))
    }
}

/// White card with a soft tint and a diagonal band in the corner.
struct TintedCardBackground: View {
    let tint: Color

    var body: some View {
        ZStack {
            Color.dmvCard
            LinearGradient(colors: [tint.opacity(0.12), tint.opacity(0.03)], startPoint: .topTrailing, endPoint: .bottomLeading)
            CornerBand().fill(tint.opacity(0.09))
        }
    }

    private struct CornerBand: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: rect.width * 0.82, y: 0))
            path.addLine(to: CGPoint(x: rect.width, y: 0))
            path.addLine(to: CGPoint(x: rect.width, y: rect.height * 0.30))
            path.addQuadCurve(
                to: CGPoint(x: rect.width * 0.42, y: rect.height * 0.60),
                control: CGPoint(x: rect.width * 0.72, y: rect.height * 0.58)
            )
            path.addQuadCurve(
                to: CGPoint(x: rect.width * 0.82, y: 0),
                control: CGPoint(x: rect.width * 0.62, y: rect.height * 0.34)
            )
            path.closeSubpath()
            return path
        }
    }
}

/// Teal banner over the highway photo, with one clear button.
struct PromoBanner: View {
    let title: String
    let detail: String
    let button: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DMVTheme.Spacing.md) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Text(detail)
                        .font(DMVTheme.Typography.footnote)
                        .foregroundColor(.white.opacity(0.94))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)

                Spacer(minLength: 0)

                HStack(spacing: 6) {
                    Text(button)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .heavy))
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: "0A6E78"))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color.white))
                .fixedSize()
            }
            .padding(DMVTheme.Spacing.lg)
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    HighwayPhoto(alignment: .trailing)
                    LinearGradient(
                        colors: [Color(hex: "0B4F5C").opacity(0.96), Color(hex: "0C7682").opacity(0.80)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                }
            )
            .cornerRadius(DMVTheme.CornerRadius.xl)
            .contentShape(Rectangle())
            .dmvShadow(DMVTheme.Shadow.md)
        }
        .buttonStyle(.press)
    }
}

/// The "Study Hard" seal from the website's homepage.
struct SuccessSeal: View {
    var size: CGFloat = 104

    var body: some View {
        Image("SuccessSeal")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .shadow(color: Color(hex: "0F2557").opacity(0.30), radius: 8, x: 0, y: 5)
            .accessibilityLabel("Study hard seal")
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
                    .ignoresSafeArea(edges: [.top, .horizontal])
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
    var tint: Color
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
        private var watch: NSKeyValueObservation?
        private var isSettingColor = false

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
            watch = nil
            guard captured, let bar = navigationController?.navigationBar else { return }
            bar.tintColor = previous
            captured = false
        }

        /// Setting the color reports a change too, so this must not answer its
        /// own change. Comparing colors is not enough: while an alert is up,
        /// iOS dims the bar and it never reads back as the color that was set.
        private func keepColor(on bar: UINavigationBar) {
            guard !isSettingColor, bar.tintAdjustmentMode != .dimmed, bar.tintColor != color else { return }
            isSettingColor = true
            bar.tintColor = color
            isSettingColor = false
        }

        private func apply() {
            guard let bar = navigationController?.navigationBar else { return }
            if !captured {
                previous = bar.tintColor
                captured = true
            }
            bar.tintColor = color
            // SwiftUI puts its own tint back when it updates the toolbar, for
            // example after an answer.
            if watch == nil {
                watch = bar.observe(\.tintColor) { [weak self] bar, _ in
                    MainActor.assumeIsolated { self?.keepColor(on: bar) }
                }
            }
        }
    }
}

/// White status bar text over the orange header. On iPhone Duo the bar stands
/// at the side together with the tabs, over the light page, where white
/// symbols could not be seen.
private struct LightBarContent: ViewModifier {
    @State private var barIsAtSide = false
    /// Tells the screen, for its own buttons in the bar.
    let report: Binding<Bool>?

    func body(content: Content) -> some View {
        content
            .toolbarColorScheme(barIsAtSide ? nil : .dark, for: .navigationBar)
            .background(
                GeometryReader { geo in
                    let isAtSide = max(geo.safeAreaInsets.leading, geo.safeAreaInsets.trailing) > 20
                    Color.clear
                        .onAppear { update(isAtSide) }
                        .onChange(of: isAtSide) { update($0) }
                }
            )
    }

    private func update(_ isAtSide: Bool) {
        barIsAtSide = isAtSide
        report?.wrappedValue = isAtSide
    }
}

extension View {
    /// Keeps text and buttons at a comfortable width in the middle of an iPad
    /// screen. Changes nothing on an iPhone.
    func readableWidth(_ width: CGFloat = 720) -> some View {
        frame(maxWidth: width).frame(maxWidth: .infinity)
    }

    /// Orange wave header with a white title and a white back button. The
    /// system bar itself is made see-through and the header is drawn behind
    /// it, which looks the same on every iOS version the app supports.
    func sunsetNavigationBar(title: String, barIsAtSide: Binding<Bool>? = nil) -> some View {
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
            .modifier(LightBarContent(report: barIsAtSide))
            .background(NavigationBarTintSetter(color: .white).frame(width: 0, height: 0))
    }
}

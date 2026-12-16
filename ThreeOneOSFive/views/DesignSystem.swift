import SwiftUI
import UIKit

/// Shared blue-on-black "aura" palette used across the app.
enum AppTheme {
    static let accent = Color(red: 0.16, green: 0.66, blue: 1.00)
    static let accentSoft = Color(red: 0.45, green: 0.85, blue: 1.00)
    static let accentDeep = Color(red: 0.04, green: 0.26, blue: 0.56)
    static let auraCyan = Color(red: 0.18, green: 0.95, blue: 0.96)
    static let pageBackground = Color(red: 0.010, green: 0.020, blue: 0.040)
    static let consoleBackground = Color(red: 0.030, green: 0.058, blue: 0.098)
    static let glass = Color(red: 0.050, green: 0.110, blue: 0.190).opacity(0.72)
    static let edge = accent.opacity(0.45)
    static let glow = accent.opacity(0.32)
    static let pageInset: CGFloat = 16
    static let rowIconSize: CGFloat = 17
    static let rowIconFrame: CGFloat = 28
    static let fileRowIconSize: CGFloat = 17
    static let fileRowIconFrame: CGFloat = 30
    static let fileRowHeight: CGFloat = 60
    static let appIconSize: CGFloat = 32
    static let emptyIconSize: CGFloat = 30
    static let selectionIconSize: CGFloat = 18
    static let monoFont = Font.system(size: 11, weight: .semibold, design: .monospaced)
    static let monoFontSmall = Font.system(size: 9, weight: .bold, design: .monospaced)
}

// MARK: - Backdrops

struct NeonBackdrop: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let longest = max(proxy.size.width, proxy.size.height)
            TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: reduceMotion)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    AppTheme.pageBackground
                    RadialGradient(
                        colors: [AppTheme.accent.opacity(0.30), .clear],
                        center: UnitPoint(
                            x: 0.50 + 0.20 * CGFloat(sin(time * 0.22)),
                            y: 0.10 + 0.06 * CGFloat(cos(time * 0.17))
                        ),
                        startRadius: 2,
                        endRadius: longest * 0.82
                    )
                    RadialGradient(
                        colors: [AppTheme.auraCyan.opacity(0.15), .clear],
                        center: UnitPoint(x: 0.45 + 0.30 * CGFloat(cos(time * 0.16)), y: 0.88),
                        startRadius: 1,
                        endRadius: longest * 0.66
                    )
                    RadialGradient(
                        colors: [AppTheme.accentDeep.opacity(0.55), .clear],
                        center: UnitPoint(x: 0.08, y: 0.42),
                        startRadius: 1,
                        endRadius: longest * 0.55
                    )
                }
            }
            .ignoresSafeArea()
        }
        .accessibilityHidden(true)
    }
}

struct AuraGridOverlay: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 26
            var path = Path()
            var x: CGFloat = 0
            while x <= size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += step
            }
            var y: CGFloat = 0
            while y <= size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += step
            }
            context.stroke(path, with: .color(AppTheme.accent.opacity(0.05)), lineWidth: 0.5)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .ignoresSafeArea()
    }
}

struct FallingRedParticlesBackdrop: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: reduceMotion)) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                let cycle = Double(size.height + 48)

                for particle in 0..<30 {
                    let xFraction = Double((particle * 53 + 17) % 103) / 103
                    let x = size.width * CGFloat(xFraction)
                    let speed = 24 + Double(particle % 6) * 12
                    let phase = Double((particle * 79) % 131) / 131 * cycle
                    let y = CGFloat((time * speed + phase).truncatingRemainder(dividingBy: cycle)) - 24
                    let length: CGFloat = particle.isMultiple(of: 4) ? 18 : 10
                    let streak = CGRect(x: x, y: y, width: 1.4, height: length)
                    context.fill(
                        Path(roundedRect: streak, cornerRadius: 0.7),
                        with: .color(AppTheme.accent.opacity(particle.isMultiple(of: 3) ? 0.42 : 0.20))
                    )

                    if particle.isMultiple(of: 5) {
                        var glow = Path()
                        glow.move(to: CGPoint(x: x + 0.7, y: y))
                        glow.addLine(to: CGPoint(x: x + 0.7, y: y + length + 12))
                        context.stroke(glow, with: .color(AppTheme.accentSoft.opacity(0.26)), lineWidth: 0.6)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .ignoresSafeArea()
    }
}

/// Black background with moving blue auras, a technical grid and code rain.
struct AuraBackground: View {
    var body: some View {
        ZStack {
            NeonBackdrop()
            AuraGridOverlay()
            FallingRedParticlesBackdrop()
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

struct AuraCornerBrackets: View {
    var length: CGFloat = 12
    var lineWidth: CGFloat = 1
    var tint: Color = AppTheme.accent.opacity(0.85)

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            Path { path in
                path.move(to: CGPoint(x: 0, y: length))
                path.addLine(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: length, y: 0))

                path.move(to: CGPoint(x: width - length, y: 0))
                path.addLine(to: CGPoint(x: width, y: 0))
                path.addLine(to: CGPoint(x: width, y: length))

                path.move(to: CGPoint(x: width, y: height - length))
                path.addLine(to: CGPoint(x: width, y: height))
                path.addLine(to: CGPoint(x: width - length, y: height))

                path.move(to: CGPoint(x: length, y: height))
                path.addLine(to: CGPoint(x: 0, y: height))
                path.addLine(to: CGPoint(x: 0, y: height - length))
            }
            .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Blue electric border that traces the edges of any rounded surface.
struct AuraLightningBorder: View {
    var cornerRadius: CGFloat = 16
    var lineWidth: CGFloat = 1.1
    var amplitude: CGFloat = 2.4
    var intensity: Double = 0.85
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 6.0, paused: reduceMotion)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                guard size.width > 10, size.height > 10 else { return }
                let rect = CGRect(origin: .zero, size: size).insetBy(dx: 0.9, dy: 0.9)
                let r = min(cornerRadius, min(rect.width, rect.height) / 2)

                func bolt(_ a: CGPoint, _ b: CGPoint, seed: Double) -> Path {
                    var path = Path()
                    path.move(to: a)
                    let steps = 8
                    let dx = b.x - a.x
                    let dy = b.y - a.y
                    let length = max(hypot(dx, dy), 0.001)
                    let nx = -dy / length
                    let ny = dx / length
                    for step in 1..<steps {
                        let f = CGFloat(step) / CGFloat(steps)
                        let base = CGPoint(x: a.x + dx * f, y: a.y + dy * f)
                        let noise = sin(Double(step) * 2.3 + seed + time * 1.7)
                            * cos(Double(step) * 1.1 - seed * 0.6 + time * 1.1)
                        let offset = CGFloat(noise) * amplitude
                        path.addLine(to: CGPoint(x: base.x + nx * offset, y: base.y + ny * offset))
                    }
                    path.addLine(to: b)
                    return path
                }

                let edges: [(CGPoint, CGPoint, Double)] = [
                    (CGPoint(x: rect.minX + r, y: rect.minY), CGPoint(x: rect.maxX - r, y: rect.minY), 0.4),
                    (CGPoint(x: rect.maxX, y: rect.minY + r), CGPoint(x: rect.maxX, y: rect.maxY - r), 2.1),
                    (CGPoint(x: rect.maxX - r, y: rect.maxY), CGPoint(x: rect.minX + r, y: rect.maxY), 4.0),
                    (CGPoint(x: rect.minX, y: rect.maxY - r), CGPoint(x: rect.minX, y: rect.minY + r), 5.6)
                ]

                let flicker = 0.55 + 0.45 * abs(sin(time * 2.4))
                let path = Path { combined in
                    for edge in edges {
                        combined.addPath(bolt(edge.0, edge.1, seed: edge.2))
                    }
                    combined.move(to: CGPoint(x: rect.minX, y: rect.minY + r))
                    combined.addArc(
                        center: CGPoint(x: rect.minX + r, y: rect.minY + r),
                        radius: r, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false
                    )
                    combined.move(to: CGPoint(x: rect.maxX - r, y: rect.minY))
                    combined.addArc(
                        center: CGPoint(x: rect.maxX - r, y: rect.minY + r),
                        radius: r, startAngle: .degrees(270), endAngle: .degrees(360), clockwise: false
                    )
                    combined.move(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
                    combined.addArc(
                        center: CGPoint(x: rect.maxX - r, y: rect.maxY - r),
                        radius: r, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false
                    )
                    combined.move(to: CGPoint(x: rect.minX + r, y: rect.maxY))
                    combined.addArc(
                        center: CGPoint(x: rect.minX + r, y: rect.maxY - r),
                        radius: r, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false
                    )
                }

                context.stroke(path, with: .color(AppTheme.accent.opacity(0.30 * intensity)), lineWidth: lineWidth * 3.4)
                context.stroke(path, with: .color(AppTheme.accent.opacity(intensity * (0.55 + 0.45 * flicker))), lineWidth: lineWidth)
                context.stroke(path, with: .color(AppTheme.accentSoft.opacity(intensity * 0.45 * flicker)), lineWidth: lineWidth * 0.5)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Toast

struct AuraToastMessage: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let detail: String
    let isOn: Bool
}

@MainActor
final class AuraToastCenter: ObservableObject {
    static let shared = AuraToastCenter()

    @Published private(set) var message: AuraToastMessage?
    private var dismissTask: Task<Void, Never>?

    func show(title: String, detail: String, isOn: Bool) {
        dismissTask?.cancel()
        withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
            message = AuraToastMessage(title: title, detail: detail, isOn: isOn)
        }
        let currentID = message?.id
        dismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            guard let self, self.message?.id == currentID else { return }
            withAnimation(.easeOut(duration: 0.28)) {
                self.message = nil
            }
        }
    }

    func dismiss() {
        dismissTask?.cancel()
        withAnimation(.easeOut(duration: 0.2)) {
            message = nil
        }
    }
}

struct AuraToastOverlay: View {
    @ObservedObject private var center = AuraToastCenter.shared

    var body: some View {
        VStack {
            if let message = center.message {
                HStack(spacing: 11) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill((message.isOn ? AppTheme.accent : AppTheme.accentSoft).opacity(0.18))
                        Image(systemName: message.isOn ? "bolt.fill" : "arrow.uturn.backward.circle.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(message.isOn ? AppTheme.accent : AppTheme.accentSoft)
                    }
                    .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(message.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text(message.detail)
                            .font(AppTheme.monoFontSmall)
                            .tracking(1.5)
                            .foregroundStyle(AppTheme.accentSoft)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.black.opacity(0.92))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.accent.opacity(0.24), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(AppTheme.accent.opacity(0.65), lineWidth: 0.9)
                }
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(message.isOn ? AppTheme.accent : AppTheme.accentSoft)
                        .frame(width: 3)
                        .padding(.vertical, 9)
                        .padding(.leading, 4)
                }
                .shadow(color: AppTheme.accent.opacity(0.55), radius: 16, y: 4)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            Spacer(minLength: 0)
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.82), value: center.message)
        .allowsHitTesting(false)
        .accessibilityHidden(center.message == nil)
    }
}

// MARK: - Surfaces

struct RedGlassPanel: ViewModifier {
    var radius: CGFloat = 18
    var glow: Bool = true

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.glass, AppTheme.pageBackground.opacity(0.94)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                AppTheme.accent.opacity(0.55),
                                AppTheme.auraCyan.opacity(0.18),
                                AppTheme.accent.opacity(0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.9
                    )
            }
            .overlay {
                AuraLightningBorder(cornerRadius: radius, intensity: 0.75)
            }
            .shadow(color: glow ? AppTheme.glow : .clear, radius: glow ? 16 : 0, y: 0)
    }
}

extension View {
    func redGlassPanel(radius: CGFloat = 18, glow: Bool = true) -> some View {
        modifier(RedGlassPanel(radius: radius, glow: glow))
    }

    func auraToastHost() -> some View {
        overlay(alignment: .top) {
            AuraToastOverlay()
        }
    }

    func settingsOptionRow() -> some View {
        self
            .listRowBackground(SettingsOptionCardSurface())
            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
    }

    func settingsOptionCardContent() -> some View {
        self
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { SettingsOptionCardSurface() }
    }
}

struct SettingsOptionCardSurface: View {
    var radius: CGFloat = 12
    var glow: Bool = true

    var body: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Color.black.opacity(0.94))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                AppTheme.accent.opacity(0.22),
                                AppTheme.accentDeep.opacity(0.30),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [AppTheme.accent.opacity(0.78), AppTheme.auraCyan.opacity(0.28)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.9
                    )
            }
            .overlay {
                AuraLightningBorder(cornerRadius: radius, intensity: 0.65)
            }
            .shadow(color: glow ? AppTheme.accent.opacity(0.30) : .clear, radius: glow ? 10 : 0)
    }
}

struct RedPulseButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = 14

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        AppTheme.accent.opacity(configuration.isPressed ? 0.95 : 0.28),
                        lineWidth: 1
                    )
                    .shadow(
                        color: AppTheme.accent.opacity(configuration.isPressed ? 0.75 : 0.18),
                        radius: configuration.isPressed ? 14 : 6
                    )
                    .allowsHitTesting(false)
            }
            .animation(.spring(response: 0.24, dampingFraction: 0.60), value: configuration.isPressed)
    }
}

/// Animated horizontal scan line used on cards and headers.
struct AuraScanLine: View {
    var tint: Color = AppTheme.accent
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var travel: CGFloat = -1

    var body: some View {
        GeometryReader { proxy in
            LinearGradient(
                colors: [.clear, tint.opacity(0.85), .clear],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: max(proxy.size.width * 0.42, 40), height: 1)
            .offset(x: proxy.size.width * travel)
            .onAppear {
                guard !reduceMotion else {
                    travel = 0.3
                    return
                }
                withAnimation(.linear(duration: 2.6).repeatForever(autoreverses: false)) {
                    travel = 1.4
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Components

struct AppRowIcon: View {
    let systemName: String
    var tint: Color = AppTheme.accent
    var symbolSize: CGFloat = AppTheme.rowIconSize
    var frameSize: CGFloat = AppTheme.rowIconFrame

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(tint.opacity(0.14))
                .overlay {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(tint.opacity(0.38), lineWidth: 0.7)
                }
            Image(systemName: systemName)
                .font(.system(size: symbolSize, weight: .medium))
                .foregroundStyle(tint)
        }
        .frame(width: frameSize, height: frameSize)
        .accessibilityHidden(true)
    }
}

struct AppSearchField: View {
    @Binding var text: String
    let prompt: String
    let clearLabel: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(AppTheme.accentSoft)
                .accessibilityHidden(true)

            TextField(prompt, text: $text)
                .font(.system(size: 15, weight: .medium, design: .monospaced))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearLabel)
            }
        }
        .padding(.horizontal, 11)
        .frame(minHeight: 40)
        .redGlassPanel(radius: 12, glow: false)
        .padding(.horizontal, AppTheme.pageInset)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

struct AppLogo: View {
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let icon = UIImage(named: "BrandSamurai") {
                Image(uiImage: icon)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "slider.horizontal.3")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AppTheme.accent)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [AppTheme.accentSoft.opacity(0.9), AppTheme.accent.opacity(0.35)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.9
                )
        }
        .shadow(color: AppTheme.accent.opacity(0.65), radius: 12)
        .accessibilityHidden(true)
    }
}

struct BrandHeaderView: View {
    var logoSize: CGFloat = 70
    var title: String = "𝐄𝐗𝐓𝐄𝐑𝐍𝐀𝐋 𝐁𝐋𝐀𝐙𝐄𝐃 𝐗"
    var subtitle: String? = nil

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .strokeBorder(AppTheme.accent.opacity(0.22), lineWidth: 1)
                    .frame(width: logoSize + 14, height: logoSize + 14)
                AppLogo(size: logoSize)
            }
            VStack(alignment: .leading, spacing: 5) {
                PulsingBrandTitle(title: title)
                HStack(spacing: 6) {
                    Circle()
                        .fill(AppTheme.auraCyan)
                        .frame(width: 5, height: 5)
                    Text(subtitle ?? "SYSTEM ONLINE")
                        .font(AppTheme.monoFontSmall)
                        .tracking(1.4)
                        .foregroundStyle(AppTheme.accentSoft.opacity(0.9))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.86))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accent.opacity(0.20), AppTheme.accentDeep.opacity(0.28), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(AppTheme.accent.opacity(0.55), lineWidth: 0.9)
        }
        .overlay(alignment: .bottom) {
            AuraScanLine()
                .frame(height: 1)
                .padding(.horizontal, 10)
                .padding(.bottom, 1)
        }
        .overlay {
            AuraCornerBrackets(length: 13)
                .padding(4)
        }
        .overlay {
            AuraLightningBorder(cornerRadius: 16, lineWidth: 1.2, intensity: 0.95)
        }
        .shadow(color: AppTheme.accent.opacity(0.32), radius: 14)
    }
}

struct PulsingBrandTitle: View {
    var title = "𝐄𝐗𝐓𝐄𝐑𝐍𝐀𝐋 𝐁𝐋𝐀𝐙𝐄𝐃 𝐗"
    @State private var isGlowing = false

    var body: some View {
        Text(title)
            .font(.system(size: 16, weight: .black, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.62)
            .foregroundStyle(
                LinearGradient(
                    colors: [.white, AppTheme.accentSoft, AppTheme.auraCyan, .white],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .shadow(color: AppTheme.accent.opacity(isGlowing ? 0.90 : 0.30), radius: isGlowing ? 16 : 5)
            .opacity(isGlowing ? 1 : 0.82)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) {
                    isGlowing = true
                }
            }
    }
}
// MARK: - Login

struct AuraLoginView: View {
    @EnvironmentObject private var license: LicenseAuthState
    @Environment(\.appLanguage) private var language
    @FocusState private var keyFocused: Bool
    @State private var glowPhase = false
    @State private var ringRotation: Double = 0

    var body: some View {
        ZStack {
            AuraBackground()

            if license.isValidatingSavedLicense {
                validatingLayer
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        identityHeader
                        accessCard
                        footer
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 26)
                }
            }
        }
        .tint(AppTheme.accent)
        .preferredColorScheme(.dark)
        .task {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                glowPhase = true
            }
            withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                ringRotation = 360
            }
            await license.restoreSavedLicenseIfNeeded()
        }
    }

    private var identityHeader: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .strokeBorder(AppTheme.accent.opacity(0.16), lineWidth: 1)
                    .frame(width: 152, height: 152)

                Circle()
                    .trim(from: 0.04, to: 0.62)
                    .stroke(
                        AngularGradient(
                            colors: [AppTheme.accent, AppTheme.auraCyan, AppTheme.accent.opacity(0.05)],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 2.4, lineCap: .round)
                    )
                    .frame(width: 126, height: 126)
                    .rotationEffect(.degrees(ringRotation))

                Circle()
                    .trim(from: 0.72, to: 0.96)
                    .stroke(AppTheme.accentSoft.opacity(0.60), style: StrokeStyle(lineWidth: 1.4, lineCap: .round))
                    .frame(width: 104, height: 104)
                    .rotationEffect(.degrees(-ringRotation * 1.4))

                AppLogo(size: 68)
                    .scaleEffect(glowPhase ? 1.05 : 0.95)
            }
            .frame(width: 162, height: 162)
            .shadow(color: AppTheme.accent.opacity(0.45), radius: 26)

            PulsingBrandTitle(title: "𝐄𝐗𝐓𝐄𝐑𝐍𝐀𝐋 𝐁𝐋𝐀𝐙𝐄𝐃 𝐗")

            Text("SECURE ACCESS TERMINAL")
                .font(AppTheme.monoFont)
                .tracking(2.6)
                .foregroundStyle(AppTheme.accentSoft.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var accessCard: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
                Text("LICENSE KEY")
                    .font(AppTheme.monoFont)
                    .tracking(2.4)
                    .foregroundStyle(AppTheme.accentSoft)
                Spacer(minLength: 0)
                statusPill
            }

            Text(language.text("license.login.title"))
                .font(.system(size: 20, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text(language.text("license.login.description"))
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                Image(systemName: "key.horizontal.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppTheme.accentSoft.opacity(0.9))

                SecureField(language.text("license.login.placeholder"), text: $license.keyInput)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .focused($keyFocused)
                    .onSubmit {
                        Task { await license.activate() }
                    }

                Button {
                    pasteKey()
                } label: {
                    Image(systemName: "doc.on.clipboard.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(AppTheme.accentSoft)
                        .frame(width: 30, height: 30)
                        .background(AppTheme.accent.opacity(0.16), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(language.text("license.login.paste"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.black.opacity(0.78))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        keyFocused ? AppTheme.accent : AppTheme.accent.opacity(0.34),
                        lineWidth: keyFocused ? 1.3 : 0.9
                    )
            }
            .shadow(color: AppTheme.accent.opacity(keyFocused ? 0.45 : 0.10), radius: keyFocused ? 12 : 4)

            Button {
                keyFocused = false
                Task { await license.activate() }
            } label: {
                HStack(spacing: 8) {
                    if license.isBusy {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .tint(.white)
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "bolt.shield.fill")
                            .font(.system(size: 14, weight: .bold))
                    }
                    Text(license.isBusy ? "VERIFICANDO..." : "ACTIVAR LICENCIA")
                        .font(.system(size: 13, weight: .heavy, design: .monospaced))
                        .tracking(1.4)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accentDeep, AppTheme.accent.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
            }
            .buttonStyle(RedPulseButtonStyle(cornerRadius: 12))
            .disabled(license.isBusy)
            .opacity(license.isBusy ? 0.75 : 1)

            if !license.statusMessage.isEmpty {
                HStack(alignment: .top, spacing: 7) {
                    Image(systemName: license.isAuthorized ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(license.isAuthorized ? AppTheme.auraCyan : .orange)
                    Text(license.statusMessage)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(10)
                .background {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.black.opacity(0.55))
                }
            }

            HStack(spacing: 6) {
                Circle()
                    .fill(AppTheme.auraCyan)
                    .frame(width: 5, height: 5)
                Text("TLS // HANDSHAKE ENCRYPTED")
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.38))
                Spacer(minLength: 0)
            }
        }
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.black.opacity(0.90))
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accent.opacity(0.20), AppTheme.accentDeep.opacity(0.22), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(AppTheme.accent.opacity(0.55), lineWidth: 1)
        }
        .overlay {
            AuraCornerBrackets(length: 16, lineWidth: 1.2)
                .padding(5)
        }
        .overlay {
            AuraLightningBorder(cornerRadius: 18, lineWidth: 1.3, intensity: 1)
        }
        .shadow(color: AppTheme.accent.opacity(0.32), radius: 20)
    }

    private var statusPill: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(license.isAuthorized ? Color.green : AppTheme.accent)
                .frame(width: 5, height: 5)
            Text(license.isAuthorized ? "LINKED" : "SECURE")
                .font(AppTheme.monoFontSmall)
                .tracking(1.1)
                .foregroundStyle(.white.opacity(0.82))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background {
            Capsule().strokeBorder(AppTheme.accent.opacity(0.55), lineWidth: 0.8)
        }
    }

    private var validatingLayer: some View {
        VStack(spacing: 22) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.20))
                    .frame(width: 140, height: 140)
                    .blur(radius: 22)

                Circle()
                    .trim(from: 0.08, to: 0.82)
                    .stroke(AppTheme.accentSoft, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 108, height: 108)
                    .rotationEffect(.degrees(ringRotation))

                AppLogo(size: 70)
                    .scaleEffect(glowPhase ? 1.08 : 0.94)
            }
            .frame(width: 150, height: 150)

            Text(language.text("license.login.validating_license"))
                .font(.system(size: 12, weight: .heavy, design: .monospaced))
                .tracking(1.8)
                .foregroundStyle(.white)

            PulsingBrandTitle(title: "𝐄𝐗𝐓𝐄𝐑𝐍𝐀𝐋 𝐁𝐋𝐀𝐙𝐄𝐃 𝐗")
                .frame(maxWidth: 260)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var footer: some View {
        VStack(spacing: 5) {
            HStack(spacing: 6) {
                Image(systemName: "desktopcomputer")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
                    .shadow(color: AppTheme.accent.opacity(0.75), radius: 6)
                Text("DEV & REVERSE ENGINEERING")
                    .tracking(1.4)
                    .foregroundStyle(AppTheme.accentSoft.opacity(0.62))
            }
            Text("AES-256 // KEYCHAIN VAULT // DEVICE BOUND")
        }
        .font(AppTheme.monoFontSmall)
        .tracking(1.1)
        .foregroundStyle(.white.opacity(0.32))
        .padding(.top, 2)
    }

    private func pasteKey() {
        guard let value = UIPasteboard.general.string else { return }
        license.keyInput = value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

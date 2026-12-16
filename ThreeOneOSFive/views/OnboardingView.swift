import SwiftUI

private enum OnboardingStep: Int, CaseIterable {
    case language = 0, welcome, versions, install

    var next: OnboardingStep? { Self(rawValue: rawValue + 1) }
    var prev: OnboardingStep? { Self(rawValue: rawValue - 1) }
}

struct OnboardingView: View {
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.english.rawValue
    @State private var step: OnboardingStep = .language
    @State private var dragOffset: CGFloat = 0
    var onComplete: () -> Void

    private var language: AppLanguage { AppLanguage(rawValue: languageCode) ?? .english }

    var body: some View {
        ZStack {
            AuraBackground()

            VStack(spacing: 0) {
                header
                pageContent
                controls
            }
        }
        .tint(AppTheme.accent)
        .animation(.spring(response: 0.38, dampingFraction: 0.84), value: step)
        .animation(.spring(response: 0.38, dampingFraction: 0.84), value: languageCode)
    }

    private var header: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                ForEach(OnboardingStep.allCases, id: \.rawValue) { s in
                    Capsule()
                        .fill(s.rawValue <= step.rawValue ? AppTheme.accent : Color.secondary.opacity(0.22))
                        .frame(height: 4)
                        .frame(maxWidth: s == step ? 28 : 18)
                        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: step)
                }
            }
            .padding(.horizontal, AppTheme.pageInset)
            .padding(.top, 18)

            Text(language.text("onboarding.step", "\(step.rawValue + 1)", "\(OnboardingStep.allCases.count)"))
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var pageContent: some View {
        ZStack {
            ForEach(OnboardingStep.allCases, id: \.rawValue) { s in
                if s == step {
                    page(for: s)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                        .id("page-\(s.rawValue)-\(languageCode)")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func page(for s: OnboardingStep) -> some View {
        switch s {
        case .language: languagePage
        case .welcome: welcomePage
        case .versions: versionsPage
        case .install: installPage
        }
    }

    private var languagePage: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 10)
            ZStack {
                Circle()
                    .strokeBorder(AppTheme.accent.opacity(0.22), lineWidth: 1)
                    .frame(width: 94, height: 94)
                AppLogo(size: 72)
                    .shadow(color: AppTheme.accent.opacity(0.65), radius: 18)
            }
            VStack(spacing: 10) {
                Text(language.text("onboarding.language_title"))
                    .font(.system(size: 21, weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(AppTheme.accent)
                        .frame(width: 3, height: 10)
                    Text("SELECT LANGUAGE // LOCALE")
                        .font(AppTheme.monoFontSmall)
                        .tracking(1.7)
                        .foregroundStyle(AppTheme.accentSoft)
                }
                Text(language.text("onboarding.language_subtitle"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            VStack(spacing: 9) {
                ForEach(Array(AppLanguage.allCases.enumerated()), id: \.element.id) { index, option in
                    languageCard(option: option, index: index)
                }
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 10)
        }
    }

    private func languageCard(option: AppLanguage, index: Int) -> some View {
        let isSelected = languageCode == option.rawValue
        return Button {
            withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                languageCode = option.rawValue
            }
        } label: {
            HStack(spacing: 12) {
                Text(String(format: "%02d", index + 1))
                    .font(AppTheme.monoFontSmall)
                    .tracking(1)
                    .foregroundStyle(isSelected ? AppTheme.auraCyan : .white.opacity(0.28))
                    .frame(width: 22, alignment: .leading)

                VStack(alignment: .leading, spacing: 3) {
                    Text(option.displayName)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(languageCodeLabel(for: option))
                        .font(AppTheme.monoFontSmall)
                        .tracking(1.2)
                        .foregroundStyle(isSelected ? AppTheme.accentSoft : .white.opacity(0.35))
                }

                Spacer(minLength: 0)

                ZStack {
                    Circle()
                        .strokeBorder(isSelected ? AppTheme.accent : Color.white.opacity(0.20), lineWidth: 1)
                        .frame(width: 20, height: 20)
                    if isSelected {
                        Circle()
                            .fill(AppTheme.accent)
                            .frame(width: 10, height: 10)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.black.opacity(0.86))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.accent.opacity(isSelected ? 0.30 : 0.08), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        isSelected ? AppTheme.accent.opacity(0.85) : AppTheme.accent.opacity(0.22),
                        lineWidth: isSelected ? 1.2 : 0.8
                    )
            }
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(isSelected ? AppTheme.accent : Color.clear)
                    .frame(width: 3)
                    .padding(.vertical, 9)
            }
            .shadow(color: AppTheme.accent.opacity(isSelected ? 0.45 : 0.05), radius: isSelected ? 12 : 3)
        }
        .buttonStyle(RedPulseButtonStyle(cornerRadius: 12))
    }

    private var welcomePage: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 10)
            AppLogo(size: 96)
            VStack(spacing: 10) {
                PulsingBrandTitle(title: language.text("onboarding.welcome_title"))
                    .multilineTextAlignment(.center)
                Text(language.text("onboarding.welcome_message"))
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            Label(language.text("onboarding.welcome_badge"), systemImage: "checkmark.seal.fill")
                 .font(.footnote.weight(.semibold))
                 .foregroundStyle(AppTheme.accent)
                 .padding(.horizontal, 14)
                 .padding(.vertical, 8)
                 .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            Spacer(minLength: 10)
        }
    }

    private var versionsPage: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 8)
             ZStack {
                 RoundedRectangle(cornerRadius: 18, style: .continuous)
                     .fill(Color(uiColor: .secondarySystemBackground))
                     .overlay(
                         RoundedRectangle(cornerRadius: 10, style: .continuous)
                             .stroke(AppTheme.accent.opacity(0.3), lineWidth: 1)
                     )
                     .frame(width: 72, height: 72)
                 Image(systemName: "iphone.gen2")
                     .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(AppTheme.accent)
            }
            VStack(spacing: 8) {
                Text(language.text("onboarding.versions_title"))
                    .font(.title3.weight(.bold))
                    .multilineTextAlignment(.center)
                Text(language.text("onboarding.versions_subtitle"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 22)
            }
            VStack(alignment: .leading, spacing: 10) {
                ForEach(ExploitSupportPolicy.supportedMajorVersions, id: \.self) { major in
                    versionRow(
                        icon: "checkmark.circle.fill",
                        title: "iOS \(major)",
                        value: language.text(
                            "onboarding.build_count",
                            "\(ExploitSupportPolicy.buildCount(forMajor: major))"
                        ),
                        color: .green
                    )
                }
            }
            .padding(.horizontal, 20)
            Text(language.text("onboarding.versions_footer", AppInfo.osVersion, AppInfo.osBuild))
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer(minLength: 8)
        }
    }

    private var installPage: some View {
        VStack(spacing: 16) {
            Spacer(minLength: 8)
             ZStack {
                 RoundedRectangle(cornerRadius: 10, style: .continuous)
                     .fill(Color(uiColor: .secondarySystemBackground))
                     .overlay(
                         RoundedRectangle(cornerRadius: 10, style: .continuous)
                             .stroke(Color.orange.opacity(0.4), lineWidth: 1)
                     )
                     .frame(width: 72, height: 72)
                 Image(systemName: "exclamationmark.shield.fill")
                     .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(.orange)
            }
            VStack(spacing: 8) {
                Text(language.text("onboarding.install_title"))
                    .font(.title3.weight(.bold))
                    .multilineTextAlignment(.center)
                Text(language.text("onboarding.install_message"))
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 22)
            }
            VStack(alignment: .leading, spacing: 10) {
                installBullet(icon: "checkmark.seal.fill", text: language.text("onboarding.install_ok"), color: .green)
                installBullet(icon: "xmark.octagon.fill", text: language.text("onboarding.install_bad"), color: .red)
            }
            .padding(14)
             .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 20)
            Text(language.text("onboarding.install_footer"))
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Spacer(minLength: 8)
        }
    }

    private func versionRow(icon: String, title: String, value: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(color)
            Text(title).font(.subheadline.weight(.semibold))
            Spacer()
            Text(value).font(.subheadline.monospaced()).foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func installBullet(icon: String, text: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.body.weight(.semibold))
            Text(text)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func languageCodeLabel(for option: AppLanguage) -> String {
        switch option {
        case .english: return "EN"
        case .vietnamese: return "VI"
        case .simplifiedChinese: return "ZH"
        case .portuguese: return "PT-BR"
        case .spanish: return "ES"
        }
    }

    private var controls: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                if step != .language {
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                            if let prev = step.prev { step = prev }
                        }
                    } label: {
                        Label(language.text("common.back"), systemImage: "chevron.left")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }

                Button {
                    if let next = step.next {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                            step = next
                        }
                    } else {
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                            onComplete()
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(language.text(step == .install ? "common.finish" : "common.next"))
                        if step != .install {
                            Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(.horizontal, 20)

            if step == .language {
                Text(language.text("onboarding.language_hint"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) { Rectangle().fill(AppTheme.edge).frame(height: 0.7) }
    }
}

enum OnboardingStore {
    static let completedVersionKey = "onboarding.completedVersion"
    static let completedFingerprintKey = "onboarding.completedFingerprint"

    static var currentVersion: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0"
        return "\(v) (\(b))"
    }

    /// Per-install token: executable mtime changes on every overwrite even if version stays the same.
    static var bundleToken: String {
        if let exe = Bundle.main.executablePath,
           let attrs = try? FileManager.default.attributesOfItem(atPath: exe),
           let date = attrs[.modificationDate] as? Date {
            return String(Int(date.timeIntervalSince1970))
        }
        if let attrs = try? FileManager.default.attributesOfItem(atPath: Bundle.main.bundlePath),
           let date = (attrs[.creationDate] as? Date) ?? (attrs[.modificationDate] as? Date) {
            return String(Int(date.timeIntervalSince1970))
        }
        return "0"
    }

    static var currentFingerprint: String { "\(currentVersion)#\(bundleToken)" }

    static var completedVersion: String? {
        UserDefaults.standard.string(forKey: completedVersionKey)
    }

    static var completedFingerprint: String? {
        UserDefaults.standard.string(forKey: completedFingerprintKey)
    }

    static func shouldShow() -> Bool {
#if targetEnvironment(simulator)
        if ProcessInfo.processInfo.arguments.contains("--skip-onboarding") { return false }
        if ProcessInfo.processInfo.arguments.contains("--reset-onboarding") { return true }
#endif
        let fp = currentFingerprint
        if let stored = completedFingerprint, !stored.isEmpty {
            return stored != fp
        }
        // Migration: old installs only have completedVersion
        if let completed = completedVersion, !completed.isEmpty {
            if completed == currentVersion {
                // Same version, migrate silently - next overwrite will be detected via fingerprint
                UserDefaults.standard.set(fp, forKey: completedFingerprintKey)
                return false
            }
            return true
        }
        return true
    }

    static func markCompleted() {
        UserDefaults.standard.set(currentVersion, forKey: completedVersionKey)
        UserDefaults.standard.set(currentFingerprint, forKey: completedFingerprintKey)
    }
}

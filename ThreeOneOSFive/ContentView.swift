import SwiftUI
import UIKit

struct ContentView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var tabNavigation: AppTabNavigationState

    init() {
        _tabNavigation = State(initialValue: AppTabNavigationState())
    }

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                regularLayout
            } else {
                compactLayout
            }
        }
        .tint(AppTheme.accent)
        .imageScale(.small)
        .onAppear {
            tabNavigation.reconcileSelection(with: featureVisibility)
        }
    }

    private var compactLayout: some View {
        TabView(selection: tabSelection) {
            ForEach(featureVisibility.visibleSections) { section in
                sectionContent(section)
                    .tabItem {
                        CompactTabLabel(
                            title: language.text(section.titleKey),
                            systemImage: section.systemImage
                        )
                    }
                    .tag(section.rawValue)
            }
        }
    }

    private var regularLayout: some View {
        NavigationSplitView {
            List {
                ForEach(featureVisibility.visibleSections) { section in
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            tabNavigation.select(section.rawValue)
                        }
                    } label: {
                        Label(language.text(section.titleKey), systemImage: section.systemImage)
                            .fontWeight(section.rawValue == tabNavigation.selectedTab ? .semibold : .regular)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .listRowBackground(
                        section.rawValue == tabNavigation.selectedTab
                            ? AppTheme.accent.opacity(0.14)
                            : Color.clear
                    )
                    .accessibilityAddTraits(
                        section.rawValue == tabNavigation.selectedTab ? .isSelected : []
                    )
                }
            }
            .navigationTitle("Support Patch")
            .navigationSplitViewColumnWidth(min: 210, ideal: 240, max: 300)
        } detail: {
            sectionContent(selectedVisibleSection)
                .id(selectedVisibleSection.rawValue)
        }
        .navigationSplitViewStyle(.balanced)
    }

    @ViewBuilder
    private func sectionContent(_ section: AppSection) -> some View {
        switch section {
        case .home:
            DashboardView()
        case .settings:
            SettingsView()
        }
    }

    private var tabSelection: Binding<Int> {
        Binding(
            get: { tabNavigation.selectedTab },
            set: { tabNavigation.select($0) }
        )
    }

    private var featureVisibility: FeatureVisibility {
        FeatureVisibility()
    }

    private var selectedVisibleSection: AppSection {
        guard let section = AppSection(rawValue: tabNavigation.selectedTab),
              featureVisibility.isVisible(section) else {
            return .home
        }
        return section
    }
}

private struct CompactTabLabel: View {
    let title: String
    let systemImage: String

    @ViewBuilder
    var body: some View {
        if let image = UIImage(
            systemName: systemImage,
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        )?.withRenderingMode(.alwaysTemplate) {
            Image(uiImage: image)
        } else {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .medium))
        }
        Text(title)
    }
}

private extension AppSection {
    var titleKey: String {
        switch self {
        case .home: return "tab.home"
        case .settings: return "settings.title"
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .settings: return "gearshape.2.fill"
        }
    }
}

// MARK: - DashboardView
private struct DashboardView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    BrandHeaderView(
                        logoSize: 70,
                        title: "𝐄𝐗𝐓𝐄𝐑𝐍𝐀𝐋 𝐁𝐋𝐀𝐙𝐄𝐃 𝐗"
                    )
                        .padding(.horizontal, AppTheme.pageInset)
                        .padding(.top, 4)
                    statusConsole
                    deviceSection
                    VStack(spacing: 12) {
                        FreeFireGameEntryView(game: .max)
                        FreeFireGameEntryView(game: .regular)
                        FreeFireGameEntryView(game: .capCut)
                    }
                }
                .padding(.vertical, 10)
            }
            .background { AuraBackground() }
            .navigationBarTitleDisplayMode(.inline)
            .tint(AppTheme.accent)
        }
    }

    private var statusConsole: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.16))
                    .frame(width: 42, height: 42)
                Image(systemName: appState.isSupported ? "checkmark.shield.fill" : "exclamationmark.triangle.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(appState.isSupported ? AppTheme.auraCyan : .orange)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("EXTERNAL // CORE")
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.8)
                    .foregroundStyle(AppTheme.accentSoft)
                Text(language.text(appState.isSupported ? "settings.supported" : "settings.exploit_unverified"))
                    .font(.system(size: 13, weight: .heavy, design: .monospaced))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
            Text(appState.securityBlocked ? "LOCK" : "READY")
                .font(AppTheme.monoFontSmall)
                .tracking(1.6)
                .foregroundStyle(appState.securityBlocked ? .orange : AppTheme.auraCyan)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background {
                    Capsule().strokeBorder(AppTheme.accent.opacity(0.5), lineWidth: 0.8)
                }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.black.opacity(0.88))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accent.opacity(0.18), AppTheme.accentDeep.opacity(0.20), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(AppTheme.accent.opacity(0.50), lineWidth: 0.9)
        }
        .overlay(alignment: .bottom) {
            AuraScanLine()
                .frame(height: 1)
                .padding(.horizontal, 12)
                .padding(.bottom, 1)
        }
        .overlay {
            AuraCornerBrackets(length: 11)
                .padding(4)
        }
        .overlay {
            AuraLightningBorder(cornerRadius: 14, intensity: 0.8)
        }
        .shadow(color: AppTheme.accent.opacity(0.28), radius: 12)
        .padding(.horizontal, AppTheme.pageInset)
    }

    private var deviceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(AppTheme.accent)
                    .frame(width: 3, height: 11)
                Text(language.text("dashboard.device_status"))
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.8)
                    .foregroundStyle(AppTheme.accentSoft)
                    .textCase(.uppercase)
                Spacer(minLength: 0)
                Text("SYS // STATUS")
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.30))
            }

            DashboardStatusRow(
                title: language.text("dashboard.hardware_model"),
                value: AppInfo.displayMachineName,
                systemImage: "iphone",
                tint: AppTheme.accent
            )
            DashboardStatusRow(
                title: language.text("settings.ios_version"),
                value: "iOS \(AppInfo.osVersion) (\(AppInfo.osBuild))",
                systemImage: "info.circle.fill",
                tint: AppTheme.accent
            )
            DashboardStatusRow(
                title: language.text("settings.exploit_compatibility"),
                value: language.text(appState.isSupported ? "settings.supported" : "settings.exploit_unverified"),
                systemImage: appState.isSupported ? "checkmark.seal.fill" : "exclamationmark.triangle.fill",
                tint: appState.isSupported ? AppTheme.accent : .orange
            )

            if appState.kernelExploitApplicable && AppInfo.versionTuple.major < 26 {
                DashboardStatusRow(
                    title: language.text("dashboard.kernel_status"),
                    value: language.text(appState.kernelExploitRunning
                        ? "dashboard.kernel_running"
                        : (appState.exploitStatus.isSuccess ? "dashboard.kernel_active" : "dashboard.kernel_inactive")),
                    systemImage: appState.exploitStatus.isSuccess ? "bolt.fill" : "bolt.slash.fill",
                    tint: appState.exploitStatus.isSuccess ? .green : .secondary
                )
            }
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.black.opacity(0.80))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(AppTheme.accent.opacity(0.28), lineWidth: 0.8)
        }
        .padding(.horizontal, AppTheme.pageInset)
    }
}

private struct DashboardStatusRow: View {
    let title: String
    let value: String
    let systemImage: String
    let tint: Color

    var body: some View {
        HStack(spacing: 10) {
            AppRowIcon(systemName: systemImage, tint: tint, symbolSize: 15, frameSize: 30)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.1)
                    .textCase(.uppercase)
                    .foregroundStyle(.white.opacity(0.45))
                Text(value)
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundStyle(tint == AppTheme.accent ? Color.white : tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
            Circle()
                .fill(tint)
                .frame(width: 5, height: 5)
                .shadow(color: tint.opacity(0.8), radius: 4)
        }
        .settingsOptionCardContent()
    }
}

private extension FreeFireGame {
    var scheme: String {
        switch self {
        case .max: return "freefiremax"
        case .regular: return "freefire"
        case .capCut: return "com.googleusercontent.apps.753696289953-c71g0mbsqjtrtdgf1ov874fpru7f22g6"
        }
    }

    var titleKey: String {
        switch self {
        case .max: return "freefire.title"
        case .regular: return "freefire.title_regular"
        case .capCut: return "capcut.title"
        }
    }

    var artworkName: String {
        switch self {
        case .max: return "FreeFireMax"
        case .regular: return "FreeFire"
        case .capCut: return ""
        }
    }

    var logoURL: String {
        "https://play-lh.googleusercontent.com/M78HyakHaxKrjoeqYx41E9DXfVYYtx67nvc7Ks4G4zFQeaAJdGCi8gzzGSrHIwlrmnJS6zD9S4fAXqdEwfuHQAQ=w480-h960"
    }

    var aimProjectNames: [String] {
        switch self {
        case .max: return [
                "Aim Neck", "Aim Chest", "Aim Drag", "Aim Đầu",
                "Aim Cuello 95", "Aim Pecho 95", "Aim Cabeza 95", "Aim Drag 95"
            ]
        case .regular: return [
                "Aim Body Free Fire", "Aim Drag Free Fire", "Aim Neck Free Fire", "Aim Head Free Fire", "Unlock FPS 144",
                "Aim Cuello 95 Free Fire", "Aim Pecho 95 Free Fire", "Aim Cabeza 95 Free Fire", "Aim Drag 95 Free Fire"
            ]
        case .capCut: return ["CapCut Pro"]
        }
    }

    var locationProjectNames: [String] {
        switch self {
        case .max: return ["Súng Trắng", "Chạm Đỏ"]
        case .regular: return [
                "Chams + Holo tím",
                "Chams Không màu",
                "ChamsKhongMau",
                "Định vị blue",
                "DinhViBlue",
                "Định Vị"
            ]
        case .capCut: return []
        }
    }

    var skinProjectNames: [String] {
        switch self {
        case .max: return []
        case .regular: return ["Mod Skin Gojo"]
        case .capCut: return []
        }
    }

    var openGameKey: String {
        switch self {
        case .max: return "freefire.open_game"
        case .regular: return "freefire.open_game_regular"
        case .capCut: return "capcut.open"
        }
    }

    var bundleIDs: [String] {
        switch self {
        case .max: return ["com.dts.freefiremax"]
        case .regular: return ["com.dts.freefireth"]
        case .capCut: return ["com.lemon.lvoverseas"]
        }
    }

    /// Only true when the target app is actually installed on the device.
    func canOpen() -> Bool {
        bundleIDs.contains(where: Self.isBundleInstalled)
    }

    static func isBundleInstalled(_ bundleID: String) -> Bool {
        if let info = appInfoForBundleID(bundleID) as? [String: Any],
           let found = info["found"] as? NSNumber,
           found.boolValue {
            return true
        }
        return false
    }
}

// MARK: - FreeFireGameEntryView
private struct FreeFireGameEntryView: View {
    @Environment(\.appLanguage) private var language
    let game: FreeFireGame
    @State private var isAvailable: Bool
    @State private var showNotice = false
    @State private var showUnavailableNotice = false
    @State private var navigateToPatch = false

    init(game: FreeFireGame) {
        self.game = game
        _isAvailable = State(initialValue: game.canOpen())
    }

    var body: some View {
        Button {
            let currentlyAvailable = game.canOpen()
            isAvailable = currentlyAvailable
            guard currentlyAvailable else {
                showUnavailableNotice = true
                return
            }
            if game == .max || game == .regular {
                showNotice = true
            } else {
                navigateToPatch = true
            }
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .strokeBorder(AppTheme.accent.opacity(isAvailable ? 0.45 : 0.15), lineWidth: 1)
                        .frame(width: 84, height: 84)
                    FreeFireArtwork(game: game, size: 68)
                }
                .frame(width: 88, height: 88)
                .shadow(color: AppTheme.accent.opacity(isAvailable ? 0.45 : 0), radius: 16)

                Text(language.text(game.titleKey))
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(isAvailable ? .white : .white.opacity(0.45))

                HStack(spacing: 5) {
                    Circle()
                        .fill(isAvailable ? AppTheme.auraCyan : Color.orange)
                        .frame(width: 5, height: 5)
                    Text(isAvailable ? "TAP TO CONNECT" : language.text("dashboard.unavailable"))
                        .font(AppTheme.monoFontSmall)
                        .tracking(1.4)
                        .foregroundStyle(isAvailable ? AppTheme.accentSoft : .orange.opacity(0.85))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.black.opacity(0.86))
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.accent.opacity(0.18), Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(AppTheme.accent.opacity(isAvailable ? 0.55 : 0.20), lineWidth: 0.9)
            }
            .overlay {
                AuraCornerBrackets(length: 13)
                    .padding(5)
            }
            .overlay {
                AuraLightningBorder(cornerRadius: 18, intensity: isAvailable ? 0.9 : 0.4)
            }
            .opacity(isAvailable ? 1 : 0.7)
        }
        .buttonStyle(RedPulseButtonStyle(cornerRadius: 18))
        .navigationDestination(isPresented: $navigateToPatch) {
            FreeFirePatchView(game: game)
        }
        .alert(language.text("freefire.notice_title"), isPresented: $showNotice) {
            Button(language.text("freefire.notice_confirm")) {
                navigateToPatch = true
            }
        } message: {
            Text(language.text("freefire.notice_message"))
        }
        .alert(language.text("dashboard.unavailable"), isPresented: $showUnavailableNotice) {
            Button(language.text("freefire.notice_confirm"), role: .cancel) {}
        } message: {
            Text(language.text("dashboard.app_missing_message"))
        }
        .tint(AppTheme.accent)
        .padding(.horizontal, 16)
        .padding(.top, 0)
        .onAppear {
            isAvailable = game.canOpen()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            isAvailable = game.canOpen()
        }
    }
}

// MARK: - FreeFirePatchView
private struct FreeFirePatchView: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.openURL) private var openURL
    let game: FreeFireGame
    @StateObject private var store: PatchProjectStore
    @State private var selectedSegment = 0
    @State private var isLoading = true
    @State private var loadError: String?
    @State private var isGameAvailable: Bool
    @State private var shortcutRequest: AimShortcutRequest?
    @AppStorage(AimShortcutPreferences.visibilityKey) private var aimShortcutsVisible = true
    @ObservedObject private var feedbackCenter = AuraPatchFeedbackCenter.shared
    @Namespace private var patchTabNamespace

    init(game: FreeFireGame) {
        self.game = game
        _store = StateObject(wrappedValue: PatchProjectStoreRegistry.shared.store(for: game))
        _isGameAvailable = State(initialValue: game.canOpen())
    }

    // MARK: - Hàm lấy danh sách item
    private var aimItems: [PatchLibraryItem] {
        var matchedIDs = Set<UUID>()
        return game.aimProjectNames.compactMap { name in
            let acceptedNames = aimNameAliases(for: name)
            // Prefer the package file name: the Pose bundles keep their own
            // embedded name, so the file is what tells Pose01 and Pose05 apart.
            let byFileName = store.items.first(where: { item in
                acceptedNames.contains(
                    normalizedPatchName(item.packageURL.deletingPathExtension().lastPathComponent)
                )
            })
            let byProjectName = store.items.first(where: { item in
                acceptedNames.contains(normalizedPatchName(item.project?.name ?? ""))
            })
            guard let item = byFileName ?? byProjectName,
                  matchedIDs.insert(item.id).inserted else {
                return nil
            }
            return item
        }
    }

    private func normalizedPatchName(_ name: String) -> String {
        name.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: Locale(identifier: "en_US_POSIX")
        )
        .filter { $0.isLetter || $0.isNumber }
    }

    private func makeShortcutRequest(for item: PatchLibraryItem, enabled: Bool) -> AimShortcutRequest? {
        let command = AimShortcutCommand(
            game: game,
            option: AimShortcutIdentifier.optionID(for: item),
            enabled: enabled
        )
        guard let url = command.url else { return nil }
        return AimShortcutRequest(
            title: aimDisplayName(for: item),
            enabled: enabled,
            url: url
        )
    }

    private func aimNameAliases(for name: String) -> Set<String> {
        let normalized = normalizedPatchName(name)
        var aliases: Set<String> = [normalized]
        if normalized == "aimdau" { aliases.insert("aimhead") }
        if normalized == "aimhead" { aliases.insert("aimdau") }
        return aliases
    }

    private var aimToggleGroup: PatchToggleGroup {
        game == .max ? .aimMax : .aimFreeFire
    }

    private func setPatchEnabled(
        _ enabled: Bool,
        for item: PatchLibraryItem,
        group: PatchToggleGroup
    ) {
        let currentlyAvailable = game.canOpen()
        isGameAvailable = currentlyAvailable
        guard currentlyAvailable else { return }
        store.setEnabled(enabled, for: item, group: group)
    }

    private var locationItems: [PatchLibraryItem] {
        let names = game.locationProjectNames
        var seen: Set<UUID> = []
        return names.compactMap { name in
            guard let match = store.items.first(where: { item in
                let currentName = item.project?.name ?? item.packageURL.deletingPathExtension().lastPathComponent
                let normalizedName = currentName.lowercased()
                let aliasSet = [name.lowercased(), name.replacingOccurrences(of: " ", with: "").lowercased()]
                return aliasSet.contains(normalizedName)
                    || normalizedName == name.lowercased().replacingOccurrences(of: " ", with: "")
                    || normalizedName == "chamskhongmau"
                    || normalizedName == "dinhviblue"
            }) else { return nil }
            if seen.insert(match.id).inserted { return match }
            return nil
        }
    }

    // MARK: - Display Name
    private func aimDisplayName(for item: PatchLibraryItem) -> String {
        let name = item.project?.name ?? item.packageURL.deletingPathExtension().lastPathComponent
        // Display labels only - the internal project names stay untouched.
        switch normalizedPatchName(item.packageURL.deletingPathExtension().lastPathComponent) {
        case "aimcuello95", "aimcuello95freefire": return "Aim Cuello"
        case "aimpecho95", "aimpecho95freefire": return "Aim Pecho"
        case "aimcabeza95", "aimcabeza95freefire": return "Aim Head"
        case "aimdrag95", "aimdrag95freefire": return "Aim Drag"
        default: break
        }
        switch normalizedPatchName(name) {
        case "aimneck", "aimneckfreefire": return language.text("freefire.aim_neck")
        case "aimchest": return language.text("freefire.aim_chest")
        case "aimdrag", "aimdragfreefire": return language.text("freefire.aim_drag")
        case "aimdau", "aimhead": return language.text("freefire.aim_head")
        case "aimbodyfreefire": return language.text("freefire.aim_body")
        case "aimheadfreefire": return language.text("freefire.aim_head")
        case "unlockfps144": return language.text("freefire.unlock_fps_144")
        default: return item.project?.name ?? language.text("freefire.aim_file")
        }
    }

    private func locationDisplayName(for item: PatchLibraryItem) -> String {
        switch item.project?.name ?? item.packageURL.deletingPathExtension().lastPathComponent {
        case "Súng Trắng": return language.text("freefire.white_gun")
        case "Chạm Đỏ": return language.text("freefire.red_touch")
        case "Chams + Holo tím": return language.text("freefire.chams_holo")
        case "Chams Không màu", "ChamsKhongMau": return language.text("freefire.chams_no_color")
        case "Định vị blue", "DinhViBlue": return language.text("freefire.blue_location")
        case "Định Vị": return language.text("freefire.location_main")
        default: return item.project?.name ?? language.text("freefire.location")
        }
    }

    private var skinItems: [PatchLibraryItem] {
        game.skinProjectNames.compactMap { name in
            store.items.first { $0.project?.name == name }
        }
    }

    private func skinDisplayName(for item: PatchLibraryItem) -> String {
        switch item.project?.name ?? item.packageURL.deletingPathExtension().lastPathComponent {
        case "Mod Skin Gojo": return language.text("freefire.gojo")
        default: return item.project?.name ?? language.text("freefire.mod_skin")
        }
    }

    // MARK: - Body
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                ZStack {
                    Circle()
                        .strokeBorder(AppTheme.accent.opacity(0.30), lineWidth: 1)
                        .frame(width: 134, height: 134)
                    Circle()
                        .trim(from: 0.10, to: 0.90)
                        .stroke(
                            AngularGradient(colors: [AppTheme.accent, AppTheme.auraCyan, AppTheme.accent], center: .center),
                            style: StrokeStyle(lineWidth: 2.2, lineCap: .round)
                        )
                        .frame(width: 118, height: 118)
                        .rotationEffect(.degrees(Double(selectedSegment) * 120))
                        .animation(.spring(response: 0.42, dampingFraction: 0.72), value: selectedSegment)
                    FreeFireArtwork(game: game, size: 104)
                }
                .frame(width: 146, height: 146)
                .shadow(color: AppTheme.accent.opacity(0.45), radius: 20)

                Text(language.text(game.titleKey))
                    .font(.system(size: 19, weight: .heavy, design: .rounded))
                    .frame(maxWidth: .infinity)
                HStack(spacing: 6) {
                    Circle()
                        .fill(isGameAvailable ? AppTheme.auraCyan : Color.orange)
                        .frame(width: 5, height: 5)
                    Text("PATCH CONTROL // iOS \(AppInfo.osVersion)")
                        .font(AppTheme.monoFontSmall)
                        .tracking(1.5)
                        .foregroundStyle(AppTheme.accentSoft.opacity(0.85))
                }

                if isLoading {
                    ProgressView(language.text("freefire.loading"))
                        .padding(.vertical, 40)
                } else if let error = loadError {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                } else {
                    // Nội dung chính
                    if let project = aimItems.first?.project {
                        Text(project.allBundleIdentifiers.joined(separator: ", "))
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    if game != .capCut {
                        patchConsoleHeader
                        HStack(spacing: 6) {
                            patchTab(index: 0, titleKey: "freefire.aim_selection", systemImage: "scope")
                            patchTab(index: 1, titleKey: "freefire.holograms", systemImage: "location.fill")
                            patchTab(index: 2, titleKey: "freefire.mod_skin", systemImage: "paintbrush.fill")
                        }
                        .padding(5)
                        .background {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.black.opacity(0.86))
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(AppTheme.accent.opacity(0.38), lineWidth: 0.9)
                        }
                        .overlay(alignment: .bottom) {
                            AuraScanLine()
                                .frame(height: 1)
                                .padding(.horizontal, 12)
                                .padding(.bottom, 1)
                        }
                    }

                    if game == .capCut {
                        if let item = aimItems.first {
                            PatchToggleCard(title: language.text("capcut.activate_pro"), systemImage: "crown.fill", isOn: Binding(
                                get: { store.isApplied(item) },
                                set: { setPatchEnabled($0, for: item, group: .capCut) }
                            ), disabled: store.isBusy || !isGameAvailable)
                        }
                    } else if selectedSegment == 0 {
                        if aimItems.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundStyle(AppTheme.accent)
                                Text(language.text("patch.empty_title"))
                                    .font(.headline)
                                Text(language.text("patch.empty_message"))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .redGlassPanel(radius: 15)
                        } else {
                            ForEach(aimItems) { item in
                                VStack(spacing: 8) {
                                    if item.isLocked {
                                        Button {
                                            store.requestUnlock(for: item)
                                        } label: {
                                            LockedAimPatchCard(title: aimDisplayName(for: item))
                                        }
                                        .buttonStyle(RedPulseButtonStyle(cornerRadius: 15))
                                        .disabled(store.isBusy || !isGameAvailable)
                                    } else {
                                        PatchToggleCard(
                                            title: aimDisplayName(for: item),
                                            systemImage: "scope",
                                            code: String(format: "AIM-%02d", (aimItems.firstIndex(where: { $0.id == item.id }) ?? 0) + 1),
                                            isOn: Binding(
                                                get: { store.isApplied(item) },
                                                set: { setPatchEnabled($0, for: item, group: aimToggleGroup) }
                                            ),
                                            disabled: store.isBusy || !isGameAvailable
                                        )
                                    }
                                    if aimShortcutsVisible && !item.isLocked {
                                        AimShortcutPanel { enabled in
                                            guard let request = makeShortcutRequest(for: item, enabled: enabled) else { return }
                                            UIPasteboard.general.string = request.url.absoluteString
                                            shortcutRequest = request
                                        }
                                    }
                                }
                            }
                        }
                    } else if selectedSegment == 1 {
                        ForEach(locationItems) { item in
                            PatchToggleCard(title: locationDisplayName(for: item), systemImage: "location.fill", isOn: Binding(
                                get: { store.isApplied(item) },
                                set: { setPatchEnabled($0, for: item, group: .location) }
                            ), disabled: store.isBusy || !isGameAvailable)
                        }
                    } else {
                        ForEach(skinItems) { item in
                            PatchToggleCard(title: skinDisplayName(for: item), systemImage: "tshirt.fill", isOn: Binding(
                                get: { store.isApplied(item) },
                                set: { setPatchEnabled($0, for: item, group: .skin) }
                            ), disabled: store.isBusy || !isGameAvailable)
                        }
                    }

                    Button {
                        let currentlyAvailable = game.canOpen()
                        isGameAvailable = currentlyAvailable
                        guard currentlyAvailable,
                              let url = URL(string: "\(game.scheme)://") else { return }
                        openURL(url)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: isGameAvailable ? "gamecontroller.fill" : "gamecontroller")
                                .font(.system(size: 16, weight: .bold))
                            Text((isGameAvailable ? language.text(game.openGameKey) : language.text("dashboard.unavailable")).uppercased())
                                .font(.system(size: 13, weight: .heavy, design: .monospaced))
                                .tracking(1.5)
                                .lineLimit(1)
                                .minimumScaleFactor(0.65)
                            Spacer(minLength: 0)
                            Image(systemName: isGameAvailable ? "bolt.fill" : "slash.circle.fill")
                                .font(.system(size: 14, weight: .bold))
                                .opacity(isGameAvailable ? 1 : 0.4)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: isGameAvailable
                                            ? [AppTheme.accentDeep, AppTheme.accent, AppTheme.auraCyan.opacity(0.85)]
                                            : [Color(uiColor: .systemGray5), Color(uiColor: .systemGray4)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.white.opacity(0.22), .clear],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                }
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(AppTheme.accentSoft.opacity(isGameAvailable ? 0.85 : 0.2), lineWidth: 1)
                        }
                        .overlay {
                            if isGameAvailable {
                                AuraLightningBorder(cornerRadius: 14, lineWidth: 1.2, amplitude: 3, intensity: 1)
                            }
                        }
                        .shadow(color: AppTheme.accent.opacity(isGameAvailable ? 0.55 : 0), radius: 16, y: 4)
                    }
                    .disabled(!isGameAvailable)
                    .buttonStyle(RedPulseButtonStyle(cornerRadius: 14))
                    .padding(.top, 4)
                }
            }
            .padding(16)
        }
        .background { AuraBackground() }
        .tint(AppTheme.accent)
        .navigationTitle(language.text(game.titleKey))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            isGameAvailable = game.canOpen()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            isGameAvailable = game.canOpen()
        }
        .task {
            await loadPatchLibrary()
        }
        .sheet(item: $shortcutRequest) { request in
            AimShortcutSheet(request: request)
        }
        .overlay {
            PatchActivityOverlay(
                busy: store.isBusy,
                feedback: feedbackCenter.feedback,
                onDismiss: { feedbackCenter.clear() }
            )
        }
        .overlay {
            if let alert = store.alert {
                PatchOperationDialog(alert: alert) {
                    store.alert = nil
                }
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
                .zIndex(10)
            }
        }
    }

    private var patchConsoleHeader: some View {
        let moduleCount = aimItems.count + locationItems.count + skinItems.count
        let label: String = {
            switch selectedSegment {
            case 1: return language.text("freefire.holograms")
            case 2: return language.text("freefire.mod_skin")
            default: return language.text("freefire.aim_selection")
            }
        }()
        let symbol = selectedSegment == 1 ? "location.fill" : (selectedSegment == 2 ? "paintbrush.fill" : "scope")
        let device = game == .max ? "FF MAX" : (game == .regular ? "FF MOBILE" : "CAPCUT")
        return HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(AppTheme.accent.opacity(0.16))
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
            }
            .frame(width: 28, height: 28)
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(AppTheme.accent.opacity(0.45), lineWidth: 0.7)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("\(label.uppercased()) // LOADOUT")
                    .font(.system(size: 10, weight: .heavy, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                Text("\(moduleCount) MODULES // \(device)")
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.1)
                    .foregroundStyle(AppTheme.accentSoft.opacity(0.72))
            }

            Spacer(minLength: 0)

            HStack(spacing: 4) {
                Circle()
                    .fill(isGameAvailable ? AppTheme.auraCyan : Color.orange)
                    .frame(width: 4, height: 4)
                Text(isGameAvailable ? "LINKED" : "OFFLINE")
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.0)
                    .foregroundStyle(.white.opacity(0.78))
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 4)
            .background { Capsule().strokeBorder(AppTheme.accent.opacity(0.50), lineWidth: 0.7) }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.black.opacity(0.88))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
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
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(AppTheme.accent.opacity(0.50), lineWidth: 0.9)
        }
        .overlay {
            AuraCornerBrackets(length: 11)
                .padding(4)
        }
        .overlay(alignment: .bottom) {
            AuraScanLine()
                .frame(height: 1)
                .padding(.horizontal, 12)
                .padding(.bottom, 1)
        }
        .overlay {
            AuraLightningBorder(cornerRadius: 14, intensity: 0.85)
        }
        .shadow(color: AppTheme.accent.opacity(0.25), radius: 10)
    }

    private func patchTab(index: Int, titleKey: String, systemImage: String) -> some View {
        let isActive = selectedSegment == index
        return Button {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                selectedSegment = index
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .bold))
                Text(language.text(titleKey))
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(0.5)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
            }
            .foregroundStyle(isActive ? .white : AppTheme.accentSoft.opacity(0.72))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isActive ? AppTheme.accent.opacity(0.30) : Color.clear)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(isActive ? AppTheme.accent.opacity(0.85) : Color.clear, lineWidth: 1)
            }
            .shadow(color: isActive ? AppTheme.accent.opacity(0.50) : .clear, radius: 8)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Hàm tải patch (chạy background)
    private func loadPatchLibrary() async {
        // Chỉ tải một lần (dùng static flag)
        guard !Self.loadedGames.contains(game) else {
            // Nếu đã tải, chỉ cần reload store và tắt loading
            await MainActor.run {
                store.reload()
                isLoading = false
            }
            return
        }

        // Bắt đầu loading
        await MainActor.run {
            isLoading = true
            loadError = nil
        }

        // Chạy tác vụ nặng trong background
        await Task.detached(priority: .userInitiated) {
            do {
                // Gọi các hàm install (có thể là đồng bộ, nhưng chạy ở background)
                // Nếu các hàm này throw, catch sẽ bắt
                try await withCheckedThrowingContinuation { continuation in
                    DispatchQueue.global(qos: .userInitiated).async {
                        // Thực hiện cài đặt
                        for patch in game.bundledPatches {
                            if patch.resourceName.hasSuffix(".3105") {
                                PatchProjectLibrary.installBundledFileIfNeeded(
                                    filename: patch.resourceName,
                                    projectName: patch.projectName,
                                    password: patch.password
                                )
                            } else {
                                PatchProjectLibrary.installBundledPackageIfNeeded(
                                    resourceName: patch.resourceName,
                                    projectName: patch.projectName,
                                    password: patch.password
                                )
                            }
                        }

                        // Sau khi cài xong, reload store
                        DispatchQueue.main.async {
                            store.reload()
                            // Đánh dấu đã load
                            Self.loadedGames.insert(game)
                            continuation.resume()
                        }
                    }
                }
                // Cập nhật UI: tắt loading
                await MainActor.run {
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    loadError = "Failed to load patches: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }.value // chờ task hoàn thành
    }

    // Static flag để chỉ load một lần
    private static var loadedGames: Set<FreeFireGame> = []
}

struct PatchOperationDialog: View {
    @Environment(\.appLanguage) private var language
    let alert: PatchStoreAlert
    let onDismiss: () -> Void

    private var isSuccess: Bool { alert.titleKey == "common.done" }

    var body: some View {
        ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea()
            VStack(spacing: 15) {
                Image(systemName: isSuccess ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)
                    .shadow(color: AppTheme.glow, radius: 12)
                Text(language.text(alert.titleKey))
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(alert.message(language: language))
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.78))
                    .multilineTextAlignment(.center)
                Button(action: onDismiss) {
                    Text(language.text("common.ok"))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(AppTheme.accent.opacity(0.86), in: Capsule())
                }
                .buttonStyle(RedPulseButtonStyle(cornerRadius: 24))
            }
            .padding(22)
            .frame(maxWidth: 340)
            .redGlassPanel(radius: 22)
            .padding(.horizontal, 28)
        }
        .animation(.easeOut(duration: 0.18), value: alert.id)
        .accessibilityAddTraits(.isModal)
    }
}

private struct AimShortcutRequest: Identifiable {
    let id = UUID()
    let title: String
    let enabled: Bool
    let url: URL
}

private struct AimShortcutPanel: View {
    @Environment(\.appLanguage) private var language
    let onCreate: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "shortcuts")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppTheme.accent)
                Text(language.text("aim.shortcuts_section").uppercased())
                    .font(AppTheme.monoFontSmall)
                    .tracking(1.2)
                    .foregroundStyle(AppTheme.accentSoft)
                Spacer(minLength: 0)
            }
            Text(language.text("aim.shortcuts_hint"))
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.65))
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                shortcutButton(titleKey: "aim.shortcut_create_on", systemImage: "plus.circle.fill") {
                    onCreate(true)
                }
                shortcutButton(titleKey: "aim.shortcut_create_off", systemImage: "minus.circle.fill") {
                    onCreate(false)
                }
            }
        }
        .padding(12)
        .redGlassPanel(radius: 14, glow: false)
    }

    private func shortcutButton(titleKey: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(language.text(titleKey), systemImage: systemImage)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .lineLimit(1)
                .minimumScaleFactor(0.65)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(AppTheme.accent.opacity(0.22), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(AppTheme.accent.opacity(0.55), lineWidth: 0.8)
                }
        }
        .buttonStyle(.plain)
    }
}

private struct AimShortcutSheet: View {
    @Environment(\.appLanguage) private var language
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    let request: AimShortcutRequest
    @State private var copied = true

    private var actionLabel: String {
        language.text(request.enabled ? "aim.shortcut_action_on" : "aim.shortcut_action_off")
    }

    var body: some View {
        ZStack {
            AuraBackground()
            VStack(spacing: 14) {
                HStack(spacing: 10) {
                    Image(systemName: "shortcuts")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(AppTheme.accent)
                    Text(language.text("aim.shortcut_sheet_title"))
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                    Spacer(minLength: 0)
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white.opacity(0.75))
                            .padding(8)
                            .background(Color.white.opacity(0.10), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                Text(language.text("aim.shortcut_sheet_message", request.title, actionLabel))
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.78))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(request.url.absoluteString)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(AppTheme.accentSoft)
                    .textSelection(.enabled)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                HStack(spacing: 10) {
                    Button {
                        UIPasteboard.general.string = request.url.absoluteString
                        copied = true
                    } label: {
                        Label(
                            language.text(copied ? "aim.shortcut_copied" : "aim.shortcut_copy"),
                            systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc"
                        )
                        .font(.caption.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    Button {
                        if let url = URL(string: "shortcuts://create-shortcut") {
                            openURL(url)
                        }
                    } label: {
                        Label(language.text("aim.shortcut_open"), systemImage: "arrow.up.right")
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 11)
                            .foregroundStyle(.white)
                            .background(AppTheme.accent.opacity(0.82), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            .padding(18)
        }
        .presentationDetents([.medium])
    }
}

private struct LockedAimPatchCard: View {
    @Environment(\.appLanguage) private var language
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .foregroundStyle(AppTheme.accent)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(language.text("patch.tap_to_unlock"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.accent)
        }
        .padding(14)
        .redGlassPanel(radius: 15)
    }
}

private struct PatchToggleCard: View {
    let title: String
    let systemImage: String
    var code: String? = nil
    @Binding var isOn: Bool
    var disabled = false

    @State private var isPulsing = false

    var body: some View {
        Button {
            guard !disabled else { return }
            let next = !isOn
            withAnimation(.spring(response: 0.30, dampingFraction: 0.76)) {
                isOn = next
            }
            AuraPatchFeedbackCenter.shared.show(title: title, isOn: next)
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill((isOn ? AppTheme.accent : AppTheme.accentSoft).opacity(isOn ? 0.22 : 0.10))
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(isOn ? AppTheme.accent : AppTheme.accentSoft.opacity(0.85))
                }
                .frame(width: 34, height: 34)
                .overlay {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(AppTheme.accent.opacity(isOn ? 0.70 : 0.28), lineWidth: 0.8)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 14, weight: .heavy, design: .monospaced))
                        .tracking(0.6)
                        .textCase(.uppercase)
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.62)
                    Text(((code.map { $0 + " · " } ?? "") + (isOn ? "PROTOCOL // ACTIVE" : "PROTOCOL // IDLE")).uppercased())
                        .font(AppTheme.monoFontSmall)
                        .tracking(1.2)
                        .foregroundStyle(isOn ? AppTheme.auraCyan : .white.opacity(0.34))
                }

                Spacer(minLength: 0)

                ZStack {
                    Capsule()
                        .fill(isOn ? AppTheme.accent.opacity(0.85) : Color.white.opacity(0.10))
                        .frame(width: 40, height: 21)
                        .overlay {
                            Capsule()
                                .strokeBorder(AppTheme.accent.opacity(isOn ? 0.90 : 0.28), lineWidth: 0.8)
                        }
                    Circle()
                        .fill(.white)
                        .frame(width: 15, height: 15)
                        .shadow(color: isOn ? AppTheme.accent : .clear, radius: 6)
                        .offset(x: isOn ? 9.5 : -9.5)
                }
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 12)
            .background {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(Color.black.opacity(0.88))
                    .overlay {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        AppTheme.accent.opacity(isOn ? 0.34 : 0.10),
                                        AppTheme.accentDeep.opacity(isOn ? 0.26 : 0.08),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(
                        AppTheme.accent.opacity(isOn ? (isPulsing ? 1.0 : 0.60) : 0.30),
                        lineWidth: isOn ? 1.3 : 0.9
                    )
            }
            .overlay(alignment: .leading) {
                Capsule()
                    .fill(isOn ? AppTheme.accent : Color.white.opacity(0.16))
                    .frame(width: 3)
                    .padding(.vertical, isOn ? 8 : 18)
            }
            .overlay(alignment: .bottom) {
                if isOn {
                    AuraScanLine()
                        .frame(height: 1)
                        .padding(.horizontal, 12)
                }
            }
            .overlay {
                AuraLightningBorder(
                    cornerRadius: 15,
                    lineWidth: isOn ? 1.2 : 0.9,
                    intensity: isOn ? 1 : 0.5
                )
            }
            .shadow(
                color: AppTheme.accent.opacity(isOn ? (isPulsing ? 0.62 : 0.30) : 0.08),
                radius: isOn ? (isPulsing ? 16 : 9) : 4
            )
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .opacity(disabled ? 0.55 : 1)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}

// MARK: - FreeFireArtwork
private struct FreeFireArtwork: View {
    let game: FreeFireGame
    let size: CGFloat

    var body: some View {
        Group {
            if game == .capCut, let logoURL = URL(string: game.logoURL) {
                AsyncImage(url: logoURL) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        fallbackArtwork
                    }
                }
            } else if let image = UIImage(named: game.artworkName) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                fallbackArtwork
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.2, style: .continuous))
    }

    private var fallbackArtwork: some View {
        Image(systemName: game == .capCut ? "crown.fill" : "gamecontroller.fill")
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.accent)
    }
}

// MARK: - Patch feedback

struct AuraPatchFeedback: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let isOn: Bool
}

@MainActor
final class AuraPatchFeedbackCenter: ObservableObject {
    static let shared = AuraPatchFeedbackCenter()

    @Published private(set) var feedback: AuraPatchFeedback?

    func show(title: String, isOn: Bool) {
        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
            feedback = AuraPatchFeedback(title: title, isOn: isOn)
        }
    }

    func clear() {
        withAnimation(.easeOut(duration: 0.24)) {
            feedback = nil
        }
    }
}

// MARK: - PatchActivityOverlay

/// Loader shown while a patch is applied or restored. When the work ends the
/// result message appears under the loader for an activation and floats in the
/// middle of the screen for a restore.
struct PatchActivityOverlay: View {
    var busy: Bool = true
    var feedback: AuraPatchFeedback? = nil
    var onDismiss: () -> Void = {}

    var body: some View {
        ZStack {
            if busy || feedback != nil {
                Color.black.opacity(busy ? 0.42 : 0.26)
                    .ignoresSafeArea()
                    .transition(.opacity)

                if busy {
                    VStack(spacing: 15) {
                        AuraActivityRing(completed: false)
                        Text("SINCRONIZANDO PROTOCOLO…")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .tracking(2)
                            .foregroundStyle(AppTheme.accentSoft.opacity(0.88))
                    }
                    .transition(.opacity)
                } else if let feedback {
                    if feedback.isOn {
                        VStack(spacing: 14) {
                            AuraActivityRing(completed: true)
                            AuraPatchResultCard(feedback: feedback)
                        }
                        .padding(.horizontal, 24)
                        .transition(.opacity)
                    } else {
                        AuraPatchResultCard(feedback: feedback)
                            .padding(.horizontal, 24)
                            .transition(
                                .asymmetric(
                                    insertion: .scale(scale: 0.9).combined(with: .opacity),
                                    removal: .opacity
                                )
                            )
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.22), value: busy)
        .animation(.spring(response: 0.38, dampingFraction: 0.85), value: feedback)
        .allowsHitTesting(busy)
        .task(id: dismissKey) {
            guard !busy, feedback != nil else { return }
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            guard !Task.isCancelled else { return }
            onDismiss()
        }
    }

    private var dismissKey: String {
        "\(busy)-\(feedback?.id.uuidString ?? "-")"
    }
}

/// Realistic multi-layer activity ring used by the patch loader.
struct AuraActivityRing: View {
    var completed: Bool = false
    @State private var spin = false
    @State private var counterSpin = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            Circle()
                .fill(AppTheme.accent.opacity(0.18))
                .frame(width: 104, height: 104)
                .blur(radius: 18)

            Circle()
                .strokeBorder(AppTheme.accent.opacity(0.16), lineWidth: 1)
                .frame(width: 104, height: 104)

            Circle()
                .stroke(
                    AppTheme.accent.opacity(0.34),
                    style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [2, 6])
                )
                .frame(width: 92, height: 92)
                .rotationEffect(.degrees(spin ? 360 : 0))

            Circle()
                .trim(from: 0.02, to: 0.62)
                .stroke(
                    AngularGradient(
                        colors: [AppTheme.accent, AppTheme.accentSoft, AppTheme.accent.opacity(0.10)],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 3.6, lineCap: .round)
                )
                .frame(width: 80, height: 80)
                .rotationEffect(.degrees(spin ? 360 : 0))

            Circle()
                .trim(from: 0.10, to: 0.34)
                .stroke(AppTheme.auraCyan.opacity(0.75), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
                .frame(width: 64, height: 64)
                .rotationEffect(.degrees(counterSpin ? -360 : 0))

            if completed {
                Image(systemName: "checkmark")
                    .font(.system(size: 23, weight: .black))
                    .foregroundStyle(AppTheme.auraCyan)
                    .shadow(color: AppTheme.auraCyan.opacity(0.9), radius: 12)
                    .scaleEffect(pulse ? 1.06 : 0.94)
            } else {
                Circle()
                    .fill(AppTheme.accent)
                    .frame(width: 10, height: 10)
                    .blur(radius: 1)
                    .scaleEffect(pulse ? 1.25 : 0.8)
                    .opacity(pulse ? 1 : 0.4)
                    .shadow(color: AppTheme.accent, radius: pulse ? 18 : 6)
            }

            ForEach(0..<12, id: \.self) { index in
                Capsule()
                    .fill(AppTheme.accent.opacity(0.18 + 0.10 * Double(index % 3)))
                    .frame(width: 1, height: 4)
                    .offset(y: -56)
                    .rotationEffect(.degrees(Double(index) * 30 + (spin ? 360 : 0)))
            }
        }
        .frame(width: 126, height: 126)
        .overlay {
            AuraLightningBorder(
                cornerRadius: 63,
                lineWidth: 0.8,
                amplitude: 1.6,
                intensity: completed ? 0.75 : 0.45
            )
        }
        .shadow(color: AppTheme.accent.opacity(0.55), radius: 24)
        .onAppear {
            withAnimation(.linear(duration: 1.1).repeatForever(autoreverses: false)) {
                spin = true
            }
            withAnimation(.linear(duration: 1.7).repeatForever(autoreverses: false)) {
                counterSpin = true
            }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}

/// Hacker-style result badge shown after a patch is applied or restored.
struct AuraPatchResultCard: View {
    let feedback: AuraPatchFeedback

    var body: some View {
        VStack(spacing: 9) {
            HStack(spacing: 7) {
                Image(systemName: feedback.isOn ? "bolt.fill" : "arrow.uturn.backward.circle.fill")
                    .font(.system(size: 10, weight: .bold))
                Text((feedback.isOn ? "OPCIÓN ACTIVADA" : "OPCIÓN RESTAURADA").uppercased())
                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
                    .tracking(1.8)
            }
            .foregroundStyle(feedback.isOn ? AppTheme.auraCyan : AppTheme.accentSoft)

            Text(feedback.title.uppercased())
                .font(.system(size: 15, weight: .heavy, design: .monospaced))
                .tracking(0.9)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.62)

            HStack(spacing: 5) {
                Circle()
                    .fill(feedback.isOn ? AppTheme.auraCyan : AppTheme.accentSoft)
                    .frame(width: 4, height: 4)
                Text(feedback.isOn ? "PROTOCOLO BLOQUEADO" : "PROTOCOLO RESTAURADO")
                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.45))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
        .frame(maxWidth: 300)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.black.opacity(0.94))
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    AppTheme.accent.opacity(0.30),
                                    AppTheme.accentDeep.opacity(0.28),
                                    Color.clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(AppTheme.accent.opacity(0.60), lineWidth: 0.9)
        }
        .overlay {
            AuraCornerBrackets(length: 12)
                .padding(5)
        }
        .overlay(alignment: .bottom) {
            AuraScanLine()
                .frame(height: 1)
                .padding(.horizontal, 14)
                .padding(.bottom, 2)
        }
        .overlay {
            AuraLightningBorder(cornerRadius: 16, lineWidth: 1.1, intensity: 0.95)
        }
        .shadow(color: AppTheme.accent.opacity(0.55), radius: 20)
    }
}

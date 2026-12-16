import AVFoundation
import Foundation

struct PatchStoreAlert: Identifiable {
    let id = UUID()
    let titleKey: String
    let messageKey: String
    var messageArgument: String?

    init(titleKey: String, messageKey: String, messageArgument: String? = nil) {
        self.titleKey = titleKey
        self.messageKey = messageKey
        self.messageArgument = messageArgument
    }

    func message(language: AppLanguage) -> String {
        if let messageArgument {
            return language.text(messageKey, messageArgument)
        }
        return language.text(messageKey)
    }
}

enum PatchToggleGroup {
    case aimMax
    case aimFreeFire
    case location
    case skin
    case capCut
}

struct BundledPatch {
    let resourceName: String
    let projectName: String
    let password: String?
}

enum FreeFireGame: Hashable {
    case max
    case regular
    case capCut

    var bundledPatches: [BundledPatch] {
        switch self {
        case .max:
            return [
                BundledPatch(resourceName: "AimNeck", projectName: "Aim Neck", password: "nmkiosvn"),
                BundledPatch(resourceName: "AimChest", projectName: "Aim Chest", password: "nmkiosvn"),
                BundledPatch(resourceName: "AimDrag", projectName: "Aim Drag", password: "nmkiosvn"),
                BundledPatch(resourceName: "AimDau", projectName: "Aim Đầu", password: "nmkiosvn"),
                BundledPatch(resourceName: "SungTrang", projectName: "Súng Trắng", password: "YaBao"),
                BundledPatch(resourceName: "ChamDo", projectName: "Chạm Đỏ", password: "YaBao"),
                BundledPatch(resourceName: "Pose01", projectName: "Aim Cuello 95", password: nil),
                BundledPatch(resourceName: "Pose02", projectName: "Aim Pecho 95", password: nil),
                BundledPatch(resourceName: "Pose03", projectName: "Aim Cabeza 95", password: nil),
                BundledPatch(resourceName: "Pose04", projectName: "Aim Drag 95", password: nil)
            ]
        case .regular:
            return [
                BundledPatch(resourceName: "AimNeckFreeFire", projectName: "Aim Neck Free Fire", password: "james"),
                BundledPatch(resourceName: "AimBodyFreeFire", projectName: "Aim Body Free Fire", password: "james"),
                BundledPatch(resourceName: "AimDragFreeFire", projectName: "Aim Drag Free Fire", password: "james"),
                BundledPatch(resourceName: "AimHeadFreeFire", projectName: "Aim Head Free Fire", password: "YB"),
                BundledPatch(resourceName: "UnlockFPS144", projectName: "Unlock FPS 144", password: "alpha_fps"),
                BundledPatch(resourceName: "ChamsHoloTim", projectName: "Chams + Holo tím", password: "james"),
                BundledPatch(resourceName: "ChamsKhongMau", projectName: "Chams Không màu", password: "@dovietphuog"),
                BundledPatch(resourceName: "DinhViBlue", projectName: "Định vị blue", password: "james"),
                BundledPatch(resourceName: "DinhVi", projectName: "Định Vị", password: nil),
                BundledPatch(resourceName: "ModSkinGojo", projectName: "Mod Skin Gojo", password: "YaBaor"),
                BundledPatch(resourceName: "Pose05", projectName: "Aim Cuello 95 Free Fire", password: nil),
                BundledPatch(resourceName: "Pose06", projectName: "Aim Pecho 95 Free Fire", password: nil),
                BundledPatch(resourceName: "Pose07", projectName: "Aim Cabeza 95 Free Fire", password: nil),
                BundledPatch(resourceName: "Pose08", projectName: "Aim Drag 95 Free Fire", password: nil)
            ]
        case .capCut:
            return [
                BundledPatch(resourceName: "capcutpro", projectName: "CapCut Pro", password: "Hoangdz")
            ]
        }
    }
}

enum AimShortcutPreferences {
    static let visibilityKey = "aimShortcutsVisible"
    static let scheme = "threeoneosfive"
}

struct AimShortcutCommand {
    let game: FreeFireGame
    let option: String
    let enabled: Bool

    init(game: FreeFireGame, option: String, enabled: Bool) {
        self.game = game
        self.option = option
        self.enabled = enabled
    }

    init?(url: URL) {
        guard url.scheme?.lowercased() == AimShortcutPreferences.scheme,
              url.host?.lowercased() == "aim",
              let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }
        var values: [String: String] = [:]
        for item in components.queryItems ?? [] {
            guard let value = item.value else { continue }
            values[item.name.lowercased()] = value
        }
        guard let gameValue = values["game"]?.lowercased(),
              let optionValue = values["option"],
              !optionValue.isEmpty,
              let actionValue = values["action"]?.lowercased() else {
            return nil
        }

        switch gameValue {
        case "max":
            self.game = .max
        case "regular":
            self.game = .regular
        default:
            return nil
        }

        switch actionValue {
        case "on", "1", "true":
            self.enabled = true
        case "off", "0", "false":
            self.enabled = false
        default:
            return nil
        }
        self.option = optionValue
    }

    var url: URL? {
        var components = URLComponents()
        components.scheme = AimShortcutPreferences.scheme
        components.host = "aim"
        components.queryItems = [
            URLQueryItem(name: "game", value: game == .max ? "max" : "regular"),
            URLQueryItem(name: "option", value: option),
            URLQueryItem(name: "action", value: enabled ? "on" : "off")
        ]
        return components.url
    }
}

enum AimShortcutIdentifier {
    static func normalized(_ name: String) -> String {
        name.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: Locale(identifier: "en_US_POSIX")
        )
        .filter { $0.isLetter || $0.isNumber }
    }

    static func optionID(for item: PatchLibraryItem) -> String {
        normalized(item.project?.name ?? item.packageURL.deletingPathExtension().lastPathComponent)
    }

    static func matches(option: String, item: PatchLibraryItem) -> Bool {
        let target = normalized(option)
        let projectName = item.project?.name ?? ""
        let fileName = item.packageURL.deletingPathExtension().lastPathComponent
        return normalized(projectName) == target || normalized(fileName) == target
    }
}

@MainActor
final class PatchProjectStoreRegistry {
    static let shared = PatchProjectStoreRegistry()
    private var stores: [FreeFireGame: PatchProjectStore] = [:]

    private init() {}

    func store(for game: FreeFireGame) -> PatchProjectStore {
        if let existing = stores[game] {
            return existing
        }
        let created = PatchProjectStore(game: game)
        stores[game] = created
        return created
    }
}

@MainActor
enum AimShortcutService {
    private static var isExecuting = false

    static func execute(_ command: AimShortcutCommand) async {
        guard !isExecuting else { return }
        isExecuting = true
        defer { isExecuting = false }

        let store = PatchProjectStoreRegistry.shared.store(for: command.game)
        guard let item = store.items.first(where: { AimShortcutIdentifier.matches(option: command.option, item: $0) }) else {
            store.alert = PatchStoreAlert(
                titleKey: "common.failed",
                messageKey: "patch.error.invalid_project"
            )
            return
        }
        guard !item.isLocked else {
            store.alert = PatchStoreAlert(
                titleKey: "common.failed",
                messageKey: "patch.tap_to_unlock"
            )
            return
        }

        let group: PatchToggleGroup = command.game == .max ? .aimMax : .aimFreeFire
        let title = item.project?.name ?? command.option
        if await store.setEnabledForShortcut(command.enabled, for: item, group: group) {
            AuraPatchFeedbackCenter.shared.show(title: title, isOn: command.enabled)
        }
    }
}

@MainActor
final class PatchProjectStore: ObservableObject {
    @Published private(set) var items: [PatchLibraryItem] = []
    @Published private(set) var appliedProjectIDs: Set<UUID> = []
    @Published private(set) var isBusy = false
    @Published var passwordRequest: PatchPasswordRequest?
    @Published var alert: PatchStoreAlert?
    @Published var unlockErrorKey: String?

    private struct PendingUnlock {
        let data: Data
        let summary: PatchPackageSummary
        let existingURL: URL?
    }

    private var pendingUnlock: PendingUnlock?
    private var pendingAppliedID: UUID?
    private var pendingRestoredIDs: Set<UUID> = []
    private var pendingCompletion: ((Bool) -> Void)?

    init(game: FreeFireGame = .max) {
        if game == .max {
            PatchProjectLibrary.removeBundledPackage(named: "Free Fire Max")
        } else if game == .regular {
            PatchProjectLibrary.removeBundledPackage(named: "Người Nhện")
            PatchProjectLibrary.removeBundledPackage(named: "Quái Nhân Đen")
        }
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
        reload()
        PatchSoundPlayer.prepare()
    }

    func reload() {
        items = PatchProjectLibrary.load()
        refreshAppliedReceipts()
    }

    /// Cached so toggle switches do not hit the disk on every render.
    func isApplied(_ item: PatchLibraryItem) -> Bool {
        appliedProjectIDs.contains(item.id)
    }

    func refreshAppliedReceipts() {
        appliedProjectIDs = Set(items.compactMap { item in
            DevicePatchService.latestReceipt(projectID: item.id) == nil ? nil : item.id
        })
    }

    func create(project: PatchProject, password: String?) {
        runOperation(successMessageKey: "patch.created_message") {
            let encoded = try PatchPackageCodec.encodeNew(project: project, password: password)
            let summary = try PatchPackageCodec.inspect(encoded.data)
            let workspace = try PatchWorkspaceService.createWorkspace(for: project)
            do {
                if summary.isPasswordProtected {
                    try PatchKeyStore.store(encoded.contentKey, for: summary)
                }
                _ = try PatchProjectLibrary.save(data: encoded.data, projectName: project.name)
            } catch {
                try? FileManager.default.removeItem(at: workspace)
                try? PatchKeyStore.delete(for: summary)
                throw error
            }
        }
    }

    func update(project: PatchProject) {
        guard let item = items.first(where: { $0.id == project.id }),
              let contentKey = item.contentKey else {
            present(.invalidProject)
            return
        }
        runOperation(successMessageKey: "patch.updated_message") {
            let original = try PatchProjectLibrary.readPackage(at: item.packageURL)
            let updated = try PatchPackageCodec.update(
                original,
                project: project,
                contentKey: contentKey
            )
            _ = try PatchProjectLibrary.save(
                data: updated,
                projectName: project.name,
                existingURL: item.packageURL
            )
        }
    }

    func importPackage(at sourceURL: URL) {
        guard !isBusy else { return }
        isBusy = true
        let hasAccess = sourceURL.startAccessingSecurityScopedResource()
        Task.detached(priority: .userInitiated) { [weak self] in
            defer {
                if hasAccess { sourceURL.stopAccessingSecurityScopedResource() }
            }
            do {
                let data = try PatchProjectLibrary.readPackage(at: sourceURL)
                let summary = try PatchPackageCodec.inspect(data)
                let existingURL = await self?.existingPackageURL(for: summary.packageID)
                if let pending = try Self.persistImportedPackage(
                    data: data,
                    summary: summary,
                    existingURL: existingURL
                ) {
                    await self?.requestPassword(pending: pending)
                } else {
                    await self?.finishOperation(successMessageKey: "patch.imported_message")
                }
            } catch let error as PatchPackageError {
                await self?.failOperation(error)
            } catch {
                await self?.failOperation(.unsupportedFormat)
            }
        }
    }

    func importPackage(from source: PatchImportSource) {
        switch source {
        case .file(let url):
            importPackage(at: url)
        case .remote(let url):
            importPackage(fromRemoteURL: url)
        case .invalid:
            present(.invalidImportLink)
        }
    }

    private func importPackage(fromRemoteURL remoteURL: URL) {
        guard !isBusy,
              PatchImportRoute.validatedRemoteURL(remoteURL) != nil else {
            if !isBusy { present(.invalidImportLink) }
            return
        }
        isBusy = true
        Task.detached(priority: .userInitiated) { [weak self] in
            do {
                let configuration = URLSessionConfiguration.ephemeral
                configuration.timeoutIntervalForRequest = 60
                configuration.timeoutIntervalForResource = 600
                let session = URLSession(configuration: configuration)
                defer { session.invalidateAndCancel() }

                let (temporaryURL, response) = try await session.download(from: remoteURL)
                defer { try? FileManager.default.removeItem(at: temporaryURL) }
                guard let response = response as? HTTPURLResponse,
                      (200..<300).contains(response.statusCode),
                      let finalURL = response.url,
                      PatchImportRoute.validatedRemoteURL(finalURL) != nil else {
                    throw PatchPackageError.remoteImportFailed
                }

                let data = try PatchProjectLibrary.readPackage(at: temporaryURL)
                let summary = try PatchPackageCodec.inspect(data)
                let existingURL = await self?.existingPackageURL(for: summary.packageID)
                if let pending = try Self.persistImportedPackage(
                    data: data,
                    summary: summary,
                    existingURL: existingURL
                ) {
                    await self?.requestPassword(pending: pending)
                } else {
                    await self?.finishOperation(successMessageKey: "patch.imported_message")
                }
            } catch let error as PatchPackageError {
                await self?.failOperation(error)
            } catch {
                await self?.failOperation(.remoteImportFailed)
            }
        }
    }

    func requestUnlock(for item: PatchLibraryItem) {
        guard item.isLocked, !isBusy else { return }
        do {
            let data = try PatchProjectLibrary.readPackage(at: item.packageURL)
            pendingUnlock = PendingUnlock(data: data, summary: item.summary, existingURL: item.packageURL)
            passwordRequest = PatchPasswordRequest(summary: item.summary)
        } catch let error as PatchPackageError {
            present(error)
        } catch {
            present(.unsupportedFormat)
        }
    }

    func unlock(password: String) {
        guard let pending = pendingUnlock, !isBusy else { return }
        isBusy = true
        unlockErrorKey = nil
        Task.detached(priority: .userInitiated) { [weak self] in
            do {
                let decoded = try PatchPackageCodec.decode(pending.data, password: password)
                try PatchKeyStore.store(decoded.contentKey, for: pending.summary)
                do {
                    try PatchProjectLibrary.installImportedPackage(
                        data: pending.data,
                        decoded: decoded,
                        summary: pending.summary,
                        existingURL: pending.existingURL
                    )
                } catch {
                    try? PatchKeyStore.delete(for: pending.summary)
                    throw error
                }
                await self?.clearPendingUnlock()
                await self?.finishOperation(successMessageKey: "patch.unlocked_message")
            } catch let error as PatchPackageError {
                await self?.failUnlock(error)
            } catch {
                await self?.failUnlock(.invalidPasswordOrCorruptedPackage)
            }
        }
    }

    func cancelUnlock() {
        clearPendingUnlock()
        isBusy = false
    }

    func clearUnlockError() {
        unlockErrorKey = nil
    }

    func delete(_ item: PatchLibraryItem) {
        do {
            try PatchProjectLibrary.delete(item)
            reload()
        } catch {
            present(.invalidProject)
        }
    }

    func setEnabled(
        _ enabled: Bool,
        for item: PatchLibraryItem,
        group: PatchToggleGroup? = nil,
        completion: ((Bool) -> Void)? = nil
    ) {
        guard !isBusy else {
            completion?(false)
            return
        }

        let resolvedGroup = group ?? Self.group(for: item)

        if enabled {
            guard let baseProject = item.project else {
                present(.invalidProject)
                completion?(false)
                return
            }

            // Only patches that are actually applied can be undone, so the other
            // siblings in the group are not scanned on every toggle.
            let appliedSiblings = resolvedGroup.map { group in
                items.filter { candidate in
                    candidate.id != item.id
                        && Self.group(for: candidate) == group
                        && appliedProjectIDs.contains(candidate.id)
                }
            } ?? []

            pendingAppliedID = item.id
            pendingRestoredIDs = Set(appliedSiblings.map(\.id))
            pendingCompletion = completion

            runOperation(successMessageKey: "patch.applied_message") {
                for candidate in appliedSiblings {
                    if let receipt = DevicePatchService.latestReceipt(projectID: candidate.id) {
                        try DevicePatchService.restore(receipt: receipt)
                    }
                }

                let project = item.summary.schemaVersion >= 2
                    ? try PatchProjectLibrary.synchronizeWorkspace(item: item)
                    : baseProject
                _ = try DevicePatchService.apply(project: project)
            }
        } else if let receipt = DevicePatchService.latestReceipt(projectID: item.id) {
            pendingRestoredIDs = [item.id]
            pendingCompletion = completion
            runOperation(successMessageKey: "patch.restored_message") {
                try DevicePatchService.restore(receipt: receipt)
            }
        } else {
            completion?(true)
        }
    }

    func setEnabledForShortcut(
        _ enabled: Bool,
        for item: PatchLibraryItem,
        group: PatchToggleGroup
    ) async -> Bool {
        await withCheckedContinuation { continuation in
            setEnabled(enabled, for: item, group: group) { success in
                continuation.resume(returning: success)
            }
        }
    }

    private static func group(for item: PatchLibraryItem) -> PatchToggleGroup? {
        let name = item.project?.name ?? item.packageURL.deletingPathExtension().lastPathComponent
        switch name {
        case "Aim Neck", "Aim Chest", "Aim Drag", "Aim Đầu",
             "Aim Cuello 95", "Aim Pecho 95", "Aim Cabeza 95",
             "Aim Drag 95":
            return .aimMax
        case "Aim Neck Free Fire", "Aim Body Free Fire", "Aim Drag Free Fire",
               "Aim Head Free Fire", "Unlock FPS 144",
               "Aim Cuello 95 Free Fire", "Aim Pecho 95 Free Fire",
               "Aim Cabeza 95 Free Fire", "Aim Drag 95 Free Fire":
            return .aimFreeFire
        case "Súng Trắng", "Chạm Đỏ", "Chams + Holo tím", "Chams Không màu",
             "ChamsKhongMau", "Định vị blue", "DinhViBlue":
            return .location
        case "Mod Skin Gojo":
            return .skin
        case "CapCut Pro":
            return .capCut
        default:
            return nil
        }
    }

    func synchronizeWorkspace(projectID: UUID, reportsSuccess: Bool = false) {
        guard let item = items.first(where: { $0.id == projectID }),
              item.summary.schemaVersion >= 2,
              !isBusy else { return }
        isBusy = true
        Task.detached(priority: .userInitiated) { [weak self] in
            do {
                _ = try PatchProjectLibrary.synchronizeWorkspace(item: item)
                await self?.finishWorkspaceSynchronization(reportsSuccess: reportsSuccess)
            } catch let error as PatchPackageError {
                await self?.failOperation(error)
            } catch {
                await self?.failOperation(.invalidProject)
            }
        }
    }

    private func finishWorkspaceSynchronization(reportsSuccess: Bool) {
        reload()
        isBusy = false
        if reportsSuccess {
            alert = PatchStoreAlert(
                titleKey: "common.done",
                messageKey: "patch.workspace_synced_message"
            )
        }
    }

    private func runOperation(
        successMessageKey: String,
        operation: @escaping () throws -> Void
    ) {
        guard !isBusy else { return }
        isBusy = true
        Task.detached(priority: .userInitiated) { [weak self] in
            do {
                try operation()
                await self?.finishOperation(successMessageKey: successMessageKey)
            } catch let error as PatchPackageError {
                await self?.failOperation(error)
            } catch {
                await self?.failOperation(.invalidProject)
            }
        }
    }

    private func requestPassword(pending: PendingUnlock) {
        pendingUnlock = pending
        passwordRequest = PatchPasswordRequest(summary: pending.summary)
        isBusy = false
    }

    private func existingPackageURL(for packageID: UUID) -> URL? {
        items.first(where: { $0.id == packageID })?.packageURL
    }

    private nonisolated static func persistImportedPackage(
        data: Data,
        summary: PatchPackageSummary,
        existingURL: URL?
    ) throws -> PendingUnlock? {
        if let key = try PatchKeyStore.load(for: summary) {
            let decoded = try PatchPackageCodec.decode(data, contentKey: key)
            try PatchProjectLibrary.installImportedPackage(
                data: data,
                decoded: decoded,
                summary: summary,
                existingURL: existingURL
            )
            return nil
        }
        if summary.isPasswordProtected {
            return PendingUnlock(data: data, summary: summary, existingURL: existingURL)
        }
        let decoded = try PatchPackageCodec.decode(data, password: nil)
        try PatchProjectLibrary.installImportedPackage(
            data: data,
            decoded: decoded,
            summary: summary,
            existingURL: existingURL
        )
        return nil
    }

    private func clearPendingUnlock() {
        pendingUnlock = nil
        passwordRequest = nil
        unlockErrorKey = nil
    }

    private func finishOperation(successMessageKey: String) {
        let completion = pendingCompletion
        pendingCompletion = nil
        switch successMessageKey {
        case "patch.applied_message":
            // Update the toggles in place instead of scanning every package and
            // backup on disk, which is what made activation feel slow.
            if let appliedID = pendingAppliedID {
                appliedProjectIDs.insert(appliedID)
            }
            appliedProjectIDs.subtract(pendingRestoredIDs)
            pendingAppliedID = nil
            pendingRestoredIDs = []
            PatchSoundPlayer.playActivation()
        case "patch.restored_message":
            appliedProjectIDs.subtract(pendingRestoredIDs)
            pendingAppliedID = nil
            pendingRestoredIDs = []
            PatchSoundPlayer.playDeactivation()
        default:
            reload()
        }
        isBusy = false
        // Activation is already confirmed by the switch and the sound clip,
        // so no extra tap-to-dismiss dialog is shown for toggles.
        switch successMessageKey {
        case "patch.applied_message", "patch.restored_message":
            alert = nil
        default:
            alert = PatchStoreAlert(titleKey: "common.done", messageKey: successMessageKey)
        }
        completion?(true)
    }

    private func failOperation(_ error: PatchPackageError) {
        let completion = pendingCompletion
        pendingCompletion = nil
        isBusy = false
        pendingAppliedID = nil
        pendingRestoredIDs = []
        present(error)
        completion?(false)
    }

    private func failUnlock(_ error: PatchPackageError) {
        isBusy = false
        // Keep the password sheet open so the user can retry.
        // Presenting an alert while dismissing the sheet swallows the message.
        if case .invalidPasswordOrCorruptedPackage = error {
            unlockErrorKey = "patch.error.wrong_password"
        } else {
            unlockErrorKey = error.localizationKey
        }
    }

    private func present(_ error: PatchPackageError) {
        alert = PatchStoreAlert(
            titleKey: "common.failed",
            messageKey: error.localizationKey,
            messageArgument: error.localizationArgument
        )
    }
}

// MARK: - PatchSoundPlayer

/// Plays the short voice clips that confirm a patch was turned on or off.
///
/// The clips live in `Assets.xcassets` as data sets so they ship with the
/// existing asset catalog, and both players are created once and kept ready,
/// which makes the feedback immediate on every toggle.
@MainActor
enum PatchSoundPlayer {
    private static let activationClip = "ActivarVoz"
    private static let deactivationClip = "DesactivarVoz"

    private static var players: [String: AVAudioPlayer] = [:]
    private static var didConfigureSession = false

    static func prepare() {
        _ = player(named: activationClip)
        _ = player(named: deactivationClip)
    }

    static func playActivation() {
        play(named: activationClip)
    }

    static func playDeactivation() {
        play(named: deactivationClip)
    }

    private static func play(named name: String) {
        guard let player = player(named: name) else { return }
        if player.isPlaying {
            player.stop()
        }
        player.currentTime = 0
        player.play()
    }

    private static func player(named name: String) -> AVAudioPlayer? {
        if let cached = players[name] { return cached }
        guard let asset = NSDataAsset(name: name) else {
            log("audio: bundled clip missing \(name)")
            return nil
        }
        configureSessionIfNeeded()
        guard let player = try? AVAudioPlayer(data: asset.data) else {
            log("audio: bundled clip unreadable \(name)")
            return nil
        }
        player.prepareToPlay()
        players[name] = player
        return player
    }

    private static func configureSessionIfNeeded() {
        guard !didConfigureSession else { return }
        didConfigureSession = true
        let session = AVAudioSession.sharedInstance()
        // Ambient keeps the app from pausing the user's music in the background.
        try? session.setCategory(.ambient, options: [.mixWithOthers])
        try? session.setActive(true)
    }
}

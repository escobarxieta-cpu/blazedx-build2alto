import Foundation
import Combine
import Security

@MainActor
final class LicenseAccessState: ObservableObject {
    @Published private(set) var isAuthenticated = false
    @Published private(set) var isChecking = true
    @Published private(set) var needsLicenseEntry = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var licenseExpiresAt: Date?

    var remainingLicenseDays: Int? {
        guard let licenseExpiresAt else { return nil }
        let secondsRemaining = max(0, licenseExpiresAt.timeIntervalSinceNow)
        return Int((secondsRemaining + 86_399) / 86_400)
    }

    private var didBootstrap = false

    func bootstrap() async {
        guard !didBootstrap else { return }
        didBootstrap = true
        do {
            guard let license = try LicenseKeychain.read() else {
                isChecking = false
                needsLicenseEntry = true
                return
            }
            await authenticate(license: license, rememberLicense: false, cameFromSavedKey: true)
        } catch {
            isChecking = false
            needsLicenseEntry = true
            errorMessage = error.localizedDescription
        }
    }

    func submitLicense(_ input: String) async {
        let license = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !license.isEmpty else {
            errorMessage = "Escribe tu licencia para continuar."
            return
        }
        await authenticate(license: license, rememberLicense: true, cameFromSavedKey: false)
    }

    func retrySavedLicense() async {
        guard !isChecking else { return }
        do {
            guard let license = try LicenseKeychain.read() else {
                isAuthenticated = false
                needsLicenseEntry = true
                return
            }
            await authenticate(license: license, rememberLicense: false, cameFromSavedKey: true)
        } catch {
            isAuthenticated = false
            isChecking = false
            errorMessage = error.localizedDescription
        }
    }

    func reauthenticateOnResume() async {
        guard didBootstrap, !isChecking else { return }
        await retrySavedLicense()
    }

    func useAnotherLicense() {
        do {
            try LicenseKeychain.delete()
            isAuthenticated = false
            licenseExpiresAt = nil
            needsLicenseEntry = true
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func authenticate(license: String, rememberLicense: Bool, cameFromSavedKey: Bool) async {
        isChecking = true
        isAuthenticated = false
        licenseExpiresAt = nil
        errorMessage = nil
        needsLicenseEntry = !cameFromSavedKey
        defer { isChecking = false }

        do {
            if rememberLicense { try LicenseKeychain.save(license) }
            licenseExpiresAt = try await KeyAuthLicenseService.authenticate(license: license)
            isAuthenticated = true
            needsLicenseEntry = false
        } catch {
            isAuthenticated = false
            errorMessage = error.localizedDescription
            needsLicenseEntry = !cameFromSavedKey
        }
    }
}

private enum LicenseKeychain {
    private static let account = "keyauth-license"
    private static let service = "com.blazedx.keyauth.license"

    static func read() throws -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            throw KeychainFailure.read
        }
        return value
    }

    static func save(_ license: String) throws {
        let data = Data(license.utf8)
        let updateStatus = SecItemUpdate(
            baseQuery as CFDictionary,
            [kSecValueData as String: data] as CFDictionary
        )
        if updateStatus == errSecSuccess { return }
        guard updateStatus == errSecItemNotFound else { throw KeychainFailure.write }

        var query = baseQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        guard SecItemAdd(query as CFDictionary, nil) == errSecSuccess else {
            throw KeychainFailure.write
        }
    }

    static func delete() throws {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainFailure.write
        }
    }

    private static var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    private enum KeychainFailure: LocalizedError {
        case read
        case write

        var errorDescription: String? {
            switch self {
            case .read: return "No se pudo leer la licencia guardada de forma segura."
            case .write: return "No se pudo guardar la licencia de forma segura en este iPhone."
            }
        }
    }
}

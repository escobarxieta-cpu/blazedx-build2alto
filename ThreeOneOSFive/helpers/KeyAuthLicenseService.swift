import CryptoKit
import Foundation
import UIKit

struct KeyAuthLicenseService {
    private static let endpoint = URL(string: "https://keyauth.win/api/1.3/")!
    private static let applicationName = "Escobarxieta's Application"
    private static let ownerID = "OTVqN4DP7i"
    private static let keyAuthApplicationVersion = "1.0"
    private static let publicKeyHex = "5586b4bc69c7a4b487e4563a4cd96afd39140f919bd31cea7d1c6a1e8439422b"

    private struct Response: Decodable {
        let success: Bool
        let message: String?
        let sessionid: String?
        let info: LicenseInfo?
    }

    private struct LicenseInfo: Decodable {
        let subscriptions: [Subscription]?
    }

    private struct Subscription: Decodable {
        let expiry: String?

        private enum CodingKeys: String, CodingKey {
            case expiry
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            if let value = try? container.decode(String.self, forKey: .expiry) {
                expiry = value
            } else if let value = try? container.decode(Int64.self, forKey: .expiry) {
                expiry = String(value)
            } else if let value = try? container.decode(Double.self, forKey: .expiry) {
                expiry = String(value)
            } else {
                expiry = nil
            }
        }
    }

    enum Failure: LocalizedError {
        case invalidConfiguration
        case deviceIdentifierUnavailable
        case unsignedResponse
        case invalidSignature
        case expiredResponse
        case rejected(String)
        case unexpectedResponse

        var errorDescription: String? {
            switch self {
            case .invalidConfiguration:
                return "No se pudo preparar la conexión segura con KeyAuth."
            case .deviceIdentifierUnavailable:
                return "No se pudo obtener el identificador de este iPhone para validar el HWID."
            case .unsignedResponse:
                return "KeyAuth devolvió una respuesta sin firma verificable."
            case .invalidSignature:
                return "No se pudo verificar la firma de la respuesta de KeyAuth."
            case .expiredResponse:
                return "La respuesta de KeyAuth expiró. Revisa la fecha y hora del dispositivo e inténtalo otra vez."
            case .rejected(let message):
                return message
            case .unexpectedResponse:
                return "KeyAuth devolvió una respuesta inesperada."
            }
        }
    }

    static func authenticate(license: String) async throws -> Date? {
        guard let hwid = UIDevice.current.identifierForVendor?.uuidString, !hwid.isEmpty else {
            throw Failure.deviceIdentifierUnavailable
        }

        let initResponse: Response = try await request([
            URLQueryItem(name: "type", value: "init"),
            URLQueryItem(name: "name", value: applicationName),
            URLQueryItem(name: "ownerid", value: ownerID),
            URLQueryItem(name: "ver", value: keyAuthApplicationVersion)
        ])

        guard initResponse.success, let sessionID = initResponse.sessionid, !sessionID.isEmpty else {
            throw Failure.rejected(initResponse.message ?? "No se pudo iniciar una sesión de KeyAuth.")
        }

        let licenseResponse: Response = try await request([
            URLQueryItem(name: "type", value: "license"),
            URLQueryItem(name: "key", value: license),
            URLQueryItem(name: "sessionid", value: sessionID),
            URLQueryItem(name: "name", value: applicationName),
            URLQueryItem(name: "ownerid", value: ownerID),
            URLQueryItem(name: "hwid", value: hwid)
        ])

        guard licenseResponse.success else {
            throw Failure.rejected(licenseResponse.message ?? "KeyAuth no aceptó esta licencia.")
        }

        let expirationDates = (licenseResponse.info?.subscriptions ?? []).compactMap { subscription -> Date? in
            guard let rawExpiry = subscription.expiry,
                  let seconds = Double(rawExpiry), seconds > 0 else { return nil }
            let timestamp = seconds > 10_000_000_000 ? seconds / 1_000 : seconds
            return Date(timeIntervalSince1970: timestamp)
        }
        return expirationDates.max()
    }

    private static func request<T: Decodable>(_ queryItems: [URLQueryItem]) async throws -> T {
        guard var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false) else {
            throw Failure.invalidConfiguration
        }
        components.queryItems = queryItems
        guard let body = components.percentEncodedQuery?.data(using: .utf8) else {
            throw Failure.invalidConfiguration
        }

        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.httpBody = body
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) || [400, 401, 403].contains(httpResponse.statusCode) else {
            throw Failure.unexpectedResponse
        }

        try verifySignature(of: data, response: httpResponse)
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw Failure.unexpectedResponse
        }
    }

    private static func verifySignature(of body: Data, response: HTTPURLResponse) throws {
        guard let signatureHeader = response.value(forHTTPHeaderField: "X-Signature-Ed25519"),
              let timestampHeader = response.value(forHTTPHeaderField: "X-Signature-Timestamp") else {
            throw Failure.unsignedResponse
        }

        let timestamp = timestampHeader.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        guard let rawTimestamp = Int64(timestamp), timestamp.count >= 10, timestamp.count <= 13 else {
            throw Failure.unsignedResponse
        }
        let timestampSeconds = timestamp.count == 13 ? rawTimestamp / 1_000 : rawTimestamp
        let now = Int64(Date().timeIntervalSince1970)
        guard abs(now - timestampSeconds) <= 120 else { throw Failure.expiredResponse }

        guard let signature = decodeSignature(signatureHeader),
              let publicKey = Data(hexString: publicKeyHex),
              let verifier = try? Curve25519.Signing.PublicKey(rawRepresentation: publicKey) else {
            throw Failure.invalidSignature
        }

        var signedMessage = Data(timestamp.utf8)
        signedMessage.append(body)
        guard verifier.isValidSignature(signature, for: signedMessage) else {
            throw Failure.invalidSignature
        }
    }

    private static func decodeSignature(_ header: String) -> Data? {
        var value = header.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'"))
        if value.hasPrefix("0x") || value.hasPrefix("0X") { value.removeFirst(2) }
        if let hex = Data(hexString: value), hex.count == 64 { return hex }

        value = value.replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let remainder = value.count % 4
        if remainder != 0 { value += String(repeating: "=", count: 4 - remainder) }
        guard let data = Data(base64Encoded: value), data.count == 64 else { return nil }
        return data
    }
}

private extension Data {
    init?(hexString: String) {
        guard hexString.count.isMultiple(of: 2) else { return nil }
        var bytes = [UInt8]()
        bytes.reserveCapacity(hexString.count / 2)
        var index = hexString.startIndex
        while index < hexString.endIndex {
            let next = hexString.index(index, offsetBy: 2)
            guard let byte = UInt8(hexString[index..<next], radix: 16) else { return nil }
            bytes.append(byte)
            index = next
        }
        self.init(bytes)
    }
}

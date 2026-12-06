import SwiftUI
import UIKit

struct LicenseGateView: View {
    @ObservedObject var access: LicenseAccessState
    @Environment(\.appLanguage) private var language
    @State private var licenseInput = ""

    var body: some View {
        ZStack {
            BlazedInterfaceBackground()
            VStack(spacing: 24) {
                Spacer(minLength: 12)
                VStack(spacing: 20) {
                    logo
                    if access.isChecking {
                        checkingContent
                    } else if access.needsLicenseEntry {
                        licenseEntryContent
                    } else {
                        retryContent
                    }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 26)
                .frame(maxWidth: 410)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.black.opacity(0.48))
                        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(AppTheme.glow.opacity(0.08)))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(AppTheme.glow.opacity(0.48), lineWidth: 1)
                )
                .shadow(color: AppTheme.glow.opacity(0.18), radius: 24)
                Spacer(minLength: 12)
            }
            .padding(.horizontal, 22)
        }
        .tint(AppTheme.accent)
    }

    private var logo: some View {
        BlazedBrandArtwork(size: 116)
            .shadow(color: AppTheme.glow.opacity(0.3), radius: 16)
            .accessibilityLabel(access.isChecking ? language.text("license.authenticating") : "BLAZED X")
    }

    private var checkingContent: some View {
        VStack(spacing: 10) {
            Text(language.text("license.authenticating"))
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
            Text(language.text("license.checking_detail"))
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.68))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private var licenseEntryContent: some View {
        VStack(spacing: 16) {
            Text(language.text("license.title"))
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
            Text(language.text("license.subtitle"))
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)

            HStack(spacing: 8) {
                SecureField(language.text("license.placeholder"), text: $licenseInput)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .textContentType(.password)
                    .foregroundStyle(.white)
                    .submitLabel(.go)
                    .onSubmit(submitLicense)

                Button(action: pasteLicense) {
                    Text(language.text("license.paste"))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.glow)
                        .fixedSize()
                }
                .buttonStyle(.plain)
                .accessibilityHint(language.text("license.paste"))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Color.black.opacity(0.38), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.glow.opacity(0.5), lineWidth: 1))

            if let message = access.errorMessage {
                errorLabel(message)
            }

            Button(action: submitLicense) {
                HStack(spacing: 8) {
                    Image(systemName: "key.fill")
                    Text(language.text("license.continue"))
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(BlazeButtonStyle())
            .disabled(licenseInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var retryContent: some View {
        VStack(spacing: 14) {
            Text(language.text("license.verify_failed"))
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
            if let message = access.errorMessage { errorLabel(message) }
            Button {
                Task { await access.retrySavedLicense() }
            } label: {
                Label(language.text("license.retry"), systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(BlazeButtonStyle())
            Button(language.text("license.change"), action: access.useAnotherLicense)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(AppTheme.glow)
                .buttonStyle(.plain)
        }
    }

    private func errorLabel(_ message: String) -> some View {
        Text(message)
            .font(.footnote)
            .foregroundStyle(Color.orange.opacity(0.95))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isStaticText)
    }

    private func pasteLicense() {
        guard let clipboard = UIPasteboard.general.string else { return }
        let pasted = clipboard.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !pasted.isEmpty else { return }
        licenseInput = pasted
    }

    private func submitLicense() {
        Task { await access.submitLicense(licenseInput) }
    }
}

import SwiftUI
import UIKit

struct LicenseGateView: View {
    @ObservedObject var access: LicenseAccessState
    @Environment(\.appLanguage) private var language
    @State private var licenseInput = ""
    @State private var logoRotation = 0.0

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
        .onAppear(perform: syncLogoAnimation)
        .onChange(of: access.isChecking) { _ in syncLogoAnimation() }
    }

    private var logo: some View {
        ZStack {
            Circle()
                .stroke(AppTheme.glow.opacity(0.25), lineWidth: 2)
                .frame(width: 148, height: 148)
            Circle()
                .trim(from: 0.08, to: 0.83)
                .stroke(
                    AngularGradient(colors: [AppTheme.glow.opacity(0.1), AppTheme.glow, .white], center: .center),
                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                )
                .frame(width: 148, height: 148)
                .rotationEffect(.degrees(logoRotation))
                .opacity(access.isChecking ? 1 : 0.28)
            BlazedBrandArtwork(size: 116)
                .shadow(color: AppTheme.glow.opacity(0.3), radius: 16)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(access.isChecking ? language.text("license.validating_key") : "BLAZED X")
    }

    private var checkingContent: some View {
        VStack(spacing: 10) {
            Text(language.text("license.validating_key"))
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
                    Image(systemName: "book.fill")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AppTheme.glow)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(language.text("license.paste"))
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

    private func syncLogoAnimation() {
        if access.isChecking {
            logoRotation = 0
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                logoRotation = 360
            }
        } else {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { logoRotation = 0 }
        }
    }
}

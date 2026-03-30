import SwiftUI

struct GlowBox<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(scheme == .dark ? 0.22 : 0.18),
                                .white.opacity(scheme == .dark ? 0.10 : 0.08),
                                .white.opacity(scheme == .dark ? 0.18 : 0.14)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
            )
            .shadow(color: .white.opacity(scheme == .dark ? 0.10 : 0.10), radius: 18, x: 0, y: 10)
            .shadow(color: .white.opacity(scheme == .dark ? 0.06 : 0.06), radius: 30, x: 0, y: 18)
            .contentShape(RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous))
        }
}

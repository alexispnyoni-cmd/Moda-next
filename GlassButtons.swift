import SwiftUI

struct GlassButton: View {
    @Environment(\.colorScheme) private var scheme

    let title: String
    var systemImage: String? = nil
    var isDestructive: Bool = false
    var isCompact: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 15, weight: .semibold))
                }

                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, isCompact ? 12 : 16)
            .padding(.vertical, isCompact ? 10 : 12)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: Theme.smallRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.smallRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(borderOpacity), lineWidth: 1)
            )
            .foregroundStyle(isDestructive ? Color.red : Color.primary)
        }
        .buttonStyle(.plain)
    }

    private var borderOpacity: Double {
        scheme == .dark ? 0.14 : 0.18
    }
}

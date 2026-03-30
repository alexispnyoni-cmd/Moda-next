//
//  ConveyorRow.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//

import SwiftUI
import UIKit

struct ConveyorRow: View {

    let title: String
    let items: [Garment]
    let selectedID: UUID?
    let scrollToID: UUID?
    let onSelect: (Garment) -> Void

    private let cardWidth: CGFloat = 220
    private let cardHeight: CGFloat = 240

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
            }

            GeometryReader { geo in
                let containerMidX = geo.frame(in: .named("conveyor")).midX

                ScrollViewReader { reader in
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 16) {
                            ForEach(items) { g in
                                ConveyorCard(
                                    garment: g,
                                    isSelected: g.id == selectedID,
                                    width: cardWidth,
                                    height: cardHeight
                                )
                                .id(g.id)
                                .onTapGesture {
                                    onSelect(g)
                                    withAnimation(.snappy) {
                                        reader.scrollTo(g.id, anchor: .center)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                    }
                    .coordinateSpace(name: "conveyor")
                    .scrollTargetBehavior(.viewAligned)
                    .modifier(ConveyorFocusEffect(containerMidX: containerMidX))

                    // ✅ Preview tap drives this
                    .onChange(of: scrollToID) { _, newID in
                        guard let id = newID else { return }
                        Task { @MainActor in
                            withAnimation(.snappy) {
                                reader.scrollTo(id, anchor: .center)
                            }
                        }
                    }

                    // ✅ Keep centred when selection changes (shuffle, etc.)
                    .onChange(of: selectedID) { _, newID in
                        guard let id = newID else { return }
                        Task { @MainActor in
                            withAnimation(.snappy) {
                                reader.scrollTo(id, anchor: .center)
                            }
                        }
                    }

                    .onAppear {
                        if let id = selectedID {
                            reader.scrollTo(id, anchor: .center)
                        }
                    }
                }
            }
            .frame(height: cardHeight + 20)
        }
    }
}

// MARK: - Focus Effect

private struct ConveyorFocusEffect: ViewModifier {
    let containerMidX: CGFloat

    func body(content: Content) -> some View {
        content.environment(\.conveyorMidX, containerMidX)
    }
}

private struct ConveyorMidXKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

private extension EnvironmentValues {
    var conveyorMidX: CGFloat {
        get { self[ConveyorMidXKey.self] }
        set { self[ConveyorMidXKey.self] = newValue }
    }
}

// MARK: - Card

private struct ConveyorCard: View {
    let garment: Garment
    let isSelected: Bool
    let width: CGFloat
    let height: CGFloat

    @Environment(\.conveyorMidX) private var conveyorMidX: CGFloat
    @State private var pulse = false
    private let haptic = UISelectionFeedbackGenerator()

    private var uiImage: UIImage? {
        guard let f = garment.imageFilename else { return nil }
        return ImageStore.load(f)
    }

    var body: some View {
        GeometryReader { proxy in
            let cardMidX = proxy.frame(in: .named("conveyor")).midX
            let dist = abs(cardMidX - conveyorMidX)

            let t = min(dist / 320, 1)
            let scale = 1.05 - (0.18 * t)
            let opacity = 1.0 - (0.35 * t)
            let blur = 0.6 * t

            ZStack {

                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)

                if let uiImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .padding(18)
                        .opacity(opacity)
                        .blur(radius: blur)
                } else {
                    Image(systemName: "photo")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .opacity(opacity)
                }

                if isSelected {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .padding(10)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                                .overlay(
                                    Circle().strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                                )
                        }
                        Spacer()
                    }
                    .padding(10)
                }

                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(
                        Color.white.opacity(isSelected ? 0.30 : 0.12),
                        lineWidth: isSelected ? 1.6 : 1
                    )
                    .shadow(
                        color: isSelected ? Color.white.opacity(pulse ? 0.26 : 0.14) : .clear,
                        radius: isSelected ? (pulse ? 18 : 10) : 0
                    )
                    .shadow(
                        color: isSelected ? Color.white.opacity(0.08) : .clear,
                        radius: isSelected ? 30 : 0
                    )
            }
            .frame(width: width, height: height)
            .scaleEffect(scale)
            .shadow(color: .black.opacity(isSelected ? 0.18 : 0.10), radius: 18, y: 10)
            .onAppear { haptic.prepare() }
            .onChange(of: isSelected) { _, newValue in
                guard newValue else { return }
                haptic.selectionChanged()
                haptic.prepare()

                withAnimation(.snappy(duration: 0.20)) { pulse = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
                    withAnimation(.snappy(duration: 0.35)) { pulse = false }
                }
            }
        }
        .frame(width: width, height: height)
    }
}

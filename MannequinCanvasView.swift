//
//  MannequinCanvasView.swift
//  Moda
//
//  Created by Alexis on 2026/03/07.
//

import SwiftUI
import UIKit

// MARK: - Shared slot identifier (bridges canvas ↔ moodboard)

enum CanvasSlotID: Hashable {
    case top, bottom, dress, shoes, outerwear, accessory
}

// MARK: - Placement types

struct StickerAdjustment: Equatable {
    var offset: CGSize = .zero
    var scale: CGFloat = 1.0

    static let scaleRange: ClosedRange<CGFloat> = 0.6...1.8

    static func clampedScale(_ value: CGFloat) -> CGFloat {
        min(max(value, scaleRange.lowerBound), scaleRange.upperBound)
    }
}

struct TryOnPlacementOverrides: Equatable {
    var top = StickerAdjustment()
    var bottom = StickerAdjustment()
    var dress = StickerAdjustment()
    var shoes = StickerAdjustment()
    var outerwear = StickerAdjustment()
    var accessory = StickerAdjustment()

    static let zero = TryOnPlacementOverrides()
}

// MARK: - Canvas view

struct MannequinCanvasView: View {

    let profile: BodyProfile
    let look: GeneratedLook
    let garments: [Garment]

    @Binding var overrides: TryOnPlacementOverrides
    var dragModeEnabled: Bool
    var showMannequin: Bool
    @Binding var selectedSlot: CanvasSlotID?

    var body: some View {
        GeometryReader { geo in
            let metrics = MannequinMetrics(
                profile: profile,
                canvas: geo.size
            )

            ZStack {
                // Background — tap to deselect
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                            .allowsHitTesting(false)
                    )
                    .onTapGesture {
                        if dragModeEnabled { selectedSlot = nil }
                    }

                if showMannequin {
                    MannequinFigure(metrics: metrics)
                        .allowsHitTesting(false)
                }

                garmentLayer(slot: .bottom, id: look.bottomID, center: metrics.bottomCenter, width: metrics.bottomWidth, adjustment: $overrides.bottom)
                garmentLayer(slot: .dress, id: look.dressID, center: metrics.dressCenter, width: metrics.dressWidth, adjustment: $overrides.dress)
                garmentLayer(slot: .top, id: look.topID, center: metrics.topCenter, width: metrics.topWidth, adjustment: $overrides.top)
                garmentLayer(slot: .outerwear, id: look.outerwearID, center: metrics.outerwearCenter, width: metrics.outerwearWidth, adjustment: $overrides.outerwear)
                shoesLayer(metrics: metrics)
                accessoryLayer(metrics: metrics)
            }
            .contentShape(Rectangle())
        }
        .frame(height: 600)
    }

    // MARK: - Layers

    @ViewBuilder
    private func garmentLayer(
        slot: CanvasSlotID,
        id: UUID?,
        center: CGPoint,
        width: CGFloat,
        adjustment: Binding<StickerAdjustment>
    ) -> some View {
        if let id,
           let garment = garments.first(where: { $0.id == id }),
           let filename = garment.imageFilename,
           let image = ImageStore.load(filename) {
            CanvasSticker(
                slotID: slot,
                baseCenter: center,
                adjustment: adjustment,
                selectedSlot: $selectedSlot,
                dragModeEnabled: dragModeEnabled
            ) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: max(40, width * adjustment.wrappedValue.scale))
            }
        }
    }

    @ViewBuilder
    private func shoesLayer(metrics: MannequinMetrics) -> some View {
        if let id = look.shoesID,
           let garment = garments.first(where: { $0.id == id }),
           let filename = garment.imageFilename,
           let image = ImageStore.load(filename) {
            let displayWidth = max(28, metrics.shoeWidth * overrides.shoes.scale)
            let spacing = max(10, 18 * overrides.shoes.scale)

            CanvasSticker(
                slotID: .shoes,
                baseCenter: metrics.shoeCenter,
                adjustment: $overrides.shoes,
                selectedSlot: $selectedSlot,
                dragModeEnabled: dragModeEnabled
            ) {
                HStack(spacing: spacing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: displayWidth)

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: displayWidth)
                        .scaleEffect(x: -1, y: 1)
                }
            }
        }
    }

    @ViewBuilder
    private func accessoryLayer(metrics: MannequinMetrics) -> some View {
        if let id = look.accessoryID,
           let garment = garments.first(where: { $0.id == id }),
           let filename = garment.imageFilename,
           let image = ImageStore.load(filename) {
            let anchor = AccessoryAnchorResolver.anchor(for: garment, metrics: metrics)

            CanvasSticker(
                slotID: .accessory,
                baseCenter: anchor.center,
                adjustment: $overrides.accessory,
                selectedSlot: $selectedSlot,
                dragModeEnabled: dragModeEnabled
            ) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: max(40, anchor.width * overrides.accessory.scale))
            }
        }
    }
}

// MARK: - Canvas sticker (selection, drag-to-move, handle-to-resize)

private struct CanvasSticker<Content: View>: View {

    let slotID: CanvasSlotID
    let baseCenter: CGPoint
    @Binding var adjustment: StickerAdjustment
    @Binding var selectedSlot: CanvasSlotID?
    let dragModeEnabled: Bool
    @ViewBuilder let content: Content

    @State private var startingOffset: CGSize?
    @State private var isDragging = false

    private var isSelected: Bool { selectedSlot == slotID }

    var body: some View {
        content
            .overlay { if isSelected { selectionChrome } }
            .shadow(color: .white.opacity(0.10), radius: 8, x: 0, y: 0)
            .shadow(color: .black.opacity(isDragging ? 0.25 : 0.18), radius: 16, x: 0, y: 10)
            .position(
                x: baseCenter.x + adjustment.offset.width,
                y: baseCenter.y + adjustment.offset.height
            )
            .contentShape(Rectangle())
            .gesture(isSelected ? moveGesture : nil)
            .simultaneousGesture(isSelected ? pinchGesture : nil)
            .onTapGesture {
                guard dragModeEnabled else { return }
                selectedSlot = slotID
            }
            .animation(.easeOut(duration: 0.12), value: adjustment)
            .animation(.easeOut(duration: 0.15), value: isSelected)
            .zIndex(isSelected ? 3 : (dragModeEnabled ? 2 : 1))
    }

    // MARK: Selection chrome

    @ViewBuilder
    private var selectionChrome: some View {
        GeometryReader { geo in
            // Selection border (non-interactive)
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(
                    Color.white.opacity(isDragging ? 0.55 : 0.35),
                    lineWidth: isDragging ? 2 : 1.5
                )
                .allowsHitTesting(false)

            // Single bottom-trailing resize handle
            ResizeHandle(adjustment: $adjustment)
                .position(x: geo.size.width, y: geo.size.height)
        }
    }

    // MARK: Move gesture (body drag)

    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                if startingOffset == nil {
                    startingOffset = adjustment.offset
                    isDragging = true
                }
                let base = startingOffset ?? .zero
                adjustment.offset = CGSize(
                    width: base.width + value.translation.width,
                    height: base.height + value.translation.height
                )
            }
            .onEnded { _ in
                startingOffset = nil
                isDragging = false
            }
    }

    // MARK: Pinch fallback

    @State private var startingScale: CGFloat?

    private var pinchGesture: some Gesture {
        MagnificationGesture()
            .onChanged { value in
                if startingScale == nil { startingScale = adjustment.scale }
                let base = startingScale ?? 1.0
                adjustment.scale = StickerAdjustment.clampedScale(base * value)
            }
            .onEnded { _ in startingScale = nil }
    }
}

// MARK: - Resize handle (bottom-right, Canva-style)

private struct ResizeHandle: View {

    @Binding var adjustment: StickerAdjustment
    @State private var startingScale: CGFloat?

    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: 10, height: 10)
            .shadow(color: .black.opacity(0.30), radius: 2, x: 0, y: 1)
            .frame(width: 34, height: 34)
            .contentShape(Circle())
            .gesture(resizeGesture)
    }

    private var resizeGesture: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                if startingScale == nil { startingScale = adjustment.scale }
                let base = startingScale ?? 1.0
                // Diagonal projection: dragging ↘ = scale up, ↖ = scale down
                let delta = (value.translation.width + value.translation.height) / 300
                adjustment.scale = StickerAdjustment.clampedScale(base + base * delta)
            }
            .onEnded { _ in startingScale = nil }
    }
}

// MARK: - Mannequin figure

private struct MannequinFigure: View {

    @Environment(\.colorScheme) private var scheme
    let metrics: MannequinMetrics

    private var tone: Color {
        scheme == .dark ? .white.opacity(0.18) : .black.opacity(0.10)
    }

    private var strongerTone: Color {
        scheme == .dark ? .white.opacity(0.24) : .black.opacity(0.15)
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(strongerTone)
                .frame(width: metrics.headSize)
                .position(metrics.headCenter)

            Capsule()
                .fill(strongerTone)
                .frame(width: metrics.neckWidth, height: metrics.neckHeight)
                .position(metrics.neckCenter)

            RoundedRectangle(cornerRadius: metrics.torsoCornerRadius, style: .continuous)
                .fill(strongerTone)
                .frame(width: metrics.torsoWidth, height: metrics.torsoHeight)
                .position(metrics.torsoCenter)

            Capsule()
                .fill(tone)
                .frame(width: metrics.pelvisWidth, height: metrics.pelvisHeight)
                .position(metrics.pelvisCenter)

            Capsule()
                .fill(tone)
                .frame(width: metrics.armWidth, height: metrics.armHeight)
                .rotationEffect(.degrees(metrics.leftArmRotation))
                .position(metrics.leftArmCenter)

            Capsule()
                .fill(tone)
                .frame(width: metrics.armWidth, height: metrics.armHeight)
                .rotationEffect(.degrees(metrics.rightArmRotation))
                .position(metrics.rightArmCenter)

            Capsule()
                .fill(tone)
                .frame(width: metrics.legWidth, height: metrics.legHeight)
                .position(metrics.leftLegCenter)

            Capsule()
                .fill(tone)
                .frame(width: metrics.legWidth, height: metrics.legHeight)
                .position(metrics.rightLegCenter)

            Capsule()
                .fill(tone)
                .frame(width: metrics.footWidth, height: metrics.footHeight)
                .rotationEffect(.degrees(-8))
                .position(metrics.leftFootCenter)

            Capsule()
                .fill(tone)
                .frame(width: metrics.footWidth, height: metrics.footHeight)
                .rotationEffect(.degrees(8))
                .position(metrics.rightFootCenter)
        }
    }
}

// MARK: - Accessory anchor logic

private struct AccessoryAnchor {
    let center: CGPoint
    let width: CGFloat
}

private enum AccessoryAnchorResolver {
    static func anchor(for garment: Garment, metrics: MannequinMetrics) -> AccessoryAnchor {
        let name = garment.name.lowercased()

        if name.contains("glasses") || name.contains("sunglasses") || name.contains("spec") {
            return AccessoryAnchor(center: metrics.faceAccessoryCenter, width: metrics.faceAccessoryWidth)
        }
        if name.contains("necklace") || name.contains("chain") || name.contains("scarf") {
            return AccessoryAnchor(center: metrics.neckAccessoryCenter, width: metrics.neckAccessoryWidth)
        }
        if name.contains("belt") {
            return AccessoryAnchor(center: metrics.waistAccessoryCenter, width: metrics.waistAccessoryWidth)
        }
        if name.contains("bag") || name.contains("handbag") || name.contains("tote") || name.contains("purse") {
            return AccessoryAnchor(center: metrics.bagAccessoryCenter, width: metrics.bagAccessoryWidth)
        }

        return AccessoryAnchor(center: metrics.defaultAccessoryCenter, width: metrics.defaultAccessoryWidth)
    }
}

// MARK: - Metrics

private struct MannequinMetrics {

    let profile: BodyProfile
    let canvas: CGSize

    private var centerX: CGFloat { canvas.width / 2 }
    private var baseHeightScale: CGFloat { CGFloat(profile.heightScale) }
    private var buildScale: CGFloat { CGFloat(profile.buildScale) }
    private var shoulderBias: CGFloat { CGFloat(profile.shoulderBias) }
    private var hipBias: CGFloat { CGFloat(profile.hipBias) }

    var headSize: CGFloat { 52 * (profile.gender == .masculine ? 1.02 : 1.0) }
    var neckWidth: CGFloat { 18 + (profile.gender == .masculine ? 2 : 0) }
    var neckHeight: CGFloat { 20 }
    var torsoHeight: CGFloat { 150 * baseHeightScale }
    var torsoWidth: CGFloat { 116 + shoulderBias * 36 + buildScale * 8 }
    var torsoCornerRadius: CGFloat { 34 }

    var pelvisWidth: CGFloat { 68 + hipBias * 28 + (profile.build == .curvy ? 8 : 0) }
    var pelvisHeight: CGFloat { 42 }

    var armWidth: CGFloat { profile.gender == .masculine ? 24 : 22 }
    var armHeight: CGFloat { 108 * baseHeightScale }

    var legWidth: CGFloat {
        switch profile.build {
        case .slim: return 24
        case .athletic: return 28
        case .curvy: return 30
        case .stocky: return 34
        }
    }

    var legHeight: CGFloat { 140 * baseHeightScale }
    var footWidth: CGFloat { profile.gender == .masculine ? 42 : 36 }
    var footHeight: CGFloat { 14 }

    var headCenter: CGPoint { CGPoint(x: centerX, y: 88) }
    var neckCenter: CGPoint { CGPoint(x: centerX, y: 124) }
    var torsoCenter: CGPoint { CGPoint(x: centerX, y: 210) }
    var pelvisCenter: CGPoint { CGPoint(x: centerX, y: 286) }

    var leftArmCenter: CGPoint { CGPoint(x: centerX - torsoWidth / 2 - 18, y: 218) }
    var rightArmCenter: CGPoint { CGPoint(x: centerX + torsoWidth / 2 + 18, y: 218) }
    var leftArmRotation: CGFloat { -12 }
    var rightArmRotation: CGFloat { 12 }

    var leftLegCenter: CGPoint { CGPoint(x: centerX - 18, y: 410) }
    var rightLegCenter: CGPoint { CGPoint(x: centerX + 18, y: 410) }

    var leftFootCenter: CGPoint { CGPoint(x: centerX - 24, y: 498) }
    var rightFootCenter: CGPoint { CGPoint(x: centerX + 24, y: 498) }

    var topCenter: CGPoint { CGPoint(x: centerX, y: 198) }
    var topWidth: CGFloat { torsoWidth + 34 }

    var outerwearCenter: CGPoint { CGPoint(x: centerX, y: 202) }
    var outerwearWidth: CGFloat { torsoWidth + 54 }

    var dressCenter: CGPoint { CGPoint(x: centerX, y: 238) }
    var dressWidth: CGFloat { max(torsoWidth + 44, pelvisWidth + 40) }

    var bottomCenter: CGPoint { CGPoint(x: centerX, y: 326) }
    var bottomWidth: CGFloat { max(118, pelvisWidth + 34) }

    var shoeCenter: CGPoint { CGPoint(x: centerX, y: 515) }
    var shoeWidth: CGFloat { profile.gender == .masculine ? 64 : 56 }

    var faceAccessoryCenter: CGPoint { CGPoint(x: centerX, y: 88) }
    var faceAccessoryWidth: CGFloat { 58 }

    var neckAccessoryCenter: CGPoint { CGPoint(x: centerX, y: 150) }
    var neckAccessoryWidth: CGFloat { 84 }

    var waistAccessoryCenter: CGPoint { CGPoint(x: centerX, y: 292) }
    var waistAccessoryWidth: CGFloat { 94 }

    var bagAccessoryCenter: CGPoint { CGPoint(x: centerX + torsoWidth / 2 + 34, y: 250) }
    var bagAccessoryWidth: CGFloat { 88 }

    var defaultAccessoryCenter: CGPoint { CGPoint(x: centerX + 96, y: 172) }
    var defaultAccessoryWidth: CGFloat { 70 }
}

//
//  OutfitPreviewBoard.swift
//  Moda
//
//  Created by Alexis on 2026/02/25.
//


import SwiftUI

struct OutfitPreviewBoard: View {

    let look: GeneratedLook
    let garmentDict: [UUID: Garment]

    // taps
    let onTapTop: () -> Void
    let onTapBottom: () -> Void
    let onTapDress: () -> Void
    let onTapShoes: () -> Void
    let onTapLayer: () -> Void
    let onTapAccessory: () -> Void

    // clear
    let onClearTop: () -> Void
    let onClearBottom: () -> Void
    let onClearDress: () -> Void
    let onClearShoes: () -> Void
    let onClearLayer: () -> Void
    let onClearAccessory: () -> Void

    // locks
    let isTopLocked: Bool
    let isBottomLocked: Bool
    let isDressLocked: Bool
    let isShoesLocked: Bool
    let isLayerLocked: Bool
    let isAccessoryLocked: Bool

    let onToggleTopLock: () -> Void
    let onToggleBottomLock: () -> Void
    let onToggleDressLock: () -> Void
    let onToggleShoesLock: () -> Void
    let onToggleLayerLock: () -> Void
    let onToggleAccessoryLock: () -> Void

    private func garment(_ id: UUID?) -> Garment? {
        guard let id else { return nil }
        return garmentDict[id]
    }

    var body: some View {
        VStack(spacing: 12) {
            if look.isDressLook {
                PreviewSlot(
                    title: "Dress",
                    garment: garment(look.dressID),
                    height: 220,
                    isLocked: isDressLocked,
                    onTap: onTapDress,
                    onClear: onClearDress,
                    onToggleLock: onToggleDressLock
                )

                HStack(spacing: 12) {
                    PreviewSlot(
                        title: "Shoes",
                        garment: garment(look.shoesID),
                        height: 150,
                        isLocked: isShoesLocked,
                        onTap: onTapShoes,
                        onClear: onClearShoes,
                        onToggleLock: onToggleShoesLock
                    )

                    PreviewSlot(
                        title: "Layer",
                        garment: garment(look.outerwearID),
                        height: 150,
                        isLocked: isLayerLocked,
                        onTap: onTapLayer,
                        onClear: onClearLayer,
                        onToggleLock: onToggleLayerLock
                    )
                }

                PreviewSlot(
                    title: "Accessory",
                    garment: garment(look.accessoryID),
                    height: 140,
                    isLocked: isAccessoryLocked,
                    onTap: onTapAccessory,
                    onClear: onClearAccessory,
                    onToggleLock: onToggleAccessoryLock
                )

            } else {
                HStack(spacing: 12) {
                    PreviewSlot(
                        title: "Top",
                        garment: garment(look.topID),
                        height: 220,
                        isLocked: isTopLocked,
                        onTap: onTapTop,
                        onClear: onClearTop,
                        onToggleLock: onToggleTopLock
                    )

                    PreviewSlot(
                        title: "Bottom",
                        garment: garment(look.bottomID),
                        height: 220,
                        isLocked: isBottomLocked,
                        onTap: onTapBottom,
                        onClear: onClearBottom,
                        onToggleLock: onToggleBottomLock
                    )
                }

                HStack(spacing: 12) {
                    PreviewSlot(
                        title: "Shoes",
                        garment: garment(look.shoesID),
                        height: 150,
                        isLocked: isShoesLocked,
                        onTap: onTapShoes,
                        onClear: onClearShoes,
                        onToggleLock: onToggleShoesLock
                    )

                    PreviewSlot(
                        title: "Layer",
                        garment: garment(look.outerwearID),
                        height: 150,
                        isLocked: isLayerLocked,
                        onTap: onTapLayer,
                        onClear: onClearLayer,
                        onToggleLock: onToggleLayerLock
                    )
                }

                PreviewSlot(
                    title: "Accessory",
                    garment: garment(look.accessoryID),
                    height: 140,
                    isLocked: isAccessoryLocked,
                    onTap: onTapAccessory,
                    onClear: onClearAccessory,
                    onToggleLock: onToggleAccessoryLock
                )
            }
        }
    }
}

struct PreviewSlot: View {

    let title: String
    let garment: Garment?
    let height: CGFloat

    let isLocked: Bool
    let onTap: () -> Void
    let onClear: () -> Void
    let onToggleLock: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            HStack {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)

                Spacer()

                Button(action: onToggleLock) {
                    Image(systemName: isLocked ? "lock.fill" : "lock.open")
                        .font(.system(size: 12, weight: .semibold))
                        .padding(8)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                }
                .buttonStyle(.plain)

                Button(action: onClear) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .padding(8)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .disabled(garment == nil)
                .opacity(garment == nil ? 0.35 : 1.0)
            }

            Button(action: onTap) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                        )

                    if let garment {
                        GarmentImageView(garment: garment)
                            .padding(14)
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Text("Tap to choose")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: height)
            }
            .buttonStyle(.plain)
        }
    }
}
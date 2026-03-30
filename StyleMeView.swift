//
//  StyleMeView.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//

import SwiftUI
import UIKit

struct StyleMeView: View {

    @EnvironmentObject private var store: AppStore

    let startWithGarmentID: UUID?

    @State private var look = GeneratedLook()
    @State private var locks = SlotLocks()

    @State private var showSaveName = false
    @State private var saveName: String = ""

    @State private var didApplyStartAnchor = false

    @State private var selectedMood: StyleMood? = nil
    @State private var showMoodSheet: Bool = true
    @State private var didAutoShuffleAfterMood = false

    @State private var scrollTopTo: UUID? = nil
    @State private var scrollBottomTo: UUID? = nil
    @State private var scrollDressTo: UUID? = nil
    @State private var scrollShoesTo: UUID? = nil
    @State private var scrollLayerTo: UUID? = nil
    @State private var scrollAccessoryTo: UUID? = nil

    init(startWithGarmentID: UUID? = nil) {
        self.startWithGarmentID = startWithGarmentID
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                StreakWidgetView()

                hiddenGemsSection
                headerCard
                previewCard

                if look.isDressLook {
                    ConveyorRow(
                        title: "Dresses",
                        items: store.garments.filter { $0.category == .dresses },
                        selectedID: look.dressID,
                        scrollToID: scrollDressTo
                    ) { g in
                        look.dressID = g.id
                        look.topID = nil
                        look.bottomID = nil
                    }
                } else {
                    ConveyorRow(
                        title: "Tops",
                        items: store.garments.filter { $0.category == .tops },
                        selectedID: look.topID,
                        scrollToID: scrollTopTo
                    ) { g in
                        look.topID = g.id
                        look.dressID = nil
                    }

                    ConveyorRow(
                        title: "Bottoms",
                        items: store.garments.filter { $0.category == .bottoms },
                        selectedID: look.bottomID,
                        scrollToID: scrollBottomTo
                    ) { g in
                        look.bottomID = g.id
                        look.dressID = nil
                    }
                }

                ConveyorRow(
                    title: "Shoes",
                    items: store.garments.filter { $0.category == .shoes },
                    selectedID: look.shoesID,
                    scrollToID: scrollShoesTo
                ) { g in
                    look.shoesID = g.id
                }

                ConveyorRow(
                    title: "Layer",
                    items: store.garments.filter { $0.category == .outerwear },
                    selectedID: look.outerwearID,
                    scrollToID: scrollLayerTo
                ) { g in
                    look.outerwearID = g.id
                }

                ConveyorRow(
                    title: "Final touches",
                    items: store.garments.filter { $0.category == .accessories },
                    selectedID: look.accessoryID,
                    scrollToID: scrollAccessoryTo
                ) { g in
                    look.accessoryID = g.id
                }

                actionsRow
                    .zIndex(1)
            }
            .padding(16)
        }
        .background(Color.clear)
        .navigationTitle("Style Me")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            if startWithGarmentID != nil {
                showMoodSheet = false
            }

            if !didApplyStartAnchor,
               let id = startWithGarmentID,
               let g = store.garments.first(where: { $0.id == id }) {
                didApplyStartAnchor = true
                styleAround(g)
                return
            }
        }
        .onChange(of: showMoodSheet) { _, isShowing in
            if !isShowing, look.allGarmentIDs.isEmpty, !didAutoShuffleAfterMood {
                didAutoShuffleAfterMood = true
                shuffle()
            }
        }
        .sheet(isPresented: $showMoodSheet) {
            MoodPickerSheet(
                onPick: { mood in
                    selectedMood = mood
                    showMoodSheet = false
                },
                onSkip: {
                    selectedMood = nil
                    showMoodSheet = false
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .alert("Save outfit", isPresented: $showSaveName) {
            TextField("Outfit name", text: $saveName)
            Button("Save") { saveOutfit() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Give your look a name.")
        }
    }

    // MARK: - Header

    private var headerCard: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Clueless mode")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Shuffle, lock pieces, and build a look fast.")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        shuffle()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "shuffle")
                            Text("Shuffle")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                lockRow
            }
        }
    }

    private var lockRow: some View {
        HStack(spacing: 10) {
            if look.isDressLook {
                lockChip("Dress", isOn: locks.dressLocked) { locks.dressLocked.toggle() }
            } else {
                lockChip("Top", isOn: locks.topLocked) { locks.topLocked.toggle() }
                lockChip("Bottom", isOn: locks.bottomLocked) { locks.bottomLocked.toggle() }
            }

            lockChip("Shoes", isOn: locks.shoesLocked) { locks.shoesLocked.toggle() }
            lockChip("Layer", isOn: locks.layerLocked) { locks.layerLocked.toggle() }
            lockChip("Final", isOn: locks.finalLocked) { locks.finalLocked.toggle() }

            Spacer()
        }
    }

    private func lockChip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: isOn ? "lock.fill" : "lock.open")
                Text(title)
            }
            .font(.system(size: 12, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.thinMaterial)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(Color.white.opacity(isOn ? 0.22 : 0.12), lineWidth: 1)
            )
            .opacity(isOn ? 1.0 : 0.9)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Preview

    private var previewCard: some View {
        let dict = Dictionary(uniqueKeysWithValues: store.garments.map { ($0.id, $0) })

        return GlowBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Preview")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)

                OutfitPreviewBoard(
                    look: look,
                    garmentDict: dict,

                    onTapTop: { tapTop() },
                    onTapBottom: { tapBottom() },
                    onTapDress: { tapDress() },
                    onTapShoes: { tapShoes() },
                    onTapLayer: { tapLayer() },
                    onTapAccessory: { tapAccessory() },

                    onClearTop: {
                        look.topID = nil
                        locks.topLocked = false
                    },
                    onClearBottom: {
                        look.bottomID = nil
                        locks.bottomLocked = false
                    },
                    onClearDress: {
                        look.dressID = nil
                        locks.dressLocked = false
                    },
                    onClearShoes: {
                        look.shoesID = nil
                        locks.shoesLocked = false
                    },
                    onClearLayer: {
                        look.outerwearID = nil
                        locks.layerLocked = false
                    },
                    onClearAccessory: {
                        look.accessoryID = nil
                        locks.finalLocked = false
                    },

                    isTopLocked: locks.topLocked,
                    isBottomLocked: locks.bottomLocked,
                    isDressLocked: locks.dressLocked,
                    isShoesLocked: locks.shoesLocked,
                    isLayerLocked: locks.layerLocked,
                    isAccessoryLocked: locks.finalLocked,

                    onToggleTopLock: { locks.topLocked.toggle() },
                    onToggleBottomLock: { locks.bottomLocked.toggle() },
                    onToggleDressLock: { locks.dressLocked.toggle() },
                    onToggleShoesLock: { locks.shoesLocked.toggle() },
                    onToggleLayerLock: { locks.layerLocked.toggle() },
                    onToggleAccessoryLock: { locks.finalLocked.toggle() }
                )
            }
        }
    }

    private func tapTop() {
        scrollTopTo = look.topID ?? store.garments.first(where: { $0.category == .tops })?.id
    }

    private func tapBottom() {
        scrollBottomTo = look.bottomID ?? store.garments.first(where: { $0.category == .bottoms })?.id
    }

    private func tapDress() {
        scrollDressTo = look.dressID ?? store.garments.first(where: { $0.category == .dresses })?.id
    }

    private func tapShoes() {
        scrollShoesTo = look.shoesID ?? store.garments.first(where: { $0.category == .shoes })?.id
    }

    private func tapLayer() {
        scrollLayerTo = look.outerwearID ?? store.garments.first(where: { $0.category == .outerwear })?.id
    }

    private func tapAccessory() {
        scrollAccessoryTo = look.accessoryID ?? store.garments.first(where: { $0.category == .accessories })?.id
    }

    // MARK: - Actions

    private var actionsRow: some View {
        HStack(spacing: 10) {
            GlassButton(title: "Save outfit", systemImage: "square.and.arrow.down") {
                saveName = suggestedName()
                showSaveName = true
            }

            GlassButton(title: "Log today", systemImage: "flame.fill") {
                logToday()
            }

            NavigationLink {
                AvatarMoodboardView(initialLook: look)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "person.crop.square")
                    Text("Try on Avatar")
                }
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Logic

    private func shuffle() {
        look = OutfitGeneratorEngine.generate(
            garments: store.garments,
            wearLog: store.wearLog,
            locks: locks,
            current: look,
            mood: selectedMood
        )
    }

    private func saveOutfit() {
        let trimmed = saveName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let ids = look.allGarmentIDs
        guard !ids.isEmpty else { return }

        store.addOutfit(Outfit(name: trimmed, garmentIDs: ids))
    }

    private func logToday() {
        let ids = look.allGarmentIDs
        guard !ids.isEmpty else { return }
        store.logManualOutfitWornToday(garmentIDs: ids)
    }

    private func suggestedName() -> String {
        look.isDressLook ? "Dress look" : "Today’s fit"
    }

    // MARK: - Hidden Gems

    private var hiddenGemsSection: some View {
        let gems = HiddenGemsEngine.generate(
            garments: store.garments,
            wearLog: store.wearLog,
            limit: 3
        )

        if gems.isEmpty {
            return AnyView(EmptyView())
        }

        return AnyView(
            GlowBox {
                VStack(alignment: .leading, spacing: 12) {
                    Text("✨ Hidden Gems")
                        .font(.system(size: 16, weight: .semibold))

                    ForEach(gems) { gem in
                        HStack(spacing: 12) {
                            Text(gem.garment.name)
                                .font(.system(size: 14, weight: .semibold))
                                .lineLimit(1)

                            Spacer()

                            Button {
                                styleAround(gem.garment)
                            } label: {
                                Text("Style this")
                                    .font(.system(size: 12, weight: .semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 8)
                                    .background(.ultraThinMaterial)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        )
    }

    private func styleAround(_ garment: Garment) {
        look = GeneratedLook()
        locks = SlotLocks()

        switch garment.category {
        case .tops:
            look.topID = garment.id
            locks.topLocked = true

        case .bottoms:
            look.bottomID = garment.id
            locks.bottomLocked = true

        case .dresses:
            look.dressID = garment.id
            locks.dressLocked = true

        case .shoes:
            look.shoesID = garment.id
            locks.shoesLocked = true

        case .outerwear:
            look.outerwearID = garment.id
            locks.layerLocked = true

        case .accessories:
            look.accessoryID = garment.id
            locks.finalLocked = true

        case .other:
            break
        }

        shuffle()
    }
}

private struct MoodPickerSheet: View {

    let onPick: (StyleMood) -> Void
    let onSkip: () -> Void

    var body: some View {
        ZStack {
            ModaBackground().ignoresSafeArea()

            VStack(spacing: 16) {
                Spacer().frame(height: 14)

                GlowBox {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("How are we feeling today?")
                            .font(.system(size: 22, weight: .semibold))

                        Text("Pick a vibe or skip. We’ll bias the shuffle slightly.")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, 16)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(StyleMood.allCases) { mood in
                        Button {
                            onPick(mood)
                        } label: {
                            Text(mood.rawValue)
                                .font(.system(size: 14, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)

                Spacer()

                Button {
                    onSkip()
                } label: {
                    Text("Skip")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(.ultraThinMaterial)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
                .padding(.bottom, 18)
            }
        }
    }
}

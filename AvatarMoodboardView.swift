//
//  AvatarMoodboardView.swift
//  Moda
//
//  Created by Alexis on 2026/03/04.
//

import SwiftUI

struct AvatarMoodboardView: View {
    @EnvironmentObject private var store: AppStore

    @CodableAppStorage("moda_body_profile", defaultValue: BodyProfile.default)
    private var bodyProfile: BodyProfile

    @State private var showAvatarPicker = false
    @State private var showAddSheet = false

    @State private var boardLook: GeneratedLook
    @State private var dragModeEnabled = false
    @State private var overrides = TryOnPlacementOverrides.zero

    @State private var showSaveAlert = false
    @State private var saveName: String = "Moodboard look"

    @State private var activeTarget: CanvasSlotID? = nil
    @State private var selectedAdjustmentTarget: CanvasSlotID? = nil

    @State private var undoStack: [MoodboardSnapshot] = []

    @State private var showMannequin = true

    init(initialLook: GeneratedLook? = nil) {
        _boardLook = State(initialValue: initialLook ?? GeneratedLook())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                headerSection
                previewSection
                adjustSection
                slotsSection
                actionsSection
            }
            .padding(16)
        }
        .background(Color.clear)
        .navigationTitle("Moodboard")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showAvatarPicker) {
            NavigationStack {
                BodyProfilePickerView(profile: $bodyProfile)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                AvatarMoodboardGarmentPickerSheet(
                    garments: filteredGarmentsForActiveTarget(),
                    preselectedCategory: preselectedCategoryForActiveTarget(),
                    onPick: { garment in
                        pushUndoState()
                        apply(garment, to: activeTarget)
                        selectedAdjustmentTarget = targetForGarment(garment)
                        showAddSheet = false
                    },
                    onClose: {
                        showAddSheet = false
                    }
                )
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
        .alert("Save look", isPresented: $showSaveAlert) {
            TextField("Name", text: $saveName)
            Button("Save") { saveLook() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Give your moodboard look a name.")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 10) {
                Text("Try outfits on your avatar")
                    .font(.system(size: 18, weight: .semibold))

                Text("Auto-place pieces, then fine-tune them by dragging, nudging, or resizing.")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    buttonPill("Avatar", system: "person.crop.circle") {
                        showAvatarPicker = true
                    }

                    buttonPill("Add garment", system: "plus") {
                        activeTarget = nil
                        showAddSheet = true
                    }

                    buttonPill(
                        dragModeEnabled ? "Done adjusting" : "Adjust fit",
                        system: "hand.point.up.left.fill"
                    ) {
                        dragModeEnabled.toggle()
                    }

                    buttonPill(
                        showMannequin ? "Hide mannequin" : "Show mannequin",
                        system: showMannequin ? "figure.stand.line.dotted.figure.stand" : "figure.stand"
                    ) {
                        showMannequin.toggle()
                    }

                    Spacer()

                    circleIcon("arrow.uturn.backward") {
                        undoLastAction()
                    }
                    .opacity(undoStack.isEmpty ? 0.35 : 1.0)
                    .disabled(undoStack.isEmpty)

                    circleIcon("trash") {
                        pushUndoState()
                        clearBoard()
                    }
                }
            }
        }
    }

    // MARK: - Preview

    private var previewSection: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 10) {
                Text("Avatar preview")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)

                MannequinCanvasView(
                    profile: bodyProfile,
                    look: boardLook,
                    garments: store.garments,
                    overrides: $overrides,
                    dragModeEnabled: dragModeEnabled,
                    showMannequin: showMannequin,
                    selectedSlot: $selectedAdjustmentTarget
                )
            }
        }
    }

    // MARK: - Adjust

    private var adjustSection: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Selected item edit")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        adjustChip("Top", target: .top, isAvailable: boardLook.topID != nil)
                        adjustChip("Bottom", target: .bottom, isAvailable: boardLook.bottomID != nil)
                        adjustChip("Dress", target: .dress, isAvailable: boardLook.dressID != nil)
                        adjustChip("Shoes", target: .shoes, isAvailable: boardLook.shoesID != nil)
                        adjustChip("Layer", target: .outerwear, isAvailable: boardLook.outerwearID != nil)
                        adjustChip("Accessory", target: .accessory, isAvailable: boardLook.accessoryID != nil)
                    }
                }

                HStack(spacing: 10) {
                    Button {
                        guard let target = selectedAdjustmentTarget else { return }
                        pushUndoState()
                        nudgeScale(for: target, delta: -0.08)
                    } label: {
                        Label("Smaller", systemImage: "minus.magnifyingglass")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedAdjustmentTarget == nil)

                    Button {
                        guard let target = selectedAdjustmentTarget else { return }
                        pushUndoState()
                        nudgeScale(for: target, delta: 0.08)
                    } label: {
                        Label("Bigger", systemImage: "plus.magnifyingglass")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedAdjustmentTarget == nil)
                }

                HStack(spacing: 10) {
                    nudgeButton("←") { nudgeSelected(dx: -8, dy: 0) }
                    nudgeButton("↑") { nudgeSelected(dx: 0, dy: -8) }
                    nudgeButton("↓") { nudgeSelected(dx: 0, dy: 8) }
                    nudgeButton("→") { nudgeSelected(dx: 8, dy: 0) }

                    Spacer()

                    Button {
                        guard let target = selectedAdjustmentTarget else { return }
                        pushUndoState()
                        resetAdjustment(for: target)
                    } label: {
                        Label("Reset item", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 13, weight: .semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedAdjustmentTarget == nil)
                }

                if let selectedAdjustmentTarget {
                    Text("Editing: \(slotTitle(selectedAdjustmentTarget))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                } else {
                    Text("Pick a slot below to edit that item.")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Slots

    private var slotsSection: some View {
        GlowBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Slots")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    slotCard(
                        title: "Top",
                        systemImage: "tshirt",
                        id: boardLook.topID,
                        target: .top
                    ) {
                        pushUndoState()
                        boardLook.topID = nil
                        overrides.top = .init()
                        if selectedAdjustmentTarget == .top { selectedAdjustmentTarget = nil }
                    }

                    slotCard(
                        title: "Bottom",
                        systemImage: "figure.walk",
                        id: boardLook.bottomID,
                        target: .bottom
                    ) {
                        pushUndoState()
                        boardLook.bottomID = nil
                        overrides.bottom = .init()
                        if selectedAdjustmentTarget == .bottom { selectedAdjustmentTarget = nil }
                    }

                    slotCard(
                        title: "Dress",
                        systemImage: "sparkles",
                        id: boardLook.dressID,
                        target: .dress
                    ) {
                        pushUndoState()
                        boardLook.dressID = nil
                        overrides.dress = .init()
                        if selectedAdjustmentTarget == .dress { selectedAdjustmentTarget = nil }
                    }

                    slotCard(
                        title: "Shoes",
                        systemImage: "shoe",
                        id: boardLook.shoesID,
                        target: .shoes
                    ) {
                        pushUndoState()
                        boardLook.shoesID = nil
                        overrides.shoes = .init()
                        if selectedAdjustmentTarget == .shoes { selectedAdjustmentTarget = nil }
                    }

                    slotCard(
                        title: "Layer",
                        systemImage: "wind",
                        id: boardLook.outerwearID,
                        target: .outerwear
                    ) {
                        pushUndoState()
                        boardLook.outerwearID = nil
                        overrides.outerwear = .init()
                        if selectedAdjustmentTarget == .outerwear { selectedAdjustmentTarget = nil }
                    }

                    slotCard(
                        title: "Accessory",
                        systemImage: "bag",
                        id: boardLook.accessoryID,
                        target: .accessory
                    ) {
                        pushUndoState()
                        boardLook.accessoryID = nil
                        overrides.accessory = .init()
                        if selectedAdjustmentTarget == .accessory { selectedAdjustmentTarget = nil }
                    }
                }
            }
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        GlowBox {
            HStack(spacing: 10) {
                buttonPill("Save look", system: "square.and.arrow.down") {
                    showSaveAlert = true
                }

                buttonPill("Add garment", system: "plus") {
                    activeTarget = nil
                    showAddSheet = true
                }

                Spacer()

                buttonPill("Log today", system: "flame.fill") {
                    logToday()
                }
            }
        }
    }

    // MARK: - Slot Card

    private func slotCard(
        title: String,
        systemImage: String,
        id: UUID?,
        target: CanvasSlotID,
        onClear: @escaping () -> Void
    ) -> some View {
        let garment = id.flatMap { gid in store.garments.first(where: { $0.id == gid }) }

        return Button {
            if garment != nil {
                selectedAdjustmentTarget = target
            } else {
                activeTarget = target
                showAddSheet = true
            }
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(title, systemImage: systemImage)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.secondary)

                    Spacer()

                    if garment != nil {
                        HStack(spacing: 8) {
                            Button {
                                selectedAdjustmentTarget = target
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)

                            Button(action: onClear) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                if let garment {
                    Text(garment.name)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)

                    Text(selectedAdjustmentTarget == target ? "Selected for editing" : "Tap to edit")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                } else {
                    Text("Add an item")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 80, alignment: .topLeading)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(
                        Color.white.opacity(selectedAdjustmentTarget == target ? 0.28 : 0.12),
                        lineWidth: selectedAdjustmentTarget == target ? 1.6 : 1
                    )
                    .allowsHitTesting(false)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Logic

    private func apply(_ garment: Garment, to target: CanvasSlotID?) {
        let resolvedTarget = target ?? targetForGarment(garment)

        switch resolvedTarget {
        case .top:
            boardLook.topID = garment.id
            boardLook.dressID = nil
            overrides.top = .init()

        case .bottom:
            boardLook.bottomID = garment.id
            boardLook.dressID = nil
            overrides.bottom = .init()

        case .dress:
            boardLook.dressID = garment.id
            boardLook.topID = nil
            boardLook.bottomID = nil
            overrides.dress = .init()
            overrides.top = .init()
            overrides.bottom = .init()

        case .shoes:
            boardLook.shoesID = garment.id
            overrides.shoes = .init()

        case .outerwear:
            boardLook.outerwearID = garment.id
            overrides.outerwear = .init()

        case .accessory:
            boardLook.accessoryID = garment.id
            overrides.accessory = .init()
        }

        activeTarget = nil
    }

    private func filteredGarmentsForActiveTarget() -> [Garment] {
        guard let target = activeTarget else { return store.garments }

        switch target {
        case .top:
            return store.garments.filter { $0.category == .tops }
        case .bottom:
            return store.garments.filter { $0.category == .bottoms }
        case .dress:
            return store.garments.filter { $0.category == .dresses }
        case .shoes:
            return store.garments.filter { $0.category == .shoes }
        case .outerwear:
            return store.garments.filter { $0.category == .outerwear }
        case .accessory:
            return store.garments.filter { $0.category == .accessories || $0.category == .other }
        }
    }

    private func preselectedCategoryForActiveTarget() -> Garment.Category? {
        guard let target = activeTarget else { return nil }

        switch target {
        case .top: return .tops
        case .bottom: return .bottoms
        case .dress: return .dresses
        case .shoes: return .shoes
        case .outerwear: return .outerwear
        case .accessory: return .accessories
        }
    }

    private func targetForGarment(_ garment: Garment) -> CanvasSlotID {
        switch garment.category {
        case .tops: return .top
        case .bottoms: return .bottom
        case .dresses: return .dress
        case .shoes: return .shoes
        case .outerwear: return .outerwear
        case .accessories, .other: return .accessory
        }
    }

    private func nudgeScale(for target: CanvasSlotID, delta: CGFloat) {
        switch target {
        case .top:
            overrides.top.scale = clamp(overrides.top.scale + delta)
        case .bottom:
            overrides.bottom.scale = clamp(overrides.bottom.scale + delta)
        case .dress:
            overrides.dress.scale = clamp(overrides.dress.scale + delta)
        case .shoes:
            overrides.shoes.scale = clamp(overrides.shoes.scale + delta)
        case .outerwear:
            overrides.outerwear.scale = clamp(overrides.outerwear.scale + delta)
        case .accessory:
            overrides.accessory.scale = clamp(overrides.accessory.scale + delta)
        }
    }

    private func nudgeSelected(dx: CGFloat, dy: CGFloat) {
        guard let target = selectedAdjustmentTarget else { return }
        pushUndoState()

        switch target {
        case .top:
            overrides.top.offset.width += dx
            overrides.top.offset.height += dy
        case .bottom:
            overrides.bottom.offset.width += dx
            overrides.bottom.offset.height += dy
        case .dress:
            overrides.dress.offset.width += dx
            overrides.dress.offset.height += dy
        case .shoes:
            overrides.shoes.offset.width += dx
            overrides.shoes.offset.height += dy
        case .outerwear:
            overrides.outerwear.offset.width += dx
            overrides.outerwear.offset.height += dy
        case .accessory:
            overrides.accessory.offset.width += dx
            overrides.accessory.offset.height += dy
        }
    }

    private func resetAdjustment(for target: CanvasSlotID) {
        switch target {
        case .top:
            overrides.top = .init()
        case .bottom:
            overrides.bottom = .init()
        case .dress:
            overrides.dress = .init()
        case .shoes:
            overrides.shoes = .init()
        case .outerwear:
            overrides.outerwear = .init()
        case .accessory:
            overrides.accessory = .init()
        }
    }

    private func slotTitle(_ target: CanvasSlotID) -> String {
        switch target {
        case .top: return "Top"
        case .bottom: return "Bottom"
        case .dress: return "Dress"
        case .shoes: return "Shoes"
        case .outerwear: return "Layer"
        case .accessory: return "Accessory"
        }
    }

    private func clamp(_ value: CGFloat) -> CGFloat {
        max(0.6, min(1.8, value))
    }

    private func pushUndoState() {
        undoStack.append(
            MoodboardSnapshot(
                look: boardLook,
                overrides: overrides,
                selectedTarget: selectedAdjustmentTarget,
                showMannequin: showMannequin
            )
        )

        if undoStack.count > 20 {
            undoStack.removeFirst()
        }
    }

    private func undoLastAction() {
        guard let previous = undoStack.popLast() else { return }
        boardLook = previous.look
        overrides = previous.overrides
        selectedAdjustmentTarget = previous.selectedTarget
        showMannequin = previous.showMannequin
    }

    private func clearBoard() {
        boardLook = GeneratedLook()
        overrides = .zero
        selectedAdjustmentTarget = nil
    }

    private func saveLook() {
        let trimmed = saveName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let ids = boardLook.allGarmentIDs
        guard !ids.isEmpty else { return }

        store.addOutfit(Outfit(name: trimmed, garmentIDs: ids))
    }

    private func logToday() {
        let ids = boardLook.allGarmentIDs
        guard !ids.isEmpty else { return }
        store.logManualOutfitWornToday(garmentIDs: ids)
    }

    // MARK: - Buttons

    private func buttonPill(_ title: String, system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: system)
                Text(title)
            }
            .font(.system(size: 13, weight: .semibold))
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func circleIcon(_ system: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: system)
                .font(.system(size: 14, weight: .semibold))
                .padding(10)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
    }

    private func adjustChip(_ title: String, target: CanvasSlotID, isAvailable: Bool) -> some View {
        Button {
            selectedAdjustmentTarget = target
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(
                            Color.white.opacity(selectedAdjustmentTarget == target ? 0.24 : 0.12),
                            lineWidth: 1
                        )
                        .allowsHitTesting(false)
                )
                .opacity(isAvailable ? 1.0 : 0.35)
        }
        .buttonStyle(.plain)
        .disabled(!isAvailable)
    }

    private func nudgeButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .frame(width: 40, height: 40)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(selectedAdjustmentTarget == nil)
        .opacity(selectedAdjustmentTarget == nil ? 0.35 : 1.0)
    }
}

// MARK: - Supporting Types

private struct MoodboardSnapshot {
    let look: GeneratedLook
    let overrides: TryOnPlacementOverrides
    let selectedTarget: CanvasSlotID?
    let showMannequin: Bool
}

// MARK: - Picker Sheet

private struct AvatarMoodboardGarmentPickerSheet: View {
    let garments: [Garment]
    let preselectedCategory: Garment.Category?
    let onPick: (Garment) -> Void
    let onClose: () -> Void

    @State private var selectedCategory: Garment.Category? = nil
    @State private var query: String = ""

    private var filtered: [Garment] {
        var list = garments

        if let selectedCategory {
            list = list.filter { $0.category == selectedCategory }
        }

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            let q = trimmed.lowercased()
            list = list.filter {
                $0.name.lowercased().contains(q) ||
                ($0.color?.lowercased().contains(q) == true)
            }
        }

        return list
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Add from closet")
                    .font(.system(size: 20, weight: .semibold))

                Spacer()

                Button("Close") {
                    onClose()
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)

            TextField("Search name or colour…", text: $query)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal, 16)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    categoryChip("All", isOn: selectedCategory == nil) {
                        selectedCategory = nil
                    }

                    ForEach(Garment.Category.allCases) { cat in
                        categoryChip(cat.rawValue, isOn: selectedCategory == cat) {
                            selectedCategory = cat
                        }
                    }
                }
                .padding(.horizontal, 16)
            }

            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(filtered) { garment in
                        Button {
                            onPick(garment)
                        } label: {
                            HStack(spacing: 12) {
                                if let filename = garment.imageFilename,
                                   let image = ImageStore.load(filename) {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 52, height: 52)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                } else {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(.ultraThinMaterial)
                                        .frame(width: 52, height: 52)
                                        .overlay(
                                            Image(systemName: "tshirt")
                                                .foregroundStyle(.secondary)
                                        )
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(garment.name)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(.primary)

                                    Text(garment.category.rawValue)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.secondary)

                                    if let color = garment.color, !color.isEmpty {
                                        Text(color)
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                Image(systemName: "plus.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .padding(12)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 18)
            }
        }
        .background(ModaBackground().ignoresSafeArea())
        .onAppear {
            selectedCategory = preselectedCategory
        }
    }

    private func categoryChip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(Color.white.opacity(isOn ? 0.22 : 0.12), lineWidth: 1)
                        .allowsHitTesting(false)
                )
                .opacity(isOn ? 1.0 : 0.85)
        }
        .buttonStyle(.plain)
    }
}

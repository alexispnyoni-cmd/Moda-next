import SwiftUI

struct OutfitDetailView: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStore

    let outfitID: UUID

    @State private var nameDraft: String = ""
    @State private var plannedDate: Date? = nil

    @State private var showingEditGarments = false
    @State private var confirmDelete = false

    private var outfitIndex: Int? {
        store.outfits.firstIndex(where: { $0.id == outfitID })
    }

    private var outfit: Outfit? {
        guard let idx = outfitIndex else { return nil }
        return store.outfits[idx]
    }

    private var outfitGarments: [Garment] {
        guard let outfit else { return [] }
        let idSet = Set(outfit.garmentIDs)
        // Keep original order of garmentIDs (nice for outfits)
        let byID = Dictionary(uniqueKeysWithValues: store.garments.map { ($0.id, $0) })
        return outfit.garmentIDs.compactMap { byID[$0] }.filter { idSet.contains($0.id) }
    }

    var body: some View {
        Group {
            if let outfit {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {

                        // Header card
                        GlowBox {
                            VStack(alignment: .leading, spacing: 12) {

                                HStack {
                                    TextField("Outfit name", text: $nameDraft)
                                        .font(.system(size: 20, weight: .semibold))
                                        .textInputAutocapitalization(.words)

                                    Spacer()

                                    Button {
                                        saveName()
                                    } label: {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 18, weight: .semibold))
                                            .padding(10)
                                            .background(.thinMaterial)
                                            .clipShape(Circle())
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(nameDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                                }

                                Divider().opacity(0.25)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Planned date")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundStyle(.secondary)

                                    HStack(spacing: 10) {
                                        DatePicker(
                                            "",
                                            selection: Binding(
                                                get: { plannedDate ?? Date() },
                                                set: { plannedDate = $0 }
                                            ),
                                            displayedComponents: [.date]
                                        )
                                        .labelsHidden()

                                        Spacer()

                                        Button {
                                            plannedDate = nil
                                            savePlannedDate(nil)
                                        } label: {
                                            Text("Clear")
                                                .font(.system(size: 13, weight: .semibold))
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 8)
                                                .background(.thinMaterial)
                                                .clipShape(Capsule())
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(plannedDate == nil)
                                    }

                                    GlassButton(title: "Save planned date", systemImage: "calendar.badge.checkmark") {
                                        savePlannedDate(plannedDate)
                                    }
                                }
                            }
                        }

                        // Garments preview card
                        GlowBox {
                            VStack(alignment: .leading, spacing: 12) {

                                HStack {
                                    Text("Garments")
                                        .font(.system(size: 16, weight: .semibold))
                                    Spacer()

                                    Button {
                                        showingEditGarments = true
                                    } label: {
                                        Text("Edit")
                                            .font(.system(size: 14, weight: .semibold))
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(.thinMaterial)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }

                                if outfitGarments.isEmpty {
                                    Text("No items in this outfit yet.")
                                        .font(.system(size: 13))
                                        .foregroundStyle(.secondary)
                                        .padding(.vertical, 6)
                                } else {
                                    // Quick compact grid preview
                                    let cols: [GridItem] = [
                                        GridItem(.flexible(), spacing: 12),
                                        GridItem(.flexible(), spacing: 12)
                                    ]

                                    LazyVGrid(columns: cols, spacing: 12) {
                                        ForEach(outfitGarments) { g in
                                            NavigationLink {
                                                GarmentDetailView(
                                                    garment: g,
                                                    onUpdate: { store.updateGarment($0) },
                                                    onDelete: { store.deleteGarment(id: g.id) }
                                                )
                                            } label: {
                                                GarmentCardView(garment: g, isSelected: false)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }
                        }

                        // Danger zone
                        GlowBox {
                            VStack(alignment: .leading, spacing: 10) {

                                Text("Danger zone")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.secondary)

                                GlassButton(title: "Delete outfit", systemImage: "trash", isDestructive: true) {
                                    confirmDelete = true
                                }
                            }
                        }
                    }
                    .padding(Theme.screenPadding)
                }
                .navigationTitle("Outfit")
                .navigationBarTitleDisplayMode(.inline)
                .onAppear {
                    // Initialise drafts
                    nameDraft = outfit.name
                    plannedDate = outfit.plannedDate
                }
                .sheet(isPresented: $showingEditGarments) {
                    EditOutfitGarmentsSheet(
                        outfitID: outfitID,
                        initialIDs: outfit.garmentIDs
                    )
                    .environmentObject(store)
                }
                .confirmationDialog(
                    "Delete this outfit?",
                    isPresented: $confirmDelete,
                    titleVisibility: .visible
                ) {
                    Button("Delete", role: .destructive) {
                        deleteOutfit()
                        dismiss()
                    }
                    Button("Cancel", role: .cancel) { }
                }
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "questionmark.folder")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text("Outfit not found")
                        .font(.system(size: 16, weight: .semibold))
                    Text("It may have been deleted.")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color.clear)
    }

    private func saveName() {
        guard let idx = outfitIndex else { return }

        let trimmed = nameDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        store.outfits[idx].name = trimmed
        store.save()
    }

    private func savePlannedDate(_ date: Date?) {
        guard let idx = outfitIndex else { return }
        store.outfits[idx].plannedDate = date
        store.save()
    }

    private func deleteOutfit() {
        guard let idx = outfitIndex else { return }
        store.outfits.remove(at: idx)
        store.save()
    }
}

// MARK: - Edit garments sheet (simple + reliable)

private struct EditOutfitGarmentsSheet: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStore

    let outfitID: UUID
    let initialIDs: [UUID]

    @State private var selected: Set<UUID> = []
    @State private var search = ""
    @State private var selectedCategory: Garment.Category? = nil
    @State private var favouritesOnly = false

    private var filteredGarments: [Garment] {
        var result = store.garments

        if favouritesOnly {
            result = result.filter { $0.isFavorite }
        }

        if let selectedCategory {
            result = result.filter { $0.category == selectedCategory }
        }

        let q = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(q)
                || ($0.color?.localizedCaseInsensitiveContains(q) ?? false)
            }
        }

        return result
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {

                    GlassSearchField(placeholder: "Search garments, colours…", text: $search)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {

                            FilterChip(title: "All", isSelected: selectedCategory == nil && !favouritesOnly) {
                                withAnimation(.snappy) {
                                    selectedCategory = nil
                                    favouritesOnly = false
                                }
                            }

                            FilterChip(title: "Faves", isSelected: favouritesOnly) {
                                withAnimation(.snappy) {
                                    favouritesOnly.toggle()
                                    if favouritesOnly { selectedCategory = nil }
                                }
                            }

                            ForEach(Garment.Category.allCases) { cat in
                                FilterChip(title: cat.rawValue, isSelected: selectedCategory == cat) {
                                    withAnimation(.snappy) {
                                        selectedCategory = (selectedCategory == cat) ? nil : cat
                                        if selectedCategory != nil { favouritesOnly = false }
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    let cols: [GridItem] = [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ]

                    LazyVGrid(columns: cols, spacing: 12) {
                        ForEach(filteredGarments) { g in
                            GarmentCardView(
                                garment: g,
                                isSelected: selected.contains(g.id)
                            )
                            .onTapGesture {
                                if selected.contains(g.id) {
                                    selected.remove(g.id)
                                } else {
                                    selected.insert(g.id)
                                }
                            }
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(Theme.screenPadding)
            }
            .background(Color.clear)
            .navigationTitle("Edit Outfit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        save()
                        dismiss()
                    }
                    .disabled(selected.isEmpty)
                }
            }
            .onAppear {
                selected = Set(initialIDs)
            }
        }
    }

    private func save() {
        guard let idx = store.outfits.firstIndex(where: { $0.id == outfitID }) else { return }
        store.outfits[idx].garmentIDs = Array(selected)
        store.save()
    }
}

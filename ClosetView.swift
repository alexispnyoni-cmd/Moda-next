import SwiftUI

struct ClosetView: View {

    @EnvironmentObject private var store: AppStore

    @State private var showingAdd = false

    @State private var searchText = ""
    @State private var selectedCategory: Garment.Category? = nil
    @State private var favoritesOnly: Bool = false

    @State private var isSelecting = false
    @State private var selectedIDs: Set<UUID> = []

    @State private var showingBuilder = false
    @State private var confirmDeleteSelected = false

    // ✅ Theme sheet
    @State private var showThemePicker = false

    private var filteredGarments: [Garment] {
        var result = store.garments

        if favoritesOnly {
            result = result.filter { $0.isFavorite }
        }

        if let selectedCategory {
            result = result.filter { $0.category == selectedCategory }
        }

        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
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
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {

                        GlassSearchField(placeholder: "Search garments, colours…", text: $searchText)
                            .padding(.top, 8)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {

                                FilterChip(title: "All", isSelected: selectedCategory == nil && !favoritesOnly) {
                                    withAnimation(.snappy) {
                                        selectedCategory = nil
                                        favoritesOnly = false
                                    }
                                }

                                FilterChip(title: "Faves", isSelected: favoritesOnly) {
                                    withAnimation(.snappy) {
                                        favoritesOnly.toggle()
                                        if favoritesOnly { selectedCategory = nil }
                                    }
                                }

                                ForEach(Garment.Category.allCases) { cat in
                                    FilterChip(title: cat.rawValue, isSelected: selectedCategory == cat) {
                                        withAnimation(.snappy) {
                                            selectedCategory = (selectedCategory == cat) ? nil : cat
                                            if selectedCategory != nil { favoritesOnly = false }
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }

                        if filteredGarments.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "tshirt")
                                    .font(.system(size: 32, weight: .semibold))
                                    .foregroundStyle(.secondary)

                                Text("Nothing here yet")
                                    .font(.system(size: 16, weight: .semibold))

                                Text("Try a different filter or add more items.")
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 40)

                        } else {
                            let columns = gridColumns(for: geo.size.width)

                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(filteredGarments) { garment in
                                    if isSelecting {
                                        GarmentCardView(
                                            garment: garment,
                                            isSelected: selectedIDs.contains(garment.id)
                                        )
                                        .onTapGesture {
                                            toggleSelection(for: garment.id)
                                        }
                                    } else {
                                        NavigationLink {
                                            GarmentDetailView(
                                                garment: garment,
                                                onUpdate: { store.updateGarment($0) },
                                                onDelete: { store.deleteGarment(id: garment.id) }
                                            )
                                        } label: {
                                            GarmentCardView(garment: garment, isSelected: false)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding(16)
                }

                // ✅ IMPORTANT: don’t paint a solid background over your ModaBG
                .background(Color.clear)
            }
            .navigationTitle("Closet")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {

                ToolbarItem(placement: .topBarLeading) {
                    Button(isSelecting ? "Done" : "Select") {
                        withAnimation(.snappy) {
                            isSelecting.toggle()
                            if !isSelecting { selectedIDs.removeAll() }
                        }
                    }
                }

                ToolbarItemGroup(placement: .topBarTrailing) {
                    if isSelecting {
                        Button {
                            showingBuilder = true
                        } label: {
                            Text("Build Outfit")
                        }
                        .disabled(selectedIDs.isEmpty)

                        Button(role: .destructive) {
                            confirmDeleteSelected = true
                        } label: {
                            Image(systemName: "trash")
                        }
                        .disabled(selectedIDs.isEmpty)

                    } else {
                        // ✅ Theme button (small + harmless)
                        Button {
                            showThemePicker = true
                        } label: {
                            Image(systemName: "gearshape")
                        }

                        Button { showingAdd = true } label: { Image(systemName: "plus") }
                    }
                }
            }
            .confirmationDialog(
                "Delete selected garments?",
                isPresented: $confirmDeleteSelected,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    deleteSelected()
                }
                Button("Cancel", role: .cancel) { }
            }
            .sheet(isPresented: $showingAdd) {
                AddGarmentView { newGarment in
                    store.addGarment(newGarment)
                }
            }
            .sheet(isPresented: $showingBuilder) {
                OutfitBuilderView(initialSelectedIDs: selectedIDs) { outfit in
                    store.addOutfit(outfit)
                    withAnimation(.snappy) {
                        isSelecting = false
                        selectedIDs.removeAll()
                    }
                }
                .environmentObject(store)
            }

            // ✅ Theme sheet
            .sheet(isPresented: $showThemePicker) {
                ThemePickerSheet()
            }
        }
    }

    private func gridColumns(for width: CGFloat) -> [GridItem] {
        // ✅ Guarantee at least 2 columns on phones
        if width < 520 {
            return [
                GridItem(.flexible(), spacing: 16),
                GridItem(.flexible(), spacing: 16)
            ]
        }
        // ✅ Adaptive for iPad/Mac
        return [GridItem(.adaptive(minimum: 240), spacing: 16)]
    }

    private func toggleSelection(for id: UUID) {
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
        } else {
            selectedIDs.insert(id)
        }
    }

    private func deleteSelected() {
        let ids = selectedIDs
        for id in ids {
            store.deleteGarment(id: id)
        }
        withAnimation(.snappy) {
            selectedIDs.removeAll()
            isSelecting = false
        }
    }
}

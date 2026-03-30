//
//  GarmentPickerSheet.swift
//  Moda
//
//  Created by Alexis on 2026/02/22.
//


import SwiftUI

struct GarmentPickerSheet: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStore

    let title: String
    let initialSelection: Set<UUID>
    let onDone: (Set<UUID>) -> Void

    @State private var selection: Set<UUID>
    @State private var searchText: String = ""
    @State private var selectedCategory: Garment.Category? = nil
    @State private var favoritesOnly: Bool = false

    init(
        title: String = "Select Garments",
        initialSelection: Set<UUID>,
        onDone: @escaping (Set<UUID>) -> Void
    ) {
        self.title = title
        self.initialSelection = initialSelection
        self.onDone = onDone
        _selection = State(initialValue: initialSelection)
    }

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
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {

                    GlassSearchField(placeholder: "Search garments…", text: $searchText)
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

                    let columns = [GridItem(.adaptive(minimum: 170), spacing: 16)]

                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(filteredGarments) { garment in
                            GarmentCardView(
                                garment: garment,
                                isSelected: selection.contains(garment.id)
                            )
                            .onTapGesture {
                                toggle(garment.id)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(16)
            }
            .background(Color.clear)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onDone(selection)
                        dismiss()
                    }
                }
            }
        }
    }

    private func toggle(_ id: UUID) {
        if selection.contains(id) {
            selection.remove(id)
        } else {
            selection.insert(id)
        }
    }
}
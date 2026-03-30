//
//  MoodboardGarmentPickerSheet.swift
//  Moda
//
//  Created by Alexis on 2026/03/03.
//


import SwiftUI

struct MoodboardGarmentPickerSheet: View {

    let garments: [Garment]
    let initialSelection: Set<UUID>
    let onDone: (Set<UUID>) -> Void
    let onCancel: () -> Void

    @State private var searchText: String = ""
    @State private var selected: Set<UUID> = []
    @State private var filter: Filter = .all

    enum Filter: String, CaseIterable, Identifiable {
        case all = "All"
        case tops = "Tops"
        case bottoms = "Bottoms"
        case dresses = "Dresses"
        case shoes = "Shoes"
        case outerwear = "Outerwear"
        case accessories = "Accessories"
        case other = "Other"

        var id: String { rawValue }
    }

    init(
        garments: [Garment],
        initialSelection: Set<UUID> = [],
        onDone: @escaping (Set<UUID>) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.garments = garments
        self.initialSelection = initialSelection
        self.onDone = onDone
        self.onCancel = onCancel
        _selected = State(initialValue: initialSelection)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {

                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Filter.allCases) { f in
                            Button {
                                filter = f
                            } label: {
                                Text(f.rawValue)
                                    .font(.system(size: 12, weight: .semibold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(.thinMaterial)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule()
                                            .strokeBorder(Color.white.opacity(filter == f ? 0.22 : 0.10), lineWidth: 1)
                                            .allowsHitTesting(false)
                                    )
                                    .opacity(filter == f ? 1.0 : 0.85)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }

                List {
                    ForEach(filteredGarments) { g in
                        Button {
                            toggle(g.id)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(g.name)
                                        .font(.system(size: 14, weight: .semibold))
                                        .lineLimit(1)
                                    Text(categoryLabel(for: g))
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: selected.contains(g.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 18, weight: .semibold))
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("Add from closet")
            .searchable(text: $searchText, prompt: "Search garments")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { onCancel() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { onDone(selected) }
                }
            }
        }
    }

    private var filteredGarments: [Garment] {
        garments
            .filter { g in
                // category filter
                switch filter {
                case .all: return true
                case .tops: return g.category == .tops
                case .bottoms: return g.category == .bottoms
                case .dresses: return g.category == .dresses
                case .shoes: return g.category == .shoes
                case .outerwear: return g.category == .outerwear
                case .accessories: return g.category == .accessories
                case .other: return g.category == .other
                }
            }
            .filter { g in
                // search filter
                if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
                let q = searchText.lowercased()
                return g.name.lowercased().contains(q)
                    || (g.color?.lowercased().contains(q) ?? false)
            }
    }

    private func toggle(_ id: UUID) {
        if selected.contains(id) { selected.remove(id) }
        else { selected.insert(id) }
    }

    private func categoryLabel(for g: Garment) -> String {
        switch g.category {
        case .tops: return "Top"
        case .bottoms: return "Bottom"
        case .dresses: return "Dress"
        case .shoes: return "Shoes"
        case .outerwear: return "Outerwear"
        case .accessories: return "Accessory"
        case .other: return "Other"
        }
    }
}
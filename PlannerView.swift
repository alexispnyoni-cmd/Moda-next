import SwiftUI

struct PlannerView: View {

    @EnvironmentObject private var store: AppStore

    @State private var isSelecting = false
    @State private var selectedOutfitIDs: Set<UUID> = []
    @State private var confirmDeleteSelected = false

    @State private var showLogSheet = false

    var body: some View {
        List {

            StreakWidget(
                status: store.streakStatus,
                unlockedBadges: store.unlockedBadgesSorted,
                onLogTap: { showLogSheet = true }
            )
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if store.outfits.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 32, weight: .semibold))
                        .foregroundStyle(.secondary)

                    Text("No outfits yet")
                        .font(.system(size: 16, weight: .semibold))

                    Text("Create one from Closet.")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)

            } else {
                ForEach(store.outfits) { outfit in
                    if isSelecting {
                        OutfitSelectRow(
                            outfit: outfit,
                            isSelected: selectedOutfitIDs.contains(outfit.id)
                        )
                        .contentShape(Rectangle())
                        .onTapGesture { toggle(outfit.id) }
                        .listRowBackground(Color.clear)
                    } else {
                        NavigationLink(value: outfit.id) {
                            OutfitRow(outfit: outfit)
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.clear)
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.clear)
        .navigationTitle("Planner")
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(for: UUID.self) { id in
            OutfitDetailView(outfitID: id)
        }
        .toolbar {

            ToolbarItem(placement: .topBarLeading) {
                Button(isSelecting ? "Done" : "Select") {
                    withAnimation(.snappy) {
                        isSelecting.toggle()
                        if !isSelecting { selectedOutfitIDs.removeAll() }
                    }
                }
                .buttonStyle(.plain)
                .disabled(store.outfits.isEmpty)
            }

            ToolbarItem(placement: .topBarTrailing) {
                if isSelecting {
                    Button(role: .destructive) {
                        confirmDeleteSelected = true
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedOutfitIDs.isEmpty)
                }
            }
        }
        .confirmationDialog(
            "Delete selected outfits?",
            isPresented: $confirmDeleteSelected,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                deleteSelected()
            }
            Button("Cancel", role: .cancel) { }
        }
        .sheet(isPresented: $showLogSheet) {
            LogOutfitSheet()
                .environmentObject(store)
        }
    }

    private func toggle(_ id: UUID) {
        if selectedOutfitIDs.contains(id) {
            selectedOutfitIDs.remove(id)
        } else {
            selectedOutfitIDs.insert(id)
        }
    }

    private func deleteSelected() {
        let ids = selectedOutfitIDs
        store.outfits.removeAll { ids.contains($0.id) }
        store.save()

        withAnimation(.snappy) {
            selectedOutfitIDs.removeAll()
            isSelecting = false
        }
    }
}

// MARK: - Rows

private struct OutfitRow: View {
    let outfit: Outfit

    var body: some View {
        HStack {
            Text(outfit.name)
                .font(.system(size: 16, weight: .semibold))
            Spacer()
        }
        .padding(.vertical, 6)
    }
}

private struct OutfitSelectRow: View {
    let outfit: Outfit
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(isSelected ? .primary : .secondary)

            Text(outfit.name)
                .font(.system(size: 16, weight: .semibold))

            Spacer()
        }
        .padding(.vertical, 6)
    }
}

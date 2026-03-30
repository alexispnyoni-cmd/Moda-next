//
//  LogOutfitSheet.swift
//  Moda
//
//  Created by Alexis on 2026/02/23.
//


import SwiftUI

struct LogOutfitSheet: View {

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: AppStore

    enum Mode: String, CaseIterable, Identifiable {
        case existing = "Existing Outfit"
        case manual = "Manual Log"
        var id: String { rawValue }
    }

    @State private var mode: Mode = .existing

    // Existing outfit
    @State private var selectedOutfitID: UUID? = nil

    // Manual log
    @State private var manualSelectedIDs: Set<UUID> = []
    @State private var showGarmentPicker = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {

                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)

                if mode == .existing {
                    existingOutfitUI
                } else {
                    manualUI
                }

                Spacer()
            }
            .padding(16)
            .navigationTitle("Log Outfit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Log") { logNow() }
                        .disabled(!canLog)
                }
            }
        }
        .sheet(isPresented: $showGarmentPicker) {
            GarmentPickerSheet(
                title: "Select garments",
                initialSelection: manualSelectedIDs
            ) { newSelection in
                manualSelectedIDs = newSelection
            }
            .environmentObject(store)
        }
    }

    private var existingOutfitUI: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Choose an outfit to log as worn today.")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            if store.outfits.isEmpty {
                Text("No outfits yet. Create one in Closet first.")
                    .font(.system(size: 14, weight: .semibold))
            } else {
                Picker("Outfit", selection: $selectedOutfitID) {
                    Text("Select…").tag(UUID?.none)
                    ForEach(store.outfits) { outfit in
                        Text(outfit.name).tag(UUID?.some(outfit.id))
                    }
                }
                .pickerStyle(.menu)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: Theme.smallRadius, style: .continuous))
            }
        }
        .padding(12)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
    }

    private var manualUI: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Log a look without saving an outfit.")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            GlassButton(title: manualSelectedIDs.isEmpty ? "Select garments" : "Edit selection", systemImage: "checklist") {
                showGarmentPicker = true
            }

            Text("\(manualSelectedIDs.count) selected")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        )
    }

    private var canLog: Bool {
        switch mode {
        case .existing:
            return selectedOutfitID != nil
        case .manual:
            return !manualSelectedIDs.isEmpty
        }
    }

    private func logNow() {
        switch mode {
        case .existing:
            guard let id = selectedOutfitID,
                  let outfit = store.outfits.first(where: { $0.id == id })
            else { return }
            store.logOutfitWornToday(outfit)

        case .manual:
            store.logManualOutfitWornToday(garmentIDs: Array(manualSelectedIDs))
        }

        dismiss()
    }
}
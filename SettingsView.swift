//
//  SettingsView.swift
//  Moda
//
//  Created by Alexis on 2026/02/22.
//


import SwiftUI

struct SettingsView: View {
    @AppStorage("theme_preference") private var themeRaw: String = ThemePreference.system.rawValue

    private var selection: Binding<ThemePreference> {
        Binding(
            get: { ThemePreference(rawValue: themeRaw) ?? .system },
            set: { themeRaw = $0.rawValue }
        )
    }

    var body: some View {
        Form {
            Section("Appearance") {
                Picker("Theme", selection: selection) {
                    ForEach(ThemePreference.allCases) { pref in
                        Text(pref.label).tag(pref)
                    }
                }
                .pickerStyle(.segmented)

                Text("Choose how Moda looks. Your background switches automatically.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}
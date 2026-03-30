//
//  ThemePickerSheet.swift
//  Moda
//
//  Created by Alexis on 2026/02/22.
//


import SwiftUI

struct ThemePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("theme_preference") private var themeRaw: String = ThemePreference.system.rawValue

    private var selection: Binding<ThemePreference> {
        Binding(
            get: { ThemePreference(rawValue: themeRaw) ?? .system },
            set: { themeRaw = $0.rawValue }
        )
    }

    var body: some View {
        VStack(spacing: 16) {
            Text("Theme")
                .font(.system(size: 18, weight: .semibold))

            Picker("Theme", selection: selection) {
                ForEach(ThemePreference.allCases) { pref in
                    Text(pref.label).tag(pref)
                }
            }
            .pickerStyle(.segmented)

            GlassButton(title: "Done", systemImage: "checkmark") {
                dismiss()
            }
        }
        .padding(20)
        .presentationDetents([.height(180)])
    }
}
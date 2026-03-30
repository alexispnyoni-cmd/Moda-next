//
//  BodyProfilePickerView.swift
//  Moda
//
//  Created by Alexis on 2026/03/04.
//


import SwiftUI

struct BodyProfilePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var profile: BodyProfile

    var body: some View {
        ZStack {
            ModaBackground().ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    GlowBox {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Your avatar")
                                .font(.system(size: 22, weight: .semibold))
                            Text("Pick what looks closest to you. No measuring tape nonsense.")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                    }

                    GlowBox {
                        VStack(alignment: .leading, spacing: 14) {
                            sectionTitle("Preset")
                            chipRow(title: "Gender", items: BodyProfile.GenderPreset.allCases, selection: $profile.gender)
                            chipRow(title: "Height", items: BodyProfile.HeightPreset.allCases, selection: $profile.height)
                            chipRow(title: "Build", items: BodyProfile.BuildPreset.allCases, selection: $profile.build)

                            Divider().opacity(0.2)

                            sectionTitle("Fine tune")
                            sliderRow("Shoulders", value: $profile.shoulders)
                            sliderRow("Waist", value: $profile.waist)
                            sliderRow("Hips", value: $profile.hips)
                        }
                    }

                    HStack(spacing: 10) {
                        GlassButton(title: "Reset", systemImage: "arrow.counterclockwise") {
                            profile = .default
                        }
                        GlassButton(title: "Done", systemImage: "checkmark.circle.fill") {
                            dismiss()
                        }
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle("Avatar")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(.secondary)
    }

    private func sliderRow(_ title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                Spacer()
                Text(label(for: value.wrappedValue))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
            }

            Slider(value: value, in: -1...1, step: 0.1)
                .tint(.primary)
        }
    }

    private func label(for v: Double) -> String {
        switch v {
        case ..<(-0.45): return "Smaller"
        case ..<(-0.1): return "Slightly smaller"
        case -0.1...0.1: return "Neutral"
        case ...0.45: return "Slightly bigger"
        default: return "Bigger"
        }
    }

    private func chipRow<T: CaseIterable & Identifiable & RawRepresentable>(
        title: String,
        items: T.AllCases,
        selection: Binding<T>
    ) -> some View where T.RawValue == String {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(items), id: \.id) { item in
                        Button {
                            selection.wrappedValue = item
                        } label: {
                            Text(item.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(.ultraThinMaterial)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.white.opacity(selection.wrappedValue.id == item.id ? 0.24 : 0.12), lineWidth: 1)
                                )
                                .opacity(selection.wrappedValue.id == item.id ? 1.0 : 0.88)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

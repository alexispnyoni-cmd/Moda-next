//
//  GarmentImageView.swift
//  Moda
//
//  Created by Alexis on 2026/02/25.
//


import SwiftUI
import UIKit

struct GarmentImageView: View {
    let garment: Garment

    var body: some View {
        Group {
            if let filename = garment.imageFilename,
               let uiImage = ImageStore.load(filename) {

                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFit()
                    .clipped()

            } else {
                Image(systemName: fallbackIcon(for: garment.category))
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func fallbackIcon(for category: Garment.Category) -> String {
        switch category {
        case .tops: return "tshirt"
        case .bottoms: return "rectangle.bottomthird.inset.filled"
        case .dresses: return "sparkles"
        case .outerwear: return "wind"
        case .shoes: return "shoeprints.fill"
        case .accessories: return "tag.fill"
        case .other: return "cube"
        }
    }
}

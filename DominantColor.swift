//
//  DominantColor.swift
//  Moda
//
//  Created by Alexis on 2026/02/22.
//


import UIKit
import SwiftUI

enum DominantColor {

    /// Returns a subtle dominant colour for glow purposes.
    /// - Note: Designed to be fast and "good enough" for UI tinting.
    static func glowTint(from image: UIImage) -> Color {
        guard let uiColor = averageColor(from: image) else { return Color.white }
        return Color(uiColor)
    }

    private static func averageColor(from image: UIImage) -> UIColor? {
        // Downscale for speed
        let targetSize = CGSize(width: 40, height: 40)

        guard let cg = image.cgImage else { return nil }

        let width = Int(targetSize.width)
        let height = Int(targetSize.height)
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8

        guard let ctx = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: bitsPerComponent,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        // Draw scaled
        ctx.interpolationQuality = .low
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))

        guard let data = ctx.data else { return nil }
        let ptr = data.bindMemory(to: UInt8.self, capacity: width * height * bytesPerPixel)

        var rSum: CGFloat = 0
        var gSum: CGFloat = 0
        var bSum: CGFloat = 0
        var count: CGFloat = 0

        for y in 0..<height {
            for x in 0..<width {
                let i = (y * bytesPerRow) + (x * bytesPerPixel)

                let r = CGFloat(ptr[i]) / 255.0
                let g = CGFloat(ptr[i + 1]) / 255.0
                let b = CGFloat(ptr[i + 2]) / 255.0
                let a = CGFloat(ptr[i + 3]) / 255.0

                // Ignore fully transparent pixels
                if a < 0.05 { continue }

                // Ignore near-white pixels (often background / highlights)
                // This makes the tint reflect the garment more than the backdrop.
                let brightness = (0.299 * r + 0.587 * g + 0.114 * b)
                if brightness > 0.93 { continue }

                rSum += r
                gSum += g
                bSum += b
                count += 1
            }
        }

        // If everything was filtered out (eg black shirt on white), fallback to normal average
        if count < 10 {
            rSum = 0; gSum = 0; bSum = 0; count = 0
            for y in 0..<height {
                for x in 0..<width {
                    let i = (y * bytesPerRow) + (x * bytesPerPixel)
                    let r = CGFloat(ptr[i]) / 255.0
                    let g = CGFloat(ptr[i + 1]) / 255.0
                    let b = CGFloat(ptr[i + 2]) / 255.0
                    let a = CGFloat(ptr[i + 3]) / 255.0
                    if a < 0.05 { continue }
                    rSum += r; gSum += g; bSum += b; count += 1
                }
            }
        }

        guard count > 0 else { return nil }

        // Slightly increase saturation so it shows up as a glow (but still subtle)
        let base = UIColor(red: rSum / count, green: gSum / count, blue: bSum / count, alpha: 1.0)
        return base.slightlyMoreSaturated(by: 0.18)
    }
}

private extension UIColor {
    func slightlyMoreSaturated(by amount: CGFloat) -> UIColor {
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard getHue(&h, saturation: &s, brightness: &b, alpha: &a) else { return self }
        return UIColor(hue: h, saturation: min(1.0, s + amount), brightness: b, alpha: a)
    }
}
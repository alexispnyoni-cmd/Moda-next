import UIKit

enum BackgroundRemover {

    /// Robust background removal for product/studio shots.
    /// - Uses border-colour mode (most common border colour), not corners.
    /// - Removes only pixels connected to edges (flood fill).
    /// - Safety: if mask would erase almost everything, returns original.
    static func removeBackground(from image: UIImage) -> UIImage? {
        // Work on a smaller mask source for speed
        let maxMaskDim: CGFloat = 420
        let maskSource = image.resizedKeepingAspect(maxDimension: maxMaskDim) ?? image

        guard let cg = maskSource.cgImage else { return image }

        guard let mask = makeEdgeFloodMask(cgImage: cg) else { return image }

        // Apply mask to a reasonably sized output (keeps quality but avoids giant RAM spikes)
        let maxProcessDim: CGFloat = 2400
        let base = image.resizedKeepingAspect(maxDimension: maxProcessDim) ?? image

        guard let out = applyMask(mask, maskW: cg.width, maskH: cg.height, to: base) else {
            return image
        }
        return out
    }

    // MARK: - Mask creation (edge flood fill)

    /// Returns mask bytes: 0 = background (transparent), 255 = keep.
    private static func makeEdgeFloodMask(cgImage: CGImage) -> [UInt8]? {

        let w = cgImage.width
        let h = cgImage.height
        guard w >= 16, h >= 16 else { return nil }

        // RGBA context
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * w
        let bitsPerComponent = 8
        let colorSpace = cgImage.colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)!

        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: bitsPerComponent,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let data = ctx.data else { return nil }
        let ptr = data.bindMemory(to: UInt8.self, capacity: w * h * bytesPerPixel)

        // 1) Find most common border colour (quantised)
        let bg = dominantBorderColor(ptr: ptr, width: w, height: h, bytesPerRow: bytesPerRow)

        // 2) Flood fill background from edges based on distance to bg colour
        // Conservative threshold so we don't eat garments.
        let threshold: Float = 0.20

        // state: 0 unknown, 1 background, 2 keep
        var state = [UInt8](repeating: 0, count: w * h)

        var stack = [Int]()
        stack.reserveCapacity(w * 2 + h * 2)

        func distAt(x: Int, y: Int) -> Float {
            let i = y * bytesPerRow + x * 4
            let r = Float(ptr[i]) / 255.0
            let g = Float(ptr[i + 1]) / 255.0
            let b = Float(ptr[i + 2]) / 255.0
            return colourDistance(r, g, b, bg.r, bg.g, bg.b)
        }

        func tryPush(x: Int, y: Int) {
            let idx = y * w + x
            if state[idx] != 0 { return }

            let d = distAt(x: x, y: y)
            if d < threshold {
                state[idx] = 1
                stack.append(idx)
            } else {
                state[idx] = 2
            }
        }

        // Seed: border pixels
        for x in 0..<w {
            tryPush(x: x, y: 0)
            tryPush(x: x, y: h - 1)
        }
        for y in 0..<h {
            tryPush(x: 0, y: y)
            tryPush(x: w - 1, y: y)
        }

        while let idx = stack.popLast() {
            let x = idx % w
            let y = idx / w

            if x > 0 { tryPush(x: x - 1, y: y) }
            if x < w - 1 { tryPush(x: x + 1, y: y) }
            if y > 0 { tryPush(x: x, y: y - 1) }
            if y < h - 1 { tryPush(x: x, y: y + 1) }
        }

        // Build mask
        var mask = [UInt8](repeating: 255, count: w * h)
        var keepCount = 0

        for i in 0..<state.count {
            if state[i] == 1 {
                mask[i] = 0
            } else {
                mask[i] = 255
                keepCount += 1
            }
        }

        // 3) Safety check:
        // If we "kept" almost nothing, it's a bad bg guess -> do nothing (return nil so caller returns original)
        let keepRatio = Float(keepCount) / Float(w * h)
        if keepRatio < 0.08 { return nil }      // too empty = wrong
        if keepRatio > 0.98 { return nil }      // removed nothing = pointless

        return mask
    }

    // MARK: - Dominant border colour (mode)

    private static func dominantBorderColor(
        ptr: UnsafePointer<UInt8>,
        width w: Int,
        height h: Int,
        bytesPerRow: Int
    ) -> (r: Float, g: Float, b: Float) {

        // Sample border points with a step so it's fast
        let step = max(2, min(10, min(w, h) / 60))

        // Quantise colour into buckets so we can find the mode
        // 0..255 -> 0..31 per channel (5 bits)
        func bucket(r: UInt8, g: UInt8, b: UInt8) -> Int {
            let rr = Int(r) >> 3
            let gg = Int(g) >> 3
            let bb = Int(b) >> 3
            return (rr << 10) | (gg << 5) | bb
        }

        var counts: [Int: Int] = [:]
        counts.reserveCapacity(256)

        func sample(x: Int, y: Int) {
            let i = y * bytesPerRow + x * 4
            let r = ptr[i]
            let g = ptr[i + 1]
            let b = ptr[i + 2]
            let key = bucket(r: r, g: g, b: b)
            counts[key, default: 0] += 1
        }

        // Top + bottom
        for x in stride(from: 0, to: w, by: step) {
            sample(x: x, y: 0)
            sample(x: x, y: h - 1)
        }
        // Left + right
        for y in stride(from: 0, to: h, by: step) {
            sample(x: 0, y: y)
            sample(x: w - 1, y: y)
        }

        // Find most common bucket
        let best = counts.max(by: { $0.value < $1.value })?.key ?? 0
        let rr = (best >> 10) & 31
        let gg = (best >> 5) & 31
        let bb = best & 31

        // Convert bucket centre back to 0..1 floats
        let r = (Float(rr) * 8.0 + 4.0) / 255.0
        let g = (Float(gg) * 8.0 + 4.0) / 255.0
        let b = (Float(bb) * 8.0 + 4.0) / 255.0
        return (r, g, b)
    }

    // MARK: - Apply mask

    private static func applyMask(_ mask: [UInt8], maskW: Int, maskH: Int, to image: UIImage) -> UIImage? {
        guard let cg = image.cgImage else { return nil }

        let w = cg.width
        let h = cg.height

        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * w
        let bitsPerComponent = 8
        let colorSpace = cg.colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)!

        guard let ctx = CGContext(
            data: nil,
            width: w,
            height: h,
            bitsPerComponent: bitsPerComponent,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let data = ctx.data else { return nil }
        let ptr = data.bindMemory(to: UInt8.self, capacity: w * h * bytesPerPixel)

        for y in 0..<h {
            let my = min(maskH - 1, max(0, Int(Float(y) * Float(maskH) / Float(h))))
            for x in 0..<w {
                let mx = min(maskW - 1, max(0, Int(Float(x) * Float(maskW) / Float(w))))
                let m = mask[my * maskW + mx] // 0 or 255

                let i = y * bytesPerRow + x * 4
                if m == 0 {
                    ptr[i + 3] = 0
                }
            }
        }

        guard let outCG = ctx.makeImage() else { return nil }
        return UIImage(cgImage: outCG, scale: image.scale, orientation: image.imageOrientation)
    }

    private static func colourDistance(_ r1: Float, _ g1: Float, _ b1: Float,
                                       _ r2: Float, _ g2: Float, _ b2: Float) -> Float {
        let dr = r1 - r2
        let dg = g1 - g2
        let db = b1 - b2
        return sqrt((dr * dr * 0.50) + (dg * dg * 0.30) + (db * db * 0.20))
    }
}

// MARK: - UIImage resize helper

private extension UIImage {
    func resizedKeepingAspect(maxDimension: CGFloat) -> UIImage? {
        let w = size.width
        let h = size.height
        guard w > 0, h > 0 else { return nil }

        let maxSide = max(w, h)
        if maxSide <= maxDimension { return self }

        let scale = maxDimension / maxSide
        let newSize = CGSize(width: w * scale, height: h * scale)

        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(origin: .zero, size: newSize))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}

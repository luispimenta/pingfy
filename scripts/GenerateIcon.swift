import AppKit

// Compile with Sources/Pingfy/PingfyMark.swift and pass a .iconset directory.
@main
enum GenerateIcon {
    static func main() throws {
        guard CommandLine.arguments.count == 2 else {
            fputs("Usage: GenerateIcon OUTPUT.iconset\n", stderr)
            exit(EXIT_FAILURE)
        }
        let iconset = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
        for size in [16, 32, 128, 256, 512] {
            try write(size: size, to: iconset.appendingPathComponent("icon_\(size)x\(size).png"))
            try write(size: size * 2, to: iconset.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
        }
    }

    private static func write(size: Int, to url: URL) throws {
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                                bytesPerRow: 0, space: colorSpace,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
        let tile = CGRect(x: 100, y: 100, width: 824, height: 824)
        let outline = CGPath(roundedRect: tile, cornerWidth: 188, cornerHeight: 188, transform: nil)

        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: -12), blur: 35,
                          color: CGColor(gray: 0, alpha: 0.24))
        context.setFillColor(CGColor(srgbRed: 0.01, green: 0.27, blue: 0.30, alpha: 1))
        context.addPath(outline)
        context.fillPath()
        context.restoreGState()

        context.saveGState()
        context.addPath(outline)
        context.clip()
        let colors = [
            CGColor(srgbRed: 0.02, green: 0.24, blue: 0.29, alpha: 1),
            CGColor(srgbRed: 0.10, green: 0.56, blue: 0.50, alpha: 1),
        ] as CFArray
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: nil)!
        context.drawLinearGradient(gradient, start: CGPoint(x: 320, y: 100),
                                   end: CGPoint(x: 704, y: 924),
                                   options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        context.restoreGState()

        context.setStrokeColor(CGColor(gray: 1, alpha: 0.18))
        context.setLineWidth(4)
        context.addPath(outline)
        context.strokePath()
        PingfyMark.draw(in: CGRect(x: 199, y: 199, width: 626, height: 626), context: context,
                        color: CGColor(srgbRed: 0.86, green: 1, blue: 0.96, alpha: 1))

        let bitmap = NSBitmapImageRep(cgImage: context.makeImage()!)
        try bitmap.representation(using: .png, properties: [:])!.write(to: url)
    }
}

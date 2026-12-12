import CoreGraphics

enum PingfyMark {
    static func draw(in rect: CGRect, context: CGContext, color: CGColor) {
        context.saveGState()
        defer { context.restoreGState() }
        context.translateBy(x: rect.minX, y: rect.minY)
        context.scaleBy(x: rect.width / 100, y: rect.height / 100)
        context.setStrokeColor(color)
        context.setFillColor(color)
        context.setLineWidth(7)
        context.setLineJoin(.round)
        context.setLineCap(.round)

        context.move(to: CGPoint(x: 10, y: 48))
        context.addLine(to: CGPoint(x: 23, y: 48))
        context.addLine(to: CGPoint(x: 29, y: 36))
        context.addLine(to: CGPoint(x: 43, y: 76))
        context.addLine(to: CGPoint(x: 53, y: 24))
        context.addLine(to: CGPoint(x: 64, y: 58))
        context.addLine(to: CGPoint(x: 72, y: 43))
        context.addLine(to: CGPoint(x: 81, y: 48))
        context.addLine(to: CGPoint(x: 90, y: 48))
        context.strokePath()

        context.fillEllipse(in: CGRect(x: 4.5, y: 42.5, width: 11, height: 11))
        context.fillEllipse(in: CGRect(x: 84.5, y: 42.5, width: 11, height: 11))
    }
}

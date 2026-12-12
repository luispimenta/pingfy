import AppKit

@MainActor
final class ResultPanel: NSPanel {
    private let text = NSTextField(wrappingLabelWithString: "")
    private let horizontalPadding: CGFloat = 12
    private let verticalPadding: CGFloat = 8

    init() {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered, defer: true)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        ignoresMouseEvents = true
        hidesOnDeactivate = false
        level = .popUpMenu
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        isExcludedFromWindowsMenu = true

        let background = NSVisualEffectView()
        background.material = .popover
        background.state = .active
        background.wantsLayer = true
        background.layer?.cornerRadius = 8
        background.layer?.masksToBounds = true
        contentView = background

        text.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        text.lineBreakMode = .byCharWrapping
        text.translatesAutoresizingMaskIntoConstraints = false
        background.addSubview(text)
        NSLayoutConstraint.activate([
            text.leadingAnchor.constraint(equalTo: background.leadingAnchor, constant: horizontalPadding),
            text.trailingAnchor.constraint(equalTo: background.trailingAnchor, constant: -horizontalPadding),
            text.topAnchor.constraint(equalTo: background.topAnchor, constant: verticalPadding),
            text.bottomAnchor.constraint(equalTo: background.bottomAnchor, constant: -verticalPadding),
        ])
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    func show(_ line: String, below anchor: NSRect) {
        let anchorCenter = NSPoint(x: anchor.midX, y: anchor.midY)
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(anchorCenter) }),
              let font = text.font else { return }
        let visible = screen.visibleFrame
        let maxTextWidth = max(100, min(640, visible.width - horizontalPadding * 2 - 12))
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineBreakMode = .byCharWrapping
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .paragraphStyle: paragraph]
        let output = line as NSString
        let textWidth = min(maxTextWidth, ceil(output.size(withAttributes: attributes).width) + 4)
        let textBounds = output.boundingRect(
            with: NSSize(width: textWidth, height: CGFloat.greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: attributes
        )
        text.preferredMaxLayoutWidth = textWidth
        text.stringValue = line
        let lineHeight = font.ascender - font.descender + font.leading
        let height = ceil(max(textBounds.height, lineHeight)) + verticalPadding * 2
        let width = textWidth + horizontalPadding * 2
        let x = min(max(anchor.midX - width / 2, visible.minX + 6), visible.maxX - width - 6)
        let y = min(anchor.minY, visible.maxY) - height - 5

        setFrame(NSRect(x: x, y: y, width: width, height: height), display: true)
        if !isVisible {
            orderFrontRegardless()
        }
    }
}

import AppKit
import ServiceManagement

@MainActor
final class SettingsViewController: NSViewController, NSTextFieldDelegate {
    var onSubmit: ((String) -> Void)?
    var onToggleLogin: ((Bool) -> Void)?
    var onOpenLoginSettings: (() -> Void)?

    private let targetField = NSTextField()
    private let targetError = NSTextField(wrappingLabelWithString: "")
    private let loginToggle = NSButton(checkboxWithTitle: "Iniciar ao entrar no macOS", target: nil, action: nil)
    private let loginMessage = NSTextField(wrappingLabelWithString: "")
    private let loginSettings = NSButton(title: "Abrir Ajustes do Sistema", target: nil, action: nil)
    private lazy var layout = NSStackView(views: [])

    override func loadView() {
        let title = NSTextField(labelWithString: "Endereço para ping")
        title.font = .systemFont(ofSize: 14, weight: .semibold)
        targetField.placeholderString = "8.8.8.8 ou exemplo.com"
        targetField.setAccessibilityLabel(title.stringValue)
        targetField.cell?.sendsActionOnEndEditing = false
        targetField.target = self
        targetField.action = #selector(submit)
        targetField.delegate = self

        targetError.stringValue = "Digite um IP ou nome de host válido."
        targetError.textColor = .systemRed
        targetError.font = .systemFont(ofSize: 11)
        targetError.isHidden = true

        loginToggle.target = self
        loginToggle.action = #selector(changeLoginItem)
        loginMessage.textColor = .secondaryLabelColor
        loginMessage.font = .systemFont(ofSize: 11)
        loginMessage.setContentCompressionResistancePriority(.required, for: .vertical)
        loginMessage.isHidden = true
        loginSettings.target = self
        loginSettings.action = #selector(openLoginSettings)
        loginSettings.controlSize = .small
        loginSettings.isHidden = true

        let quit = NSButton(title: "Sair do Pingfy", target: NSApp, action: #selector(NSApplication.terminate(_:)))
        let confirm = NSButton(title: "OK", target: self, action: #selector(submit))
        confirm.keyEquivalent = "\r"
        let actions = NSStackView(views: [quit, NSView(), confirm])
        actions.distribution = .fill
        confirm.widthAnchor.constraint(greaterThanOrEqualToConstant: 65).isActive = true
        let separator = NSBox()
        separator.boxType = .separator

        layout.orientation = .vertical
        layout.alignment = .leading
        layout.spacing = 8
        for element in [title, targetField, targetError, separator, loginToggle,
                        loginMessage, loginSettings, actions] {
            layout.addArrangedSubview(element)
        }
        layout.setCustomSpacing(12, after: loginSettings)
        layout.translatesAutoresizingMaskIntoConstraints = false

        view = NSView()
        view.addSubview(layout)
        let width = layout.widthAnchor.constraint(equalToConstant: 292)
        NSLayoutConstraint.activate([
            width,
            layout.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            layout.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            layout.topAnchor.constraint(equalTo: view.topAnchor, constant: 16),
            layout.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -16),
        ])
        for element in [targetField, targetError, separator, loginMessage, actions] {
            element.widthAnchor.constraint(equalTo: layout.widthAnchor).isActive = true
        }
        targetField.nextKeyView = loginToggle
        loginToggle.nextKeyView = confirm
        confirm.nextKeyView = quit
        quit.nextKeyView = targetField
    }

    func prepare(target: String) {
        _ = view
        targetField.stringValue = target
        targetError.isHidden = true
        resize()
    }

    func focusTarget() {
        targetField.selectText(nil)
    }

    func showTargetError() {
        targetError.isHidden = false
        resize()
        focusTarget()
    }

    func controlTextDidChange(_ notification: Notification) {
        if !targetError.isHidden {
            targetError.isHidden = true
            resize()
        }
    }

    func updateLoginStatus(_ status: SMAppService.Status) {
        loginToggle.state = status == .enabled || status == .requiresApproval ? .on : .off
        loginMessage.stringValue = "Permita que o Pingfy seja iniciado nos Ajustes do Sistema."
        loginMessage.isHidden = status != .requiresApproval
        loginSettings.isHidden = status != .requiresApproval
        resize()
    }

    func showLoginError(_ message: String) {
        loginMessage.stringValue = message
        loginMessage.isHidden = false
        loginSettings.isHidden = false
        resize()
    }

    @objc private func changeLoginItem() {
        onToggleLogin?(loginToggle.state == .on)
    }

    @objc private func openLoginSettings() {
        onOpenLoginSettings?()
    }

    @objc private func submit() {
        onSubmit?(targetField.stringValue)
    }

    private func resize() {
        view.layoutSubtreeIfNeeded()
        preferredContentSize = view.fittingSize
    }
}

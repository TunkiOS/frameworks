import AppKit
import ToneKitPrivate
import ToneLibrary

private extension ToneFiles {
    /// The files of ToneLibrary's tones, found beside its usual ringtone.
    static func inToneLibrary() -> ToneFiles {
        guard let ringtone = TLToneManager.shared().filePath(forToneIdentifier: "<default>") else { return ToneFiles() }
        let ringtones = URL(fileURLWithPath: ringtone).deletingLastPathComponent(), alerts = ringtones.deletingLastPathComponent().appendingPathComponent("AlertTones")
        func files(_ folder: URL) -> [String] { (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] }
        return ToneFiles(ringtones: files(ringtones), newAlerts: files(alerts.appendingPathComponent("EncoreInfinitum")),
                         modernAlerts: files(alerts.appendingPathComponent("Modern")), classicAlerts: files(alerts.appendingPathComponent("Classic")))
    }
}

/// The pop-up button of a picker, and what it offers.
private final class ToneButton {
    var choice: ToneChoice {
        didSet {
            // The menu stays as it is while a person picks from it.
            if choice.rows != oldValue.rows { show() } else { mark() }
        }
    }
    let button = NSPopUpButton(frame: NSRect(x: 0, y: 0, width: 200, height: 24), pullsDown: false)
    private let picked: (String) -> Void

    init(_ choice: ToneChoice, picked: @escaping (String) -> Void) {
        (self.choice, self.picked) = (choice, picked)
        button.autoenablesItems = false
        show()
    }

    private func show() {
        let menu = NSMenu()
        choice.rows.forEach { menu.addItem(item($0)) }
        button.menu = menu
        mark()
    }
    private func mark() {
        let place = choice.selectedPlace
        button.select(place.map { button.item(at: $0.row) } ?? nil)
        for (row, item) in button.itemArray.enumerated() {
            for (classic, item) in (item.submenu?.items ?? []).enumerated() { item.state = place == .init(row: row, classic: classic) ? .on : .off }
        }
    }

    private func item(_ row: ToneChoice.Row) -> NSMenuItem {
        switch row {
        case .separator: return .separator()
        case .heading(let title):
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.isEnabled = false
            return item
        case .tone(let tone, let title):
            let item = NSMenuItem(title: title, action: #selector(pick), keyEquivalent: "")
            item.target = self
            item.representedObject = tone.identifier
            return item
        case .classics(let rows):
            let item = NSMenuItem(title: "Classic", action: nil, keyEquivalent: ""), menu = NSMenu(title: "Classic")
            menu.autoenablesItems = false
            rows.forEach { menu.addItem(self.item($0)) }
            item.submenu = menu
            return item
        }
    }
    @objc private func pick(_ item: NSMenuItem) {
        if let identifier = item.representedObject as? String { picked(identifier) }
    }
}

@objc @implementation
extension TKTonePickerViewController {
    let alertType: Int
    let style: TKTonePickerStyle
    var topic: String?
    weak var delegate: (any TKTonePickerViewControllerDelegate)?

    private final var picker: ToneButton!
    private final var preview: TLAlert?

    @objc(initWithAlertType:style:)
    init(alertType: Int, style: TKTonePickerStyle) {
        (self.alertType, self.style) = (alertType, style)
        super.init(nibName: nil, bundle: nil)
        prepare()
    }
    public override init(nibName: NSNib.Name?, bundle: Bundle?) {
        (alertType, style) = (0, .list)
        super.init(nibName: nibName, bundle: bundle)
        prepare()
    }
    public required init?(coder: NSCoder) {
        (alertType, style) = (0, .list)
        super.init(coder: coder)
        prepare()
    }
    private final func prepare() {
        let manager = TLToneManager.shared(), usual = TLAlertType(rawValue: alertType).flatMap { manager.defaultToneIdentifier(for: $0) }
        let choice = ToneChoice(lists: ToneLists(type: alertType, files: .inToneLibrary()), usualTone: usual) { identifier in
            let manager = TLToneManager.shared()
            return manager.tone(withIdentifierIsValid: identifier) ? manager.name(forToneIdentifier: identifier) : nil
        }
        picker = ToneButton(choice) { [weak self] in self?.pick($0) }
    }

    var showsDefault: Bool {
        get { picker.choice.showsDefault }
        set { picker.choice.showsDefault = newValue }
    }
    var defaultToneIdentifier: String! {
        get { picker.choice.defaultTone }
        set { picker.choice.defaultTone = newValue }
    }
    var showsNone: Bool {
        get { picker.choice.showsNone }
        set { picker.choice.showsNone = newValue }
    }
    @objc(noneAtTop) var isNoneAtTop: Bool {
        @objc(isNoneAtTop) get { picker.choice.noneAtTop }
        @objc(setNoneAtTop:) set { picker.choice.noneAtTop = newValue }
    }
    var selectedToneIdentifier: String? {
        get { picker.choice.selection }
        set {
            if picker.choice.select(newValue) { delegate?.tonePickerViewController?(self, selectedToneWithIdentifier: selectedToneIdentifier) }
        }
    }
    var tonePickerResponder: NSResponder { picker.button }

    private final func pick(_ identifier: String) {
        picker.choice.pick(identifier)
        play(identifier)
        delegate?.tonePickerViewController?(self, selectedToneWithIdentifier: identifier)
    }
    private final func play(_ identifier: String) {
        stopTonePreview()
        let configuration = TLAlertConfiguration(type: TLAlertType(rawValue: alertType) ?? .none)
        configuration.toneIdentifier = identifier
        configuration.isForPreview = true
        configuration.shouldRepeat = false
        preview = TLAlert.alert(with: configuration)
        preview?.play()
    }
    func stopTonePreview() {
        preview?.stop()
        preview = nil
    }

    public override func loadView() {
        let view = NSView(frame: picker.button.frame), button = picker.button
        button.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(button)
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor), button.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            button.topAnchor.constraint(equalTo: view.topAnchor), button.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        self.view = view
    }
    public override func viewWillDisappear() {
        super.viewWillDisappear()
        stopTonePreview()
    }
}

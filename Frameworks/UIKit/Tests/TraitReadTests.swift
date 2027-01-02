import UIKit

private struct Theme: UITraitDefinition {
    static let defaultValue = "plain"
    static let affectsColorAppearance = true
}
private struct Count: UITraitDefinition { static let defaultValue = 0 }

private final class Reader: UIView {
    var name = "", layout: ((Reader) -> Void)?, drawing: ((Reader) -> Void)?, constraining: ((Reader) -> Void)?
    nonisolated(unsafe) static var log: [String] = []
    static func take() -> [String] { defer { log = [] }; return log.sorted() }
    override func layoutSubviews() {
        super.layoutSubviews()
        layout?(self)
        Self.log.append("laid \(name)")
    }
    override func updateConstraints() {
        constraining?(self)
        super.updateConstraints()
        Self.log.append("constrained \(name)")
    }
}

private final class Drawer: UIView {
    nonisolated(unsafe) static var drawn = 0
    override func draw(_ rect: CGRect) {
        _ = traitCollection[Count.self]
        Self.drawn += 1
    }
}

/// Notes the style that is current in each of a view's own methods.
private final class Noter: UIView {
    nonisolated(unsafe) static var log: [String] = []
    static func note(_ name: String) { log.append("\(name) \(UITraitCollection.current.userInterfaceStyle == .dark ? "dark" : "light")") }
    static func take() -> String { defer { log = [] }; return log.joined(separator: ", ") }
    override func layoutSubviews() { super.layoutSubviews(); Self.note("layout") }
    override func updateConstraints() { super.updateConstraints(); Self.note("constraints") }
    override func tintColorDidChange() { super.tintColorDidChange(); Self.note("tint") }
    override func layerWillDraw(_ layer: CALayer) { super.layerWillDraw(layer) }
    override func draw(_ rect: CGRect) {
        Self.note("draw")
        UIColor { $0.userInterfaceStyle == .dark ? .white : .black }.setFill()
        UIRectFill(rect)
    }
}

private final class NotingController: UIViewController {
    override func loadView() { Noter.note("load"); view = UIView() }
    override func viewDidLoad() { super.viewDidLoad(); Noter.note("loaded") }
    override func viewWillLayoutSubviews() { Noter.note("will lay out") }
    override func viewDidLayoutSubviews() { Noter.note("laid out") }
}

// What a view does again when a trait changes that it read, and the traits that are current in its own code. The answers were read on
// Mac Catalyst 27.0, in a program with a window.
@MainActor func runTraitReadTests() {
    let (window, host) = makeWindow()
    window.overrideUserInterfaceStyle = .light
    let root = UIView(frame: host.bounds)
    host.addSubview(root)
    func reader(_ name: String, _ layout: ((Reader) -> Void)? = nil) -> Reader {
        let view = Reader(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        (view.name, view.layout) = (name, layout)
        root.addSubview(view)
        return view
    }
    _ = reader("none")
    let count = reader("count") { _ = $0.traitCollection[Count.self] }
    _ = reader("theme") { _ = $0.traitCollection[Theme.self] }
    _ = reader("style") { _ = $0.traitCollection.userInterfaceStyle }
    _ = reader("size") { _ = $0.traitCollection.preferredContentSizeCategory }
    _ = reader("current") { _ in _ = UITraitCollection.current.userInterfaceStyle }
    _ = reader("color") { _ in _ = UIColor.label.cgColor }
    _ = reader("above") { _ = $0.superview?.traitCollection[Count.self] }
    _ = reader("equal") { _ = $0.traitCollection == UITraitCollection() }
    let constrained = reader("constrained")
    constrained.constraining = { _ = $0.traitCollection[Count.self] }
    constrained.addConstraint(constrained.widthAnchor.constraint(equalToConstant: 40))
    let drawer = Drawer(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    root.addSubview(drawer)
    window.layoutIfNeeded()
    drawer.layer.displayIfNeeded()
    _ = Reader.take()
    func expect(_ name: String, _ expected: [String], _ change: () -> Void) {
        change()
        let early = Reader.take()
        window.layoutIfNeeded()
        let got = Reader.take().filter { $0 != "laid constrained" }
        check(early.isEmpty && got == expected.sorted(), "QUIRK: \(name) does \(early) at once, then \(got)")
    }
    let drawn = Drawer.drawn
    expect("a number", ["constrained constrained", "laid above", "laid count"]) { root.traitOverrides[Count.self] = 1 }
    drawer.layer.displayIfNeeded()
    check(Drawer.drawn == drawn + 1, "it is drawn again too")
    expect("the same number", []) { root.traitOverrides[Count.self] = 1 }
    expect("a theme", ["laid theme"]) { root.traitOverrides[Theme.self] = "red" }
    expect("a style", ["laid color", "laid current", "laid style"]) { root.traitOverrides.userInterfaceStyle = .dark }
    expect("a text size", ["laid size"]) { root.traitOverrides.preferredContentSizeCategory = .accessibilityLarge }
    drawer.layer.displayIfNeeded()
    expect("the view's own number", ["laid count"]) { count.traitOverrides[Count.self] = 7 }
    count.layout = nil
    expect("one it has stopped reading, once,", ["laid count"]) { count.traitOverrides[Count.self] = 8 }
    expect("and twice,", []) { count.traitOverrides[Count.self] = 9 }

    // A color that depends on a trait of the program's own.
    let themed = UIView()
    themed.backgroundColor = UIColor { $0[Theme.self] == "blue" ? .blue : .red }
    root.addSubview(themed)
    window.layoutIfNeeded()
    root.traitOverrides[Theme.self] = "blue"
    window.layoutIfNeeded()
    check(themed.layer.backgroundColor == UIColor.blue.cgColor, "a background follows a trait that affects colors: \(themed.layer.backgroundColor.debugDescription)")

    // The current traits.
    let dark = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 40)), noter = Noter(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    dark.overrideUserInterfaceStyle = .dark
    host.addSubview(dark)
    dark.addSubview(noter)
    window.layoutIfNeeded()
    _ = Noter.take()
    let outside = UITraitCollection.current.userInterfaceStyle
    noter.setNeedsUpdateConstraints()
    noter.setNeedsLayout()
    window.layoutIfNeeded()
    noter.layer.displayIfNeeded()
    noter.tintColor = .red
    let noted = Noter.take()
    check(noted == "constraints dark, layout dark, draw dark, tint dark", "QUIRK: the current traits are the view's own: \(noted)")
    check(UITraitCollection.current.userInterfaceStyle == outside, "and not after it")
    let image = UIGraphicsImageRenderer(bounds: noter.bounds).image { noter.layer.render(in: $0.cgContext) }
    let bytes = image.cgImage?.dataProvider?.data as Data? ?? Data()
    check(bytes.count > 3 && bytes.prefix(4).allSatisfy { $0 == 255 }, "a dynamic color is drawn in the view's style: \(bytes.prefix(4).map { $0 })")
    _ = Noter.take()
    let controller = NotingController()
    controller.overrideUserInterfaceStyle = .dark
    controller.updateTraitsIfNeeded()
    _ = controller.view
    let loaded = Noter.take()
    check(loaded == "load dark, loaded dark", "QUIRK: a controller loads its view in its own: \(loaded)")
    host.addSubview(controller.view)
    window.layoutIfNeeded()
    let laid = Noter.take()
    check(laid == "will lay out dark, laid out dark", "and lays it out so: \(laid)")
    window.isHidden = true
}

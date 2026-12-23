#if os(macOS)
import AppKitPrivate
import Foundation

@objc @implementation
extension NSVisualEffectView {
    private var effectMaterial = NSVisualEffectView.Material(rawValue: 0)!
    private var effectBlending = NSVisualEffectView.BlendingMode.behindWindow
    private var effectState = NSVisualEffectView.State.followsWindowActiveState
    private var effectEmphasized = false
    private var effectMask: NSImage?

    /// Makes a visual effect view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedEffectState(coder)
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }

    // QUIRK: a new view reports material 0 (the "appearance based" constant), behind-window blending and the follows-window state, and its interior background style is normal for every material and appearance. Observed by reading each property of a new view and of one set to each material on macOS 27.0.1; pinned by VisualEffectTests.
    @objc var material: NSVisualEffectView.Material {
        get { effectMaterial }
        set { effectMaterial = newValue; needsDisplay = true }
    }
    @objc var blendingMode: NSVisualEffectView.BlendingMode {
        get { effectBlending }
        set { effectBlending = newValue }
    }
    @objc var state: NSVisualEffectView.State {
        get { effectState }
        set { effectState = newValue }
    }
    @objc(emphasized) var isEmphasized: Bool {
        @objc(isEmphasized) get { effectEmphasized }
        set { effectEmphasized = newValue }
    }
    @objc var maskImage: NSImage? {
        get { effectMask }
        set { effectMask = newValue }
    }
    @objc var interiorBackgroundStyle: NSView.BackgroundStyle { .normal }

    @objc public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        needsDisplay = true
    }

    @objc(viewWillMoveToWindow:) public override func viewWillMove(toWindow newWindow: NSWindow?) {
        super.viewWillMove(toWindow: newWindow)
    }

    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        let dark = effectiveAppearance.bestMatchFromAppearances(withNames: [.aqua, .darkAqua]) == .darkAqua
        NSColor(white: CGFloat(VisualEffectFill.white(material: Int(effectMaterial.rawValue), dark: dark)), alpha: 1).setFill()
        bounds.fill()
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeVisualEffectViewState(coder)
    }
}
#endif

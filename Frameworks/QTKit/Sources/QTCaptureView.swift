import AppKit
import CoreImage
import CoreVideo
import QTKitPrivate

/// The pictures that a view or a layer shows of a session, through a preview output of its own
/// that the session doesn't list.
final class CapturePreview {
    let output = QTCaptureVideoPreviewOutput()
    private(set) var session: QTCaptureSession?
    /// The picture to show now.
    private(set) var picture: CVPixelBuffer?
    /// The connection asked for. Without one, or once it is gone, it is the first.
    private weak var chosen: QTCaptureConnection?
    private let lock = NSLock()
    /// The picture that waits for the main thread, and whose it is.
    private var latest: (picture: CVPixelBuffer, connection: QTCaptureConnection)?
    /// Told on the main thread that there is another picture.
    var didChange: (() -> Void)?

    static let context = CIContext(options: [.cacheIntermediates: false])

    init() {
        output.show = { [weak self] picture, connection in self?.receive(picture, connection) }
    }

    deinit { session.map { $0.model.remove(output.model!) } }

    func setSession(_ session: QTCaptureSession?) {
        guard session !== self.session else { return }
        self.session?.model.remove(output.model!)
        (self.session, picture, chosen) = (session, nil, nil)
        // It takes one, as the output is in no session now.
        try? session?.model.add(output.model!)
        didChange?()
    }

    var connections: [QTCaptureConnection] { output.connections() as? [QTCaptureConnection] ?? [] }

    var connection: QTCaptureConnection? {
        get { connections.first { $0 === chosen } ?? connections.first }
        set {
            chosen = newValue
            picture = nil
            didChange?()
        }
    }

    private func receive(_ picture: CVPixelBuffer, _ connection: QTCaptureConnection) {
        let isWaited = lock.withLock {
            defer { latest = (picture, connection) }
            return latest != nil
        }
        guard !isWaited else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, let latest = self.lock.withLock({ defer { self.latest = nil }; return self.latest }) else { return }
            // One that comes from the connection or the session of before isn't shown any more.
            guard latest.connection === self.connection else { return }
            self.picture = latest.picture
            self.didChange?()
        }
    }
}

/// The names of what nib files have of a capture view, found in those of Apple's samples.
private enum CaptureViewKey {
    static let fillColor = "kQTCaptureViewCoderFillColor"
    static let preservesAspectRatio = "kQTCaptureViewCoderPreservesAspectRatio"
}

/// A view that shows what a session captures.
@objc @implementation
extension QTCaptureView {
    @nonobjc fileprivate final let preview = CapturePreview()
    @nonobjc fileprivate final var storedFillColor: NSColor? = .black
    @nonobjc fileprivate final var keepsShape = true
    @nonobjc fileprivate final let storedDelegate = CaptureDelegate()

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        preview.didChange = { [weak self] in self?.needsDisplay = true }
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        preview.didChange = { [weak self] in self?.needsDisplay = true }
        guard coder.allowsKeyedCoding else { return }
        if coder.containsValue(forKey: CaptureViewKey.fillColor) { storedFillColor = coder.decodeObject(of: NSColor.self, forKey: CaptureViewKey.fillColor) }
        if coder.containsValue(forKey: CaptureViewKey.preservesAspectRatio) { keepsShape = coder.decodeBool(forKey: CaptureViewKey.preservesAspectRatio) }
    }

    @objc(encodeWithCoder:)
    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        guard coder.allowsKeyedCoding else { return }
        coder.encode(storedFillColor, forKey: CaptureViewKey.fillColor)
        coder.encode(keepsShape, forKey: CaptureViewKey.preservesAspectRatio)
    }

    // MARK: What is shown

    /// The session whose pictures it shows.
    func captureSession() -> QTCaptureSession? { preview.session }

    @objc(setCaptureSession:)
    func setCaptureSession(_ captureSession: QTCaptureSession?) { preview.setSession(captureSession) }

    /// The connections it can show, one for each of the session's sources of pictures.
    func availableVideoPreviewConnections() -> [Any] { preview.connections }

    /// The one it shows, which is the first unless another was chosen.
    func videoPreviewConnection() -> QTCaptureConnection? { preview.connection }

    /// Shows another. An exception is raised for one that isn't available.
    @objc(setVideoPreviewConnection:)
    func setVideoPreviewConnection(_ videoPreviewConnection: QTCaptureConnection) {
        guard preview.connections.contains(where: { $0 === videoPreviewConnection }) else {
            return refuseArgument("The view can only show one of its available connections")
        }
        preview.connection = videoPreviewConnection
    }

    // MARK: How it is shown

    /// What is around the pictures: black at first. Nil leaves what is behind the view.
    func fillColor() -> NSColor? { storedFillColor }

    @objc(setFillColor:)
    func setFill(_ fillColor: NSColor?) {
        storedFillColor = fillColor
        needsDisplay = true
    }

    /// Whether pictures keep their shape, as at first, or fill the view.
    func preservesAspectRatio() -> Bool { keepsShape }

    func setPreservesAspectRatio(_ preservesAspectRatio: Bool) {
        keepsShape = preservesAspectRatio
        needsDisplay = true
    }

    /// Where the pictures are. Subclasses can put them elsewhere.
    func previewBounds() -> NSRect {
        guard keepsShape, let size = pictureSize else { return bounds }
        let fit = MovieRect(x: bounds.minX, y: bounds.minY, width: bounds.width, height: bounds.height).fitting(size)
        return NSRect(x: fit.x, y: fit.y, width: fit.width, height: fit.height)
    }

    /// Who may change each picture. It isn't retained.
    func delegate() -> Any? { storedDelegate.object }

    func setDelegate(_ delegate: Any?) {
        storedDelegate.object = delegate as AnyObject?
        needsDisplay = true
    }

    // MARK: What an NSView does

    public override var isOpaque: Bool { (storedFillColor?.alphaComponent ?? 0) == 1 }

    public override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current else { return }
        if let color = storedFillColor {
            color.setFill()
            dirtyRect.intersection(bounds).fill(using: color.alphaComponent < 1 ? .sourceOver : .copy)
        }
        let frame = previewBounds()
        guard let picture = preview.picture, !frame.isEmpty else { return }
        let original = CIImage(cvPixelBuffer: picture)
        // The delegate can say with nil that the picture is right as it is.
        let changed = storedDelegate.responder(to: #selector(NSObject.view(_:willDisplay:)))?.view(self, willDisplay: original)
        guard let image = CapturePreview.context.createCGImage(changed ?? original, from: original.extent) else { return }
        context.saveGraphicsState()
        defer { context.restoreGraphicsState() }
        if isFlipped {
            context.cgContext.translateBy(x: 0, y: frame.minY + frame.maxY)
            context.cgContext.scaleBy(x: 1, y: -1)
        }
        context.cgContext.draw(image, in: frame)
    }
}

extension QTCaptureView {
    /// The size of the pictures, or that of the source until there is one.
    @nonobjc fileprivate final var pictureSize: MovieSize? {
        if let picture = preview.picture {
            return MovieSize(width: Double(CVPixelBufferGetWidth(picture)), height: Double(CVPixelBufferGetHeight(picture)))
        }
        guard case .pictures(let width, let height, _)? = preview.connection?.model?.format else { return nil }
        return MovieSize(width: Double(width), height: Double(height))
    }
}

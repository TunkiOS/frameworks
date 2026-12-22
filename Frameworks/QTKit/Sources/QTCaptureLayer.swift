import CoreImage
import QTKitPrivate
import QuartzCore

/// A layer whose contents are what a session captures.
@objc @implementation
extension QTCaptureLayer {
    @nonobjc fileprivate final var preview: CapturePreview?
    @nonobjc fileprivate final var copied: QTCaptureSession?

    public override init() { super.init() }

    /// A copy that Core Animation makes to show a moment of an animation. It knows the session,
    /// but has no pictures of its own from it.
    public override init(layer: Any) {
        super.init(layer: layer)
        copied = (layer as? QTCaptureLayer)?.session()
    }

    public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// A layer that shows what a session captures.
    @objc(layerWithSession:)
    class func layer(with session: QTCaptureSession) -> Any? { self.init(session: session) }

    @objc(initWithSession:)
    convenience init?(session: QTCaptureSession) {
        self.init()
        setSession(session)
    }

    /// Shows another session, or none.
    func setSession(_ session: QTCaptureSession?) {
        if preview == nil {
            let made = CapturePreview()
            made.didChange = { [weak self] in self?.showPicture() }
            preview = made
        }
        preview?.setSession(session)
    }

    /// The session it shows.
    func session() -> QTCaptureSession? { preview?.session ?? copied }
}

extension QTCaptureLayer {
    /// Makes the picture the contents, at once rather than fading to it.
    @nonobjc fileprivate final func showPicture() {
        let image = preview?.picture.map { CIImage(cvPixelBuffer: $0) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        contents = image.flatMap { CapturePreview.context.createCGImage($0, from: $0.extent) }
        CATransaction.commit()
    }
}

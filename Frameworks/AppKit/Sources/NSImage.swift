#if os(macOS)
import Foundation
import CoreGraphics
import ImageIO

// An image is a size, a list of representations, a template flag and an
// optional name in a registry. The registry keeps its images alive.
nonisolated(unsafe) private var namedImages: [String: NSImage] = [:]

@objc @implementation
extension NSImage {
    private var imageSize = NSSize.zero
    private var imageName: String?
    private var imageTemplate = false
    @nonobjc private var imageAlignmentRect: NSRect?
    private var imageDescription: String?
    private var imageReps: [NSImageRep] = []
    private var imageFlipped = false
    /// The bitmaps being drawn into, newest last; nil where there was nothing to draw into.
    @nonobjc private var focusStack: [NSBitmapImageRep?] = []

    /// Makes an image with no size and no representations.
    @objc override init() { super.init() }

    /// Makes an image of the size, with no representations.
    @objc(initWithSize:) init(size: NSSize) {
        super.init()
        imageSize = size
    }

    /// Reads "NSImageData" (image file bytes), else "NSReps" (representations,
    /// alone or in arrays), else the image named by "NSResourceName" or
    /// "NSName"; then "NSSize" when the archive has it.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        if let data = coder.decodeObject(forKey: "NSImageData") as? Data {
            imageReps = NSBitmapImageRep.imageReps(with: data)
        } else if let reps = coder.decodeObject(forKey: "NSReps") as? [Any] {
            for entry in reps {
                if let rep = entry as? NSImageRep { imageReps.append(rep) }
                if let group = entry as? [Any] { imageReps += group.compactMap { $0 as? NSImageRep } }
            }
        } else if let name = (coder.decodeObject(forKey: "NSResourceName") ?? coder.decodeObject(forKey: "NSName")) as? String,
                  let named = NSImage.imageNamed(NSImage.Name(rawValue: name)) {
            imageReps = named.representations
            imageSize = named.size
            imageTemplate = named.isTemplate
        }
        if coder.containsValue(forKey: "NSSize") {
            imageSize = coder.decodeSize(forKey: "NSSize")
        } else if imageSize == .zero, let first = imageReps.first {
            imageSize = first.size
        }
    }

    /// Writes "NSSize", "NSName" when the image has one, and "NSImageData", the image as a TIFF file.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(imageSize, forKey: "NSSize")
        if let imageName { coder.encode(imageName, forKey: "NSName") }
        if let data = tiffRepresentation { coder.encode(data, forKey: "NSImageData") }
    }

    /// Images can be read from archives that check classes.
    @objc class var supportsSecureCoding: Bool { true }

    /// The image registered under the name, else the system's image of that name, or nil.
    @objc(imageNamed:) class func imageNamed(_ name: NSImage.Name) -> NSImage? { namedImages[name.rawValue] ?? systemImage(named: name.rawValue) }

    /// Registers the image under the name. The name must not be held by another image; the old name is let go, and nil removes the image from the registry.
    /// QUIRK: an empty name is accepted and kept as the image's name, but looking it up gives nil, as a registry lookup of the empty name does not find it; observed on macOS 27.0.1, pinned by ImageTests.
    @objc(setName:) func setName(_ string: NSImage.Name?) -> Bool {
        let wanted = string?.rawValue
        if let wanted, let holder = namedImages[wanted], holder !== self { return false }
        if let old = imageName, namedImages[old] === self { namedImages[old] = nil }
        imageName = wanted
        if let wanted, !wanted.isEmpty { namedImages[wanted] = self }
        return true
    }

    /// The registered name.
    @objc(name) func name() -> NSImage.Name? { imageName.map { NSImage.Name(rawValue: $0) } }

    /// The size in points.
    @objc var size: NSSize {
        get { imageSize }
        set { imageSize = newValue }
    }

    /// The template flag.
    @objc(template) var isTemplate: Bool {
        @objc(isTemplate) get { imageTemplate }
        set { imageTemplate = newValue }
    }

    /// The alignment rectangle: the whole image until it is set.
    @objc var alignmentRect: NSRect {
        get { imageAlignmentRect ?? NSRect(origin: .zero, size: imageSize) }
        set { imageAlignmentRect = newValue }
    }

    /// The accessibility description.
    @objc var accessibilityDescription: String? {
        get { imageDescription }
        set { imageDescription = newValue }
    }

    /// The representations in the order they were added.
    @objc var representations: [NSImageRep] { imageReps }

    /// Adds a representation; an image with no size takes the first one's.
    /// QUIRK: adding the same representation twice keeps both, and removeRepresentation: takes out one; observed on macOS 27.0.1, pinned by ImageTests.
    @objc(addRepresentation:) func addRepresentation(_ imageRep: NSImageRep) {
        if imageSize == .zero && imageReps.isEmpty { imageSize = imageRep.size }
        imageReps.append(imageRep)
    }

    /// Removes one occurrence of the representation. The size stays.
    @objc(removeRepresentation:) func removeRepresentation(_ imageRep: NSImageRep) {
        if let index = imageReps.firstIndex(where: { $0 === imageRep }) { imageReps.remove(at: index) }
    }

    /// Whether there are representations or a size.
    @objc(valid) var isValid: Bool {
        @objc(isValid) get { !imageReps.isEmpty || imageSize != .zero }
    }

    /// Makes an image of a CoreGraphics image.
    @objc(initWithCGImage:size:) convenience init(cgImage: CGImage, size: NSSize) {
        let shown = size == .zero ? NSSize(width: cgImage.width, height: cgImage.height) : size
        self.init(size: shown)
        let rep = NSBitmapImageRep(cgImage: cgImage)
        rep.size = shown
        addRepresentation(rep)
    }

    /// Makes an image of the representations the registered class that reads the data makes, as large as the first.
    @objc(initWithData:) convenience init?(data: Data) {
        let reps = NSImage.representations(of: data)
        guard let first = reps.first else { return nil }
        self.init(size: first.size)
        for rep in reps { addRepresentation(rep) }
    }

    /// The representations of image file data, read by the first registered class that can.
    @nonobjc static func representations(of data: Data) -> [NSImageRep] {
        switch NSImageRep.class(for: data) {
        case let bitmap as NSBitmapImageRep.Type: return bitmap.imageReps(with: data)
        case is NSPDFImageRep.Type: return NSPDFImageRep(data: data).map { [$0] } ?? []
        case is NSPICTImageRep.Type: return NSPICTImageRep(data: data).map { [$0] } ?? []
        default: return []
        }
    }

    /// Makes an image of the file at the path.
    @objc(initWithContentsOfFile:) convenience init?(contentsOfFile fileName: String) {
        guard let data = FileManager.default.contents(atPath: fileName) else { return nil }
        self.init(data: data)
    }

    /// Makes an image of the file at the URL.
    @objc(initWithContentsOfURL:) convenience init?(contentsOf url: URL) {
        guard let data = try? Data(contentsOf: url) else { return nil }
        self.init(data: data)
    }

    /// The image as a TIFF file of its first bitmap.
    @objc(TIFFRepresentation) var tiffRepresentation: Data? {
        (imageReps.first { $0 is NSBitmapImageRep } as? NSBitmapImageRep)?.tiffRepresentation
    }

    // MARK: Drawing

    /// Whether the image is turned over in a flipped context.
    @objc(flipped) var isFlipped: Bool {
        @objc(isFlipped) get { imageFlipped }
        set { imageFlipped = newValue }
    }

    /// The representation with the most pixels.
    @nonobjc private final var bestRepresentation: NSImageRep? {
        var best: NSImageRep?
        for rep in imageReps where best == nil || rep.pixelsWide > best!.pixelsWide { best = rep }
        return best
    }

    /// Draws part of the image into the rectangle.
    @objc(drawInRect:fromRect:operation:fraction:)
    func draw(in rect: NSRect, from fromRect: NSRect, operation op: NSCompositingOperation, fraction delta: CGFloat) {
        draw(in: rect, from: fromRect, operation: op, fraction: delta, respectFlipped: false, hints: nil)
    }

    /// Draws part of the image at the point, at its size.
    @objc(drawAtPoint:fromRect:operation:fraction:)
    func draw(at point: NSPoint, from fromRect: NSRect, operation op: NSCompositingOperation, fraction delta: CGFloat) {
        let size = fromRect.width == 0 && fromRect.height == 0 ? imageSize : fromRect.size
        draw(in: NSRect(origin: point, size: size), from: fromRect, operation: op, fraction: delta, respectFlipped: false, hints: nil)
    }

    /// Draws part of the image into the rectangle, turned over as the context and the image ask.
    @objc(drawInRect:fromRect:operation:fraction:respectFlipped:hints:)
    func draw(in dstSpacePortionRect: NSRect, from srcSpacePortionRect: NSRect, operation op: NSCompositingOperation, fraction requestedAlpha: CGFloat, respectFlipped respectContextIsFlipped: Bool, hints: [String: Any]?) {
        guard let context = NSGraphicsContext.current, let rep = bestRepresentation else { return }
        let flip = respectContextIsFlipped ? context.isFlipped != imageFlipped : imageFlipped
        let size = imageSize == .zero ? rep.size : imageSize
        if let image = rep.cgImage(forProposedRect: nil, context: context, hints: hints) {
            if drawSliced(image, imageSize: size, in: dstSpacePortionRect, from: srcSpacePortionRect, operation: op,
                          fraction: requestedAlpha, flipped: flip, context: context) { return }
            drawImage(image, imageSize: size, in: dstSpacePortionRect, from: srcSpacePortionRect, operation: op,
                      fraction: requestedAlpha, flipped: flip, context: context)
        } else {
            _ = rep.draw(in: dstSpacePortionRect, from: srcSpacePortionRect, operation: op, fraction: requestedAlpha,
                         respectFlipped: flip, hints: hints)
        }
    }

    /// The CoreGraphics image of the representation with the most pixels.
    @objc(CGImageForProposedRect:context:hints:)
    func cgImage(forProposedRect proposedDestRect: UnsafeMutablePointer<NSRect>?, context referenceContext: NSGraphicsContext?, hints: [String: Any]?) -> CGImage? {
        bestRepresentation?.cgImage(forProposedRect: proposedDestRect, context: referenceContext, hints: hints)
    }

    /// Starts drawing into the image.
    @objc func lockFocus() { lockFocusFlipped(false) }

    /// Starts drawing into the image with the orientation.
    @objc(lockFocusFlipped:) func lockFocusFlipped(_ flipped: Bool) {
        NSGraphicsContext.saveGraphicsState()
        let width = Int(imageSize.width.rounded(.up)), height = Int(imageSize.height.rounded(.up))
        guard width > 0, height > 0,
              let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4,
                                         hasAlpha: true, isPlanar: false, colorSpaceName: NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace"),
                                         bytesPerRow: 0, bitsPerPixel: 0) else {
            focusStack.append(nil)
            NSGraphicsContext.current = nil
            return
        }
        rep.spaceOverride = CGColorSpace(name: CGColorSpace.sRGB)
        rep.isOpaque = false
        rep.size = imageSize
        guard let context = NSGraphicsContext(bitmapImageRep: rep) else {
            focusStack.append(nil)
            NSGraphicsContext.current = nil
            return
        }
        NSGraphicsContext.current = context
        // What the image already shows stays under the new drawing.
        draw(in: NSRect(origin: .zero, size: imageSize), from: .zero, operation: .sourceOver, fraction: 1)
        if flipped {
            let cg = context.cgContext
            cg.translateBy(x: 0, y: imageSize.height)
            cg.scaleBy(x: 1, y: -1)
            NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)
        }
        focusStack.append(rep)
    }

    /// A new image of the same size, representations, orientation and template flag, with no name.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSImage(size: imageSize)
        copy.imageReps = imageReps
        copy.imageTemplate = imageTemplate
        copy.imageFlipped = imageFlipped
        copy.imageAlignmentRect = imageAlignmentRect
        copy.imageDescription = imageDescription
        copyExtras(to: copy)
        return copy
    }

    /// Ends drawing into the image.
    @objc func unlockFocus() {
        guard !focusStack.isEmpty else { return }
        let drawn = focusStack.removeLast()
        NSGraphicsContext.current = nil
        NSGraphicsContext.restoreGraphicsState()
        if let drawn { imageReps = [drawn] }
    }
}
#endif

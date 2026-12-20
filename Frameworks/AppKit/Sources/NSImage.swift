#if os(macOS)
import Foundation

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

    /// Makes an image with no size and no representations.
    @objc override init() { super.init() }

    /// Makes an image of the size, with no representations.
    @objc(initWithSize:) init(size: NSSize) {
        super.init()
        imageSize = size
    }

    /// The image registered under the name, or nil.
    @objc(imageNamed:) class func imageNamed(_ name: NSImage.Name) -> NSImage? { namedImages[name.rawValue] }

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
}
#endif

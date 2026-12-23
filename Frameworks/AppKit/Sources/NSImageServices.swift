#if os(macOS)
import AppKitPrivate
import CoreGraphics
import Foundation
import ImageIO
import ObjectiveC

/// What an image keeps besides its size and representations.
final class ImageExtras {
    var backgroundColor = NSColor.clear
    var usesEPSOnResolutionMismatch = false
    var prefersColorMatch = true
    var matchesOnMultipleResolution = true
    var matchesOnlyOnBestFittingAxis = false
    weak var delegate: NSImageDelegate?
    var capInsets = NSEdgeInsets()
    var resizingMode = NSImage.ResizingMode.stretch
    var symbolConfiguration: NSImage.SymbolConfiguration?
    var isSymbol = false

    /// Another set of the same values.
    func copy() -> ImageExtras {
        let copy = ImageExtras()
        copy.backgroundColor = backgroundColor
        copy.usesEPSOnResolutionMismatch = usesEPSOnResolutionMismatch
        copy.prefersColorMatch = prefersColorMatch
        copy.matchesOnMultipleResolution = matchesOnMultipleResolution
        copy.matchesOnlyOnBestFittingAxis = matchesOnlyOnBestFittingAxis
        copy.delegate = delegate
        copy.capInsets = capInsets
        copy.resizingMode = resizingMode
        copy.symbolConfiguration = symbolConfiguration
        copy.isSymbol = isSymbol
        return copy
    }
}

nonisolated(unsafe) private var imageExtrasKey: UInt8 = 0

extension NSImage {
    /// The image's extras, made when first needed.
    @nonobjc final var extras: ImageExtras {
        if let extras = objc_getAssociatedObject(self, &imageExtrasKey) as? ImageExtras { return extras }
        let extras = ImageExtras()
        objc_setAssociatedObject(self, &imageExtrasKey, extras, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return extras
    }

    /// Gives a copy of the image the extras of this one.
    @nonobjc final func copyExtras(to copy: NSImage) {
        guard let extras = objc_getAssociatedObject(self, &imageExtrasKey) as? ImageExtras else { return }
        objc_setAssociatedObject(copy, &imageExtrasKey, extras.copy(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    /// The registered classes' lists, each entry once, in the order of the registry.
    @nonobjc static func registryList(_ list: (NSImageRep.Type) -> [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for case let cls as NSImageRep.Type in NSImageRep.registeredClasses {
            for entry in list(cls) where seen.insert(entry).inserted { result.append(entry) }
        }
        return result
    }

    /// The image drawn at the scale into a new Core Graphics image.
    @nonobjc final func renderedImage(scale: CGFloat) -> CGImage? {
        let wide = Int((size.width * scale).rounded(.up)), high = Int((size.height * scale).rounded(.up))
        guard wide > 0, high > 0,
              let context = CGContext(data: nil, width: wide, height: high, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.scaleBy(x: scale, y: scale)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        draw(in: NSRect(origin: .zero, size: size), from: .zero, operation: .copy, fraction: 1)
        NSGraphicsContext.restoreGraphicsState()
        return context.makeImage()
    }

    /// Draws the whole image with its cap insets kept at their size and the
    /// rest stretched or tiled, as the resizing mode says; false when there
    /// are no insets or only part of the image is drawn.
    @nonobjc final func drawSliced(_ image: CGImage, imageSize: NSSize, in destination: NSRect, from source: NSRect, operation: NSCompositingOperation,
                                   fraction: CGFloat, flipped: Bool, context: NSGraphicsContext) -> Bool {
        guard let extras = objc_getAssociatedObject(self, &imageExtrasKey) as? ImageExtras else { return false }
        let insets = extras.capInsets
        guard insets.top > 0 || insets.left > 0 || insets.bottom > 0 || insets.right > 0,
              source.isEmpty || source == NSRect(origin: .zero, size: imageSize), destination.size != imageSize else { return false }
        // Columns and rows in the image's points and in the destination's, bottom up.
        let sourceX = [0, insets.left, imageSize.width - insets.right, imageSize.width]
        let sourceY = [0, insets.bottom, imageSize.height - insets.top, imageSize.height]
        let targetX = [destination.minX, destination.minX + insets.left, destination.maxX - insets.right, destination.maxX]
        let targetY = [destination.minY, destination.minY + insets.bottom, destination.maxY - insets.top, destination.maxY]
        for row in 0..<3 {
            for column in 0..<3 {
                let part = NSRect(x: sourceX[column], y: sourceY[row], width: sourceX[column + 1] - sourceX[column], height: sourceY[row + 1] - sourceY[row])
                var target = NSRect(x: targetX[column], y: targetY[row], width: targetX[column + 1] - targetX[column], height: targetY[row + 1] - targetY[row])
                guard part.width > 0, part.height > 0, target.width > 0, target.height > 0 else { continue }
                if flipped { target.origin.y = destination.minY + destination.maxY - target.maxY }
                let tiled = extras.resizingMode == .tile && (row == 1 || column == 1)
                guard tiled else {
                    drawImage(image, imageSize: imageSize, in: target, from: part, operation: operation, fraction: fraction, flipped: flipped, context: context)
                    continue
                }
                let cg = context.cgContext
                cg.saveGState()
                cg.clip(to: target)
                var y = target.minY
                while y < target.maxY {
                    var x = target.minX
                    while x < target.maxX {
                        let tile = NSRect(x: x, y: y, width: column == 1 ? part.width : target.width, height: row == 1 ? part.height : target.height)
                        drawImage(image, imageSize: imageSize, in: tile, from: part, operation: operation, fraction: fraction, flipped: flipped, context: context)
                        x += tile.width
                    }
                    y += row == 1 ? part.height : target.height
                }
                cg.restoreGState()
            }
        }
        return true
    }

    /// An image of the symbol of the name in the bundle's catalog.
    @objc(_appKitImageWithSymbolName:bundle:variableValue:)
    class func _appKitImage(symbolName name: String, bundle: Bundle?, variableValue: Double) -> NSImage? {
        guard let resources = (bundle ?? .main).resourcePath,
              let picture = SymbolImages.provider.catalogSymbol(named: name, resources: resources, variableValue: variableValue) else { return nil }
        let image = NSImage(cgImage: picture.image, size: picture.size)
        image.isTemplate = true
        image.extras.isSymbol = true
        return image
    }

    /// Sets the configuration a symbol image was made with.
    @nonobjc final func setSymbolConfiguration(_ configuration: NSImage.SymbolConfiguration) {
        extras.symbolConfiguration = configuration.copy() as? NSImage.SymbolConfiguration
    }
}

@objc(NSImageServices) @implementation
extension NSImage {
    /// The color kept; clear until set.
    /// QUIRK: drawRepresentation:inRect: does not fill the rectangle with it; observed on macOS 27.0.1 drawing a clear bitmap with a blue background, pinned by ImageServicesTests.
    @objc var backgroundColor: NSColor {
        get { extras.backgroundColor }
        set { extras.backgroundColor = newValue.copy() as? NSColor ?? newValue }
    }

    /// Kept as set; no by default.
    @objc var usesEPSOnResolutionMismatch: Bool {
        get { extras.usesEPSOnResolutionMismatch }
        set { extras.usesEPSOnResolutionMismatch = newValue }
    }

    /// Kept as set; yes by default.
    @objc var prefersColorMatch: Bool {
        get { extras.prefersColorMatch }
        set { extras.prefersColorMatch = newValue }
    }

    /// Kept as set; yes by default.
    @objc var matchesOnMultipleResolution: Bool {
        get { extras.matchesOnMultipleResolution }
        set { extras.matchesOnMultipleResolution = newValue }
    }

    /// Kept as set; no by default.
    @objc var matchesOnlyOnBestFittingAxis: Bool {
        get { extras.matchesOnlyOnBestFittingAxis }
        set { extras.matchesOnlyOnBestFittingAxis = newValue }
    }

    /// Draws the representation into the rectangle and answers whether it drew.
    @objc(drawRepresentation:inRect:) func drawRepresentation(_ imageRep: NSImageRep, in rect: NSRect) -> Bool {
        imageRep.draw(in: rect)
    }

    /// Nothing is cached.
    @objc func recache() {}

    /// Adds each representation.
    @objc(addRepresentations:) func addRepresentations(_ imageReps: [NSImageRep]) {
        for rep in imageReps { addRepresentation(rep) }
    }

    /// The delegate, kept weakly.
    @objc weak var delegate: NSImageDelegate? {
        get { extras.delegate }
        set { extras.delegate = newValue }
    }

    /// The registered classes' uniform types.
    @objc class var imageTypes: [String] { registryList { $0.imageTypes } }

    /// The registered classes' uniform types.
    @objc class var imageUnfilteredTypes: [String] { registryList { $0.imageUnfilteredTypes } }

    /// Whether a registered class reads the pasteboard.
    @objc(canInitWithPasteboard:) class func canInit(with pasteboard: NSPasteboard) -> Bool {
        NSImageRep.canInit(with: pasteboard)
    }

    /// Draws the image into a bitmap the size of the test rectangle and looks for a pixel that is not clear.
    @objc(hitTestRect:withImageDestinationRect:context:hints:flipped:)
    func hitTest(_ testRectDestSpace: NSRect, withDestinationRect imageRectDestSpace: NSRect, context: NSGraphicsContext?, hints: [NSImageRep.HintKey: Any]?, flipped: Bool) -> Bool {
        let overlap = testRectDestSpace.intersection(imageRectDestSpace)
        guard !overlap.isEmpty else { return false }
        let wide = max(Int(overlap.width.rounded(.up)), 1), high = max(Int(overlap.height.rounded(.up)), 1)
        guard let probe = CGContext(data: nil, width: wide, height: high, bitsPerComponent: 8, bytesPerRow: wide,
                                    space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue) else { return false }
        probe.scaleBy(x: CGFloat(wide) / overlap.width, y: CGFloat(high) / overlap.height)
        probe.translateBy(x: -overlap.minX, y: -overlap.minY)
        if flipped {
            probe.translateBy(x: 0, y: imageRectDestSpace.minY + imageRectDestSpace.maxY)
            probe.scaleBy(x: 1, y: -1)
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: probe, flipped: false)
        draw(in: imageRectDestSpace, from: .zero, operation: .sourceOver, fraction: 1)
        NSGraphicsContext.restoreGraphicsState()
        guard let pixels = probe.data?.assumingMemoryBound(to: UInt8.self) else { return false }
        for index in 0..<(probe.bytesPerRow * high) where pixels[index] != 0 { return true }
        return false
    }

    /// The scale of the representation nearest the preferred one, or the preferred one when no representation has pixels.
    /// QUIRK: an image whose only bitmap is one pixel to a point answers 1 whatever is preferred, one of two pixels to a point 2, and one with no bitmap the preferred scale; observed on macOS 27.0.1, pinned by ImageServicesTests.
    @objc(recommendedLayerContentsScale:) func recommendedLayerContentsScale(_ preferredContentsScale: CGFloat) -> CGFloat {
        let scales = representations.compactMap { rep -> CGFloat? in
            guard rep.pixelsWide > 0, rep.size.width > 0 else { return nil }
            return CGFloat(rep.pixelsWide) / rep.size.width
        }
        guard !scales.isEmpty else { return preferredContentsScale }
        return scales.min { abs($0 - preferredContentsScale) < abs($1 - preferredContentsScale) }!
    }

    /// The image drawn at the scale, as a Core Graphics image; the image itself when it has nothing to draw.
    @objc(layerContentsForContentsScale:) func layerContents(forContentsScale layerContentsScale: CGFloat) -> Any {
        renderedImage(scale: max(layerContentsScale, 1)) ?? self
    }

    /// The insets kept; drawing keeps those edges at their size.
    @objc var capInsets: NSEdgeInsets {
        get { extras.capInsets }
        set { extras.capInsets = newValue }
    }

    /// Stretch or tile, kept as set.
    @objc var resizingMode: NSImage.ResizingMode {
        get { extras.resizingMode }
        set { extras.resizingMode = newValue }
    }

    /// The configuration a symbol was made with, else an empty one.
    @objc var symbolConfiguration: NSImage.SymbolConfiguration {
        (extras.symbolConfiguration?.copy() as? NSImage.SymbolConfiguration) ?? NSImage.SymbolConfiguration()
    }

    /// The image itself.
    /// QUIRK: an image of bitmaps answers itself, with no locale; observed on macOS 27.0.1, pinned by ImageServicesTests.
    @objc(imageWithLocale:) func withLocale(_ locale: Locale?) -> NSImage { self }

    /// No locale is kept.
    @objc var locale: Locale? { nil }

    /// The registered classes' older pasteboard types.
    @objc class func imageUnfilteredPasteboardTypes() -> [NSPasteboard.PasteboardType] {
        registryList { $0.imageUnfilteredPasteboardTypes().map(\.rawValue) }.map(NSPasteboard.PasteboardType.init(rawValue:))
    }

    /// The registered classes' uniform types.
    @objc(readableTypesForPasteboard:) class func readableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
        imageTypes.map(NSPasteboard.PasteboardType.init(rawValue:))
    }

    /// TIFF only.
    @objc(writableTypesForPasteboard:) func writableTypes(for pasteboard: NSPasteboard) -> [NSPasteboard.PasteboardType] {
        [NSPasteboard.PasteboardType(rawValue: "public.tiff")]
    }

    /// The TIFF file for the TIFF type.
    @objc(pasteboardPropertyListForType:) func pasteboardPropertyList(forType type: NSPasteboard.PasteboardType) -> Any? {
        type.rawValue == "public.tiff" ? tiffRepresentation : nil
    }

    /// The types the image reader reads.
    @objc class var readableTypeIdentifiersForItemProvider: [String] {
        CGImageSourceCopyTypeIdentifiers() as? [String] ?? []
    }

    /// The types the image writer writes.
    @objc class var writableTypeIdentifiersForItemProvider: [String] {
        CGImageDestinationCopyTypeIdentifiers() as? [String] ?? ["public.tiff"]
    }

    /// Writes the image as the type and calls the handler at once.
    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping (Data?, Error?) -> Void) -> Progress? {
        let progress = Progress(totalUnitCount: 1)
        var data: Data?
        if typeIdentifier == "public.tiff" {
            data = tiffRepresentation
        } else if let image = cgImage(forProposedRect: nil, context: nil, hints: nil) {
            let file = NSMutableData()
            if let destination = CGImageDestinationCreateWithData(file, typeIdentifier as CFString, 1, nil) {
                CGImageDestinationAddImage(destination, image, nil)
                if CGImageDestinationFinalize(destination) { data = file as Data }
            }
        }
        progress.completedUnitCount = 1
        completionHandler(data, data == nil ? NSError(domain: NSCocoaErrorDomain, code: NSFileWriteUnknownError) : nil)
        return progress
    }
}
#endif

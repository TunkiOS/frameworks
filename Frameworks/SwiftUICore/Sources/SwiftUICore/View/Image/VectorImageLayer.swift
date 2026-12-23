//
//  VectorImageLayer.swift
//  SwiftUICore
//
//  Audited for 6.5.4
//  Status: Complete
//  ID: FD14FB6A78229243CA216236680C9BDD (SwiftUICore)

public import Foundation
@_spiOnly public import RenderBox
public import CoreGraphics

// MARK: - VectorImageLayer

package struct VectorImageLayer: Hashable {
    package var contents: VectorImageContents
    var location: Image.Location?
    var name: String?

    package init(_ contents: VectorImageContents) {
        self.contents = contents
        self.location = nil
        self.name = nil
    }




    package var size: CGSize {
        contents.size
    }

    package var displayList: any RBDisplayListContents {
        contents.displayList
    }

    package func image(size: CGSize, imageScale: CGFloat, prefersMask: Bool = false) -> CGImage? {
        contents.image(size: size, imageScale: imageScale, prefersMask: prefersMask)
    }

    package static func == (lhs: VectorImageLayer, rhs: VectorImageLayer) -> Bool {
        lhs.contents === rhs.contents
    }

    package func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(contents))
    }
}

// MARK: - VectorImageLayer + ProtobufMessage

extension VectorImageLayer: ProtobufMessage {
    package func encode(to encoder: inout ProtobufEncoder) throws {
        try encoder.messageField(1, CodableRBDisplayListContents(contents.displayList))
        try encoder.messageField(2, contents.size)
    }

    package init(from decoder: inout ProtobufDecoder) throws {
        var displayListContents: (any RBDisplayListContents)?
        var size: CGSize = .zero
        while let field = try decoder.nextField() {
            switch field.tag {
            case 1:
                let codable: CodableRBDisplayListContents = try decoder.messageField(field)
                displayListContents = codable.base
            case 2:
                size = try decoder.messageField(field)
            default:
                try decoder.skipField(field)
            }
        }
        guard let dl = displayListContents else {
            throw ProtobufDecoder.DecodingError.failed
        }
        let contents = DisplayListImageContents(displayList: dl, size: size)
        self.init(contents)
    }
}


// MARK: - VectorImageContents

@_spi(ForSwiftUIOnly)
@available(SwiftUI_v6_0, *)
open class VectorImageContents {
    package init() {
        _swiftUIEmptyStub()
    }

    open var size: CGSize {
        _swiftUIBaseClassAbstractMethod()
    }

    open var displayList: any RBDisplayListContents {
        _swiftUIBaseClassAbstractMethod()
    }

    open func image(size: CGSize, imageScale: CGFloat, prefersMask: Bool) -> CGImage? {
        _swiftUIBaseClassAbstractMethod()
    }
}

@available(*, unavailable)
extension VectorImageContents: @unchecked Sendable {}

// MARK: - CachedVectorImageContents

package class CachedVectorImageContents: VectorImageContents {
    struct CacheKey: Hashable {
        var hasColor: Bool
    }

    var imageCache: [CacheKey: CGImage] = [:]

    package override init() {
        super.init()
    }

    func draw(in context: CGContext) {
        displayList.render(in: context, options: nil)
    }

    package override func image(size: CGSize, imageScale: CGFloat, prefersMask: Bool) -> CGImage? {
        #if canImport(CoreGraphics)
        let nativeSize = self.size
        let sizeMatches = size == nativeSize
        let key = CacheKey(hasColor: !prefersMask)
        if sizeMatches, let cached = imageCache[key] {
            return cached
        }
        let pixelWidth = Int(ceil(size.width * imageScale))
        let pixelHeight = Int(ceil(size.height * imageScale))
        guard let context = CGImage.context(pixelWidth, pixelHeight, prefersMask: prefersMask) else {
            return nil
        }
        context.scaleBy(
            x: CGFloat(pixelWidth) / size.width,
            y: CGFloat(pixelHeight) / size.height
        )
        context.scaleBy(
            x: size.width / nativeSize.width,
            y: size.height / nativeSize.height
        )
        draw(in: context)
        let image = context.makeImage()
        if let image, sizeMatches {
            imageCache[key] = image
        }
        return image
        #else
        _swiftUIPlatformUnimplementedFailure()
        #endif
    }
}

// MARK: - DrawableImageContents

private class DrawableImageContents: CachedVectorImageContents {
    let _size: CGSize
    var _displayList: (any RBDisplayListContents)?

    init(size: CGSize) {
        self._size = size
        self._displayList = nil
        super.init()
    }

    override var size: CGSize {
        _size
    }

    override var displayList: any RBDisplayListContents {
        if let cached = _displayList {
            return cached
        }
        let list = RBDisplayList()
        list.defaultColorSpace = .SRGB
        let context = list.beginCGContext(withAlpha: 1.0)
        draw(in: context)
        list.endCGContext()
        _displayList = list.moveContents()
        return _displayList!
    }
}

// MARK: - PDFImageContents


// MARK: - SVGImageContents


// MARK: - DisplayListImageContents

package class DisplayListImageContents: CachedVectorImageContents {
    let _displayList: any RBDisplayListContents
    let _size: CGSize

    package init(displayList: any RBDisplayListContents, size: CGSize) {
        self._displayList = displayList
        self._size = size
        super.init()
    }

    package override var size: CGSize {
        _size
    }

    package override var displayList: any RBDisplayListContents {
        _displayList
    }
}

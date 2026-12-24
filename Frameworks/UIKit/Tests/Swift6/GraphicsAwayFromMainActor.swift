import UIKit

// Code away from the main actor uses paths and renderers without awaiting it,
// as the SDK's declarations allow: they carry no main-actor isolation.

/// What a renderer used away from the main actor gives: its format's default
/// scale, the image's width in pixels, whether the drawing code's context was
/// the current one, and whether none is current afterwards.
///
/// The file is also typechecked in the Swift 6 language mode, where this
/// nonisolated asynchronous function compiles only if the classes it uses are
/// not isolated to the main actor.
nonisolated func renderAwayFromMainActor() async -> (CGFloat, Int, Bool, Bool) {
    let format = UIGraphicsImageRendererFormat()
    let defaultScale = format.scale
    format.scale = 1
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4), format: format)
    let path = UIBezierPath(rect: CGRect(x: 0, y: 0, width: 2, height: 2))
    var drewInCurrent = false
    let image = renderer.image { rendererContext in
        drewInCurrent = UIGraphicsGetCurrentContext() === rendererContext.cgContext
        UIColor.red.setFill()
        path.fill()
    }
    return (defaultScale, Int(image.size.width * image.scale), drewInCurrent, UIGraphicsGetCurrentContext() == nil)
}

/// What a PDF renderer used away from the main actor gives: whether its
/// format's document information starts empty, the size of the page the
/// drawing code began, whether the context's format is a PDF renderer's, and
/// how many bytes the document has.
///
/// Typechecked in the Swift 6 language mode like the function above, for the
/// PDF renderer, its format and its context.
nonisolated func renderPDFAwayFromMainActor() async -> (Bool, CGSize, Bool, Int) {
    let format = UIGraphicsPDFRendererFormat()
    let startsEmpty = format.documentInfo.isEmpty
    format.documentInfo = ["Title": "Away from the main actor"]
    let renderer = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 40, height: 30), format: format)
    var page = CGSize.zero
    var hasPDFFormat = false
    let data = renderer.pdfData { rendererContext in
        rendererContext.beginPage()
        page = rendererContext.pdfContextBounds.size
        hasPDFFormat = rendererContext.format is UIGraphicsPDFRendererFormat
        UIBezierPath(rect: CGRect(x: 1, y: 1, width: 5, height: 5)).fill()
    }
    return (startsEmpty, page, hasPDFFormat, data.count)
}

import Foundation
import UIKit

// The renderers' formats, the image renderer's encodings and color range,
// and PDF documents from the renderer and the older functions, as the
// system's Mac Catalyst 27.0 UIKit makes them.

private func document(_ data: Data) -> CGPDFDocument? {
    CGDataProvider(data: data as CFData).flatMap { CGPDFDocument($0) }
}

func runRendererExtrasTests() {
    check(type(of: UIGraphicsRendererFormat.default()) == UIGraphicsRendererFormat.self, "the base format's default is a base format")
    check(UIGraphicsImageRendererFormat.preferred().scale == UIScreen.main.scale, "the preferred image format has the screen's scale")
    check(UIGraphicsImageRendererFormat(for: UITraitCollection(displayScale: 3)).scale == 3, "a format for traits takes their scale")
    check(UIGraphicsImageRendererFormat(for: UITraitCollection(displayGamut: .P3)).preferredRange == .extended, "a P3 gamut wants the extended range")
    check(UIGraphicsImageRendererFormat(for: UITraitCollection()).scale == UIScreen.main.scale, "no scale is the screen's")
    let format = UIGraphicsImageRendererFormat()
    check(!format.supportsHighDynamicRange, "no format renders brighter than white")
    format.preferredRange = .standard
    format.scale = 1

    let wide = UIGraphicsImageRendererFormat()
    wide.scale = 1
    wide.preferredRange = .extended
    let wideImage = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2), format: wide).image { _ in }
    check(wideImage.cgImage?.bitsPerComponent == 16 && wideImage.cgImage?.colorSpace?.name == CGColorSpace.extendedSRGB,
          "the extended range draws in 16-bit extended sRGB")
    let narrow = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2), format: format).image { _ in }
    check(narrow.cgImage?.bitsPerComponent == 8 && narrow.cgImage?.colorSpace?.name == CGColorSpace.sRGB, "the standard range draws in 8-bit sRGB")

    let scaled = UIGraphicsImageRendererFormat()
    scaled.scale = 2
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 3, height: 2), format: scaled)
    check(renderer.allowsImageOutput && UIGraphicsImageRenderer.rendererContextClass() == UIGraphicsImageRendererContext.self,
          "an image renderer makes images with image contexts")
    let png = renderer.pngData { context in UIColor.red.setFill(); context.fill(CGRect(x: 0, y: 0, width: 3, height: 2)) }
    check(Array(png.prefix(4)) == [137, 80, 78, 71], "PNG data is a PNG file")
    check(UIImage(data: png)?.cgImage?.width == 6, "of the pixels drawn")
    let jpeg = renderer.jpegData(withCompressionQuality: 0.5) { context in context.fill(CGRect(x: 0, y: 0, width: 3, height: 2)) }
    check(Array(jpeg.prefix(3)) == [255, 216, 255], "JPEG data is a JPEG file")

    let pdfFormat = UIGraphicsPDFRendererFormat()
    check(pdfFormat.documentInfo.isEmpty, "a PDF format has no document information at first")
    pdfFormat.documentInfo = [kCGPDFContextTitle as String: "T"]
    let pdf = UIGraphicsPDFRenderer(bounds: CGRect(x: 0, y: 0, width: 200, height: 100), format: pdfFormat)
    check(!pdf.allowsImageOutput && UIGraphicsPDFRenderer.rendererContextClass() == UIGraphicsPDFRendererContext.self, "a PDF renderer makes no images")
    var transforms: [CGAffineTransform] = []
    var bounds: [CGRect] = []
    let data = pdf.pdfData { context in
        bounds.append(context.pdfContextBounds)
        check(UIGraphicsGetCurrentContext() === context.cgContext, "the PDF context is current while drawing")
        context.beginPage()
        transforms.append(context.cgContext.ctm)
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 50, height: 20))
        context.setURL(URL(string: "https://example.com")!, for: CGRect(x: 0, y: 0, width: 10, height: 10))
        context.addDestination(withName: "d", at: CGPoint(x: 5, y: 5))
        context.setDestinationWithName("d", for: CGRect(x: 20, y: 20, width: 5, height: 5))
        context.beginPage(withBounds: CGRect(x: 0, y: 0, width: 300, height: 400), pageInfo: [:])
        transforms.append(context.cgContext.ctm)
        bounds.append(context.pdfContextBounds)
    }
    check(bounds == [CGRect(x: 0, y: 0, width: 200, height: 100), CGRect(x: 0, y: 0, width: 300, height: 400)], "the context's bounds follow the page")
    check(transforms == [CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 100), CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 400)],
          "each page is flipped to a top-left origin")
    let made = document(data)
    check(made?.numberOfPages == 2, "each page begun is a page")
    check(made?.page(at: 2)?.getBoxRect(.mediaBox) == CGRect(x: 0, y: 0, width: 300, height: 400), "of its own size")
    var title: CGPDFStringRef?
    check(made?.info.map { CGPDFDictionaryGetString($0, "Title", &title) } == true
          && title.flatMap { CGPDFStringCopyTextString($0) as String? } == "T", "the document information is written")
    check(pdf.pdfData { _ in }.isEmpty, "a document of no pages is no data")
    check(pdf.pdfData { context in context.fill(CGRect(x: 0, y: 0, width: 5, height: 5)) }.isEmpty, "drawing without a page makes none")
    _ = UIGraphicsPDFRenderer(bounds: .zero).pdfData { context in
        context.beginPage()
        check(context.pdfContextBounds == CGRect(x: 0, y: 0, width: 612, height: 792), "empty bounds are US Letter")
    }

    let legacy = NSMutableData()
    UIGraphicsBeginPDFContextToData(legacy, .zero, nil)
    check(UIGraphicsGetPDFContextBounds() == CGRect(x: 0, y: 0, width: 612, height: 792) && UIGraphicsGetCurrentContext() != nil,
          "the older PDF context is current, of US Letter")
    UIGraphicsBeginPDFPage()
    check(UIGraphicsGetCurrentContext()?.ctm == CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 792), "its pages are flipped too")
    UIGraphicsBeginPDFPageWithInfo(CGRect(x: 0, y: 0, width: 100, height: 50), nil)
    check(UIGraphicsGetPDFContextBounds() == CGRect(x: 0, y: 0, width: 100, height: 50), "a page of other bounds")
    UIGraphicsEndPDFContext()
    check(UIGraphicsGetCurrentContext() == nil && UIGraphicsGetPDFContextBounds() == .zero, "ending it leaves no context")
    check(document(legacy as Data)?.numberOfPages == 2, "and the data holds the pages")
}

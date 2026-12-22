import AppKit
import PDFKit

func check(_ condition: Bool, _ name: String, line: Int = #line) {
    precondition(condition, "\(name), line \(line)")
}
func near(_ a: CGFloat, _ b: CGFloat, _ slack: CGFloat = 0.001) -> Bool { abs(a - b) <= slack }

/// A PDF file with these objects, of which the first is the catalog. The ones that begin with a stream's contents say so.
func file(_ objects: [String], info: Int? = nil) -> Data {
    var text = "%PDF-1.5\n", offsets: [Int] = []
    for (index, object) in objects.enumerated() {
        offsets.append(text.utf8.count)
        text += "\(index + 1) 0 obj\n\(object)\nendobj\n"
    }
    let start = text.utf8.count
    text += "xref\n0 \(objects.count + 1)\n0000000000 65535 f \n"
    for offset in offsets { text += String(format: "%010d 00000 n \n", offset) }
    text += "trailer\n<< /Size \(objects.count + 1) /Root 1 0 R\(info.map { " /Info \($0) 0 R" } ?? "") >>\nstartxref\n\(start)\n%%EOF\n"
    return Data(text.utf8)
}
func stream(_ text: String) -> String { "<< /Length \(text.utf8.count) >>\nstream\n\(text)\nendstream" }

/// Four pages of 200 by 300 with a red rectangle, an outline, links and a form.
let sample = file([
    "<< /Type /Catalog /Pages 2 0 R /Outlines 8 0 R /Dests << /second [4 0 R /XYZ 10 250 0] >> >>",
    "<< /Type /Pages /Kids [3 0 R 4 0 R 5 0 R 6 0 R] /Count 4 >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 300] /Contents 7 0 R /Annots [11 0 R 12 0 R 13 0 R 14 0 R 15 0 R 16 0 R] >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 300] /Contents 7 0 R >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 300] /CropBox [40 40 140 140] /Contents 7 0 R >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 300] /Rotate 90 /Contents 7 0 R >>",
    stream("1 0 0 rg 20 30 60 40 re f"),
    "<< /Type /Outlines /First 9 0 R /Last 10 0 R /Count 2 >>",
    "<< /Title (One) /Parent 8 0 R /Next 10 0 R /Dest [3 0 R /Fit] >>",
    "<< /Title (Two) /Parent 8 0 R /Prev 9 0 R /A << /S /URI /URI (https://example.com/) >> >>",
    "<< /Type /Annot /Subtype /Link /Rect [10 10 50 20] /Border [0 0 0] /Dest /second >>",
    "<< /Type /Annot /Subtype /Link /Rect [10 30 50 40] /A << /S /URI /URI (https://example.com/a) >> >>",
    "<< /Type /Annot /Subtype /Widget /FT /Tx /T (name) /V (Ann) /DV (none) /Ff 4096 /DA (/Helv 9 Tf 1 0 0 rg) /Rect [10 50 90 70] >>",
    "<< /Type /Annot /Subtype /Widget /FT /Btn /T (box) /V /Yes /Rect [10 80 20 90] /MK << /BG [0 1 0] /CA (4) >> >>",
    "<< /Type /Annot /Subtype /Highlight /C [1 1 0] /QuadPoints [100 120 140 120 100 100 140 100] /Contents (note) /Rect [100 100 140 120] >>",
    "<< /Type /Annot /Subtype /Widget /FT /Ch /T (pick) /Opt [[(a) (Apple)] [(b) (Pear)]] /V (b) /Ff 131072 /Rect [100 50 190 70] >>",
    "<< /Title (Sample) /Author (Ann) /Keywords (one, two) /CreationDate (D:20200102030405Z) >>",
], info: 17)

/// Collects the notifications that something posts.
final class Listener {
    var names: [String] = []
    private var tokens: [any NSObjectProtocol] = []
    init(_ object: AnyObject, _ names: [NSNotification.Name]) {
        for name in names {
            tokens.append(NotificationCenter.default.addObserver(forName: name, object: object, queue: nil) { [unowned self] _ in self.names.append(name.rawValue) })
        }
    }
    deinit { tokens.forEach(NotificationCenter.default.removeObserver) }
    func take() -> [String] {
        defer { names = [] }
        return names
    }
}

/// The colors of a drawing, one pixel for each point, with the origin at the lower left.
final class Canvas {
    let width, height: Int, context: CGContext
    init(_ width: Int, _ height: Int) {
        (self.width, self.height) = (width, height)
        context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    }
    func color(_ x: Int, _ y: Int) -> [UInt8] {
        let bytes = context.data!.assumingMemoryBound(to: UInt8.self) + ((height - 1 - y) * width + x) * 4
        return (0..<4).map { bytes[$0] }
    }
    /// Strong red, which color matching doesn't change much.
    func isRed(_ x: Int, _ y: Int) -> Bool { let c = color(x, y); return c[0] > 200 && c[1] < 70 && c[2] < 70 && c[3] == 255 }
    func isEmpty(_ x: Int, _ y: Int) -> Bool { color(x, y)[3] == 0 }
}

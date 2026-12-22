import Foundation

/// Writes an Encapsulated PostScript file that shows one picture, given as
/// rows of 8-bit RGB samples, scaled to a bounding box.
public enum EncapsulatedPostScript {
    /// The file's text for a picture of `pixelsWide` by `pixelsHigh` RGB
    /// samples, top row first, shown over a `width` by `height` point box.
    public static func file(width: Double, height: Double, pixelsWide: Int, pixelsHigh: Int, rgb samples: [UInt8], title: String? = nil) -> Data {
        let box = "0 0 \(Int(width.rounded(.up))) \(Int(height.rounded(.up)))"
        var text = "%!PS-Adobe-3.0 EPSF-3.0\n%%BoundingBox: \(box)\n"
        text += "%%HiResBoundingBox: 0 0 \(format(width)) \(format(height))\n"
        if let title { text += "%%Title: \(title)\n" }
        text += "%%LanguageLevel: 2\n%%Pages: 1\n%%EndComments\n%%Page: 1 1\n"
        text += "gsave\n\(format(width)) \(format(height)) scale\n"
        text += "/line \(pixelsWide * 3) string def\n"
        text += "\(pixelsWide) \(pixelsHigh) 8 [\(pixelsWide) 0 0 -\(pixelsHigh) 0 \(pixelsHigh)]\n"
        text += "{ currentfile line readhexstring pop } false 3 colorimage\n"
        let hex = Array("0123456789abcdef".utf8)
        var body = [UInt8]()
        body.reserveCapacity(samples.count * 2 + samples.count / 32 + 1)
        let rowLength = pixelsWide * 3
        for row in 0..<pixelsHigh {
            let start = row * rowLength
            guard start + rowLength <= samples.count else { break }
            for sample in samples[start..<(start + rowLength)] {
                body.append(hex[Int(sample >> 4)])
                body.append(hex[Int(sample & 0xF)])
            }
            body.append(UInt8(ascii: "\n"))
        }
        var data = Data(text.utf8)
        data.append(contentsOf: body)
        data.append(contentsOf: "grestore\nshowpage\n%%EOF\n".utf8)
        return data
    }

    private static func format(_ value: Double) -> String {
        value == value.rounded() ? String(Int(value)) : String(format: "%.3f", value)
    }
}

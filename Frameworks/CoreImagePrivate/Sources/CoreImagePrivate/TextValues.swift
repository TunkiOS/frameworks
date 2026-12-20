import CoreGraphics

/// The text forms of vectors and colors: "[1 2 3]" and "1 0.5 0.25 1".
public enum TextValues {
    /// The numbers in "[1 2 3]", "1, 2, 3" or "1 2 3"; words that are not numbers are skipped.
    public static func numbers(in text: String) -> [CGFloat] {
        text.split(whereSeparator: { " ,[]\t\n".contains($0) }).compactMap { Double($0) }.map { CGFloat($0) }
    }

    /// A number as it is written in the text forms: whole numbers without a fraction.
    public static func format(_ value: CGFloat) -> String {
        let double = Double(value)
        return double == double.rounded() && abs(double) < 1e15 ? String(Int64(double)) : String(double)
    }

    /// The components of "r g b a" text: none is black, one or two are gray (and alpha), three or more are color.
    public static func colorComponents(in text: String) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
        let values = numbers(in: text)
        switch values.count {
        case 0: return (0, 0, 0, 1)
        case 1, 2: return (values[0], values[0], values[0], values.count == 2 ? values[1] : 1)
        case 3: return (values[0], values[1], values[2], 1)
        default: return (values[0], values[1], values[2], values[3])
        }
    }

    /// The four numbers of a rectangle: x, y, width, height.
    public static func values(of rect: CGRect) -> [CGFloat] { [rect.minX, rect.minY, rect.width, rect.height] }

    /// The six numbers of an affine transform: a, b, c, d, tx, ty.
    public static func values(of transform: CGAffineTransform) -> [CGFloat] {
        [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty]
    }
}

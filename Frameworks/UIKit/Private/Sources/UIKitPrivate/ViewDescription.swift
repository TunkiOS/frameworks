import Foundation

/// The text a view prints for itself: `<UIView: 0x…; frame = (0 0; 10 10); alpha = 0.5; layer = <CALayer: 0x…>>`. The
/// place and the layer are always written, everything between them only where it differs from a new view's, in the order
/// of the fields here, which is the system's on Mac Catalyst 27.0.
public struct ViewDescription: Sendable {
    /// The class's name and the object's address.
    public var name: String
    public var address: UInt
    /// The frame's origin and size.
    public var frame: (x: Double, y: Double, width: Double, height: Double)
    /// The layer's anchor point, when it is not in the middle.
    public var anchorPoint: (x: Double, y: Double)?
    /// The six numbers of an affine transform, or the sixteen of one that isn't, row by row; none for the identity.
    public var transform: [Double] = []
    /// The text the view shows, of which only the ends and the length are written.
    public var text: String?
    public var clipsToBounds = false
    public var alpha = 1.0
    public var isHidden = false
    public var isOpaque = true
    /// The bits of the autoresizing mask.
    public var autoresizing: UInt = 0
    public var autoresizesSubviews = true
    public var isUserInteractionEnabled = true
    /// A tint of the view's own.
    public var tintColor: String?
    public var tag = 0
    /// The list of gesture recognizers.
    public var gestureRecognizers: String?
    /// The layer's animations, by key.
    public var animations: [(key: String, value: String)] = []
    public var backgroundColor: String?
    /// What a class adds before the layer: an image, a border style.
    public var details: [(name: String, value: String)] = []
    public var layer: String
    /// What a class adds after the layer, inside the brackets.
    public var trailing: [String] = []

    public init(name: String, address: UInt, frame: (x: Double, y: Double, width: Double, height: Double), layer: String) {
        self.name = name
        self.address = address
        self.frame = frame
        self.layer = layer
    }

    /// The whole line.
    public var line: String {
        func short(_ value: Double) -> String { ListContentDescription.scalar(value) }
        func long(_ values: some Sequence<Double>) -> String { values.map(ListContentDescription.coordinate).joined(separator: ", ") }
        var fields = ["frame = (\(short(frame.x)) \(short(frame.y)); \(short(frame.width)) \(short(frame.height)))"]
        if let anchorPoint { fields.append("anchorPoint = (\(short(anchorPoint.x)), \(short(anchorPoint.y)))") }
        if transform.count == 16 {
            let rows = stride(from: 0, to: 16, by: 4).map { long(transform[$0..<$0 + 4]) }
            fields.append("transform3D = [\(rows.joined(separator: "; "))]")
        } else if !transform.isEmpty {
            fields.append("transform = [\(long(transform))]")
        }
        if let text { fields.append("text = \(ListContentDescription.quoted(text))") }
        if clipsToBounds { fields.append("clipsToBounds = YES") }
        if alpha != 1 { fields.append("alpha = \(short(alpha))") }
        if isHidden { fields.append("hidden = YES") }
        if !isOpaque { fields.append("opaque = NO") }
        if autoresizing != 0 { fields.append("autoresize = \(Self.names(ofAutoresizing: autoresizing))") }
        if !autoresizesSubviews { fields.append("autoresizesSubviews = NO") }
        if !isUserInteractionEnabled { fields.append("userInteractionEnabled = NO") }
        if let tintColor { fields.append("tintColor = \(tintColor)") }
        if tag != 0 { fields.append("tag = \(tag)") }
        if let gestureRecognizers { fields.append("gestureRecognizers = \(gestureRecognizers)") }
        if !animations.isEmpty { fields.append("animations = { \(animations.map { "\($0.key)=\($0.value); " }.joined())}") }
        if let backgroundColor { fields.append("backgroundColor = \(backgroundColor)") }
        fields += details.map { "\($0.name) = \($0.value)" }
        fields.append("layer = \(layer)")
        return ListContentDescription.line(name: name, address: address, fields: fields + trailing)
    }

    /// The parts of an autoresizing mask that give way: margins as `LM` and the like, the width and the height by a letter.
    static func names(ofAutoresizing mask: UInt) -> String {
        ["LM", "W", "RM", "TM", "H", "BM"].enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element).joined(separator: "+")
    }
}

/// The text a layout guide prints for itself.
public enum LayoutGuideDescription {
    /// `<UILayoutGuide: 0x… - "name", layoutFrame = {{0, 0}, {0, 0}}, owningView = (null)>`.
    public static func line(name: String, address: UInt, identifier: String,
                            frame: (x: Double, y: Double, width: Double, height: Double), owner: String?) -> String {
        func pair(_ a: Double, _ b: Double) -> String { ListContentDescription.size(width: a, height: b) }
        return "<\(name): 0x\(String(address, radix: 16)) - \"\(identifier)\", "
            + "layoutFrame = {\(pair(frame.x, frame.y)), \(pair(frame.width, frame.height))}, owningView = \(owner ?? "(null)")>"
    }
}

import Foundation

// A TextKit 2 selection keeps its ranges and how they were made; it does no
// work of its own. Defaults were checked on Mac Catalyst 27.0 and are
// pinned by TextKitTests.

@objc @implementation
extension NSTextSelection {
    private var ranges: [NSTextRange]
    private var unit: NSTextSelection.Granularity
    private var side: NSTextSelection.Affinity
    private var anchor: CGFloat = 0
    private var logicalFlag = false
    private var secondary: (any NSTextLocation)?
    private var typing: [NSAttributedString.Key: Any] = [:]

    /// A selection of nothing, by characters.
    ///
    /// QUIRK: its affinity is upstream, where the other initializers' is what they are given; observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
    @objc override init() {
        ranges = []
        side = .upstream
        unit = .character
        super.init()
    }

    /// A selection of the ranges.
    @objc(initWithRanges:affinity:granularity:) init(_ textRanges: [NSTextRange], affinity: NSTextSelection.Affinity, granularity: NSTextSelection.Granularity) {
        ranges = textRanges
        side = affinity
        unit = granularity
        super.init()
    }

    /// Reads the affinity, granularity and settings; the ranges are not kept in archives.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        ranges = []
        side = NSTextSelection.Affinity(rawValue: coder.decodeInteger(forKey: "NSAffinity")) ?? .downstream
        unit = NSTextSelection.Granularity(rawValue: coder.decodeInteger(forKey: "NSGranularity")) ?? .character
        anchor = CGFloat(coder.decodeDouble(forKey: "NSAnchorPositionOffset"))
        logicalFlag = coder.decodeBool(forKey: "NSLogical")
        super.init()
    }

    /// Writes the affinity, granularity and settings.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(side.rawValue, forKey: "NSAffinity")
        coder.encode(unit.rawValue, forKey: "NSGranularity")
        coder.encode(Double(anchor), forKey: "NSAnchorPositionOffset")
        coder.encode(logicalFlag, forKey: "NSLogical")
    }

    /// Selections archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    @objc(initWithRange:affinity:granularity:) convenience init(range: NSTextRange, affinity: NSTextSelection.Affinity, granularity: NSTextSelection.Granularity) {
        self.init([range], affinity: affinity, granularity: granularity)
    }

    @objc(initWithLocation:affinity:) convenience init(_ location: any NSTextLocation, affinity: NSTextSelection.Affinity) {
        self.init([NSTextRange(location: location)], affinity: affinity, granularity: .character)
    }

    @objc var textRanges: [NSTextRange] { ranges }
    @objc var granularity: NSTextSelection.Granularity { unit }
    @objc var affinity: NSTextSelection.Affinity { side }
    @objc(transient) var isTransient: Bool { @objc(isTransient) get { false } }

    @objc var anchorPositionOffset: CGFloat {
        get { anchor }
        set { anchor = newValue }
    }

    @objc(logical) var isLogical: Bool {
        @objc(isLogical) get { logicalFlag }
        set { logicalFlag = newValue }
    }

    @objc var secondarySelectionLocation: (any NSTextLocation)? {
        get { secondary }
        set { secondary = newValue }
    }

    @objc var typingAttributes: [NSAttributedString.Key: Any] {
        get { typing }
        set { typing = newValue }
    }

    @objc(textSelectionWithTextRanges:) func textSelection(_ textRanges: [NSTextRange]) -> NSTextSelection {
        let made = NSTextSelection(textRanges, affinity: side, granularity: unit)
        made.typingAttributes = typing
        made.isLogical = logicalFlag
        return made
    }

    /// The granularity, the affinity, the anchor's offset unless it is 0, and the ranges.
    @objc public override var description: String {
        let units = ["character", "word", "paragraph", "line", "sentence"], index = unit.rawValue
        let anchor = anchorPositionOffset == 0 ? "" : String(format: ", anchor position offset=%f", Double(anchorPositionOffset))
        return String(format: "NSTextSelection:<0x%lx> granularity=", unsafeBitCast(self, to: Int.self)) + (units.indices.contains(index) ? units[index] : "\(index)")
            + ", affinity=\(side == .upstream ? "upstream" : "downstream")\(anchor), textRanges=\((ranges.map(\.description) as NSArray).description)"
    }
}

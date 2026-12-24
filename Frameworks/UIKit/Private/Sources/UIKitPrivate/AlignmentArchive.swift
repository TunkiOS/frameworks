// The numbers archives store a text alignment and an image resizing mode as.
// They never change with the platform: a program on the Intel Mac Catalyst
// ABI, where the enums themselves number center, right, tile and stretch
// the macOS way, writes and reads the same archive bytes as one on the iOS
// ABI. So the archive number is mapped to a name, never cast to the enum.
//
// Two numberings are in use:
// - views (UILabel, UITextField, UITextView) write `UITextAlignment` in
//   iOS order: left 0, center 1, right 2, justified 3, natural 4; a label
//   and an editable view differ only in how they read a number outside it;
// - paragraph styles (`NSAlignment`) and tab stops (`NSTextAlignment`)
//   write the Core Text order: left 0, right 1, center 2, justified 3,
//   natural 4. A tab stop also writes the old tab type `NSType`: right 1,
//   center 2.
// Images write `UIResizingMode` as tile 0, stretch 1.

/// One of the five ways lines of text sit, by name rather than by number.
public enum TextAlignmentName: CaseIterable, Equatable, Sendable {
    /// Against the left edge.
    case left
    /// Centered between the edges.
    case center
    /// Against the right edge.
    case right
    /// Stretched to both edges.
    case justified
    /// Against the edge the writing direction starts from.
    case natural

    /// The name an iOS-ordered number stands for, or nil for a number outside 0 to 4.
    public init?(iOSNumber: Int) {
        guard (0...4).contains(iOSNumber) else { return nil }
        self = [TextAlignmentName.left, .center, .right, .justified, .natural][iOSNumber]
    }

    /// The name a Core Text-ordered number stands for, or nil for a number outside 0 to 4.
    public init?(coreTextNumber: Int) {
        guard (0...4).contains(coreTextNumber) else { return nil }
        self = [TextAlignmentName.left, .right, .center, .justified, .natural][coreTextNumber]
    }

    /// The number in iOS order.
    public var iOSNumber: Int {
        switch self {
        case .left: 0
        case .center: 1
        case .right: 2
        case .justified: 3
        case .natural: 4
        }
    }

    /// The number in Core Text order.
    public var coreTextNumber: Int {
        switch self {
        case .left: 0
        case .right: 1
        case .center: 2
        case .justified: 3
        case .natural: 4
        }
    }
}

/// How archived alignments and resizing modes read back.
public enum AlignmentArchive {
    /// A view's `UITextAlignment`.
    /// QUIRK: the number is taken into Core Text order (1 and 2 trade places) and cut to its low four bits,
    /// and what is then outside 0 to 4 reads as natural: 17 reads as right, 18 as center, 5, 7 and -1 as
    /// natural. Observed by unarchiving labels on Mac Catalyst 27.0 (arm64 and x86_64), pinned by
    /// alignmentArchiveViews and runAlignmentNumberingTests.
    public static func viewAlignment(_ number: Int) -> TextAlignmentName {
        let coreText = number == 1 ? 2 : number == 2 ? 1 : number
        return TextAlignmentName(coreTextNumber: coreText & 0xF) ?? .natural
    }

    /// A text field's or text view's `UITextAlignment`: the name, or for an unknown number the number the
    /// view keeps.
    /// QUIRK: as for a label the number is taken into Core Text order and cut to its low four bits, so 17
    /// reads as right and 18 as center, but a number with no name is kept rather than read as natural (5
    /// and 21 read back as 5, -1 and 255 as 15); observed by unarchiving text fields and text views on Mac
    /// Catalyst 27.0 (arm64 and x86_64), pinned by alignmentArchiveEditableViews and
    /// runAlignmentNumberingTests.
    public static func editableViewAlignment(_ number: Int) -> Result<TextAlignmentName, Unknown> {
        paragraphAlignment(number == 1 ? 2 : number == 2 ? 1 : number)
    }

    /// A paragraph style's `NSAlignment`: the name, or for an unknown number the number the style keeps.
    /// QUIRK: the number is cut to its low four bits, so 17 reads as right, and a number with no name is
    /// kept (5 stays 5, -1 reads back as 15); observed by unarchiving paragraph styles on Mac Catalyst 27.0
    /// (arm64 and x86_64), pinned by
    /// alignmentArchiveParagraphs and runAlignmentNumberingTests.
    public static func paragraphAlignment(_ number: Int) -> Result<TextAlignmentName, Unknown> {
        let kept = number & 0xF
        if let name = TextAlignmentName(coreTextNumber: kept) { return .success(name) }
        return .failure(Unknown(number: kept))
    }

    /// A tab stop's alignment, from `NSTextAlignment` when the archive has it and from the old tab type
    /// `NSType` otherwise.
    /// QUIRK: `NSTextAlignment` is cut to its low four bits as a paragraph style's number is, so 17 reads
    /// as right and 18 as center, and a number with no name is kept (5 and 7 stay, -1 and 255 read back as
    /// 15); with only `NSType`, 3 (a decimal tab) reads as natural; with both keys `NSTextAlignment` wins;
    /// observed by unarchiving tab stops on Mac Catalyst 27.0 (arm64 and x86_64), pinned by
    /// alignmentArchiveTabs and runAlignmentNumberingTests.
    public static func tabAlignment(alignment: Int?, type: Int) -> Result<TextAlignmentName, Unknown> {
        if let alignment { return paragraphAlignment(alignment) }
        switch type {
        case 1: return .success(.right)
        case 2: return .success(.center)
        case 3: return .success(.natural)
        default: return .success(.left)
        }
    }

    /// The `NSType` a tab stop writes, or nil for the alignments that write none.
    public static func tabType(_ name: TextAlignmentName) -> Int? {
        switch name {
        case .right: 1
        case .center: 2
        default: nil
        }
    }

    /// An image's `UIResizingMode`: true for stretch.
    /// QUIRK: any number but 0 reads as stretch; observed by unarchiving resizable images with 2 and -1 on
    /// Mac Catalyst 27.0 (arm64 and x86_64), pinned by alignmentArchiveImages and runAlignmentNumberingTests.
    public static func stretches(resizingMode number: Int) -> Bool { number != 0 }

    /// The `UIResizingMode` an image writes.
    public static func resizingMode(stretches: Bool) -> Int { stretches ? 1 : 0 }

    /// A number with no alignment name, kept so it reads back as itself.
    public struct Unknown: Error, Equatable, Sendable {
        /// The number as archived, after any cut.
        public var number: Int
        public init(number: Int) { self.number = number }
    }
}

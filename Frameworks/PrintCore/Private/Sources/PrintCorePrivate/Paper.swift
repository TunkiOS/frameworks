/// Distances from the edges of a sheet, or a rectangle by its edges, in points.
public struct Edges: Equatable, Sendable {
    public var top, left, bottom, right: Double

    public init(top: Double, left: Double, bottom: Double, right: Double) {
        (self.top, self.left, self.bottom, self.right) = (top, left, bottom, right)
    }

    public static let zero = Edges(top: 0, left: 0, bottom: 0, right: 0)

    var value: TicketValue { .list([.real(top), .real(left), .real(bottom), .real(right)]) }

    init?(_ value: TicketValue?) {
        guard let numbers = value?.numbers, numbers.count == 4 else { return nil }
        self.init(top: numbers[0], left: numbers[1], bottom: numbers[2], right: numbers[3])
    }
}

/// A kind of sheet.
public struct PaperModel: Equatable, Sendable {
    public var id: String
    /// The name a person reads.
    public var name: String
    /// The name in a printer's description, which custom papers have none of.
    public var descriptionName: String?
    public var width, height: Double
    public var margins: Edges
    public var printerID: String?
    public var isCustom: Bool

    public init(
        id: String, name: String, descriptionName: String?, width: Double, height: Double, margins: Edges,
        printerID: String? = nil, isCustom: Bool = false
    ) {
        (self.id, self.name, self.descriptionName) = (id, name, descriptionName)
        (self.width, self.height, self.margins) = (width, height, margins)
        (self.printerID, self.isCustom) = (printerID, isCustom)
    }

    /// The paper of a page format that has none.
    public static let unknown = PaperModel(
        id: "Unknown", name: "Unknown", descriptionName: "Unknown", width: 0, height: 0, margins: .zero)

    /// A paper of someone's own making.
    public static func custom(
        id: String?, name: String?, width: Double, height: Double, margins: Edges, printerID: String?
    ) -> PaperModel {
        PaperModel(
            id: id ?? "Unknown", name: name ?? "Unknown", descriptionName: nil, width: width, height: height,
            margins: margins, printerID: printerID, isCustom: true)
    }

    /// The papers of a printer that nothing is known of. US Letter, the first, is the usual one.
    public static let generic: [PaperModel] = {
        let papers: [(String, String, String, Double, Double, Double)] = [
            ("na-letter", "US Letter", "Letter", 612, 792, 40),
            ("na-legal", "US Legal", "Legal", 612, 1008, 40),
            ("iso-a4", "A4", "A4", 595, 842, 41),
            ("iso-a5", "A5", "A5", 420, 595, 18),
            ("jis-b5", "JIS B5", "B5", 516, 729, 18),
            ("iso-b5", "B5", "ISOB5", 499, 709, 18),
            ("na-number-10-envelope", "Envelope #10", "Env10", 297, 684, 40),
            ("iso-designated", "Envelope DL", "EnvDL", 312, 624, 18),
            ("tabloid", "Tabloid", "Tabloid", 792, 1224, 18),
            ("iso-a3", "A3", "A3", 842, 1191, 18),
            ("arch-b", "Tabloid Oversize", "ARCHB", 864, 1296, 18),
            ("ROC 16K", "ROC 16K", "roc16K", 558, 774, 18),
            ("Envelope Choukei 3", "Envelope Choukei 3", "EnvChou3", 340, 666, 18),
            ("super-b", "Super B/A3", "13x19", 936, 1368, 18),
        ]
        return papers.map { id, name, descriptionName, width, height, bottom in
            PaperModel(
                id: id, name: name, descriptionName: descriptionName, width: width, height: height,
                margins: Edges(top: 18, left: 18, bottom: bottom, right: 18), printerID: " ")
        }
    }()

    /// The part that can be printed on. Its top left corner is where measuring starts.
    var pageRect: Edges {
        Edges(top: 0, left: 0, bottom: height - margins.top - margins.bottom, right: width - margins.left - margins.right)
    }

    /// The whole sheet, measured from the printable part's corner.
    var paperRect: Edges {
        Edges(top: -margins.top, left: -margins.left, bottom: height - margins.top, right: width - margins.left)
    }
}

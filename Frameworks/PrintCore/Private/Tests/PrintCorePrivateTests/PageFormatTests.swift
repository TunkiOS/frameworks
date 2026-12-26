import PrintCorePrivate
import Testing

@Suite struct PageFormatTests {
    private let paper = PaperModel.custom(
        id: "my-id", name: "My Name", width: 300, height: 500, margins: Edges(top: 10, left: 20, bottom: 30, right: 40),
        printerID: " ")

    @Test func `an empty format has no paper`() {
        let format = PageFormatModel()
        #expect(format.paper == nil)
        #expect(format.sheetSize == nil)
        #expect(throws: PrintStatus.subTicketNotFound) { try format.rect(.page) }
        #expect(throws: PrintStatus.keyNotFound) { try format.scale() }
    }

    @Test func `a format gives its paper back`() {
        #expect(PageFormatModel(paper: paper).paper == paper)
        for paper in PaperModel.generic { #expect(PageFormatModel(paper: paper).paper == paper) }
    }

    @Test func `US Letter is the usual paper`() throws {
        let format = PageFormatModel.standard
        #expect(format.printerID == nil)
        #expect(try format.rect(.page) == Edges(top: 0, left: 0, bottom: 734, right: 576))
        #expect(try format.rect(.paper) == Edges(top: -18, left: -18, bottom: 774, right: 594))
    }

    @Test(arguments: [
        (1, 100, [460, 240, -10, -20, 490, 280]), (2, 50, [480, 920, -80, -20, 520, 980]),
        (3, 100, [460, 240, -30, -40, 470, 260]), (4, 100, [240, 460, -20, -30, 280, 470]),
        (1, 200, [230, 120, -5, -10, 245, 140]),
    ] as [(UInt16, Double, [Double])])
    func `validation turns and scales`(orientation: UInt16, scale: Double, numbers: [Double]) throws {
        var format = PageFormatModel(paper: paper)
        try format.setOrientation(orientation)
        format.setScale(scale)
        #expect(try format.rect(.adjustedPage) == format.rect(.page))
        let replaced = try format.validate()
        #expect(!replaced)
        #expect(try format.rect(.adjustedPage) == Edges(top: 0, left: 0, bottom: numbers[0], right: numbers[1]))
        #expect(try format.rect(.adjustedPaper) == Edges(top: numbers[2], left: numbers[3], bottom: numbers[4], right: numbers[5]))
        #expect(format.paper == paper)
    }

    @Test(arguments: [0, -5, .nan]) func `a useless scale resets the format`(scale: Double) throws {
        var format = PageFormatModel(paper: paper)
        try format.setOrientation(4)
        format.setScale(scale)
        let replaced = try format.validate()
        #expect(replaced)
        #expect(format == .standard)
    }

    @Test func `there are four orientations`() {
        var format = PageFormatModel.standard
        #expect(throws: PrintStatus.invalidParameter) { try format.setOrientation(0) }
        #expect(throws: PrintStatus.invalidParameter) { try format.setOrientation(5) }
    }

    @Test func `the sheet is turned but not scaled`() throws {
        var format = PageFormatModel(paper: paper)
        format.setScale(50)
        #expect(format.sheetSize?.width == 300)
        try format.setOrientation(2)
        #expect(format.sheetSize?.width == 500)
        #expect(format.sheetSize?.height == 300)
    }

    @Test func `extended data is kept by code`() throws {
        var format = PageFormatModel()
        #expect(throws: PrintStatus.keyNotFound) { try format.extendedData(0x6162_6364) }
        format.setExtendedData(0x6162_6364, [1, 2])
        #expect(try format.extendedData(0x6162_6364) == [1, 2])
        #expect(format.ticket.values["com.apple.print.PageFormatTicket.abcd"] == .data([1, 2]))
    }
}

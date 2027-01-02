import PrintCorePrivate
import Testing

@Suite struct LegacyTests {
    @Test func `a format draws at 72 dots an inch until told otherwise`() throws {
        var format = PageFormatModel.standard
        #expect(try format.resolution() == (72, 72))
        try format.setResolution(horizontal: 300, vertical: 600)
        #expect(try format.resolution() == (300, 600))
        #expect(throws: PrintStatus.invalidParameter) { try format.setResolution(horizontal: 0, vertical: 72) }
        #expect(throws: PrintStatus.invalidParameter) { try format.setResolution(horizontal: 72, vertical: .nan) }
        #expect(try format.resolution() == (300, 600))
        #expect(throws: PrintStatus.keyNotFound) { try PageFormatModel().resolution() }
    }

    @Test func `the physical paper starts at its own corner`() throws {
        var format = PageFormatModel.standard
        #expect(try format.physicalPaper() == Edges(top: 0, left: 0, bottom: 792, right: 612))
        try format.setOrientation(2)
        _ = try format.validate()
        #expect(try format.physicalPaper() == Edges(top: 0, left: 0, bottom: 792, right: 612))
        #expect(throws: PrintStatus.subTicketNotFound) { try PageFormatModel().physicalPaper() }
    }

    @Test func `a new paper size keeps the margins`() throws {
        var format = PageFormatModel.standard
        try format.setPaperSize(width: 400, height: 600)
        #expect(try format.rect(.paper) == Edges(top: -18, left: -18, bottom: 582, right: 382))
        #expect(try format.rect(.page) == Edges(top: 0, left: 0, bottom: 542, right: 364))
        #expect(format.paper?.isCustom == true)
        #expect(format.paper?.id == "na-letter")
        // The adjusted rectangles wait for validation.
        #expect(try format.rect(.adjustedPage) == Edges(top: 0, left: 0, bottom: 734, right: 576))
        #expect(try format.validate() == false)
        #expect(try format.rect(.adjustedPage) == Edges(top: 0, left: 0, bottom: 542, right: 364))
        #expect(try format.scale() == 100)
        var empty = PageFormatModel()
        #expect(throws: PrintStatus.subTicketNotFound) { try empty.setPaperSize(width: 1, height: 1) }
    }

    @Test func `a paper rectangle gives the size and the top and left margins`() throws {
        var format = PageFormatModel.standard
        try format.setPaperRect(Edges(top: -10, left: -20, bottom: 490, right: 280))
        #expect(try format.rect(.paper) == Edges(top: -10, left: -20, bottom: 490, right: 280))
        // The bottom and right margins are US Letter's still: 40 and 18.
        #expect(try format.rect(.page) == Edges(top: 0, left: 0, bottom: 450, right: 262))
        #expect(try format.physicalPaper() == Edges(top: 0, left: 0, bottom: 500, right: 300))
    }

    @Test func `an adjusted page size is turned and scaled back to the sheet`() throws {
        var format = PageFormatModel(paper: .custom(
            id: "a", name: "A", width: 100, height: 200, margins: Edges(top: 10, left: 20, bottom: 30, right: 40), printerID: nil))
        try format.setOrientation(2)
        format.setScale(50)
        try format.setAdjustedPageSize(width: 920, height: 480)
        #expect(format.paper?.width == 300)
        #expect(format.paper?.height == 500)
        #expect(try format.validate() == false)
        #expect(try format.rect(.adjustedPage) == Edges(top: 0, left: 0, bottom: 480, right: 920))
        var upright = PageFormatModel.standard
        try upright.setAdjustedPageSize(width: 500, height: 700)
        #expect(try upright.rect(.page) == Edges(top: 0, left: 0, bottom: 700, right: 500))
        #expect(try upright.physicalPaper() == Edges(top: 0, left: 0, bottom: 758, right: 536))
    }

    @Test func `settings keep a program's own data by its code`() throws {
        var settings = SettingsModel()
        #expect(throws: PrintStatus.keyNotFound) { try settings.extendedData(0x4142_4344) }
        settings.setExtendedData(0x4142_4344, [1, 2, 3])
        settings.setExtendedData(0x4142_4345, [])
        #expect(try settings.extendedData(0x4142_4344) == [1, 2, 3])
        #expect(try settings.extendedData(0x4142_4345) == [])
        #expect(settings.ticket.values["com.apple.print.PrintSettingsTicket.ABCD"] == .data([1, 2, 3]))
    }

    @Test func `a resolution is picked by its code`() {
        let resolutions: [(horizontal: Double, vertical: Double)] = [(300, 300), (600, 300), (72, 72), (1200, 600)]
        #expect(ResolutionChoice(rawValue: 0x6D6E_7267)?.pick(from: resolutions)?.horizontal == 72)
        #expect(ResolutionChoice.highest.pick(from: resolutions)?.horizontal == 1200)
        #expect(ResolutionChoice.lowestSquare.pick(from: resolutions)?.horizontal == 72)
        #expect(ResolutionChoice.highestSquare.pick(from: resolutions)?.horizontal == 300)
        #expect(ResolutionChoice.usual.pick(from: resolutions)?.horizontal == 300)
        #expect(ResolutionChoice.highestSquare.pick(from: [(600, 300)]) == nil)
        #expect(ResolutionChoice.usual.pick(from: []) == nil)
        #expect(ResolutionChoice(rawValue: 1) == nil)
    }

    @Test func `Pascal strings are counted and cut`() {
        #expect(PascalText.bytes("Job") == [3, 0x4A, 0x6F, 0x62])
        #expect(PascalText.bytes("") == [0])
        #expect(PascalText.bytes("é1") == [2, 0x3F, 0x31])
        #expect(PascalText.bytes(String(repeating: "a", count: 300)).count == 256)
        #expect(PascalText.text([3, 0x4A, 0x6F, 0x62, 0x21]) == "Job")
        #expect(PascalText.text([5, 0x4A, 0x6F]) == "Jo")
        #expect(PascalText.text([1, 0x8E]) == "?")
        #expect(PascalText.text([]) == "")
    }
}

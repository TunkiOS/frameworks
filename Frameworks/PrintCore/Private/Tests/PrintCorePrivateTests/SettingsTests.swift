import PrintCorePrivate
import Testing

@Suite struct SettingsTests {
    private func pages(first: UInt32, last: UInt32) throws -> SettingsModel {
        var settings = SettingsModel.standard
        try settings.setFirstPage(first)
        try settings.setLastPage(last)
        return settings
    }

    @Test func `new settings have nothing`() {
        let settings = SettingsModel()
        #expect(throws: PrintStatus.keyNotFound) { try settings.copies() }
        #expect(throws: PrintStatus.keyNotFound) { try settings.pageRange() }
        #expect(settings.destination() == Destination.printer)
    }

    @Test func `the usual settings are one collated copy of every page`() throws {
        let settings = SettingsModel.standard
        #expect(try settings.copies() == 1)
        #expect(try settings.collate())
        #expect(try settings.pageRange() == 1...SettingsModel.everyPage)
        #expect(try settings.lastPage() == SettingsModel.everyPage)
    }

    @Test(arguments: [
        (3, 7, 2, 5, 3, 5), (3, 7, 0, 2, 2, 2), (3, 7, 5, 5, 5, 5), (1, 9, 2, 5, 2, 5), (8, 9, 1, 5, 5, 5), (8, 9, 0, 0, 0, 0),
    ] as [(UInt32, UInt32, UInt32, UInt32, UInt32, UInt32)])
    func `the range moves the chosen pages`(
        first: UInt32, last: UInt32, low: UInt32, high: UInt32, newFirst: UInt32, newLast: UInt32
    ) throws {
        var settings = try pages(first: first, last: last)
        try settings.setPageRange(low, high)
        #expect(try settings.firstPage() == newFirst)
        #expect(try settings.lastPage() == newLast)
    }

    @Test func `printing to the end outlasts a shorter range`() throws {
        var settings = SettingsModel.standard
        try settings.setPageRange(2, 5)
        #expect(try settings.firstPage() == 2)
        #expect(try settings.lastPage() == SettingsModel.everyPage)
    }

    @Test func `a range on empty settings chooses all of it`() throws {
        var settings = SettingsModel()
        try settings.setPageRange(2, 5)
        #expect(try settings.firstPage() == 2)
        #expect(try settings.lastPage() == 5)
    }

    @Test func `pages have to be in the range`() throws {
        var settings = SettingsModel.standard
        try settings.setPageRange(2, 5)
        #expect(throws: PrintStatus.valueOutOfRange) { try settings.setFirstPage(1) }
        #expect(throws: PrintStatus.valueOutOfRange) { try settings.setLastPage(9) }
        #expect(throws: PrintStatus.valueOutOfRange) { try settings.setPageRange(9, 2) }
        #expect(try settings.pageRange() == 2...5)
        // Without a range there is nothing to be in.
        var empty = SettingsModel()
        try empty.setFirstPage(3)
        try empty.setLastPage(2)
        #expect(try empty.lastPage() == 2)
    }

    @Test func `a value of the wrong kind is told from a missing one`() {
        var settings = SettingsModel.standard
        settings.ticket.values[SettingsModel.Key.copies] = .text("x")
        #expect(throws: PrintStatus.invalidType) { try settings.copies() }
    }

    @Test func `no copies are repaired`() throws {
        var settings = SettingsModel.standard
        settings.setCopies(0)
        let repaired = settings.validate(), again = settings.validate()
        #expect(repaired)
        #expect(!again)
        #expect(try settings.copies() == 1)
    }

    @Test func `destinations take formats`() throws {
        #expect(try Destination.formats(Destination.file).count == 2)
        #expect(try Destination.formats(Destination.printer).isEmpty)
        #expect(throws: PrintStatus.notImplemented) { try Destination.formats(Destination.fax) }
        #expect(throws: PrintStatus.valueOutOfRange) { try Destination.formats(0) }
    }

    @Test func `a resolution is named once when both ways are the same`() {
        var settings = SettingsModel()
        settings.setResolution(horizontal: 300, vertical: 300)
        #expect(settings.ticket.values["Resolution"] == .text("300dpi"))
        settings.setResolution(horizontal: 600, vertical: 300)
        #expect(settings.ticket.values["Resolution"] == .text("600x300dpi"))
    }
}

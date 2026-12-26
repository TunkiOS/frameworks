import PrintCorePrivate
import Testing

@Suite struct TicketTests {
    @Test(arguments: [Ticket.Form.full, .minimal]) func `both forms read back`(form: Ticket.Form) {
        let settings = SettingsModel.standard
        #expect(SettingsModel(saved: settings.ticket.saved(as: form)) == settings)
        let format = PageFormatModel.standard
        #expect(PageFormatModel(saved: format.ticket.saved(as: form)) == format)
    }

    @Test func `the full form says who made a value`() {
        let saved = SettingsModel.standard.ticket.saved(as: .full)
        #expect(saved["com.apple.print.PrintSettings.PMCopies"] == .record([
            "com.apple.print.ticket.creator": .text("com.apple.jobticket"),
            "com.apple.print.ticket.itemArray": .list([
                .record(["com.apple.print.PrintSettings.PMCopies": .integer(1), "com.apple.print.ticket.stateFlag": .integer(0)])
            ]),
        ]))
        #expect(saved["com.apple.print.ticket.APIVersion"] == .text("00.20"))
        #expect(saved["com.apple.print.ticket.type"] == .text("com.apple.print.PrintSettingsTicket"))
    }

    @Test func `a record without a type gets one`() {
        let settings = SettingsModel(saved: ["a": .integer(1), "b": .record(["c": .flag(true)])])
        #expect(settings.ticket.values["b"] == .record(["c": .flag(true)]))
        #expect(settings.ticket.values[Ticket.typeKey] == .text(SettingsModel.ticketType))
    }

    @Test func `zlib framing`() throws {
        // RFC 1950's checksum of "Wikipedia" is a published example.
        #expect(ZlibFraming.checksum(Array("Wikipedia".utf8)) == 0x11E6_0398)
        let stream = ZlibFraming.wrap(deflated: [1, 2, 3], plain: Array("Wikipedia".utf8))
        let parts = try #require(ZlibFraming.unwrap(stream))
        #expect(parts.deflated == [1, 2, 3])
        #expect(parts.checksum == 0x11E6_0398)
        #expect(ZlibFraming.unwrap(Array("<?xml version".utf8)) == nil)
        #expect(ZlibFraming.unwrap([0x78, 0x9c]) == nil)
    }
}

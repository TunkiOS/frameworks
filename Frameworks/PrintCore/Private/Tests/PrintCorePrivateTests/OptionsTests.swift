import PrintCorePrivate
import Testing

@Suite struct OptionsTests {
    @Test func `options of empty settings`() {
        #expect(JobOptions.line(SettingsModel()) == "AP_D_InputSlot= collate=False copies=1 pserrorhandler-requested=standard ")
    }

    @Test func `options of the usual settings`() {
        let prefix = "com.apple.print.PrintSettings."
        #expect(JobOptions.line(.standard) == "AP_D_InputSlot= collate=False "
            + "com.apple.print.DocumentTicket.PMSpoolFormat=application/pdf \(prefix)PMCopies..n.=1 "
            + "\(prefix)PMCopyCollate..b.=True \(prefix)PMFirstPage..n.=1 \(prefix)PMLastPage..n.=2147483647 "
            + "\(prefix)PMPageRange..a.0..n.=1 \(prefix)PMPageRange..a.1..n.=2147483647 copies=1 pserrorhandler-requested=standard ")
    }

    @Test func `values are marked with their kind, and quoted for spaces`() {
        var settings = SettingsModel()
        let values: [String: TicketValue] = [
            "k0": .text("plain"), "k1": .text("two words"), "k2": .text("it's"), "k3": .text("a\"b"), "k4": .text("it's two"),
            "k5": .real(1.5), "k6": .real(2), "k7": .flag(false), "k8": .data([0x61, 0x0f]), "k9": .record(["x": .text("y")]),
        ]
        settings.ticket.values.merge(values) { $1 }
        #expect(JobOptions.line(settings) == "AP_D_InputSlot= collate=False copies=1 k0=plain k1='two words' k2=it's k3=a\"b "
            + "k4='it\\'s two' k5..n.=1.5 k6..n.=2 k7..b.=False k8..D.=610f k9..d.x=y pserrorhandler-requested=standard ")
    }

    @Test(arguments: [(0, "one-sided"), (1, "one-sided"), (2, "two-sided-long-edge"), (3, "two-sided-short-edge"), (4, "one-sided")]
        as [(UInt32, String)])
    func `sides`(mode: UInt32, name: String) {
        var settings = SettingsModel()
        settings.setDuplex(mode)
        #expect(JobOptions.line(settings).contains(" sides=\(name) "))
    }

    @Test func `the paper and orientation`() throws {
        var format = PageFormatModel.standard
        #expect(JobOptions.line(SettingsModel(), format: format).contains(" media=Letter "))
        try format.setOrientation(2)
        #expect(JobOptions.line(SettingsModel(), format: format).contains(" orientation-requested=5 "))
        let paper = PaperModel.custom(id: nil, name: nil, width: 300, height: 500.05, margins: .zero, printerID: nil)
        #expect(JobOptions.line(SettingsModel(), format: PageFormatModel(paper: paper)).contains(" media=Custom.300.00x500.05 "))
    }
}

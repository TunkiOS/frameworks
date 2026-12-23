import Testing
@testable import ToneKitPrivate

private let files = ToneFiles(
    ringtones: ["Radar.m4r", "Radial-EncoreInfinitum.m4r", "Reflection.m4r", "Arpeggio-EncoreInfinitum.m4r", "Reflection-EncoreInfinitum.m4r", "Alarm.m4r", "Info.plist"],
    newAlerts: ["Rebound-EncoreInfinitum.caf", "Antic-EncoreInfinitum.caf"], modernAlerts: ["Note.m4r", "Chord.m4r", "Aurora.m4r"], classicAlerts: ["Tri-Tone.m4r", "Swoosh.m4r", "Bell.m4r"])

@Suite struct ToneListTests {
    @Test func ringtones() {
        for type in [1, 13, 14, 28] {
            let lists = ToneLists(type: type, files: files)
            #expect(lists.main == [PickedTone("system:Arpeggio", "Arpeggio"), PickedTone("system:Radial", "Radial"), PickedTone("system:Reflection", "Reflection")])
            #expect(lists.classic == [PickedTone("system:Alarm", "Alarm"), PickedTone("system:Radar", "Radar")])
        }
    }
    @Test func alerts() {
        let lists = ToneLists(type: 2, files: files)
        #expect(lists.main == [
            PickedTone("texttone:Antic", "Antic"), PickedTone("texttone:Calendar Alert", "Chord"), PickedTone("texttone:Note", "Note"), PickedTone("texttone:Rebound", "Rebound"),
        ])
        #expect(lists.classic == [
            PickedTone("texttone:Aurora", "Aurora"), PickedTone("texttone:Bell", "Bell"), PickedTone("texttone:Sent Mail", "Swoosh"), PickedTone("texttone:Tri-tone", "Tri-tone"),
        ])
    }
    @Test func apps() {
        let lists = ToneLists(type: 17, files: files)
        #expect(lists.main.map(\.name) == ["Tri-tone", "Antic", "Chord", "Note", "Rebound"] && lists.classic.map(\.name) == ["Aurora", "Bell", "Swoosh"])
    }
    @Test func noType() {
        #expect(ToneLists(type: 0, files: files) == ToneLists() && ToneLists(type: 30, files: files) == ToneLists() && ToneLists(type: -1, files: files) == ToneLists())
    }
}

@Suite struct ToneChoiceTests {
    private static let names = [
        "<default>": "Reflection", "<none>": "None", "system:Radial": "Radial", "system:Reflection": "Reflection", "system:Radar": "Radar", "system:Arpeggio": "Arpeggio",
        "system:Alarm": "Alarm", "system:Radial-EncoreInfinitum": "Radial-EncoreInfinitum", "texttone:Note": "Note", "texttone:Calendar Alert": "Chord", "texttone:Reminder Alert": "Chord",
    ]
    private func choice(_ type: Int = 13, _ usual: String? = "system:Radial") -> ToneChoice {
        ToneChoice(lists: ToneLists(type: type, files: files), usualTone: usual) { Self.names[$0] }
    }
    /// The titles, as "Classic[…]" and "-" for those without.
    private func titles(_ choice: ToneChoice) -> [String] {
        func title(_ row: ToneChoice.Row) -> String {
            switch row {
            case .heading(let title): "#" + title
            case .tone(_, let title): title
            case .classics(let rows): "Classic[" + rows.map(title).joined(separator: ",") + "]"
            case .separator: "-"
            }
        }
        return choice.rows.map(title)
    }

    @Test func rows() {
        var choice = choice()
        let tones = ["Radial (Default)", "Arpeggio", "Reflection", "Classic[Alarm,Radar]"]
        #expect(titles(choice) == tones + ["-", "None"] && choice.selection == "<none>" && choice.selectedPlace == .init(row: 5))
        choice.noneAtTop = true
        #expect(titles(choice) == ["None", "-"] + tones)
        choice.showsNone = false
        #expect(titles(choice) == tones)
        choice.showsDefault = true
        #expect(titles(choice) == ["#Default", "Radial", "-", "Arpeggio", "Radial", "Reflection", "Classic[Alarm,Radar]"])
    }
    @Test func defaults() {
        var choice = choice()
        choice.defaultTone = "system:Radar"
        #expect(titles(choice) == ["Arpeggio", "Radial", "Reflection", "Classic[Radar (Default),Alarm]", "-", "None"])
        choice.defaultTone = nil
        #expect(choice.defaultTone == "system:Radial")
        #expect(titles(self.choice(1, "<default>")).first == "Reflection (Default)" && titles(self.choice(5, "<none>")).first == "Antic")
    }
    @Test func selecting() {
        var choice = choice()
        choice.select("system:Radar")
        #expect(choice.selection == "system:Radar" && choice.selectedPlace == .init(row: 3, classic: 1))
        choice.select("<default>")
        #expect(choice.selection == "<default>" && choice.selectedPlace == .init(row: 2))
        // An alert that goes by another name.
        var alerts = self.choice(2, "texttone:Note")
        alerts.select("texttone:Reminder Alert")
        #expect(alerts.selection == "texttone:Reminder Alert" && alerts.selectedPlace == .init(row: 2))
    }
    /// What each identifier gives, with and without a group for the default and silence, and the name of the marked tone.
    @Test func results() {
        let asked = [nil, "system:Radial", "system:Radial-EncoreInfinitum", "<none>", "bogus", "system:Radar"]
        func check(_ showsDefault: Bool, _ showsNone: Bool, _ expected: [(String?, String?)], line: Int = #line) {
            for (identifier, expected) in zip(asked, expected) {
                var choice = choice()
                (choice.showsDefault, choice.showsNone) = (showsDefault, showsNone)
                choice.select("system:Arpeggio")
                let isOther = choice.select(identifier)
                var marked: String?
                if let place = choice.selectedPlace {
                    var row = choice.rows[place.row]
                    if case .classics(let rows) = row, let classic = place.classic { row = rows[classic] }
                    if case .tone(let tone, _) = row { marked = tone.name }
                }
                #expect((choice.selection, marked) == expected, "line \(line): \(identifier ?? "nil")")
                #expect(isOther == (identifier != nil && expected.0 != identifier))
            }
        }
        check(false, false, [(nil, "Radial"), (nil, "Radial"), (nil, nil), (nil, nil), (nil, nil), ("system:Radar", "Radar")])
        check(false, true, [(nil, "Radial"), (nil, "Radial"), ("<none>", "None"), ("<none>", "None"), ("<none>", "None"), ("system:Radar", "Radar")])
        check(true, false, [(nil, "Radial"), ("system:Radial", "Radial"), (nil, "Radial"), (nil, "Radial"), (nil, "Radial"), ("system:Radar", "Radar")])
        check(true, true, [(nil, "Radial"), ("system:Radial", "Radial"), (nil, "Radial"), ("<none>", "None"), (nil, "Radial"), ("system:Radar", "Radar")])
    }
    @Test func picking() {
        var choice = choice()
        choice.pick("system:Radial")
        #expect(choice.selection == "system:Radial" && choice.selectedPlace == .init(row: 0))
    }
    @Test func nothingPicked() {
        var choice = choice()
        choice.showsDefault = true
        #expect(choice.selection == nil && choice.selectedPlace == .init(row: 1))
        choice.select("system:Arpeggio")
        choice.select("bogus")
        #expect(choice.selection == nil)
        choice.select("<none>")
        #expect(choice.selection == "<none>")
        choice.showsNone = false
        #expect(choice.selection == nil)
        choice.select("<none>")
        #expect(choice.selection == nil)
    }
    @Test func keepsATone() {
        var choice = choice()
        choice.select("system:Radar")
        choice.noneAtTop = true
        choice.showsNone = false
        choice.showsDefault = true
        choice.defaultTone = "system:Radar"
        #expect(choice.selection == "system:Radar")
    }
    @Test func empty() {
        let choice = choice(0, nil)
        #expect(choice.rows.isEmpty && !choice.showsNone && choice.selection == nil && choice.selectedPlace == nil && choice.defaultTone == nil)
    }
}

import GraphiteCore
import HIToolboxPrivate
import Testing

// The order HIAboutBox looks for its strings in is the one its header gives.

@Suite struct AboutBoxTests {

    private let information = ["CFBundleName": "App", "CFBundleVersion": "1.0", "CFBundleGetInfoString": "Copyright"]

    @Test func theApplicationsOwnStrings() {
        let box = AboutBox(file: { _ in nil }, options: { _ in nil }, information: { information[$0] })
        #expect(box.name == "App" && box.version == "1.0" && box.copyright == "Copyright" && box.description == "")
    }

    @Test func theFileComesBeforeTheOptions() {
        let options = ["HIAboutBoxName": "Option", "HIAboutBoxVersion": "2.0", "HIAboutBoxDescription": "Says"]
        let box = AboutBox(file: { ["HIAboutBoxName": "File"][$0] }, options: { options[$0] }, information: { information[$0] })
        #expect(box.name == "File" && box.version == "2.0" && box.copyright == "Copyright" && box.description == "Says")
    }

    @Test func stringsAreOverOneAnother() {
        var box = AboutBox(file: { _ in nil }, options: { _ in nil }, information: { _ in nil })
        #expect(box.layout.lines.isEmpty)
        box.name = "App"
        box.description = String(repeating: "a", count: 40)
        box.copyright = "Copyright"
        let (lines, height) = box.layout
        #expect(lines.map(\.text) == ["App", box.description, "Copyright"])
        #expect(zip(lines, lines.dropFirst()).allSatisfy { $0.bounds.bottom < $1.bounds.top })
        #expect(lines[1].bounds.bottom - lines[1].bounds.top == 2 * (lines[0].bounds.bottom - lines[0].bounds.top))
        #expect(lines.allSatisfy { $0.bounds.right < AboutBox.width } && height > lines[2].bounds.bottom)
    }
}

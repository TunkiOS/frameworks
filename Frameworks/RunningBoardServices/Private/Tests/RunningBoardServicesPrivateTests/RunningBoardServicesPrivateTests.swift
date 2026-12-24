import Testing
@testable import RunningBoardServicesPrivate

/// The texts and codes are those of Apple's RunningBoardServices on macOS 27.0.
@Suite struct SubjectTests {
    @Test func processes() throws {
        let plain = try #require(Subject(process: 77)), part = try #require(Subject(process: 77, environment: "env.one"))
        #expect(plain.summary == "77" && part.summary == "77<env.one>")
        #expect(Subject(process: 5, environment: "")?.summary == "5<>")
        #expect(plain != part && plain == Subject(process: 77, environment: nil) && part == Subject(process: 77, environment: "env.one"))
        #expect(plain.details(type: "RBSTarget", address: "0x1") == "<RBSTarget: 0x1; pid: 77; identity: (null); environment: (null)>")
        #expect(part.details(type: "RBSTarget", address: "0x1") == "<RBSTarget: 0x1; pid: 77; identity: (null); environment: env.one>")
    }
    @Test(arguments: [0, -1, -2, Int32.min]) func noSuchProcess(number: Int32) {
        #expect(Subject(process: number) == nil && Subject(process: number, environment: "e") == nil)
    }
    @Test func system() {
        #expect(Subject.system.summary == "system" && Subject.system.process == nil && Subject.system != Subject(process: 1))
        #expect(Subject.system.details(type: "RBSTarget", address: "0x2") == "<RBSTarget: 0x2; pid: (n/a); identity: (null); environment: (null)>")
    }
    @Test func attributes() {
        #expect(attributeSummary(type: "RBSDomainAttribute", domain: "d.o", name: "N", sourceEnvironment: "src")
            == #"<RBSDomainAttribute| domain:"d.o" name:"N" sourceEnvironment:"src">"#)
        #expect(attributeSummary(type: "RBSDomainAttribute", domain: nil, name: nil, sourceEnvironment: nil)
            == #"<RBSDomainAttribute| domain:"(null)" name:"(null)" sourceEnvironment:"(null)">"#)
    }
}

@Suite struct HoldTests {
    @Test func takenAndEnded() {
        var hold = Hold()
        #expect(hold.phase == .fresh)
        #expect(hold.acquire(attributeCount: 1, targetIsThisProcess: true) == nil && hold.phase == .held)
        #expect(hold.acquire(attributeCount: 1, targetIsThisProcess: true) == nil && hold.phase == .held)
        hold.end()
        #expect(hold.phase == .ended)
        #expect(hold.acquire(attributeCount: 1, targetIsThisProcess: true) == .ended && hold.phase == .ended)
        hold.end()
        #expect(hold.phase == .ended)
    }
    @Test func endedBeforeTaken() {
        var hold = Hold()
        hold.end()
        #expect(hold.acquire(attributeCount: 3, targetIsThisProcess: true) == .ended)
    }
    @Test(arguments: [(0, true, Hold.Refusal.empty), (0, false, .empty), (2, false, .foreign)])
    func refused(count: Int, own: Bool, refusal: Hold.Refusal) {
        var hold = Hold()
        #expect(hold.acquire(attributeCount: count, targetIsThisProcess: own) == refusal && hold.phase == .ended)
        #expect(hold.acquire(attributeCount: 1, targetIsThisProcess: true) == .ended)
    }
    @Test func codes() {
        #expect(Hold.Refusal.ended.code == 1 && Hold.Refusal.empty.code == 2 && Hold.Refusal.foreign.code == 2)
        #expect(Hold.Refusal.ended.reason == "Assertion has already been invalidated")
        #expect(Hold.Refusal.empty.reason == "Cannot acquire an assertion with no attributes")
    }
}

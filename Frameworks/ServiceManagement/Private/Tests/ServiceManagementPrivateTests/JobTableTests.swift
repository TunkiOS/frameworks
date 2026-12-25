import Testing
import ServiceManagementPrivate

private func job(_ label: String, program: String? = "/bin/sh", arguments: [String] = []) -> Job {
    var entries: [String: PropertyValue] = ["Label": .string(label)]
    if let program { entries["Program"] = .string(program) }
    if !arguments.isEmpty { entries["ProgramArguments"] = .list(arguments.map(PropertyValue.string)) }
    guard case .success(let job) = Job.read(.table(entries)) else { fatalError("the test's job does not read") }
    return job
}

@Suite struct JobTableTests {
    @Test func takesAndForgets() {
        var table = JobTable()
        #expect(table.labels.isEmpty)
        let refused = table.add(job("b"))
        let alsoTaken = table.add(job("a"))
        #expect(refused == nil && alsoTaken == nil)
        #expect(table.labels == ["a", "b"])
        let removed = table.remove("a")
        #expect(removed?.job.label == "a")
        let again = table.remove("a")
        #expect(again == nil)
        #expect(table.labels == ["b"])
    }

    @Test func refusesATakenLabel() {
        var table = JobTable()
        _ = table.add(job("a", program: "/bin/first"))
        let refused = table.add(job("a", program: "/bin/second"))
        #expect(refused == .internalFailure)
        #expect(table.record("a")?.job.program == "/bin/first")
    }

    @Test func followsTheProcess() {
        var table = JobTable()
        _ = table.add(job("a"))
        #expect(table.record("a")?.processID == nil)
        #expect(table.record("a")?.lastExitStatus == 0)
        table.started("a", processID: 41)
        #expect(table.record("a")?.processID == 41)
        table.exited("a", processID: 99, status: 7)
        #expect(table.record("a")?.processID == 41)
        table.exited("a", processID: 41, status: 768)
        #expect(table.record("a")?.processID == nil)
        #expect(table.record("a")?.lastExitStatus == 768)
    }

    @Test func ignoresAnUnknownLabel() {
        var table = JobTable()
        table.started("nobody", processID: 5)
        table.exited("nobody", processID: 5, status: 1)
        #expect(table.labels.isEmpty)
        #expect(table.description(of: "nobody") == nil)
    }

    @Test func anOldProcessDoesNotTouchANewJob() {
        var table = JobTable()
        _ = table.add(job("a"))
        table.started("a", processID: 10)
        _ = table.remove("a")
        _ = table.add(job("a"))
        table.started("a", processID: 11)
        table.exited("a", processID: 10, status: 9)
        #expect(table.record("a")?.processID == 11)
        #expect(table.record("a")?.lastExitStatus == 0)
    }

    @Test func describes() {
        var table = JobTable()
        _ = table.add(job("a", program: "/bin/sh", arguments: ["sh", "-c", "true"]))
        _ = table.add(job("b", program: nil, arguments: ["true"]))
        #expect(table.description(of: "a") == [
            "Label": .string("a"), "Program": .string("/bin/sh"), "LastExitStatus": .number(0),
            "ProgramArguments": .list([.string("sh"), .string("-c"), .string("true")]),
        ])
        #expect(table.description(of: "b")?["Program"] == nil)
        table.started("a", processID: 123)
        #expect(table.description(of: "a")?["PID"] == .number(123))
        table.exited("a", processID: 123, status: 256)
        #expect(table.description(of: "a")?["PID"] == nil)
        #expect(table.description(of: "a")?["LastExitStatus"] == .number(256))
    }
}

import Testing
import ServiceManagementPrivate

private func job(_ entries: [String: PropertyValue]) -> Job? { try? Job.read(.table(entries)).get() }

private func failure(_ value: PropertyValue?) -> JobError? {
    if case .failure(let error) = Job.read(value) { error } else { nil }
}

@Suite struct JobTests {
    // Observed on macOS 27.0 with calls that can make no job: a string in place of the dictionary is refused
    // with 3, and an empty dictionary or one with a program and no label with 10.
    @Test func refusals() {
        #expect(failure(nil) == .invalidSignature)
        #expect(failure(.string("not a dictionary")) == .invalidSignature)
        #expect(failure(.list([])) == .invalidSignature)
        #expect(failure(.table([:])) == .invalidPlist)
        #expect(failure(.table(["Program": .string("/usr/bin/true")])) == .invalidPlist)
        #expect(failure(.table(["Label": .number(4), "Program": .string("/usr/bin/true")])) == .invalidPlist)
        #expect(failure(.table(["Label": .string(""), "Program": .string("/usr/bin/true")])) == .invalidPlist)
        #expect(failure(.table(["Label": .string("a")])) == .invalidPlist)
        #expect(failure(.table(["Label": .string("a"), "ProgramArguments": .list([])])) == .invalidPlist)
        #expect(failure(.table(["Label": .string("a"), "ProgramArguments": .list([.number(1)])])) == .invalidPlist)
    }

    @Test func errorNumbers() {
        #expect(JobError.internalFailure.rawValue == 2)
        #expect(JobError.invalidSignature.rawValue == 3)
        #expect(JobError.authorizationFailure.rawValue == 4)
        #expect(JobError.invalidPlist.rawValue == 10)
        #expect(JobError.domain == "CFErrorDomainLaunchd")
        #expect(JobDomain.system == "kSMDomainSystemLaunchd")
        #expect(JobDomain.user == "kSMDomainUserLaunchd")
    }

    @Test func programAlone() {
        let read = job(["Label": .string("a"), "Program": .string("/bin/echo")])
        #expect(read?.label == "a")
        #expect(read?.executable == "/bin/echo")
        #expect(read?.argumentVector == ["/bin/echo"])
        #expect(read?.environment == [:])
        #expect(read?.workingDirectory == nil)
    }

    @Test func argumentsAlone() {
        let read = job(["Label": .string("a"), "ProgramArguments": .list([.string("echo"), .string("hello")])])
        #expect(read?.program == nil)
        #expect(read?.executable == "echo")
        #expect(read?.argumentVector == ["echo", "hello"])
    }

    @Test func programAndArguments() {
        let read = job(["Label": .string("a"), "Program": .string("/bin/sh"),
                        "ProgramArguments": .list([.string("shell"), .string("-c"), .string("true")])])
        #expect(read?.executable == "/bin/sh")
        #expect(read?.argumentVector == ["shell", "-c", "true"])
    }

    @Test func otherEntries() {
        let read = job(["Label": .string("a"), "Program": .string("/bin/sh"), "WorkingDirectory": .string("/tmp"),
                        "EnvironmentVariables": .table(["A": .string("1"), "B": .number(2)]),
                        "KeepAlive": .flag(true), "StartInterval": .number(10)])
        #expect(read?.workingDirectory == "/tmp")
        #expect(read?.environment == ["A": "1"])
    }

    @Test func environmentOverTheSubmitters() {
        let read = job(["Label": .string("a"), "Program": .string("/bin/sh"),
                        "EnvironmentVariables": .table(["HOME": .string("/elsewhere"), "ZED": .string("z"), "ADD": .string("a=b")])])
        let merged = read?.environment(over: ["PATH=/bin", "HOME=/home", "EMPTY=", "HOME=/twice"])
        #expect(merged == ["PATH=/bin", "HOME=/elsewhere", "EMPTY=", "ADD=a=b", "ZED=z"])
    }

    @Test func environmentUnchangedWithoutVariables() {
        let read = job(["Label": .string("a"), "Program": .string("/bin/sh")])
        #expect(read?.environment(over: ["A=1", "B=2"]) == ["A=1", "B=2"])
        #expect(read?.environment(over: []) == [])
    }
}

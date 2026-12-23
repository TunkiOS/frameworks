import Testing
@testable import IOKitPrivate

@Suite struct PowerTests {
    private typealias Assertions = PowerAssertions<Double, String>

    @Test func inhibitions() {
        func inhibition(_ type: String) -> PowerInhibition { PowerAssertion<Double, String>(type: type, name: "a", start: 0).inhibition }
        #expect(inhibition("PreventUserIdleSystemSleep") == .idleSleep && inhibition("NoIdleSleepAssertion") == .idleSleep)
        #expect(inhibition("PreventUserIdleDisplaySleep") == [.idleSleep, .displaySleep] && inhibition("Zz") == [])
        #expect(Assertions.isType("PreventSystemSleep") && !Assertions.isType("Zz"))
    }

    @Test func assertions() throws {
        var assertions = Assertions()
        let refused = assertions.add(.init(type: "Zz", name: "a", start: 0)), added = assertions.add(.init(type: "PreventUserIdleSystemSleep", name: "a", start: 1))
        let one = try #require(added)
        #expect(refused == nil && one != 0 && assertions.identifiers == [one] && assertions[one]?.start == 1 && assertions.levels["PreventUserIdleSystemSleep"] == 255)
        let changed = assertions.change(one) { $0.level = 0 }, missing = assertions.change(one + 5) { $0.level = 0 }
        #expect(changed && !missing && assertions[one]?.inhibition == [] && assertions.levels["PreventUserIdleSystemSleep"] == 0)
        assertions.retain(one)
        let first = assertions.release(one), isLeft = assertions[one] != nil, second = assertions.release(one), third = assertions.release(one)
        #expect(first && isLeft && second && !third && assertions.identifiers.isEmpty)
    }

    @Test func timeouts() throws {
        var assertions = Assertions()
        func add(_ action: PowerAssertion<Double, String>.Timeout?) throws -> UInt32 {
            var assertion = PowerAssertion<Double, String>(type: "PreventUserIdleSystemSleep", name: "a", start: 0)
            assertion.timeoutAction = action
            let added = assertions.add(assertion)
            return try #require(added)
        }
        let (logged, off, released) = try (add(.log), add(.turnOff), add(.release))
        for identifier in [logged, off, released] { assertions.expire(identifier) }
        #expect(assertions[logged]?.level == 255 && assertions[off]?.level == 0 && assertions[released] == nil)
    }

    @Test func battery() throws {
        #expect(Battery(level: -1, isDischarging: false) == nil)
        let charging = try #require(Battery(level: 0.804, isDischarging: false)), full = try #require(Battery(level: 1, isDischarging: false))
        #expect(charging.charge == 80 && charging.isCharging && !full.isCharging && full.description["Is Charged"] == .boolean(true))
        func warning(_ level: Double, _ isDischarging: Bool = true) -> Int32 { Battery.warning(for: Battery(level: level, isDischarging: isDischarging)) }
        #expect(warning(0.5) == 1 && warning(0.2) == 2 && warning(0.05) == 3 && warning(0.05, false) == 1 && Battery.warning(for: nil) == 1)
        #expect(Battery.timeRemaining(for: nil) == -2 && Battery.timeRemaining(for: charging) == -2 && Battery.timeRemaining(for: Battery(level: 0.5, isDischarging: true)) == -1)
        #expect(Battery(level: 0.5, isDischarging: true)?.description["Power Source State"] == .string("Battery Power"))
    }
}

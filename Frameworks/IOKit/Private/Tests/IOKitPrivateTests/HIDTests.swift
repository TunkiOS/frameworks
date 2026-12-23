import Testing
@testable import IOKitPrivate

@Suite struct HIDTests {
    private func byte(minimum: Int = 0, maximum: Int = 255, size: UInt32 = 8) -> HIDElement {
        HIDElement(cookie: 5, kind: .axis, usagePage: 1, usage: 0x30, minimum: minimum, maximum: maximum, size: size)
    }

    @Test func gamepad() {
        let pad = GamepadLayout.makeElements()
        #expect(pad.family.count == 22 && pad.family.map(\.cookie) == Array(1...22) && pad.children.allSatisfy { $0.parent === pad })
        var state = GamepadState()
        #expect(GamepadLayout.report(of: GamepadLayout.values(of: state)) == [UInt8](repeating: 0, count: 12))
        state.buttons = 0b10_0000_0001
        state.leftStick = (-1, 1)
        state.triggers = (0.5, 2)
        let values = GamepadLayout.values(of: state), report = GamepadLayout.report(of: values)
        #expect(values.count == 21 && values[0] == 1 && values[1] == 0 && values[9] == 1)
        #expect(values.contains(32767) && values.last == 255 && report.count == GamepadLayout.reportSize && report[0...1] == [1, 2] && report.last == 255)
        let entry = GamepadLayout.entry(port: 3)
        #expect(entry.className == "IOHIDDevice" || entry.conforms(to: "IOHIDDevice"))
        #expect(HIDDeviceQuery.device(entry.properties, hasUsage: 5, page: 1) && !HIDDeviceQuery.device(entry.properties, hasUsage: 6, page: 1))
    }

    @Test func devices() {
        let pair: (Int64, Int64) -> RegistryValue = { .dictionary(["DeviceUsagePage": .integer($0), "DeviceUsage": .integer($1)]) }
        let device: [String: RegistryValue] = ["VendorID": .integer(9), "PrimaryUsage": .integer(6), "DeviceUsagePairs": .array([pair(1, 6), pair(12, 1)])]
        func matches(_ query: [String: RegistryValue]) -> Bool { HIDDeviceQuery.device(device, matches: query) }
        #expect(matches([:]) && matches(["Nope": .integer(1)]) && matches(["VendorID": .integer(9)]) && !matches(["VendorID": .string("9")]) && !matches(["ProductID": .integer(1)]))
        #expect(matches(["DeviceUsagePage": .integer(12)]) && matches(["DeviceUsagePage": .integer(1), "DeviceUsage": .integer(6)]) && !matches(["DeviceUsagePage": .integer(1), "DeviceUsage": .integer(1)]))
        // A usage says nothing without its page.
        #expect(matches(["DeviceUsage": .integer(77)]))
        #expect(matches(["DeviceUsagePairs": .array([pair(1, 2), pair(1, 6)])]) && !matches(["DeviceUsagePairs": .array([pair(1, 2)])]))
    }

    @Test func elements() {
        let element = byte()
        #expect(element.matches([:]) && element.matches(["UsagePage": .integer(1), "Usage": .integer(0x30), "ElementCookie": .integer(5), "Type": .integer(3), "ReportID": .integer(0)]))
        #expect(element.matches(["UsageMin": .integer(0x30), "UsageMax": .integer(0x39)]) && !element.matches(["UsageMin": .integer(0x31)]))
        #expect(!element.matches(["UsagePage": .string("1")]) && element.matches(["Min": .integer(77), "IsArray": .boolean(true)]))
        let description = GamepadLayout.makeElements().description
        #expect(description["Type"] == .integer(513) && description["Elements"]?.alternatives.count == 21 && element.description["Max"] == .integer(255))
    }

    @Test func readings() throws {
        #expect(HIDReading(300, of: byte(), at: 7) == HIDReading(44, of: byte(), at: 7))
        #expect(HIDReading(0xFF, of: byte(), at: 0).integer == 255 && HIDReading(0xFF, of: byte(minimum: -128, maximum: 127), at: 0).integer == -1)
        let wide = byte(maximum: 65535, size: 16)
        #expect(try #require(HIDReading([1], of: wide, at: 0)).bytes == [1, 0] && HIDReading([1, 2, 3], of: wide, at: 0)?.integer == 0x201 && HIDReading([], of: wide, at: 0) == nil)
        let none = HIDReading(200, of: .empty, at: 0)
        #expect(none.bytes.isEmpty && none.integer == 0 && none.physical(of: .empty).isNaN)
    }

    /// The numbers are those IOHIDValueGetScaledValue gave for an element of 8 bits, on macOS 27.0.
    @Test func calibration() {
        let element = byte()
        func scaled(_ value: Int) -> Double { (HIDReading(value, of: element, at: 0).calibrated(of: element) * 10000).rounded() / 10000 }
        #expect(scaled(150) == 150)
        (element.calibration.minimum, element.calibration.maximum) = (-100, 100)
        #expect([0, 255, 150, 300].map(scaled) == [-100, 100, 17.6471, -65.4902])
        (element.calibration.saturationMinimum, element.calibration.saturationMaximum) = (50, 150)
        #expect([50, 20, 100, 150, 180].map(scaled) == [-100, -100, 0, 100, 100])
        (element.calibration.deadZoneMinimum, element.calibration.deadZoneMaximum) = (90, 110)
        #expect([90, 100, 110, 75, 130].map(scaled) == [0, 0, 0, -37.5, 50])
        element.calibration.granularity = 10
        #expect([75, 76, 130].map(scaled) == [-40, -40, 50])
    }

    @Test func queue() {
        var queue = HIDValueQueue<Int>(depth: 2)
        let early = queue.add(1)
        queue.isStarted = true
        let first = queue.add(2), second = queue.add(3), lost = queue.add(4)
        #expect(!early && first && !second && !lost && Array(queue.values) == [2, 3])
        let (one, two, none) = (queue.next(), queue.next(), queue.next())
        #expect(one == 2 && two == 3 && none == nil)
    }
}

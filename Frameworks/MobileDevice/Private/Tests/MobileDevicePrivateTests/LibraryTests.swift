import Foundation
import Testing
@testable import MobileDevicePrivate

@Test func propertyListsCrossLibplistUnchanged() throws {
    let date = Date(timeIntervalSinceReferenceDate: 600_000_000)
    let value: [String: Any] = ["name": "Phone", "count": 3, "ratio": 1.5, "on": true, "bytes": Data([1, 2, 3]),
                                "when": date, "list": ["a", "b"], "nested": ["key": "value"]]
    let node = try #require(PropertyListNode(value))
    let back = try #require(node.value as? [String: Any])
    #expect(back["name"] as? String == "Phone")
    #expect(back["count"] as? Int == 3)
    #expect(back["ratio"] as? Double == 1.5)
    #expect(back["on"] as? Bool == true)
    #expect(back["bytes"] as? Data == Data([1, 2, 3]))
    #expect(back["when"] as? Date == date)
    #expect(back["list"] as? [String] == ["a", "b"])
    #expect((back["nested"] as? [String: String]) == ["key": "value"])
    let xml = try #require(node.xml)
    #expect(String(decoding: xml, as: UTF8.self).contains("<key>name</key>"))
}

@Test func valuesThatAreNotPropertyListsMakeNoNode() {
    #expect(PropertyListNode(NSObject()) == nil)
    #expect(PropertyListNode.node(fromXML: []) == nil)
    #expect(PropertyListNode.node(fromXML: Array("not a property list".utf8)) == nil)
}

@Test func lockdownFailuresUseTheErrorMapping() {
    #expect(MobileDeviceError.lockdown(-17) == MobileDeviceError(AMDError.passwordProtected))
    #expect(MobileDeviceError.lockdown(-26).code == AMDError.startService)
}

@Test func aDeviceThatIsNotAttachedCannotBeOpened() {
    #expect(throws: MobileDeviceError(AMDError.notConnected)) {
        _ = try IDevice(udid: "0000-NOT-ATTACHED-0000", network: false)
    }
}

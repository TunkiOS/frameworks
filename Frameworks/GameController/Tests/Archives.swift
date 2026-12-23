import Foundation
import GameController

// The archived gamepads are deprecated, and most of what reads them isn't for Swift: the classes are reached by name.

@available(macOS, deprecated: 10.15)
@available(iOS, deprecated: 13.0)
func archiveTests() {
    let pad = GCController.withExtendedGamepad().extendedGamepad!
    pad.buttonA.setValue(0.5)
    pad.leftThumbstickButton!.setValue(1)
    let snapshot = pad.saveSnapshot()
    check(snapshot.snapshotData.count == 63 && snapshot.buttonA.value == 0.5 && snapshot.leftThumbstickButton!.isPressed, "archives")
    check(snapshot.controller == nil && snapshot.allElements.count == 34, "archives")
    let data = snapshot.snapshotData
    snapshot.buttonA.setValue(1)
    check(snapshot.snapshotData == data, "archives")
    snapshot.snapshotData = data
    check(snapshot.buttonA.value == 0.5, "archives")

    var values = GCExtendedGamepadSnapshotData()
    check(GCExtendedGamepadSnapshotDataFromNSData(&values, data) && values.version == 0x101 && values.size == 63 && values.buttonA == 0.5, "archives")
    check(NSDataFromGCExtendedGamepadSnapshotData(&values) == data, "archives")
    check(!GCExtendedGamepadSnapshotDataFromNSData(&values, nil) && !GCExtendedGamepadSnapshotDataFromNSData(nil, data), "archives")
    var older = GCExtendedGamepadSnapShotDataV100()
    check(!GCExtendedGamepadSnapShotDataV100FromNSData(&older, data), "archives")
    check(GCExtendedGamepadSnapshotDataFromNSData(&values, Data()) && values.size == 0, "archives")

    var micro = GCMicroGamepadSnapshotData(version: 0x100, size: 20, dpadX: 0, dpadY: 1, buttonA: 0, buttonX: 1)
    let archived = NSDataFromGCMicroGamepadSnapshotData(&micro)!
    check(archived.count == 20 && GCMicroGamepadSnapshot(snapshotData: archived).dpad.up.value == 1, "archives")
}

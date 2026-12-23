/// The battery, as far as the platform knows it.
public struct Battery: Equatable, Sendable {
    /// In percent.
    public var charge: Int
    public var isDischarging: Bool

    /// Nil if the platform has no battery, for which it gives a level below zero.
    public init?(level: Double, isDischarging: Bool) {
        guard level >= 0 else { return nil }
        charge = Int((min(level, 1) * 100).rounded())
        self.isDischarging = isDischarging
    }

    public var isCharging: Bool { !isDischarging && charge < 100 }

    /// The description among the power sources.
    public var description: [String: RegistryValue] {
        [
            "Name": .string("InternalBattery-0"), "Type": .string("InternalBattery"), "Transport Type": .string("Internal"),
            "Power Source ID": .integer(1), "Is Present": .boolean(true), "Current Capacity": .integer(Int64(charge)), "Max Capacity": .integer(100),
            "Is Charging": .boolean(isCharging), "Is Charged": .boolean(!isDischarging && charge == 100),
            "Power Source State": .string(isDischarging ? "Battery Power" : "AC Power"),
            // Below zero is a time that isn't known.
            "Time to Empty": .integer(isDischarging ? -1 : 0), "Time to Full Charge": .integer(isCharging ? -1 : 0),
        ]
    }

    /// The properties of the battery's entry in the registry.
    public var properties: [String: RegistryValue] {
        [
            "BatteryInstalled": .boolean(true), "CurrentCapacity": .integer(Int64(charge)), "MaxCapacity": .integer(100),
            "IsCharging": .boolean(isCharging), "ExternalConnected": .boolean(!isDischarging), "FullyCharged": .boolean(!isDischarging && charge == 100),
        ]
    }

    /// Which warning the charge is worth: 1 for none, 2 for early and 3 for final.
    public static func warning(for battery: Battery?) -> Int32 {
        guard let battery, battery.isDischarging else { return 1 }
        return battery.charge <= 5 ? 3 : battery.charge <= 20 ? 2 : 1
    }

    /// The time the battery will last, for which there is no estimate: -2 while the machine doesn't depend on it, and -1 otherwise.
    public static func timeRemaining(for battery: Battery?) -> Double { battery?.isDischarging == true ? -1 : -2 }
}

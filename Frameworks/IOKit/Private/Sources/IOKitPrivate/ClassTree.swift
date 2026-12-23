/// The classes a registry entry can be of: which one each inherits from, and the bundle that has it.
public enum ClassTree {
    private static let kernel = "__kernel__", storage = "com.apple.iokit.IOStorageFamily"
    private static let network = "com.apple.iokit.IONetworkingFamily", input = "com.apple.iokit.IOHIDFamily"

    private static let classes: [String: (parent: String?, bundle: String)] = [
        "OSMetaClassBase": (nil, kernel), "OSObject": (nil, kernel),
        "OSIterator": ("OSObject", kernel), "IOUserIterator": ("OSIterator", kernel),
        "IOUserNotification": ("IOUserIterator", kernel),
        "IOServiceUserNotification": ("IOUserNotification", kernel),
        "IOServiceMessageUserNotification": ("IOUserNotification", kernel),
        "IORegistryEntry": ("OSObject", kernel), "IOService": ("IORegistryEntry", kernel),
        "IOUserClient": ("IOService", kernel), "IOResources": ("IOService", kernel),
        "IOPlatformExpertDevice": ("IOService", kernel), "IOPlatformDevice": ("IOService", kernel),
        "IOPMrootDomain": ("IOService", kernel), "IOPMPowerSource": ("IOService", kernel),
        "AppleSmartBattery": ("IOPMPowerSource", "com.apple.driver.AppleSmartBatteryManager"),
        "IONetworkStack": ("IOService", network), "IONetworkController": ("IOService", network),
        "IOEthernetController": ("IONetworkController", network),
        "IONetworkInterface": ("IOService", network), "IOEthernetInterface": ("IONetworkInterface", network),
        "IOStorage": ("IOService", storage), "IOMedia": ("IOStorage", storage),
        "IOCDMedia": ("IOMedia", "com.apple.iokit.IOCDStorageFamily"), "IODVDMedia": ("IOMedia", "com.apple.iokit.IODVDStorageFamily"),
        "IOHIDDevice": ("IOService", input), "IOHIDInterface": ("IOService", input),
        "IOUSBDevice": ("IOService", "com.apple.iokit.IOUSBHostFamily"), "IOUSBHostDevice": ("IOUSBDevice", "com.apple.iokit.IOUSBHostFamily"),
    ]

    public static func parent(of name: String) -> String? { classes[name]?.parent }
    public static func bundle(of name: String) -> String? { classes[name]?.bundle }

    /// Whether a class is another one or inherits from it.
    public static func `class`(_ name: String, isKindOf ancestor: String) -> Bool {
        var current: String? = name
        while let name = current {
            if name == ancestor { return true }
            current = parent(of: name)
        }
        return false
    }
}

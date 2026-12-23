/// Type identities behind the native Core Foundation references.
enum NativeGraphicsTypeID {
    // QUIRK: CFGetTypeID dispatches to an Objective-C object's _cfTypeID
    // selector. Observed by testing a custom NSObject through the public
    // CFGetTypeID API on macOS 27.0.1. Keep the identities distinct for the
    // different graphics reference types.
    static let path: UInt = 0x43470001
    static let context: UInt = 0x43470002
    static let image: UInt = 0x43470003
    static let colorSpace: UInt = 0x43470004
    static let dataProvider: UInt = 0x43470005
    static let color: UInt = 0x43470006
    static let pattern: UInt = 0x43470007
    static let gradient: UInt = 0x43470008
    static let function: UInt = 0x43470009
    static let shading: UInt = 0x4347000a
    static let font: UInt = 0x4347000b
}

// The resources of components' files. Components are only those that a program registers with a procedure, so none has a file.
import CarbonCorePrivate

/// The procedure of a component whose code is in a file, which none is.
func componentRoutine(_ component: ComponentRegistry.Component) -> UInt? { nil }

/// The code for a component without a resource; one that a program registered has no file for them.
private func missing(_ component: UnsafeRawPointer?) -> Int16 { componentRegistry.with { $0[UInt(bitPattern: component)] } == nil ? ComponentStatus.invalidID : ResourceStatus.notFound }

/// Would open a component's resource file. A component that a program registered has none.
@_cdecl("OpenAComponentResFile")
public func OpenAComponentResFile(_ aComponent: UnsafeMutableRawPointer?, _ resRef: UnsafeMutablePointer<Int32>?) -> Int16 {
    componentRegistry.with { $0[UInt(bitPattern: aComponent)] } == nil ? ComponentStatus.invalidID : MemoryStatus.parameter
}

/// Would open a component's resource file; -1, since a component that a program registered has none.
@_cdecl("OpenComponentResFile")
public func OpenComponentResFile(_ aComponent: UnsafeMutableRawPointer?) -> Int32 { -1 }

/// Would close a component's resource file. None is ever open.
@_cdecl("CloseComponentResFile")
public func CloseComponentResFile(_ refnum: Int32) -> Int16 { -1 }

/// Would get a resource from a component's file.
@_cdecl("GetComponentResource")
public func GetComponentResource(_ aComponent: UnsafeMutableRawPointer?, _ resType: UInt32, _ resID: Int16, _ theResource: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int16 {
    missing(aComponent)
}

/// Would get a string from a string list in a component's file.
@_cdecl("GetComponentIndString")
public func GetComponentIndString(_ aComponent: UnsafeMutableRawPointer?, _ theString: UnsafeMutablePointer<UInt8>?, _ strListID: Int16, _ index: Int16) -> Int16 { missing(aComponent) }

/// Would get a resource that a component's file gives to others.
@_cdecl("GetComponentPublicResource")
public func GetComponentPublicResource(_ aComponent: UnsafeMutableRawPointer?, _ resourceType: UInt32, _ resourceID: Int16,
                                       _ theResource: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int16 { missing(aComponent) }

/// Would get a string from a string list that a component's file gives to others.
@_cdecl("GetComponentPublicIndString")
public func GetComponentPublicIndString(_ aComponent: UnsafeMutableRawPointer?, _ theString: UnsafeMutablePointer<UInt8>?, _ strListID: Int16, _ index: Int16) -> Int16 { missing(aComponent) }

// The Component Manager's calls that only the 32-bit CarbonCore has.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate

/// Whether a component knows a selector.
@c(ComponentFunctionImplemented)
public func componentFunctionImplemented(_ instance: UnsafeMutableRawPointer?, _ selector: Int16) -> Int32 { CallComponentCanDo(instance, selector) }

/// A component's version.
@c(GetComponentVersion)
public func getComponentVersion(_ instance: UnsafeMutableRawPointer?) -> Int32 { CallComponentVersion(instance) }

/// Tells a component which instance to call instead of itself.
@c(ComponentSetTarget)
public func componentSetTarget(_ instance: UnsafeMutableRawPointer?, _ target: UnsafeMutableRawPointer?) -> Int32 { CallComponentTarget(instance, target) }

/// The globals of an instance on the 68K Macs, whose A5 register found them. There are none.
@c(GetComponentInstanceA5)
public func getComponentInstanceA5(_ instance: UnsafeMutableRawPointer?) -> Int { 0 }

/// A component's icons. A component that a program registered has no file for them, so there are none.
@c(GetComponentIconSuite)
public func getComponentIconSuite(_ component: UnsafeMutableRawPointer?, _ suite: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    suite?.pointee = nil
    return GetComponentInfo(component, nil, nil, nil, nil)
}
#endif

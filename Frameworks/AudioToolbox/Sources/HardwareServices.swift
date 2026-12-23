#if os(macOS) && !targetEnvironment(macCatalyst)
import CoreAudio
import Foundation

// These once knew more about the devices than Core Audio did. Now that it knows it all, they only pass on what they are asked.

@_cdecl("AudioHardwareServiceHasProperty")
public func serviceHasProperty(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>) -> DarwinBoolean { DarwinBoolean(AudioObjectHasProperty(object, address)) }
@_cdecl("AudioHardwareServiceIsPropertySettable")
public func serviceIsSettable(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>, _ isSettable: UnsafeMutablePointer<DarwinBoolean>) -> OSStatus {
    AudioObjectIsPropertySettable(object, address, isSettable)
}
@_cdecl("AudioHardwareServiceGetPropertyDataSize")
public func servicePropertySize(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>, _ qualifierSize: UInt32, _ qualifier: UnsafeRawPointer?,
                                _ size: UnsafeMutablePointer<UInt32>) -> OSStatus {
    AudioObjectGetPropertyDataSize(object, address, qualifierSize, qualifier, size)
}
@_cdecl("AudioHardwareServiceGetPropertyData")
public func serviceProperty(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>, _ qualifierSize: UInt32, _ qualifier: UnsafeRawPointer?,
                            _ size: UnsafeMutablePointer<UInt32>, _ data: UnsafeMutableRawPointer) -> OSStatus {
    AudioObjectGetPropertyData(object, address, qualifierSize, qualifier, size, data)
}
@_cdecl("AudioHardwareServiceSetPropertyData")
public func setServiceProperty(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>, _ qualifierSize: UInt32, _ qualifier: UnsafeRawPointer?, _ size: UInt32,
                               _ data: UnsafeRawPointer) -> OSStatus {
    AudioObjectSetPropertyData(object, address, qualifierSize, qualifier, size, data)
}
@_cdecl("AudioHardwareServiceAddPropertyListener")
public func addServiceListener(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>, _ function: @escaping AudioObjectPropertyListenerProc, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    AudioObjectAddPropertyListener(object, address, function, context)
}
@_cdecl("AudioHardwareServiceRemovePropertyListener")
public func removeServiceListener(_ object: AudioObjectID, _ address: UnsafePointer<AudioObjectPropertyAddress>, _ function: @escaping AudioObjectPropertyListenerProc, _ context: UnsafeMutableRawPointer?) -> OSStatus {
    AudioObjectRemovePropertyListener(object, address, function, context)
}
#endif

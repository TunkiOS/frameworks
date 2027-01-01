// KeychainHI.h in the 32-bit SecurityHI on Linux, where there is no Keychain
// Manager: each call answers errKCNotAvailable, that it isn't loaded, and
// the calls that add a password give no item back.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// errKCNotAvailable.
private let notAvailable: Int32 = -25291

/// KCAddAppleSharePassword: errKCNotAvailable, with no item given back.
@c(KCAddAppleSharePassword)
public func kcAddAppleSharePassword(_ serverSignature: UnsafeMutableRawPointer?, _ serverAddress: UnsafeMutableRawPointer?,
        _ serverName: UnsafeMutableRawPointer?, _ volumeName: UnsafeMutableRawPointer?,
        _ accountName: UnsafeMutableRawPointer?, _ passwordLength: UInt32, _ passwordData: UnsafeRawPointer?,
        _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// KCAddInternetPassword: errKCNotAvailable, with no item given back.
@c(KCAddInternetPassword)
public func kcAddInternetPassword(_ serverName: UnsafeMutableRawPointer?, _ securityDomain: UnsafeMutableRawPointer?,
        _ accountName: UnsafeMutableRawPointer?, _ port: UInt16, _ protocol: UInt32,
        _ authType: UInt32, _ passwordLength: UInt32, _ passwordData: UnsafeRawPointer?, _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// KCAddInternetPasswordWithPath: errKCNotAvailable, with no item given back.
@c(KCAddInternetPasswordWithPath)
public func kcAddInternetPasswordWithPath(_ serverName: UnsafeMutableRawPointer?, _ securityDomain: UnsafeMutableRawPointer?,
        _ accountName: UnsafeMutableRawPointer?, _ path: UnsafeMutableRawPointer?, _ port: UInt16,
        _ protocol: UInt32, _ authType: UInt32, _ passwordLength: UInt32, _ passwordData: UnsafeRawPointer?,
        _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// KCAddGenericPassword: errKCNotAvailable, with no item given back.
@c(KCAddGenericPassword)
public func kcAddGenericPassword(_ serviceName: UnsafeMutableRawPointer?, _ accountName: UnsafeMutableRawPointer?, _ passwordLength: UInt32,
        _ passwordData: UnsafeRawPointer?, _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// KCAddItem: errKCNotAvailable.
@c(KCAddItem)
public func kcAddItem(_ item: UnsafeMutableRawPointer?) -> Int32 { notAvailable }

/// KCUnlock: errKCNotAvailable.
@c(KCUnlock)
public func kcUnlock(_ keychain: UnsafeMutableRawPointer?, _ password: UnsafeMutableRawPointer?) -> Int32 { notAvailable }

/// KCCreateKeychain: errKCNotAvailable.
@c(KCCreateKeychain)
public func kcCreateKeychain(_ password: UnsafeMutableRawPointer?, _ keychain: UnsafeMutableRawPointer?) -> Int32 { notAvailable }

/// KCChangeSettings: errKCNotAvailable.
@c(KCChangeSettings)
public func kcChangeSettings(_ keychain: UnsafeMutableRawPointer?) -> Int32 { notAvailable }

/// kcunlock, which is KCUnlock with C strings: errKCNotAvailable.
@c(kcunlock)
public func kcUnlockCString(_ keychain: UnsafeMutableRawPointer?, _ password: UnsafeRawPointer?) -> Int32 { notAvailable }

/// kccreatekeychain, which is KCCreateKeychain with C strings: errKCNotAvailable.
@c(kccreatekeychain)
public func kcCreateKeychainCString(_ password: UnsafeRawPointer?, _ keychain: UnsafeMutableRawPointer?) -> Int32 { notAvailable }

/// kcaddapplesharepassword, which is KCAddAppleSharePassword with C strings: errKCNotAvailable, with no item given back.
@c(kcaddapplesharepassword)
public func kcAddAppleSharePasswordCString(_ serverSignature: UnsafeMutableRawPointer?, _ serverAddress: UnsafeRawPointer?,
        _ serverName: UnsafeRawPointer?, _ volumeName: UnsafeRawPointer?,
        _ accountName: UnsafeRawPointer?, _ passwordLength: UInt32, _ passwordData: UnsafeRawPointer?, _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// kcaddinternetpassword, which is KCAddInternetPassword with C strings: errKCNotAvailable, with no item given back.
@c(kcaddinternetpassword)
public func kcAddInternetPasswordCString(_ serverName: UnsafeRawPointer?, _ securityDomain: UnsafeRawPointer?,
        _ accountName: UnsafeRawPointer?, _ port: UInt16, _ protocol: UInt32,
        _ authType: UInt32, _ passwordLength: UInt32, _ passwordData: UnsafeRawPointer?, _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// kcaddinternetpasswordwithpath, which is KCAddInternetPasswordWithPath with C strings: errKCNotAvailable, with no item given back.
@c(kcaddinternetpasswordwithpath)
public func kcAddInternetPasswordWithPathCString(_ serverName: UnsafeRawPointer?, _ securityDomain: UnsafeRawPointer?,
        _ accountName: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ port: UInt16,
        _ protocol: UInt32, _ authType: UInt32, _ passwordLength: UInt32, _ passwordData: UnsafeRawPointer?,
        _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// kcaddgenericpassword, which is KCAddGenericPassword with C strings: errKCNotAvailable, with no item given back.
@c(kcaddgenericpassword)
public func kcAddGenericPasswordCString(_ serviceName: UnsafeRawPointer?, _ accountName: UnsafeRawPointer?, _ passwordLength: UInt32,
        _ passwordData: UnsafeRawPointer?, _ item: UnsafeMutableRawPointer?) -> Int32 {
    item?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

#endif

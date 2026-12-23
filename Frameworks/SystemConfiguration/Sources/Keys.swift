import Foundation
import SystemConfigurationPrivate

private func key(_ text: String) -> Unmanaged<AnyObject>? { owned(text as NSString) }

@_cdecl("SCDynamicStoreKeyCreateNetworkGlobalEntity")
public func globalKey(_ allocator: CFAllocator?, _ domain: CFString, _ entity: CFString) -> Unmanaged<AnyObject>? { key(StoreKey.global(domain as String, entity as String)) }

@_cdecl("SCDynamicStoreKeyCreateNetworkInterface")
public func interfacesKey(_ allocator: CFAllocator?, _ domain: CFString) -> Unmanaged<AnyObject>? { key(StoreKey.interfaces(domain as String)) }

@_cdecl("SCDynamicStoreKeyCreateNetworkInterfaceEntity")
public func interfaceKey(_ allocator: CFAllocator?, _ domain: CFString, _ name: CFString, _ entity: CFString?) -> Unmanaged<AnyObject>? {
    key(StoreKey.interface(domain as String, name as String, entity as String?))
}

@_cdecl("SCDynamicStoreKeyCreateNetworkServiceEntity")
public func serviceKey(_ allocator: CFAllocator?, _ domain: CFString, _ identifier: CFString, _ entity: CFString?) -> Unmanaged<AnyObject>? {
    key(StoreKey.service(domain as String, identifier as String, entity as String?))
}

@_cdecl("SCDynamicStoreKeyCreateComputerName") public func computerNameKey(_ allocator: CFAllocator?) -> Unmanaged<AnyObject>? { key(StoreKey.computerName) }
@_cdecl("SCDynamicStoreKeyCreateConsoleUser") public func consoleUserKey(_ allocator: CFAllocator?) -> Unmanaged<AnyObject>? { key(StoreKey.consoleUser) }
@_cdecl("SCDynamicStoreKeyCreateHostNames") public func hostNamesKey(_ allocator: CFAllocator?) -> Unmanaged<AnyObject>? { key(StoreKey.hostNames) }
@_cdecl("SCDynamicStoreKeyCreateLocation") public func locationKey(_ allocator: CFAllocator?) -> Unmanaged<AnyObject>? { key(StoreKey.setup) }
@_cdecl("SCDynamicStoreKeyCreateProxies") public func proxiesKey(_ allocator: CFAllocator?) -> Unmanaged<AnyObject>? { key(StoreKey.proxies) }

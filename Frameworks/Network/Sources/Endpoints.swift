import Darwin
import Foundation
import NetworkPrivate

/// What is behind nw_endpoint_t.
final class EndpointObject: NSObject, OS_nw_endpoint {
    enum Place {
        case address(SocketAddress)
        case host(String, port: UInt16)
        case service(name: String, type: String, domain: String)
        case url(ResourceAddress, String)
    }

    let place: Place
    private let texts: [Text?]
    private let memory: UnsafeMutableRawPointer?
    /// What a browser found out about a service.
    let record: TextRecord?

    init(_ place: Place, record: TextRecord? = nil) {
        self.place = place
        self.record = record
        var memory: UnsafeMutableRawPointer?
        switch place {
        case .address(let address):
            texts = [address.isInternet ? Text(address.textWithoutZone) : nil]
            memory = UnsafeMutableRawPointer.allocate(byteCount: max(address.bytes.count, 16), alignment: 8)
            memory?.copyMemory(from: address.bytes, byteCount: address.bytes.count)
        case .host(let name, _): texts = [Text(name)]
        case .service(let name, let type, let domain): texts = [nil, Text(name), Text(type), Text(domain)]
        case .url(let address, let text): texts = [Text(address.host), nil, nil, nil, Text(text)]
        }
        self.memory = memory
    }
    convenience init(_ address: SocketAddress) { self.init(.address(address)) }
    deinit { memory?.deallocate() }

    /// The numbers of the C interface.
    var kind: UInt32 {
        switch place {
        case .address: 1
        case .host: 2
        case .service: 3
        case .url: 4
        }
    }
    var port: UInt16 {
        switch place {
        case .address(let address): address.port
        case .host(_, let port): port
        case .service: 0
        case .url(let address, _): address.port
        }
    }
    /// What names it: the host, then a service's name, type and domain, then a URL.
    fileprivate enum Part: Int { case host, name, type, domain, url }
    fileprivate func pointer(_ part: Part) -> CText? { texts.indices.contains(part.rawValue) ? texts[part.rawValue]?.pointer : nil }

    var address: SocketAddress? { if case .address(let address) = place { address } else { nil } }
    var resource: ResourceAddress? { if case .url(let address, _) = place { address } else { nil } }
    fileprivate var socketAddress: UnsafePointer<sockaddr>? { memory.map { UnsafePointer($0.assumingMemoryBound(to: sockaddr.self)) } }
    /// The name by which a server proves who it is.
    var hostName: String? { texts[0]?.string }

    override var description: String {
        switch place {
        case .address(let address): address.textWithPort
        case .host(let name, let port): "\(name):\(port)"
        case .service(let name, let type, let domain): fullServiceName(name, type: type, domain: domain)
        case .url(_, let text): text
        }
    }
}

/// The number of a port that is written as one, or as the name of a service.
func portNumber(_ text: String) -> UInt16? {
    if text.isEmpty { return nil }
    if text.utf8.allSatisfy({ 48...57 ~= $0 }) { return UInt16(text) }
    var hints = addrinfo(), list: UnsafeMutablePointer<addrinfo>?
    (hints.ai_socktype, hints.ai_family) = (SOCK_STREAM, AF_INET)
    guard getaddrinfo(nil, text, &hints, &list) == 0 else { return nil }
    defer { freeaddrinfo(list) }
    return SocketAddress(list?.pointee.ai_addr)?.port
}

/// QUIRK: a host that is written as a number becomes an address, and a port that has no number gives no endpoint at all. Observed on
/// macOS 27.0; Tests/main.m, "endpoints".
@_cdecl("nw_endpoint_create_host") public func createHost(_ host: CText?, _ port: CText?) -> Unmanaged<AnyObject>? {
    guard let host, let port, let number = portNumber(String(cString: port)) else { return nil }
    let name = String(cString: host)
    return owned(SocketAddress(numeric: name, port: number).map { EndpointObject($0) } ?? EndpointObject(.host(name, port: number)))
}
@_cdecl("nw_endpoint_create_address") public func createAddress(_ address: UnsafePointer<sockaddr>?) -> Unmanaged<AnyObject>? {
    owned(SocketAddress(address).map { EndpointObject($0) })
}
@_cdecl("nw_endpoint_create_bonjour_service") public func createService(_ name: CText?, _ type: CText?, _ domain: CText?) -> Unmanaged<AnyObject>? {
    guard let name, let type, let domain else { return nil }
    // The dot at the end of a type isn't kept, though that of a domain is.
    var kind = String(cString: type)
    if kind.hasSuffix(".") { kind.removeLast() }
    return owned(EndpointObject(.service(name: String(cString: name), type: kind, domain: String(cString: domain))))
}
@_cdecl("nw_endpoint_create_url") public func createURL(_ text: CText?) -> Unmanaged<AnyObject>? {
    guard let text, let address = ResourceAddress(String(cString: text)) else { return nil }
    return owned(EndpointObject(.url(address, String(cString: text))))
}

@_cdecl("nw_endpoint_get_type") public func endpointType(_ object: AnyObject?) -> UInt32 { (object as? EndpointObject)?.kind ?? 0 }
@_cdecl("nw_endpoint_get_hostname") public func endpointHost(_ object: AnyObject?) -> CText? { (object as? EndpointObject)?.pointer(.host) }
@_cdecl("nw_endpoint_get_port") public func endpointPort(_ object: AnyObject?) -> UInt16 { (object as? EndpointObject)?.port ?? 0 }
@_cdecl("nw_endpoint_copy_port_string") public func endpointPortText(_ object: AnyObject?) -> UnsafeMutablePointer<CChar>? {
    (object as? EndpointObject).flatMap { allocated(String($0.port)) }
}
@_cdecl("nw_endpoint_copy_address_string") public func endpointAddressText(_ object: AnyObject?) -> UnsafeMutablePointer<CChar>? {
    (object as? EndpointObject)?.address.flatMap { allocated($0.text) }
}
@_cdecl("nw_endpoint_get_address") public func endpointAddress(_ object: AnyObject?) -> UnsafePointer<sockaddr>? { (object as? EndpointObject)?.socketAddress }
@_cdecl("nw_endpoint_get_bonjour_service_name") public func endpointServiceName(_ object: AnyObject?) -> CText? { (object as? EndpointObject)?.pointer(.name) }
@_cdecl("nw_endpoint_get_bonjour_service_type") public func endpointServiceType(_ object: AnyObject?) -> CText? { (object as? EndpointObject)?.pointer(.type) }
@_cdecl("nw_endpoint_get_bonjour_service_domain") public func endpointServiceDomain(_ object: AnyObject?) -> CText? { (object as? EndpointObject)?.pointer(.domain) }
@_cdecl("nw_endpoint_get_url") public func endpointURL(_ object: AnyObject?) -> CText? { (object as? EndpointObject)?.pointer(.url) }
@_cdecl("nw_endpoint_copy_txt_record") public func endpointRecord(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? EndpointObject)?.record.map(ServiceRecord.init))
}
/// Only the endpoints of a public key have one.
@_cdecl("nw_endpoint_get_signature") public func endpointSignature(_ object: AnyObject?, _ length: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
    length?.pointee = 0
    return nil
}

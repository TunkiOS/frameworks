import Foundation
import NetworkPrivate

/// What is behind nw_protocol_stack_t: the protocols a connection speaks.
final class StackObject: NSObject, OS_nw_protocol_stack {
    struct Protocols {
        /// The one next to the program first.
        var application: [Options] = []
        var transport: Options?
        var internet: Options? = Options(.ip)
    }
    let protocols: Guarded<Protocols>
    init(_ protocols: Protocols) { self.protocols = Guarded(protocols) }

    func duplicate() -> StackObject {
        let old = protocols.value
        return StackObject(Protocols(application: old.application.map { $0.duplicate() }, transport: old.transport?.duplicate(), internet: old.internet?.duplicate()))
    }
    func has(_ kind: Definition.Kind) -> Bool { protocols.value.application.contains { $0.definition.kind == kind } }
}

/// What is behind nw_parameters_t.
final class Parameters: NSObject, OS_nw_parameters {
    struct Settings {
        var rules = InterfaceRules()
        var requiredInterface: Interface?
        var prohibitedInterfaces: [Interface] = []
        var reusesAddress = false, prefersNoProxy = false, prohibitsConstrained = false, allowsUltraConstrained = false
        var includesPeers = false, opensFast = false, isLocal = false, needsDNSSEC = false
        var serviceClass: UInt32 = 0, multipath: UInt32 = 0, expiredAnswers: UInt32 = 0
        /// Who the developer says made the program connect: the developer, or the user.
        var attribution: UInt8 = 1
        var local: EndpointObject?
        var privacy: PrivacyContext?
    }
    let settings: Guarded<Settings>
    let stack: StackObject

    init(_ protocols: StackObject.Protocols = .init(), _ settings: Settings = Settings()) {
        stack = StackObject(protocols)
        self.settings = Guarded(settings)
    }
    private init(_ stack: StackObject, _ settings: Settings) { (self.stack, self.settings) = (stack, Guarded(settings)) }
    func duplicate() -> Parameters { Parameters(stack.duplicate(), settings.value) }

    /// The names of the protocols, and what differs from the usual.
    override var description: String {
        let protocols = stack.protocols.value, settings = settings.value
        var parts = [protocols.transport?.definition.name ?? "generic"]
        parts += protocols.application.reversed().map(\.definition.name)
        if let local = settings.local { parts.append("local: \(local)") }
        parts.append("attribution: " + (settings.attribution == 2 ? "user" : "developer"))
        if settings.reusesAddress { parts.append("reuse local address") }
        return parts.joined(separator: ", ")
    }
}

/// Options that a block of the program's has set up. There are none if it is the block that leaves a protocol out, which Constants.m has.
private func configured(_ definition: Definition, _ block: AnyObject?) -> Options? {
    guard let block, block !== unsafeBitCast(_nw_parameters_configure_protocol_disable, to: AnyObject.self) else { return nil }
    let options = Options(definition)
    unsafeBitCast(block, to: (@convention(block) (AnyObject) -> Void).self)(options)
    return options
}

@_cdecl("nw_parameters_create") public func createParameters() -> Unmanaged<AnyObject>? { owned(Parameters()) }
/// QUIRK: without the transport there are no parameters. Observed on macOS 27.0; Tests/main.m, "parameters".
@_cdecl("nw_parameters_create_secure_tcp") public func createTCP(_ security: AnyObject?, _ transport: AnyObject?) -> Unmanaged<AnyObject>? {
    configured(.tcp, transport).flatMap { tcp in owned(Parameters(.init(application: configured(.tls, security).map { [$0] } ?? [], transport: tcp))) }
}
@_cdecl("nw_parameters_create_secure_udp") public func createUDP(_ security: AnyObject?, _ transport: AnyObject?) -> Unmanaged<AnyObject>? {
    configured(.udp, transport).flatMap { udp in owned(Parameters(.init(application: configured(.tls, security).map { [$0] } ?? [], transport: udp))) }
}
@_cdecl("nw_parameters_create_quic") public func createQUIC(_ configuration: AnyObject?) -> Unmanaged<AnyObject>? {
    configured(.quic, configuration).flatMap { owned(Parameters(.init(transport: $0))) }
}
@_cdecl("nw_parameters_create_application_service") public func createApplicationService() -> Unmanaged<AnyObject>? {
    let parameters = Parameters(.init(transport: Options(.tcp)))
    // Nobody says who asked for these.
    parameters.settings.access { $0.attribution = 0 }
    return owned(parameters)
}
/// The number of the protocol isn't kept: a program can't open its sockets.
@_cdecl("nw_parameters_create_custom_ip") public func createCustomIP(_ number: UInt8, _ configuration: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(Parameters(.init(transport: Options(.customIP), internet: configured(.ip, configuration) ?? Options(.ip))))
}
@_cdecl("nw_parameters_copy") public func copyParameters(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Parameters)?.duplicate()) }

private func settings(_ object: AnyObject?) -> Parameters.Settings { (object as? Parameters)?.settings.value ?? Parameters.Settings() }
private func change(_ object: AnyObject?, _ body: (inout Parameters.Settings) -> Void) { (object as? Parameters)?.settings.access(body) }

// MARK: Interfaces

@_cdecl("nw_parameters_require_interface") public func requireInterface(_ object: AnyObject?, _ interface: AnyObject?) {
    let interface = interface as? Interface
    change(object) { ($0.requiredInterface, $0.rules.requiredName) = (interface, interface?.name.string) }
}
@_cdecl("nw_parameters_copy_required_interface") public func copyRequiredInterface(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(settings(object).requiredInterface) }
@_cdecl("nw_parameters_prohibit_interface") public func prohibitInterface(_ object: AnyObject?, _ interface: AnyObject?) {
    guard let interface = interface as? Interface else { return }
    change(object) {
        $0.prohibitedInterfaces.append(interface)
        $0.rules.prohibitedNames.append(interface.name.string)
    }
}
@_cdecl("nw_parameters_clear_prohibited_interfaces") public func clearProhibitedInterfaces(_ object: AnyObject?) {
    change(object) { ($0.prohibitedInterfaces, $0.rules.prohibitedNames) = ([], []) }
}
@_cdecl("nw_parameters_iterate_prohibited_interfaces") public func eachProhibitedInterface(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Bool) {
    _ = settings(object).prohibitedInterfaces.allSatisfy { body($0) }
}
@_cdecl("nw_parameters_set_required_interface_type") public func setRequiredKind(_ object: AnyObject?, _ kind: UInt32) {
    change(object) { $0.rules.requiredKind = InterfaceKind(rawValue: kind) ?? .other }
}
@_cdecl("nw_parameters_get_required_interface_type") public func requiredKind(_ object: AnyObject?) -> UInt32 { settings(object).rules.requiredKind.rawValue }
@_cdecl("nw_parameters_prohibit_interface_type") public func prohibitKind(_ object: AnyObject?, _ kind: UInt32) {
    if let kind = InterfaceKind(rawValue: kind) { change(object) { $0.rules.prohibit(kind) } }
}
@_cdecl("nw_parameters_clear_prohibited_interface_types") public func clearProhibitedKinds(_ object: AnyObject?) { change(object) { $0.rules.clearProhibitedKinds() } }
@_cdecl("nw_parameters_iterate_prohibited_interface_types") public func eachProhibitedKind(_ object: AnyObject?, _ body: @convention(block) (UInt32) -> Bool) {
    _ = settings(object).rules.prohibitedKinds.allSatisfy { body($0.rawValue) }
}
@_cdecl("nw_parameters_set_prohibit_expensive") public func setNotExpensive(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.rules.prohibitsExpensive = isOn } }
@_cdecl("nw_parameters_get_prohibit_expensive") public func notExpensive(_ object: AnyObject?) -> Bool { settings(object).rules.prohibitsExpensive }
@_cdecl("nw_parameters_set_prohibit_constrained") public func setNotConstrained(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.prohibitsConstrained = isOn } }
@_cdecl("nw_parameters_get_prohibit_constrained") public func notConstrained(_ object: AnyObject?) -> Bool { settings(object).prohibitsConstrained }
@_cdecl("nw_parameters_set_allow_ultra_constrained") public func setUltraConstrained(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.allowsUltraConstrained = isOn } }
@_cdecl("nw_parameters_get_allow_ultra_constrained") public func ultraConstrained(_ object: AnyObject?) -> Bool { settings(object).allowsUltraConstrained }

// MARK: Everything else

@_cdecl("nw_parameters_set_reuse_local_address") public func setReuse(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.reusesAddress = isOn } }
@_cdecl("nw_parameters_get_reuse_local_address") public func reuse(_ object: AnyObject?) -> Bool { settings(object).reusesAddress }
@_cdecl("nw_parameters_set_local_endpoint") public func setLocal(_ object: AnyObject?, _ endpoint: AnyObject?) { change(object) { $0.local = endpoint as? EndpointObject } }
@_cdecl("nw_parameters_copy_local_endpoint") public func copyLocal(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(settings(object).local) }
@_cdecl("nw_parameters_set_include_peer_to_peer") public func setPeers(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.includesPeers = isOn } }
@_cdecl("nw_parameters_get_include_peer_to_peer") public func peers(_ object: AnyObject?) -> Bool { settings(object).includesPeers }
@_cdecl("nw_parameters_set_fast_open_enabled") public func setParametersFastOpen(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.opensFast = isOn } }
@_cdecl("nw_parameters_get_fast_open_enabled") public func parametersFastOpen(_ object: AnyObject?) -> Bool { settings(object).opensFast }
@_cdecl("nw_parameters_set_service_class") public func setServiceClass(_ object: AnyObject?, _ value: UInt32) { change(object) { $0.serviceClass = value } }
@_cdecl("nw_parameters_get_service_class") public func serviceClass(_ object: AnyObject?) -> UInt32 { settings(object).serviceClass }
@_cdecl("nw_parameters_set_multipath_service") public func setMultipath(_ object: AnyObject?, _ value: UInt32) { change(object) { $0.multipath = value } }
@_cdecl("nw_parameters_get_multipath_service") public func multipath(_ object: AnyObject?) -> UInt32 { settings(object).multipath }
@_cdecl("nw_parameters_set_local_only") public func setIsLocal(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.isLocal = isOn } }
@_cdecl("nw_parameters_get_local_only") public func isLocal(_ object: AnyObject?) -> Bool { settings(object).isLocal }
@_cdecl("nw_parameters_set_prefer_no_proxy") public func setNoProxy(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.prefersNoProxy = isOn } }
@_cdecl("nw_parameters_get_prefer_no_proxy") public func noProxy(_ object: AnyObject?) -> Bool { settings(object).prefersNoProxy }
@_cdecl("nw_parameters_set_expired_dns_behavior") public func setExpiredAnswers(_ object: AnyObject?, _ value: UInt32) { change(object) { $0.expiredAnswers = value } }
@_cdecl("nw_parameters_get_expired_dns_behavior") public func expiredAnswers(_ object: AnyObject?) -> UInt32 { settings(object).expiredAnswers }
@_cdecl("nw_parameters_set_requires_dnssec_validation") public func setNeedsDNSSEC(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.needsDNSSEC = isOn } }
@_cdecl("nw_parameters_requires_dnssec_validation") public func needsDNSSEC(_ object: AnyObject?) -> Bool { settings(object).needsDNSSEC }
@_cdecl("nw_parameters_set_attribution") public func setAttribution(_ object: AnyObject?, _ value: UInt8) { change(object) { $0.attribution = value } }
@_cdecl("nw_parameters_get_attribution") public func attribution(_ object: AnyObject?) -> UInt8 { settings(object).attribution }
@_cdecl("nw_parameters_set_privacy_context") public func setPrivacy(_ object: AnyObject?, _ context: AnyObject?) { change(object) { $0.privacy = context as? PrivacyContext } }

// MARK: The stack

@_cdecl("nw_parameters_copy_default_protocol_stack") public func copyStack(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Parameters)?.stack) }
@_cdecl("nw_protocol_stack_prepend_application_protocol") public func prependProtocol(_ object: AnyObject?, _ options: AnyObject?) {
    if let options = options as? Options { (object as? StackObject)?.protocols.access { $0.application.insert(options, at: 0) } }
}
@_cdecl("nw_protocol_stack_clear_application_protocols") public func clearProtocols(_ object: AnyObject?) {
    if let stack = object as? StackObject { stack.protocols.value = .init(transport: stack.protocols.value.transport, internet: stack.protocols.value.internet) }
}
@_cdecl("nw_protocol_stack_iterate_application_protocols") public func eachProtocol(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Void) {
    (object as? StackObject)?.protocols.value.application.forEach { body($0) }
}
@_cdecl("nw_protocol_stack_copy_transport_protocol") public func copyTransport(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? StackObject)?.protocols.value.transport) }
@_cdecl("nw_protocol_stack_set_transport_protocol") public func setTransport(_ object: AnyObject?, _ options: AnyObject?) {
    if let options = options as? Options { (object as? StackObject)?.protocols.access { $0.transport = options } }
}
@_cdecl("nw_protocol_stack_copy_internet_protocol") public func copyInternet(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? StackObject)?.protocols.value.internet) }

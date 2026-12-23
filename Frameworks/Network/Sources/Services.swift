import Dispatch
import Foundation
import NetworkPrivate

// Services of Bonjour: descriptions of those to advertise and to look for, and a browser, which finds none.

/// What is behind nw_advertise_descriptor_t.
final class Advertisement: NSObject, OS_nw_advertise_descriptor {
    enum Service { case bonjour(name: String?, type: String, domain: String?), application(Text) }
    let service: Service
    let settings = Guarded((keepsName: false, record: ServiceRecord?.none))
    init(_ service: Service) { self.service = service }

    override var description: String {
        switch service {
        case .bonjour(let name, let type, let domain):
            "\(name ?? "<NULL>").\(type).\(domain ?? "<NULL>") txtLength:\(settings.value.record.map { $0.record.value.bytes.count } ?? 0)"
        case .application(let name): "application service \(name.string)"
        }
    }
}

/// What is behind nw_browse_descriptor_t.
final class Search: NSObject, OS_nw_browse_descriptor {
    let type, domain, application: Text?
    let wantsRecord = Guarded(false)
    init(type: Text?, domain: Text?, application: Text?) { (self.type, self.domain, self.application) = (type, domain, application) }

    override var description: String {
        guard let type else { return "<nw_browse_descriptor application_service \(application?.string ?? "")>" }
        return "<nw_browse_descriptor bonjour \(type.string).\(domain?.string ?? "<NULL>") (\(wantsRecord.value ? "txt" : "no txt"))>"
    }
}

/// What is behind nw_browse_result_t.
final class BrowseResult: NSObject, OS_nw_browse_result {
    let endpoint: EndpointObject
    let interfaces: [Interface]
    init(_ endpoint: EndpointObject, _ interfaces: [Interface]) { (self.endpoint, self.interfaces) = (endpoint, interfaces) }

    /// How a new result differs from an old one, in the numbers of the C interface.
    static func changes(_ old: BrowseResult?, _ new: BrowseResult?) -> UInt64 {
        guard let old else { return new == nil ? 1 : 2 }
        guard let new else { return 4 }
        var changes: UInt64 = 0
        if new.interfaces.contains(where: { !old.interfaces.contains($0) }) { changes |= 8 }
        if old.interfaces.contains(where: { !new.interfaces.contains($0) }) { changes |= 16 }
        if old.endpoint.record != new.endpoint.record { changes |= 32 }
        return changes == 0 ? 1 : changes
    }
}

/// What is behind nw_browser_t.
final class Browser: NSObject, OS_nw_browser {
    typealias Results = @convention(block) (AnyObject?, AnyObject?, Bool) -> Void
    struct State {
        var queue: DispatchQueue?
        var change: (@convention(block) (UInt32, AnyObject?) -> Void)?
        var results: Results?
        var isStarted = false, isCancelled = false
    }
    private static let counter = Counter()
    let search: Search
    let parameters: Parameters
    let state = Guarded(State())
    private let number = Browser.counter.next()
    init(_ search: Search, _ parameters: Parameters?) { (self.search, self.parameters) = (search, parameters?.duplicate() ?? Parameters()) }

    func start() {
        let isFirst = state.access { state in
            defer { state.isStarted = true }
            return !state.isStarted && !state.isCancelled
        }
        if isFirst { tell(1) }
    }
    func cancel() {
        let isFirst = state.access { state in
            defer { state.isCancelled = true }
            return !state.isCancelled
        }
        if isFirst { tell(3) }
    }
    private func tell(_ status: UInt32) {
        (state.value.queue ?? .global()).async { [self] in
            state.value.change?(status, nil)
            // The program isn't called again, so that what its blocks hold on to can go.
            if status == 3 { state.value = State(isStarted: true, isCancelled: true) }
        }
    }
    override var description: String { "[B\(number) \(search), \(parameters)]" }
}

@_cdecl("nw_advertise_descriptor_create_bonjour_service") public func createAdvertisement(_ name: CText?, _ type: CText?, _ domain: CText?) -> Unmanaged<AnyObject>? {
    guard let type else { return nil }
    return owned(Advertisement(.bonjour(name: name.map { String(cString: $0) }, type: String(cString: type), domain: domain.map { String(cString: $0) })))
}
@_cdecl("nw_advertise_descriptor_create_application_service") public func createAdvertisement(_ name: CText?) -> Unmanaged<AnyObject>? {
    owned(Text(name).map { Advertisement(.application($0)) })
}
@_cdecl("nw_advertise_descriptor_get_application_service_name") public func advertisedApplication(_ object: AnyObject?) -> CText? {
    if case .application(let name) = (object as? Advertisement)?.service { name.pointer } else { nil }
}
@_cdecl("nw_advertise_descriptor_set_no_auto_rename") public func setKeepsName(_ object: AnyObject?, _ isOn: Bool) {
    (object as? Advertisement)?.settings.access { $0.keepsName = isOn }
}
@_cdecl("nw_advertise_descriptor_get_no_auto_rename") public func keepsName(_ object: AnyObject?) -> Bool { (object as? Advertisement)?.settings.value.keepsName ?? false }
@_cdecl("nw_advertise_descriptor_set_txt_record") public func setRecord(_ object: AnyObject?, _ bytes: UnsafeRawPointer?, _ count: Int) {
    let record = bytes.flatMap { count > 0 ? ServiceRecord(TextRecord(bytes: Array(UnsafeRawBufferPointer(start: $0, count: count)))) : nil }
    (object as? Advertisement)?.settings.access { $0.record = record }
}
@_cdecl("nw_advertise_descriptor_set_txt_record_object") public func setRecord(_ object: AnyObject?, _ record: AnyObject?) {
    (object as? Advertisement)?.settings.access { $0.record = record as? ServiceRecord }
}
@_cdecl("nw_advertise_descriptor_copy_txt_record_object") public func copyAdvertisedRecord(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? Advertisement)?.settings.value.record)
}

@_cdecl("nw_browse_descriptor_create_bonjour_service") public func createSearch(_ type: CText?, _ domain: CText?) -> Unmanaged<AnyObject>? {
    owned(Text(type).map { Search(type: $0, domain: Text(domain), application: nil) })
}
@_cdecl("nw_browse_descriptor_create_application_service") public func createSearch(_ name: CText?) -> Unmanaged<AnyObject>? {
    owned(Text(name).map { Search(type: nil, domain: nil, application: $0) })
}
@_cdecl("nw_browse_descriptor_get_bonjour_service_type") public func searchType(_ object: AnyObject?) -> CText? { (object as? Search)?.type?.pointer }
@_cdecl("nw_browse_descriptor_get_bonjour_service_domain") public func searchDomain(_ object: AnyObject?) -> CText? { (object as? Search)?.domain?.pointer }
@_cdecl("nw_browse_descriptor_get_application_service_name") public func searchApplication(_ object: AnyObject?) -> CText? { (object as? Search)?.application?.pointer }
@_cdecl("nw_browse_descriptor_set_include_txt_record") public func setWantsRecord(_ object: AnyObject?, _ isOn: Bool) { (object as? Search)?.wantsRecord.value = isOn }
@_cdecl("nw_browse_descriptor_get_include_txt_record") public func wantsRecord(_ object: AnyObject?) -> Bool { (object as? Search)?.wantsRecord.value ?? false }

@_cdecl("nw_browse_result_copy_endpoint") public func resultEndpoint(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? BrowseResult)?.endpoint) }
@_cdecl("nw_browse_result_copy_txt_record_object") public func resultRecord(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? BrowseResult)?.endpoint.record.map(ServiceRecord.init))
}
@_cdecl("nw_browse_result_get_interfaces_count") public func resultInterfaceCount(_ object: AnyObject?) -> Int { (object as? BrowseResult)?.interfaces.count ?? 0 }
@_cdecl("nw_browse_result_enumerate_interfaces") public func eachResultInterface(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Bool) {
    _ = (object as? BrowseResult)?.interfaces.allSatisfy { body($0) }
}
@_cdecl("nw_browse_result_get_changes") public func resultChanges(_ old: AnyObject?, _ new: AnyObject?) -> UInt64 { BrowseResult.changes(old as? BrowseResult, new as? BrowseResult) }

@_cdecl("nw_browser_create") public func createBrowser(_ search: AnyObject?, _ parameters: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((search as? Search).map { Browser($0, parameters as? Parameters) })
}
@_cdecl("nw_browser_copy_browse_descriptor") public func browserSearch(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Browser)?.search) }
@_cdecl("nw_browser_copy_parameters") public func browserParameters(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Browser)?.parameters.duplicate()) }
@_cdecl("nw_browser_set_queue") public func setBrowserQueue(_ object: AnyObject?, _ queue: DispatchQueue?) { (object as? Browser)?.state.access { $0.queue = queue } }
@_cdecl("nw_browser_set_state_changed_handler") public func setBrowserState(_ object: AnyObject?, _ block: (@convention(block) (UInt32, AnyObject?) -> Void)?) {
    (object as? Browser)?.state.access { $0.change = block }
}
@_cdecl("nw_browser_set_browse_results_changed_handler") public func setBrowserResults(_ object: AnyObject?, _ block: (@convention(block) (AnyObject?, AnyObject?, Bool) -> Void)?) {
    (object as? Browser)?.state.access { $0.results = block }
}
@_cdecl("nw_browser_start") public func startBrowser(_ object: AnyObject?) { (object as? Browser)?.start() }
@_cdecl("nw_browser_cancel") public func cancelBrowser(_ object: AnyObject?) { (object as? Browser)?.cancel() }

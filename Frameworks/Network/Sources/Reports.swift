import Dispatch
import Foundation
import NetworkPrivate

/// What is behind nw_resolution_report_t: how a name became addresses.
final class ResolutionReport: NSObject, OS_nw_resolution_report {
    let milliseconds: UInt64, count: UInt32
    let successful: EndpointObject?
    init(_ milliseconds: UInt64, count: Int, successful: SocketAddress?) {
        (self.milliseconds, self.count, self.successful) = (milliseconds, UInt32(count), successful.map { EndpointObject($0) })
    }
}

/// What is behind nw_establishment_report_t: how a connection came about.
final class EstablishmentReport: NSObject, OS_nw_establishment_report {
    let duration: UInt64
    let failedAttempts: UInt32
    let resolutions: [ResolutionReport]
    let protocols: [(definition: Definition, handshake: UInt64, roundTrip: UInt64)]

    /// `nil` for a connection that was never ready.
    init?(_ connection: Connection) {
        guard connection.status == .ready, let transport = connection.transport else { return nil }
        duration = connection.times.ready
        failedAttempts = UInt32(max(transport.attempts - 1, 0))
        resolutions = connection.times.resolved.map { [ResolutionReport($0, count: connection.times.answers, successful: transport.remote)] } ?? []
        // UDP has no handshake.
        protocols = transport.isStream ? [(.tcp, duration - min(connection.times.resolved ?? 0, duration), transport.timing.smoothed)] : []
    }
}

/// What is behind nw_data_transfer_report_t: what went over a connection in some time.
final class TransferReport: NSObject, OS_nw_data_transfer_report {
    struct Numbers {
        var time = DispatchTime.now().uptimeNanoseconds
        var sent: UInt64 = 0, received: UInt64 = 0
        var transport = SocketTransport.Counters(), timing = SocketTransport.Timing()
        init(_ connection: Connection) {
            (sent, received) = (connection.sentBytes, connection.receivedBytes)
            if let lower = connection.transport { (transport, timing) = (lower.counters, lower.timing) }
        }
    }
    private let connection: Connection
    private let begin: Numbers
    private struct Outcome { let end: Numbers; let interface: Interface? }
    private let outcome = Guarded<Outcome?>(nil)

    init(_ connection: Connection) { (self.connection, begin) = (connection, connection.onWork { Numbers(connection) }) }

    func collect() {
        connection.onWork {
            guard outcome.value == nil else { return }
            outcome.value = Outcome(end: Numbers(connection), interface: connection.path?.facts.interfaces.first)
        }
    }
    var isCollected: Bool { outcome.value != nil }
    var interface: Interface? { outcome.value?.interface }
    /// There is one path, so that all paths together are the same.
    func number(_ path: UInt32, _ body: (_ begin: Numbers, _ end: Numbers) -> UInt64) -> UInt64 {
        guard path == 0 || path == .max, let end = outcome.value?.end else { return 0 }
        return body(begin, end)
    }
    /// How much a number has grown.
    func growth(_ path: UInt32, _ part: (Numbers) -> UInt64) -> UInt64 { number(path) { begin, end in part(end) - min(part(begin), part(end)) } }
}

// MARK: Establishment

private func report(_ object: AnyObject?) -> EstablishmentReport? { object as? EstablishmentReport }

@_cdecl("nw_connection_access_establishment_report")
public func accessEstablishment(_ object: AnyObject?, _ queue: DispatchQueue?, _ block: @escaping @convention(block) (AnyObject?) -> Void) {
    guard let connection = object as? Connection else { return }
    connection.work.async {
        let report = EstablishmentReport(connection)
        (queue ?? .global()).async { block(report) }
    }
}
@_cdecl("nw_establishment_report_get_duration_milliseconds") public func establishmentDuration(_ object: AnyObject?) -> UInt64 { report(object)?.duration ?? 0 }
@_cdecl("nw_establishment_report_get_attempt_started_after_milliseconds") public func establishmentDelay(_ object: AnyObject?) -> UInt64 { 0 }
@_cdecl("nw_establishment_report_get_previous_attempt_count") public func failedAttempts(_ object: AnyObject?) -> UInt32 { report(object)?.failedAttempts ?? 0 }
// Connections don't use proxies.
@_cdecl("nw_establishment_report_get_used_proxy") public func usedProxy(_ object: AnyObject?) -> Bool { false }
@_cdecl("nw_establishment_report_get_proxy_configured") public func hadProxy(_ object: AnyObject?) -> Bool { false }
@_cdecl("nw_establishment_report_copy_proxy_endpoint") public func usedProxyEndpoint(_ object: AnyObject?) -> Unmanaged<AnyObject>? { nil }
@_cdecl("nw_establishment_report_enumerate_resolutions")
public func eachResolution(_ object: AnyObject?, _ body: @convention(block) (UInt32, UInt64, UInt32, AnyObject?, AnyObject?) -> Bool) {
    _ = report(object)?.resolutions.allSatisfy { body(1, $0.milliseconds, $0.count, $0.successful, $0.successful) }
}
@_cdecl("nw_establishment_report_enumerate_resolution_reports") public func eachResolution(_ object: AnyObject?, _ body: @convention(block) (AnyObject) -> Bool) {
    _ = report(object)?.resolutions.allSatisfy { body($0) }
}
@_cdecl("nw_establishment_report_enumerate_protocols") public func eachHandshake(_ object: AnyObject?, _ body: @convention(block) (AnyObject, UInt64, UInt64) -> Bool) {
    _ = report(object)?.protocols.allSatisfy { body($0.definition, $0.handshake, $0.roundTrip) }
}

/// The system's resolver was asked. Whether it knew the answer already, it doesn't say.
@_cdecl("nw_resolution_report_get_source") public func resolutionSource(_ object: AnyObject?) -> UInt32 { 1 }
/// Nor how it asked.
@_cdecl("nw_resolution_report_get_protocol") public func resolutionProtocol(_ object: AnyObject?) -> UInt32 { 0 }
@_cdecl("nw_resolution_report_get_milliseconds") public func resolutionTime(_ object: AnyObject?) -> UInt64 { (object as? ResolutionReport)?.milliseconds ?? 0 }
@_cdecl("nw_resolution_report_get_endpoint_count") public func resolutionCount(_ object: AnyObject?) -> UInt32 { (object as? ResolutionReport)?.count ?? 0 }
@_cdecl("nw_resolution_report_copy_successful_endpoint") public func resolvedSuccessful(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? ResolutionReport)?.successful) }
@_cdecl("nw_resolution_report_copy_preferred_endpoint") public func resolvedPreferred(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? ResolutionReport)?.successful) }

// MARK: Transfer

private func transfer(_ object: AnyObject?) -> TransferReport? { object as? TransferReport }

@_cdecl("nw_connection_create_new_data_transfer_report") public func createTransferReport(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((object as? Connection).map(TransferReport.init))
}
@_cdecl("nw_data_transfer_report_collect")
public func collectTransfer(_ object: AnyObject?, _ queue: DispatchQueue?, _ block: @escaping @convention(block) (AnyObject) -> Void) {
    guard let report = transfer(object) else { return }
    DispatchQueue.global().async {
        report.collect()
        (queue ?? .global()).async { block(report) }
    }
}
@_cdecl("nw_data_transfer_report_get_state") public func transferState(_ object: AnyObject?) -> UInt32 { transfer(object)?.isCollected == true ? 2 : 1 }
@_cdecl("nw_data_transfer_report_get_path_count") public func transferPaths(_ object: AnyObject?) -> UInt32 { transfer(object)?.isCollected == true ? 1 : 0 }
@_cdecl("nw_data_transfer_report_get_duration_milliseconds") public func transferDuration(_ object: AnyObject?) -> UInt64 {
    transfer(object)?.growth(0) { $0.time / 1_000_000 } ?? 0
}
@_cdecl("nw_data_transfer_report_copy_path_interface") public func transferInterface(_ object: AnyObject?, _ path: UInt32) -> Unmanaged<AnyObject>? {
    owned(path == 0 ? transfer(object)?.interface : nil)
}
/// Nobody asks the radio.
@_cdecl("nw_data_transfer_report_get_path_radio_type") public func transferRadio(_ object: AnyObject?, _ path: UInt32) -> UInt32 { 0 }
@_cdecl("nw_data_transfer_report_get_received_application_byte_count") public func applicationReceived(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.received) ?? 0
}
@_cdecl("nw_data_transfer_report_get_sent_application_byte_count") public func applicationSent(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.sent) ?? 0
}
@_cdecl("nw_data_transfer_report_get_received_transport_byte_count") public func transportReceived(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.transport.receivedBytes) ?? 0
}
@_cdecl("nw_data_transfer_report_get_sent_transport_byte_count") public func transportSent(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.transport.sentBytes) ?? 0
}
/// The packets are those that this library reads and writes. The kernel can make more of them, or fewer.
@_cdecl("nw_data_transfer_report_get_received_ip_packet_count") public func packetsReceived(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.transport.receivedPackets) ?? 0
}
@_cdecl("nw_data_transfer_report_get_sent_ip_packet_count") public func packetsSent(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.transport.sentPackets) ?? 0
}
@_cdecl("nw_data_transfer_report_get_sent_transport_retransmitted_byte_count") public func retransmitted(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.timing.retransmitted) ?? 0
}
@_cdecl("nw_data_transfer_report_get_received_transport_out_of_order_byte_count") public func disordered(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.growth(path, \.timing.disordered) ?? 0
}
/// The kernel doesn't tell.
@_cdecl("nw_data_transfer_report_get_received_transport_duplicate_byte_count") public func repeated(_ object: AnyObject?, _ path: UInt32) -> UInt64 { 0 }
@_cdecl("nw_data_transfer_report_get_transport_smoothed_rtt_milliseconds") public func smoothedRoundTrip(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.number(path) { $1.timing.smoothed } ?? 0
}
/// The kernel only tells the latest time, which stands in with the smoothed one for the least.
@_cdecl("nw_data_transfer_report_get_transport_minimum_rtt_milliseconds") public func leastRoundTrip(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.number(path) { min($1.timing.smoothed, $1.timing.latest) } ?? 0
}
@_cdecl("nw_data_transfer_report_get_transport_rtt_variance") public func roundTripVariance(_ object: AnyObject?, _ path: UInt32) -> UInt64 {
    transfer(object)?.number(path) { $1.timing.variance } ?? 0
}

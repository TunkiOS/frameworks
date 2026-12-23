import Foundation

// The settings of QUIC, which nothing here speaks: a connection that needs it doesn't come about.

private func settings(_ object: AnyObject?) -> Options.QUIC { (object as? Options)?.settings.value.quic ?? Options.QUIC() }
private func change(_ object: AnyObject?, _ body: (inout Options.QUIC) -> Void) { change(object, .quic) { body(&$0.quic) } }
private func metadata(_ object: AnyObject?) -> Metadata.QUIC { metadataSettings(object, .quic)?.quic ?? Metadata.QUIC() }
private func changeMetadata(_ object: AnyObject?, _ body: (inout Metadata.QUIC) -> Void) { changeMetadata(object, .quic) { body(&$0.quic) } }

@_cdecl("nw_quic_create_options") public func createQUICOptions() -> Unmanaged<AnyObject>? { owned(Options(.quic)) }
@_cdecl("nw_quic_copy_sec_protocol_options") public func copyQUICSecurityOptions(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Options)?.security) }
@_cdecl("nw_quic_copy_sec_protocol_metadata") public func copyQUICSecurityMetadata(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Metadata)?.security) }
@_cdecl("nw_quic_add_tls_application_protocol") public func addQUICProtocol(_ object: AnyObject?, _ name: CText?) {
    if let name { change(object) { $0.protocols.append(String(cString: name)) } }
}

@_cdecl("nw_quic_get_stream_is_unidirectional") public func isOneWay(_ object: AnyObject?) -> Bool { settings(object).isOneWay }
@_cdecl("nw_quic_set_stream_is_unidirectional") public func setIsOneWay(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.isOneWay = isOn } }
@_cdecl("nw_quic_get_stream_is_datagram") public func isDatagram(_ object: AnyObject?) -> Bool { settings(object).isDatagram }
@_cdecl("nw_quic_set_stream_is_datagram") public func setIsDatagram(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.isDatagram = isOn } }
@_cdecl("nw_quic_get_idle_timeout") public func idleTimeout(_ object: AnyObject?) -> UInt32 { settings(object).idleTimeout }
@_cdecl("nw_quic_set_idle_timeout") public func setIdleTimeout(_ object: AnyObject?, _ value: UInt32) { change(object) { $0.idleTimeout = value } }
@_cdecl("nw_quic_get_max_udp_payload_size") public func payloadSize(_ object: AnyObject?) -> UInt16 { settings(object).payloadSize }
@_cdecl("nw_quic_set_max_udp_payload_size") public func setPayloadSize(_ object: AnyObject?, _ value: UInt16) { change(object) { $0.payloadSize = value } }
@_cdecl("nw_quic_get_max_datagram_frame_size") public func datagramSize(_ object: AnyObject?) -> UInt16 { settings(object).datagramSize }
@_cdecl("nw_quic_set_max_datagram_frame_size") public func setDatagramSize(_ object: AnyObject?, _ value: UInt16) { change(object) { $0.datagramSize = value } }
@_cdecl("nw_quic_get_initial_max_data") public func initialData(_ object: AnyObject?) -> UInt64 { settings(object).data }
@_cdecl("nw_quic_set_initial_max_data") public func setInitialData(_ object: AnyObject?, _ value: UInt64) { change(object) { $0.data = value } }
@_cdecl("nw_quic_get_initial_max_stream_data_bidirectional_local") public func localStream(_ object: AnyObject?) -> UInt64 { settings(object).localStream }
@_cdecl("nw_quic_set_initial_max_stream_data_bidirectional_local") public func setLocalStream(_ object: AnyObject?, _ value: UInt64) { change(object) { $0.localStream = value } }
@_cdecl("nw_quic_get_initial_max_stream_data_bidirectional_remote") public func remoteStream(_ object: AnyObject?) -> UInt64 { settings(object).remoteStream }
@_cdecl("nw_quic_set_initial_max_stream_data_bidirectional_remote") public func setRemoteStream(_ object: AnyObject?, _ value: UInt64) { change(object) { $0.remoteStream = value } }
@_cdecl("nw_quic_get_initial_max_stream_data_unidirectional") public func oneWayStream(_ object: AnyObject?) -> UInt64 { settings(object).oneWayStream }
@_cdecl("nw_quic_set_initial_max_stream_data_unidirectional") public func setOneWayStream(_ object: AnyObject?, _ value: UInt64) { change(object) { $0.oneWayStream = value } }
@_cdecl("nw_quic_get_initial_max_streams_bidirectional") public func initialStreams(_ object: AnyObject?) -> UInt64 { settings(object).streams }
@_cdecl("nw_quic_set_initial_max_streams_bidirectional") public func setInitialStreams(_ object: AnyObject?, _ value: UInt64) { change(object) { $0.streams = value } }
@_cdecl("nw_quic_get_initial_max_streams_unidirectional") public func initialOneWayStreams(_ object: AnyObject?) -> UInt64 { settings(object).oneWayStreams }
@_cdecl("nw_quic_set_initial_max_streams_unidirectional") public func setInitialOneWayStreams(_ object: AnyObject?, _ value: UInt64) { change(object) { $0.oneWayStreams = value } }

// Metadata comes from connections, so that a program has none to ask with here.

@_cdecl("nw_quic_get_stream_id") public func streamNumber(_ object: AnyObject?) -> UInt64 { 0 }
@_cdecl("nw_quic_get_stream_type") public func streamType(_ object: AnyObject?) -> UInt8 { 0 }
@_cdecl("nw_quic_get_stream_usable_datagram_frame_size") public func usableDatagramSize(_ object: AnyObject?) -> UInt16 { 0 }
@_cdecl("nw_quic_get_remote_idle_timeout") public func remoteIdleTimeout(_ object: AnyObject?) -> UInt64 { 0 }
@_cdecl("nw_quic_get_remote_max_streams_bidirectional") public func remoteStreams(_ object: AnyObject?) -> UInt64 { 0 }
@_cdecl("nw_quic_get_remote_max_streams_unidirectional") public func remoteOneWayStreams(_ object: AnyObject?) -> UInt64 { 0 }
@_cdecl("nw_quic_get_keepalive_interval") public func keepAlive(_ object: AnyObject?) -> UInt16 { metadata(object).keepAlive }
@_cdecl("nw_quic_set_keepalive_interval") public func setKeepAlive(_ object: AnyObject?, _ value: UInt16) { changeMetadata(object) { $0.keepAlive = value } }
@_cdecl("nw_quic_get_local_max_streams_bidirectional") public func localStreams(_ object: AnyObject?) -> UInt64 { metadata(object).streams }
@_cdecl("nw_quic_set_local_max_streams_bidirectional") public func setLocalStreams(_ object: AnyObject?, _ value: UInt64) { changeMetadata(object) { $0.streams = value } }
@_cdecl("nw_quic_get_local_max_streams_unidirectional") public func localOneWayStreams(_ object: AnyObject?) -> UInt64 { metadata(object).oneWayStreams }
@_cdecl("nw_quic_set_local_max_streams_unidirectional") public func setLocalOneWayStreams(_ object: AnyObject?, _ value: UInt64) { changeMetadata(object) { $0.oneWayStreams = value } }
@_cdecl("nw_quic_get_stream_application_error") public func streamError(_ object: AnyObject?) -> UInt64 { metadata(object).streamError }
@_cdecl("nw_quic_set_stream_application_error") public func setStreamError(_ object: AnyObject?, _ value: UInt64) { changeMetadata(object) { $0.streamError = value } }
@_cdecl("nw_quic_get_application_error") public func applicationError(_ object: AnyObject?) -> UInt64 { metadata(object).error }
@_cdecl("nw_quic_get_application_error_reason") public func applicationErrorReason(_ object: AnyObject?) -> CText? { metadata(object).reason?.pointer }
@_cdecl("nw_quic_set_application_error") public func setApplicationError(_ object: AnyObject?, _ value: UInt64, _ reason: CText?) {
    changeMetadata(object) { ($0.error, $0.reason) = (value, Text(reason)) }
}

import Darwin
import Dispatch
import Foundation
import NetworkPrivate

/// What is behind nw_ethernet_channel_t: the frames of one type on one interface, through the kernel's packet filter. Only a privileged
/// program can open that; for others the channel fails.
final class EthernetChannel: NSObject, OS_nw_ethernet_channel {
    /// The numbers of the C interface.
    enum Status: UInt32 { case invalid, waiting, preparing, ready, failed, cancelled }
    struct Handlers {
        var queue: DispatchQueue?
        var state: (@convention(block) (UInt32, AnyObject?) -> Void)?
        var receive: (@convention(block) (AnyObject, UInt16, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<UInt8>?) -> Void)?
    }

    let type: UInt16
    let interface: Interface
    let handlers = Guarded(Handlers())
    private let work = DispatchQueue(label: "Network.ethernet-channel")
    // Only used on the queue.
    private var status = Status.invalid
    private var channel: Channel?, bufferSize = 0
    private var itself: EthernetChannel?

    init(_ type: UInt16, _ interface: Interface) { (self.type, self.interface) = (type, interface) }

    private func tell(_ body: @escaping (Handlers) -> Void) { (handlers.value.queue ?? .global()).async { [handlers] in body(handlers.value) } }
    private func become(_ status: Status, _ error: NetworkError? = nil) {
        self.status = status
        tell { [handlers] old in
            old.state?(status.rawValue, error)
            if status == .cancelled { handlers.value = Handlers(queue: old.queue) }
        }
    }

    /// It keeps itself until it is cancelled.
    func start() {
        work.async { [self] in
            guard status == .invalid else { return }
            itself = self
            become(.preparing)
            if let error = open() { become(.failed, error) } else { become(.ready) }
        }
    }

    private func open() -> NetworkError? {
        // Each device of the filter is for one program at a time.
        var descriptor: Int32 = -1
        for number in 0..<256 {
            descriptor = Darwin.open("/dev/bpf\(number)", O_RDWR | O_NONBLOCK)
            if descriptor >= 0 || errno != EBUSY { break }
        }
        guard descriptor >= 0 else { return .last }
        // Requests of net/bpf.h, whose numbers have the size of what they take: to give frames at once, to leave the source address to the
        // program, and to hear of what the machine itself sends or not.
        func request(_ number: UInt, _ size: UInt, writes: Bool) -> UInt { (writes ? 0x8000_0000 : 0x4000_0000) | size << 16 | 0x42 << 8 | number }
        var name = [UInt8](repeating: 0, count: 32), on: UInt32 = 1, off: UInt32 = 0, size: UInt32 = 0
        name.replaceSubrange(0..<min(interface.name.string.utf8.count, 15), with: interface.name.string.utf8.prefix(15))
        guard ioctl(descriptor, request(108, 32, writes: true), &name) == 0, ioctl(descriptor, request(112, 4, writes: true), &on) == 0,
              ioctl(descriptor, request(117, 4, writes: true), &off) == 0, ioctl(descriptor, request(119, 4, writes: true), &off) == 0,
              ioctl(descriptor, request(102, 4, writes: false), &size) == 0 else {
            let error = NetworkError.last
            close(descriptor)
            return error
        }
        bufferSize = Int(size)
        channel = Channel(descriptor, on: work, read: { [weak self] in self?.receive() })
        channel?.setReading(true)
        return nil
    }

    private func receive() {
        guard let descriptor = channel?.descriptor else { return }
        // A read has to ask for as much as the filter keeps.
        var buffer = [UInt8](repeating: 0, count: bufferSize)
        let count = read(descriptor, &buffer, buffer.count)
        guard count > 0 else { return }
        for frame in EthernetFrame.captured(in: Array(buffer.prefix(count))) where frame.type == type {
            tell { handlers in
                var (local, remote) = (frame.destination, frame.source)
                handlers.receive?(frame.payload.dispatchData, frame.tag, &local, &remote)
            }
        }
    }

    func send(_ payload: [UInt8], tag: UInt16, to address: [UInt8], _ completion: @escaping @convention(block) (AnyObject?) -> Void) {
        work.async { [self] in
            var error: NetworkError?
            if let descriptor = channel?.descriptor {
                // The filter puts the interface's own address in the place of zeros.
                let bytes = EthernetFrame(destination: address, source: [0, 0, 0, 0, 0, 0], tag: tag, type: type, payload: payload).bytes
                if write(descriptor, bytes, bytes.count) < 0 { error = .last }
            } else { error = status == .cancelled ? .cancelled : .notConnected }
            tell { _ in completion(error) }
        }
    }

    func cancel() {
        work.async { [self] in
            guard status != .cancelled else { return }
            channel?.close()
            channel = nil
            become(.cancelled)
            itself = nil
        }
    }

    var largestPayload: UInt32 { UInt32(clamping: NetworkSnapshot().links.first { $0.interface == interface }?.mtu ?? 0) }
}

private func channel(_ object: AnyObject?) -> EthernetChannel? { object as? EthernetChannel }

@_cdecl("nw_ethernet_channel_create") public func createChannel(_ type: UInt16, _ interface: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((interface as? Interface).map { EthernetChannel(type, $0) })
}
/// Nothing in the parameters is about frames.
@_cdecl("nw_ethernet_channel_create_with_parameters") public func createChannel(_ type: UInt16, _ interface: AnyObject?, _ parameters: AnyObject?) -> Unmanaged<AnyObject>? {
    createChannel(type, interface)
}
@_cdecl("nw_ethernet_channel_set_queue") public func setChannelQueue(_ object: AnyObject?, _ queue: DispatchQueue?) { channel(object)?.handlers.access { $0.queue = queue } }
@_cdecl("nw_ethernet_channel_set_state_changed_handler") public func setChannelState(_ object: AnyObject?, _ block: (@convention(block) (UInt32, AnyObject?) -> Void)?) {
    channel(object)?.handlers.access { $0.state = block }
}
@_cdecl("nw_ethernet_channel_set_receive_handler")
public func setChannelReceive(_ object: AnyObject?, _ block: (@convention(block) (AnyObject, UInt16, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<UInt8>?) -> Void)?) {
    channel(object)?.handlers.access { $0.receive = block }
}
@_cdecl("nw_ethernet_channel_start") public func startChannel(_ object: AnyObject?) { channel(object)?.start() }
@_cdecl("nw_ethernet_channel_cancel") public func cancelChannel(_ object: AnyObject?) { channel(object)?.cancel() }
@_cdecl("nw_ethernet_channel_get_maximum_payload_size") public func largestPayload(_ object: AnyObject?) -> UInt32 { channel(object)?.largestPayload ?? 0 }
@_cdecl("nw_ethernet_channel_send")
public func sendFrame(_ object: AnyObject?, _ data: AnyObject?, _ tag: UInt16, _ address: UnsafePointer<UInt8>?, _ block: @escaping @convention(block) (AnyObject?) -> Void) {
    guard let address else { return }
    channel(object)?.send(Array(data: data), tag: tag, to: Array(UnsafeBufferPointer(start: address, count: 6)), block)
}

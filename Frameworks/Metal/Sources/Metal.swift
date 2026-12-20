import Foundation
import CTKP

typealias Handle = UnsafeMutableRawPointer
typealias Release = @convention(c) (Handle?) -> Void
typealias ErrorSlot = UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>

private func openDevice(_ index: Int) -> Device? {
    guard let platform = TKPGetInterface(1),
          let table = platform.pointee.extension?("org.tunki.metal", 1)?
            .assumingMemoryBound(to: TKPMetalInterface.self),
          table.pointee.version == 1,
          table.pointee.size >= MemoryLayout<TKPMetalInterface>.size else { return nil }
    var binding = TKPMetalDevice()
    guard table.pointee.openDevice?(index, &binding) == .success else { return nil }
    return Device(binding)
}

/// Returns one owned reference to the default device if available.
@_cdecl("MTLCreateSystemDefaultDevice")
public func createDevice() -> UnsafeMutableRawPointer? {
    openDevice(0).map { Unmanaged.passRetained($0).toOpaque() }
}

/// Returns an owned array of available devices.
@_cdecl("MTLCopyAllDevices")
public func copyDevices() -> UnsafeMutableRawPointer {
    var devices = [Device]()
    while let device = openDevice(devices.count) { devices.append(device) }
    return Unmanaged.passRetained(devices as NSArray).toOpaque()
}

@objcMembers final class Device: NSObject {
    let binding: TKPMetalDevice
    var ops: TKPMetalOperations { binding.operations.pointee }
    var raw: Handle { binding.handle }
    private var properties = TKPMetal_device_properties()

    init(_ binding: TKPMetalDevice) {
        self.binding = binding
        super.init()
        ops.device_properties_get(raw, &properties)
    }
    deinit { ops.device_release(raw) }
    var name: String { ops.device_name(raw).map { String(cString: $0) } ?? "" }
    var registryID: UInt64 { properties.registry_id }
    var maxBufferLength: UInt { UInt(properties.max_buffer_length) }
    var hasUnifiedMemory: Bool { properties.has_unified_memory }
    func supportsFamily(_ family: Int) -> Bool { ops.device_supports_family?(raw, Int64(family)) ?? false }
    func supportsTextureSampleCount(_ count: UInt) -> Bool {
        (ops.device_supports_texture_sample_count?(raw, UInt64(count)) ?? 0) > 0
    }

    func call<T>(_ body: (ErrorSlot) -> T) -> T {
        var message: UnsafeMutablePointer<CChar>?
        defer { if let message { ops.string_free(message) } }
        return body(&message)
    }

    @objc(newBufferWithLength:options:)
    func makeBuffer(length: UInt, options: UInt) -> Buffer? {
        makeBuffer(bytes: nil, length: length, options: options)
    }

    @objc(newBufferWithBytes:length:options:)
    func makeBuffer(bytes: UnsafeRawPointer?, length: UInt, options: UInt) -> Buffer? {
        guard length > 0, length <= maxBufferLength, let release = ops.buffer_release,
              ops.buffer_contents != nil, ops.buffer_length != nil,
              let buffer = call({ ops.device_new_buffer?(raw, bytes, UInt64(length), UInt64(options), $0) })
        else { return nil }
        return Buffer(self, buffer, release)
    }

    @objc(newCommandQueue)
    func makeQueue() -> Queue? {
        guard let release = ops.command_queue_release,
              let queue = call({ ops.device_new_command_queue?(raw, $0) }) else { return nil }
        return Queue(self, queue, release)
    }

    @objc(newDefaultLibrary)
    func makeLibrary() -> Library? {
        guard let url = Bundle.main.url(forResource: "default", withExtension: "metallib"),
              let data = try? Data(contentsOf: url), let release = ops.library_release,
              let handle = data.withUnsafeBytes({ bytes in
                  call { ops.device_new_library_with_data?(raw, bytes.baseAddress, bytes.count, $0) }
              }) else { return nil }
        return Library(self, handle, release)
    }
}

@objcMembers class Resource: NSObject {
    let device: Device
    let raw: Handle
    private let releaseHandle: Release
    var label: String?
    init(_ device: Device, _ raw: Handle, _ release: @escaping Release) {
        self.device = device
        self.raw = raw
        releaseHandle = release
    }
    deinit { releaseHandle(raw) }
}

final class Buffer: Resource {
    var length: UInt { UInt(device.ops.buffer_length(raw)) }
    func contents() -> Handle? { device.ops.buffer_contents(raw) }
    @objc(didModifyRange:)
    func didModifyRange(_ range: NSRange) {
        guard range.location >= 0, range.length >= 0, range.location <= length,
              range.length <= length - UInt(range.location) else { return }
        _ = device.call { device.ops.buffer_did_modify_range?(raw, UInt64(range.location), UInt64(range.length), $0) }
    }
}

final class Library: Resource {
    @objc(newFunctionWithName:)
    func function(_ name: String) -> Resource? {
        guard let release = device.ops.function_release,
              let result = device.call({ device.ops.library_new_function_with_name?(raw, name, $0) })
        else { return nil }
        return Resource(device, result, release)
    }
}

final class Queue: Resource {
    func commandBuffer() -> Command? {
        guard let release = device.ops.command_buffer_release,
              let handle = device.call({ device.ops.command_queue_command_buffer?(raw, $0) }) else { return nil }
        let command = Command(device, handle, release)
        command.commandQueue = self
        return command
    }
}

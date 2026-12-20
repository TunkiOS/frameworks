import Foundation
import CTKP

final class Command: Resource {
    var commandQueue: Queue!
    private let lock = NSLock()
    private var failure: NSError?
    private var completions = [(Command) -> Void]()
    private var committed = false
    private let done = DispatchGroup()
    private var drawables = [NSObject]()

    @objc(presentDrawable:)
    func present(_ drawable: NSObject) {
        lock.lock()
        defer { lock.unlock() }
        if !committed { drawables.append(drawable) }
    }

    var status: UInt {
        lock.lock()
        defer { lock.unlock() }
        return failure == nil ? UInt(device.ops.command_buffer_status?(raw) ?? 0) : 5
    }
    var error: NSError? {
        lock.lock()
        defer { lock.unlock() }
        if let failure { return failure }
        guard let detail = device.ops.command_buffer_error?(raw) else { return nil }
        defer { device.ops.string_free(detail) }
        return NSError(domain: "MTLCommandBufferErrorDomain", code: 1,
                       userInfo: [NSLocalizedDescriptionKey: String(cString: detail)])
    }
    func fail(_ reason: String) {
        lock.lock()
        defer { lock.unlock() }
        if failure == nil {
            failure = NSError(domain: "MTLCommandBufferErrorDomain", code: 1,
                              userInfo: [NSLocalizedDescriptionKey: reason])
        }
    }
    func perform(_ operation: (ErrorSlot) -> Bool?) {
        var message: UnsafeMutablePointer<CChar>?
        defer { if let message { device.ops.string_free(message) } }
        if operation(&message) != true {
            fail(message.map { String(cString: $0) } ?? "Unsupported command")
        }
    }
    @objc(addCompletedHandler:)
    func addCompletedHandler(_ handler: @escaping (Command) -> Void) {
        lock.lock()
        defer { lock.unlock() }
        if !committed { completions.append(handler) }
    }
    private func finish() {
        lock.lock()
        let frames = drawables
        drawables.removeAll()
        let handlers = completions
        completions.removeAll()
        lock.unlock()
        if status == 4 && error == nil {
            for frame in frames { _ = frame.perform(NSSelectorFromString("present")) }
        }
        for handler in handlers { handler(self) }
        done.leave()
    }
    func commit() {
        lock.lock()
        guard !committed else { lock.unlock(); return }
        done.enter()
        committed = true
        let invalid = failure != nil
        lock.unlock()
        if invalid { finish(); return }
        perform { device.ops.command_buffer_commit?(raw, $0) }
        if error != nil { finish(); return }
        // Wait off the caller's thread. Retain self until the provider's fence
        // signals, including when the application drops its final reference.
        DispatchQueue.global().async {
            self.perform { self.device.ops.command_buffer_wait_until_completed?(self.raw, $0) }
            self.finish()
        }
    }
    func waitUntilCompleted() {
        done.wait()
    }
    func waitUntilScheduled() {
        perform { device.ops.command_buffer_wait_until_scheduled?(raw, $0) }
    }
    func blitCommandEncoder() -> Blit? {
        guard let release = device.ops.blit_encoder_release,
              let handle = device.call({ device.ops.command_buffer_blit_command_encoder?(raw, $0) })
        else { fail("Blit encoder unavailable"); return nil }
        return Blit(self, handle, release)
    }
}

@objcMembers class Encoder: NSObject {
    let command: Command
    var raw: Handle?
    var label: String?
    private let discard: Release
    init(_ command: Command, _ raw: Handle, _ discard: @escaping Release) {
        self.command = command
        self.raw = raw
        self.discard = discard
    }
    deinit { if let raw { discard(raw) } }
    var device: Device { command.device }
    func encode(_ resources: [Resource?] = [], _ body: (Handle, ErrorSlot) -> Bool?) {
        guard let raw, resources.allSatisfy({ $0 == nil || $0?.device === device }) else {
            command.fail("Ended encoder or foreign resource")
            return
        }
        command.perform { body(raw, $0) }
    }
}

final class Blit: Encoder {
    @objc(fillBuffer:range:value:)
    func fill(_ buffer: Buffer, range: NSRange, value: UInt8) {
        guard range.location >= 0, range.length >= 0, range.location <= buffer.length,
              range.length <= buffer.length - UInt(range.location) else {
            command.fail("Invalid fill range")
            return
        }
        encode([buffer]) {
            device.ops.blit_encoder_fill_buffer?($0, buffer.raw, UInt64(range.location),
                                                  UInt64(range.length), value, $1)
        }
    }
    func endEncoding() {
        guard let end = device.ops.blit_encoder_end else { command.fail("Missing blit end"); return }
        encode { end($0, $1) }
        raw = nil
    }
}

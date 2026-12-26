@_implementationOnly import OpenGLEngine
import OpenGLPrivate
import Synchronization

/// What there is of a context beside the engine's.
private final class ContextState: Sendable {
    let format: FormatObject, formatObject: OpaqueFormat
    let users = Mutex(1)
    let values: Mutex<ContextValues>

    init(_ format: FormatObject, _ object: UnsafeMutableRawPointer) {
        (self.format, formatObject) = (format, OpaqueFormat(pointer: object))
        values = Mutex(ContextValues(isSoftware: (try? format.format.value(of: 73, screen: 0)) == 0))
        format.users.withLock { $0 += 1 }
    }
}

/// The pointer that programs have for a format, which is kept for them.
private struct OpaqueFormat: @unchecked Sendable { let pointer: UnsafeMutableRawPointer }

private func state(_ context: OpaquePointer?) throws(Failure) -> ContextState {
    guard let context else { throw .context }
    return Unmanaged<ContextState>.fromOpaque(GLObjectState(context)).takeUnretainedValue()
}

/// Makes a context for a format, which shares textures and the like with another one.
///
/// QUIRK: with a bad format or one that can't share, what `out` points to stays as it is. Observed on macOS 27.0; pinned by TestContexts
/// in Tests/main.m.
@_cdecl("CGLCreateContext") public func createContext(_ format: UnsafeMutableRawPointer?, _ shared: OpaquePointer?, _ out: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    result { () throws(Failure) in
        let out = try place(out)
        guard let object = format, let format = FormatObject.at(object) else { throw .pixelFormat }
        let profile = format.format.profile
        // Those of the old profile and of the new ones have nothing in common.
        if shared != nil, (try state(shared).format.format.profile == .legacy) != (profile == .legacy) { throw .match }
        let state = Unmanaged.passRetained(ContextState(format, object))
        out.pointee = GLObjectCreate(profile.rawValue, shared, state.toOpaque()) { state in
            let state = Unmanaged<ContextState>.fromOpaque(state)
            state.takeUnretainedValue().format.release()
            state.release()
        }
        if out.pointee == nil {
            format.release()
            state.release()
            throw .codeModule
        }
    }
}

/// Gives up a context. When nothing keeps it any more it ends, and the thread has none if it was the current one.
@_cdecl("CGLDestroyContext") public func destroyContext(_ context: OpaquePointer?) -> Int32 {
    result { () throws(Failure) in
        let left = try state(context).users.withLock { count in count -= 1; return count }
        if left == 0 { GLObjectDestroy(context!) }
    }
}

/// Gives up a context.
@_cdecl("CGLReleaseContext") public func releaseContext(_ context: OpaquePointer?) { _ = destroyContext(context) }

/// Keeps a context, and gives it back.
@_cdecl("CGLRetainContext") public func retainContext(_ context: OpaquePointer?) -> OpaquePointer? {
    try? state(context).users.withLock { $0 += 1 }
    return context
}

/// How many keep a context.
@_cdecl("CGLGetContextRetainCount") public func contextRetainCount(_ context: OpaquePointer?) -> UInt32 {
    (try? state(context).users.withLock { UInt32($0) }) ?? 0
}

/// The format a context was made for, which the context keeps.
@_cdecl("CGLGetPixelFormat") public func pixelFormat(of context: OpaquePointer?) -> UnsafeMutableRawPointer? {
    (try? state(context))?.formatObject.pointer
}

/// What is the same for contexts that share their objects.
@_cdecl("CGLGetShareGroup") public func shareGroup(of context: OpaquePointer?) -> UnsafeMutableRawPointer? { context.map { GLObjectGroup($0) } }

/// The context that the thread's calls go to.
@_cdecl("CGLGetCurrentContext") public func currentContext() -> OpaquePointer? { GLCurrentObject() }

/// Has the thread's calls go to a context, or nowhere.
@_cdecl("CGLSetCurrentContext") public func setCurrentContext(_ context: OpaquePointer?) -> Int32 {
    GLSetCurrentObject(context)
    return 0
}

/// Holds a context for the thread. Others that lock it wait.
@_cdecl("CGLLockContext") public func lockContext(_ context: OpaquePointer?) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        GLObjectLock(context!)
    }
}

/// Lets others lock a context.
@_cdecl("CGLUnlockContext") public func unlockContext(_ context: OpaquePointer?) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        GLObjectUnlock(context!)
    }
}

/// Runs the body with a context current, and has the former one again after it. Without one, it runs with what is current.
func within<T>(_ context: OpaquePointer?, _ body: () -> T) -> T {
    let before = GLCurrentObject()
    guard let context, context != before else { return body() }
    GLSetCurrentObject(context)
    defer { GLSetCurrentObject(before) }
    return body()
}

// MARK: - Parameters

/// Changes a parameter of a context.
@_cdecl("CGLSetParameter") public func setParameter(_ context: OpaquePointer?, _ name: Int32, _ values: UnsafePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        let state = try state(context)
        guard let values else { throw .address }
        let list = Array(UnsafeBufferPointer(start: values, count: ContextValues.count(of: name)))
        var failure: Failure?
        state.values.withLock { all in do throws(Failure) { try all.setParameter(name, list) } catch { failure = error } }
        if let failure { throw failure }
    }
}

/// A parameter of a context.
@_cdecl("CGLGetParameter") public func parameter(_ context: OpaquePointer?, _ name: Int32, _ values: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        let state = try state(context), values = try place(values)
        for (index, value) in try state.values.withLock({ $0 }).parameter(name).enumerated() { values[index] = value }
    }
}

private func setSwitch(_ context: OpaquePointer?, _ name: Int32, _ isOn: Bool) -> Int32 {
    result { () throws(Failure) in
        let state = try state(context)
        var failure: Failure?
        state.values.withLock { all in do throws(Failure) { try all.enable(name, isOn) } catch { failure = error } }
        if let failure { throw failure }
    }
}

/// Turns a switch of a context on.
@_cdecl("CGLEnable") public func enable(_ context: OpaquePointer?, _ name: Int32) -> Int32 { setSwitch(context, name, true) }

/// Turns a switch of a context off.
@_cdecl("CGLDisable") public func disable(_ context: OpaquePointer?, _ name: Int32) -> Int32 { setSwitch(context, name, false) }

/// Whether a switch of a context is on.
@_cdecl("CGLIsEnabled") public func isEnabled(_ context: OpaquePointer?, _ name: Int32, _ value: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        let state = try state(context), value = try place(value)
        value.pointee = 0
        value.pointee = try state.values.withLock({ $0 }).isEnabled(name) ? 1 : 0
    }
}

/// Chooses one of a format's renderers, of which there is one.
@_cdecl("CGLSetVirtualScreen") public func setVirtualScreen(_ context: OpaquePointer?, _ screen: Int32) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        guard screen == 0 else { throw .value }
    }
}

/// Which of a format's renderers draws.
@_cdecl("CGLGetVirtualScreen") public func virtualScreen(_ context: OpaquePointer?, _ screen: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        try place(screen).pointee = 0
    }
}

// MARK: - What a context draws into. There is nothing but the framebuffers that a program makes.

/// Ends a frame.
@_cdecl("CGLFlushDrawable") public func flushDrawable(_ context: OpaquePointer?) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        within(context) { glFlush() }
    }
}

/// Takes a context off what it draws into.
@_cdecl("CGLClearDrawable") public func clearDrawable(_ context: OpaquePointer?) -> Int32 {
    result { () throws(Failure) in _ = try state(context) }
}

/// Has a context know that its window changed.
@_cdecl("CGLUpdateContext") public func updateContext(_ context: OpaquePointer?) -> Int32 {
    result { () throws(Failure) in _ = try state(context) }
}

/// Would draw on a whole display. No format allows that any more.
@_cdecl("CGLSetFullScreen") public func setFullScreen(_ context: OpaquePointer?) -> Int32 { setFullScreen(context, onDisplay: 1) }

/// Would draw on a whole display. No format allows that any more.
@_cdecl("CGLSetFullScreenOnDisplay") public func setFullScreen(_ context: OpaquePointer?, onDisplay display: UInt32) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        throw .fullScreen
    }
}

/// Would draw into memory. No format allows that any more.
@_cdecl("CGLSetOffScreen") public func setOffScreen(_ context: OpaquePointer?, _ width: Int32, _ height: Int32, _ rowBytes: Int32, _ memory: UnsafeMutableRawPointer?) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        throw .offScreen
    }
}

/// The memory that a context draws into, which is none.
@_cdecl("CGLGetOffScreen") public func offScreen(_ context: OpaquePointer?, _ width: UnsafeMutablePointer<Int32>?, _ height: UnsafeMutablePointer<Int32>?, _ rowBytes: UnsafeMutablePointer<Int32>?, _ memory: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        width?.pointee = 0
        height?.pointee = 0
        rowBytes?.pointee = 0
        memory?.pointee = nil
    }
}

// MARK: - Pixel buffers, which macOS 27.0 doesn't make any more: framebuffer objects took their place.

/// Would make a pixel buffer.
@_cdecl("CGLCreatePBuffer") public func createPBuffer(_ width: Int32, _ height: Int32, _ target: UInt32, _ format: UInt32, _ level: Int32, _ out: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    out?.pointee = nil
    return Failure.drawable.rawValue
}

/// Gives up a pixel buffer.
@_cdecl("CGLDestroyPBuffer") public func destroyPBuffer(_ buffer: OpaquePointer?) -> Int32 { Failure.address.rawValue }

/// The size and format of a pixel buffer.
@_cdecl("CGLDescribePBuffer") public func describePBuffer(_ buffer: OpaquePointer?, _ width: UnsafeMutablePointer<Int32>?, _ height: UnsafeMutablePointer<Int32>?, _ target: UnsafeMutablePointer<UInt32>?, _ format: UnsafeMutablePointer<UInt32>?, _ level: UnsafeMutablePointer<Int32>?) -> Int32 {
    Failure.address.rawValue
}

/// Has a texture show a pixel buffer.
@_cdecl("CGLTexImagePBuffer") public func texImagePBuffer(_ context: OpaquePointer?, _ buffer: OpaquePointer?, _ source: UInt32) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        throw .address
    }
}

/// Keeps a pixel buffer, and gives it back.
@_cdecl("CGLRetainPBuffer") public func retainPBuffer(_ buffer: OpaquePointer?) -> OpaquePointer? { buffer }

/// Gives up a pixel buffer.
@_cdecl("CGLReleasePBuffer") public func releasePBuffer(_ buffer: OpaquePointer?) {}

/// How many keep a pixel buffer.
@_cdecl("CGLGetPBufferRetainCount") public func pBufferRetainCount(_ buffer: OpaquePointer?) -> UInt32 { 0 }

/// Has a context draw into a pixel buffer.
@_cdecl("CGLSetPBuffer") public func setPBuffer(_ context: OpaquePointer?, _ buffer: OpaquePointer?, _ face: UInt32, _ level: Int32, _ screen: Int32) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        throw .address
    }
}

/// The pixel buffer that a context draws into, which is none.
@_cdecl("CGLGetPBuffer") public func pBuffer(_ context: OpaquePointer?, _ buffer: UnsafeMutablePointer<OpaquePointer?>?, _ face: UnsafeMutablePointer<UInt32>?, _ level: UnsafeMutablePointer<Int32>?, _ screen: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        _ = try state(context)
        buffer?.pointee = nil
        face?.pointee = 0
        level?.pointee = 0
        screen?.pointee = 0
    }
}

// MARK: - Copying

/// Copies parts of a context's state to another one: those of `glPushAttrib` that the mask has.
@_cdecl("CGLCopyContext") public func copyContext(_ source: OpaquePointer?, _ target: OpaquePointer?, _ mask: UInt32) -> Int32 {
    result { () throws(Failure) in
        _ = (try state(source), try state(target))
        let steps = within(source) { stateSteps(mask) }
        within(target) { for step in steps { step() } }
    }
}

/// What has the current context's state again wherever it runs.
private func stateSteps(_ mask: UInt32) -> [() -> Void] {
    func numbers(_ name: UInt32) -> [Double] {
        var values = [Double](repeating: 0, count: 16)
        glGetDoublev(name, &values)
        return values
    }
    // The state is asked for at once, and set later. Colors are signed or not, and stay the bits they are.
    func integer(_ name: UInt32) -> Int32 {
        var values = [Int32](repeating: 0, count: 16)
        glGetIntegerv(name, &values)
        return values[0]
    }
    func number(_ name: UInt32) -> UInt32 { UInt32(bitPattern: integer(name)) }
    var steps: [() -> Void] = []
    func has(_ bit: UInt32) -> Bool { mask & bit != 0 }
    if has(0x1) {
        let color = numbers(0x0B00), normal = numbers(0x0B02), texture = numbers(0x0B03)
        steps.append { glColor4dv(color); glNormal3dv(normal); glTexCoord4dv(texture) }
    }
    if has(0x2) { let size = numbers(0x0B11)[0]; steps.append { glPointSize(Float(size)) } }
    if has(0x4) {
        let width = numbers(0x0B21)[0], pattern = UInt16(truncatingIfNeeded: integer(0x0B25)), factor = integer(0x0B26)
        steps.append { glLineWidth(Float(width)); glLineStipple(factor, pattern) }
    }
    if has(0x8) {
        let cull = number(0x0B45), front = number(0x0B46), modes = numbers(0x0B40)
        steps.append { glCullFace(cull); glFrontFace(front); glPolygonMode(0x0404, UInt32(modes[0])); glPolygonMode(0x0405, UInt32(modes[1])) }
    }
    if has(0x100) {
        let function = number(0x0B74), writes = integer(0x0B72) != 0, clear = numbers(0x0B73)[0]
        steps.append { glDepthFunc(function); glDepthMask(writes ? 1 : 0); glClearDepth(clear) }
    }
    if has(0x400) {
        let function = number(0x0B92), reference = integer(0x0B97), values = number(0x0B93), writes = number(0x0B98), clear = integer(0x0B91)
        let operations = (number(0x0B94), number(0x0B95), number(0x0B96))
        steps.append {
            glStencilFunc(function, reference, values)
            glStencilOp(operations.0, operations.1, operations.2)
            glStencilMask(writes)
            glClearStencil(clear)
        }
    }
    if has(0x800) {
        let view = numbers(0x0BA2).map { Int32($0) }, depth = numbers(0x0B70)
        steps.append { glViewport(view[0], view[1], view[2], view[3]); glDepthRange(depth[0], depth[1]) }
    }
    if has(0x1000) { let mode = number(0x0BA0); steps.append { glMatrixMode(mode) } }
    if has(0x4000) {
        let clear = numbers(0x0C22).map { Float($0) }, writes = numbers(0x0C23).map { $0 != 0 ? UInt8(1) : 0 }
        let source = number(0x0BE1), destination = number(0x0BE0), function = number(0x0BC1), reference = numbers(0x0BC2)[0], logic = number(0x0BF0)
        steps.append {
            glClearColor(clear[0], clear[1], clear[2], clear[3])
            glColorMask(writes[0], writes[1], writes[2], writes[3])
            glBlendFunc(source, destination)
            glAlphaFunc(function, Float(reference))
            glLogicOp(logic)
        }
    }
    if has(0x8000) { for name: UInt32 in 0x0C50...0x0C54 { let mode = number(name); steps.append { glHint(name, mode) } } }
    if has(0x80000) { let box = numbers(0x0C10).map { Int32($0) }; steps.append { glScissor(box[0], box[1], box[2], box[3]) } }
    if has(0x2000) {
        // Smooth points, lines and polygons, stipple, culling, lights, materials, fog, depth, stencil, normals, alpha, dither,
        // blending, logic, scissor, textures and their coordinates, planes, offsets.
        let names: [UInt32] = [0x0B10, 0x0B20, 0x0B24, 0x0B41, 0x0B42, 0x0B44, 0x0B50, 0x0B57, 0x0B60, 0x0B71, 0x0B90, 0x0BA1, 0x0BC0, 0x0BD0,
                               0x0BE2, 0x0BF1, 0x0BF2, 0x0C11, 0x0C60, 0x0C61, 0x0C62, 0x0C63, 0x0D80, 0x0DE0, 0x0DE1, 0x2A01, 0x2A02, 0x8037, 0x809D]
            + Array(0x3000...0x3005) + Array(0x4000...0x4007)
        for name in names { let isOn = glIsEnabled(name) != 0; steps.append { isOn ? glEnable(name) : glDisable(name) } }
    }
    return steps
}

import OpenGLPrivate
import Synchronization

/// What a `CGLPixelFormatObj` points to.
final class FormatObject: Sendable {
    let format: PixelFormat
    let users = Mutex(1)

    init(_ format: PixelFormat) { self.format = format }

    static func at(_ object: UnsafeRawPointer?) -> FormatObject? {
        object.map { Unmanaged<FormatObject>.fromOpaque($0).takeUnretainedValue() }
    }

    /// Counts a user less. The last one ends it.
    func release() {
        let left = users.withLock { count in count -= 1; return count }
        if left == 0 { Unmanaged.passUnretained(self).release() }
    }
}

/// Runs the body, and gives the number of what it fails with.
func result(_ body: () throws(Failure) -> Void) -> Int32 {
    do { try body() } catch { return error.rawValue }
    return 0
}

/// The memory where a function puts what it finds.
func place<T>(_ pointer: UnsafeMutablePointer<T>?) throws(Failure) -> UnsafeMutablePointer<T> {
    guard let pointer else { throw .address }
    return pointer
}

/// Finds a format for buffers with the wanted attributes, a list that ends with 0, and how many renderers have it.
@_cdecl("CGLChoosePixelFormat") public func choosePixelFormat(_ attributes: UnsafePointer<Int32>?, _ out: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ count: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        let out = try place(out), count = try place(count)
        (out.pointee, count.pointee) = (nil, 0)
        guard var next = attributes else { throw .address }
        let format = try PixelFormat { defer { next += 1 }; return next.pointee }
        (out.pointee, count.pointee) = (Unmanaged.passRetained(FormatObject(format)).toOpaque(), 1)
    }
}

/// Gives up a pixel format.
@_cdecl("CGLDestroyPixelFormat") public func destroyPixelFormat(_ object: UnsafeRawPointer?) -> Int32 {
    FormatObject.at(object)?.release()
    return 0
}

/// The value of an attribute for one of the renderers that have a format.
@_cdecl("CGLDescribePixelFormat") public func describePixelFormat(_ object: UnsafeRawPointer?, _ screen: Int32, _ attribute: Int32, _ value: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        guard let format = FormatObject.at(object)?.format else { throw .pixelFormat }
        try place(value).pointee = format.value(of: attribute, screen: screen)
    }
}

/// Gives up a pixel format.
@_cdecl("CGLReleasePixelFormat") public func releasePixelFormat(_ object: UnsafeRawPointer?) { FormatObject.at(object)?.release() }

/// Keeps a pixel format, and gives it back.
@_cdecl("CGLRetainPixelFormat") public func retainPixelFormat(_ object: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
    FormatObject.at(object)?.users.withLock { $0 += 1 }
    return object
}

/// How many keep a pixel format.
@_cdecl("CGLGetPixelFormatRetainCount") public func pixelFormatRetainCount(_ object: UnsafeRawPointer?) -> UInt32 {
    FormatObject.at(object).map { UInt32($0.users.withLock { $0 }) } ?? 0
}

// MARK: - Renderers

/// What a `CGLRendererInfoObj` points to: there is one renderer, so that it has nothing.
private final class RendererList: Sendable {}

/// Lists the renderers of some displays.
@_cdecl("CGLQueryRendererInfo") public func queryRendererInfo(_ displays: UInt32, _ out: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ count: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        let out = try place(out), count = try place(count)
        (out.pointee, count.pointee) = (nil, 0)
        guard displays != 0 else { throw .display }
        (out.pointee, count.pointee) = (Unmanaged.passRetained(RendererList()).toOpaque(), 1)
    }
}

/// A property of one of the listed renderers. Without memory for it, whether there is that renderer.
@_cdecl("CGLDescribeRenderer") public func describeRenderer(_ list: UnsafeRawPointer?, _ index: Int32, _ property: Int32, _ value: UnsafeMutablePointer<Int32>?) -> Int32 {
    result { () throws(Failure) in
        guard list != nil else { throw .rendererInfo }
        guard index == 0 else { throw .value }
        let found = try Renderer.value(of: property)
        value?.pointee = found
    }
}

/// Gives up a list of renderers.
@_cdecl("CGLDestroyRendererInfo") public func destroyRendererInfo(_ list: UnsafeRawPointer?) -> Int32 {
    guard let list else { return Failure.rendererInfo.rawValue }
    Unmanaged<RendererList>.fromOpaque(list).release()
    return 0
}

/// The device of OpenCL that a renderer is. There is none.
@_cdecl("CGLGetDeviceFromGLRenderer") public func device(ofRenderer renderer: Int32) -> UnsafeMutableRawPointer? { nil }

// MARK: - The library

private let options = Mutex(GlobalOptions())

/// Changes a setting of the library.
@_cdecl("CGLSetOption") public func setOption(_ option: Int32, _ value: Int32) -> Int32 {
    options.withLock { options in result { () throws(Failure) in try options.set(option, value) } }
}

/// A setting of the library.
@_cdecl("CGLGetOption") public func option(_ option: Int32, _ value: UnsafeMutablePointer<Int32>?) -> Int32 {
    options.withLock { options in result { () throws(Failure) in try place(value).pointee = options.value(of: option) } }
}

/// Changes a setting of the library.
@_cdecl("CGLSetGlobalOption") public func setGlobalOption(_ option: Int32, _ value: UnsafePointer<Int32>?) -> Int32 {
    value.map { setOption(option, $0.pointee) } ?? Failure.address.rawValue
}

/// A setting of the library.
@_cdecl("CGLGetGlobalOption") public func globalOption(_ name: Int32, _ value: UnsafeMutablePointer<Int32>?) -> Int32 { option(name, value) }

/// The version of CGL, which is 1.2.
@_cdecl("CGLGetVersion") public func version(_ major: UnsafeMutablePointer<Int32>?, _ minor: UnsafeMutablePointer<Int32>?) {
    major?.pointee = 1
    minor?.pointee = 2
}

/// What an error means, in a few words of English. The text stays.
@_cdecl("CGLErrorString") public func errorString(_ code: Int32) -> UnsafePointer<CChar> { Texts.shared.text(ErrorText.ofCGL(code)) }

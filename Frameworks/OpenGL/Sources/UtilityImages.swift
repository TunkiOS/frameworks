@_implementationOnly import OpenGLEngine
import OpenGLPrivate

/// The settings of `glPixelStorei` for reading (`GL_UNPACK_…`) or for writing.
private func store(isReading: Bool) -> PixelStore {
    func value(_ name: UInt32, _ usual: Int32) -> Int {
        var value = usual
        glGetIntegerv(isReading ? name : name + 0x10, &value)
        return Int(value)
    }
    var store = PixelStore()
    store.swapsBytes = value(0x0CF0, 0) != 0
    store.rowLength = value(0x0CF2, 0)
    store.skippedRows = value(0x0CF3, 0)
    store.skippedPixels = value(0x0CF4, 0)
    store.alignment = max(value(0x0CF5, 4), 1)
    return store
}

/// Runs the body, and gives the number of what it fails with.
private func result(_ context: OpaquePointer?, _ body: () throws(UtilityError) -> Void) -> Int32 {
    within(context) {
        do throws(UtilityError) { try body() } catch { return error.rawValue }
        return 0
    }
}

/// Makes an image of another size, and another type if one wants.
@_cdecl("gluScaleImage") public func scaleImage(_ format: UInt32, _ width: Int32, _ height: Int32, _ type: UInt32, _ data: UnsafeRawPointer?, _ newWidth: Int32, _ newHeight: Int32, _ newType: UInt32, _ out: UnsafeMutableRawPointer?) -> Int32 {
    scaleImage(nil, format, width, height, type, data, newWidth, newHeight, newType, out)
}
/// `gluScaleImage` in a context.
@_cdecl("gluScaleImageCTX") public func scaleImage(_ context: OpaquePointer?, _ format: UInt32, _ width: Int32, _ height: Int32, _ type: UInt32, _ data: UnsafeRawPointer?, _ newWidth: Int32, _ newHeight: Int32, _ newType: UInt32, _ out: UnsafeMutableRawPointer?) -> Int32 {
    result(context) { () throws(UtilityError) in
        if width == 0 || height == 0 || newWidth == 0 || newHeight == 0 { return }
        guard width > 0, height > 0, newWidth > 0, newHeight > 0 else { throw .value }
        let layout = try PixelLayout(format: format, type: type), newLayout = try PixelLayout(format: format, type: newType)
        guard let data, let out else { throw .value }
        PixelImage(data, width: Int(width), height: Int(height), layout: layout, store: store(isReading: true))
            .scaled(width: Int(newWidth), height: Int(newHeight)).write(to: out, layout: newLayout, store: store(isReading: false))
    }
}

/// The settings that the images of a mipmap have, which are close together. The program's are there again after the body.
private func withPlainRows(_ body: () -> Void) {
    let names: [UInt32] = [0x0CF0, 0x0CF2, 0x0CF3, 0x0CF4, 0x0CF5, 0x806D, 0x806E]
    let old = names.map { name in
        var value: Int32 = name == 0x0CF5 ? 4 : 0
        glGetIntegerv(name, &value)
        return value
    }
    for name in names { glPixelStorei(name, name == 0x0CF5 ? 1 : 0) }
    body()
    for (name, value) in zip(names, old) { glPixelStorei(name, value) }
}

private struct Levels { var first: Int32 = 0, base: Int32 = 0, last: Int32? }

/// Loads an image and its halves as a texture of one or two dimensions.
private func build(_ dimensions: Int, _ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ format: UInt32, _ type: UInt32, _ levels: Levels, _ data: UnsafeRawPointer?) throws(UtilityError) {
    guard width >= 1, height >= 1 else { throw .value }
    if let last = levels.last { guard levels.base >= levels.first, levels.first >= 0, last >= levels.base else { throw .value } }
    let layout = try PixelLayout(format: format, type: type)
    guard let data else { throw .value }
    var most: Int32 = 0
    glGetIntegerv(0x0D33, &most)
    // Without an answer there is no limit but that of all engines.
    let limit = most > 0 ? Int(most) >> min(Int(levels.first), 30) : 1 << 14
    var plain = PixelStore()
    plain.alignment = 1
    var image = PixelImage(data, width: Int(width), height: Int(height), layout: layout, store: store(isReading: true))
        .scaled(width: Mipmap.size(near: Int(width), limit: limit), height: Mipmap.size(near: Int(height), limit: limit), coversOnly: true)
    let last = Int(levels.first) + Mipmap.last(width: image.width, height: image.height)
    withPlainRows {
        var bytes = [UInt8](repeating: 0, count: image.width * image.height * layout.bytesPerPixel)
        for level in Int(levels.first)...last where levels.last.map({ level <= Int($0) }) ?? true {
            if level > Int(levels.first) { image = image.halved() }
            if level < Int(levels.base) { continue }
            bytes.withUnsafeMutableBytes { bytes in
                image.write(to: bytes.baseAddress!, layout: layout, store: plain)
                if dimensions == 1 {
                    glTexImage1D(target, Int32(level), `internal`, Int32(image.width), 0, format, type, bytes.baseAddress!)
                } else {
                    glTexImage2D(target, Int32(level), `internal`, Int32(image.width), Int32(image.height), 0, format, type, bytes.baseAddress!)
                }
            }
        }
    }
}

/// The same for three dimensions.
private func build(_ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ depth: Int32, _ format: UInt32, _ type: UInt32, _ levels: Levels, _ data: UnsafeRawPointer?) throws(UtilityError) {
    guard width >= 1, height >= 1, depth >= 1 else { throw .value }
    if let last = levels.last { guard levels.base >= levels.first, levels.first >= 0, last >= levels.base else { throw .value } }
    let layout = try PixelLayout(format: format, type: type)
    guard let data else { throw .value }
    func value(_ name: UInt32) -> Int {
        var value: Int32 = 0
        glGetIntegerv(name, &value)
        return Int(value)
    }
    let most = value(0x8073), limit = most > 0 ? most >> min(Int(levels.first), 30) : 1 << 11
    let store = store(isReading: true), skipped = value(0x806D), imageRows = value(0x806E) > 0 ? value(0x806E) : Int(height)
    let imageBytes = layout.stride(width: Int(width), store) * imageRows
    let size = [width, height, depth].map { Mipmap.size(near: Int($0), limit: limit) }
    let slices = (0..<Int(depth)).map {
        PixelImage(data + ($0 + skipped) * imageBytes, width: Int(width), height: Int(height), layout: layout, store: store).scaled(width: size[0], height: size[1], coversOnly: true)
    }
    var volume = PixelImage.scaled(slices, depth: size[2])
    var plain = PixelStore()
    plain.alignment = 1
    let last = Int(levels.first) + Mipmap.last(width: size[0], height: size[1], depth: size[2])
    withPlainRows {
        for level in Int(levels.first)...last where levels.last.map({ level <= Int($0) }) ?? true {
            if level > Int(levels.first) { volume = PixelImage.halved(volume) }
            if level < Int(levels.base) { continue }
            let step = volume[0].width * volume[0].height * layout.bytesPerPixel
            var bytes = [UInt8](repeating: 0, count: step * volume.count)
            bytes.withUnsafeMutableBytes { bytes in
                for (index, slice) in volume.enumerated() { slice.write(to: bytes.baseAddress! + index * step, layout: layout, store: plain) }
                glTexImage3D(target, Int32(level), `internal`, Int32(volume[0].width), Int32(volume[0].height), Int32(volume.count), 0, format, type, bytes.baseAddress!)
            }
        }
    }
}

/// A texture of one dimension with all its levels. Its size becomes powers of two.
@_cdecl("gluBuild1DMipmaps") public func build1(_ target: UInt32, _ internal: Int32, _ width: Int32, _ format: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    result(nil) { () throws(UtilityError) in try build(1, target, `internal`, width, 1, format, type, Levels(), data) }
}

/// `gluBuild1DMipmaps` in a context.
@_cdecl("gluBuild1DMipmapsCTX") public func build1(_ context: OpaquePointer?, _ target: UInt32, _ internal: Int32, _ width: Int32, _ format: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    result(context) { () throws(UtilityError) in try build(1, target, `internal`, width, 1, format, type, Levels(), data) }
}

/// A texture of one dimension with some of the levels that follow from the given one.
@_cdecl("gluBuild1DMipmapLevels") public func build1Levels(_ target: UInt32, _ internal: Int32, _ width: Int32, _ format: UInt32, _ type: UInt32, _ level: Int32, _ base: Int32, _ last: Int32, _ data: UnsafeRawPointer?) -> Int32 {
    result(nil) { () throws(UtilityError) in try build(1, target, `internal`, width, 1, format, type, Levels(first: level, base: base, last: last), data) }
}

/// `gluBuild1DMipmapLevels` in a context.
@_cdecl("gluBuild1DMipmapLevelsCTX") public func build1Levels(_ context: OpaquePointer?, _ target: UInt32, _ internal: Int32, _ width: Int32, _ format: UInt32, _ type: UInt32, _ level: Int32, _ base: Int32, _ last: Int32, _ data: UnsafeRawPointer?) -> Int32 {
    result(context) { () throws(UtilityError) in try build(1, target, `internal`, width, 1, format, type, Levels(first: level, base: base, last: last), data) }
}

/// A texture of two dimensions with all its levels. Its size becomes powers of two.
@_cdecl("gluBuild2DMipmaps") public func build2(_ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ format: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    result(nil) { () throws(UtilityError) in try build(2, target, `internal`, width, height, format, type, Levels(), data) }
}

/// `gluBuild2DMipmaps` in a context.
@_cdecl("gluBuild2DMipmapsCTX") public func build2(_ context: OpaquePointer?, _ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ format: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    result(context) { () throws(UtilityError) in try build(2, target, `internal`, width, height, format, type, Levels(), data) }
}

/// A texture of two dimensions with some of the levels that follow from the given one.
@_cdecl("gluBuild2DMipmapLevels") public func build2Levels(_ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ format: UInt32, _ type: UInt32, _ level: Int32, _ base: Int32, _ last: Int32, _ data: UnsafeRawPointer?) -> Int32 {
    result(nil) { () throws(UtilityError) in try build(2, target, `internal`, width, height, format, type, Levels(first: level, base: base, last: last), data) }
}

/// `gluBuild2DMipmapLevels` in a context.
@_cdecl("gluBuild2DMipmapLevelsCTX") public func build2Levels(_ context: OpaquePointer?, _ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ format: UInt32, _ type: UInt32, _ level: Int32, _ base: Int32, _ last: Int32, _ data: UnsafeRawPointer?) -> Int32 {
    result(context) { () throws(UtilityError) in try build(2, target, `internal`, width, height, format, type, Levels(first: level, base: base, last: last), data) }
}

/// A texture of three dimensions with all its levels. Its size becomes powers of two.
@_cdecl("gluBuild3DMipmaps") public func build3(_ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ depth: Int32, _ format: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    result(nil) { () throws(UtilityError) in try build(target, `internal`, width, height, depth, format, type, Levels(), data) }
}

/// `gluBuild3DMipmaps` in a context.
@_cdecl("gluBuild3DMipmapsCTX") public func build3(_ context: OpaquePointer?, _ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ depth: Int32, _ format: UInt32, _ type: UInt32, _ data: UnsafeRawPointer?) -> Int32 {
    result(context) { () throws(UtilityError) in try build(target, `internal`, width, height, depth, format, type, Levels(), data) }
}

/// A texture of three dimensions with some of the levels that follow from the given one.
@_cdecl("gluBuild3DMipmapLevels") public func build3Levels(_ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ depth: Int32, _ format: UInt32, _ type: UInt32, _ level: Int32, _ base: Int32, _ last: Int32, _ data: UnsafeRawPointer?) -> Int32 {
    result(nil) { () throws(UtilityError) in try build(target, `internal`, width, height, depth, format, type, Levels(first: level, base: base, last: last), data) }
}

/// `gluBuild3DMipmapLevels` in a context.
@_cdecl("gluBuild3DMipmapLevelsCTX") public func build3Levels(_ context: OpaquePointer?, _ target: UInt32, _ internal: Int32, _ width: Int32, _ height: Int32, _ depth: Int32, _ format: UInt32, _ type: UInt32, _ level: Int32, _ base: Int32, _ last: Int32, _ data: UnsafeRawPointer?) -> Int32 {
    result(context) { () throws(UtilityError) in try build(target, `internal`, width, height, depth, format, type, Levels(first: level, base: base, last: last), data) }
}

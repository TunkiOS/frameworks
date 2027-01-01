#if os(macOS) || !canImport(Darwin) && !_pointerBitWidth(_64)
#if canImport(Darwin)
import ApplicationServices
#endif
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// HITheme's shapes, as HIShapeRefs from HIServices: thin bindings over
// ThemeControls, ThemeWindows and ThemeTrack. Off Apple platforms only the
// 32-bit HIServices has HIShape, so these aren't built for 64 bits there.

private let paramErr = ThemeStatus.parameter.rawValue
private let noErr = ThemeStatus.noError.rawValue
/// errWindowRegionCodeInvalid.
private let invalidRegionCode: Int32 = -30593

/// A new shape covering the rectangles, the caller's to release.
private func shape(_ rects: [ThemeRect]) -> UnsafeRawPointer? {
    #if canImport(Darwin)
    if rects.count == 1, let made = HIShapeCreateWithRect([rects[0].hiRect]) {
        return UnsafeRawPointer(made.toOpaque())
    }
    let mutable = HIShapeCreateMutable()!.takeRetainedValue()
    for rect in rects where !rect.isEmpty { HIShapeUnionWithRect(mutable, [rect.hiRect]) }
    return UnsafeRawPointer(Unmanaged.passRetained(mutable).toOpaque())
    #else
    return makeShape(covering: rects.count == 1 ? [rects[0].hiRect] : rects.filter { !$0.isEmpty }.map(\.hiRect))
    #endif
}

private func write(_ rects: [ThemeRect], to output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let output else { return paramErr }
    output.pointee = shape(rects)
    return noErr
}

/// Makes the shape a button answers clicks in.
@c(HIThemeGetButtonShape)
public func themeButtonShape(_ bounds: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeButtonDrawInfo>?,
                             _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let bounds, let info, let layout = ThemeControls.button(UInt16(info.pointee.kind)) else { return paramErr }
    return write(layout.shape.map { [$0.apply(to: ThemeRect(bounds.pointee))] } ?? [], to: output)
}

/// Makes a menu's background shape; a kind of menu there isn't gets an
/// empty shape, and the call fails.
@c(HIThemeGetMenuBackgroundShape)
public func themeMenuBackgroundShape(_ menu: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeMenuDrawInfo>?,
                                     _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let menu, let info, let output else { return paramErr }
    let background = ThemeControls.menuBackground(ThemeRect(menu.pointee), type: UInt16(info.pointee.menuType))
    output.pointee = shape(background.map { [$0] } ?? [])
    return background == nil ? paramErr : noErr
}

/// Makes the shape a tab covers.
@c(HIThemeGetTabShape)
public func themeTabShape(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeTabDrawInfo>?,
                          _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let rect, let info else { return paramErr }
    return write([ThemeControls.tabShape(ThemeRect(rect.pointee), direction: UInt16(info.pointee.direction),
                                         position: UInt32(info.pointee.position), version: info.pointee.version)], to: output)
}

/// Makes the shape a tab's drawing covers, its shadow included.
@c(HIThemeGetTabDrawShape)
public func themeTabDrawShape(_ rect: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeTabDrawInfo>?,
                              _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let rect, let info else { return paramErr }
    return write([ThemeControls.tabDrawShape(ThemeRect(rect.pointee), direction: UInt16(info.pointee.direction),
                                             position: UInt32(info.pointee.position), version: info.pointee.version)], to: output)
}

/// Makes the shape of a tab pane's content.
@c(HIThemeGetTabPaneContentShape)
public func themeTabPaneContentShape(_ rect: UnsafePointer<HIRect>?, _ direction: UInt16, _ size: UInt16,
                                     _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let rect else { return paramErr }
    return write([ThemeControls.tabPaneContent(ThemeRect(rect.pointee), direction: direction)], to: output)
}

/// Makes the shape a tab pane's drawing covers.
@c(HIThemeGetTabPaneDrawShape)
public func themeTabPaneDrawShape(_ rect: UnsafePointer<HIRect>?, _ direction: UInt16, _ size: UInt16,
                                  _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let rect else { return paramErr }
    return write([ThemeControls.tabPaneDraw(ThemeRect(rect.pointee))], to: output)
}

/// Makes the shape of a track's thumb; a kind of track there isn't gets an
/// empty shape, and the call fails.
@c(HIThemeGetTrackThumbShape)
public func themeTrackThumbShape(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let info, let output else { return paramErr }
    let track = ThemeTrack(info.pointee)
    guard track.isKnown else {
        output.pointee = shape([])
        return paramErr
    }
    output.pointee = shape([track.thumbShape])
    return noErr
}

/// Makes the shape of one region of a window's frame; every call makes a
/// shape, empty when it fails.
@c(HIThemeGetWindowShape)
public func themeWindowShape(_ content: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeWindowDrawInfo>?, _ code: UInt16,
                             _ output: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let content, let info, let output else { return paramErr }
    switch ThemeWindows.region(code, type: UInt16(info.pointee.windowType), content: ThemeRect(content.pointee),
                               attributes: UInt32(info.pointee.attributes)) {
    case .shape(let rects):
        output.pointee = shape(rects)
        return noErr
    case .refused:
        output.pointee = shape([])
        return paramErr
    case .invalidRegion:
        output.pointee = shape([])
        return invalidRegionCode
    }
}
#endif

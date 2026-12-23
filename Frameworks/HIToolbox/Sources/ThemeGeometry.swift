// HIToolbox is a macOS framework; the C interface also builds where there is no SDK.
#if os(macOS) || !canImport(Darwin)
import CoreFoundation
import HIToolboxPrivate
#if canImport(HIToolboxHeaders)
import HIToolboxHeaders
#endif

// HITheme's rectangles, hit tests and track positions: thin bindings over
// ThemeControls, ThemeWindows and ThemeTrack. The shapes are in
// ThemeShapes.swift.

/// The C headers' CGFloat: Core Graphics' own type on Apple platforms;
/// elsewhere the type the portable header picks, a double on 64-bit targets
/// and a float on 32-bit ones.
#if canImport(Darwin)
public typealias ThemeFloat = CGFloat
#elseif _pointerBitWidth(_64)
public typealias ThemeFloat = Double
#else
public typealias ThemeFloat = Float
#endif

private let paramErr = ThemeStatus.parameter.rawValue
private let noErr = ThemeStatus.noError.rawValue
/// resNotFound.
private let resourceNotFound: Int32 = -192

extension ThemeRect {
    init(_ rect: HIRect) {
        self.init(x: Double(rect.origin.x), y: Double(rect.origin.y), width: Double(rect.size.width), height: Double(rect.size.height))
    }

    var hiRect: HIRect {
        HIRect(origin: CGPoint(x: ThemeFloat(minX), y: ThemeFloat(minY)), size: CGSize(width: ThemeFloat(width), height: ThemeFloat(height)))
    }
}

extension ThemeTrack {
    init(_ info: HIThemeTrackDrawInfo) {
        let isScrollBar = info.kind == 0 || info.kind == 1
        self.init(kind: UInt16(info.kind), bounds: ThemeRect(info.bounds), minimum: info.min, maximum: info.max, value: info.value,
                  attributes: UInt16(info.attributes), viewSize: isScrollBar ? info.trackInfo.scrollbar.viewsize : 0,
                  thumbDirection: isScrollBar ? 0 : UInt8(info.trackInfo.slider.thumbDir))
    }
}

func write(_ rect: ThemeRect, to output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let output else { return paramErr }
    output.pointee = rect.hiRect
    return noErr
}

// MARK: - Buttons

/// Writes the rectangle a button's drawing covers.
@c(HIThemeGetButtonBackgroundBounds)
public func themeButtonBackgroundBounds(_ bounds: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeButtonDrawInfo>?,
                                        _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let bounds, let info, let layout = ThemeControls.button(UInt16(info.pointee.kind)) else { return paramErr }
    return write(layout.background?.apply(to: ThemeRect(bounds.pointee)) ?? .zero, to: output)
}

/// Writes where a button's label or content goes.
@c(HIThemeGetButtonContentBounds)
public func themeButtonContentBounds(_ bounds: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeButtonDrawInfo>?,
                                     _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let bounds, let info, let layout = ThemeControls.button(UInt16(info.pointee.kind)) else { return paramErr }
    return write(layout.content?.apply(to: ThemeRect(bounds.pointee)) ?? .zero, to: output)
}

// MARK: - Grow boxes

/// Writes the rectangle a grow box covers from its origin.
@c(HIThemeGetGrowBoxBounds)
public func themeGrowBoxBounds(_ origin: UnsafePointer<HIPoint>?, _ info: UnsafePointer<HIThemeGrowBoxDrawInfo>?,
                               _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let origin, let info, let output else { return paramErr }
    switch ThemeControls.growBox(kind: UInt16(info.pointee.kind), direction: UInt16(info.pointee.direction), size: UInt16(info.pointee.size)) {
    case .square(let side):
        output.pointee = HIRect(origin: origin.pointee, size: CGSize(width: ThemeFloat(side), height: ThemeFloat(side)))
        return noErr
    case .notFound:
        output.pointee.origin = origin.pointee
        return resourceNotFound
    case .refused:
        return paramErr
    }
}

// MARK: - Scroll bars

/// Writes the part of a scroll bar its thumb moves in: all of it.
@c(HIThemeGetScrollBarTrackRect)
public func themeScrollBarTrackRect(_ bounds: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIScrollBarTrackInfo>?, _ isHorizontal: UInt8,
                                    _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let bounds, info != nil else { return paramErr }
    return write(ThemeControls.scrollBarTrack(ThemeRect(bounds.pointee)), to: output)
}

/// Finds which arrow of a scroll bar a point is on; today's bars have
/// none, so it writes the track and no part and answers false.
@c(HIThemeHitTestScrollBarArrows)
public func themeHitTestScrollBarArrows(_ bounds: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIScrollBarTrackInfo>?, _ isHorizontal: UInt8,
                                        _ point: UnsafePointer<HIPoint>?, _ track: UnsafeMutablePointer<HIRect>?,
                                        _ part: UnsafeMutablePointer<Int16>?) -> UInt8 {
    guard let bounds, info != nil, point != nil else { return 0 }
    track?.pointee = ThemeControls.scrollBarTrack(ThemeRect(bounds.pointee)).hiRect
    part?.pointee = 0
    return 0
}

// MARK: - Tracks

/// Writes what a track draws in.
@c(HIThemeGetTrackBounds)
public func themeTrackBounds(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let info, let bounds = ThemeTrack(info.pointee).trackBounds else { return paramErr }
    return write(bounds, to: output)
}

/// Writes where a track's thumb can be dragged.
@c(HIThemeGetTrackDragRect)
public func themeTrackDragRect(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let info, let output else { return paramErr }
    let track = ThemeTrack(info.pointee)
    output.pointee = track.dragRect.hiRect
    return track.isKnown ? noErr : paramErr
}

/// Writes the rectangle of one part of a track.
@c(HIThemeGetTrackPartBounds)
public func themeTrackPartBounds(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ part: Int16, _ output: UnsafeMutablePointer<HIRect>?) -> Int32 {
    guard let info else { return paramErr }
    let track = ThemeTrack(info.pointee)
    guard track.isKnown else { return paramErr }
    return write(track.bounds(of: part), to: output)
}

/// Writes how many parts a track has and, up to `maximum`, their codes.
@c(HIThemeGetTrackParts)
public func themeTrackParts(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ count: UnsafeMutablePointer<UInt32>?, _ maximum: UInt32,
                            _ buffer: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let info, let parts = ThemeTrack(info.pointee).parts else { return paramErr }
    count?.pointee = UInt32(parts.count)
    if let buffer {
        for (index, part) in parts.prefix(Int(maximum)).enumerated() { buffer[index] = part.rawValue }
    }
    return noErr
}

/// Finds which part of a track a point is in.
@c(HIThemeHitTestTrack)
public func themeHitTestTrack(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ point: UnsafePointer<HIPoint>?, _ part: UnsafeMutablePointer<Int16>?) -> UInt8 {
    guard let info, let point else { return 0 }
    let hit = ThemeTrack(info.pointee).part(atX: Double(point.pointee.x), y: Double(point.pointee.y))
    part?.pointee = hit?.rawValue ?? 0
    return hit == nil ? 0 : 1
}

/// Writes where a track's thumb would be, moved by an offset.
@c(HIThemeGetTrackThumbPositionFromOffset)
public func themeTrackThumbPositionFromOffset(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ offset: UnsafePointer<HIPoint>?,
                                              _ position: UnsafeMutablePointer<ThemeFloat>?) -> Int32 {
    guard let info, let offset, let position else { return paramErr }
    let track = ThemeTrack(info.pointee)
    guard track.isKnown else {
        position.pointee = 0
        return paramErr
    }
    let along = track.isHorizontal ? offset.pointee.x : offset.pointee.y
    if let result = track.thumbPosition(offset: Double(along)) { position.pointee = ThemeFloat(result) }
    return noErr
}

/// Writes where along its track a thumb with the given bounds is.
@c(HIThemeGetTrackThumbPositionFromBounds)
public func themeTrackThumbPositionFromBounds(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ bounds: UnsafePointer<HIRect>?,
                                              _ position: UnsafeMutablePointer<ThemeFloat>?) -> Int32 {
    guard let info, let bounds, let position else { return paramErr }
    let track = ThemeTrack(info.pointee)
    guard track.isKnown else {
        position.pointee = 0
        return paramErr
    }
    let start = track.isHorizontal ? bounds.pointee.origin.x : bounds.pointee.origin.y
    position.pointee = ThemeFloat(track.thumbPosition(ofThumbStart: Double(start)))
    return noErr
}

/// Writes the value a thumb at a position stands for; past the thumb's
/// travel, the track's own value, and the call fails.
@c(HIThemeGetTrackLiveValue)
public func themeTrackLiveValue(_ info: UnsafePointer<HIThemeTrackDrawInfo>?, _ position: ThemeFloat, _ value: UnsafeMutablePointer<Int32>?) -> Int32 {
    guard let info, let value else { return paramErr }
    let track = ThemeTrack(info.pointee)
    guard track.isKnown, let live = track.liveValue(at: Double(position)) else {
        value.pointee = info.pointee.value
        return paramErr
    }
    value.pointee = live
    return noErr
}

// MARK: - Windows

/// Finds which region of a window's frame a point is in.
@c(HIThemeGetWindowRegionHit)
public func themeWindowRegionHit(_ content: UnsafePointer<HIRect>?, _ info: UnsafePointer<HIThemeWindowDrawInfo>?, _ point: UnsafePointer<HIPoint>?,
                                 _ region: UnsafeMutablePointer<UInt16>?) -> UInt8 {
    guard let content, let info, let point, !ThemeWindows.refuses(attributes: UInt32(info.pointee.attributes)) else { return 0 }
    let hit = ThemeWindows.hit(x: Double(point.pointee.x), y: Double(point.pointee.y), type: UInt16(info.pointee.windowType),
                               content: ThemeRect(content.pointee), attributes: UInt32(info.pointee.attributes))
    region?.pointee = hit ?? 0
    return hit == nil ? 0 : 1
}
#endif

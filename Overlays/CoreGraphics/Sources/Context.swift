import Foundation

extension CGContext {
    /// Set line dash, as the framework's Swift API spells it.
    public func setLineDash(phase: CGFloat, lengths: [CGFloat]) {
        __setLineDash(phase: phase, lengths: lengths, count: lengths.count)
    }

    /// Move, as the framework's Swift API spells it.
    public func move(to point: CGPoint) {
        __moveTo(x: point.x, y: point.y)
    }

    /// Add line, as the framework's Swift API spells it.
    public func addLine(to point: CGPoint) {
        __addLineTo(x: point.x, y: point.y)
    }

    /// Add curve, as the framework's Swift API spells it.
    public func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint) {
        __addCurveTo(cp1x: control1.x, cp1y: control1.y, cp2x: control2.x, cp2y: control2.y, endingAtX: end.x, y: end.y)
    }

    /// Add quad curve, as the framework's Swift API spells it.
    public func addQuadCurve(to end: CGPoint, control: CGPoint) {
        __addQuadCurveTo(cpx: control.x, cpy: control.y, endingAtX: end.x, y: end.y)
    }

    /// Add rects, as the framework's Swift API spells it.
    public func addRects(_ rects: [CGRect]) {
        __addRects(rects, count: rects.count)
    }

    /// Add lines, as the framework's Swift API spells it.
    public func addLines(between points: [CGPoint]) {
        __addLines(between: points, count: points.count)
    }

    /// Add arc, as the framework's Swift API spells it.
    public func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool) {
        __addArc(centerX: center.x, y: center.y, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: clockwise ? 1 : 0)
    }

    /// Add arc, as the framework's Swift API spells it.
    public func addArc(tangent1End: CGPoint, tangent2End: CGPoint, radius: CGFloat) {
        __addArc(x1: tangent1End.x, y1: tangent1End.y, x2: tangent2End.x, y2: tangent2End.y, radius: radius)
    }

    /// Fill path, as the framework's Swift API spells it.
    public func fillPath(using rule: CGPathFillRule = .winding) {
        switch rule {
        case .winding: __fillPath()
        case .evenOdd: __eoFillPath()
        }
    }

    /// Clip, as the framework's Swift API spells it.
    public func clip(using rule: CGPathFillRule = .winding) {
        switch rule {
        case .winding: __clip()
        case .evenOdd: __eoClip()
        }
    }

    /// Fill, as the framework's Swift API spells it.
    public func fill(_ rects: [CGRect]) {
        __fill(rects, count: rects.count)
    }

    /// Stroke line segments, as the framework's Swift API spells it.
    public func strokeLineSegments(between points: [CGPoint]) {
        __strokeLineSegments(between: points, count: points.count)
    }

    /// Clip, as the framework's Swift API spells it.
    public func clip(to rects: [CGRect]) {
        __clip(to: rects, count: rects.count)
    }

    /// Draw, as the framework's Swift API spells it.
    public func draw(_ image: CGImage, in rect: CGRect, byTiling: Bool = false) {
        if byTiling {
            __draw(in: rect, byTiling: image)
        } else {
            __draw(in: rect, image: image)
        }
    }

    /// Draw, as the framework's Swift API spells it.
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public func draw(_ image: CGImage, in rect: CGRect, by toneMapping: CGToneMapping = .default, options: CFDictionary?) -> Bool {
        __draw(in: rect, image: image, applying: toneMapping, options: options)
    }

    /// The text position.
    public var textPosition: CGPoint {
        get { __textPosition }
        set { __setTextPosition(x: newValue.x, y: newValue.y) }
    }

    /// Show glyphs, as the framework's Swift API spells it.
    public func showGlyphs(_ glyphs: [CGGlyph], at positions: [CGPoint]) {
        precondition(glyphs.count == positions.count, "There must be a position for each glyph")
        __showGlyphs(glyphs, atPositions: positions, count: glyphs.count)
    }

    /// Draw, as the framework's Swift API spells it.
    public func draw(_ layer: CGLayer, in rect: CGRect) {
        __draw(in: rect, layer: layer)
    }

    /// Draw, as the framework's Swift API spells it.
    public func draw(_ layer: CGLayer, at point: CGPoint) {
        __draw(at: point, layer: layer)
    }
}

// The C forms of before.

/// Old spelling of `CGContextSetLineDash` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use setLineDash(self:phase:lengths:)")
public func CGContextSetLineDash(_ c: CGContext?, _ phase: CGFloat, _ lengths: UnsafePointer<CGFloat>, _ count: Int) {
    c?.__setLineDash(phase: phase, lengths: lengths, count: count)
}

/// Old spelling of `CGContextMoveToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use move(to:) instead")
public func CGContextMoveToPoint(_ c: CGContext?, _ x: CGFloat, _ y: CGFloat) {
    c?.__moveTo(x: x, y: y)
}

/// Old spelling of `CGContextAddLineToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addLine(to:) instead")
public func CGContextAddLineToPoint(_ c: CGContext?, _ x: CGFloat, _ y: CGFloat) {
    c?.__addLineTo(x: x, y: y)
}

/// Old spelling of `CGContextAddCurveToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addCurve(to:control1:control2:) instead")
public func CGContextAddCurveToPoint(_ c: CGContext?, _ cp1x: CGFloat, _ cp1y: CGFloat, _ cp2x: CGFloat, _ cp2y: CGFloat,
                                     _ x: CGFloat, _ y: CGFloat) {
    c?.__addCurveTo(cp1x: cp1x, cp1y: cp1y, cp2x: cp2x, cp2y: cp2y, endingAtX: x, y: y)
}

/// Old spelling of `CGContextAddQuadCurveToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addQuadCurve(to:control:)")
public func CGContextAddQuadCurveToPoint(_ c: CGContext?, _ cpx: CGFloat, _ cpy: CGFloat, _ x: CGFloat, _ y: CGFloat) {
    c?.__addQuadCurveTo(cpx: cpx, cpy: cpy, endingAtX: x, y: y)
}

/// Old spelling of `CGContextAddRects` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addRects(_:)")
public func CGContextAddRects(_ c: CGContext?, _ rects: UnsafePointer<CGRect>, _ count: Int) {
    c?.__addRects(rects, count: count)
}

/// Old spelling of `CGContextAddLines` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addLines(between:)")
public func CGContextAddLines(_ c: CGContext?, _ points: UnsafePointer<CGPoint>, _ count: Int) {
    c?.__addLines(between: points, count: count)
}

/// Old spelling of `CGContextAddArc` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addArc(center:radius:startAngle:endAngle:clockwise:)")
public func CGContextAddArc(_ c: CGContext?, _ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ startAngle: CGFloat,
                            _ endAngle: CGFloat, _ clockwise: Int32) {
    c?.__addArc(centerX: x, y: y, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: clockwise)
}

/// Old spelling of `CGContextAddArcToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addArc(self:x1:y1:x2:y2:radius:)")
public func CGContextAddArcToPoint(_ c: CGContext?, _ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat, _ radius: CGFloat) {
    c?.__addArc(x1: x1, y1: y1, x2: x2, y2: y2, radius: radius)
}

/// Old spelling of `CGContextFillRects` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use fill(self:_:count:)")
public func CGContextFillRects(_ c: CGContext?, _ rects: UnsafePointer<CGRect>, _ count: Int) {
    c?.__fill(rects, count: count)
}

/// Old spelling of `CGContextStrokeLineSegments` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use strokeLineSegments(self:between:count:)")
public func CGContextStrokeLineSegments(_ c: CGContext?, _ points: UnsafePointer<CGPoint>, _ count: Int) {
    c?.__strokeLineSegments(between: points, count: count)
}

/// Old spelling of `CGContextClipToRects` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use clip(to:)")
public func CGContextClipToRects(_ c: CGContext?, _ rects: UnsafePointer<CGRect>, _ count: Int) {
    c?.__clip(to: rects, count: count)
}

/// Old spelling of `CGContextDrawImage` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use draw(_:in:)")
public func CGContextDrawImage(_ c: CGContext?, _ rect: CGRect, _ image: CGImage?) {
    guard let image else { return }
    c?.__draw(in: rect, image: image)
}

/// Old spelling of `CGContextDrawTiledImage` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use draw(_:in:byTiling:)")
public func CGContextDrawTiledImage(_ c: CGContext?, _ rect: CGRect, _ image: CGImage?) {
    guard let image else { return }
    c?.__draw(in: rect, byTiling: image)
}

/// Old spelling of `CGContextDrawImageApplyingToneMapping` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use draw(_:in:by:options:)")
public func CGContextDrawImageApplyingToneMapping(_ c: CGContext?, _ rect: CGRect, _ image: CGImage?, applying: CGToneMapping,
                                                  options: CFDictionary?) -> Bool {
    guard let c, let image else { return false }
    if #available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *) {
        return c.__draw(in: rect, image: image, applying: applying, options: options)
    }
    c.__draw(in: rect, image: image)
    return true
}

/// Old spelling of `CGContextGetTextPosition` kept so existing code still resolves; it cannot be used, write `getter:CGContext.textPosition(self:)` instead.
@available(*, unavailable, renamed: "getter:CGContext.textPosition(self:)")
public func CGContextGetTextPosition(_ c: CGContext?) -> CGPoint {
    c?.__textPosition ?? .zero
}

/// Old spelling of `CGContextSetTextPosition` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use var textPosition")
public func CGContextSetTextPosition(_ c: CGContext?, _ x: CGFloat, _ y: CGFloat) {
    c?.__setTextPosition(x: x, y: y)
}

/// Old spelling of `CGContextShowGlyphsAtPositions` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use showGlyphs(_:at:)")
public func CGContextShowGlyphsAtPositions(_ c: CGContext?, _ glyphs: UnsafePointer<CGGlyph>, _ Lpositions: UnsafePointer<CGPoint>, _ count: Int) {
    c?.__showGlyphs(glyphs, atPositions: Lpositions, count: count)
}

/// Old spelling of `CGContextFillPath` kept so existing code still resolves; it cannot be used, write `CGContext.fillPath(self:)` instead.
@available(*, unavailable, renamed: "CGContext.fillPath(self:)")
public func CGContextFillPath(_ c: CGContext?) {
    c?.__fillPath()
}

/// Old spelling of `CGContextEOFillPath` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use fillPath(using:)")
public func CGContextEOFillPath(_ c: CGContext?) {
    c?.__eoFillPath()
}

/// Old spelling of `CGContextClip` kept so existing code still resolves; it cannot be used, write `CGContext.clip(self:)` instead.
@available(*, unavailable, renamed: "CGContext.clip(self:)")
public func CGContextClip(_ c: CGContext?) {
    c?.__clip()
}

/// Old spelling of `CGContextEOClip` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use clip(using:)")
public func CGContextEOClip(_ c: CGContext?) {
    c?.__eoClip()
}

/// Old spelling of `CGContextDrawLayerInRect` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use draw(_:in:)")
public func CGContextDrawLayerInRect(_ context: CGContext?, _ rect: CGRect, _ layer: CGLayer?) {
    guard let layer else { return }
    context?.__draw(in: rect, layer: layer)
}

/// Old spelling of `CGContextDrawLayerAtPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use draw(_:at:)")
public func CGContextDrawLayerAtPoint(_ context: CGContext?, _ point: CGPoint, _ layer: CGLayer?) {
    guard let layer else { return }
    context?.__draw(at: point, layer: layer)
}

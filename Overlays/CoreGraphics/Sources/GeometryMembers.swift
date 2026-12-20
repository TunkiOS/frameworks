// The geometry functions as members. The interface has most of them
// always emitted into clients; programs built against earlier SDKs, where
// they were ordinary members, link them, so they are inlinable here.

extension CGAffineTransform {
    /// Creates an instance from the given translation x, y.
    @_alwaysEmitIntoClient public init(translationX tx: CGFloat, y ty: CGFloat) {
        self = CGAffineTransformMakeTranslation(tx, ty)
    }

    /// Creates an instance from the given scale x, y.
    @_alwaysEmitIntoClient public init(scaleX sx: CGFloat, y sy: CGFloat) {
        self = CGAffineTransformMakeScale(sx, sy)
    }

    /// Creates an instance from the given rotation angle.
    @_alwaysEmitIntoClient public init(rotationAngle angle: CGFloat) {
        self = CGAffineTransformMakeRotation(angle)
    }

    /// Creates an instance with default settings.
    @available(macOS 13.0, iOS 16.0, watchOS 9.0, tvOS 16.0, *)
    @_alwaysEmitIntoClient public init(_ components: CGAffineTransformComponents) {
        self = __CGAffineTransformMakeWithComponents(components)
    }

    /// The is identity.
    @inlinable public var isIdentity: Bool {
        CGAffineTransformIsIdentity(self)
    }

    /// Translated by, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func translatedBy(x tx: CGFloat, y ty: CGFloat) -> CGAffineTransform {
        CGAffineTransformTranslate(self, tx, ty)
    }

    /// Scaled by, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func scaledBy(x sx: CGFloat, y sy: CGFloat) -> CGAffineTransform {
        CGAffineTransformScale(self, sx, sy)
    }

    /// Rotated, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func rotated(by angle: CGFloat) -> CGAffineTransform {
        CGAffineTransformRotate(self, angle)
    }

    /// Inverted, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func inverted() -> CGAffineTransform {
        CGAffineTransformInvert(self)
    }

    /// Decomposed, as the framework's Swift API spells it.
    @available(macOS 13.0, iOS 16.0, watchOS 9.0, tvOS 16.0, *)
    @_alwaysEmitIntoClient public func decomposed() -> CGAffineTransformComponents {
        __CGAffineTransformDecompose(self)
    }

    /// Concatenating, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func concatenating(_ t2: CGAffineTransform) -> CGAffineTransform {
        CGAffineTransformConcat(self, t2)
    }

    /// Creates an instance with default settings.
    @_alwaysEmitIntoClient public init(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ tx: CGFloat, _ ty: CGFloat) {
        self = CGAffineTransformMake(a, b, c, d, tx, ty)
    }
}

extension CGAffineTransformComponents {
    /// Creates an instance from the given scale, width, height, horizontal shear.
    @available(macOS 13.0, iOS 16.0, watchOS 9.0, tvOS 16.0, *)
    @_alwaysEmitIntoClient public init(scale: CGSize = .init(width: 1, height: 1), horizontalShear: CGFloat = 0,
                                       rotation: CGFloat = 0, translation: CGVector = .zero) {
        self.init()
        self.scale = scale
        self.horizontalShear = horizontalShear
        self.rotation = rotation
        self.translation = translation
    }
}

extension CGPoint {
    /// Applying, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func applying(_ t: CGAffineTransform) -> CGPoint {
        CGPointApplyAffineTransform(self, t)
    }

    /// Equal to, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func equalTo(_ point2: CGPoint) -> Bool {
        CGPointEqualToPoint(self, point2)
    }

    /// The dictionary representation.
    @inlinable public var dictionaryRepresentation: CFDictionary {
        CGPointCreateDictionaryRepresentation(self)
    }
}

extension CGSize {
    /// Applying, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func applying(_ t: CGAffineTransform) -> CGSize {
        CGSizeApplyAffineTransform(self, t)
    }

    /// Equal to, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func equalTo(_ size2: CGSize) -> Bool {
        CGSizeEqualToSize(self, size2)
    }

    /// The dictionary representation.
    @inlinable public var dictionaryRepresentation: CFDictionary {
        CGSizeCreateDictionaryRepresentation(self)
    }
}

extension CGRect {
    /// Applying, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func applying(_ t: CGAffineTransform) -> CGRect {
        CGRectApplyAffineTransform(self, t)
    }

    /// The shared null.
    @inlinable public static var null: CGRect { CGRectNull }
    @inlinable public static var infinite: CGRect { CGRectInfinite }
    @inlinable public var minX: CGFloat { CGRectGetMinX(self) }
    @inlinable public var midX: CGFloat { CGRectGetMidX(self) }
    @inlinable public var maxX: CGFloat { CGRectGetMaxX(self) }
    @inlinable public var minY: CGFloat { CGRectGetMinY(self) }
    @inlinable public var midY: CGFloat { CGRectGetMidY(self) }
    @inlinable public var maxY: CGFloat { CGRectGetMaxY(self) }
    @inlinable public var width: CGFloat { CGRectGetWidth(self) }
    @inlinable public var height: CGFloat { CGRectGetHeight(self) }

    /// Equal to, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func equalTo(_ rect2: CGRect) -> Bool {
        CGRectEqualToRect(self, rect2)
    }

    /// The standardized.
    @inlinable public var standardized: CGRect { CGRectStandardize(self) }
    @inlinable public var isEmpty: Bool { CGRectIsEmpty(self) }
    @inlinable public var isNull: Bool { CGRectIsNull(self) }
    @inlinable public var isInfinite: Bool { CGRectIsInfinite(self) }

    /// Inset by, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func insetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        CGRectInset(self, dx, dy)
    }

    /// The integral.
    @inlinable public var integral: CGRect { CGRectIntegral(self) }

    /// Union, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func union(_ r2: CGRect) -> CGRect {
        CGRectUnion(self, r2)
    }

    /// Intersection, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func intersection(_ r2: CGRect) -> CGRect {
        CGRectIntersection(self, r2)
    }

    /// Offset by, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func offsetBy(dx: CGFloat, dy: CGFloat) -> CGRect {
        CGRectOffset(self, dx, dy)
    }

    /// Contains, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func contains(_ point: CGPoint) -> Bool {
        CGRectContainsPoint(self, point)
    }

    /// Contains, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func contains(_ rect2: CGRect) -> Bool {
        CGRectContainsRect(self, rect2)
    }

    /// Intersects, as the framework's Swift API spells it.
    @_alwaysEmitIntoClient public func intersects(_ rect2: CGRect) -> Bool {
        CGRectIntersectsRect(self, rect2)
    }

    /// The dictionary representation.
    @inlinable public var dictionaryRepresentation: CFDictionary {
        CGRectCreateDictionaryRepresentation(self)
    }
}

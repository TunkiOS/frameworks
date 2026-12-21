#if os(macOS)
import Foundation
import ObjectiveC

// A corner configuration names, for each corner, a radius that is either a
// number or "follow the container": the corner of the nearest enclosing view
// that has a configuration of its own, less how far in this view's corner sits.
// The view resolves it into four numbers (NSViewCornerRadii) when asked.

/// A new object of the class, made the way Objective-C's new makes one, for the classes whose
/// header offers no initializer.
func makeObject<T: NSObject>(_ type: T.Type) -> T {
    let selector = Selector(("new"))
    typealias New = @convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>
    let method = class_getClassMethod(type, selector)!
    return unsafeBitCast(method_getImplementation(method), to: New.self)(type, selector).takeRetainedValue() as! T
}

@available(macOS 27.0, *) @objc @implementation
extension NSViewCornerRadius {
    /// The fixed radius, or nil for a radius that follows the container.
    @nonobjc final var fixedValue: CGFloat?
    /// The least a radius that follows the container may be.
    @nonobjc final var minimum: CGFloat = 0

    /// A radius that is fixed, or follows the container when the fixed value is nil.
    @nonobjc static func make(fixed: CGFloat?, minimum: CGFloat) -> NSViewCornerRadius {
        let radius = makeObject(NSViewCornerRadius.self)
        radius.fixedValue = fixed
        radius.minimum = minimum
        return radius
    }

    @objc(fixedRadius:) class func fixed(_ radius: CGFloat) -> NSViewCornerRadius {
        NSViewCornerRadius.make(fixed: radius, minimum: 0)
    }

    @objc(containerConcentricRadiusWithMinimum:) class func containerConcentric(_ minimumRadius: CGFloat) -> NSViewCornerRadius {
        NSViewCornerRadius.make(fixed: nil, minimum: minimumRadius)
    }

    @objc(containerConcentricRadius) class var containerConcentric: NSViewCornerRadius {
        NSViewCornerRadius.make(fixed: nil, minimum: 0)
    }

    /// A new radius of the same kind.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        NSViewCornerRadius.make(fixed: fixedValue, minimum: minimum)
    }
}

@available(macOS 27.0, *) @objc @implementation
extension NSViewCornerRadii {
    @nonobjc private final var values: (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)

    /// Radii with the given values.
    @nonobjc static func make(topLeft: CGFloat, topRight: CGFloat, bottomLeft: CGFloat, bottomRight: CGFloat) -> NSViewCornerRadii {
        let radii = makeObject(NSViewCornerRadii.self)
        radii.values = (topLeft, topRight, bottomLeft, bottomRight)
        return radii
    }

    @objc var topLeft: CGFloat { values.0 }
    @objc var topRight: CGFloat { values.1 }
    @objc var bottomLeft: CGFloat { values.2 }
    @objc var bottomRight: CGFloat { values.3 }

    /// A new object with the same radii.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        NSViewCornerRadii.make(topLeft: values.0, topRight: values.1, bottomLeft: values.2, bottomRight: values.3)
    }

    /// The four radii, as numbers.
    @objc public override var description: String {
        "<NSViewCornerRadii: \(Unmanaged.passUnretained(self).toOpaque())> topLeft: \(values.0), topRight: \(values.1), bottomLeft: \(values.2), bottomRight: \(values.3)"
    }
}

@available(macOS 27.0, *) @objc @implementation
extension NSViewCornerConfiguration {
    /// The radius of each corner, in the order top left, top right, bottom left, bottom right; nil for one that takes the uniform radius, or is square.
    @nonobjc final var corners: [NSViewCornerRadius?] = [nil, nil, nil, nil]
    /// The radius the corners left nil share, all resolving to the same number.
    @nonobjc final var uniform: NSViewCornerRadius?
    /// For a capsule, the largest radius, or infinity for none.
    @nonobjc final var capsuleLimit: CGFloat?

    /// A configuration with the corners, uniform radius and capsule limit given.
    @nonobjc static func make(_ corners: [NSViewCornerRadius?], uniform: NSViewCornerRadius? = nil, capsuleLimit: CGFloat? = nil) -> NSViewCornerConfiguration {
        let configuration = makeObject(NSViewCornerConfiguration.self)
        configuration.corners = corners
        configuration.uniform = uniform
        configuration.capsuleLimit = capsuleLimit
        return configuration
    }

    @objc(configurationWithRadius:) class func corners(radius: NSViewCornerRadius) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([radius, radius, radius, radius])
    }

    @objc(configurationWithTopLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:)
    class func corners(topLeftRadius: NSViewCornerRadius?, topRightRadius: NSViewCornerRadius?, bottomLeftRadius: NSViewCornerRadius?, bottomRightRadius: NSViewCornerRadius?) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([topLeftRadius, topRightRadius, bottomLeftRadius, bottomRightRadius])
    }

    @objc(capsuleCornerConfiguration) class var capsule: NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([nil, nil, nil, nil], capsuleLimit: .infinity)
    }

    @objc(capsuleCornerConfigurationWithMaximumRadius:) class func capsule(maximumRadius: CGFloat) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([nil, nil, nil, nil], capsuleLimit: maximumRadius)
    }

    @objc(configurationWithUniformRadius:) class func uniformCorners(radius: NSViewCornerRadius) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([nil, nil, nil, nil], uniform: radius)
    }

    @objc(configurationWithUniformRadius:topLeftRadius:topRightRadius:bottomLeftRadius:bottomRightRadius:)
    class func uniformCorners(radius: NSViewCornerRadius, topLeftRadius: NSViewCornerRadius?, topRightRadius: NSViewCornerRadius?, bottomLeftRadius: NSViewCornerRadius?, bottomRightRadius: NSViewCornerRadius?) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([topLeftRadius, topRightRadius, bottomLeftRadius, bottomRightRadius], uniform: radius)
    }

    @objc(configurationWithUniformTopRadius:bottomRadius:)
    class func uniformEdges(topRadius: NSViewCornerRadius, bottomRadius: NSViewCornerRadius) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([topRadius, topRadius, bottomRadius, bottomRadius])
    }

    @objc(configurationWithUniformLeftRadius:rightRadius:)
    class func uniformEdges(leftRadius: NSViewCornerRadius, rightRadius: NSViewCornerRadius) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([leftRadius, rightRadius, leftRadius, rightRadius])
    }

    @objc(configurationWithUniformTopRadius:bottomLeftRadius:bottomRightRadius:)
    class func uniformTopRadius(_ topRadius: NSViewCornerRadius, bottomLeftRadius: NSViewCornerRadius?, bottomRightRadius: NSViewCornerRadius?) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([topRadius, topRadius, bottomLeftRadius ?? topRadius, bottomRightRadius ?? topRadius])
    }

    @objc(configurationWithUniformBottomRadius:topLeftRadius:topRightRadius:)
    class func uniformBottomRadius(_ bottomRadius: NSViewCornerRadius, topLeftRadius: NSViewCornerRadius?, topRightRadius: NSViewCornerRadius?) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([topLeftRadius ?? bottomRadius, topRightRadius ?? bottomRadius, bottomRadius, bottomRadius])
    }

    @objc(configurationWithUniformLeftRadius:topRightRadius:bottomRightRadius:)
    class func uniformLeftRadius(_ leftRadius: NSViewCornerRadius, topRightRadius: NSViewCornerRadius?, bottomRightRadius: NSViewCornerRadius?) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([leftRadius, topRightRadius ?? leftRadius, leftRadius, bottomRightRadius ?? leftRadius])
    }

    @objc(configurationWithUniformRightRadius:topLeftRadius:bottomLeftRadius:)
    class func uniformRightRadius(_ rightRadius: NSViewCornerRadius, topLeftRadius: NSViewCornerRadius?, bottomLeftRadius: NSViewCornerRadius?) -> NSViewCornerConfiguration {
        NSViewCornerConfiguration.make([topLeftRadius ?? rightRadius, rightRadius, bottomLeftRadius ?? rightRadius, rightRadius])
    }
}

/// The corners in the order the radii list them, each as a pair of edges of the container.
private enum Corner: CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight
}

@available(macOS 27.0, *)
extension NSView {
    /// Works out the radii the view's configuration gives its corners.
    /// QUIRK: a radius that follows the container is the radius of the container's matching corner
    /// less the smaller of the view corner's two distances from it, or zero when the larger of them
    /// is beyond that radius; then at least its minimum, and at most half the view's shorter side.
    /// The container is the nearest view above with a configuration, through views without one.
    /// The uniform radius of a configuration is the largest such value among the corners that use
    /// it. A fixed radius is used as it is. Observed with views placed against a container's corners
    /// on macOS 27.0.1; pinned by ViewAdditionTests.
    @nonobjc final func resolveCornerRadii(_ configuration: NSViewCornerConfiguration) -> NSViewCornerRadii {
        let size = bounds.size
        if let limit = configuration.capsuleLimit {
            let radius = min(min(size.width, size.height) / 2, limit)
            return NSViewCornerRadii.make(topLeft: radius, topRight: radius, bottomLeft: radius, bottomRight: radius)
        }
        let container = sequence(first: superview, next: { $0?.superview }).lazy.compactMap { $0 }.first { $0.cornerConfiguration != nil }
        func resolve(_ radius: NSViewCornerRadius, _ corner: Corner) -> CGFloat {
            if let fixed = radius.fixedValue { return fixed }
            var value: CGFloat = 0
            if let container, let outer = container.effectiveCornerRadii {
                value = concentricRadius(corner, in: container, outer: outer)
            }
            return min(max(value, radius.minimum), min(size.width, size.height) / 2)
        }
        var radii = [CGFloat](repeating: 0, count: 4)
        var sharing: [Int] = []
        for (index, corner) in Corner.allCases.enumerated() {
            if let radius = configuration.corners[index] {
                radii[index] = resolve(radius, corner)
            } else if let uniform = configuration.uniform {
                radii[index] = resolve(uniform, corner)
                sharing.append(index)
            }
        }
        if let largest = sharing.map({ radii[$0] }).max() {
            for index in sharing { radii[index] = largest }
        }
        return NSViewCornerRadii.make(topLeft: radii[0], topRight: radii[1], bottomLeft: radii[2], bottomRight: radii[3])
    }

    /// The container corner's radius less how far the view's matching corner is inside it.
    @nonobjc private final func concentricRadius(_ corner: Corner, in container: NSView, outer: NSViewCornerRadii) -> CGFloat {
        let mine = convert(bounds, to: container)
        let theirs = container.bounds
        let flipped = container.isFlipped
        let left = corner == .topLeft || corner == .bottomLeft
        let top = corner == .topLeft || corner == .topRight
        let dx = left ? mine.minX - theirs.minX : theirs.maxX - mine.maxX
        let atMinY = top == flipped
        let dy = atMinY ? mine.minY - theirs.minY : theirs.maxY - mine.maxY
        let outerRadius: CGFloat
        switch corner {
        case .topLeft: outerRadius = outer.topLeft
        case .topRight: outerRadius = outer.topRight
        case .bottomLeft: outerRadius = outer.bottomLeft
        case .bottomRight: outerRadius = outer.bottomRight
        }
        let near = max(dx, 0), far = max(dy, 0)
        guard max(near, far) <= outerRadius else { return 0 }
        return outerRadius - min(near, far)
    }
}
#endif

/// Applies the springs-and-struts resizing rule along one axis.
public func autoresizedAxis<Scalar: BinaryFloatingPoint>(origin: Scalar, extent: Scalar,
    oldSize: Scalar, newSize: Scalar, mask: UInt32) -> (origin: Scalar, extent: Scalar) {
    let delta = newSize - oldSize
    let flexible = mask & 7
    guard flexible != 0 else { return (origin, extent) }
    let minimumFlexible = flexible & 1 != 0
    let extentFlexible = flexible & 2 != 0
    let maximumFlexible = flexible & 4 != 0
    let extentDelta: Scalar
    let originDelta: Scalar
    if extentFlexible {
        extentDelta = minimumFlexible || maximumFlexible ? delta / 3 : delta
        originDelta = minimumFlexible ? (maximumFlexible ? delta / 3 : 2 * delta / 3) : 0
    } else {
        extentDelta = 0
        originDelta = minimumFlexible ? (maximumFlexible ? delta / 2 : delta) : 0
    }
    let first = origin + originDelta
    let second = first + extent + extentDelta
    let low = min(first, second).rounded(.down)
    let high = max(first, second).rounded(.up)
    return (low, high - low)
}

/// The expansion of the corner curve's bounding box relative to its radius.
public func cornerCurveExpansionFactor(_ curve: String) -> Double {
    curve == "continuous" ? 1.528665 : 1
}

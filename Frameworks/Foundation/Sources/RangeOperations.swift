import FoundationPrivate

/// Returns the smallest interval that contains both ranges.
@c(NSUnionRange)
public func unionRange(_ left: NSRange, _ right: NSRange) -> NSRange {
    let result = RangeValue(location: left.location, length: left.length)
        .union(RangeValue(location: right.location, length: right.length))
    return NSRange(location: result.location, length: result.length)
}

/// Returns the overlap of two ranges.
@c(NSIntersectionRange)
public func intersectionRange(_ left: NSRange, _ right: NSRange) -> NSRange {
    let result = RangeValue(location: left.location, length: left.length)
        .intersection(RangeValue(location: right.location, length: right.length))
    return NSRange(location: result.location, length: result.length)
}

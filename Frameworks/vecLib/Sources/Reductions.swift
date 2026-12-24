import vecLibPrivate

// vDSP's sums, means and extremes of a vector. Sums are kept in double precision.

/// The sum of a vector.
@c
public func vDSP_sve(_ a: UnsafePointer<Float>, _ i: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, i, count: n, from: 0) { $0 + $1 })
}

/// The sum of a vector.
@c
public func vDSP_sveD(_ a: UnsafePointer<Double>, _ i: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, i, count: n, from: 0) { $0 + $1 })
}

/// The sum of a vector's squares.
@c
public func vDSP_svesq(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: 0) { $0 + $1 * $1 })
}

/// The sum of a vector's squares.
@c
public func vDSP_svesqD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, count: n, from: 0) { $0 + $1 * $1 })
}

/// The sum of a vector's magnitudes.
@c
public func vDSP_svemg(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: 0) { $0 + abs($1) })
}

/// The sum of a vector's magnitudes.
@c
public func vDSP_svemgD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, count: n, from: 0) { $0 + abs($1) })
}

/// The sum of each element times its own magnitude.
@c
public func vDSP_svs(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: 0) { $0 + Element.signedSquare($1) })
}

/// The sum of each element times its own magnitude.
@c
public func vDSP_svsD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, count: n, from: 0) { $0 + Element.signedSquare($1) })
}

/// The sum of a vector and the sum of its squares.
@c
public func vDSP_sve_svesq(_ a: UnsafePointer<Float>, _ ia: Int, _ sum: UnsafeMutablePointer<Float>,
                           _ sumOfSquares: UnsafeMutablePointer<Float>, _ n: UInt) {
    let (total, squares) = Vector.sums(a, ia, count: n)
    sum.pointee = Float(total)
    sumOfSquares.pointee = Float(squares)
}

/// The sum of a vector and the sum of its squares.
@c
public func vDSP_sve_svesqD(_ a: UnsafePointer<Double>, _ ia: Int, _ sum: UnsafeMutablePointer<Double>,
                            _ sumOfSquares: UnsafeMutablePointer<Double>, _ n: UInt) {
    let (total, squares) = Vector.sums(a, ia, count: n)
    sum.pointee = Double(total)
    sumOfSquares.pointee = Double(squares)
}

/// The mean of a vector.
@c
public func vDSP_meanv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = n != 0 ? Float(Strided.reduce(a, ia, count: n, from: 0) { $0 + $1 } / Double(n)) : .nan
}

/// The mean of a vector.
@c
public func vDSP_meanvD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = n != 0 ? Double(Strided.reduce(a, ia, count: n, from: 0) { $0 + $1 } / Double(n)) : .nan
}

/// The mean of a vector's squares.
@c
public func vDSP_measqv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = n != 0 ? Float(Strided.reduce(a, ia, count: n, from: 0) { $0 + $1 * $1 } / Double(n)) : .nan
}

/// The mean of a vector's squares.
@c
public func vDSP_measqvD(_ a: UnsafePointer<Double>, _ i: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = n != 0 ? Double(Strided.reduce(a, i, count: n, from: 0) { $0 + $1 * $1 } / Double(n)) : .nan
}

/// The mean of a vector's magnitudes.
@c
public func vDSP_meamgv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = n != 0 ? Float(Strided.reduce(a, ia, count: n, from: 0) { $0 + abs($1) } / Double(n)) : .nan
}

/// The mean of a vector's magnitudes.
@c
public func vDSP_meamgvD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = n != 0 ? Double(Strided.reduce(a, ia, count: n, from: 0) { $0 + abs($1) } / Double(n)) : .nan
}

/// The root of the mean of a vector's squares.
@c
public func vDSP_rmsqv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = n != 0 ? Float((Strided.reduce(a, ia, count: n, from: 0) { $0 + $1 * $1 } / Double(n)).squareRoot()) : .nan
}

/// The root of the mean of a vector's squares.
@c
public func vDSP_rmsqvD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = n != 0 ? Double((Strided.reduce(a, ia, count: n, from: 0) { $0 + $1 * $1 } / Double(n)).squareRoot()) : .nan
}

/// The mean of each element times its own magnitude.
@c
public func vDSP_mvessq(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: 0) { $0 + Element.signedSquare($1) } / Double(n))
}

/// The mean of each element times its own magnitude.
@c
public func vDSP_mvessqD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, count: n, from: 0) { $0 + Element.signedSquare($1) } / Double(n))
}

/// The greatest element.
@c
public func vDSP_maxv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: -.infinity) { $1 > $0 ? $1 : $0 })
}

/// The greatest element.
@c
public func vDSP_maxvD(_ a: UnsafePointer<Double>, _ i: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, i, count: n, from: -.infinity) { $1 > $0 ? $1 : $0 })
}

/// The least element.
@c
public func vDSP_minv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: .infinity) { $1 < $0 ? $1 : $0 })
}

/// The least element.
@c
public func vDSP_minvD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, count: n, from: .infinity) { $1 < $0 ? $1 : $0 })
}

/// The greatest magnitude.
@c
public func vDSP_maxmgv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: 0) { abs($1) > $0 ? abs($1) : $0 })
}

/// The greatest magnitude.
@c
public func vDSP_maxmgvD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, count: n, from: 0) { abs($1) > $0 ? abs($1) : $0 })
}

/// The least magnitude.
@c
public func vDSP_minmgv(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, count: n, from: .infinity) { abs($1) < $0 ? abs($1) : $0 })
}

/// The least magnitude.
@c
public func vDSP_minmgvD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, count: n, from: .infinity) { abs($1) < $0 ? abs($1) : $0 })
}

// With where it was found, counted in elements of the array.

/// The greatest element and where it is.
@c
public func vDSP_maxvi(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>,
                       _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: -.infinity, of: { $0 }) { $0 > $1 }
}

/// The greatest element and where it is.
@c
public func vDSP_maxviD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>,
                        _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: -.infinity, of: { $0 }) { $0 > $1 }
}

/// The least element and where it is.
@c
public func vDSP_minvi(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>,
                       _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: .infinity, of: { $0 }) { $0 < $1 }
}

/// The least element and where it is.
@c
public func vDSP_minviD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>,
                        _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: .infinity, of: { $0 }) { $0 < $1 }
}

/// The greatest magnitude and where it is.
@c
public func vDSP_maxmgvi(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>,
                         _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: 0, of: { abs($0) }) { $0 > $1 }
}

/// The greatest magnitude and where it is.
@c
public func vDSP_maxmgviD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>,
                          _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: 0, of: { abs($0) }) { $0 > $1 }
}

/// The least magnitude and where it is.
@c
public func vDSP_minmgvi(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>,
                         _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: .infinity, of: { $0 < 0 ? -$0 : $0 }) { $0 < $1 }
}

/// The least magnitude and where it is.
@c
public func vDSP_minmgviD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>,
                          _ i: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, i.pointee) = Strided.best(a, ia, count: n, from: .infinity, of: { $0 < 0 ? -$0 : $0 }) { $0 < $1 }
}

/// The sum of the products of two vectors' elements.
@c
public func vDSP_dotpr(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                       _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, b, ib, count: n) { $0 + $1 * $2 })
}

/// The sum of the products of two vectors' elements.
@c
public func vDSP_dotprD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                        _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, b, ib, count: n) { $0 + $1 * $2 })
}

/// The square of the distance between two vectors.
@c
public func vDSP_distancesq(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UnsafePointer<Float>, _ ib: Int,
                            _ c: UnsafeMutablePointer<Float>, _ n: UInt) {
    c.pointee = Float(Strided.reduce(a, ia, b, ib, count: n) { $0 + ($1 - $2) * ($1 - $2) })
}

/// The square of the distance between two vectors.
@c
public func vDSP_distancesqD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UnsafePointer<Double>, _ ib: Int,
                             _ c: UnsafeMutablePointer<Double>, _ n: UInt) {
    c.pointee = Double(Strided.reduce(a, ia, b, ib, count: n) { $0 + ($1 - $2) * ($1 - $2) })
}

/// The mean and deviation of a vector, and its elements as deviations from the mean.
@c
public func vDSP_normalize(_ a: UnsafePointer<Float>, _ ia: Int, _ c: UnsafeMutablePointer<Float>?, _ ic: Int,
                           _ mean: UnsafeMutablePointer<Float>, _ standardDeviation: UnsafeMutablePointer<Float>,
                           _ n: UInt) {
    let (centre, deviation) = Vector.normalize(a, ia, into: c, ic, count: n)
    mean.pointee = Float(centre)
    standardDeviation.pointee = Float(deviation)
}

/// The mean and deviation of a vector, and its elements as deviations from the mean.
@c
public func vDSP_normalizeD(_ a: UnsafePointer<Double>, _ ia: Int, _ c: UnsafeMutablePointer<Double>?, _ ic: Int,
                            _ mean: UnsafeMutablePointer<Double>, _ standardDeviation: UnsafeMutablePointer<Double>,
                            _ n: UInt) {
    let (centre, deviation) = Vector.normalize(a, ia, into: c, ic, count: n)
    mean.pointee = Double(centre)
    standardDeviation.pointee = Double(deviation)
}

/// How many times a vector changes sign, up to a limit, and where the last one was.
@c
public func vDSP_nzcros(_ a: UnsafePointer<Float>, _ ia: Int, _ b: UInt, _ c: UnsafeMutablePointer<UInt>,
                        _ d: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, d.pointee) = Vector.zeroCrossings(a, ia, limit: b, count: n)
}

/// How many times a vector changes sign, up to a limit, and where the last one was.
@c
public func vDSP_nzcrosD(_ a: UnsafePointer<Double>, _ ia: Int, _ b: UInt, _ c: UnsafeMutablePointer<UInt>,
                         _ d: UnsafeMutablePointer<UInt>, _ n: UInt) {
    (c.pointee, d.pointee) = Vector.zeroCrossings(a, ia, limit: b, count: n)
}

/// Operations on a vector as a sequence: ramps, sorting, sums that run or slide, integration, tables, and counts.
public enum Vector {
    /// Turns a vector about in place.
    @inlinable public static func reverse<T>(_ c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt) {
        let n = Int(count)
        for i in 0..<n / 2 {
            let other = (n - 1 - i) * ic, t = c[i * ic]
            c[i * ic] = c[other]
            c[other] = t
        }
    }

    /// Exchanges two vectors.
    @inlinable public static func swap<T>(_ a: UnsafeMutablePointer<T>, _ ia: Int, _ b: UnsafeMutablePointer<T>, _ ib: Int, count: UInt) {
        for n in 0..<Int(count) {
            let t = a[n * ia]
            a[n * ia] = b[n * ib]
            b[n * ib] = t
        }
    }

    /// Sorts in place, descending when `order` is negative.
    @inlinable public static func sort<T: Real>(_ c: UnsafeMutablePointer<T>, count: UInt, order: Int32) {
        var values = UnsafeMutableBufferPointer(start: c, count: Int(count))
        if order < 0 { values.sort(by: >) } else { values.sort(by: <) }
    }

    /// Orders the indices in `indices` by the elements they name; equal elements keep their order.
    @inlinable public static func sortIndices<T: Real>(_ c: UnsafePointer<T>, _ indices: UnsafeMutablePointer<UInt>, count: UInt,
                                                       order: Int32) {
        for n in 1..<max(Int(count), 1) {
            let moving = indices[n]
            var at = n
            while at > 0 && (order >= 0 ? c[Int(indices[at - 1])] > c[Int(moving)] : c[Int(indices[at - 1])] < c[Int(moving)]) {
                indices[at] = indices[at - 1]
                at -= 1
            }
            indices[at] = moving
        }
    }

    /// Copies a block of `rows` rows of `columns` elements between two matrices whose rows are `ta` and `tc` long.
    @inlinable public static func moveBlock<T>(_ a: UnsafePointer<T>, into c: UnsafeMutablePointer<T>, columns: UInt, rows: UInt,
                                               ta: UInt, tc: UInt) {
        for row in 0..<Int(rows) { (c + row * Int(tc)).update(from: a + row * Int(ta), count: Int(columns)) }
    }

    /// The elements of `a` whose `b` is not zero, one after another.
    @inlinable public static func compress<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, gate b: UnsafePointer<T>, _ ib: Int,
                                                    into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt) {
        var out = 0
        for n in 0..<Int(count) where b[n * ib] != 0 {
            c[out * ic] = a[n * ia]
            out += 1
        }
    }

    /// The elements of `a` at the indices in `b`, which count from 1.
    @inlinable public static func gather<T>(_ a: UnsafePointer<T>, indices b: UnsafePointer<UInt>, _ ib: Int,
                                            into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt) {
        for n in 0..<Int(count) { c[n * ic] = a[Int(b[n * ib]) - 1] }
    }

    /// The elements of `a` at the indices in `b`, each cut to a whole number.
    @inlinable public static func index<T: Real>(_ a: UnsafePointer<T>, indices b: UnsafePointer<T>, _ ib: Int,
                                                 into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt) {
        for n in 0..<Int(count) { c[n * ic] = a[Int(b[n * ib])] }
    }

    /// `a` read at the positions in `b`, between its elements.
    @inlinable public static func interpolate<T: Real>(_ a: UnsafePointer<T>, positions b: UnsafePointer<T>, _ ib: Int,
                                                       into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt) {
        for n in 0..<Int(count) {
            let position = b[n * ib], i = Int(position), f = position - T(i)
            c[n * ic] = a[i] + f * (a[i + 1] - a[i])
        }
    }

    /// A table of `entries` values read between its entries at `scale * a + offset`, kept within the table.
    @inlinable public static func lookup<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, scale: T, offset: T, table: UnsafePointer<T>,
                                                  entries: UInt, into d: UnsafeMutablePointer<T>, _ id: Int, count: UInt) {
        let last = Int(entries) - 1
        for n in 0..<Int(count) {
            let p = scale * a[n * ia] + offset
            if p <= 0 {
                d[n * id] = table[0]
            } else if p >= T(last) {
                d[n * id] = table[last]
            } else {
                let q = Int(p), r = p - T(q)
                d[n * id] = table[q] + r * (table[q + 1] - table[q])
            }
        }
    }

    /// A polynomial of each element of `b`, its coefficients in `a` from the highest degree down.
    @inlinable public static func polynomial<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, of b: UnsafePointer<T>, _ ib: Int,
                                                      into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt, degree: UInt) {
        for n in 0..<Int(count) {
            let x = b[n * ib]
            var sum = a[0]
            for p in 1..<Int(degree) + 1 { sum = sum * x + a[p * ia] }
            c[n * ic] = sum
        }
    }

    /// From `a` into `b`, the weight of `b` rising evenly from 0 to 1. One element alone gets 0 / 0.
    @inlinable public static func merge<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, _ b: UnsafePointer<T>, _ ib: Int,
                                                 into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt) {
        let last = T(count) - 1
        for n in 0..<Int(count) {
            let t = T(n) / last, x = a[n * ia]
            c[n * ic] = x + (b[n * ib] - x) * t
        }
    }

    /// The sum of each run of `window` elements.
    @inlinable public static func slidingSum<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, into c: UnsafeMutablePointer<T>, _ ic: Int,
                                                      count: UInt, window: UInt) {
        var sum: T = 0
        let n = Int(count), p = Int(window)
        for i in 0..<p { sum += a[i * ia] }
        for i in 0..<n {
            c[i * ic] = sum
            if i + 1 < n { sum += a[(i + p) * ia] - a[i * ia] }
        }
    }

    /// The greatest of each run of `window` elements.
    @inlinable public static func slidingMaximum<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, into c: UnsafeMutablePointer<T>,
                                                          _ ic: Int, count: UInt, window: UInt) {
        for n in 0..<Int(count) {
            var best = a[n * ia]
            for p in 1..<max(Int(window), 1) where a[(n + p) * ia] > best { best = a[(n + p) * ia] }
            c[n * ic] = best
        }
    }

    /// The sum so far of the elements after the first, each times `scale`.
    @inlinable public static func runningSum<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, scale: T, into c: UnsafeMutablePointer<T>,
                                                      _ ic: Int, count: UInt) {
        var sum: T = 0
        for n in 0..<Int(count) {
            if n != 0 { sum += a[n * ia] * scale }
            c[n * ic] = sum
        }
    }

    /// The integral so far by trapezoids `step` wide.
    @inlinable public static func trapezoids<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, step: T, into c: UnsafeMutablePointer<T>,
                                                      _ ic: Int, count: UInt) {
        var sum: T = 0
        let half = step / 2
        for n in 0..<Int(count) {
            if n != 0 { sum += (a[(n - 1) * ia] + a[n * ia]) * half }
            c[n * ic] = sum
        }
    }

    /// The integral so far by Simpson's rule with samples `step` apart; the second value is a trapezoid.
    @inlinable public static func simpson<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, step: T, into c: UnsafeMutablePointer<T>,
                                                   _ ic: Int, count: UInt) {
        let n = Int(count)
        if n == 0 { return }
        c[0] = 0
        if n == 1 { return }
        c[ic] = (a[0] + a[ia]) * step / 2
        for i in 2..<max(n, 2) {
            c[i * ic] = c[(i - 2) * ic] + (a[(i - 2) * ia] + 4 * a[(i - 1) * ia] + a[i * ia]) * step / 3
        }
    }

    /// Each element times a ramp that goes on from `start` by `step`. Gives where the ramp stopped.
    @inlinable public static func rampMultiply<T: Real>(_ input: UnsafePointer<T>, _ stride: Int, start: T, step: T,
                                                        into output: UnsafeMutablePointer<T>, _ outputStride: Int, count: UInt) -> T {
        var ramp = start
        for n in 0..<Int(count) {
            output[n * outputStride] = ramp * input[n * stride]
            ramp += step
        }
        return ramp
    }

    /// Adds each element times a ramp to the output. Gives where the ramp stopped.
    @inlinable public static func rampMultiplyAdd<T: Real>(_ input: UnsafePointer<T>, _ stride: Int, start: T, step: T,
                                                           into output: UnsafeMutablePointer<T>, _ outputStride: Int,
                                                           count: UInt) -> T {
        for n in 0..<Int(count) { output[n * outputStride] += input[n * stride] * (start + T(n) * step) }
        return start + T(count) * step
    }

    /// A vector clipped to two bounds, with how many elements were below and above.
    @inlinable public static func clipCounting<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, low: T, high: T,
                                                        into d: UnsafeMutablePointer<T>, _ id: Int, count: UInt) -> (UInt, UInt) {
        var below: UInt = 0, above: UInt = 0
        for n in 0..<Int(count) {
            var x = a[n * ia]
            if x < low {
                x = low
                below += 1
            } else if x > high {
                x = high
                above += 1
            }
            d[n * id] = x
        }
        return (below, above)
    }

    /// The sum and the sum of squares.
    @inlinable public static func sums<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, count: UInt) -> (Double, Double) {
        var sum = 0.0, squares = 0.0
        for n in 0..<Int(count) {
            let x = Double(a[n * ia])
            sum += x
            squares += x * x
        }
        return (sum, squares)
    }

    /// The mean and the standard deviation of a population, and into `c`, when there is one, each element's distance
    /// from the mean in deviations. Of nothing the mean is not a number and the deviation 0.
    @inlinable public static func normalize<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, into c: UnsafeMutablePointer<T>?, _ ic: Int,
                                                     count: UInt) -> (Double, Double) {
        let n = Int(count)
        var sum = 0.0, squares = 0.0
        for i in 0..<n { sum += Double(a[i * ia]) }
        let mean = n != 0 ? sum / Double(n) : .nan
        for i in 0..<n {
            let d = Double(a[i * ia]) - mean
            squares += d * d
        }
        let deviation = n != 0 ? (squares / Double(n)).squareRoot() : 0
        if let c {
            for i in 0..<n { c[i * ic] = T((Double(a[i * ia]) - mean) / deviation) }
        }
        return (mean, deviation)
    }

    /// Up to `limit` changes of sign: how many there were, and the index (times the stride) of the last when the
    /// limit was reached, or 0.
    @inlinable public static func zeroCrossings<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, limit: UInt, count: UInt) -> (UInt, UInt) {
        var found: UInt = 0, last: UInt = 0
        var n = 1
        while n < Int(count) && found < limit {
            if a[n * ia].sign != a[(n - 1) * ia].sign {
                found += 1
                last = UInt(n) &* UInt(bitPattern: ia)
            }
            n += 1
        }
        return (found == limit ? last : 0, found)
    }

    /// A matrix of `m` by `p` times one of `p` by `n`.
    @inlinable public static func multiply<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, _ b: UnsafePointer<T>, _ ib: Int,
                                                    into c: UnsafeMutablePointer<T>, _ ic: Int, m: UInt, n: UInt, p: UInt) {
        let (m, n, p) = (Int(m), Int(n), Int(p))
        for row in 0..<m {
            for column in 0..<n {
                var sum = 0.0
                for k in 0..<p { sum += Double(a[(row * p + k) * ia]) * Double(b[(k * n + column) * ib]) }
                c[(row * n + column) * ic] = T(sum)
            }
        }
    }

    /// A matrix turned about its diagonal, into `m` rows of `n`.
    @inlinable public static func transpose<T>(_ a: UnsafePointer<T>, _ ia: Int, into c: UnsafeMutablePointer<T>, _ ic: Int, m: UInt,
                                               n: UInt) {
        let (m, n) = (Int(m), Int(n))
        for row in 0..<m {
            for column in 0..<n { c[(row * n + column) * ic] = a[(column * m + row) * ia] }
        }
    }

    /// Correlation with a filter of `taps` elements, or convolution when the filter's stride is negative.
    @inlinable public static func correlate<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, filter f: UnsafePointer<T>, _ stride: Int,
                                                     into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt, taps: UInt) {
        for n in 0..<Int(count) {
            var sum = 0.0
            for p in 0..<Int(taps) { sum += Double(a[(n + p) * ia]) * Double(f[p * stride]) }
            c[n * ic] = T(sum)
        }
    }

    /// A window of `count` points, `value` giving each from its angle around the circle; only the first half when
    /// asked.
    @inlinable public static func window<T: Real>(_ c: UnsafeMutablePointer<T>, count: UInt, half: Bool, _ value: (Double) -> Double) {
        let points = half ? (Int(count) + 1) / 2 : Int(count)
        for n in 0..<points { c[n] = T(value(2 * Double.pi * Double(n) / Double(count))) }
    }

    /// The sums and the differences of pairs: `b + a` and `b - a`.
    @inlinable public static func sumAndDifference<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, _ b: UnsafePointer<T>, _ ib: Int,
                                                            sum: UnsafeMutablePointer<T>, _ isum: Int,
                                                            difference: UnsafeMutablePointer<T>, _ idifference: Int, count: UInt) {
        for n in 0..<Int(count) {
            let x = a[n * ia], y = b[n * ib]
            sum[n * isum] = y + x
            difference[n * idifference] = y - x
        }
    }

    /// Pairs of x and y to pairs of distance and angle.
    @inlinable public static func polar<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, into c: UnsafeMutablePointer<T>, _ ic: Int,
                                                 count: UInt) {
        for n in 0..<Int(count) {
            let x = a[n * ia], y = a[n * ia + 1]
            c[n * ic] = (x * x + y * y).squareRoot()
            c[n * ic + 1] = T.atan2(y, x)
        }
    }

    /// Pairs of distance and angle to pairs of x and y.
    @inlinable public static func rectangular<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, into c: UnsafeMutablePointer<T>, _ ic: Int,
                                                       count: UInt) {
        for n in 0..<Int(count) {
            let r = a[n * ia], angle = a[n * ia + 1]
            c[n * ic] = r * T.cos(angle)
            c[n * ic + 1] = r * T.sin(angle)
        }
    }

    /// The sine and the cosine of each element.
    @inlinable public static func sineCosine<T: Real>(_ x: UnsafePointer<T>, sine: UnsafeMutablePointer<T>,
                                                      cosine: UnsafeMutablePointer<T>, count: Int) {
        for i in 0..<max(count, 0) {
            let angle = x[i]
            sine[i] = T.sin(angle)
            cosine[i] = T.cos(angle)
        }
    }

    /// The point on the unit circle at each angle, as pairs: the cosine first.
    @inlinable public static func unitCircle<T: Real>(_ x: UnsafePointer<T>, into pairs: UnsafeMutablePointer<T>, count: Int) {
        for i in 0..<max(count, 0) {
            let angle = x[i]
            pairs[2 * i] = T.cos(angle)
            pairs[2 * i + 1] = T.sin(angle)
        }
    }
}

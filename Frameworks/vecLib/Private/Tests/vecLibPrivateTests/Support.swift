import vecLibPrivate

/// Complex numbers in two arrays that last as long as the object.
final class Numbers<T: Real> {
    let split: Split<T>
    let count: Int

    init(real: [T], imaginary: [T]) {
        count = real.count
        split = Split(real: .allocate(capacity: max(count, 1)), imaginary: .allocate(capacity: max(count, 1)))
        for i in 0..<count { split[i] = (real[i], imaginary[i]) }
    }

    convenience init(count: Int) {
        self.init(real: .init(repeating: 0, count: count), imaginary: .init(repeating: 0, count: count))
    }

    deinit {
        split.real.deallocate()
        split.imaginary.deallocate()
    }

    var real: [T] { (0..<count).map { split.real[$0] } }
    var imaginary: [T] { (0..<count).map { split.imaginary[$0] } }
}

/// Whether two lists agree within a tolerance.
func near<T: Real>(_ a: [T], _ b: [T], _ tolerance: T) -> Bool {
    a.count == b.count && zip(a, b).allSatisfy { abs($0 - $1) <= tolerance }
}

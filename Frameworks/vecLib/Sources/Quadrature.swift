import vecLibPrivate

// quadrature_integrate. Its two structures are read field by field: the function is a pointer to a C function and
// its argument, and the options are the integrator, two tolerances and two counts.

/// A function that fills `count` values of the integrand at `count` points.
private typealias Integrand = @convention(c) (UnsafeMutableRawPointer?, Int, UnsafePointer<Double>, UnsafeMutablePointer<Double>) -> Void

@c(quadrature_integrate)
public func quadratureIntegrate(_ function: UnsafeRawPointer, _ a: Double, _ b: Double, _ options: UnsafeRawPointer,
                                _ status: UnsafeMutablePointer<Int32>?, _ absoluteError: UnsafeMutablePointer<Double>?,
                                _ workspaceSize: Int, _ workspace: UnsafeMutableRawPointer?) -> Double {
    let word = MemoryLayout<Int>.stride
    let integrand = function.load(as: Integrand.self)
    let argument = function.load(fromByteOffset: word, as: UnsafeMutableRawPointer?.self)
    let asked = Quadrature.Options(integrator: options.load(as: UInt32.self),
                                   absoluteTolerance: options.load(fromByteOffset: 8, as: Double.self),
                                   relativeTolerance: options.load(fromByteOffset: 16, as: Double.self),
                                   pointsPerInterval: options.load(fromByteOffset: 24, as: Int.self),
                                   maxIntervals: options.load(fromByteOffset: 24 + word, as: Int.self))
    let result = Quadrature.integrate({ integrand(argument, $0, $1, $2) }, from: a, to: b, asked,
                                      workspace: workspace == nil ? nil : workspaceSize)
    status?.pointee = result.status.rawValue
    if let error = result.error { absoluteError?.pointee = error }
    return result.value
}

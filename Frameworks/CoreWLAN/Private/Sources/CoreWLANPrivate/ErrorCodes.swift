/// The framework's error codes by name, so call sites read as the operation they refuse. The numbers are the ones `CWErr` has.
public enum CoreWLANErrorCode {
    /// An argument was not valid.
    public static let invalidParameter = -3900
    /// There was not enough memory.
    public static let noMemory = -3901
    /// The failure has no better description.
    public static let unknown = -3902
    /// The operation is not supported here.
    public static let notSupported = -3903
    /// The operation took too long.
    public static let timeout = -3905
    /// The network refused the join.
    public static let associationDenied = -3909
    /// The interface is not bound to hardware.
    public static let notBound = -3928
}

extension WiFiStatus {
    /// The framework error code that best describes this status; `failure` is the answer for a failure the platform does not explain.
    public func errorCode(failure: Int = CoreWLANErrorCode.unknown) -> Int {
        switch self {
        case .unsupported: return CoreWLANErrorCode.notSupported
        case .invalid: return CoreWLANErrorCode.invalidParameter
        case .noMemory: return CoreWLANErrorCode.noMemory
        case .unavailable: return CoreWLANErrorCode.notBound
        case .success, .failure: return failure
        }
    }
}

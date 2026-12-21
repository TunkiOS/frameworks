/// MobileDevice error numbers, and how the results of the lower layers map onto them.
public enum AMDError {
    /// Success.
    public static let success: Int32 = 0
    private static func code(_ low: UInt32) -> Int32 { Int32(bitPattern: 0xE800_0000 | low) }

    /// An error with no better description.
    public static let undefined = code(0x01)
    /// An argument was missing or unusable.
    public static let invalidArgument = code(0x07)
    /// The thing asked for does not exist.
    public static let notFound = code(0x08)
    /// The device is not connected.
    public static let notConnected = code(0x0B)
    /// The device did not answer in time.
    public static let timeout = code(0x0C)
    /// The device answered with something unusable.
    public static let invalidResponse = code(0x13)
    /// The device refuses to give the value.
    public static let getProhibited = code(0x16)
    /// The device is locked by a passcode.
    public static let passwordProtected = code(0x1A)
    /// The pairing record is not accepted.
    public static let invalidHostID = code(0x1C)
    /// No session is open.
    public static let sessionInactive = code(0x1E)
    /// There is no pairing record for this host.
    public static let missingPairRecord = code(0x25)
    /// A service could not be started.
    public static let startService = code(0x32)
    /// The connection through the multiplexer failed.
    public static let mux = code(0x35)

    /// The MobileDevice error for a lockdown client status (a negative number, zero for success).
    public static func error(forLockdownStatus status: Int32) -> Int32 {
        switch status {
        case 0: return success
        case -1: return invalidArgument
        case -2, -3, -8, -10: return invalidResponse
        case -4, -29: return missingPairRecord
        case -5, -18, -20, -21, -30: return invalidHostID
        case -6: return mux
        case -7: return notConnected
        case -9, -13: return getProhibited
        case -11, -12: return notFound
        case -17, -19: return passwordProtected
        case -22, -23, -24, -25: return sessionInactive
        case -26, -27, -28: return startService
        default: return undefined
        }
    }

    /// The error AFC reports for a status the device returned (zero stays zero).
    public static func error(forAFCStatus status: UInt64) -> UInt32 {
        status == 0 ? 0 : 0xE800_4000 | UInt32(truncatingIfNeeded: status)
    }

    /// The error AFC reports when a request cannot be sent or its reply cannot be read.
    public static let afcTransport: UInt32 = 0xE800_400B
    /// The status of an operation that has not finished.
    public static let afcPending: UInt32 = 0xE800_4016

    /// A short description of an error number.
    public static func text(for code: Int32) -> String {
        "MobileDevice error 0x" + String(UInt32(bitPattern: code), radix: 16)
    }
}

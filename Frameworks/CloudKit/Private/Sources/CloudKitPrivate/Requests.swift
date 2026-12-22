/// How requests end on a device that isn't signed in, and has no server to ask.
public enum CloudRequest {
    /// Codes of CKErrorDomain.
    @frozen public enum Failure: Int, Sendable { case notAuthenticated = 9, cancelled = 20 }

    /// Why a request fails, in the words of its error.
    public static func reason(_ failure: Failure) -> String {
        switch failure {
        case .notAuthenticated: "This device isn't signed in to iCloud."
        case .cancelled: "The operation was cancelled."
        }
    }

    /// The identifier of an app's own container.
    public static func defaultContainer(bundle: String?, process: String) -> String { "iCloud." + (bundle ?? process) }

    /// The name of an operation or of a group: 16 digits.
    public static func identifier(from number: UInt64) -> String {
        let digits = String(number, radix: 16, uppercase: true)
        return String(repeating: "0", count: 16 - digits.count) + digits
    }

    /// Bits of CKQuerySubscriptionOptions that say when a subscription fires, of which it needs one.
    public static func firesEver(options: UInt) -> Bool { options & 0b111 != 0 }
}

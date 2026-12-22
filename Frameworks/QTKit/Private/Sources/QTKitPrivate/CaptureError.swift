/// Why capturing or recording failed or stopped, by the number the documentation gives it.
public struct CaptureError: Error {
    public enum Code: Int, Sendable {
        case unknown = -1
        case incompatibleInput = 1002
        case incompatibleOutput = 1003
        case deviceUsedByAnotherSession = 1101
        case noDataCaptured = 1200
        case sessionChanged = 1201
        case diskFull = 1202
        case deviceDisconnected = 1203
        case mediaChanged = 1204
        case maximumDuration = 1205
        case maximumFileSize = 1206
        case mediaDiscontinuity = 1207
        case deviceNotConnected = 1300
        case deviceInUse = 1301
    }

    public var code: Code
    /// What caused it, where something else said so.
    public var cause: (any Error)?
    /// The device, input or output it is about, as the framework's object.
    public var subject: AnyObject?

    public init(_ code: Code, cause: (any Error)? = nil, subject: AnyObject? = nil) {
        (self.code, self.cause, self.subject) = (code, cause, subject)
    }

    /// Whether it is one of the limits a program sets, which end a recording unless the program
    /// says to go on. The others that a program is asked about let it go on.
    var isLimit: Bool { code == .maximumDuration || code == .maximumFileSize }

    public var text: String {
        switch code {
        case .unknown: "The operation could not be completed."
        case .incompatibleInput: "The input cannot be used with this capture session."
        case .incompatibleOutput: "The output cannot be used with this capture session."
        case .deviceUsedByAnotherSession: "Another capture session uses the device."
        case .noDataCaptured: "Nothing was recorded."
        case .sessionChanged: "Recording stopped because the capture session was changed."
        case .diskFull: "Recording stopped because the disk is almost full."
        case .deviceDisconnected: "The device was disconnected."
        case .mediaChanged: "Recording stopped because the format of the media changed."
        case .maximumDuration: "The recording has reached its maximum duration."
        case .maximumFileSize: "The recording has reached its maximum file size."
        case .mediaDiscontinuity: "Some of the media was lost."
        case .deviceNotConnected: "The device is not connected."
        case .deviceInUse: "Another application is using the device."
        }
    }
}

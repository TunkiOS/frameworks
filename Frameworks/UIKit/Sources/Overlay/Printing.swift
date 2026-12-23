// The printing error codes as they were named before Swift 4.2, which programs built for older Swift
// still read. They are the raw values of UIPrintError.Code.

/// The code of the error for no print system.
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.notAvailable.rawValue")
public let UIPrintingNotAvailableError: Swift.Int = UIPrintError.Code.notAvailable.rawValue
/// The code of the error for nothing to print.
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.noContent.rawValue")
public let UIPrintNoContentError: Swift.Int = UIPrintError.Code.noContent.rawValue
/// The code of the error for an image of a kind that cannot be printed.
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.unknownImageFormat.rawValue")
public let UIPrintUnknownImageFormatError: Swift.Int = UIPrintError.Code.unknownImageFormat.rawValue
/// The code of the error for a print job that failed.
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.jobFailed.rawValue")
public let UIPrintJobFailedError: Swift.Int = UIPrintError.Code.jobFailed.rawValue

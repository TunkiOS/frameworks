import Foundation

// XCTIssue, the Swift value of XCTest's XCTIssue class (XCTIssueReference
// in Swift), and the expected failures that match issues.

/// A problem found while a test ran, as a Swift value.
public struct XCTIssue: Hashable {
    /// The kind of an issue.
    public typealias IssueType = XCTIssueReference.IssueType
    /// How serious an issue is.
    public typealias Severity = XCTIssueReference.Severity

    /// The kind of issue.
    public var type: IssueType
    /// A one-line summary.
    public var compactDescription: String
    /// A longer explanation, if there is one.
    public var detailedDescription: String?
    /// Where in the source the issue arose.
    public var sourceCodeContext: XCTSourceCodeContext
    /// The error that caused the issue, if any.
    public var associatedError: (any Error)?
    /// Files and data attached to the issue.
    public var attachments: [XCTAttachment]
    /// How serious the issue is.
    public var severity: Severity

    /// Makes an issue, with a severity of error unless one is given.
    public init(type: IssueType, compactDescription: String, detailedDescription: String? = nil,
                sourceCodeContext: XCTSourceCodeContext = .init(), associatedError: (any Error)? = nil,
                attachments: [XCTAttachment] = [], severity: Severity = .error) {
        self.type = type
        self.compactDescription = compactDescription
        self.detailedDescription = detailedDescription
        self.sourceCodeContext = sourceCodeContext
        self.associatedError = associatedError
        self.attachments = attachments
        self.severity = severity
    }

    /// Makes an issue with the default severity of error.
    @_disfavoredOverload
    public init(type: IssueType, compactDescription: String, detailedDescription: String? = nil,
                sourceCodeContext: XCTSourceCodeContext = .init(), associatedError: (any Error)? = nil,
                attachments: [XCTAttachment] = []) {
        self.init(type: type, compactDescription: compactDescription, detailedDescription: detailedDescription,
                  sourceCodeContext: sourceCodeContext, associatedError: associatedError,
                  attachments: attachments, severity: .error)
    }

    /// Whether the issue fails the test: an error, not a warning.
    public var isFailure: Bool { severity >= .error }

    /// Attaches `attachment` to the issue.
    public mutating func add(_ attachment: XCTAttachment) {
        attachments.append(attachment)
    }

    /// Whether the two issues agree in every field.
    public static func == (a: XCTIssue, b: XCTIssue) -> Bool {
        a.type == b.type && a.compactDescription == b.compactDescription
            && a.detailedDescription == b.detailedDescription && a.sourceCodeContext == b.sourceCodeContext
            && (a.associatedError as NSError?) == (b.associatedError as NSError?)
            && a.attachments == b.attachments && a.severity == b.severity
    }

    /// Hashes the fields that take part in equality.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(type)
        hasher.combine(compactDescription)
        hasher.combine(detailedDescription)
        hasher.combine(sourceCodeContext)
        hasher.combine(severity)
    }
}

extension XCTIssue: CustomStringConvertible {
    /// The issue's location, summary and details as text.
    public var description: String {
        var text = compactDescription
        if let location = sourceCodeContext.location {
            text = "\(location.fileURL.path):\(location.lineNumber): \(text)"
        }
        if let detailedDescription, detailedDescription != compactDescription {
            text += "\n\(detailedDescription)"
        }
        return text
    }
}

extension XCTIssue: _ObjectiveCBridgeable {
    /// The Objective-C class this value bridges to.
    public typealias _ObjectiveCType = XCTIssueReference

    /// Makes the Objective-C issue object for this value.
    public func _bridgeToObjectiveC() -> XCTIssueReference {
        let issue = XCTMutableIssue(type: type, compactDescription: compactDescription,
                                    detailedDescription: detailedDescription, sourceCodeContext: sourceCodeContext,
                                    associatedError: associatedError, attachments: attachments)
        issue.severity = severity
        return issue
    }

    /// Bridges an Objective-C issue into a value.
    public static func _forceBridgeFromObjectiveC(_ source: XCTIssueReference, result: inout XCTIssue?) {
        result = _unconditionallyBridgeFromObjectiveC(source)
    }

    /// Bridges an Objective-C issue into a value; always succeeds.
    public static func _conditionallyBridgeFromObjectiveC(_ source: XCTIssueReference, result: inout XCTIssue?) -> Bool {
        result = _unconditionallyBridgeFromObjectiveC(source)
        return true
    }

    /// Bridges an Objective-C issue into a value; nil gives an empty system issue.
    public static func _unconditionallyBridgeFromObjectiveC(_ source: XCTIssueReference?) -> XCTIssue {
        guard let source else { return XCTIssue(type: .system, compactDescription: "") }
        return XCTIssue(type: source.type, compactDescription: source.compactDescription,
                        detailedDescription: source.detailedDescription, sourceCodeContext: source.sourceCodeContext,
                        associatedError: source.associatedError, attachments: source.attachments,
                        severity: source.severity)
    }
}

extension XCTIssueReference.Severity: Comparable {
    /// Orders severities by their raw values.
    public static func < (lhs: XCTIssueReference.Severity, rhs: XCTIssueReference.Severity) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

extension XCTSourceCodeLocation {
    /// Makes a location from a file path and line number.
    public convenience init(filePath: StaticString = #filePath, lineNumber: UInt = #line) {
        self.init(filePath: filePath.description, lineNumber: Int(lineNumber))
    }
}

// Expected failures.

extension XCTExpectedFailure.Options {
    @usableFromInline
    convenience init(enabled: Bool? = nil, strict: Bool? = nil, issueMatcher: ((XCTIssue) -> Bool)? = nil) {
        self.init()
        if let enabled { isEnabled = enabled }
        if let strict { isStrict = strict }
        if let issueMatcher { self.issueMatcher = issueMatcher }
    }
}

/// Expects the issues the test records from now on, as set by `options`.
public func XCTExpectFailure(_ failureReason: String? = nil, options: XCTExpectedFailure.Options = .init()) {
    __XCTExpectFailureWithOptions(failureReason, options)
}

/// Expects the issues the test records from now on, with the options given individually.
@inlinable
public func XCTExpectFailure(_ failureReason: String? = nil, enabled: Bool? = nil, strict: Bool? = nil,
                             issueMatcher: ((XCTIssue) -> Bool)? = nil) {
    let options = XCTExpectedFailure.Options(enabled: enabled, strict: strict, issueMatcher: issueMatcher)
    XCTExpectFailure(failureReason, options: options)
}

/// Runs `failingBlock`, expecting the issues it records, and returns its result.
public func XCTExpectFailure<R>(_ failureReason: String? = nil, options: XCTExpectedFailure.Options = .init(),
                                failingBlock: () throws -> R) rethrows -> R {
    var result: Result<R, any Error>?
    return try withoutActuallyEscaping(failingBlock) { failingBlock in
        __XCTExpectFailureWithOptionsInBlock(failureReason, options) {
            result = Result { try failingBlock() }
        }
        return try result!.get()
    }
}

/// Runs `failingBlock`, expecting the issues it records, with the options given individually.
@inlinable
public func XCTExpectFailure<R>(_ failureReason: String? = nil, enabled: Bool? = nil, strict: Bool? = nil,
                                failingBlock: () throws -> R, issueMatcher: ((XCTIssue) -> Bool)? = nil) rethrows -> R {
    let options = XCTExpectedFailure.Options(enabled: enabled, strict: strict, issueMatcher: issueMatcher)
    return try XCTExpectFailure(failureReason, options: options, failingBlock: failingBlock)
}

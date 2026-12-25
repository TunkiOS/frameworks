/// How far a session is in printing a document, and the error it holds.
public struct SessionState: Equatable, Sendable {
    @frozen public enum Stage: Sendable { case idle, document, page }

    public private(set) var stage = Stage.idle
    /// The error a caller set, or that a document failed with.
    public var error = PrintStatus.success

    public init() {}

    private mutating func move(from: Stage, to: Stage) throws(PrintStatus) {
        guard stage == from else { throw .outOfScope }
        stage = to
    }

    /// Starts a document. The error of the one before is forgotten.
    public mutating func beginDocument() throws(PrintStatus) {
        try move(from: .idle, to: .document)
        error = .success
    }

    /// Gives up a document that couldn't be started, and keeps the reason.
    public mutating func failDocument(_ reason: PrintStatus) {
        stage = .idle
        error = reason
    }

    /// Whether someone called the printing off. Every call about pages then says so, before anything else.
    public var isCancelled: Bool { error == .cancelled }

    /// Starts a page. A held error other than cancelling doesn't prevent it.
    public mutating func beginPage() throws(PrintStatus) {
        guard !isCancelled else { throw .cancelled }
        try move(from: .document, to: .page)
    }

    /// Ends the page.
    public mutating func endPage() throws(PrintStatus) {
        guard !isCancelled else { throw .cancelled }
        try move(from: .page, to: .document)
    }

    /// Ends the document, and gives the error that the session holds.
    ///
    /// QUIRK: a cancelled document ends with a page open; any other has to have none. Either way the held error is
    /// the call's result, though the document has ended. Observed on macOS 27.0 with PMSessionEndDocumentNoDialog;
    /// pinned by "a cancelled document ends from anywhere" and "another error comes back at the end".
    public mutating func endDocument() throws(PrintStatus) -> PrintStatus {
        guard isCancelled || stage == .document else { throw .outOfScope }
        stage = .idle
        return error
    }
}

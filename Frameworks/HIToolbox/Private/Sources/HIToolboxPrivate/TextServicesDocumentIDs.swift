import GraphiteCore
import GraphiteEvents
import Synchronization

// The documents a 32-bit program makes with NewTSMDocument. A document's
// identifier is a number this keeps it by, so one never made, or deleted,
// is an invalid identifier, not a pointer to follow.

extension TextServicesError {
    /// An identifier no document has (`tsmInvalidDocIDErr`).
    public static let invalidDocument = TextServicesError(status: -2505)
}

extension TextServicesDocuments {
    private static let made = Mutex<(next: UInt, documents: [UInt: TSMDocument])>((next: 0x1000, documents: [:]))

    /// NewTSMDocument: a document with the interfaces it supports, and its
    /// reference constant as the `refc` property; its identifier.
    public static func make(interfaces: [FourCharCode], refCon: Int) -> UInt {
        let document = services.newDocument(interfaces: interfaces, refCon: refCon)
        document.setProperty(refconTag, bytes: withUnsafeBytes(of: refCon) { Array($0) })
        return made.withLock { state in
            state.next += 0x10
            state.documents[state.next] = document
            return state.next
        }
    }

    /// The document an identifier names; zero names the application's
    /// default document.
    public static func document(_ identifier: UInt) throws(TextServicesError) -> TSMDocument {
        if identifier == 0 { return application }
        guard let found = made.withLock({ $0.documents[identifier] }) else { throw .invalidDocument }
        return found
    }

    /// DeleteTSMDocument: the document is gone, and its identifier invalid.
    public static func delete(_ identifier: UInt) throws(TextServicesError) {
        guard let found = made.withLock({ $0.documents.removeValue(forKey: identifier) }) else { throw .invalidDocument }
        try? services.delete(found)
    }

    /// ActivateTSMDocument: typing goes to this document and no other.
    public static func activate(_ identifier: UInt) throws(TextServicesError) {
        guard identifier != 0 else { throw .invalidDocument }
        let found = try document(identifier)
        try? services.activate(found)
    }

    /// DeactivateTSMDocument.
    public static func deactivate(_ identifier: UInt) throws(TextServicesError) {
        guard identifier != 0 else { throw .invalidDocument }
        let found = try document(identifier)
        try? services.deactivate(found)
    }

    /// UseInputWindow for one document.
    public static func useInputWindow(_ identifier: UInt, _ value: Bool) throws(TextServicesError) {
        guard identifier != 0 else { throw .invalidDocument }
        let found = try document(identifier)
        try? services.useInputWindow(found, value)
    }

    /// The identifier of the active document a program made, or zero.
    public static var activeIdentifier: UInt {
        made.withLock { state in state.documents.first { $0.value.isActive }?.key ?? 0 }
    }
}

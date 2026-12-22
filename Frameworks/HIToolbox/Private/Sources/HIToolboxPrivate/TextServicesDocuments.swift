import GraphiteCore
import GraphiteEvents

/// Why a Text Services Manager document request failed.
public struct TextServicesError: Error, Equatable, Sendable {
    /// The status code programs see.
    public let status: Int32

    /// A missing buffer or data, or a property that cannot change (`paramErr`).
    public static let parameter = TextServicesError(status: -50)
    /// No property with the tag (`tsmDocPropertyNotFoundErr`).
    public static let propertyNotFound = TextServicesError(status: -2528)
}

/// The properties of Text Services Manager documents. A 64-bit program has no
/// way to make documents of its own, so requests name the application's
/// default document, which a null document identifier stands for.
public enum TextServicesDocuments {
    /// The tag of the Unicode document interface, which reads as present and
    /// cannot be set or removed.
    public static let unicodeTag: FourCharCode = "udoc"
    /// The tag of the document's reference constant.
    public static let refconTag: FourCharCode = "refc"
    /// The tag of whether a Unicode input window is used.
    public static let unicodeInputWindowTag: FourCharCode = "dpub"
    /// The tag of the input mode usage class.
    public static let inputModeTag: FourCharCode = "imim"

    /// The documents of this process.
    public static let services = TextServices()

    /// The application's default document: Unicode-savvy, with a zero
    /// reference constant and no input window.
    // QUIRK: the default document reads as having the reference constant
    // (pointer-sized zero) and the Unicode input window flag (four zero bytes)
    // already set, and 'udoc' (four zero bytes) cannot be set or removed.
    // Observed with TSMGetDocumentProperty on a null document on macOS 27.0,
    // pinned by defaultDocumentHasItsPredefinedProperties.
    public static let application: TSMDocument = {
        let document = services.newDocument(interfaces: [unicodeTag], refCon: 0)
        document.setProperty(refconTag, bytes: [UInt8](repeating: 0, count: MemoryLayout<Int>.size))
        document.setProperty(unicodeInputWindowTag, bytes: [0, 0, 0, 0])
        return document
    }()

    /// The bytes of a property.
    public static func property(_ tag: FourCharCode, of document: TSMDocument = application) throws(TextServicesError) -> [UInt8] {
        if tag == unicodeTag, document.interfaces.contains(unicodeTag) { return [0, 0, 0, 0] }
        guard let bytes = document.property(tag) else { throw .propertyNotFound }
        return bytes
    }

    /// Checks a read of the input mode property, which a caller reads into a
    /// buffer of exactly one pointer and which leaves the buffer and the
    /// reported size untouched.
    // QUIRK: reading 'imim' is paramErr unless the buffer is pointer-sized,
    // and then succeeds without writing the buffer or the size, whether or
    // not the property was set. Observed with TSMGetDocumentProperty on a
    // NULL document on macOS 27.0, pinned by inputModePropertyIsReadIntoAPointer.
    public static func checkInputModeRead(bufferSize: Int) throws(TextServicesError) {
        guard bufferSize == MemoryLayout<UnsafeRawPointer>.size else { throw .parameter }
    }

    /// Stores a property, replacing any already there; empty data is kept as
    /// an empty property.
    public static func setProperty(_ tag: FourCharCode, bytes: [UInt8], of document: TSMDocument = application) throws(TextServicesError) {
        guard tag != unicodeTag else { throw .parameter }
        document.setProperty(tag, bytes: bytes)
    }

    /// Removes a property; removing one that is not there succeeds.
    public static func removeProperty(_ tag: FourCharCode, of document: TSMDocument = application) throws(TextServicesError) {
        guard tag != unicodeTag else { throw .parameter }
        document.removeProperty(tag)
    }
}

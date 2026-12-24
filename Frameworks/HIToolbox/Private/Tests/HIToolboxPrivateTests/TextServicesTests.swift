import GraphiteCore
import HIToolboxPrivate
import Testing

// Spec: a Text Services Manager document keeps arbitrary tagged data. Setting
// replaces what a tag held, and empty data is kept as an empty property. Reading a tag never
// set is tsmDocPropertyNotFoundErr (-2528); removing one never set succeeds.
// A 64-bit program reaches the application's default document through a NULL
// document. Observed with TSMGetDocumentProperty and its relatives on a NULL
// document on macOS 27.0.

@Test func documentPropertiesAreStoredReplacedAndRemoved() throws {
    let tag: FourCharCode = "tst1"
    try TextServicesDocuments.setProperty(tag, bytes: [1, 2, 3, 4, 5, 6, 7, 8])
    #expect(try TextServicesDocuments.property(tag) == [1, 2, 3, 4, 5, 6, 7, 8])
    try TextServicesDocuments.setProperty(tag, bytes: [7, 8])
    #expect(try TextServicesDocuments.property(tag) == [7, 8])
    try TextServicesDocuments.removeProperty(tag)
    #expect(throws: TextServicesError.propertyNotFound) { try TextServicesDocuments.property(tag) }
    try TextServicesDocuments.removeProperty("nope")
    try TextServicesDocuments.setProperty("tst2", bytes: [])
    #expect(try TextServicesDocuments.property("tst2").isEmpty)
}

@Test func defaultDocumentHasItsPredefinedProperties() throws {
    #expect(try TextServicesDocuments.property("udoc") == [0, 0, 0, 0])
    #expect(throws: TextServicesError.parameter) { try TextServicesDocuments.setProperty("udoc", bytes: [1, 0, 0, 0]) }
    #expect(throws: TextServicesError.parameter) { try TextServicesDocuments.removeProperty("udoc") }
    #expect(try TextServicesDocuments.property("dpub") == [0, 0, 0, 0])
    #expect(try TextServicesDocuments.property("refc").count == MemoryLayout<Int>.size)
    #expect(throws: TextServicesError.propertyNotFound) { try TextServicesDocuments.property("tssm") }
}

@Test func inputModePropertyIsReadIntoAPointer() throws {
    #expect(throws: TextServicesError.parameter) { try TextServicesDocuments.checkInputModeRead(bufferSize: 4) }
    #expect(throws: TextServicesError.parameter) { try TextServicesDocuments.checkInputModeRead(bufferSize: 64) }
    try TextServicesDocuments.checkInputModeRead(bufferSize: MemoryLayout<UnsafeRawPointer>.size)
}

// Spec: GetApplicationTextEncoding gives the Mac encoding of the language the
// application's resources are localized in. Recorded from bundled programs
// with each development region on macOS 27.0.
@Test func applicationTextEncodingFollowsTheLanguage() {
    let expected: [(String?, UInt32)] = [
        (nil, 0), ("en", 0), ("fr", 0), ("German", 0), ("xx", 0), ("ja", 1), ("Japanese", 1), ("ko", 3),
        ("ru", 7), ("uk", 7), ("cs", 29), ("zh_CN", 25), ("zh-Hans", 25), ("zh_TW", 2), ("zh-Hant", 2),
        ("tr", 35), ("ar", 4), ("he", 5), ("el", 6), ("th", 21), ("is", 37), ("ro", 38), ("hr", 36),
        ("fa", 140), ("hi", 9), ("vi", 30), ("ka", 23), ("hy", 24), ("cy", 39),
    ]
    for (language, encoding) in expected {
        #expect(ApplicationTextEncoding.encoding(forLanguage: language) == encoding, "\(language ?? "nil")")
    }
}

// Spec: NewTSMDocument makes a document and returns its identifier; at most
// one document is active; a deleted or unknown identifier is
// tsmInvalidDocIDErr (-2505). The reference constant reads back as the
// 'refc' property. From the Text Services Manager reference.

@Test func madeDocumentsAreKeptByIdentifier() throws {
    let first = TextServicesDocuments.make(interfaces: ["udoc"], refCon: 42)
    let second = TextServicesDocuments.make(interfaces: [], refCon: 0)
    #expect(first != second && first != 0)
    let refCon = try TextServicesDocuments.property("refc", of: TextServicesDocuments.document(first))
    #expect(refCon == withUnsafeBytes(of: 42) { Array($0) })
    #expect(try TextServicesDocuments.property("udoc", of: TextServicesDocuments.document(first)) == [0, 0, 0, 0])
    #expect(throws: TextServicesError.propertyNotFound) {
        try TextServicesDocuments.property("udoc", of: TextServicesDocuments.document(second))
    }
    try TextServicesDocuments.activate(first)
    #expect(TextServicesDocuments.activeIdentifier == first)
    try TextServicesDocuments.activate(second)
    #expect(TextServicesDocuments.activeIdentifier == second)
    try TextServicesDocuments.deactivate(second)
    #expect(TextServicesDocuments.activeIdentifier == 0)
    try TextServicesDocuments.useInputWindow(first, true)
    #expect(try TextServicesDocuments.document(first).usesInputWindow)
    try TextServicesDocuments.delete(first)
    try TextServicesDocuments.delete(second)
    #expect(throws: TextServicesError.invalidDocument) { try TextServicesDocuments.delete(first) }
    #expect(throws: TextServicesError.invalidDocument) { try TextServicesDocuments.document(first) }
    #expect(throws: TextServicesError.invalidDocument) { try TextServicesDocuments.activate(first) }
    #expect(throws: TextServicesError.invalidDocument) { try TextServicesDocuments.deactivate(first) }
    #expect(throws: TextServicesError.invalidDocument) { try TextServicesDocuments.useInputWindow(first, true) }
    #expect(throws: TextServicesError.invalidDocument) { try TextServicesDocuments.activate(0) }
    #expect(try TextServicesDocuments.document(0) === TextServicesDocuments.application)
}

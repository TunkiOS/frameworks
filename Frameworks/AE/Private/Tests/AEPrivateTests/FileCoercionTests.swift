import Testing
@testable import AEPrivate

// The coercions between file descriptors. What is expected is what AECoerceDesc gave on macOS 27.0.1 for a
// typeFSRef descriptor made with FSPathMakeRef and for text, through the public API.
@Suite(.serialized) struct FileCoercionTests {
    private let reference = [UInt8](repeating: 7, count: 80)

    /// A File Manager with one file and one folder.
    private func withFiles<T>(_ work: () throws -> T) rethrows -> T {
        let before = FileCoercion.references
        defer { FileCoercion.references = before }
        let reference = reference
        FileCoercion.references = FileReferences(path: { bytes in
            bytes == reference ? ("/private/tmp/probe file é.txt", false) : bytes == [UInt8](repeating: 8, count: 80) ? ("/private/tmp", true) : nil
        }, reference: { path in
            path == "/private/tmp/probe file é.txt" ? reference : nil
        })
        return try work()
    }

    @Test func aURLKeepsTheMarksTheSystemKeeps() {
        let path = "/private/tmp/p !\"#$%&'()*+,-.:;<=>?@[\\]^_`{|}~x"
        #expect(String(decoding: FileCoercion.urlText(forPath: path, isFolder: false), as: UTF8.self)
                == "file:///private/tmp/p%20!%22%23$%25&'()*+,-.:%3B%3C=%3E%3F@%5B%5C%5D%5E_%60%7B%7C%7D~x")
        #expect(String(decoding: FileCoercion.urlText(forPath: "/private/tmp", isFolder: true), as: UTF8.self) == "file:///private/tmp/")
        #expect(String(decoding: FileCoercion.urlText(forPath: "/", isFolder: true), as: UTF8.self) == "file:///")
    }

    @Test func aReferenceIsAFileURL() throws {
        try withFiles {
            let url = try Descriptor(type: FileCoercion.fileReference, bytes: reference).coerced(to: FileCoercion.fileURL)
            #expect(url.type == FileCoercion.fileURL)
            #expect(String(decoding: Flattening.data(of: url), as: UTF8.self) == "file:///private/tmp/probe%20file%20%C3%A9.txt")
            let folder = try Descriptor(type: FileCoercion.fileReference, bytes: [UInt8](repeating: 8, count: 80)).coerced(to: FileCoercion.fileURL)
            #expect(String(decoding: Flattening.data(of: folder), as: UTF8.self) == "file:///private/tmp/")
            // A reference to nothing, and one that is too short.
            #expect(throws: Failure.coercion) { try Descriptor(type: FileCoercion.fileReference, bytes: [UInt8](repeating: 0, count: 80)).coerced(to: FileCoercion.fileURL) }
            #expect(throws: Failure.coercion) { try Descriptor(type: FileCoercion.fileReference, bytes: [1, 2]).coerced(to: FileCoercion.fileURL) }
            // It is its own type, and no UTF-8 or UTF-16 text.
            #expect(try Descriptor(type: FileCoercion.fileReference, bytes: reference).coerced(to: FileCoercion.fileReference).type == FileCoercion.fileReference)
            #expect(throws: Failure.coercion) { try Descriptor(type: FileCoercion.fileReference, bytes: reference).coerced(to: Code.utf8Text) }
            #expect(throws: Failure.coercion) { try Descriptor(type: FileCoercion.fileReference, bytes: reference).coerced(to: Code.unicodeText) }
        }
    }

    @Test func aPathInTextIsAReferenceToWhatIsThere() throws {
        try withFiles {
            let made = try Descriptor(type: Code.text, bytes: Array("/private/tmp/probe file é.txt".utf8)).coerced(to: FileCoercion.fileReference)
            #expect(made.type == FileCoercion.fileReference && Flattening.data(of: made) == reference)
            #expect(throws: Failure.coercion) { try Descriptor(type: Code.text, bytes: Array("/nowhere/at all.txt".utf8)).coerced(to: FileCoercion.fileReference) }
            // UTF-8 text is not read as a path, and text is no file URL.
            #expect(throws: Failure.coercion) { try Descriptor(type: Code.utf8Text, bytes: Array("/private/tmp/probe file é.txt".utf8)).coerced(to: FileCoercion.fileReference) }
            #expect(throws: Failure.coercion) { try Descriptor(type: Code.text, bytes: Array("/private/tmp".utf8)).coerced(to: FileCoercion.fileURL) }
        }
    }

    @Test func aFileURLIsNothingElse() throws {
        try withFiles {
            let url = Descriptor(type: FileCoercion.fileURL, bytes: Array("file:///private/tmp/probe%20file%20%C3%A9.txt".utf8))
            for target in [FileCoercion.fileReference, Code.text, Code.utf8Text, Code.unicodeText] {
                #expect(throws: Failure.coercion) { try url.coerced(to: target) }
            }
        }
    }

    @Test func withoutAFileManagerNoFileCoercionSucceeds() {
        let before = FileCoercion.references
        defer { FileCoercion.references = before }
        FileCoercion.references = nil
        #expect(throws: Failure.coercion) { try Descriptor(type: FileCoercion.fileReference, bytes: reference).coerced(to: FileCoercion.fileURL) }
        #expect(throws: Failure.coercion) { try Descriptor(type: Code.text, bytes: Array("/private/tmp".utf8)).coerced(to: FileCoercion.fileReference) }
    }
}

import Foundation
import Testing
import UniformTypeIdentifiers
@testable import CoreTransferable

@Test func urlRepresentationRoundTrips() async throws {
    let representation = try #require(URL.transferRepresentation as? DataRepresentation<URL>)
    let export = try #require(representation.exporting)
    let importData = try #require(representation.importing)
    let url = try #require(URL(string: "https://example.com/path?q=hello%20world"))
    #expect(representation.contentType == .url)
    let data = try await export(url)
    #expect(String(data: data, encoding: .utf8) == url.absoluteString)
    #expect(try await importData(data) == url)
}

@Test func urlRepresentationRejectsInvalidUTF8() async throws {
    let representation = try #require(URL.transferRepresentation as? DataRepresentation<URL>)
    let importData = try #require(representation.importing)
    await #expect(throws: CocoaError.self) {
        _ = try await importData(Data([0xff]))
    }
}

@Test func directionalRepresentationsPreserveCapabilities() {
    let exporter = DataRepresentation<URL>(exportedContentType: .url) { Data($0.absoluteString.utf8) }
    let importer = DataRepresentation<URL>(importedContentType: .url) { _ in URL(fileURLWithPath: "/tmp") }
    #expect(exporter.exporting != nil)
    #expect(exporter.importing == nil)
    #expect(importer.exporting == nil)
    #expect(importer.importing != nil)
}

private struct Note: Transferable {
    var text: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(contentType: .utf8PlainText) { Data($0.text.utf8) } importing: { Note(text: String(decoding: $0, as: UTF8.self)) }
        DataRepresentation(exportedContentType: .html) { Data("<p>\($0.text)</p>".utf8) }
    }
}

@Test func severalRepresentationsKeepTheirOrder() async throws {
    let both = try #require(Note.transferRepresentation
        as? TupleTransferRepresentation<Note, (DataRepresentation<Note>, DataRepresentation<Note>)>).value
    #expect(both.0.contentType == .utf8PlainText && both.1.contentType == .html)
    #expect(both.0.importing != nil && both.1.importing == nil)
    let export = try #require(both.1.exporting)
    #expect(String(decoding: try await export(Note(text: "a")), as: UTF8.self) == "<p>a</p>")
}

@available(macOS 15.2, *)
@Test func contentTypesComeFromTheRepresentations() {
    #expect(Note.exportedContentTypes() == [.utf8PlainText, .html])
    #expect(Note.importedContentTypes() == [.utf8PlainText])
    #expect(Note(text: "a").exportedContentTypes(.ownProcess) == [.utf8PlainText, .html])
    #expect(Note(text: "a").importedContentTypes() == [.utf8PlainText])
    #expect(URL.exportedContentTypes() == [.url] && URL.importedContentTypes() == [.url])
    #expect(TransferRepresentationVisibility.all != .ownProcess)
}

import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// Searching the catalog, from the File Manager Reference's PBCatSearchSync,
// FSCatalogSearch, CSParam and Catalog Search Masks.

@Suite struct CatalogSearchTests {

    /// A desk with some files, and a search of its folder.
    private final class Search {
        let desk: BlockDesk
        let searches: CatalogSearches
        let lower: UInt32, upper: UInt32, matches: UInt32

        init() throws {
            desk = try BlockDesk()
            try desk.file("Letter", "Hello world")
            try desk.file("Old letter", "Hi")
            try FileManager.default.createDirectory(atPath: desk.path + "/Letters", withIntermediateDirectories: false)
            try desk.file("Letters/Empty")
            searches = CatalogSearches(desk.classic, top: desk.path)
            (lower, upper, matches) = (desk.address(), desk.address(), desk.address())
        }

        /// The result, and the names that were found.
        func find(_ bits: UInt32, name: String? = nil, atMost maximum: Int32 = 10, from position: Int32 = 0) -> (result: Int16, names: [String]) {
            desk.clear()
            let block = desk.block
            block[SearchField.bits] = bits
            block[SearchField.maximum] = maximum
            block[SearchField.position] = position
            block[SearchField.matches] = matches
            block[SearchField.lower] = lower
            block[SearchField.upper] = upper
            if let name { desk.block(at: lower)[.name] = desk.address(name) }
            let result = desk.call(searches.search)
            return (result, (0..<Int(block[SearchField.actual])).map { desk.spec(matches, $0) }.sorted())
        }
    }

    @Test func names() throws {
        let search = try Search()
        #expect(search.find(0) == (-39, ["Empty", "Letter", "Letters", "Old letter"]))
        #expect(search.find(1, name: "LETTER") == (-39, ["Letter", "Letters", "Old letter"]))
        #expect(search.find(2, name: "letter") == (-39, ["Letter"]))
        #expect(search.find(0x4001, name: "letter") == (-39, ["Empty"]))
        #expect(search.find(2, name: "Nothing") == (-39, []))
    }

    @Test func foldersAndSizes() throws {
        let search = try Search(), lower = search.desk.block(at: search.lower), upper = search.desk.block(at: search.upper)
        (lower[.attributes], upper[.attributes]) = (0x10, 0x10)
        #expect(search.find(4) == (-39, ["Letters"]))
        lower[.attributes] = 0
        #expect(search.find(4) == (-39, ["Empty", "Letter", "Old letter"]))
        (lower[.dataSize], upper[.dataSize]) = (1, 10)
        #expect(search.find(0x20) == (-39, ["Old letter"]))
        (lower[.itemCount], upper[.itemCount]) = (1, 1)
        #expect(search.find(0x10) == (-39, ["Letters"]))
        // What the bits ask for all has to be so.
        #expect(search.find(0x24) == (-39, ["Old letter"]))
    }

    @Test func finderInformationAndDates() throws {
        let search = try Search(), lower = search.desk.block(at: search.lower), upper = search.desk.block(at: search.upper)
        let spec = try #require(search.desk.classic.makeSpec(volume: 0, folder: 0, name: "Letter").spec)
        #expect(search.desk.classic.setFinderInfo(Array("TEXTttxt".utf8) + [UInt8](repeating: 0, count: 8), spec) == 0)
        search.desk.clear()
        search.desk.block[.name] = search.desk.address("Letter")
        #expect(search.desk.call(search.desk.calls.fileInformation) == 0)
        let known = search.desk.block.bytes(at: FileBlock.finderInfo), modified = search.desk.block[.modified]
        lower.setBytes(known, at: FileBlock.finderInfo)
        upper.setBytes([UInt8](repeating: 0xFF, count: 4), at: FileBlock.finderInfo)
        #expect(search.find(8) == (-39, ["Letter"]))
        (lower[.modified], upper[.modified]) = (modified - 3600, modified + 3600)
        #expect(search.find(0x400).names.count == 4)
        (lower[.modified], upper[.modified]) = (0, modified - 3600)
        #expect(search.find(0x400).names.isEmpty)
    }

    @Test func severalCalls() throws {
        let search = try Search()
        var names: [String] = [], position: Int32 = 0, result: Int16 = 0, calls = 0
        while result == 0, calls < 9 {
            let found = search.find(0, atMost: 1, from: position)
            (result, position) = (found.result, search.desk.block[SearchField.position])
            names += found.names
            calls += 1
        }
        #expect(result == -39 && calls == 5 && names.sorted() == ["Empty", "Letter", "Letters", "Old letter"] && position == 0)
        // A place that isn't known any more.
        #expect(search.find(0, from: 77) == (-1304, []) && search.desk.block[SearchField.position] == 0)
    }

    @Test func badSearches() throws {
        let search = try Search()
        #expect(search.find(0, atMost: 0).result == -50 && search.find(0x8000).result == -50)
        search.desk.clear()
        search.desk.block[.volume] = 7
        #expect(search.desk.call(search.searches.search) == -35)
        search.desk.clear()
        search.desk.block[SearchField.maximum] = 1
        search.desk.block[SearchField.matches] = search.matches
        search.desk.block[SearchField.bits] = 4
        #expect(search.desk.call(search.searches.search) == -50)
    }

    @Test func records() throws {
        let search = try Search(), files = search.desk.classic.files
        let path = search.desk.path + "/Letter", info = try files.catalogInfo(at: path)
        var lower = [UInt8](repeating: 0, count: CatalogRecord.size), upper = lower
        lower.withUnsafeMutableBytes { CatalogRecord.store(info, access: (0, 0), volume: -100, CatalogFields(rawValue: 0xFFFF), in: $0.baseAddress!) }
        upper = lower
        func matches(_ bits: UInt32, _ info: CatalogInfo) throws -> Bool {
            try lower.withUnsafeBytes { lower in try upper.withUnsafeBytes { upper in
                try CatalogCriteria(bits: bits, name: [], lower: lower.baseAddress, upper: upper.baseAddress).matches(name: "Letter", info)
            } }
        }
        let other = try files.catalogInfo(at: search.desk.path + "/Old letter")
        // The sizes, the parent and the node; then the dates.
        #expect(try matches(0xA1E0, info) && !matches(0x8000, other) && !matches(0x20, other) && matches(0x2000, other))
        #expect(try matches(0x3_0600, info))
        #expect(throws: MacError.parameter) { try CatalogCriteria(bits: 0x8_0000, name: [], lower: nil, upper: nil) }
        #expect(throws: MacError.parameter) { try CatalogCriteria(bits: 0x20, name: [], lower: nil, upper: nil) }
    }
}

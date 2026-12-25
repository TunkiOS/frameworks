import AEPrivate
import Testing

@Suite struct SpecifierTests {
    private let document = fourCharCode("docu"), word = fourCharCode("cwor"), index = fourCharCode("indx"), token = fourCharCode("tokn")

    private var wordInDocument: Descriptor {
        let outer = Specifier.object(desiredClass: document, container: .null, keyForm: index, keyData: .int32(2))
        return Specifier.object(desiredClass: word, container: outer, keyForm: index, keyData: .int32(3))
    }

    @Test func forms() {
        #expect(Specifier.object(desiredClass: document, container: .null, keyForm: index, keyData: .int32(2)).printed
            == "'obj '{ 'want':'docu', 'from':null(), 'form':'indx', 'seld':2 }")
        #expect(Specifier.range(start: .int32(1), stop: .int32(5)).printed == "'rang'{ 'star':1, 'stop':5 }")
        #expect(Specifier.comparison(operator: fourCharCode("=   "), .int32(1), .int32(5)).printed == "'cmpd'{ 'relo':'=   ', 'obj1':1, 'obj2':5 }")
        #expect(Specifier.logical(operator: fourCharCode("AND "), terms: .emptyList).printed == "'logi'{ 'term':[  ], 'logc':'AND ' }")
    }

    @Test func resolvingFromTheOutside() throws {
        var requests: [Specifier.Request] = []
        let found = try Specifier.resolve(wordInDocument) { (request: Specifier.Request) throws(Failure) -> Descriptor in
            requests.append(request)
            return Descriptor(type: token, bytes: [UInt8(requests.count)])
        }
        #expect(found == Descriptor(type: token, bytes: [2]))
        #expect(requests == [
            Specifier.Request(desiredClass: document, container: .null, containerClass: Code.null, keyForm: index, keyData: .int32(2)),
            Specifier.Request(desiredClass: word, container: Descriptor(type: token, bytes: [1]), containerClass: document, keyForm: index, keyData: .int32(3)),
        ])
    }

    @Test func failures() {
        #expect(throws: Failure.notAnObjectSpecifier) {
            try Specifier.resolve(.int32(1)) { (_: Specifier.Request) throws(Failure) -> Descriptor in .null }
        }
        #expect(throws: Failure.notAnObjectSpecifier) {
            try Specifier.resolve(Descriptor(type: Code.objectSpecifier, content: .record([]))) { (_: Specifier.Request) throws(Failure) -> Descriptor in .null }
        }
        #expect(throws: Failure.accessorNotFound) {
            try Specifier.resolve(wordInDocument) { (_: Specifier.Request) throws(Failure) -> Descriptor in throw .accessorNotFound }
        }
    }
}

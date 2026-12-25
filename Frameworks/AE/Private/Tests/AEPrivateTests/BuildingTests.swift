import AEPrivate
import Testing

@Suite struct BuildingTests {
    private struct Values: BuildArguments {
        var asked: [String] = []
        mutating func nextDescriptor() -> Descriptor? { asked.append("descriptor"); return .text("d") }
        mutating func nextInt32() -> Int32 { asked.append("int32"); return 7 }
        mutating func nextInt64() -> Int64 { asked.append("int64"); return 8 }
        mutating func nextDouble() -> Double { asked.append("double"); return 1.5 }
        mutating func nextText() -> [UInt8]? { asked.append("text"); return Array("t".utf8) }
        mutating func nextBytes() -> [UInt8]? { asked.append("bytes"); return [0xAB] }
    }

    @Test(arguments: [
        ("42", "shor", 2), ("-32767", "shor", 2), ("32767", "shor", 2), ("-32768", "long", 4), ("32768", "long", 4), ("(1)", "long", 4),
        ("\"ab\"", "TEXT", 2), ("abcd", "enum", 4), ("'a b '", "enum", 4), ("()", "null", 0), ("long()", "long", 0), ("doub(2)", "doub", 8),
        ("rawd($01 02$)", "rawd", 2), ("rawd(\"abc\")", "rawd", 3), (" 42 ", "shor", 2),
    ])
    func types(_ source: String, _ type: String, _ size: Int) throws {
        let value = try built(source)
        #expect(value.type == fourCharCode(type))
        #expect(Flattening.data(of: value).count == size)
    }

    @Test func largeNumbersKeepTheirLowBits() throws {
        #expect(try built("99999999999") == .int32(1_215_752_191))
    }

    @Test func codesAreFourCharacters() throws {
        #expect(try built("ab").codeValue == fourCharCode("ab  "))
        #expect(try built("abcdef").codeValue == fourCharCode("abcd"))
    }

    @Test func laterPairsReplace() throws {
        #expect(try built("{aaaa:1,bbbb:2,aaaa:3}").printed == "{ 'aaaa':3, 'bbbb':2 }")
    }

    @Test func arguments() throws {
        var values = Values()
        let source = "[@, long(@), shor(@), comp(@), doub(@), sing(@), TEXT(@), rawd(@), bool(@), type(@)]"
        let list = try Builder.descriptor(from: Array(source.utf8), arguments: &values)
        #expect(values.asked == ["descriptor", "int32", "int32", "int64", "double", "double", "text", "bytes", "int32", "int32"])
        #expect(list.printed.hasPrefix("[ \"d\", 7, 7, 8, 1.5, 1.5, \"t\", 'rawd'($AB$), 1, "))
    }

    @Test func parameters() throws {
        var none = NoBuildArguments()
        let built = try Builder.parameters(from: Array("'----':1, ~aaaa:[2]".utf8), arguments: &none)
        #expect(built.fields.map(\.key) == [Code.directObject, fourCharCode("aaaa")])
        #expect(built.optional == [fourCharCode("aaaa")])
        #expect(try Builder.parameters(from: [], arguments: &none).fields.isEmpty)
    }

    @Test(arguments: [
        ("[1,", BuildErrorCode.badDescriptor, 3), ("", .badDescriptor, 0), ("\"open", .badDescriptor, 6), ("[,]", .badDescriptor, 2),
        ("{aaaa 1}", .noColon, 7), ("{:1}", .noKey, 2), ("{aaaa:1,}", .noKey, 9), ("{aaaa:1", .noCloseBrace, 7), ("[1 2]", .noCloseBracket, 3),
        ("long(5", .noCloseParen, 6), ("long([1])", .badData, 6), ("rawd($012$)", .oddHex, 10), ("$0102$", .uncoercedHex, 6),
        ("abcd[1,2]", .coercedList, 5), ("@@", .uncoercedDoubleAt, 1), ("1 2", .extraText, 2),
    ])
    func syntaxErrors(_ source: String, _ code: BuildErrorCode, _ position: Int) {
        var none = NoBuildArguments()
        do {
            let value = try Builder.descriptor(from: Array(source.utf8), arguments: &none)
            Issue.record("\(source) gave \(value.printed)")
        } catch {
            #expect(error.failure == .buildSyntax && error.code == code && error.position == position)
        }
    }

    @Test func failedConversion() {
        var none = NoBuildArguments()
        do {
            _ = try Builder.descriptor(from: Array("shor(70000)".utf8), arguments: &none)
            Issue.record("a number too large was taken")
        } catch {
            #expect(error.failure == .coercion && error.code == nil)
        }
    }
}

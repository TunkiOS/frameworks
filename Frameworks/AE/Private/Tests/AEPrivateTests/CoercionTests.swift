import AEPrivate
import Testing

@Suite struct CoercionTests {
    private func real(_ value: Double) -> Descriptor {
        Descriptor(type: Code.double, bytes: withUnsafeBytes(of: value.bitPattern.littleEndian, Array.init))
    }

    @Test(arguments: [("2.5", 2), ("3.5", 4), ("1.5", 2), ("-7", -7), ("", 0), ("99999999999", Int64(Int32.min))] as [(String, Int64)])
    func textToNumber(_ text: String, _ expected: Int64) throws {
        #expect(try Descriptor.text(text).coerced(to: Code.int32).int64Value == expected)
    }

    @Test(arguments: [" 7 ", "seven", "0x10", "nan", "inf"])
    func textThatIsNoNumber(_ text: String) {
        #expect(throws: Failure.coercion) { try Descriptor.text(text).coerced(to: Code.int32) }
    }

    @Test func otherTextIsNotReadAsNumbers() throws {
        let text = try Descriptor.text("7").coerced(to: Code.utf8Text)
        #expect(throws: Failure.coercion) { try text.coerced(to: Code.int32) }
    }

    @Test(arguments: [(3.7, "3.7"), (2, "2"), (1e-6, "0.000001"), (1.0 / 3, "0.3333333333333333"), (-1.5e-7, "-0.00000015")] as [(Double, String)])
    func realToText(_ value: Double, _ expected: String) throws {
        #expect(try real(value).coerced(to: Code.text) == .text(expected))
    }

    @Test func numbers() throws {
        #expect(try Descriptor.int32(42).coerced(to: Code.int16) == .int16(42))
        #expect(throws: Failure.coercion) { try Descriptor.int32(70000).coerced(to: Code.int16) }
        #expect(throws: Failure.coercion) { try Descriptor.int32(-1).coerced(to: Code.uint32) }
        #expect(try real(3.7).coerced(to: Code.int32) == .int32(4))
        #expect(try Descriptor.int32(42).coerced(to: Code.double) == real(42))
        #expect(try Descriptor.int32(-5).coerced(to: Code.text) == .text("-5"))
        #expect(throws: Failure.coercion) { try real(.infinity).coerced(to: Code.int32) }
    }

    @Test func truthValues() throws {
        let yes = Descriptor(type: Code.boolean, bytes: [1])
        #expect(try Descriptor.int32(1).coerced(to: Code.boolean) == yes)
        #expect(throws: Failure.coercion) { try Descriptor.int32(42).coerced(to: Code.boolean) }
        #expect(try Descriptor.text("TRUE").coerced(to: Code.boolean) == yes)
        #expect(throws: Failure.coercion) { try Descriptor.text("1").coerced(to: Code.boolean) }
        #expect(try yes.coerced(to: Code.true) == Descriptor(type: Code.true, bytes: []))
        #expect(throws: Failure.coercion) { try yes.coerced(to: Code.false) }
        #expect(throws: Failure.coercion) { try yes.coerced(to: Code.double) }
        #expect(try yes.coerced(to: Code.text) == .text("true"))
    }

    @Test func codes() throws {
        let code = fourCharCode("abcd")
        #expect(try Descriptor.text("abcd").coerced(to: Code.type) == .code(code))
        #expect(throws: Failure.coercion) { try Descriptor.text("abc").coerced(to: Code.type) }
        #expect(try Descriptor.code(code).coerced(to: Code.text) == .text("abcd"))
        #expect(throws: Failure.coercion) { try Descriptor.code(code).coerced(to: Code.enumerated) }
    }

    @Test func textEncodings() throws {
        let text = Descriptor(type: Code.utf8Text, bytes: Array("hé".utf8))
        let wide = try text.coerced(to: Code.unicodeText)
        #expect(wide.content == .data([0x68, 0, 0xE9, 0]))
        #expect(try text.coerced(to: Code.utf16External).content == .data([0xFE, 0xFF, 0, 0x68, 0, 0xE9]))
        #expect(try wide.coerced(to: Code.utf8Text) == text)
    }

    @Test func collections() throws {
        #expect(try Descriptor.int32(5).coerced(to: Code.list).printed == "[ 5 ]")
        #expect(try built("[5]").coerced(to: Code.text) == .text("5"))
        #expect(throws: Failure.coercion) { try built("[5,6]").coerced(to: Code.text) }
        #expect(throws: Failure.coercion) { try built("[5]").coerced(to: Code.record) }
        #expect(try built("{aaaa:1}").coerced(to: fourCharCode("abcd")).printed == "'abcd'{ 'aaaa':1 }")
        #expect(try built("abcd{aaaa:1}").coerced(to: Code.record).printed == "{ 'aaaa':1 }")
        #expect(try built("abcd{aaaa:1}").coerced(to: Code.list).printed == "[ 'abcd'{ 'aaaa':1 } ]")
    }

    @Test func sameTypeAndWildcard() throws {
        let odd = Descriptor(type: fourCharCode("abcd"), bytes: [1, 2, 3])
        #expect(try odd.coerced(to: Code.wildcard) == odd)
        #expect(try odd.coerced(to: odd.type) == odd)
        #expect(throws: Failure.coercion) { try odd.coerced(to: fourCharCode("efgh")) }
    }
}

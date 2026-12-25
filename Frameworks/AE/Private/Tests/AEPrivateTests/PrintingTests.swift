import AEPrivate
import Testing

@Suite struct PrintingTests {
    @Test(arguments: [
        ("42", "42"), ("-70000", "-70000"), ("\"say \\\"hi\\\"\"", "\"say \\\"hi\\\"\""), ("()", "null()"), ("'abcd'", "'abcd'"),
        ("type(abcd)", "'abcd'"), ("keyw(abcd)", "'keyw'(\"abcd\")"), ("prop(abcd)", "'prop'(\"abcd\")"), ("[]", "[  ]"), ("{}", "{  }"),
        ("[1,[2,3],{aaaa:[4]}]", "[ 1, [ 2, 3 ], { 'aaaa':[ 4 ] } ]"), ("abcd{aaaa:1}", "'abcd'{ 'aaaa':1 }"), ("rawd($0102ff$)", "'rawd'($0102FF$)"),
        ("true()", "'true'(\"true\")"), ("fals()", "'fals'(\"false\")"), ("bool(0)", "0"), ("utf8(\"a\")", "'utf8'\"a\""),
        ("utxt(\"a\")", "'utxt'(\"a\")"), ("ut16(\"a\")", "'ut16'\"a\""), ("kpid($05000000$)", "'kpid'[pid=5]"), ("long()", "'long'($$)"),
    ])
    func forms(_ source: String, _ expected: String) throws {
        #expect(try built(source).printed == expected)
    }

    @Test(arguments: [
        (1.5, "1.5"), (0, "0"), (-3.25, "-3.25"), (1e20, "1e+20"), (1e-6, "1e-06"), (1.0 / 3, "0.333333"), (123_456_789, "1.23457e+08"),
        (0.0001, "0.0001"), (100_000, "100000"), (1_000_000, "1e+06"), (999_999.7, "1e+06"), (Double.infinity, "inf"), (-1e-100, "-1e-100"),
    ] as [(Double, String)])
    func fractions(_ value: Double, _ expected: String) {
        let real = Descriptor(type: Code.double, bytes: withUnsafeBytes(of: value.bitPattern.littleEndian, Array.init))
        #expect(real.printed == expected)
    }

    @Test func malformedCollections() {
        #expect(Descriptor(type: Code.list, bytes: [1]).printed == "[  ]")
        #expect(Descriptor(type: Code.record, bytes: [1]).printed == "{  }")
    }

    @Test func events() throws {
        var event = Descriptor.event(eventClass: fourCharCode("tstc"), eventID: fourCharCode("tsti"), target: .null, returnID: 1, transactionID: 0, sender: 1)
        let first = fourCharCode("aaaa"), second = fourCharCode("bbbb")
        try event.set(.int32(1), forKey: first)
        try event.set(.int32(2), forKey: second)
        try event.markOptional(second)
        // Only the first parameter is ever marked.
        #expect(event.printed == "'tstc'\\'tsti'{ 'aaaa':1, 'bbbb':2 }")
        try event.markOptional(first)
        try event.setAttribute(.text("s"), forKey: fourCharCode("subj"))
        #expect(event.printed == "'tstc'\\'tsti'{ ~'aaaa':1, 'bbbb':2, &'subj':\"s\" }")
    }
}

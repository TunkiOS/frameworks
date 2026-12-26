import Testing
import OpenGLPrivate

private func format(_ attributes: Int32...) throws(Failure) -> PixelFormat {
    var rest = attributes[...]
    return try PixelFormat { rest.popFirst() ?? 0 }
}

/// What macOS 27.0 gives on Apple silicon.
@Suite struct PixelFormatTests {
    @Test func sizes() throws {
        let plain = try format()
        #expect(try plain.value(of: 8, screen: 0) == 32)
        #expect(try plain.value(of: 11, screen: 0) == 8)
        #expect(try plain.value(of: 12, screen: 0) == 0)
        #expect(try plain.value(of: 99, screen: 0) == 0x1000)
        let full = try format(5, 8, 24, 12, 16, 13, 8)
        #expect(try full.value(of: 5, screen: 0) == 1)
        #expect(try full.value(of: 12, screen: 0) == 32)
        #expect(try full.value(of: 13, screen: 0) == 8)
        #expect(try format(13, 4).value(of: 12, screen: 0) == 32)
        #expect(try format(14, 32).value(of: 14, screen: 0) == 128)
        let float = try format(58, 8, 64)
        #expect(try float.value(of: 8, screen: 0) == 64)
        #expect(try float.value(of: 11, screen: 0) == 16)
    }

    @Test func aValueOfZeroDoesNotEndTheList() throws {
        let value = try format(12, 0, 5)
        #expect(try value.value(of: 5, screen: 0) == 1)
    }

    @Test func samples() throws {
        #expect(try format(55, 1, 56, 8).value(of: 56, screen: 0) == 4)
        #expect(try format(56, 4).value(of: 55, screen: 0) == 0)
    }

    @Test func refused() {
        #expect(throws: Failure.attribute) { try format(9999) }
        #expect(throws: Failure.attribute) { try format(6) }
        #expect(throws: Failure.attribute) { try format(53) }
        #expect(throws: Failure.attribute) { try format(99, 5) }
        #expect(throws: Failure.attribute) { try format(99, 0x3200, 14, 32) }
        #expect(throws: Failure.value) { try format(8, -1) }
        #expect(throws: Failure.display) { try format(84, 0) }
        #expect(throws: Failure.pixelFormat) { try format(70, 5) }
        #expect(throws: Failure.pixelFormat) { try format(73, 70, 0x20400) }
        #expect(throws: Failure.pixelFormat) { try format(13, 32) }
    }

    @Test func describing() throws {
        let core = try format(99, 0x3200, 73)
        #expect(try core.value(of: 99, screen: 0) == 0x3200)
        #expect(try core.value(of: 80, screen: 0) == 0)
        #expect(throws: Failure.value) { try core.value(of: 8, screen: 5) }
        #expect(throws: Failure.attribute) { try core.value(of: 999, screen: 0) }
        let software = try format(70, 0x20400)
        #expect(try software.value(of: 73, screen: 0) == 0)
        #expect(try software.value(of: 75, screen: 0) == 1)
    }

    @Test func renderer() throws {
        #expect(try Renderer.value(of: 73) == 1)
        #expect(throws: Failure.property) { try Renderer.value(of: 999) }
    }
}

@Suite struct ContextValuesTests {
    @Test func parameters() throws {
        var values = ContextValues()
        #expect(try values.parameter(222) == [1])
        try values.setParameter(222, [0])
        #expect(try values.parameter(222) == [0])
        try values.setParameter(224, [1])
        #expect(try values.parameter(224) == [7800])
        try values.setParameter(236, [1])
        #expect(throws: Failure.drawable) { try values.parameter(236) }
        #expect(throws: Failure.enumeration) { try values.parameter(308) }
        #expect(throws: Failure.value) { try values.setParameter(999, [1]) }
    }

    @Test func switches() throws {
        var values = ContextValues()
        #expect(try values.isEnabled(221))
        try values.enable(201, true)
        #expect(try values.isEnabled(201))
        #expect(throws: Failure.enumeration) { try values.isEnabled(999) }
        #expect(throws: Failure.value) { try values.enable(999, true) }
    }

    @Test func options() throws {
        var options = GlobalOptions()
        #expect(try options.value(of: 501) == 5)
        try options.set(501, 9)
        #expect(try options.value(of: 501) == 9)
        try options.set(502, 1)
        #expect(try options.value(of: 502) == 0)
        #expect(throws: Failure.value) { try options.set(501, -1) }
        #expect(throws: Failure.enumeration) { try options.set(500, 1) }
    }
}

@Suite struct TextTests {
    @Test func names() {
        #expect(EngineFunctions.names(for: "glClear") == ["glClear"])
        #expect(EngineFunctions.names(for: "glGenVertexArraysAPPLE") == ["glGenVertexArrays", "glGenVertexArraysAPPLE"])
        #expect(EngineFunctions.names(for: "glBindBufferARB") == ["glBindBufferARB", "glBindBuffer"])
        #expect(EngineFunctions.names(for: "glGetProgramivARB") == ["glGetProgramivARB"])
    }

    @Test func descriptions() {
        #expect(ContextDescription.version(isCore: false, engine: "4.6 Mesa") == "2.1 4.6 Mesa")
        #expect(ContextDescription.extensions(engine: "GL_ARB_vertex_array_object") == "GL_APPLE_vertex_array_object GL_APPLE_fence GL_ARB_vertex_array_object")
        #expect(ContextDescription.extensions(engine: "") == "GL_APPLE_fence")
        #expect(ContextDescription.limit(of: 0x8B4D, isCore: true) == 80)
        #expect(ContextDescription.limit(of: 1, isCore: true) == nil)
    }

    @Test func errors() {
        #expect(ErrorText.ofCGL(10004) == "invalid context")
        #expect(ErrorText.ofCGL(5) == "no such error code")
        #expect(ErrorText.ofGLU(100156) == "need combine callback")
        #expect(ErrorText.ofGLU(100287)?.hasPrefix("duplicate point") == true)
        #expect(ErrorText.ofGLU(99) == nil)
        for code in Int32(100251)...100287 { #expect(ErrorText.ofGLU(code) != nil) }
    }

    @Test func programs() {
        #expect(AssemblyProgram.fitted("!!ARBvp1.0\nMOV a, b;\nEND") == nil)
        #expect(AssemblyProgram.fitted("!!ARBvp1.0\rALIAS o = result.position;\rEND") == "!!ARBvp1.0\nOUTPUT o = result.position;\nEND")
        #expect(AssemblyProgram.fitted("ALIAS a=vertex.color; ALIAS b = a; ALIAS c = program.env[0];") == "ATTRIB a=vertex.color; ALIAS b = a; PARAM c = program.env[0];")
    }
}

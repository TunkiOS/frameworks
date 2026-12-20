import Testing
import SpriteCore
import SpriteGraph
@testable import SpriteKitPrivate

/// The interpreter's expected values come from the OpenGL ES Shading Language 1.00
/// specification (Khronos): operator and built-in definitions, the order of matrix
/// columns, and the rules for constructors and swizzles.
@MainActor @Suite struct ShaderTests {

    // MARK: - Helpers

    private func close(_ a: Float, _ b: Float, _ epsilon: Float = 1e-4) -> Bool { abs(a - b) <= epsilon }

    private func close(_ a: [Float], _ b: [Float], _ epsilon: Float = 1e-4) -> Bool {
        a.count == b.count && zip(a, b).allSatisfy { close($0, $1, epsilon) }
    }

    /// Runs a source for one fragment, with `u_texture` set to `image` when given.
    private func shade(_ source: String, uniforms: [(String, GLSLType, GLSLValue)] = [], attributes: [(String, GLSLType, GLSLValue)] = [],
                       uv: SIMD2<Float> = SIMD2(0.5, 0.5), mix: SIMD4<Float> = SIMD4(1, 1, 1, 1), image: GLSLImage? = nil,
                       extraImages: [GLSLImage?] = [], time: Float = 0, pathLength: Float = 0, spriteSize: SIMD2<Float> = .zero,
                       pathDistance: Float = 0, fragCoord: SIMD4<Float> = SIMD4(0.5, 0.5, 0, 1)) throws -> SIMD4<Float>? {
        let program = try GLSLProgram(source: source, uniforms: uniforms.map { .init(name: $0.0, type: $0.1) },
                                      attributes: attributes.map { .init(name: $0.0, type: $0.1) })
        let machine = GLSLMachine(program: program)
        machine.images = [image] + extraImages
        for (slot, entry) in zip(program.uniformSlots, uniforms) { machine.setInput(slot: slot, entry.2) }
        for (slot, entry) in zip(program.attributeSlots, attributes) { machine.setInput(slot: slot, entry.2) }
        machine.setTime(time, pathLength: pathLength, spriteSize: spriteSize)
        return machine.run(fragCoord: fragCoord, texCoord: uv, colorMix: mix, pathDistance: pathDistance)
    }

    /// The components of an expression, written into `gl_FragColor`.
    private func evaluate(_ expression: String, _ count: Int = 1, prelude: String = "") throws -> [Float] {
        let wrapped: String
        switch count {
        case 1: wrapped = "vec4(\(expression))"
        case 2: wrapped = "vec4(\(expression), 0.0, 0.0)"
        case 3: wrapped = "vec4(\(expression), 0.0)"
        default: wrapped = expression
        }
        let result = try #require(try shade("\(prelude)\nvoid main() { gl_FragColor = \(wrapped); }"))
        return (0..<count).map { result[$0] }
    }

    private func fails(_ source: String) -> GLSLError? {
        do { _ = try GLSLProgram(source: source) } catch { return error as? GLSLError }
        return nil
    }

    // MARK: - Scalars

    @Test func scalarArithmeticFollowsPrecedence() throws {
        #expect(try evaluate("1.0 + 2.0 * 3.0") == [7])
        #expect(try evaluate("(1.0 + 2.0) * 3.0") == [9])
        #expect(try evaluate("10.0 / 4.0") == [2.5])
        #expect(try evaluate("-3.0 - -2.0") == [-1])
        #expect(try evaluate("2.0 * 3.0 - 4.0 / 2.0") == [4])
    }

    @Test func integersDivideAsIntegers() throws {
        #expect(try evaluate("7 / 2") == [3])
        #expect(try evaluate("-7 / 2") == [-3])
        #expect(try evaluate("7 % 3") == [1])
        #expect(try evaluate("float(7) / 2.0") == [3.5])
        #expect(try evaluate("7 / 0") == [0])
    }

    @Test func conversionsTruncateAndWiden() throws {
        #expect(try evaluate("float(int(2.9))") == [2])
        #expect(try evaluate("float(int(-2.9))") == [-2])
        #expect(try evaluate("float(true)") == [1])
        #expect(try evaluate("float(false)") == [0])
        #expect(try evaluate("float(0.5 > 0.25)") == [1])
        #expect(try evaluate("0.0", prelude: "const float x = 1; ") == [0])
        #expect(try evaluate("x", prelude: "float x = 2;") == [2])
    }

    @Test func comparisonsAndLogic() throws {
        #expect(try evaluate("float(1.0 < 2.0 && 2.0 <= 2.0)") == [1])
        #expect(try evaluate("float(1.0 > 2.0 || 3.0 >= 4.0)") == [0])
        #expect(try evaluate("float(!(1.0 == 1.0))") == [0])
        #expect(try evaluate("float(true ^^ false)") == [1])
        #expect(try evaluate("float(true ^^ true)") == [0])
        #expect(try evaluate("float(vec2(1.0, 2.0) == vec2(1.0, 2.0))") == [1])
        #expect(try evaluate("float(vec2(1.0, 2.0) != vec2(1.0, 3.0))") == [1])
        #expect(try evaluate("1.0 > 0.5 ? 3.0 : 4.0") == [3])
        #expect(try evaluate("1.0 < 0.5 ? 3.0 : 4.0") == [4])
    }

    @Test func logicalOperatorsShortCircuit() throws {
        // The right side would be a type error if it ran.
        let source = "void main() { gl_FragColor = vec4(float(false && (vec2(1.0) == 1.0))); }"
        let machine = GLSLMachine(program: try GLSLProgram(source: source))
        _ = machine.run(fragCoord: .zero, texCoord: .zero, colorMix: .zero, pathDistance: 0)
        #expect(!machine.faulted)
    }

    // MARK: - Vectors and matrices

    @Test func vectorsBroadcastScalars() throws {
        #expect(try evaluate("vec2(1.0, 2.0) * 2.0", 2) == [2, 4])
        #expect(try evaluate("1.0 - vec2(0.25)", 2) == [0.75, 0.75])
        #expect(try evaluate("vec3(1.0, 2.0, 3.0) + vec3(10.0)", 3) == [11, 12, 13])
        #expect(try evaluate("vec4(1.0, 2.0, 3.0, 4.0) / vec4(2.0)", 4) == [0.5, 1, 1.5, 2])
        #expect(try evaluate("vec2(6.0, 8.0) / 2", 2) == [3, 4])
    }

    @Test func constructorsTakeComponentsFromEveryArgument() throws {
        #expect(try evaluate("vec4(vec2(1.0, 2.0), 3.0, 4.0)", 4) == [1, 2, 3, 4])
        #expect(try evaluate("vec4(1.0, vec2(2.0, 3.0), 4.0)", 4) == [1, 2, 3, 4])
        #expect(try evaluate("vec3(vec4(1.0, 2.0, 3.0, 4.0))", 3) == [1, 2, 3])
        #expect(try evaluate("vec4(0.5)", 4) == [0.5, 0.5, 0.5, 0.5])
        #expect(try evaluate("vec4(vec3(1.0, 2.0, 3.0), 4)", 4) == [1, 2, 3, 4])
    }

    @Test func swizzlesReadInAnyOrderAndSet() throws {
        let prelude = "vec4 c = vec4(1.0, 2.0, 3.0, 4.0);"
        #expect(try evaluate("c.wzyx", 4, prelude: prelude) == [4, 3, 2, 1])
        #expect(try evaluate("c.rgba", 4, prelude: prelude) == [1, 2, 3, 4])
        #expect(try evaluate("c.stpq", 4, prelude: prelude) == [1, 2, 3, 4])
        #expect(try evaluate("c.xxyy", 4, prelude: prelude) == [1, 1, 2, 2])
        #expect(try evaluate("c.zy", 2, prelude: prelude) == [3, 2])
        #expect(try evaluate("c.w", 1, prelude: prelude) == [4])
        let result = try #require(try shade("""
            void main() {
                vec4 c = vec4(1.0, 2.0, 3.0, 4.0);
                c.xy = vec2(9.0, 8.0);
                c.b += 1.0;
                c.a *= 2.0;
                gl_FragColor = c;
            }
            """))
        #expect(result == SIMD4(9, 8, 4, 8))
    }

    @Test func swizzleWritesSwapComponents() throws {
        let result = try #require(try shade("""
            void main() {
                vec4 c = vec4(1.0, 2.0, 3.0, 4.0);
                c.xy = c.yx;
                gl_FragColor = c;
            }
            """))
        #expect(result == SIMD4(2, 1, 3, 4))
    }

    @Test func fragmentColorCanBeWrittenInParts() throws {
        let result = try #require(try shade("void main() { gl_FragColor.rg = vec2(0.5, 0.25); gl_FragColor.a = 1.0; }"))
        #expect(result == SIMD4(0.5, 0.25, 0, 1))
    }

    @Test func vectorsIndexByComponent() throws {
        #expect(try evaluate("v[2]", 1, prelude: "vec3 v = vec3(5.0, 6.0, 7.0);") == [7])
        let result = try #require(try shade("void main() { vec3 v = vec3(1.0); v[1] = 4.0; gl_FragColor = vec4(v, 1.0); }"))
        #expect(result == SIMD4(1, 4, 1, 1))
    }

    @Test func matricesFillByColumn() throws {
        let prelude = "mat2 m = mat2(1.0, 2.0, 3.0, 4.0);"
        #expect(try evaluate("m * vec2(1.0, 1.0)", 2, prelude: prelude) == [4, 6])
        #expect(try evaluate("vec2(1.0, 1.0) * m", 2, prelude: prelude) == [3, 7])
        #expect(try evaluate("m[1]", 2, prelude: prelude) == [3, 4])
        #expect(try evaluate("m[1][0]", 1, prelude: prelude) == [3])
        #expect(try evaluate("(m * m)[0]", 2, prelude: prelude) == [7, 10])
        #expect(try evaluate("(m * m)[1]", 2, prelude: prelude) == [15, 22])
        #expect(try evaluate("(m * 2.0)[1]", 2, prelude: prelude) == [6, 8])
        #expect(try evaluate("(m + m)[0]", 2, prelude: prelude) == [2, 4])
        #expect(try evaluate("mat2(2.0) * vec2(1.0, 1.0)", 2) == [2, 2])
        #expect(try evaluate("(-m)[0]", 2, prelude: prelude) == [-1, -2])
    }

    @Test func matricesRotateVectors() throws {
        // A quarter turn counterclockwise: columns (cos, sin) and (-sin, cos).
        let result = try evaluate("m * vec2(1.0, 0.0)", 2, prelude: "const float a = 1.5707963; mat2 m = mat2(cos(a), sin(a), -sin(a), cos(a));")
        #expect(close(result, [0, 1], 1e-5))
    }

    @Test func largerMatricesBuildFromSmallerOnes() throws {
        let prelude = "mat3 m = mat3(mat2(2.0, 3.0, 4.0, 5.0));"
        #expect(try evaluate("m[0]", 3, prelude: prelude) == [2, 3, 0])
        #expect(try evaluate("m[1]", 3, prelude: prelude) == [4, 5, 0])
        #expect(try evaluate("m[2]", 3, prelude: prelude) == [0, 0, 1])
        #expect(try evaluate("mat4(3.0) * vec4(1.0, 2.0, 3.0, 4.0)", 4) == [3, 6, 9, 12])
        #expect(try evaluate("transpose(mat2(1.0, 2.0, 3.0, 4.0))[0]", 2) == [1, 3])
    }

    @Test func matrixColumnsAssign() throws {
        let result = try #require(try shade("""
            void main() {
                mat2 m = mat2(1.0);
                m[0] = vec2(5.0, 6.0);
                m[1][1] = 9.0;
                gl_FragColor = vec4(m[0], m[1]);
            }
            """))
        #expect(result == SIMD4(5, 6, 0, 9))
    }

    // MARK: - Statements

    @Test func forLoopsAccumulate() throws {
        let source = "void main() { float sum = 0.0; for (int i = 0; i < 5; i++) { sum += float(i); } gl_FragColor = vec4(sum); }"
        #expect(try shade(source)?.x == 10)
    }

    @Test func breakAndContinueSkipIterations() throws {
        let breaks = "void main() { float s = 0.0; for (int i = 0; i < 10; i++) { if (i == 3) break; s += float(i); } gl_FragColor = vec4(s); }"
        #expect(try shade(breaks)?.x == 3)
        let continues = "void main() { float s = 0.0; for (int i = 0; i < 6; i++) { if (i - (i / 2) * 2 == 1) continue; s += float(i); } gl_FragColor = vec4(s); }"
        #expect(try shade(continues)?.x == 6)
    }

    @Test func nestedLoopsBreakOnlyTheInnerOne() throws {
        let source = """
            void main() {
                float s = 0.0;
                for (int i = 0; i < 3; i++) {
                    for (int j = 0; j < 10; j++) { if (j == 2) break; s += 1.0; }
                }
                gl_FragColor = vec4(s);
            }
            """
        #expect(try shade(source)?.x == 6)
    }

    @Test func whileAndDoWhileLoops() throws {
        #expect(try shade("void main() { float x = 1.0; while (x < 100.0) x *= 2.0; gl_FragColor = vec4(x); }")?.x == 128)
        #expect(try shade("void main() { float x = 200.0; do { x *= 2.0; } while (x < 100.0); gl_FragColor = vec4(x); }")?.x == 400)
    }

    @Test func loopsThatNeverEndStopAtTheirBudget() throws {
        let result = try shade("void main() { gl_FragColor = vec4(0.5); while (true) { gl_FragColor.x += 0.0; } }")
        #expect(result == SIMD4(0.5, 0.5, 0.5, 0.5))
        let long = try shade("void main() { float n = 0.0; for (int i = 0; i < 100000000; i++) { n += 1.0; } gl_FragColor = vec4(n); }")
        #expect(try #require(long).x <= Float(GLSLMachine.stepLimit))
    }

    @Test func ifElseChooses() throws {
        let source = "void main() { float v = u; if (v > 1.0) { gl_FragColor = vec4(1.0); } else if (v > 0.0) { gl_FragColor = vec4(0.5); } else { gl_FragColor = vec4(0.0); } }"
        for (value, expected) in [(2, 1), (1, 0.5), (-1, 0)] as [(Float, Float)] {
            #expect(try shade(source, uniforms: [("u", .float, .float(value))])?.x == expected)
        }
    }

    @Test func discardLeavesNoColor() throws {
        #expect(try shade("void main() { discard; }") == nil)
        let source = "void main() { if (v_tex_coord.x < 0.5) discard; gl_FragColor = vec4(1.0); }"
        #expect(try shade(source, uv: SIMD2(0.25, 0.5)) == nil)
        #expect(try shade(source, uv: SIMD2(0.75, 0.5)) == SIMD4(1, 1, 1, 1))
    }

    @Test func discardInsideACalledFunctionDiscards() throws {
        let source = "void kill() { discard; } void main() { gl_FragColor = vec4(1.0); kill(); gl_FragColor = vec4(0.5); }"
        #expect(try shade(source) == nil)
    }

    @Test func returnLeavesMainEarly() throws {
        #expect(try shade("void main() { gl_FragColor = vec4(1.0); return; gl_FragColor = vec4(0.0); }") == SIMD4(1, 1, 1, 1))
    }

    @Test func declarationsMayShareAType() throws {
        #expect(try shade("void main() { float a = 1.0, b = a + 1.0, c; gl_FragColor = vec4(a, b, c, 1.0); }") == SIMD4(1, 2, 0, 1))
    }

    @Test func incrementsReadBeforeOrAfter() throws {
        let source = "void main() { int i = 1; int a = i++; int b = ++i; int c = i--; gl_FragColor = vec4(float(a), float(b), float(c), float(i)); }"
        #expect(try shade(source) == SIMD4(1, 3, 3, 2))
    }

    @Test func scopesShadow() throws {
        let source = "void main() { float x = 1.0; { float x = 2.0; gl_FragColor.x = x; } gl_FragColor.y = x; }"
        #expect(try shade(source) == SIMD4(2, 1, 0, 0))
    }

    // MARK: - Functions

    @Test func userFunctionsReturnValues() throws {
        let prelude = "float sq(float x) { return x * x; } vec2 twice(vec2 v) { return v * 2.0; }"
        #expect(try evaluate("sq(3.0) + sq(2.0)", prelude: prelude) == [13])
        #expect(try evaluate("twice(vec2(1.0, 2.0))", 2, prelude: prelude) == [2, 4])
        #expect(try evaluate("sq(3)", prelude: prelude) == [9])
    }

    @Test func parametersCopyInAndOut() throws {
        let source = """
            void split(float x, out float a, out float b) { a = x; b = x * 2.0; }
            void bump(inout float x) { x += 1.0; }
            void keep(float x) { x = 100.0; }
            void main() {
                float p, q;
                split(3.0, p, q);
                float r = 5.0;
                bump(r);
                keep(r);
                vec2 v = vec2(1.0, 1.0);
                bump(v.y);
                gl_FragColor = vec4(p, q, r, v.y);
            }
            """
        #expect(try shade(source) == SIMD4(3, 6, 6, 2))
    }

    @Test func overloadsPickByArgumentType() throws {
        let prelude = "float f(float a) { return 1.0; } float f(vec2 a) { return 2.0; } float f(vec2 a, float b) { return 3.0; }"
        #expect(try evaluate("f(0.0)", prelude: prelude) == [1])
        #expect(try evaluate("f(vec2(0.0))", prelude: prelude) == [2])
        #expect(try evaluate("f(vec2(0.0), 1.0)", prelude: prelude) == [3])
    }

    @Test func prototypesMayPrecedeDefinitions() throws {
        let prelude = "float later(float x); float early(float x) { return later(x) + 1.0; } float later(float x) { return x * 10.0; }"
        #expect(try evaluate("early(2.0)", prelude: prelude) == [21])
    }

    @Test func shallowRecursionRunsAndDeepRecursionStops() throws {
        let prelude = "float total(float n) { return n <= 0.0 ? 0.0 : n + total(n - 1.0); }"
        #expect(try evaluate("total(5.0)", prelude: prelude) == [15])
        let deep = try shade("\(prelude) void main() { gl_FragColor = vec4(total(1000.0)); }")
        #expect(deep != nil)
    }

    @Test func globalsInitializeForEachFragment() throws {
        let prelude = "const float scale = 2.0; float counter = 1.0; float bump() { counter += 1.0; return counter; }"
        let program = try GLSLProgram(source: prelude + "void main() { gl_FragColor = vec4(bump() * scale); }")
        let machine = GLSLMachine(program: program)
        for _ in 0..<3 {
            #expect(machine.run(fragCoord: .zero, texCoord: .zero, colorMix: .zero, pathDistance: 0)?.x == 4)
        }
    }

    // MARK: - Built-in functions

    @Test func trigonometryAndExponents() throws {
        let cases: [(String, Float)] = [
            ("sin(0.0)", 0), ("cos(0.0)", 1), ("tan(0.0)", 0), ("sin(1.5707963)", 1), ("asin(1.0)", Float.pi / 2),
            ("acos(1.0)", 0), ("atan(1.0)", Float.pi / 4), ("atan(1.0, 1.0)", Float.pi / 4), ("atan(1.0, -1.0)", 3 * Float.pi / 4),
            ("radians(180.0)", Float.pi), ("degrees(3.1415927)", 180), ("pow(2.0, 10.0)", 1024), ("exp(0.0)", 1),
            ("log(exp(2.0))", 2), ("exp2(3.0)", 8), ("log2(8.0)", 3), ("sqrt(16.0)", 4), ("inversesqrt(4.0)", 0.5),
        ]
        for (expression, expected) in cases {
            #expect(close(try evaluate(expression), [expected], 1e-3), "\(expression)")
        }
    }

    @Test func commonFunctions() throws {
        let cases: [(String, Float)] = [
            ("abs(-2.5)", 2.5), ("sign(-3.0)", -1), ("sign(0.0)", 0), ("sign(4.0)", 1), ("floor(1.7)", 1), ("floor(-1.2)", -2),
            ("ceil(1.2)", 2), ("fract(1.75)", 0.75), ("fract(-0.25)", 0.75), ("mod(5.5, 2.0)", 1.5), ("mod(-1.0, 3.0)", 2),
            ("min(3.0, 2.0)", 2), ("max(3.0, 2.0)", 3), ("clamp(5.0, 0.0, 1.0)", 1), ("clamp(-5.0, 0.0, 1.0)", 0),
            ("clamp(0.25, 0.0, 1.0)", 0.25), ("mix(0.0, 10.0, 0.25)", 2.5), ("step(0.5, 0.7)", 1), ("step(0.5, 0.2)", 0),
            ("step(0.5, 0.5)", 1), ("smoothstep(0.0, 1.0, 0.5)", 0.5), ("smoothstep(0.0, 1.0, 0.25)", 0.15625),
            ("smoothstep(0.0, 1.0, -1.0)", 0), ("smoothstep(0.0, 1.0, 2.0)", 1), ("float(min(2, 1))", 1), ("float(abs(-4))", 4),
            ("float(clamp(7, 0, 5))", 5),
        ]
        for (expression, expected) in cases {
            #expect(close(try evaluate(expression), [expected]), "\(expression)")
        }
    }

    @Test func commonFunctionsWorkComponentWise() throws {
        #expect(try evaluate("mod(vec2(5.0, 6.0), 4.0)", 2) == [1, 2])
        #expect(try evaluate("max(vec3(1.0, 5.0, 3.0), 2.0)", 3) == [2, 5, 3])
        #expect(try evaluate("clamp(vec2(-1.0, 2.0), 0.0, 1.0)", 2) == [0, 1])
        #expect(try evaluate("mix(vec2(0.0), vec2(10.0, 20.0), 0.5)", 2) == [5, 10])
        #expect(try evaluate("mix(vec2(0.0), vec2(10.0, 20.0), vec2(0.5, 0.25))", 2) == [5, 5])
        #expect(try evaluate("floor(vec3(1.5, -0.5, 2.0))", 3) == [1, -1, 2])
        #expect(try evaluate("step(vec2(0.5, 0.2), vec2(0.4, 0.4))", 2) == [0, 1])
        #expect(try evaluate("step(0.5, vec2(0.4, 0.6))", 2) == [0, 1])
        #expect(try evaluate("smoothstep(0.0, 1.0, vec2(0.0, 1.0))", 2) == [0, 1])
        #expect(try evaluate("sin(vec2(0.0))", 2) == [0, 0])
        #expect(try evaluate("abs(vec2(-1.0, 2.0))", 2) == [1, 2])
    }

    @Test func geometricFunctions() throws {
        #expect(try evaluate("length(vec2(3.0, 4.0))") == [5])
        #expect(try evaluate("length(-2.0)") == [2])
        #expect(try evaluate("distance(vec2(1.0, 1.0), vec2(4.0, 5.0))") == [5])
        #expect(try evaluate("dot(vec3(1.0, 2.0, 3.0), vec3(4.0, 5.0, 6.0))") == [32])
        #expect(try evaluate("cross(vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0))", 3) == [0, 0, 1])
        #expect(try evaluate("cross(vec3(0.0, 1.0, 0.0), vec3(1.0, 0.0, 0.0))", 3) == [0, 0, -1])
        #expect(try evaluate("normalize(vec2(0.0, 5.0))", 2) == [0, 1])
        #expect(close(try evaluate("length(normalize(vec3(1.0, 2.0, 3.0)))"), [1]))
        #expect(try evaluate("reflect(vec2(1.0, -1.0), vec2(0.0, 1.0))", 2) == [1, 1])
        #expect(try evaluate("refract(vec2(0.0, -1.0), vec2(0.0, 1.0), 1.0)", 2) == [0, -1])
        #expect(try evaluate("faceforward(vec2(0.0, 1.0), vec2(0.0, 1.0), vec2(0.0, 1.0))", 2) == [0, -1])
        #expect(try evaluate("matrixCompMult(mat2(1.0, 2.0, 3.0, 4.0), mat2(2.0))[1]", 2) == [0, 8])
    }

    // MARK: - SpriteKit's inputs

    @Test func predefinedInputsReachTheShader() throws {
        let source = """
            void main() {
                gl_FragColor = vec4(v_tex_coord, v_path_distance, u_time);
                gl_FragColor.x += u_path_length * 0.0;
            }
            """
        let result = try #require(try shade(source, uv: SIMD2(0.25, 0.75), time: 3, pathDistance: 7))
        #expect(result == SIMD4(0.25, 0.75, 7, 3))
        let size = try #require(try shade("void main() { gl_FragColor = vec4(u_sprite_size, u_path_length, 1.0); }",
                                          pathLength: 12, spriteSize: SIMD2(32, 16)))
        #expect(size == SIMD4(32, 16, 12, 1))
        let mixed = try #require(try shade("void main() { gl_FragColor = v_color_mix; }", mix: SIMD4(0.1, 0.2, 0.3, 0.4)))
        #expect(mixed == SIMD4(0.1, 0.2, 0.3, 0.4))
        let coord = try #require(try shade("void main() { gl_FragColor = gl_FragCoord; }", fragCoord: SIMD4(3.5, 9.5, 0, 1)))
        #expect(coord == SIMD4(3.5, 9.5, 0, 1))
    }

    @Test func texturesSampleWithYUp() throws {
        // Two columns, one row: red then green.
        let sideBySide = GLSLImage(width: 2, height: 1, pixels: [255, 0, 0, 255, 0, 255, 0, 255])
        let source = "void main() { gl_FragColor = texture2D(u_texture, v_tex_coord); }"
        #expect(try shade(source, uv: SIMD2(0.25, 0.5), image: sideBySide) == SIMD4(1, 0, 0, 1))
        #expect(try shade(source, uv: SIMD2(0.75, 0.5), image: sideBySide) == SIMD4(0, 1, 0, 1))
        // One column, two rows with the top row first: blue above red.
        let stacked = GLSLImage(width: 1, height: 2, pixels: [0, 0, 255, 255, 255, 0, 0, 255])
        #expect(try shade(source, uv: SIMD2(0.5, 0.9), image: stacked) == SIMD4(0, 0, 1, 1))
        #expect(try shade(source, uv: SIMD2(0.5, 0.1), image: stacked) == SIMD4(1, 0, 0, 1))
        // Outside the image the edge repeats; a sprite without a texture is white.
        #expect(try shade(source, uv: SIMD2(-3, 0.5), image: sideBySide) == SIMD4(1, 0, 0, 1))
        #expect(try shade(source, uv: SIMD2(5, 0.5), image: sideBySide) == SIMD4(0, 1, 0, 1))
        #expect(try shade(source) == SIMD4(1, 1, 1, 1))
    }

    @Test func defaultShadingMultipliesTextureByColorMix() throws {
        let image = GLSLImage(width: 1, height: 1, pixels: [128, 64, 0, 128])
        let result = try #require(try shade("void main() { gl_FragColor = SKDefaultShading(); }", mix: SIMD4(0.5, 1, 1, 0.5), image: image))
        #expect(close([result.x, result.y, result.z, result.w], [128.0 / 255 * 0.5, 64.0 / 255, 0, 128.0 / 255 * 0.5]))
        #expect(try shade("void main() { gl_FragColor = SKDefaultShading(); }", mix: SIMD4(0.1, 0.2, 0.3, 0.4)) == SIMD4(0.1, 0.2, 0.3, 0.4))
        let tinted = try #require(try shade("void main() { vec4 c = SKDefaultShading(); gl_FragColor = vec4(c.rgb * 0.5, c.a); }"))
        #expect(tinted == SIMD4(0.5, 0.5, 0.5, 1))
    }

    @Test func aSourceMayDefineItsOwnDefaultShading() throws {
        let source = "vec4 SKDefaultShading() { return vec4(0.25); } void main() { gl_FragColor = SKDefaultShading(); }"
        #expect(try shade(source) == SIMD4(0.25, 0.25, 0.25, 0.25))
    }

    @Test func uniformsAndAttributesNeedNoDeclaration() throws {
        let source = "void main() { gl_FragColor = tint * level + vec4(m * vec2(1.0, 1.0), 0.0, 0.0) + vec4(a_extra); }"
        let result = try #require(try shade(source,
            uniforms: [("tint", .vec4, .vector(4, SIMD4(1, 0, 0, 1))), ("level", .float, .float(0.5)),
                       ("m", .mat2, .matrix(2, { var m = GLSLMatrix(); m[0] = SIMD4(1, 2, 0, 0); m[1] = SIMD4(3, 4, 0, 0); return m }()))],
            attributes: [("a_extra", .float, .float(0.25))]))
        #expect(result == SIMD4(4.75, 6.25, 0.25, 0.75))
    }

    @Test func aSourceMayDeclareTheInputsAgain() throws {
        let source = """
            uniform vec4 tint;
            uniform sampler2D u_texture;
            varying vec2 v_tex_coord;
            varying vec4 v_color_mix;
            uniform float u_time;
            attribute float a_extra;
            uniform float own;
            void main() { gl_FragColor = tint * (a_extra + u_time + own + v_tex_coord.x); }
            """
        let result = try #require(try shade(source, uniforms: [("tint", .vec4, .vector(4, SIMD4(1, 1, 1, 1)))],
                                            attributes: [("a_extra", .float, .float(0.25))], uv: SIMD2(0.5, 0), time: 1))
        // `own` is declared by the source alone, so it is zero.
        #expect(result == SIMD4(repeating: 1.75))
    }

    @Test func textureUniformsSampleTheirOwnUnit() throws {
        let other = GLSLImage(width: 1, height: 1, pixels: [0, 255, 0, 255])
        let source = "void main() { gl_FragColor = texture2D(u_other, v_tex_coord) + texture2D(u_texture, v_tex_coord) * 0.5; }"
        let own = GLSLImage(width: 1, height: 1, pixels: [255, 0, 0, 255])
        let result = try #require(try shade(source, uniforms: [("u_other", .sampler2D, .sampler(1))], image: own, extraImages: [other]))
        #expect(result == SIMD4(0.5, 1, 0, 1.5))
    }

    // MARK: - Source handling

    @Test func commentsAndDirectivesAreRead() throws {
        let source = """
            #version 120
            // a comment with a "quote
            #define RADIUS 0.25
            #define HALF (RADIUS * 2.0)
            /* a block
               comment */
            #ifdef GL_ES
            precision mediump float;
            #endif
            #ifndef UNDEFINED
            #define PICKED 1.0
            #else
            #define PICKED 2.0
            #endif
            #if 0
            this is skipped
            #elif 1
            #define BRANCH 3.0
            #else
            #define BRANCH 4.0
            #endif
            void main() { gl_FragColor = vec4(RADIUS, HALF, PICKED, BRANCH); }
            """
        #expect(try shade(source) == SIMD4(0.25, 0.5, 1, 3))
    }

    @Test func numbersComeInEveryForm() throws {
        #expect(try evaluate("1.", 1) == [1])
        #expect(try evaluate(".5", 1) == [0.5])
        #expect(try evaluate("1e2", 1) == [100])
        #expect(try evaluate("2.5e-1", 1) == [0.25])
        #expect(try evaluate("float(0x10)", 1) == [16])
    }

    @Test func precisionQualifiersAreAccepted() throws {
        let source = "void main() { lowp float a = 0.5; mediump vec2 b = vec2(a); highp vec4 c = vec4(b, 0.0, 1.0); gl_FragColor = c; }"
        #expect(try shade(source) == SIMD4(0.5, 0.5, 0, 1))
        let withParameter = "float f(highp float x) { return x; } void main() { gl_FragColor = vec4(f(0.5)); }"
        #expect(try shade(withParameter)?.x == 0.5)
    }

    @Test func sourcesThatDoNotParseAreRejectedWithTheirLine() throws {
        #expect(fails("void other() {}") != nil)
        #expect(fails("void main() { gl_FragColor = vec4(1.0) }") != nil)
        #expect(fails("void main() { gl_FragColor = vec4(1.0);") != nil)
        #expect(fails("void main() { gl_FragColor = nothing; }") != nil)
        #expect(fails("void main() { gl_FragColor = missing(1.0); }") != nil)
        #expect(fails("void main() { ivec2 a; }") != nil)
        #expect(fails("void main() { float a[2]; }") != nil)
        #expect(fails("void main() { int a = 1 << 2; }") != nil)
        #expect(fails("precision mediump float;\nvoid main() {}") != nil)
        #expect(fails("struct S { float a; };\nvoid main() {}") != nil)
        #expect(fails("void main() { 1.0 = 2.0; }") != nil)
        #expect(fails("void main() { vec2 v; v.k = 1.0; }") != nil)
        #expect(fails("#define F(x) x\nvoid main() {}") != nil)
        #expect(fails("#if 1\nvoid main() {}") != nil)
        #expect(fails("void main() {\n  gl_FragColor = vec4(1.0);\n  nothing();\n}")?.line == 3)
        #expect(fails("void main() {\n\n\n  float x = ;\n}")?.line == 4)
    }

    @Test func aProgramThatTriesToCombineMismatchedTypesFaults() throws {
        let program = try GLSLProgram(source: "void main() { gl_FragColor = vec4(1.0) + mat2(1.0); }")
        let machine = GLSLMachine(program: program)
        _ = machine.run(fragCoord: .zero, texCoord: .zero, colorMix: .zero, pathDistance: 0)
        #expect(machine.faulted)
        let swizzle = GLSLMachine(program: try GLSLProgram(source: "void main() { vec2 v = vec2(1.0); gl_FragColor = vec4(v.z); }"))
        _ = swizzle.run(fragCoord: .zero, texCoord: .zero, colorMix: .zero, pathDistance: 0)
        #expect(swizzle.faulted)
    }

    @Test func programsCanBeRunAgainWithOtherInputs() throws {
        let machine = GLSLMachine(program: try GLSLProgram(source: "void main() { gl_FragColor = vec4(v_tex_coord, 0.0, 1.0); }"))
        #expect(machine.run(fragCoord: .zero, texCoord: SIMD2(0.1, 0.2), colorMix: .zero, pathDistance: 0) == SIMD4(0.1, 0.2, 0, 1))
        #expect(machine.run(fragCoord: .zero, texCoord: SIMD2(0.3, 0.4), colorMix: .zero, pathDistance: 0) == SIMD4(0.3, 0.4, 0, 1))
    }

    // MARK: - Drawing with the software renderer

    private func render(_ source: String, uniforms: [ShaderUniform] = [], attributes: [ShaderProgram.Declaration] = [],
                        size: Float = 8, prepare: (Sprite) -> Void = { _ in }, time: Double = 0) throws -> PixelBuffer {
        do {
            let scene = Scene(size: Vector2(size, size))
            scene.backgroundColor = Color(red: 0, green: 0, blue: 1)
            let sprite = Sprite(color: Color(red: 1, green: 0, blue: 0), size: Vector2(size, size))
            sprite.position = Vector2(size / 2, size / 2)
            sprite.shader = Shader(source: source, uniforms: uniforms, attributes: attributes)
            prepare(sprite)
            scene.addChild(sprite)
            let renderer = SoftwareRenderer(width: Int(size), height: Int(size))
            let presenter = ScenePresenter(backend: renderer)
            presenter.presentScene(scene)
            try presenter.renderFrame(atTime: 0)
            if time > 0 { try presenter.renderFrame(atTime: time) }
            return renderer.image
        }
    }

    @Test func aSpriteDrawsWithItsShader() throws {
        let image = try render("void main() { gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0); }")
        for (x, y) in [(0, 0), (4, 4), (7, 7)] {
            #expect(image[x, y].green > 0.99 && image[x, y].red < 0.01 && image[x, y].blue < 0.01)
        }
    }

    @Test func gradientsRunWithTextureCoordinatesUp() throws {
        let image = try render("void main() { gl_FragColor = vec4(v_tex_coord.x, v_tex_coord.y, 0.0, 1.0); }")
        // Pixel rows run down, texture coordinates up; each pixel is sampled at its center.
        #expect(abs(image[0, 0].red - 0.0625) < 0.02 && abs(image[0, 0].green - 0.9375) < 0.02)
        #expect(abs(image[7, 7].red - 0.9375) < 0.02 && abs(image[7, 7].green - 0.0625) < 0.02)
        #expect(abs(image[3, 4].red - 0.4375) < 0.02 && abs(image[3, 4].green - 0.4375) < 0.02)
    }

    @Test func shadersAreFreeOfTheSpritesOwnColor() throws {
        // A custom shader writes the final color, so the sprite's red is only visible through v_color_mix.
        let plain = try render("void main() { gl_FragColor = vec4(0.25, 0.25, 0.25, 1.0); }")
        #expect(abs(plain[2, 2].red - 0.25) < 0.01 && abs(plain[2, 2].blue - 0.25) < 0.01)
        let mixed = try render("void main() { gl_FragColor = v_color_mix; }")
        #expect(mixed[2, 2].red > 0.99 && mixed[2, 2].blue < 0.01)
        let standard = try render("void main() { gl_FragColor = SKDefaultShading(); }")
        #expect(standard[2, 2].red > 0.99 && standard[2, 2].green < 0.01)
    }

    @Test func discardedPixelsShowWhatIsBehind() throws {
        let image = try render("void main() { if (v_tex_coord.x < 0.5) discard; gl_FragColor = vec4(0.0, 1.0, 0.0, 1.0); }")
        #expect(image[1, 3].blue > 0.99 && image[1, 3].green < 0.01)
        #expect(image[6, 3].green > 0.99)
    }

    @Test func translucentShaderOutputBlendsOverTheBackground() throws {
        let image = try render("void main() { gl_FragColor = vec4(0.5, 0.0, 0.0, 0.5); }")
        #expect(abs(image[4, 4].red - 0.5) < 0.01 && abs(image[4, 4].blue - 0.5) < 0.01)
    }

    @Test func uniformsAndTimeReachTheShader() throws {
        let uniform = ShaderUniform(name: "tint", value: .vector4(SIMD4(0, 1, 1, 1)))
        let image = try render("void main() { gl_FragColor = tint * fract(u_time); }", uniforms: [uniform], time: 2.25)
        #expect(abs(image[4, 4].green - 0.25) < 0.01 && image[4, 4].red < 0.01)
        let sized = try render("void main() { gl_FragColor = vec4(u_sprite_size.x / 16.0, u_sprite_size.y / 16.0, 0.0, 1.0); }", size: 8)
        #expect(abs(sized[4, 4].red - 0.5) < 0.01)
    }

    @Test func attributesReachTheShaderPerSprite() throws {
        let image = try render("void main() { gl_FragColor = vec4(a_level, 0.0, 0.0, 1.0); }",
                               attributes: [.init(name: "a_level", type: .float)],
                               prepare: { $0.setValue(.float(0.5), forAttribute: "a_level") })
        #expect(abs(image[4, 4].red - 0.5) < 0.01)
    }

    @Test func shadersSampleTheSpritesTexture() throws {
        var pixels = PixelBuffer(width: 2, height: 1)
        pixels[0, 0] = Color(red: 1, green: 0, blue: 0)
        pixels[1, 0] = Color(red: 0, green: 1, blue: 0)
        let texture = TextureStore.shared.register(pixels)
        let image = try render("void main() { vec4 c = texture2D(u_texture, v_tex_coord); gl_FragColor = vec4(c.g, c.r, 0.0, c.a); }",
                               prepare: { $0.texture = texture })
        #expect(image[1, 4].green > 0.99 && image[1, 4].red < 0.01)
        #expect(image[6, 4].red > 0.99 && image[6, 4].green < 0.01)
    }

    @Test func aShaderThatDoesNotParseDrawsAsTheStandardShader() throws {
        for source in ["void main() { gl_FragColor = ", "precision mediump float; void main() { gl_FragColor = vec4(0.0); }", ""] {
            let image = try render(source)
            #expect(image[4, 4].red > 0.99 && image[4, 4].green < 0.01, "\(source)")
        }
    }

    @Test func aShaderThatBreaksTheLanguageFallsBackToStandardShading() throws {
        let image = try render("void main() { gl_FragColor = vec4(1.0) + mat2(1.0); }")
        #expect(image[4, 4].red > 0.99 && image[4, 4].green < 0.01)
    }

    @Test func shaderMathThatYieldsNaNDoesNotCrash() throws {
        let image = try render("void main() { gl_FragColor = vec4(normalize(vec2(0.0)), sqrt(-1.0), 1.0); }")
        #expect(image[4, 4].alpha > 0.99)
    }

    @Test func theCacheKeepsOneProgramForEachSource() throws {
        let cache = CustomShaderCache()
        let program = ShaderProgram(source: "void main() { gl_FragColor = vec4(1.0); }")
        let shading = CustomShading(program: program)
        let first = cache.prepare(shading, source: nil, spriteSize: .one, resolve: { _ in nil })
        let second = cache.prepare(CustomShading(program: ShaderProgram(source: program.source)), source: nil, spriteSize: .one, resolve: { _ in nil })
        #expect(first != nil && second != nil)
        let bad = cache.prepare(CustomShading(program: ShaderProgram(source: "void main( {")), source: nil, spriteSize: .one, resolve: { _ in nil })
        #expect(bad == nil)
        #expect(cache.lastError != nil)
    }
}

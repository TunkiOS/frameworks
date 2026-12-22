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
        #expect(fails("void main() { int a = 1 <<; }") != nil)
        #expect(fails("precision mediump float;\nvoid main() {}") != nil)
        #expect(fails("void main() { float a[3] = float[2](1.0, 2.0); }") != nil)
        #expect(fails("#define F(x) x\n#define G F(1.0, 2.0)\nvoid main() { float a = G; }") != nil)
        #expect(fails("void main() { 1.0 = 2.0; }") != nil)
        #expect(fails("void main() { vec2 v; v.k = 1.0; }") != nil)
        #expect(fails("#define F(x) x\nvoid main() { float a = F(1.0, 2.0); }") != nil)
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

    // MARK: - Arrays

    /// Whether running the source breaks a rule of the language.
    private func faults(_ source: String) throws -> Bool {
        let machine = GLSLMachine(program: try GLSLProgram(source: source))
        _ = machine.run(fragCoord: .zero, texCoord: .zero, colorMix: .zero, pathDistance: 0)
        return machine.faulted
    }

    @Test func arraysAreIndexedAndStartAsZero() throws {
        let source = """
            void main() {
                float a[3];
                float before = a[1];
                a[0] = 1.0; a[1] = 2.0; a[2] = 4.0;
                gl_FragColor = vec4(a[0] + a[1] + a[2], before, a[1] * a[2], a[2]);
            }
            """
        #expect(try shade(source) == SIMD4(7, 0, 8, 4))
    }

    @Test func arraysTakeAnyElementType() throws {
        let source = """
            void main() {
                vec2 p[2];
                p[1] = vec2(3.0, 4.0);
                p[0].x = 1.0;
                p[0].y += 2.0;
                int i[2];
                i[1] = 5;
                i[1] += 2;
                bool b[2];
                b[1] = true;
                mat2 m[2];
                m[1] = mat2(2.0);
                gl_FragColor = vec4(p[0].y + p[1].x, p[1].y, float(i[1]), b[1] && !b[0] ? m[1][1][1] : -1.0);
            }
            """
        #expect(try shade(source) == SIMD4(5, 4, 7, 2))
    }

    @Test func arraysAreIndexedByVariablesAndLoops() throws {
        let source = """
            void main() {
                float a[4];
                for (int i = 0; i < 4; i++) { a[i] = float(i) * 2.0; }
                float sum = 0.0;
                for (int j = 0; j < 4; ++j) sum += a[j];
                int k = 1;
                a[k + 1] = 10.0;
                gl_FragColor = vec4(sum, a[2], a[k], a[3]);
            }
            """
        #expect(try shade(source) == SIMD4(12, 10, 2, 6))
    }

    @Test func arraySizesAreConstantIntegers() throws {
        let source = """
            #define COUNT 2
            const int BASE = 1;
            void main() {
                const int local = 1 + BASE;
                float a[COUNT];
                float b[BASE + 2];
                float c[local];
                float d[COUNT * 2 - 1];
                a[1] = 1.0; b[2] = 2.0; c[1] = 3.0; d[2] = 4.0;
                gl_FragColor = vec4(a[1], b[2], c[1], d[2]);
            }
            """
        #expect(try shade(source) == SIMD4(1, 2, 3, 4))
    }

    @Test func globalArraysKeepTheirValuesAcrossFunctions() throws {
        let source = """
            float table[3];
            void fill() { table[0] = 1.0; table[1] = 2.0; table[2] = 3.0; }
            void main() { fill(); gl_FragColor = vec4(table[0], table[1], table[2], 0.0); }
            """
        #expect(try shade(source) == SIMD4(1, 2, 3, 0))
    }

    @Test func arraysPassToFunctionsByValue() throws {
        let source = """
            float total(float a[3]) { return a[0] + a[1] + a[2]; }
            float change(float a[3]) { a[0] = 100.0; return a[0]; }
            void fill(out float a[3]) { a[0] = 7.0; a[2] = 9.0; }
            void main() {
                float a[3];
                a[0] = 1.0; a[1] = 2.0; a[2] = 3.0;
                float changed = change(a);
                float sum = total(a);
                float b[3];
                fill(b);
                gl_FragColor = vec4(sum, changed, b[0], b[2]);
            }
            """
        #expect(try shade(source) == SIMD4(6, 100, 7, 9))
    }

    @Test func arrayUniformsAreSetByTheCaller() throws {
        let weights = GLSLValue.array([.float(0.5), .float(0.25), .float(0.125)])
        let source = "uniform float u_weights[3];\nvoid main() { gl_FragColor = vec4(u_weights[0], u_weights[1], u_weights[2], 1.0); }"
        let result = try shade(source, uniforms: [("u_weights", .array(.float, 3), weights)])
        #expect(result == SIMD4(0.5, 0.25, 0.125, 1))
        // The caller needs no declaration in the source either, and integers widen.
        let undeclared = try shade("void main() { gl_FragColor = vec4(u_ints[0], u_ints[1], 0.0, 1.0); }",
                                   uniforms: [("u_ints", .array(.float, 2), .array([.int(2), .int(3)]))])
        #expect(undeclared == SIMD4(2, 3, 0, 1))
        let colors = GLSLValue.array([.vector(4, SIMD4(1, 0, 0, 1)), .vector(4, SIMD4(0, 1, 0, 1))])
        let picked = try shade("uniform vec4 u_colors[2];\nvoid main() { gl_FragColor = u_colors[1] + u_colors[0] * 0.5; }",
                               uniforms: [("u_colors", .array(.vec4, 2), colors)])
        #expect(picked == SIMD4(0.5, 1, 0, 1.5))
    }

    @Test func arrayIndexesOutOfRangeAreNotMistakenForElements() throws {
        // Reading past the end gives the last element; writing past it breaks the program.
        #expect(try shade("void main() { float a[2]; a[1] = 3.0; gl_FragColor = vec4(a[5]); }") == SIMD4(repeating: 3))
        #expect(try shade("void main() { float a[2]; a[-1] = 3.0; a[0] = 1.0; gl_FragColor = vec4(a[0]); }")?.x == 1)
        #expect(try faults("void main() { float a[2]; a[2] = 3.0; gl_FragColor = vec4(a[0]); }"))
        #expect(try faults("void main() { float a[2]; gl_FragColor = vec4(a[1.0]); }"))
        #expect(try faults("void main() { float a[2]; a[0] = vec2(1.0); gl_FragColor = vec4(a[0]); }"))
    }

    @Test func arrayDeclarationsAreChecked() throws {
        #expect(fails("void main() { float a[0]; }") != nil)
        #expect(fails("void main() { float a[-1]; }") != nil)
        #expect(fails("void main() { int n = 2; float a[n]; }") != nil)
        #expect(fails("void main() { float a[]; }") != nil)
        #expect(fails("void main() { float a[2][0]; }") != nil)
        #expect(fails("void main() { float a[2][]; }") != nil)
        #expect(fails("void main() { float a[][2]; }") != nil)
        #expect(fails("void main() { float a[2] = 1.0; }") != nil)
        #expect(fails("float a[2] = 1.0;\nvoid main() {}") != nil)
        #expect(fails("void main() { float a[99999]; }") != nil)
        #expect(fails("void main() { float a[2.0]; }") != nil)
    }

    // MARK: - Arrays of arrays (OpenGL ES Shading Language 3.10, section 4.1.9)

    @Test func arraysOfArraysNestWithTheFirstSizeOutermost() throws {
        let source = """
            void main() {
                float a[2][3];
                a[1][2] = 5.0;
                a[0][1] = 2.0;
                float[3] row = a[1];
                gl_FragColor = vec4(a[1][2], a[0][1], row[2], a[0][0]);
            }
            """
        #expect(try shade(source) == SIMD4(5, 2, 5, 0))
    }

    @Test func arraysOfArraysTakeTheirSizesFromTypeAndDeclarator() throws {
        // `float[3] b[2]` is two arrays of three, the same type as `float b[2][3]`.
        let source = """
            float sum(float m[2][3]) { float t = 0.0; for (int i = 0; i < 2; i++) { for (int j = 0; j < 3; j++) { t += m[i][j]; } } return t; }
            void main() {
                float[3] b[2];
                b[0] = float[3](1.0, 2.0, 3.0);
                b[1] = float[3](4.0, 5.0, 6.0);
                float[2][3] c = b;
                gl_FragColor = vec4(sum(b), sum(c), c[1][0], 1.0);
            }
            """
        #expect(try shade(source) == SIMD4(21, 21, 4, 1))
    }

    @Test func arraysOfArraysAreBuiltByConstructorsAndLists() throws {
        let source = """
            const float grid[2][2] = float[2][2](float[2](1.0, 2.0), float[2](3.0, 4.0));
            void main() {
                vec2 pairs[][2] = { { vec2(1.0), vec2(2.0) }, { vec2(3.0), vec2(4.0) }, { vec2(5.0), vec2(6.0) } };
                float copy[2][2] = grid;
                copy[0][0] = 9.0;
                gl_FragColor = vec4(grid[0][0], copy[0][0], grid[1][1], pairs[2][1].y);
            }
            """
        #expect(try shade(source) == SIMD4(1, 9, 4, 6))
        #expect(fails("void main() { float a[2][2] = float[2][3](float[3](1.0, 2.0, 3.0), float[3](1.0, 2.0, 3.0)); }") != nil)
    }

    @Test func arraysOfArraysAreMembersAndCompare() throws {
        let source = """
            struct Board { int cells[2][2]; };
            void main() {
                Board b;
                b.cells[1][0] = 7;
                Board c = b;
                gl_FragColor = vec4(float(b.cells[1][0]), float(c == b), float(c.cells[0] == b.cells[0]), 1.0);
            }
            """
        #expect(try shade(source) == SIMD4(7, 1, 1, 1))
    }

    // MARK: - Bit operations (OpenGL ES Shading Language 3.00, section 5.9)

    @Test func bitOperatorsWorkOnIntegers() throws {
        #expect(try evaluate("float(6 & 3)") == [2])
        #expect(try evaluate("float(6 | 3)") == [7])
        #expect(try evaluate("float(6 ^ 3)") == [5])
        #expect(try evaluate("float(~0)") == [-1])
        #expect(try evaluate("float(~5)") == [-6])
        #expect(try evaluate("float(1 << 4)") == [16])
        #expect(try evaluate("float(-16 >> 2)") == [-4])
        #expect(try evaluate("float(1 << 31)") == [-2147483648])
        #expect(try evaluate("float(1 << 32)") == [0])
        #expect(try evaluate("float(-1 >> 40)") == [-1])
    }

    @Test func bitOperatorsBindAsTheOperatorTableSays() throws {
        // Shifts below additive, above relational; `&` above `^` above `|`, all below equality.
        #expect(try evaluate("float(1 << 1 + 1)") == [4])
        #expect(try evaluate("float(1 << 2 < 5)") == [1])
        #expect(try evaluate("float(1 | 2 ^ 3 & 1)") == [3])
        #expect(try evaluate("float((6 & 3) == 2)") == [1])
        #expect(try evaluate("float(true && (5 & 1) == 1)") == [1])
    }

    @Test func bitOperatorsWorkLaneByLaneOnIntegerVectors() throws {
        #expect(try evaluate("vec2(ivec2(6, 5) & ivec2(3, 1))", 2) == [2, 1])
        #expect(try evaluate("vec2(ivec2(6, 5) | 8)", 2) == [14, 13])
        #expect(try evaluate("vec2(1 ^ ivec2(1, 2))", 2) == [0, 3])
        #expect(try evaluate("vec3(~ivec3(0, 1, -1))", 3) == [-1, -2, 0])
        #expect(try evaluate("vec2(ivec2(1, 2) << 2)", 2) == [4, 8])
        #expect(try evaluate("vec2(ivec2(16, 16) >> ivec2(1, 3))", 2) == [8, 2])
    }

    @Test func bitOperatorsAssign() throws {
        let source = "void main() { int a = 6; a &= 3; a |= 8; a ^= 1; a <<= 2; a >>= 1; ivec2 v = ivec2(1); v <<= ivec2(1, 2); gl_FragColor = vec4(float(a), float(v.x), float(v.y), 1.0); }"
        // 6 & 3 = 2, | 8 = 10, ^ 1 = 11, << 2 = 44, >> 1 = 22.
        #expect(try shade(source) == SIMD4(22, 2, 4, 1))
    }

    @Test func bitOperatorsRefuseOtherTypes() throws {
        #expect(try faults("void main() { gl_FragColor = vec4(1.0 & 2.0); }"))
        #expect(try faults("void main() { bool b = true | false; }"))
        #expect(try faults("void main() { int a = 1 << ivec2(1); }"))
        #expect(try faults("void main() { ivec3 a = ivec3(1) & ivec2(1); }"))
        #expect(try faults("void main() { float f = ~1.0; }"))
        // `==` binds tighter than `&`, leaving an integer and a boolean.
        #expect(try faults("void main() { int a = 6 & 3 == 3; }"))
    }

    @Test func bitOperatorsMakeConstantSizes() throws {
        #expect(try shade("const int n = 1 << 2; void main() { float a[n | 1]; a[4] = 1.0; gl_FragColor = vec4(a[4]); }") == SIMD4(repeating: 1))
    }

    @Test func conditionsOfIfDirectivesTakeBitOperators() throws {
        let source = """
            #if (6 & 3) == 2 && (1 << 3) == 8 && (5 ^ 1) == 4 && (~0) == -1 && (2 | 1) == 3 && (16 >> 2) == 4
            #define VALUE 1.0
            #else
            #define VALUE 0.0
            #endif
            void main() { gl_FragColor = vec4(VALUE); }
            """
        #expect(try shade(source) == SIMD4(repeating: 1))
        #expect(try shade("#if 1 | 2 == 2\n#define V 1.0\n#else\n#define V 0.0\n#endif\nvoid main() { gl_FragColor = vec4(V); }") == SIMD4(repeating: 1))
    }

    @Test func arraysDeclareIndexAndAssign() throws {
        let source = """
            float total(float a[3]) { return a[0] + a[1] + a[2]; }
            void main() {
                float a[3];
                a[0] = 1.0; a[1] = 2.0; a[2] = 4.0;
                int i = 1;
                a[i] += 10.0;
                a[i + 1]++;
                gl_FragColor = vec4(a[0], a[1], a[2], total(a));
            }
            """
        #expect(try shade(source) == SIMD4(1, 12, 5, 18))
    }

    @Test func arraysStartAsZeroAndConstructFromElements() throws {
        #expect(try evaluate("a[1]", prelude: "float a[2];") == [0])
        let source = """
            const int N = 2 + 1;
            const float table[N] = float[N](0.5, 1.5, 2.5);
            void main() {
                vec2 points[2] = vec2[2](vec2(1.0, 2.0), vec2(3.0, 4.0));
                int inferred[] = int[](7, 8, 9, 10);
                float braces[2] = {1.0, 2.0};
                gl_FragColor = vec4(table[N - 1] + points[1].y, float(inferred[3]), braces[1], points[0].x);
            }
            """
        #expect(try shade(source) == SIMD4(6.5, 10, 2, 1))
    }

    @Test func arraysCopyOnAssignmentAndPassing() throws {
        let source = """
            void bump(inout float a[2]) { a[0] += 1.0; }
            float first(float a[2]) { a[0] = 99.0; return a[0]; }
            void main() {
                float a[2] = float[2](1.0, 2.0);
                float b[2] = a;
                b[1] = 5.0;
                float f = first(a);
                bump(a);
                gl_FragColor = vec4(a[0], a[1], b[1], f);
            }
            """
        #expect(try shade(source) == SIMD4(2, 2, 5, 99))
    }

    @Test func arrayReturnsAndLoops() throws {
        let source = """
            float[3] make() { return float[3](1.0, 2.0, 3.0); }
            void main() {
                float a[3] = make();
                float sum = 0.0;
                for (int i = 0; i < 3; i++) { sum += a[i] * float(i); }
                gl_FragColor = vec4(sum, a[2], 0.0, 1.0);
            }
            """
        #expect(try shade(source) == SIMD4(8, 3, 0, 1))
    }

    @Test func arraysOfVectorsAssignComponents() throws {
        let source = """
            void main() {
                vec3 c[2];
                c[1].xy = vec2(0.25, 0.5);
                c[1].z = 0.75;
                c[0] = c[1].zyx;
                gl_FragColor = vec4(c[0].x, c[0].y, c[1].x, c[1].z);
            }
            """
        #expect(try shade(source) == SIMD4(0.75, 0.5, 0.25, 0.75))
    }

    @Test func uniformArraysTakeTheirValuesFromTheCaller() throws {
        let type = GLSLType.array(.float, 3)
        let weights = GLSLValue.array([.float(0.25), .float(0.5), .float(2)])
        let source = "uniform float weights[3]; void main() { gl_FragColor = vec4(weights[0], weights[1], weights[2], 1.0); }"
        #expect(try shade(source, uniforms: [("weights", type, weights)]) == SIMD4(0.25, 0.5, 2, 1))
        // Declared by the caller only, an array is still reachable by name.
        #expect(try shade("void main() { gl_FragColor = vec4(weights[2]); }", uniforms: [("weights", type, weights)])?.x == 2)
        // Never set, a uniform array is zero.
        #expect(try shade(source)?.z == 0)
    }

    @Test func indexingOutOfRangeStaysInTheArray() throws {
        #expect(try shade("float a[2] = float[2](1.0, 2.0); void main() { int i = 5; gl_FragColor = vec4(a[i], a[-1], 0.0, 1.0); }") == SIMD4(2, 1, 0, 1))
    }

    @Test func arrayInitializersAreChecked() throws {
        #expect(fails("void main() { float a[2] = vec2(1.0); }") != nil)
        #expect(fails("void main() { float a[2] = {1.0}; }") != nil)
        #expect(fails("void main() { float a[2] = {1.0, 2.0, 3.0}; }") != nil)
        #expect(fails("void main() { float a[2] = int[2](1, 2); }") != nil)
        #expect(fails("void main() { float a[] = 1.0; }") != nil)
        #expect(fails("void main() { float a[] = {}; }") != nil)
        #expect(fails("void main() { float x = {1.0}; }") != nil)
        #expect(fails("void main() { float a[2] = float[3](1.0, 2.0); }") != nil)
        #expect(fails("struct S { float a; vec2 b; };\nvoid main() { S s = {1.0}; }") != nil)
        #expect(fails("struct S { float a; };\nvoid main() { S s = {1.0, 2.0}; }") != nil)
        #expect(try faults("void main() { float b[3]; float a[2] = b; }"))
        #expect(try faults("void main() { vec2 a[2] = vec2[2](vec2(1.0), 1.0); }"))
    }

    // MARK: - Structures

    @Test func structuresAreBuiltFromTheirMembers() throws {
        let source = """
            struct Light { vec3 color; float power; };
            void main() {
                Light l = Light(vec3(1.0, 0.5, 0.25), 2.0);
                gl_FragColor = vec4(l.color * l.power, l.power);
            }
            """
        #expect(try shade(source) == SIMD4(2, 1, 0.5, 2))
    }

    @Test func structureMembersAreAssignedAndSwizzled() throws {
        let source = """
            struct Light { vec3 color; float power; int count; };
            void main() {
                Light l;
                float zero = l.power;
                l.power = 3.0;
                l.color = vec3(0.1, 0.2, 0.3);
                l.color.g = 0.9;
                l.color.rb += vec2(1.0, 2.0);
                l.color[2] += 0.5;
                l.power *= 2.0;
                l.count = 3;
                l.count++;
                gl_FragColor = vec4(l.color.b + zero, l.color.g, l.power, float(l.count));
            }
            """
        let result = try #require(try shade(source))
        #expect(close([result.x, result.y, result.z, result.w], [2.8, 0.9, 6, 4]))
    }

    @Test func structuresNest() throws {
        let source = """
            struct Inner { float v; vec2 p; };
            struct Outer { Inner i; float w; };
            void main() {
                Outer o = Outer(Inner(2.0, vec2(3.0, 4.0)), 5.0);
                o.i.v = o.i.v + 1.0;
                o.i.p.y = 8.0;
                gl_FragColor = vec4(o.i.v, o.i.p.x, o.i.p.y, o.w);
            }
            """
        #expect(try shade(source) == SIMD4(3, 3, 8, 5))
    }

    @Test func structuresHoldArraysAndFormArrays() throws {
        let source = """
            struct Ramp { float stops[3]; vec2 range; };
            struct Light { float power; };
            void main() {
                Ramp r;
                r.stops[1] = 4.0;
                r.stops[2] += 1.5;
                Light lights[2];
                lights[1].power = 6.0;
                lights[0] = Light(2.0);
                gl_FragColor = vec4(r.stops[1], r.stops[2], lights[1].power, lights[0].power);
            }
            """
        #expect(try shade(source) == SIMD4(4, 1.5, 6, 2))
    }

    @Test func structuresPassToAndFromFunctions() throws {
        let source = """
            struct Light { vec3 color; float power; };
            Light make(float p) { return Light(vec3(p), p * 2.0); }
            float bump(Light l) { l.power = 99.0; return l.power; }
            void main() {
                Light l = make(0.5);
                float bumped = bump(l);
                gl_FragColor = vec4(l.color.x, l.power, bumped, 1.0);
            }
            """
        #expect(try shade(source) == SIMD4(0.5, 1, 99, 1))
    }

    @Test func structuresAreCompared() throws {
        let source = """
            struct P { float x; vec2 v; };
            void main() {
                P a = P(1.0, vec2(2.0, 3.0));
                P b = P(1.0, vec2(2.0, 3.0));
                P c = P(1.0, vec2(2.0, 4.0));
                gl_FragColor = vec4(float(a == b), float(a == c), float(a != c), float(a != b));
            }
            """
        #expect(try shade(source) == SIMD4(1, 0, 1, 0))
    }

    @Test func structureDeclarationsComeInSeveralForms() throws {
        let source = """
            struct A { float x; } first, second;
            struct { float y; } anonymous;
            struct B { float p, q; vec2 r, s; };
            void main() {
                struct Local { float z; };
                Local l = Local(4.0);
                first.x = 1.0; second.x = 2.0; anonymous.y = 3.0;
                B b = B(5.0, 6.0, vec2(0.0), vec2(0.0));
                gl_FragColor = vec4(first.x + second.x, anonymous.y, l.z, b.p + b.q);
            }
            """
        #expect(try shade(source) == SIMD4(3, 3, 4, 11))
    }

    @Test func aStructureMayNameAMemberLikeASwizzle() throws {
        let source = """
            struct S { float x; float y; vec2 xy; };
            void main() { S s = S(1.0, 2.0, vec2(3.0, 4.0)); s.x = 5.0; gl_FragColor = vec4(s.x, s.y, s.xy.yx); }
            """
        #expect(try shade(source) == SIMD4(5, 2, 4, 3))
    }

    @Test func structureUniformsAreSetByTheCaller() throws {
        let light = GLSLStructure(name: "Light", members: [("color", .vec3), ("power", .float)])
        let value = GLSLValue.structure(light, [.vector(3, SIMD4(1, 0.5, 0.25, 0)), .int(2)])
        let source = """
            struct Light { vec3 color; float power; };
            uniform Light u_light;
            void main() {
                Light copy = u_light;
                gl_FragColor = vec4(copy.color * u_light.power, float(copy == u_light));
            }
            """
        #expect(try shade(source, uniforms: [("u_light", .structure(light), value)]) == SIMD4(2, 1, 0.5, 1))
        let array = GLSLValue.array([value, .structure(light, [.vector(3, SIMD4(0, 0, 1, 0)), .float(4)])])
        let lights = try shade("struct Light { vec3 color; float power; };\nuniform Light u_lights[2];\nvoid main() { gl_FragColor = vec4(u_lights[1].color, u_lights[1].power); }",
                               uniforms: [("u_lights", .array(.structure(light), 2), array)])
        #expect(lights == SIMD4(0, 0, 1, 4))
    }

    @Test func structureDeclarationsAndUsesAreChecked() throws {
        #expect(fails("struct S { float a; };\nstruct S { float b; };\nvoid main() {}") != nil)
        #expect(fails("struct S { };\nvoid main() {}") != nil)
        #expect(fails("struct S { float a; float a; };\nvoid main() {}") != nil)
        #expect(fails("struct S { float a; };\nvoid main() { S s; s.nothing = 1.0; }") != nil)
        #expect(fails("struct S { float a; };\nvoid main() { S s = S(1.0) }") != nil)
        #expect(fails("void main() { Unknown u; }") != nil)
        #expect(fails("struct float { float a; };\nvoid main() {}") != nil)
        #expect(try faults("struct S { float a; vec2 b; };\nvoid main() { S s = S(1.0); }"))
        #expect(try faults("struct S { float a; vec2 b; };\nvoid main() { S s = S(1.0, 2.0); }"))
        #expect(try faults("struct S { float a; };\nvoid main() { S s = S(1.0); s.a = vec2(1.0); }"))
        #expect(try faults("struct S { float a; };\nvoid main() { float f = 1.0; gl_FragColor = vec4(f.a); }"))
    }

    private let lightStruct = """
        struct Light { vec3 color; float power; vec2 pos[2]; };
        """

    @Test func structuresDeclareConstructAndReadMembers() throws {
        let source = lightStruct + """
            \nvoid main() {
                Light l = Light(vec3(0.1, 0.2, 0.3), 2, vec2[2](vec2(5.0, 6.0), vec2(7.0, 8.0)));
                gl_FragColor = vec4(l.color.z, l.power, l.pos[1].x, l.pos[0].y);
            }
            """
        #expect(try shade(source) == SIMD4(0.3, 2, 7, 6))
    }

    @Test func structureMembersAssign() throws {
        let source = lightStruct + """
            \nvoid main() {
                Light l;
                l.power = 3.0;
                l.power *= 2.0;
                l.color.yz = vec2(0.5, 0.25);
                l.pos[1] = vec2(9.0, 1.0);
                l.pos[1].y += 1.0;
                gl_FragColor = vec4(l.power, l.color.y + l.color.z, l.pos[1].x, l.pos[1].y);
            }
            """
        #expect(try shade(source) == SIMD4(6, 0.75, 9, 2))
    }

    @Test func structuresPassAndReturnByValue() throws {
        let source = """
            struct Pair { float a; float b; };
            Pair swap(Pair p) { return Pair(p.b, p.a); }
            void bump(inout Pair p) { p.a += 1.0; }
            void fill(out Pair p) { p = Pair(8.0, 9.0); }
            float sum(Pair p) { p.a = 100.0; return p.b; }
            void main() {
                Pair p = Pair(1.0, 2.0);
                Pair q = swap(p);
                float s = sum(p);
                bump(p);
                Pair r;
                fill(r);
                gl_FragColor = vec4(q.a + q.b * 10.0, p.a, s, r.a + r.b);
            }
            """
        #expect(try shade(source) == SIMD4(12, 2, 2, 17))
    }

    @Test func structureDeclarationsHaveEveryForm() throws {
        let source = """
            struct A { float x; } first, second = A(4.0);
            struct { float y; } anonymous;
            const A constant = A(0.5);
            uniform A fromCaller;
            struct Nested { A inner; int count; };
            void main() {
                A local = A(1.0), other = {2.0};
                Nested n = Nested(A(3.0), 7);
                n.inner.x += 1.0;
                anonymous.y = 6.0;
                gl_FragColor = vec4(first.x + second.x + constant.x, local.x + other.x, n.inner.x, float(n.count) + anonymous.y);
            }
            """
        #expect(try shade(source) == SIMD4(4.5, 3, 4, 13))
    }

    // MARK: - Integer and boolean vectors

    @Test func integerVectorsAreConstructed() throws {
        #expect(try evaluate("float(ivec3(1, 2, 3).z)") == [3])
        #expect(try evaluate("vec2(ivec2(7))", 2) == [7, 7])
        #expect(try evaluate("vec4(ivec4(ivec2(1, 2), 3, 4))", 4) == [1, 2, 3, 4])
        #expect(try evaluate("vec2(ivec2(2.9, -2.9))", 2) == [2, -2])
        #expect(try evaluate("vec2(ivec2(vec2(1.5, 2.5)))", 2) == [1, 2])
        #expect(try evaluate("vec2(ivec2(bvec2(true, false)))", 2) == [1, 0])
        #expect(try evaluate("vec3(ivec3(1, 2, 3))", 3) == [1, 2, 3])
        #expect(try evaluate("vec2(ivec3(5, 6, 7))", 2) == [5, 6])
        #expect(try faults("void main() { ivec3 v = ivec3(1, 2); }"))
        #expect(try faults("void main() { ivec2 v = ivec2(); }"))
    }

    @Test func booleanVectorsAreConstructed() throws {
        #expect(try evaluate("vec2(bvec2(true, false))", 2) == [1, 0])
        #expect(try evaluate("vec3(bvec3(true))", 3) == [1, 1, 1])
        #expect(try evaluate("vec3(bvec3(1.0, 0.0, 2.0))", 3) == [1, 0, 1])
        #expect(try evaluate("vec4(bvec4(ivec4(0, 1, 0, 3)))", 4) == [0, 1, 0, 1])
        #expect(try evaluate("vec4(bvec4(bvec2(true, false), false, true))", 4) == [1, 0, 0, 1])
    }

    @Test func integerAndBooleanVectorsSwizzleAndIndex() throws {
        #expect(try evaluate("vec4(ivec4(1, 2, 3, 4).wzyx)", 4) == [4, 3, 2, 1])
        #expect(try evaluate("vec2(ivec4(1, 2, 3, 4).bg)", 2) == [3, 2])
        #expect(try evaluate("vec3(ivec4(1, 2, 3, 4).xxy)", 3) == [1, 1, 2])
        #expect(try evaluate("float(ivec3(7, 8, 9)[1])") == [8])
        #expect(try evaluate("vec3(bvec3(true, false, true).zyx)", 3) == [1, 0, 1])
        #expect(try evaluate("float(bvec2(false, true)[1])") == [1])
        // A single component is a scalar of the vector's kind: an int adds as an int.
        #expect(try evaluate("float(ivec2(7, 2).x / ivec2(7, 2).y)") == [3])
        #expect(try faults("void main() { ivec2 v = ivec2(1, 2); int z = v.z; }"))
    }

    @Test func integerAndBooleanVectorsAssign() throws {
        let source = """
            void main() {
                ivec4 v = ivec4(1, 2, 3, 4);
                v.xy = ivec2(9, 8);
                v[3] = 7;
                v.z += 10;
                bvec3 b = bvec3(false);
                b.y = true;
                b[2] = true;
                b.xz = bvec2(true, false);
                gl_FragColor = vec4(vec2(v.xy), float(v.z) + float(v[3]), float(b.x) + 2.0 * float(b.y) + 4.0 * float(b.z));
            }
            """
        #expect(try shade(source) == SIMD4(9, 8, 20, 3))
        #expect(try faults("void main() { ivec2 v; v.x = 1.5; }"))
        #expect(try faults("void main() { ivec2 v; v.xy = ivec3(1); }"))
        #expect(try faults("void main() { bvec2 b; b.x = 1; }"))
        #expect(try faults("void main() { ivec2 v; v.xx = ivec2(1); }"))
        #expect(try faults("void main() { ivec2 v; v[2] = 1; }"))
    }

    @Test func integerVectorArithmeticIsComponentWise() throws {
        #expect(try evaluate("vec2(ivec2(1, 2) + ivec2(3, 4))", 2) == [4, 6])
        #expect(try evaluate("vec2(ivec2(10, 20) - ivec2(3, 4))", 2) == [7, 16])
        #expect(try evaluate("vec2(ivec2(2, 3) * ivec2(4, 5))", 2) == [8, 15])
        #expect(try evaluate("vec2(ivec2(7, -7) / ivec2(2, 2))", 2) == [3, -3])
        #expect(try evaluate("vec2(ivec2(7, 8) % ivec2(4, 5))", 2) == [3, 3])
        #expect(try evaluate("vec3(ivec3(1, 2, 3) * 2)", 3) == [2, 4, 6])
        #expect(try evaluate("vec3(10 - ivec3(1, 2, 3))", 3) == [9, 8, 7])
        #expect(try evaluate("vec2(-ivec2(1, -2))", 2) == [-1, 2])
        #expect(try evaluate("vec2(ivec2(5, 6) / 0)", 2) == [0, 0])
        #expect(try evaluate("vec2(ivec2(5, 6) % ivec2(0, 4))", 2) == [0, 2])
        let source = "void main() { ivec2 v = ivec2(1, 2); v += ivec2(1); v *= 3; v -= 1; v++; ++v; gl_FragColor = vec4(vec2(v), 0.0, 0.0); }"
        #expect(try shade(source) == SIMD4(7, 10, 0, 0))
    }

    @Test func integerAndBooleanVectorsAreComparedAsAWhole() throws {
        #expect(try evaluate("float(ivec2(1, 2) == ivec2(1, 2))") == [1])
        #expect(try evaluate("float(ivec2(1, 2) == ivec2(1, 3))") == [0])
        #expect(try evaluate("float(ivec2(1, 2) != ivec2(1, 3))") == [1])
        #expect(try evaluate("float(bvec3(true, false, true) == bvec3(true, false, true))") == [1])
        #expect(try evaluate("float(bvec2(true, false) != bvec2(true, false))") == [0])
    }

    @Test func relationalFunctionsCompareComponents() throws {
        #expect(try evaluate("vec3(lessThan(vec3(1.0, 2.0, 3.0), vec3(2.0, 2.0, 2.0)))", 3) == [1, 0, 0])
        #expect(try evaluate("vec3(lessThanEqual(vec3(1.0, 2.0, 3.0), vec3(2.0, 2.0, 2.0)))", 3) == [1, 1, 0])
        #expect(try evaluate("vec3(greaterThan(vec3(1.0, 2.0, 3.0), vec3(2.0, 2.0, 2.0)))", 3) == [0, 0, 1])
        #expect(try evaluate("vec3(greaterThanEqual(vec3(1.0, 2.0, 3.0), vec3(2.0, 2.0, 2.0)))", 3) == [0, 1, 1])
        #expect(try evaluate("vec3(equal(vec3(1.0, 2.0, 3.0), vec3(2.0, 2.0, 2.0)))", 3) == [0, 1, 0])
        #expect(try evaluate("vec3(notEqual(vec3(1.0, 2.0, 3.0), vec3(2.0, 2.0, 2.0)))", 3) == [1, 0, 1])
        #expect(try evaluate("vec2(lessThan(ivec2(1, 5), ivec2(2, 3)))", 2) == [1, 0])
        #expect(try evaluate("vec2(greaterThanEqual(ivec2(3, 5), ivec2(3, 6)))", 2) == [1, 0])
        #expect(try evaluate("vec4(equal(ivec4(1, 2, 3, 4), ivec4(1, 0, 3, 0)))", 4) == [1, 0, 1, 0])
        #expect(try evaluate("vec2(equal(bvec2(true, false), bvec2(true, true)))", 2) == [1, 0])
        #expect(try evaluate("vec2(notEqual(bvec2(true, false), bvec2(true, true)))", 2) == [0, 1])
    }

    @Test func anyAllAndNotReduceBooleanVectors() throws {
        #expect(try evaluate("float(any(bvec3(false, false, true)))") == [1])
        #expect(try evaluate("float(any(bvec3(false)))") == [0])
        #expect(try evaluate("float(all(bvec3(true, true, false)))") == [0])
        #expect(try evaluate("float(all(bvec2(true)))") == [1])
        #expect(try evaluate("vec3(not(bvec3(true, false, true)))", 3) == [0, 1, 0])
        #expect(try evaluate("float(all(lessThan(vec2(0.1, 0.2), vec2(0.5))))") == [1])
        #expect(try evaluate("float(any(greaterThan(ivec2(1, 2), ivec2(5, 6))))") == [0])
        #expect(try evaluate("float(any(not(lessThan(vec2(1.0, 9.0), vec2(5.0)))))") == [1])
        let branch = "void main() { if (all(greaterThan(v_tex_coord, vec2(0.25)))) { gl_FragColor = vec4(1.0); } else { gl_FragColor = vec4(0.0); } }"
        #expect(try shade(branch, uv: SIMD2(0.5, 0.5))?.x == 1)
        #expect(try shade(branch, uv: SIMD2(0.5, 0.1))?.x == 0)
    }

    @Test func mixingVectorKindsBreaksTheProgram() throws {
        #expect(try faults("void main() { gl_FragColor = vec4(vec2(ivec2(1) + vec2(1.0)), 0.0, 0.0); }"))
        #expect(try faults("void main() { gl_FragColor = vec4(vec2(ivec2(1) + ivec3(1)), 0.0, 0.0); }"))
        #expect(try faults("void main() { bvec2 b = bvec2(true) + bvec2(true); }"))
        #expect(try faults("void main() { bool x = lessThan(vec2(1.0), ivec2(1)) == bvec2(true); }"))
        #expect(try faults("void main() { bvec2 b = lessThan(bvec2(true), bvec2(false)); }"))
        #expect(try faults("void main() { bvec2 b = lessThan(vec2(1.0), vec3(1.0)); }"))
        #expect(try faults("void main() { bool x = any(vec2(1.0)); }"))
        #expect(try faults("void main() { bool x = all(true); }"))
        #expect(try faults("void main() { bvec2 b = not(ivec2(1)); }"))
        #expect(try faults("void main() { ivec2 v = ivec2(1) * mat2(1.0); }"))
        #expect(try faults("void main() { bool x = ivec2(1) == vec2(1.0); }"))
        #expect(try faults("void main() { float x = dot(ivec2(1), ivec2(1)); }"))
    }

    @Test func integerVectorInputsCanBeSet() throws {
        let source = "uniform ivec2 size; uniform bvec2 flags; void main() { gl_FragColor = vec4(float(size.x), float(size.y), float(flags.x), float(flags.y)); }"
        let result = try shade(source, uniforms: [
            ("size", .ivec2, .intVector(2, SIMD4(3, 4, 0, 0))), ("flags", .bvec2, .boolVector(2, SIMD4(0, 1, 0, 0))),
        ])
        #expect(result == SIMD4(3, 4, 0, 1))
    }

    // MARK: - Preprocessor

    @Test func macrosTakeArguments() throws {
        let source = """
            #define SQUARE(x) ((x) * (x))
            #define MIX2(a, b) vec2(a, b)
            #define ONE() 1.0
            void main() { gl_FragColor = vec4(SQUARE(3.0), MIX2(1.0, 2.0), ONE()); }
            """
        #expect(try shade(source) == SIMD4(9, 1, 2, 1))
    }

    @Test func macroArgumentsNestAndExpandFirst() throws {
        let source = """
            #define TWO 2.0
            #define ADD(a, b) (a + b)
            #define SQUARE(x) ((x) * (x))
            #define PAIR(v) vec2(v)
            void main() {
                gl_FragColor = vec4(ADD(ADD(1.0, TWO), 3.0), SQUARE(TWO), SQUARE(ADD(1.0, 2.0)), PAIR(vec2(1.0, 2.0)).y);
            }
            """
        // The comma inside the parentheses of `vec2(1.0, 2.0)` does not split the argument.
        #expect(try shade(source) == SIMD4(6, 4, 9, 2))
    }

    @Test func macroArgumentsMayRunOverSeveralLines() throws {
        let source = """
            #define SUM3(a, b, c) (a + b + c)
            void main() {
                gl_FragColor = vec4(SUM3(1.0,
                                         2.0,
                                         3.0));
            }
            """
        #expect(try shade(source)?.x == 6)
    }

    @Test func aMacroNameIsReplacedOnlyBeforeAnArgumentList() throws {
        let source = """
            #define F(x) ((x) + 100.0)
            #define G (1.0 + 1.0)
            void main() { float F = 2.0; gl_FragColor = vec4(F, G, 0.0, 0.0); }
            """
        // `G (` with a space makes an ordinary macro whose body is the parenthesis.
        #expect(try shade(source) == SIMD4(2, 2, 0, 0))
    }

    @Test func aMacroIsNotReplacedInsideItsOwnReplacement() throws {
        let source = """
            #define abs(x) abs((x) - 1.0)
            #define PLUS(x) PLUS_(x)
            #define PLUS_(x) (x + 1.0)
            void main() { gl_FragColor = vec4(abs(0.0), PLUS(2.0), 0.0, 0.0); }
            """
        #expect(try shade(source) == SIMD4(1, 3, 0, 0))
    }

    @Test func macrosAreRemovedAndDefinedAgain() throws {
        let source = """
            #define A 1.0
            #define SQ(x) (x * x)
            float first = A;
            #undef A
            #undef SQ
            #define A 2.0
            #define SQ(x) (x + x)
            void main() { gl_FragColor = vec4(first, A, SQ(3.0), 0.0); }
            """
        #expect(try shade(source) == SIMD4(1, 2, 6, 0))
        #expect(fails("#define A 1.0\n#undef A\nvoid main() { gl_FragColor = vec4(A); }") != nil)
        #expect(fails("#define SQ(x) x\n#undef SQ\nvoid main() { gl_FragColor = vec4(SQ(1.0)); }") != nil)
        // Undefining a name that is not defined, or skipped by a condition, is fine.
        #expect(try shade("#undef NOTHING\n#if 0\n#undef NOTHING\n#endif\nvoid main() { gl_FragColor = vec4(1.0); }") != nil)
    }

    @Test func macroDefinitionsAreChecked() throws {
        #expect(fails("#define F(x) x\nvoid main() { float a = F(1.0, 2.0); }") != nil)
        #expect(fails("#define F(x, y) x\nvoid main() { float a = F(1.0); }") != nil)
        #expect(fails("#define F() 1.0\nvoid main() { float a = F(1.0); }") != nil)
        #expect(fails("#define F(x) x\nvoid main() { float a = F(1.0; }") != nil)
        #expect(fails("#define F(x, x) x\nvoid main() {}") != nil)
        #expect(fails("#define F(x\nvoid main() {}") != nil)
        #expect(fails("#define F(1) x\nvoid main() {}") != nil)
        #expect(fails("#define\nvoid main() {}") != nil)
        #expect(fails("#undef\nvoid main() {}") != nil)
        #expect(fails("#define F(x) x\nvoid main() { float a = F(1.0)\n}")?.line == 3)
    }

    @Test func macrosThatExpandWithoutEndAreStopped() throws {
        let source = "#define A(x) x x\n#define B(x) A(A(A(A(A(A(A(A(A(A(A(A(A(A(A(A(A(A(A(A(x))))))))))))))))))))\nvoid main() { float f = B(1.0); }"
        #expect(fails(source) != nil)
    }

    @Test func conditionsEvaluateExpressions() throws {
        let source = """
            #define A
            #define N 3
            #define TWICE(x) (x * 2)
            #if defined(A) && !defined(B)
            #define R1 1.0
            #endif
            #if defined A && N > 2 && N <= 3
            #define R2 2.0
            #endif
            #if TWICE(2) == 4 && (1 + 2) * 3 == 9 && 7 % 4 == 3 && 8 / 2 == 4
            #define R3 3.0
            #endif
            #if 0
            #elif defined(B) || UNKNOWN
            #define R4 -1.0
            #elif -1 + 2 == 1
            #define R4 4.0
            #endif
            void main() { gl_FragColor = vec4(R1, R2, R3, R4); }
            """
        #expect(try shade(source) == SIMD4(1, 2, 3, 4))
        #expect(fails("#if 1 / 0\n#endif\nvoid main() {}") != nil)
        #expect(fails("#if (1\n#endif\nvoid main() {}") != nil)
        #expect(fails("#if 1 +\n#endif\nvoid main() {}") != nil)
        #expect(fails("#if\n#endif\nvoid main() {}") != nil)
        #expect(fails("#if defined\n#endif\nvoid main() {}") != nil)
    }

    @Test func versionAndExtensionLinesAreIgnored() throws {
        let source = """
            #version 100
            #extension GL_OES_standard_derivatives : enable
            #pragma optimize(off)
            #line 10
            void main() { gl_FragColor = vec4(1.0); }
            """
        #expect(try shade(source) == SIMD4(1, 1, 1, 1))
    }

    @Test func errorDirectivesStopTheSourceOnlyWhenTheyAreRead() throws {
        let error = fails("#error unsupported device\nvoid main() { gl_FragColor = vec4(1.0); }")
        #expect(error?.line == 1)
        #expect(error?.message.contains("unsupported device") == true)
        #expect(fails("#error\nvoid main() {}")?.message == "#error")
        #expect(try shade("#if 0\n#error never\n#endif\nvoid main() { gl_FragColor = vec4(1.0); }") != nil)
        #expect(fails("#define BAD\n#ifdef BAD\n#error bad\n#endif\nvoid main() {}") != nil)
        #expect(fails("#unknown\nvoid main() {}") != nil)
    }

    @Test func precisionStatementsAreRejected() throws {
        // QUIRK: SpriteKit's compiler logs "unknown type name 'precision'" for these sources.
        #expect(fails("precision mediump float;\nvoid main() {}") != nil)
        #expect(fails("precision highp int;\nvoid main() {}") != nil)
        #expect(fails("void main() { precision mediump float; }") != nil)
        #expect(fails("void main() {}\nprecision lowp float;") != nil)
        // The qualifiers on declarations are not statements and stay accepted.
        #expect(fails("uniform lowp float x;\nvoid main() { highp float y = x; }") == nil)
    }

    @Test func macroCallsMayContinueOnTheNextLine() throws {
        let source = """
            #define ADD(a, b) ((a) + (b))
            void main() {
                gl_FragColor = vec4(ADD(1.0,
                                        2.0), 0.0, 0.0, ADD
                                        (3.0, 4.0));
            }
            """
        #expect(try shade(source) == SIMD4(3, 0, 0, 7))
    }

    @Test func aMacroNeverExpandsInsideItself() throws {
        // `F` without a call is not an invocation; inside its own expansion it stays a name,
        // which is then unknown as a function.
        #expect(try shade("#define F(x) x\nvoid main() { float F = 2.0; gl_FragColor = vec4(F); }") == SIMD4(2, 2, 2, 2))
        #expect(fails("#define F(x) (F(x) + 1.0)\nvoid main() { float a = F(1.0); }") != nil)
        #expect(try shade("#define A B\n#define B A\nvoid main() { float A = 1.0; gl_FragColor = vec4(A); }") != nil)
    }

    @Test func macrosCanBeRedefinedAndUndefined() throws {
        let source = """
            #define A(x) (x + 1.0)
            #define B A(1.0)
            #undef A
            #define A(x) (x + 10.0)
            #define V 1.0
            #undef V
            #define V 2.0
            #define W 5.0
            #undef W
            #ifdef W
            #error W was undefined
            #endif
            void main() { gl_FragColor = vec4(A(1.0), B, V, 0.0); }
            """
        // `B` expands when used, so it sees the macro `A` as it is then.
        #expect(try shade(source) == SIMD4(11, 11, 2, 0))
    }

    @Test func conditionsUseDefinedAndExpressions() throws {
        let source = """
            #define A 1
            #define B 0
            #define LEVEL 3
            #define ADD(x, y) ((x) + (y))
            #if defined(A) && !defined NOPE && defined ( LEVEL ) && defined B
            #define R 1.0
            #else
            #define R 0.0
            #endif
            #if LEVEL >= 2 && LEVEL < 4 || UNKNOWN
            #define G 1.0
            #else
            #define G 0.0
            #endif
            #if ADD(LEVEL, 1) == 4 && (LEVEL * 2 - 1) % 5 == 0
            #define BL 1.0
            #else
            #define BL 0.0
            #endif
            #if defined(NOPE) || NOPE
            #define AL 0.0
            #elif !(LEVEL == 3)
            #define AL 0.0
            #elif defined(A)
            #define AL 1.0
            #endif
            void main() { gl_FragColor = vec4(R, G, BL, AL); }
            """
        #expect(try shade(source) == SIMD4(1, 1, 1, 1))
    }

    @Test func conditionsInSkippedBranchesAreNotEvaluated() throws {
        let source = """
            #if 0
            #if 1 / 0
            #endif
            #elif 0
            #else
            #define OK 1.0
            #endif
            void main() { gl_FragColor = vec4(OK); }
            """
        #expect(try shade(source)?.x == 1)
    }

    @Test func predefinedLineAndVersionMacros() throws {
        let source = "\n\nvoid main() {\n  gl_FragColor = vec4(float(__LINE__), float(__VERSION__), 0.0, 0.0);\n}"
        #expect(try shade(source) == SIMD4(4, 100, 0, 0))
        let inMacro = "#define LINE __LINE__\n\nvoid main() { gl_FragColor = vec4(float(LINE)); }"
        #expect(try shade(inMacro)?.x == 3)
        // GL_ES is not defined, so the precision guard shaders carry is skipped rather than rejected.
        #expect(try shade("#ifdef GL_ES\nprecision mediump float;\n#endif\nvoid main() { gl_FragColor = vec4(1.0); }") == SIMD4(1, 1, 1, 1))
        #expect(fails("#if __LINE__ == 1\nprecision mediump float;\n#endif\nvoid main() {}") != nil)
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

    /// The red bytes the system draws across sixteen pixels for a green-then-yellow texture of
    /// two texels sampled through a custom shader, whatever the texture's filtering mode
    /// (observed through `SKView.texture(from:)` on macOS 27.0.1).
    private static let observedLinearRow: [UInt8] = [0, 0, 0, 0, 16, 48, 80, 112, 143, 175, 207, 239, 255, 255, 255, 255]

    @Test(arguments: [TextureFiltering.nearest, .linear])
    func shadersSampleLinearlyWhateverTheFiltering(_ filtering: TextureFiltering) throws {
        var pixels = PixelBuffer(width: 2, height: 1)
        pixels[0, 0] = Color(red: 0, green: 1, blue: 0)
        pixels[1, 0] = Color(red: 1, green: 1, blue: 0)
        let texture = TextureStore.shared.register(pixels)
        TextureStore.shared.setFiltering(filtering, for: texture)
        defer { TextureStore.shared.remove(texture) }
        let own = try render("void main() { gl_FragColor = texture2D(u_texture, v_tex_coord); }", size: 16, prepare: { $0.texture = texture })
        let uniform = try render("void main() { gl_FragColor = texture2D(u_picture, v_tex_coord); }",
                                 uniforms: [ShaderUniform(name: "u_picture", value: .texture(texture))], size: 16)
        for image in [own, uniform] {
            let row = (0..<16).map { image.pixels[$0 * 4] }
            #expect(zip(row, Self.observedLinearRow).allSatisfy { abs(Int($0) - Int($1)) <= 1 }, "\(row)")
            #expect(image.pixels[8 * 4 + 1] == 255)
        }
    }

    @Test func aFaultingShaderFallsBackToTheTexturesOwnFiltering() throws {
        var pixels = PixelBuffer(width: 2, height: 1)
        pixels[0, 0] = Color(red: 0, green: 1, blue: 0)
        pixels[1, 0] = Color(red: 1, green: 1, blue: 0)
        let texture = TextureStore.shared.register(pixels)
        TextureStore.shared.setFiltering(.nearest, for: texture)
        defer { TextureStore.shared.remove(texture) }
        let image = try render("void main() { gl_FragColor = vec4(1.0) + mat2(1.0); }", size: 16, prepare: {
            $0.texture = texture
            $0.color = .white
        })
        #expect(image.pixels[7 * 4] == 0 && image.pixels[8 * 4] == 255)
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

    @Test func shadersMayUseArraysStructuresMacrosAndIntegerVectors() throws {
        let source = """
            #define HALF(x) ((x) * 0.5)
            struct Tint { vec3 rgb; float strength; };
            void main() {
                float weights[2];
                weights[0] = 1.0; weights[1] = 0.5;
                Tint t = Tint(vec3(1.0, 0.0, 0.0), HALF(weights[0] * 2.0));
                ivec2 cell = ivec2(2, 3);
                if (all(lessThan(cell, ivec2(4)))) { gl_FragColor = vec4(t.rgb * t.strength + vec3(0.0, weights[1], 0.0), 1.0); }
            }
            """
        let image = try render(source)
        #expect(image[4, 4].red > 0.99 && image[4, 4].green > 0.49 && image[4, 4].green < 0.51 && image[4, 4].blue < 0.01)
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

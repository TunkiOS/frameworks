/// The functions the interpreter provides, by their GLSL names.
enum GLSLBuiltin: String {
    case sin, cos, tan, asin, acos, atan, radians, degrees
    case pow, exp, log, exp2, log2, sqrt, inversesqrt
    case abs, sign, floor, ceil, fract, trunc, round, mod, min, max, clamp, mix, step, smoothstep
    case length, distance, dot, cross, normalize, reflect, refract, faceforward
    case matrixCompMult, transpose
    case lessThan, lessThanEqual, greaterThan, greaterThanEqual, equal, notEqual, any, all, not
    case texture2D, texture
    case SKDefaultShading
}

/// A parsed expression. Variables are resolved to slots: locals live in the frame of the
/// function being run, globals in the machine.
indirect enum GLSLExpression {
    case constant(GLSLValue)
    case local(Int)
    case global(Int)
    case unary(GLSLUnaryOperator, GLSLExpression)
    case binary(GLSLBinaryOperator, GLSLExpression, GLSLExpression)
    /// `&&` when `isAnd`, otherwise `||`; the right side runs only when it can matter.
    case logical(isAnd: Bool, GLSLExpression, GLSLExpression)
    case conditional(GLSLExpression, GLSLExpression, GLSLExpression)
    /// A call of one of the user functions with this name; the overload is picked by argument types.
    case call([Int], [GLSLExpression])
    case builtin(GLSLBuiltin, [GLSLExpression])
    case construct(GLSLType, [GLSLExpression])
    /// A member of a structure, or the components of a vector when the name is a swizzle
    /// of one; the value of the base decides which.
    case member(GLSLExpression, name: String, swizzle: [Int]?)
    case index(GLSLExpression, GLSLExpression)
    /// `target = value`, or `target op= value` when an operator is given.
    case assign(GLSLBinaryOperator?, GLSLExpression, GLSLExpression)
    /// `++` or `--`, before or after the value is read.
    case step(delta: Int, prefix: Bool, GLSLExpression)
    case sequence(GLSLExpression, GLSLExpression)
}

indirect enum GLSLStatement {
    case expression(GLSLExpression)
    case declare(slot: Int, type: GLSLType, initial: GLSLExpression?)
    case block([GLSLStatement])
    case ifElse(GLSLExpression, GLSLStatement, GLSLStatement?)
    case forLoop(initial: GLSLStatement?, condition: GLSLExpression?, step: GLSLExpression?, body: GLSLStatement)
    case whileLoop(GLSLExpression, GLSLStatement)
    case doWhile(GLSLStatement, GLSLExpression)
    case returned(GLSLExpression?)
    case breakLoop
    case continueLoop
    case discard
}

struct GLSLParameter {
    enum Direction { case input, output, inputOutput }
    var type: GLSLType
    var direction: Direction
    var slot: Int
}

struct GLSLFunction {
    var name: String
    var returnType: GLSLType
    var parameters: [GLSLParameter]
    /// Nil for a prototype whose definition has not come yet.
    var body: [GLSLStatement]?
    var slotCount: Int
}

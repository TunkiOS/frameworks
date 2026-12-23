import Foundation
import JavaScriptCore

// The Objective-C interface over an engine. JAVASCRIPTCORE_ENGINE_LIBRARY may name one; without it, this is the system's own
// library, which has the engine's C functions. What is expected here is what the system's classes do too.

setenv("JAVASCRIPTCORE_ENGINE_LIBRARY", "/System/Library/Frameworks/JavaScriptCore.framework/JavaScriptCore", 0)

func check(_ condition: Bool, _ what: String, line: UInt = #line) { precondition(condition, "\(what) (line \(line))") }
func expect<T: Equatable>(_ value: T, _ expected: T, line: UInt = #line) {
    precondition(value == expected, "\(value) is not \(expected) (line \(line))")
}

@objc protocol ShapeExports: JSExport {
    init(sides: Int32)
    var sides: Int32 { get set }
    var title: String? { get set }
    var isOpen: Bool { @objc(isOpen) get }
    static func make() -> Shape
    func scale(_ by: Double, plus: Int8) -> Double
    func wide(_ value: UInt64) -> UInt64
    func join(_ list: [Any]?) -> String
    func describe(_ value: JSValue) -> String
    func link(_ url: URL?) -> String
    func text(_ text: String?) -> String?
    func number(_ number: NSNumber) -> Double
    func moved(_ rect: CGRect) -> CGRect
    func same(_ object: Any?) -> Any?
    func fail()
    func newName() -> String
    func kind() -> AnyClass
    @objc(addFirst:second:) func add(_ a: Int32, _ b: Int32) -> Int32
    @objc(addFirst:second:__JS_EXPORT_AS__sum:) optional func sum(_ a: Int32, _ b: Int32, _ mark: Any)
}
@objc protocol DeeperExports: ShapeExports { func deeper() -> Int }

@objc(Shape) class Shape: NSObject, DeeperExports {
    static var living = 0
    var sides: Int32
    var title: String?
    var isOpen: Bool { true }
    required init(sides: Int32) { self.sides = sides; Shape.living += 1 }
    deinit { Shape.living -= 1 }
    static func make() -> Shape { Shape(sides: 9) }
    func scale(_ by: Double, plus: Int8) -> Double { Double(sides) * by + Double(plus) }
    func wide(_ value: UInt64) -> UInt64 { value }
    func join(_ list: [Any]?) -> String { list.map { $0.map { "\($0)" }.joined(separator: "+") } ?? "none" }
    func describe(_ value: JSValue) -> String { value.isUndefined ? "undefined" : "a \(value)" }
    func link(_ url: URL?) -> String { url?.absoluteString ?? "none" }
    func text(_ text: String?) -> String? { text }
    func number(_ number: NSNumber) -> Double { number.doubleValue }
    func moved(_ rect: CGRect) -> CGRect { rect.offsetBy(dx: 1, dy: 2) }
    func same(_ object: Any?) -> Any? { object }
    func fail() { let context = JSContext.current()!; context.exception = JSValue(newErrorFromMessage: "failed", in: context) }
    func newName() -> String { "new" }
    func kind() -> AnyClass { Shape.self }
    func add(_ a: Int32, _ b: Int32) -> Int32 { a + b }
    func deeper() -> Int { 1 }
}
@objc(Square) class Square: Shape {}
@objc(Plain) class Plain: NSObject {}

let context = JSContext()!
/// The text of a script's value, or of the exception it threw.
func run(_ script: String) -> String {
    let value = context.evaluateScript(script)!
    defer { context.exception = nil }
    return context.exception.map { "threw \($0)" } ?? "\(value)"
}

func contexts() {
    check(context.name == nil && context.exception == nil && context.exceptionHandler != nil, "a new context")
    context.name = "tests"
    expect(context.name, "tests")
    context.name = nil
    check(JSContext(jsGlobalContextRef: context.jsGlobalContextRef) === context, "one object for a context")
    check(JSContext.current() == nil && JSContext.currentThis() == nil && JSContext.currentArguments() == nil, "nothing is called")
    let other = JSContext(virtualMachine: context.virtualMachine)!
    check(other.virtualMachine === context.virtualMachine && other !== context, "one machine")
    other.setObject(context.evaluateScript("({a: 1})"), forKeyedSubscript: "shared" as NSString)
    expect(other.evaluateScript("shared.a").toInt32(), 1)
    let error = context.evaluateScript("\n\nnew Error('e')", withSourceURL: URL(string: "file:///x.js")!)!
    expect(error.forProperty("sourceURL").toString(), "file:///x.js")
}

func exceptions() {
    check(context.evaluateScript("throw 'a'").isUndefined && context.exception.toString() == "a", "the first handler keeps it")
    context.exception = nil
    let handler = context.exceptionHandler
    var seen: [String] = []
    context.exceptionHandler = { seen.append($1!.toString()) }
    context.evaluateScript("throw 'b'")
    check(seen == ["b"] && context.exception == nil, "a handler takes it")
    context.exceptionHandler = handler
}

func conversions() {
    func object(_ script: String) -> Any? { context.evaluateScript(script).toObject() }
    check(object("undefined") == nil && object("null") is NSNull && object("Symbol('s')") == nil, "nothing")
    check(object("true") as? NSNumber === kCFBooleanTrue && object("1.5") as? Double == 1.5 && object("'é'") as? String == "é", "primitives")
    expect(object("[1, undefined, null, 'x', [2]]") as? NSArray, [1, NSNull(), NSNull(), "x", [2]] as NSArray)
    expect(object("({a: 1, b: undefined, c: {d: function () {}}})") as? NSDictionary, ["a": 1, "c": ["d": [:]]] as NSDictionary)
    expect(object("new Date(1000)") as? Date, Date(timeIntervalSince1970: 1))
    let cycle = object("var a = []; a[0] = a; a") as! NSArray
    check(cycle[0] as AnyObject === cycle, "an array in itself")

    func value(_ object: Any?) -> JSValue { JSValue(object: object, in: context) }
    check(value(nil).isUndefined && value(NSNull()).isNull && value(true).isBoolean && value(3).isNumber && value("s").isString, "values")
    check(value(Date()).isDate && value([1]).isArray && value(["a": 1]).isObject, "objects")
    context.setObject(["a": 1, "b": [true, "x"], 5: 6] as NSDictionary, forKeyedSubscript: "d" as NSString)
    expect(run("Object.keys(d).sort() + JSON.stringify(d.b)"), "a,b[true,\"x\"]")
    let own = NSMutableArray()
    own.add(own)
    context.setObject(own, forKeyedSubscript: "own" as NSString)
    expect(run("own[0] === own"), "true")
    let data = Data([1]) as NSData
    check(value(data).toObject() as AnyObject === data, "an object that stays what it is")

    check(context.evaluateScript("5").toDictionary() == nil, "a number has no properties")
    expect(context.exception.toString(), "TypeError: Cannot convert primitive to NSDictionary")
    context.exception = nil
    check(context.evaluateScript("null").toArray() == nil && context.exception == nil, "null is no array")
    expect(context.evaluateScript("new String('ab')").toArray() as? [String], ["a", "b"])
    check(context.evaluateScript("Symbol('s')").toString() == nil && context.exception != nil, "a symbol has no text")
    context.exception = nil

    let big = context.evaluateScript("2 ** 32 + 5")!
    check(big.toInt32() == 5 && big.toUInt32() == 5 && big.toInt64() == 4_294_967_301 && big.toDouble() == 4_294_967_301, "integers")
    check(context.evaluateScript("-5.7").toInt32() == -5 && context.evaluateScript("NaN").toInt32() == 0, "without a fraction")
    check(value("x").toObjectOf(NSString.self) != nil && value("x").toObjectOf(NSNumber.self) == nil, "of a class")
    expect(JSValue(rect: CGRect(x: 1, y: 2, width: 3, height: 4), in: context).toRect(), CGRect(x: 1, y: 2, width: 3, height: 4))
    check(NSEqualRanges(JSValue(range: NSRange(location: 1, length: 4), in: context).toRange(), NSRange(location: 1, length: 4)), "a range")
}

func values() {
    let object = JSValue(newObjectIn: context)!
    object.setValue(1, forProperty: "a")
    object.setObject("two", forKeyedSubscript: "b" as NSString)
    check(object.hasProperty("a") && !object.hasProperty("c") && object.forProperty("c").isUndefined, "properties")
    check(object.deleteProperty("a") && !object.hasProperty("a"), "one less")
    object.defineProperty("fixed", descriptor: [JSPropertyDescriptorValueKey: 4, JSPropertyDescriptorWritableKey: false])
    object.setValue(5, forProperty: "fixed")
    expect(object.forProperty("fixed").toInt32(), 4)
    let array = context.evaluateScript("[1, 2]")!
    array.setValue(3, at: 2)
    expect(array.toArray() as? [Int], [1, 2, 3])
    expect(array.invokeMethod("join", withArguments: ["-"]).toString(), "1-2-3")
    check(array.invokeMethod("none", withArguments: []).isUndefined && context.exception != nil, "no such method")
    context.exception = nil

    let function = context.evaluateScript("(function (a, b) { return a + b })")!
    expect(function.call(withArguments: [1, 2]).toInt32(), 3)
    expect(context.objectForKeyedSubscript("Date").construct(withArguments: [0]).toDate(), Date(timeIntervalSince1970: 0))
    check(object.call(withArguments: []) == nil || context.exception != nil, "not a function")
    context.exception = nil

    let one = context.evaluateScript("1")!
    check(one.isEqual(to: 1) && !one.isEqual(to: "1") && one.isEqualWithTypeCoercion(to: "1"), "equal")
    check(array.isInstance(of: context.objectForKeyedSubscript("Array")), "an array")
    check(context.evaluateScript("[1]") !== context.evaluateScript("[1]") && context.evaluateScript("a") === context.evaluateScript("a"), "one object for a value")
    check(JSValue(newRegularExpressionFromPattern: "a+", flags: "i", in: context).invokeMethod("test", withArguments: ["xA"]).toBool(), "a pattern")
    check(JSValue(newSymbolFromDescription: "s", in: context).isSymbol, "a symbol")

    let promise = JSValue(newPromiseIn: context) { resolve, _ in resolve!.call(withArguments: [7]) }
    context.setObject(promise, forKeyedSubscript: "promise" as NSString)
    context.evaluateScript("var got; promise.then(function (v) { got = v })")
    expect(run("got"), "7")
}

func blocks() {
    let add: @convention(block) (Int32, Int32) -> Int32 = { $0 + $1 }
    context.setObject(add, forKeyedSubscript: "add" as NSString)
    expect(run("add(1, 2) + ',' + add(1) + ',' + add.call(null, '4', 5, 6)"), "3,1,9")
    expect(run("typeof add"), "function")
    expect(run("new add(1, 2)"), "threw TypeError: Objective-C blocks called as constructors must return an object.")
    let look: @convention(block) () -> Void = {
        check(JSContext.current() === context && JSContext.currentCallee() != nil, "the call")
        expect((JSContext.currentArguments() as! [JSValue]).map { $0.toInt32() }, [1, 2])
        expect(JSContext.currentThis().forProperty("mark").toInt32(), 3)
    }
    context.setObject(look, forKeyedSubscript: "look" as NSString)
    expect(run("({mark: 3, look: look}).look(1, 2)"), "undefined")
    let nest: @convention(block) (JSValue) -> String = { $0.call(withArguments: []); return "after" }
    context.setObject(nest, forKeyedSubscript: "nest" as NSString)
    expect(run("try { nest(function () { throw 'in' }) } catch (e) { 'caught ' + e }"), "caught in")
    check(JSContext.current() == nil, "the call is over")
}

func exports() {
    context.setObject(Shape.self, forKeyedSubscript: "Shape" as NSString)
    context.setObject(Square.self, forKeyedSubscript: "Square" as NSString)
    context.setObject(Plain.self, forKeyedSubscript: "Plain" as NSString)
    let shape = Shape(sides: 3)
    context.setObject(shape, forKeyedSubscript: "s" as NSString)
    context.setObject(shape, forKeyedSubscript: "t" as NSString)
    check(context.objectForKeyedSubscript("s").toObject() as AnyObject === shape, "the object")
    check(context.objectForKeyedSubscript("Shape").toObject() as AnyObject === Shape.self, "the class")
    expect(run("s === t && Object.prototype.toString.call(s)"), "[object Shape]")
    expect(run("s.sides = '5'; s.sides"), "5")
    expect(run("s.title === undefined && (s.title = 'x', s.title)"), "x")
    expect(run("s.isOpen = false; s.isOpen"), "true")
    expect(run("Object.keys(s).length + ',' + Object.getOwnPropertyDescriptor(Shape.prototype, 'sides').enumerable"), "0,false")
    expect(run("s.scalePlus(2, 300)"), "54")
    expect(run("s.sum(1, 2) + ',' + typeof s.addFirstSecond + ',' + typeof s.initWithSides + ',' + typeof s.kind"), "3,undefined,undefined,undefined")
    expect(run("s.join([1, null]) + ',' + s.join(null)"), "1+<null>,none")
    expect(run("s.join(5)"), "threw TypeError: Cannot convert primitive to NSArray")
    expect(run("s.describe() + s.describe(1)"), "undefineda 1")
    expect(run("s.link(null)"), "none")
    expect(run("s.link('x')"), "threw TypeError: Argument does not match Objective-C Class")
    expect(run("s.text(12) + ',' + s.number('5') + ',' + s.newName() + ',' + s.wide(1e10)"), "12,5,new,10000000000")
    expect(run("var r = s.moved({x: 1, y: 1, width: 3, height: 4}); [r.x, r.y, r.width, r.height].join()"), "2,3,3,4")
    expect(run("s.same(s) === s"), "true")
    expect(run("try { s.fail() } catch (e) { e.message }"), "failed")
    expect(run("s.sum.call({}, 1, 2)"), "threw TypeError: self type check failed for Objective-C instance method")

    expect(run("var n = new Shape(4); n.sides + ',' + (n instanceof Shape) + ',' + (n.constructor === Shape)"), "4,true,true")
    expect(run("Shape(4)"), "threw TypeError: Cannot call a class constructor without |new|")
    expect(run("Shape.make().sides"), "9")
    context.setObject(Square(sides: 4), forKeyedSubscript: "q" as NSString)
    expect(run("(q instanceof Shape) + ',' + (s instanceof Square) + ',' + q.sides"), "true,false,4")
    expect(run("typeof Shape + ',' + typeof Plain"), "function,object")
}

/// Only a protocol that adopts JSExport itself is exported. Observed on macOS 27.0.
func protocols() { expect(run("typeof s.deeper"), "undefined") }

func memory() {
    context.evaluateScript("s = t = q = n = null")
    let before = Shape.living
    autoreleasepool {
        let other = JSContext()!
        for _ in 0..<200 { other.setObject(Shape(sides: 1), forKeyedSubscript: "x" as NSString) }
        check(Shape.living > before, "wrappers keep objects")
    }
    // The engine collects what a context had when the last one of its group goes.
    autoreleasepool { _ = JSContext()!.evaluateScript("1") }
    expect(Shape.living, before)

    let object = context.evaluateScript("var kept = {a: 1}; kept")!
    let managed = JSManagedValue(value: object)!
    expect(managed.value.forProperty("a").toInt32(), 1)
    expect(JSManagedValue(value: context.evaluateScript("'text'")).value.toString(), "text")
    let owner = NSObject()
    context.virtualMachine.addManagedReference(managed, withOwner: owner)
    context.evaluateScript("kept = null")
    JSGarbageCollect(context.jsGlobalContextRef)
    expect(managed.value.forProperty("a").toInt32(), 1)
    context.virtualMachine.removeManagedReference(managed, withOwner: owner)
    let gone = autoreleasepool { JSManagedValue(value: JSContext()!.evaluateScript("({})")) }
    check(gone!.value == nil, "it doesn't keep its context")
}

func functions() {
    let empty = kJSClassDefinitionEmpty
    check(empty.version == 0 && empty.attributes == 0 && empty.className == nil && empty.callAsFunction == nil, "an empty definition")
    let text = JSStringCreateWithCFString("héllo" as CFString)!
    check(JSStringGetLength(text) == 5 && JSStringCopyCFString(nil, text) as String == "héllo", "a string")
    JSStringRelease(text)
}

for test in [contexts, exceptions, conversions, values, blocks, exports, protocols, memory, functions] { autoreleasepool { test() } }
print("JavaScriptCore tests passed")

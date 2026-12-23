import AppKit
// AppleScriptKit's module can't be imported from Swift. The program links the framework, and finds its classes by their names.

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

// The classes that no header declares, and what each comes from. The runtime lists Apple's the same way on macOS 27.0.
let undeclared = [
    ("ASKDataSource", "NSObject"),
    ("ASKEventHandlerImplementor", "NSObject"),
    ("ASKEventHandlerRegistry", "NSObject"),
    ("ASKNibObjectInfo", "NSObject"),
    ("ASKNibObjectInfoManager", "NSObject"),
    ("ASKNibConnector", "NSNibConnector"),
    ("ASKScript", "OSAScript"),
    ("ASKScriptParser", "OSAScriptParser"),
    ("ASKTargetActionEventHandlerImplementor", "ASKEventHandlerImplementor"),
]
for (name, parent) in undeclared {
    guard let found = NSClassFromString(name) else { fatalError("no class \(name)") }
    check(class_getSuperclass(found).map(NSStringFromClass) == parent, "what \(name) comes from")
}
print("AppleScriptKit tests passed")

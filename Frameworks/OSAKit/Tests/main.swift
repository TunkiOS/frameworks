import AppKit
import OSAKit

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

// The classes that no header declares, and what each comes from. The runtime lists Apple's the same way on macOS 27.0.
let undeclared = [
    ("OSAScriptElement", "NSObject"),
    ("OSADictionary", "NSObject"),
    ("OSAScriptAssistantDataSource", "NSObject"),
    ("OSAScriptGenerator", "NSObject"),
    ("OSAScriptParser", "NSObject"),
    ("OSATerminologyManager", "NSObject"),
    ("OSAGlobalElement", "OSAScriptElement"),
    ("OSAHandlerElement", "OSAScriptElement"),
    ("OSALongCommentElement", "OSAScriptElement"),
    ("OSAPropertyElement", "OSAScriptElement"),
    ("OSAScriptObjectElement", "OSAScriptElement"),
    ("OSATextElement", "OSAScriptElement"),
    ("OSAEventHandlerElement", "OSAHandlerElement"),
]
for (name, parent) in undeclared {
    guard let found = NSClassFromString(name) else { fatalError("no class \(name)") }
    check(class_getSuperclass(found).map(NSStringFromClass) == parent, "what \(name) comes from")
}
// The constants' values, as Apple's OSAKit has them on macOS 27.0.
check(OSAScriptErrorMessage == "OSAScriptErrorMessageKey", "error message")
check(OSAScriptErrorRange == "OSAScriptErrorRangeKey", "error range")
check(OSAStorageScriptType == "script", "script type")
print("OSAKit tests passed")

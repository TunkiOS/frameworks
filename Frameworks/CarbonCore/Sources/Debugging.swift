// Debugging: components with options that a debugger can list and change, failed assertions, and the names of
// result codes.
import CarbonCorePrivate
import Foundation

private enum DebugStatus {
    static let duplicateSignature: Int32 = -13881
    static let duplicateOption: Int32 = -13882
    static let badSignature: Int32 = -13883
    static let badOption: Int32 = -13884
    static let badName: Int32 = -13885
    static let noCallback: Int32 = -13886
    static let noMatch: Int32 = -13887
}

private typealias OptionProc = @convention(c) (Int32, UInt32, UnsafeMutablePointer<UInt8>?) -> Void
private typealias AssertProc = @convention(c) (UInt32, UInt32, UnsafePointer<CChar>?, UnsafePointer<CChar>?, UnsafePointer<CChar>?, UnsafePointer<CChar>?, Int, UnsafeMutableRawPointer?, UnsafePointer<UInt8>?) -> Void

private struct DebugComponent {
    var signature: UInt32
    var name: [UInt8]
    var callback: OptionProc
    var options: [(selector: Int32, name: [UInt8])] = []
}

private struct Debugger {
    var components: [DebugComponent] = []
    var assertHandler: AssertProc?
    var strings: [Int32: UnsafePointer<CChar>] = [:]
}

/// Writes a line to the log.
private func log(_ message: String) { NSLog("%@", message as NSString) }

private let debugger = Locked(Debugger())

private func store(_ name: [UInt8], _ string: UnsafeMutablePointer<UInt8>?) {
    guard let string else { return }
    string[0] = UInt8(name.count)
    for (index, byte) in name.enumerated() { string[index + 1] = byte }
}

// MARK: - Components

/// Adds a component that has options, and the function that gives and changes them.
@_cdecl("NewDebugComponent")
public func NewDebugComponent(_ componentSignature: UInt32, _ componentName: UnsafePointer<UInt8>?, _ componentCallback: UnsafeRawPointer?) -> Int32 {
    guard let componentName, let componentCallback else { return -50 }
    let component = DebugComponent(signature: componentSignature, name: Array(pascalBytes(componentName)), callback: unsafeBitCast(componentCallback, to: OptionProc.self))
    return debugger.with { debugger in
        guard !debugger.components.contains(where: { $0.signature == componentSignature }) else { return DebugStatus.duplicateSignature }
        debugger.components.append(component)
        return 0
    }
}

/// Adds an option to a component.
@_cdecl("NewDebugOption")
public func NewDebugOption(_ componentSignature: UInt32, _ optionSelectorNum: Int32, _ optionName: UnsafePointer<UInt8>?) -> Int32 {
    guard let optionName else { return -50 }
    let name = Array(pascalBytes(optionName))
    return debugger.with { debugger in
        guard let found = debugger.components.firstIndex(where: { $0.signature == componentSignature }) else { return DebugStatus.badSignature }
        guard !debugger.components[found].options.contains(where: { $0.selector == optionSelectorNum }) else { return DebugStatus.duplicateOption }
        debugger.components[found].options.append((optionSelectorNum, name))
        return 0
    }
}

/// Removes a component and its options.
@_cdecl("DisposeDebugComponent")
public func DisposeDebugComponent(_ componentSignature: UInt32) -> Int32 {
    debugger.with { debugger in
        guard let found = debugger.components.firstIndex(where: { $0.signature == componentSignature }) else { return DebugStatus.badSignature }
        debugger.components.remove(at: found)
        return 0
    }
}

/// The signature and name of the component at an index, from 1.
@_cdecl("GetDebugComponentInfo")
public func GetDebugComponentInfo(_ itemIndex: UInt32, _ componentSignature: UnsafeMutablePointer<UInt32>?, _ componentName: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let component = debugger.with({ itemIndex >= 1 && itemIndex <= $0.components.count ? $0.components[Int(itemIndex) - 1] : nil }) else { return DebugStatus.badSignature }
    componentSignature?.pointee = component.signature
    store(component.name, componentName)
    return 0
}

/// The number, name and setting of a component's option at an index, from 1.
@_cdecl("GetDebugOptionInfo")
public func GetDebugOptionInfo(_ itemIndex: UInt32, _ componentSignature: UInt32, _ optionSelectorNum: UnsafeMutablePointer<Int32>?, _ optionName: UnsafeMutablePointer<UInt8>?, _ optionSetting: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let component = component(componentSignature) else { return DebugStatus.badSignature }
    guard itemIndex >= 1, itemIndex <= component.options.count else { return DebugStatus.noMatch }
    let option = component.options[Int(itemIndex) - 1]
    optionSelectorNum?.pointee = option.selector
    store(option.name, optionName)
    let ask: UInt32 = 1
    if let optionSetting { component.callback(option.selector, ask, optionSetting) }
    return 0
}

/// Changes the setting of a component's option.
@_cdecl("SetDebugOptionValue")
public func SetDebugOptionValue(_ componentSignature: UInt32, _ optionSelectorNum: Int32, _ newOptionSetting: UInt8) -> Int32 {
    guard let component = component(componentSignature) else { return DebugStatus.badSignature }
    guard component.options.contains(where: { $0.selector == optionSelectorNum }) else { return DebugStatus.badOption }
    var setting = newOptionSetting
    let change: UInt32 = 2
    component.callback(optionSelectorNum, change, &setting)
    return 0
}

private func component(_ signature: UInt32) -> DebugComponent? { debugger.with { $0.components.first { $0.signature == signature } } }

// MARK: - Assertions

/// Says that an assertion failed, to the installed handler or else in the log.
@_cdecl("DebugAssert")
public func DebugAssert(_ componentSignature: UInt32, _ options: UInt32, _ assertionString: UnsafePointer<CChar>?, _ exceptionLabelString: UnsafePointer<CChar>?, _ errorString: UnsafePointer<CChar>?, _ fileName: UnsafePointer<CChar>?, _ lineNumber: Int, _ value: UnsafeMutableRawPointer?) {
    func text(_ string: UnsafePointer<CChar>?) -> String { string.map { String(cString: $0) } ?? "" }
    var words = [text(assertionString)]
    if let value {
        let number = Int(bitPattern: value)
        let names = Int32(exactly: number).flatMap(StatusNames.names)
        words.append(names.map { "[\(number) = \($0)]" } ?? "[\(number)]")
    }
    words += [text(exceptionLabelString), text(errorString) + "[\(text(fileName)):\(lineNumber)]"]
    let message = "DebugAssert: " + words.filter { !$0.isEmpty }.joined(separator: " ")
    guard let handler = debugger.with({ $0.assertHandler }) else { return log(message) }
    let bytes = Array(message.utf8.prefix(255))
    ([UInt8(bytes.count)] + bytes).withUnsafeBufferPointer {
        handler(componentSignature, options, assertionString, exceptionLabelString, errorString, fileName, lineNumber, value, $0.baseAddress)
    }
}

/// Installs the function that shows failed assertions; none brings the log back.
@_cdecl("InstallDebugAssertOutputHandler")
public func InstallDebugAssertOutputHandler(_ handler: UnsafeRawPointer?) {
    debugger.with { $0.assertHandler = handler.map { unsafeBitCast($0, to: AssertProc.self) } }
}

// MARK: - Results

/// The names of a result code, "" for one that has none. The text stays for good.
@_cdecl("GetMacOSStatusErrorString")
public func GetMacOSStatusErrorString(_ err: Int32) -> UnsafePointer<CChar>? {
    debugger.with { debugger in
        if let kept = debugger.strings[err] { return kept }
        guard let names = StatusNames.names(of: err), let copy = strdup(names) else { return noText }
        debugger.strings[err] = UnsafePointer(copy)
        return UnsafePointer(copy)
    }
}

/// What a result code means. No explanations are kept here, so the text is "" for every code.
@_cdecl("GetMacOSStatusCommentString")
public func GetMacOSStatusCommentString(_ err: Int32) -> UnsafePointer<CChar>? { noText }

nonisolated(unsafe) private let noText = UnsafePointer<CChar>(strdup("")!)

/// The level of interruption the caller runs at, which is always that of a program's own code.
@_cdecl("TaskLevel")
public func TaskLevel() -> UInt32 { 0 }

/// Stops the program for a system error, with its number in the log.
@_cdecl("SysError")
public func SysError(_ errorCode: Int16) {
    log("System error \(errorCode)")
    abort()
}

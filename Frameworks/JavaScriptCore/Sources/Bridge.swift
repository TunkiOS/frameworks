import Foundation
import JavaScriptCorePrivate

// The functions of Internal.h that give the classes the private module's rules, in Foundation's types.

@_cdecl("JSCEnginePaths")
func enginePaths(_ framework: NSString?) -> NSArray {
    EngineLocation.candidates(environment: ProcessInfo.processInfo.environment, framework: framework as String?) as NSArray
}

@_cdecl("JSCExportedName")
func exportedName(_ selector: NSString) -> NSString { ExportNames.name(ofSelector: selector as String) as NSString }

@_cdecl("JSCRenaming")
func renaming(_ selector: NSString) -> NSArray? { ExportNames.renaming(inSelector: selector as String).map { [$0.selector, $0.name] } }

@_cdecl("JSCIsInitializer")
func isInitializer(_ selector: NSString) -> Bool { ExportNames.isInitializer(selector as String) }

@_cdecl("JSCReturnsOwned")
func returnsOwned(_ selector: NSString) -> Bool { ExportNames.returnsOwned(selector as String) }

@_cdecl("JSCToInt32")
func toInt32(_ number: Double) -> Int32 { NumberConversion.int32(number) }

@_cdecl("JSCToClampedInt64")
func toClampedInt64(_ number: Double) -> Int64 { NumberConversion.clampedInt64(number) }

@_cdecl("JSCToClampedUInt64")
func toClampedUInt64(_ number: Double) -> UInt64 { NumberConversion.clampedUInt64(number) }

@_cdecl("JSCEncodings")
func encodings(_ method: NSString) -> NSArray { NativeType.encodings(ofMethod: method as String) as NSArray }

/// The letter for a type that Internal.h lists, or 0, and the class of an object.
@_cdecl("JSCKind")
func kind(_ encoding: NSString, _ className: UnsafeMutablePointer<Unmanaged<NSString>?>?) -> CChar {
    guard let type = NativeType(encoding: encoding as String) else { return 0 }
    let letter: Unicode.Scalar
    switch type {
    case .void: letter = "v"
    case .boolean: letter = "B"
    case .integer(1, let isSigned): letter = isSigned ? "c" : "C"
    case .integer(2, let isSigned): letter = isSigned ? "s" : "S"
    case .integer(_, let isSigned): letter = isSigned ? "i" : "I"
    case .long(let isSigned): letter = isSigned ? "q" : "Q"
    case .float: letter = "f"
    case .double: letter = "d"
    case .object(let name):
        letter = "@"
        className?.pointee = name.map { Unmanaged.passRetained($0 as NSString).autorelease() }
    case .point: letter = "P"
    case .size: letter = "Z"
    case .rect: letter = "R"
    case .range: letter = "N"
    }
    return CChar(letter.value)
}

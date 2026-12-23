//
//  RBShader.swift
//  RenderBox

#if !canImport(ObjectiveC)
public import Foundation
public import RenderBoxCxx

public class RBShaderLibrary: NSObject {
    public static let standard = RBShaderLibrary()
    public static func inBundle(_ bundle: Bundle) -> RBShaderLibrary { RBShaderLibrary() }
    public static func from(data: Data) -> RBShaderLibrary { RBShaderLibrary() }
    public static func from(url: URL) -> RBShaderLibrary { RBShaderLibrary() }
}

public struct RBShaderArgument {
    public var type: UInt32 = 0
    public var flags: UInt32 = 0
    public var count: UInt = 0
    public var bytes: UnsafeMutableRawPointer?
    public var colorSpace: Int32 = 0
}

public class RBShader: NSObject, NSCopying {
    public var type: Int32 = 0
    public var numberOfArguments: UInt { 0 }

    public init(library: RBShaderLibrary, function: String) {}

    private override init() {}

    public func copy(with zone: NSZone?) -> Any {
        let copy = RBShader()
        copy.type = type
        return copy
    }

    public func argument(at index: UInt) -> RBShaderArgument { RBShaderArgument() }
    public func setBytes(_ bytes: UnsafeRawPointer?, at index: UInt, type: UInt32, count: UInt, flags: UInt32) {}
    public func setData(_ data: Data, at index: UInt, type: UInt32, flags: UInt32) {}
    public func setColorSpace(_ space: RBColor.ColorSpace, at index: UInt) {}

    public func encodedData(for delegate: (any RBEncoderDelegate)?) throws -> Data {
        throw CocoaError(.featureUnsupported)
    }

    public static func decodedObject(with data: Data, delegate: (any RBDecoderDelegate)?) throws -> Any {
        throw CocoaError(.featureUnsupported)
    }
}

public protocol RBEncoderDelegate: AnyObject {}
public protocol RBDecoderDelegate: AnyObject {}

private final class EmptyArchiveDelegate: RBEncoderDelegate, RBDecoderDelegate {}

public func RBArchiveDelegate(_ flags: UInt32) -> any RBEncoderDelegate & RBDecoderDelegate {
    EmptyArchiveDelegate()
}
#endif

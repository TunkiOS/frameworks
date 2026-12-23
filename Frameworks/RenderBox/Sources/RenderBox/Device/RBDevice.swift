//
//  RBDevice.swift
//  RenderBox

#if !canImport(ObjectiveC)
#if canImport(Dispatch)
public import Dispatch
#endif
public import Foundation

public class RBDevice: NSObject {
    public class func sharedDefault() -> RBDevice? { nil }

    public class func allDevices() -> [RBDevice] { [] }

    public class func isSupported() -> Bool { false }

    #if canImport(Dispatch)
    public func compileShader(
        _ shader: RBShader,
        completionQueue queue: DispatchQueue?,
        handler: ((Error?) -> Void)? = nil
    ) {
        guard let handler else { return }
        (queue ?? .main).async {
            handler(CocoaError(.featureUnsupported))
        }
    }
    #endif

    public func compileShader(_ shader: RBShader) throws {
        throw CocoaError(.featureUnsupported)
    }
}
#endif

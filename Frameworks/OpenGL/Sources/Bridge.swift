import Foundation
import IOSurface
import OpenGLPrivate

// The private module, for the C of this framework.

@c(OpenGLNames) func names(_ name: UnsafePointer<CChar>, _ body: @convention(block) (UnsafePointer<CChar>) -> Bool) {
    for candidate in EngineFunctions.names(for: String(cString: name)) where candidate.withCString(body) { return }
}

@c(OpenGLText) func text(_ index: Int32, _ isCore: Bool, _ engine: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>? {
    let engine = String(cString: engine)
    return strdup(index == 0 ? ContextDescription.version(isCore: isCore, engine: engine)
        : index == 1 ? ContextDescription.shadingLanguageVersion(isCore: isCore) : ContextDescription.extensions(engine: engine))
}

@c(OpenGLLimit) func limit(_ name: UInt32, _ isCore: Bool) -> Int32 { ContextDescription.limit(of: name, isCore: isCore) ?? -1 }

@c(OpenGLFittedProgram) func fittedProgram(_ text: UnsafePointer<CChar>, _ length: Int) -> UnsafeMutablePointer<CChar>? {
    let bytes = UnsafeRawBufferPointer(start: text, count: length)
    return AssemblyProgram.fitted(String(decoding: bytes, as: UTF8.self)).flatMap { strdup($0) }
}

@c(OpenGLPixelSize) func pixelSize(_ format: UInt32, _ type: UInt32) -> Int32 {
    (try? PixelLayout(format: format, type: type)).map { Int32($0.bytesPerPixel) } ?? 0
}

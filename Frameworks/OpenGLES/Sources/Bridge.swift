import CoreGraphics
import Foundation
import IOSurface
import OpenGLESPrivate

// The private module, for Engine.m, Fitted.m and Context.m.

@c(OpenGLESNames)
func names(_ name: UnsafePointer<CChar>, _ body: @convention(block) (UnsafePointer<CChar>) -> Bool) {
    for candidate in EngineFunctions.names(for: String(cString: name)) where candidate.withCString(body) { return }
}

@c(OpenGLESVersion)
func version(_ api: Int32, _ engine: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>? {
    strdup(ContextDescription.version(api: Int(api), engine: String(cString: engine)))
}

@c(OpenGLESShadingLanguageVersion)
func shadingLanguageVersion(_ api: Int32) -> UnsafeMutablePointer<CChar>? {
    ContextDescription.shadingLanguageVersion(api: Int(api)).flatMap { strdup($0) }
}

@c(OpenGLESExtensions)
func extensions(_ engine: UnsafePointer<CChar>, _ multisample: Bool) -> UnsafeMutablePointer<CChar>? {
    let added = ["GL_IMG_texture_compression_pvrtc"] + (multisample ? ["GL_APPLE_framebuffer_multisample"] : [])
    return strdup(ContextDescription.extensions(adding: added, to: String(cString: engine)))
}

@c(OpenGLESFittedShader)
func fittedShader(_ source: UnsafePointer<CChar>) -> UnsafeMutablePointer<CChar>? {
    ShaderSource.fitted(String(cString: source)).flatMap { strdup($0) }
}

@c(OpenGLESDecodePVRTC)
func decodePVRTC(_ data: UnsafeRawPointer, _ size: Int, _ width: Int32, _ height: Int32, _ bitsPerPixel: Int32) -> UnsafeMutableRawPointer? {
    let bytes = UnsafeRawBufferPointer(start: data, count: max(size, 0))
    guard let texture = PVRTCTexture(bytes, width: Int(width), height: Int(height), bitsPerPixel: Int(bitsPerPixel)) else { return nil }
    let pixels = texture.pixels(width: Int(width), height: Int(height))
    guard let copy = malloc(pixels.count) else { return nil }
    pixels.withUnsafeBytes { copy.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
    return copy
}

@c(OpenGLESFrameWait)
func frameWait(_ now: Double, _ last: UnsafeMutablePointer<Double>) -> Double {
    let wait = FramePace.wait(now: now, last: last.pointee)
    last.pointee = wait.shown
    return wait.seconds
}

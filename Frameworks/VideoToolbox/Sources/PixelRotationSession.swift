import CoreVideo
import Foundation
import VideoToolboxPrivate

/// A session that turns and mirrors pictures.
final class PixelRotationSession: ReferenceObject, PropertySession {
    override class var typeID: CFTypeID { 0x56540004 }

    private let lock = NSLock()
    private let transfer = PictureTransfer()
    private var isInvalid = false
    private var rotation = PictureRotation()

    /// Runs a body with the session's state to itself, if the session is still valid.
    private func whileValid<Result>(_ body: () throws(Status) -> Result) throws(Status) -> Result {
        lock.lock()
        defer { lock.unlock() }
        guard !isInvalid else { throw .invalidSession }
        return try body()
    }

    func invalidate() {
        lock.lock()
        defer { lock.unlock() }
        isInvalid = true
    }

    func supportedProperties() throws(Status) -> [String: PropertyDescription] {
        try whileValid {
            [
                kVTPixelRotationPropertyKey_Rotation as String: .init(.enumeration(PictureRotation.Turn.allCases.map(\.rawValue))),
                kVTPixelRotationPropertyKey_FlipHorizontalOrientation as String: .init(.boolean),
                kVTPixelRotationPropertyKey_FlipVerticalOrientation as String: .init(.boolean),
            ]
        }
    }

    func property(_ key: String) throws(Status) -> AnyObject? {
        try whileValid { () throws(Status) in
            switch key as CFString {
            case kVTPixelRotationPropertyKey_Rotation: return rotation.turn.rawValue as NSString
            case kVTPixelRotationPropertyKey_FlipHorizontalOrientation: return rotation.flipsHorizontally as NSNumber
            case kVTPixelRotationPropertyKey_FlipVerticalOrientation: return rotation.flipsVertically as NSNumber
            default: throw .propertyNotSupported
            }
        }
    }

    func setProperty(_ key: String, to value: AnyObject?) throws(Status) {
        // QUIRK: a flip is a CFBoolean: the number 1 is refused. Observed with VTSessionSetProperty on
        // macOS 27.0.1; runPixelRotationTests pins it.
        func flag() throws(Status) -> Bool {
            guard let value else { return false }
            guard CFGetTypeID(value) == CFBooleanGetTypeID() else { throw .parameter }
            return value.isEqual(kCFBooleanTrue)
        }
        try whileValid { () throws(Status) in
            switch key as CFString {
            case kVTPixelRotationPropertyKey_Rotation:
                let name = value == nil ? PictureRotation.Turn.none.rawValue : value as? String
                guard let turn = name.flatMap(PictureRotation.Turn.init) else { throw .parameter }
                rotation.turn = turn
            case kVTPixelRotationPropertyKey_FlipHorizontalOrientation: rotation.flipsHorizontally = try flag()
            case kVTPixelRotationPropertyKey_FlipVerticalOrientation: rotation.flipsVertically = try flag()
            default: throw .propertyNotSupported
            }
        }
    }

    func rotate(_ source: CVPixelBuffer, into destination: CVPixelBuffer) throws(Status) {
        try whileValid { () throws(Status) in
            guard source !== destination else { throw .pixelRotationNotSupported }
            do throws(Status) {
                try withPicture(source, readOnly: true) { (input) throws(Status) in
                    try withPicture(destination, readOnly: false) { (output) throws(Status) in
                        try transfer.rotate(input, by: rotation, into: output)
                    }
                }
            } catch {
                throw .pixelRotationNotSupported
            }
            CVBufferPropagateAttachments(source, destination)
            // QUIRK: the clean aperture and the pixels' shape aren't passed on, even if nothing turns.
            // Observed with VTPixelRotationSession on macOS 27.0.1; runPixelRotationTests pins it.
            CVBufferRemoveAttachment(destination, kCVImageBufferCleanApertureKey)
            CVBufferRemoveAttachment(destination, kCVImageBufferPixelAspectRatioKey)
            let from = PictureFormat(pixelFormatType: CVPixelBufferGetPixelFormatType(source))
            if from == .bgra8, PictureFormat(pixelFormatType: CVPixelBufferGetPixelFormatType(destination))?.isYUV == true {
                CVBufferSetAttachment(destination, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, .shouldPropagate)
            }
        }
    }
}

/// Makes a session that turns pictures; the caller releases it.
@c(VTPixelRotationSessionCreate)
public func pixelRotationSessionCreate(_ allocator: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        out.pointee = retained(PixelRotationSession())
    }
}

/// Ends a session: every later use of it fails.
@c(VTPixelRotationSessionInvalidate)
public func pixelRotationSessionInvalidate(_ session: UnsafeRawPointer?) {
    object(session, as: PixelRotationSession.self)?.invalidate()
}

/// The type identifier of pixel rotation sessions.
@c(VTPixelRotationSessionGetTypeID)
public func pixelRotationSessionGetTypeID() -> CFTypeID {
    PixelRotationSession.typeID
}

/// Turns a picture into another buffer, in that buffer's format and size.
@c(VTPixelRotationSessionRotateImage)
public func pixelRotationSessionRotateImage(
    _ session: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ destination: UnsafeRawPointer?
) -> OSStatus {
    status { () throws(Status) in
        guard let session = object(session, as: PixelRotationSession.self), let source = pixelBuffer(source),
              let destination = pixelBuffer(destination)
        else { throw .parameter }
        try session.rotate(source, into: destination)
    }
}

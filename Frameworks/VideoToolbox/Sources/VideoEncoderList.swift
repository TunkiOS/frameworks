import CoreFoundation
import Foundation
import VideoToolboxPrivate

/// Copies a list of the encoders there are, each a dictionary that says what it does.
@c(VTCopyVideoEncoderList)
public func copyVideoEncoderList(_ options: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        let encoders = EncoderCodec.allCases.filter(PictureEncoder.isAvailable).map { codec -> [String: Any] in
            var encoder: [String: Any] = [
                kVTVideoEncoderList_CodecType as String: codec.fourCharacterCode,
                kVTVideoEncoderList_CodecName as String: codec.codecName,
                kVTVideoEncoderList_EncoderID as String: codec.encoderIdentifier,
                kVTVideoEncoderList_EncoderName as String: codec.encoderName,
                kVTVideoEncoderList_DisplayName as String: codec.encoderName,
            ]
            if codec.isTemporal { encoder[kVTVideoEncoderList_SupportsFrameReordering as String] = true }
            return encoder
        }
        out.pointee = retained(encoders as NSArray)
    }
}

/// Copies the identifier and the properties of the encoder a session would have.
@c(VTCopySupportedPropertyDictionaryForEncoder)
public func copySupportedPropertyDictionaryForEncoder(
    _ width: Int32, _ height: Int32, _ codecType: UInt32, _ specification: UnsafeRawPointer?,
    _ identifierOut: UnsafeMutablePointer<UnsafeRawPointer?>?, _ propertiesOut: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        let codec = try encoderCodec(width: width, height: height, codecType: codecType, specification: cfValue(specification) as? [String: Any])
        identifierOut?.pointee = retained(codec.encoderIdentifier as NSString)
        propertiesOut?.pointee = retained(EncoderProperties.supported(by: codec).mapValues(\.dictionary) as NSDictionary)
    }
}

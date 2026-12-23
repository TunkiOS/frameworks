import CoreMedia
import CoreMediaPrivate
import Foundation

/// What the extensions of a text format say. QuickTime's own text and the 3GPP's differ in a few keys.
private struct TextFormat {
    let extensions: NSDictionary
    let isQuickTime: Bool

    init(_ reference: AnyObject?) throws(MediaError) {
        guard let format = format(reference), format.mediaType == kCMMediaType_Text || format.mediaType == kCMMediaType_Subtitle else {
            throw .badFormat
        }
        (extensions, isQuickTime) = (format.extensions ?? [:], format.subType == kCMTextFormatType_QTText)
    }

    func dictionary(_ key: CFString) throws(MediaError) -> NSDictionary {
        guard let value = extensions[key] as? NSDictionary else { throw .badFormat }
        return value
    }
}

private func number(_ key: CFString, in dictionary: NSDictionary) throws(MediaError) -> NSNumber {
    guard let number = dictionary[key] as? NSNumber else { throw .badFormat }
    return number
}

@_cdecl("CMTextFormatDescriptionGetDisplayFlags") @implementation
public func CMTextFormatDescriptionGetDisplayFlags(_ desc: CMFormatDescription, _ displayFlagsOut: UnsafeMutablePointer<CMTextDisplayFlags>) -> OSStatus {
    status { () throws(MediaError) in
        let flags = try number(kCMTextFormatDescriptionExtension_DisplayFlags, in: try TextFormat(desc).extensions)
        if isMissing(displayFlagsOut) { throw .badFormat }
        displayFlagsOut.pointee = flags.uint32Value
    }
}

@_cdecl("CMTextFormatDescriptionGetJustification") @implementation
public func CMTextFormatDescriptionGetJustification(_ desc: CMFormatDescription,
                                                    _ horizontaJustificationlOut: UnsafeMutablePointer<CMTextJustificationValue>?,
                                                    _ verticalJustificationOut: UnsafeMutablePointer<CMTextJustificationValue>?) -> OSStatus {
    status { () throws(MediaError) in
        let text = try TextFormat(desc)
        if text.isQuickTime {
            horizontaJustificationlOut?.pointee = try number(kCMTextFormatDescriptionExtension_TextJustification, in: text.extensions).int8Value
            verticalJustificationOut?.pointee = CMTextJustificationValue(kCMTextJustification_left_top)
        } else {
            horizontaJustificationlOut?.pointee = try number(kCMTextFormatDescriptionExtension_HorizontalJustification, in: text.extensions).int8Value
            verticalJustificationOut?.pointee = try number(kCMTextFormatDescriptionExtension_VerticalJustification, in: text.extensions).int8Value
        }
    }
}

@_cdecl("CMTextFormatDescriptionGetDefaultTextBox") @implementation
public func CMTextFormatDescriptionGetDefaultTextBox(_ desc: CMFormatDescription, _ originIsAtTopLeft: Bool, _ heightOfTextTrack: CGFloat,
                                                     _ defaultTextBoxOut: UnsafeMutablePointer<CGRect>) -> OSStatus {
    status { () throws(MediaError) in
        let box = try TextFormat(desc).dictionary(kCMTextFormatDescriptionExtension_DefaultTextBox)
        func side(_ key: CFString) throws(MediaError) -> CGFloat { CGFloat(try number(key, in: box).doubleValue) }
        let top = try side(kCMTextFormatDescriptionRect_Top), left = try side(kCMTextFormatDescriptionRect_Left)
        let bottom = try side(kCMTextFormatDescriptionRect_Bottom), right = try side(kCMTextFormatDescriptionRect_Right)
        if isMissing(defaultTextBoxOut) { throw .badFormat }
        // QUIRK: measured from below, the origin is still the upper corner. Observed on macOS 27.0; Tests/main.m pins it.
        defaultTextBoxOut.pointee = CGRect(x: left, y: originIsAtTopLeft ? top : heightOfTextTrack - top, width: right - left, height: bottom - top)
    }
}

@_cdecl("CMTextFormatDescriptionGetDefaultStyle") @implementation
public func CMTextFormatDescriptionGetDefaultStyle(_ desc: CMFormatDescription, _ localFontIDOut: UnsafeMutablePointer<UInt16>?,
                                                   _ boldOut: UnsafeMutablePointer<DarwinBoolean>?, _ italicOut: UnsafeMutablePointer<DarwinBoolean>?,
                                                   _ underlineOut: UnsafeMutablePointer<DarwinBoolean>?, _ fontSizeOut: UnsafeMutablePointer<CGFloat>?,
                                                   _ colorComponentsOut: UnsafeMutablePointer<CGFloat>?) -> OSStatus {
    status { () throws(MediaError) in
        let text = try TextFormat(desc), style = try text.dictionary(kCMTextFormatDescriptionExtension_DefaultStyle)
        if let localFontIDOut { localFontIDOut.pointee = try number(kCMTextFormatDescriptionStyle_Font, in: style).uint16Value }
        if boldOut != nil || italicOut != nil || underlineOut != nil {
            // The bits of a QuickDraw face.
            let face = try number(kCMTextFormatDescriptionStyle_FontFace, in: style).intValue
            boldOut?.pointee = DarwinBoolean(face & 1 != 0)
            italicOut?.pointee = DarwinBoolean(face & 2 != 0)
            underlineOut?.pointee = DarwinBoolean(face & 4 != 0)
        }
        if let fontSizeOut { fontSizeOut.pointee = CGFloat(try number(kCMTextFormatDescriptionStyle_FontSize, in: style).doubleValue) }
        guard let colorComponentsOut else { return }
        guard let color = style[kCMTextFormatDescriptionStyle_ForegroundColor] as? NSDictionary else { throw .badFormat }
        let keys = [kCMTextFormatDescriptionColor_Red, kCMTextFormatDescriptionColor_Green, kCMTextFormatDescriptionColor_Blue]
        for (index, key) in keys.enumerated() {
            colorComponentsOut[index] = CGFloat(try number(key, in: color).doubleValue) / (text.isQuickTime ? 65535 : 255)
        }
        colorComponentsOut[3] = text.isQuickTime ? 1 : CGFloat(try number(kCMTextFormatDescriptionColor_Alpha, in: color).doubleValue) / 255
    }
}

@_cdecl("CMTextFormatDescriptionGetFontName") @implementation
public func CMTextFormatDescriptionGetFontName(_ desc: CMFormatDescription, _ localFontID: UInt16,
                                               _ fontNameOut: AutoreleasingUnsafeMutablePointer<CFString?>) -> OSStatus {
    status { () throws(MediaError) in
        let text = try TextFormat(desc)
        let name = text.isQuickTime ? text.extensions[kCMTextFormatDescriptionExtension_DefaultFontName]
            : try text.dictionary(kCMTextFormatDescriptionExtension_FontTable)[String(localFontID)]
        guard let name = name as? NSString else { throw .badFormat }
        fontNameOut.pointee = name
    }
}

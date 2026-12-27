import CoreGraphics
internal import CoreTextPrivate
import Foundation

/// What a CTTypesetterRef is to: a shaped string.
final class NativeTypesetter: NSObject {
    let string: ShapedString

    init(_ string: ShapedString) { self.string = string }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.typesetter }
}

/// The type of typesetters.
@c(CTTypesetterGetTypeID)
public func typesetterTypeID() -> UInt { NativeTextTypeID.typesetter }

private func makeTypesetter(_ string: OpaquePointer?, level: UInt8? = nil) -> OpaquePointer? {
    guard let string: NSAttributedString = object(string) else { return nil }
    return retained(ShapedString(string, level: level).map(NativeTypesetter.init))
}

/// Shapes an attributed string, to make lines of.
@c(CTTypesetterCreateWithAttributedString)
public func createTypesetter(_ string: OpaquePointer?) -> OpaquePointer? { makeTypesetter(string) }

/// The same with options, which may say the way all of it runs; nil for a long string if that wasn't allowed.
@c(CTTypesetterCreateWithAttributedStringAndOptions)
public func createTypesetter(_ string: OpaquePointer?, options: OpaquePointer?) -> OpaquePointer? {
    let options = object(options, as: NSDictionary.self)
    // QUIRK: a string is long from 10241 UTF-16 units on, whatever is in it. Observed on macOS 27.0.1 with letters, words,
    // short lines, Hebrew and emoji; checkTypesetters pins it.
    guard object(string, as: NSAttributedString.self)?.length ?? 0 <= 10240 || (options?[kCTTypesetterOptionAllowUnboundedLayout] as? NSNumber)?.boolValue == true else { return nil }
    return makeTypesetter(string, level: options?.number(kCTTypesetterOptionForcedEmbeddingLevel).map { UInt8(Int($0) & 1) })
}

/// Makes a line of some characters, of all from the first on if the range has no length.
@c(CTTypesetterCreateLine)
public func createLine(_ typesetter: OpaquePointer?, _ range: CFRange) -> OpaquePointer? { createLine(typesetter, range, offset: 0) }

/// The same for a line that starts some way from where its tab stops are measured.
@c(CTTypesetterCreateLineWithOffset)
public func createLine(_ typesetter: OpaquePointer?, _ range: CFRange, offset: Double) -> OpaquePointer? {
    guard let string = object(typesetter, as: NativeTypesetter.self)?.string else { return nil }
    return retained(NativeLine(string.text.line(string.text.characters(range.location, range.length), offset: offset), of: string))
}

/// How many characters fit a width if the line ends after a word.
@c(CTTypesetterSuggestLineBreak)
public func suggestLineBreak(_ typesetter: OpaquePointer?, _ start: Int, _ width: Double) -> Int { suggestLineBreak(typesetter, start, width, offset: 0) }

/// The same for a line that starts some way from where its tab stops are measured.
@c(CTTypesetterSuggestLineBreakWithOffset)
public func suggestLineBreak(_ typesetter: OpaquePointer?, _ start: Int, _ width: Double, offset: Double) -> Int {
    object(typesetter, as: NativeTypesetter.self)?.string.text.lineLength(from: start, width: width, offset: offset) ?? 0
}

/// How many characters fit a width if the line may end after any.
@c(CTTypesetterSuggestClusterBreak)
public func suggestClusterBreak(_ typesetter: OpaquePointer?, _ start: Int, _ width: Double) -> Int { suggestClusterBreak(typesetter, start, width, offset: 0) }

/// The same for a line that starts some way from where its tab stops are measured.
@c(CTTypesetterSuggestClusterBreakWithOffset)
public func suggestClusterBreak(_ typesetter: OpaquePointer?, _ start: Int, _ width: Double, offset: Double) -> Int {
    object(typesetter, as: NativeTypesetter.self)?.string.text.lineLength(from: start, width: width, offset: offset, anywhere: true) ?? 0
}

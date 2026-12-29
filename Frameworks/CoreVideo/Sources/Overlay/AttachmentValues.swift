import CoreGraphics
import Foundation

// The module's interface lists the standard types that are values of attachments (numbers, strings, dates and the
// like) without the two members that make each one so: a conformance has to have them, so each type has them here,
// outside the module's public interface, until they are written.

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Bool {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Int {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Int8 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Int16 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Int32 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Int64 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.UInt {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.UInt8 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.UInt16 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.UInt32 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.UInt64 {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Float {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.Double {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreGraphics.CGFloat {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Swift.String {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation.Data {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation.Date {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation.URL {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension Foundation.UUID {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

@available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
extension CoreGraphics.CGColorSpace {
    @_spi(Placeholders) public static func makeFromRawAttachmentValue(_ repr: CVAttachmentRawValue) -> Self? { fatalError("not implemented") }
    @_spi(Placeholders) public var rawAttachmentValueRepresentation: CVAttachmentRawValue { fatalError("not implemented") }
}

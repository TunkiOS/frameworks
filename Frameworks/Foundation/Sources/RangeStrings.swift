import FoundationPrivate
import ObjectiveC

// Convert values at the Objective-C boundary. Range operations themselves
// require no Objective-C or Foundation runtime.

/// Formats a range as an autoreleased NSString.
@c(NSStringFromRange)
public func stringFromRange(_ range: NSRange) -> UnsafeMutableRawPointer? {
    makeNSString(RangeValue(location: range.location, length: range.length).string)
}

func makeNSString(_ text: String) -> UnsafeMutableRawPointer? {
    let selector = sel_registerName("stringWithUTF8String:")
    guard let cls = objc_lookUpClass("NSString"),
          let method = class_getClassMethod(cls, selector) else { return nil }
    typealias CreateString = @convention(c) (AnyClass, Selector, UnsafePointer<CChar>) -> UnsafeMutableRawPointer?
    let create = unsafeBitCast(method_getImplementation(method), to: CreateString.self)
    return text.withCString { create(cls, selector, $0) }
}

/// Reads the first two integer values from an NSString.
@c(NSRangeFromString)
public func rangeFromString(_ string: UnsafeMutableRawPointer?) -> NSRange {
    let range = RangeValue(string: readNSString(string))
    return NSRange(location: range.location, length: range.length)
}

func readNSString(_ string: UnsafeMutableRawPointer?) -> String {
    guard let string else { return "" }
    let object = Unmanaged<AnyObject>.fromOpaque(string).takeUnretainedValue()
    let lengthSelector = sel_registerName("length")
    let characterSelector = sel_registerName("characterAtIndex:")
    guard let cls = object_getClass(object),
          let lengthMethod = class_getInstanceMethod(cls, lengthSelector),
          let characterMethod = class_getInstanceMethod(cls, characterSelector) else {
        return ""
    }
    typealias ReadLength = @convention(c) (UnsafeMutableRawPointer, Selector) -> UInt
    typealias ReadCharacter = @convention(c) (UnsafeMutableRawPointer, Selector, UInt) -> UInt16
    let length = unsafeBitCast(method_getImplementation(lengthMethod), to: ReadLength.self)
    let character = unsafeBitCast(method_getImplementation(characterMethod), to: ReadCharacter.self)
    let units = (0..<length(string, lengthSelector)).map { character(string, characterSelector, $0) }
    return String(decoding: units, as: UTF16.self)
}

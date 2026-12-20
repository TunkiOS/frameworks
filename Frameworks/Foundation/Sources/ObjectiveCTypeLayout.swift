import FoundationPrivate

@c(NSGetSizeAndAlignment)
public func getSizeAndAlignment(_ encoding: UnsafePointer<CChar>, _ size: UnsafeMutablePointer<UInt>?, _ alignment: UnsafeMutablePointer<UInt>?) -> UnsafePointer<CChar> {
    guard let layout = ObjectiveCTypeLayout(encoding: String(cString: encoding)) else {
        raiseInvalidArgument("Invalid Objective-C type encoding")
    }
    size?.pointee = UInt(layout.size)
    alignment?.pointee = UInt(layout.alignment)
    return encoding.advanced(by: layout.consumedBytes)
}

import Foundation

@c @implementation
public func _sl_dlopen(_ paths: UnsafePointer<UnsafePointer<CChar>?>, _ error: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?) -> UnsafeMutableRawPointer? {
    var messages: [String] = []
    var next = paths
    while let path = next.pointee {
        if let handle = dlopen(path, RTLD_LAZY | RTLD_FIRST) { return handle }
        if let message = dlerror() { messages.append(String(cString: message)) }
        next += 1
    }
    error?.pointee = strdup(messages.joined(separator: "\n"))
    return nil
}

@c @implementation
public func _sl_dlopen_audited(_ paths: UnsafePointer<UnsafePointer<CChar>?>) -> UnsafeMutableRawPointer? {
    _sl_dlopen(paths, nil)
}

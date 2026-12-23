// Starting an application from Swift: the older UIApplicationMain overload
// and the entry point an application delegate marked @main gets. Both go to
// the Objective-C UIApplicationMain, which makes the application and its
// delegate and runs the main run loop, never returning.
import Foundation

/// Starts the application as the C function does; the arguments are read as
/// that function reads them. It does not return.
@available(swift, deprecated: 4.2, message: "Use the overload of UIApplicationMain where the type of the second parameter is UnsafeMutablePointer<UnsafeMutablePointer<Int8>?>, which is the same as the type of CommandLine.unsafeArgv.")
@available(watchOS, deprecated: 2.0, message: "Use the overload of UIApplicationMain where the type of the second parameter is UnsafeMutablePointer<UnsafeMutablePointer<Int8>?>, which is the same as the type of CommandLine.unsafeArgv.")
@available(watchOS, unavailable)
public func UIApplicationMain(_ argc: Swift.Int32, _ argv: Swift.UnsafeMutablePointer<Swift.UnsafeMutablePointer<Swift.Int8>>!, _ principalClassName: Swift.String?, _ delegateClassName: Swift.String?) -> Swift.Int32 {
  // The two pointer types have the same layout; only the optionality of the elements differs.
  let arguments = UnsafeMutableRawPointer(argv!).assumingMemoryBound(to: Swift.UnsafeMutablePointer<CChar>?.self)
  return UIKit.UIApplicationMain(argc, arguments, principalClassName, delegateClassName)
}

@available(iOS 2.0, *)
@available(watchOS, unavailable)
extension UIApplicationDelegate {
  /// The entry point of an application whose delegate is this type: starts
  /// the application with the process's arguments, the principal class from
  /// the information property list, and this class as the delegate's.
  @available(iOS 2.0, *)
  @available(watchOS, unavailable)
  @_alwaysEmitIntoClient @_Concurrency.MainActor @preconcurrency public static func main() {
    let delegateClass: AnyClass = Self.self as! AnyClass
    _ = UIKit.UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(delegateClass))
  }
}

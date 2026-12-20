#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
/// The platform's color class, as the framework's Swift API names it.
public typealias SKColor = NSColor
#else
import UIKit
/// The platform's color class, as the framework's Swift API names it.
public typealias SKColor = UIColor
#endif

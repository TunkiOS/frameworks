//
//  NamedColor.swift
//  SwiftUI
//
//  Status: Implemented
//
//  Colors from asset catalogs, by name, through AppKit or UIKit.

#if os(macOS) || os(iOS) || os(visionOS)
public import Foundation
public import SwiftUICore
#if os(macOS)
import AppKit
#else
import UIKit
#endif

@available(SwiftUI_v1_0, *)
extension Color {
    /// Creates a color from a color set that you indicate by name.
    public init(_ name: String, bundle: Bundle? = nil) {
        #if os(macOS)
        if let color = NSColor(named: NSColor.Name(name), bundle: bundle ?? .main) {
            self.init(nsColor: color)
            return
        }
        #else
        if let color = UIColor(named: name, in: bundle ?? .main, compatibleWith: nil) {
            self.init(uiColor: color)
            return
        }
        #endif
        self = name == "AccentColor" ? .accentColor : .gray
    }
}
#endif

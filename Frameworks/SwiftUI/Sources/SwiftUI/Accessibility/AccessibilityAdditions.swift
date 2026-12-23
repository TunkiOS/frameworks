//
//  AccessibilityAdditions.swift
//  SwiftUI
//
//  Audited for 6.5.4
//  Status: Complete
//  ID: F0090706A080B6CC8EC7D33D6ADC922D (SwiftUI)

import Foundation
import SwiftUICore
#if canImport(ObjectiveC)
import ObjectiveC
#endif
import CSwiftUI

// MARK: - NSObject + AccessibilityNode

#if canImport(ObjectiveC)
@objc(SwiftUIAccessibilityPrivate)
#endif
extension NSObject {
    var accessibilityNodeForPlatformElement: AccessibilityNode? {
        get {
            #if canImport(ObjectiveC)
            objc_getAssociatedObject(
                self,
                &accessibilityNodeForPlatformElementKey
            ) as? AccessibilityNode
            #else
            _swiftUIPlatformUnimplementedFailure()
            #endif
        }
        set {
            #if canImport(ObjectiveC)
            objc_setAssociatedObject(
                self,
                &accessibilityNodeForPlatformElementKey,
                newValue,
                .OBJC_ASSOCIATION_ASSIGN
            )
            #else
            _swiftUIPlatformUnimplementedFailure()
            #endif
        }
    }
}

private var accessibilityNodeForPlatformElementKey: UInt8 = 0

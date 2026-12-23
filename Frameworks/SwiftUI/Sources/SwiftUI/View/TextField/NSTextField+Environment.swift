//
//  NSTextField+Environment.swift
//  SwiftUI
//
//  Audited for 6.5.4
//  Status: WIP

#if os(macOS)
import SwiftUICore

// MARK: - NSTextField + Environment

extension NSTextField {
    func update(in environment: EnvironmentValues, axis: Axis) -> Bool {
        _swiftUIUnimplementedWarning()
        return false
    }
}
#endif

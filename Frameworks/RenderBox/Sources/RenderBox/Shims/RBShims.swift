//
//  RBShims.swift
//  RenderBox

/// A type that identifies the underlying RenderBox implementation vendor.
///
/// Use ``renderBoxVendor`` to check which vendor is active at runtime.
public struct RenderBoxVendor: RawRepresentable, CaseIterable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    /// RenderBox — the open source implementation by OpenSwiftUIProject.
    public static let orb = RenderBoxVendor(rawValue: "org.swiftui.RenderBox")

    /// Apple's private RenderBox framework.
    public static let rb = RenderBoxVendor(rawValue: "com.apple.RenderBox")

    public static var allCases: [RenderBoxVendor] { [.orb, .rb] }
}


public let renderBoxVendor = RenderBoxVendor.orb

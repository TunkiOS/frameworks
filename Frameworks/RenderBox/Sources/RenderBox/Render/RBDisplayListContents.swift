//
//  RBDisplayListContents.swift
//  RenderBox
//

#if !canImport(ObjectiveC)
public import Foundation
public import CoreGraphics

public struct RBDisplayListRenderKey: RawRepresentable, Hashable, Sendable {
    public var rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let rasterizationScale = RBDisplayListRenderKey(rawValue: "rasterizationscale")
}

public protocol RBDisplayListContents: AnyObject {
    var empty: Bool { get }
    var boundingRect: CGRect { get }
    var xmlDescription: String { get }
    func isEmpty() -> Bool
    func render(in context: CGContext, options: Any?)
}
#endif

//
//  RBDisplayListPredicate.swift
//  RenderBox

#if !canImport(ObjectiveC)
public import Foundation

public class RBDisplayListPredicate: NSObject {
    public var invertsResult: Bool = false

    public func removeAll() {}

    public func addCondition(withFill color: RBColor, colorSpace: RBColor.ColorSpace) {}

    public func copyFilteredDisplayList(_ list: any RBDisplayListContents) -> any RBDisplayListContents {
        list
    }
}
#endif

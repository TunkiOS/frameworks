//
//  RBDisplayListTransform.swift
//  RenderBox

#if !canImport(ObjectiveC)
public import Foundation

public class RBDisplayListTransform: NSObject {
    public func removeAll() {
        _openRenderBoxUnimplementedFailure()
    }

    public func addColorReplacement(from fromColor: RBColor, to toColor: RBColor, colorSpace: RBColor.ColorSpace) {
        _openRenderBoxUnimplementedFailure()
    }

    public func copyApplying(toDisplayList list: any RBDisplayListContents) -> any RBDisplayListContents {
        _openRenderBoxUnimplementedFailure()
    }
}
#endif

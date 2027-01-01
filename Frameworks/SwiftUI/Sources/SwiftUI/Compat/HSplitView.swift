//
//  HSplitView.swift
//  SwiftUI
//
//  Status: Partial
//
//  HSplitView: panes side by side with a separator to drag between each pair.
//  Widths are shares of the width offered, even to start with; a pane's own
//  minimum and maximum widths are not used. The view has a body, where the
//  SDK's is a primitive view.

import Foundation
#if os(macOS)
public import SwiftUICore

/// Side-by-side panes with draggable separators.
public struct HSplitView<Content: View>: View {
    private let content: Content

    /// Creates a split view whose panes are the given views, left to right.
    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    /// The panes in a row, with a draggable separator between each pair.
    public var body: some View {
        _VariadicView.Tree(HorizontalSplitRoot()) { content }
    }
}

private struct HorizontalSplitRoot: _VariadicView.UnaryViewRoot {
    func body(children: _VariadicView.Children) -> some View {
        HorizontalSplitPanes(children: children)
    }
}

private struct HorizontalSplitPanes: View {
    let children: _VariadicView.Children
    @State private var positions = HorizontalSplitPositions()
    @GestureState private var preview: HorizontalSplitPositions? = nil

    var body: some View {
        GeometryReader { geometry in
            let count = children.count
            let width = max(0, geometry.size.width - CGFloat(max(0, count - 1)))
            let edges = (preview ?? positions).edges(count: count)
            HStack(spacing: 0) {
                ForEach(children.indices, id: \.self) { index in
                    children[index]
                        .frame(width: width * (edges[index + 1] - edges[index]))
                        .clipped()
                    if index + 1 < count {
                        Color.secondary.opacity(0.4)
                            .frame(width: 1)
                            .overlay {
                                Color.clear.frame(width: 7).contentShape(Rectangle())
                                    .gesture(drag(index + 1, width: width))
                            }
                            .zIndex(1)
                    }
                }
            }
        }
    }

    private func drag(_ index: Int, width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .updating($preview) { value, state, _ in
                state = positions.dragging(index, count: children.count, width: width, by: value.translation.width)
            }
            .onEnded { value in
                positions = positions.dragging(index, count: children.count, width: width, by: value.translation.width)
            }
    }
}
#endif

/// The separator positions of a horizontal split, kept as fractions of the
/// available width so that resizing the window preserves the user's split.
/// When the pane count changes, the separators start evenly spaced again.
/// It has no platform dependency, so it sits outside the macOS-only code.
struct HorizontalSplitPositions {
    private var fractions: [CGFloat] = []

    /// The left edge of each pane followed by the right edge of the last one,
    /// as fractions from 0 to 1; empty when there are no panes.
    func edges(count: Int) -> [CGFloat] {
        guard count > 0 else { return [] }
        if fractions.count == count + 1 { return fractions }
        return (0...count).map { CGFloat($0) / CGFloat(count) }
    }

    /// The positions after moving separator `index` by `distance` points in a
    /// row `width` points wide, kept between its two neighbours.
    func dragging(_ index: Int, count: Int, width: CGFloat, by distance: CGFloat) -> Self {
        guard index > 0, index < count, width > 0, width.isFinite, distance.isFinite else { return self }
        var result = self
        let edges = edges(count: count)
        result.fractions = edges
        let target = edges[index] + distance / width
        result.fractions[index] = min(edges[index + 1], max(edges[index - 1], target))
        return result
    }
}

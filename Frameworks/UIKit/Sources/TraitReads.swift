import Foundation

/// Runs what a view or a controller does for itself (laying out, drawing, making its constraints, hearing of a change) with its
/// traits as the current ones, and notes which traits are read meanwhile.
///
/// QUIRK: dynamic colors that such code resolves, or draws with, are those of the view's own style; and when a trait changes that the
/// code read, of whatever collection, the view is laid out, drawn or given constraints again, and not when others change. Comparing
/// two collections reads none. Observed by changing one trait at a time under views that read one each, on Mac Catalyst 27.0,
/// pinned by runTraitReadTests.
@MainActor
enum TraitReads {
    /// What the code is for, which is done again when a trait it read changes.
    enum Purpose: CaseIterable { case layout, drawing, constraints, properties }

    /// The traits read by what runs now, for each of those running inside another.
    nonisolated(unsafe) private static var open: [Set<String>] = []

    /// Notes that a trait of a collection is read.
    nonisolated static func note(_ identifier: String) {
        guard Thread.isMainThread, !open.isEmpty else { return }
        open[open.count - 1].insert(identifier)
    }

    /// Runs the work of a view, and keeps the traits it read.
    static func run(_ purpose: Purpose, for view: UIView, _ work: () -> Void) {
        open.append([])
        TraitEnvironments.asCurrent(for: view, work)
        let read = open.removeLast()
        if read.isEmpty { view.record.traitsRead[purpose] = nil } else { view.record.traitsRead[purpose] = read }
    }

    /// Marks a view for what read a trait that changed.
    static func changed(from previous: UITraitCollection, in view: UIView) {
        guard !view.record.traitsRead.isEmpty else { return }
        let changed = view.traitCollection.values.changed(from: previous.values)
        for (purpose, read) in view.record.traitsRead where !read.isDisjoint(with: changed) {
            switch purpose {
            case .layout: view.setNeedsLayout()
            case .drawing: view.setNeedsDisplay()
            case .constraints: view.setNeedsUpdateConstraints()
            case .properties: if #available(iOS 26.0, *) { view.setNeedsUpdateProperties() }
            }
        }
    }
}

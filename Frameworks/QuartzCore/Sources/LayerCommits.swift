import Foundation

/// Which layers have been committed: a layer is committed by the first transaction that ends, or flush, after it joined a tree, or at the main queue's next turn. A layer that has not been committed starts no implicit animations.
enum LayerCommits {
    nonisolated(unsafe) private static var pending: [CALayer] = []
    nonisolated(unsafe) private static var queued = false

    /// Notes that a layer, with its sublayers, has joined a tree.
    static func attach(_ layer: CALayer) {
        pending.append(layer)
        guard !queued else { return }
        queued = true
        DispatchQueue.main.async {
            queued = false
            commit()
        }
    }

    /// Commits the layers that joined a tree since the last commit.
    static func commit() {
        let layers = pending
        pending = []
        for layer in layers { layer.markCommitted() }
    }
}

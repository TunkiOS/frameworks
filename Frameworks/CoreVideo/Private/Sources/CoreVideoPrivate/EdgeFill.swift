extension BufferLayout.Plane {
    /// Repeats the outermost blocks of the picture over its edges.
    ///
    /// - Parameter first: The first pixel, with the memory of the edges around it.
    public func fillEdges(around first: UnsafeMutableRawPointer) {
        guard blocks > 0, rows > 0 else { return }
        for row in 0..<rows {
            let start = first + row * bytesPerRow
            for block in 0..<edges.left { (start - (block + 1) * bytesPerBlock).copyMemory(from: start, byteCount: bytesPerBlock) }
            let last = start + (blocks - 1) * bytesPerBlock
            for block in 0..<edges.right { (last + (block + 1) * bytesPerBlock).copyMemory(from: last, byteCount: bytesPerBlock) }
        }
        let left = first - edges.left * bytesPerBlock, length = (edges.left + blocks + edges.right) * bytesPerBlock
        for row in 0..<edges.top { (left - (row + 1) * bytesPerRow).copyMemory(from: left, byteCount: length) }
        let last = left + (rows - 1) * bytesPerRow
        for row in 0..<edges.bottom { (last + (row + 1) * bytesPerRow).copyMemory(from: last, byteCount: length) }
    }
}

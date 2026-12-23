/// The pages somebody was on, and which one of them it is now.
///
/// QUIRK: with less room than pages, it is the last ones that go, even if the current one is among them. With no room, none can be added.
/// Observed on macOS 27.0 with WebBackForwardList; `BackForwardTests` pins it.
public struct BackForwardPages<Page> {
    public private(set) var pages: [Page] = []
    private var index = -1
    public var capacity = 100 {
        didSet {
            guard pages.count > max(capacity, 0) else { return }
            pages.removeLast(pages.count - max(capacity, 0))
            index = min(index, pages.count - 1)
        }
    }

    public init() {}

    public var backCount: Int { max(index, 0) }
    public var forwardCount: Int { pages.count - 1 - index }

    /// Goes to a new page. Those that came after the current one are gone.
    public mutating func add(_ page: Page) {
        guard capacity > 0 else { return }
        pages.removeLast(forwardCount)
        if pages.count == capacity { pages.removeFirst() }
        pages.append(page)
        index = pages.count - 1
    }
    /// The page that is so many steps after the current one, or before it.
    public func page(at offset: Int) -> Page? {
        let (position, isOverflow) = index.addingReportingOverflow(offset)
        return index >= 0 && !isOverflow && pages.indices.contains(position) ? pages[position] : nil
    }
    public mutating func move(by offset: Int) {
        if page(at: offset) != nil { index += offset }
    }
    public mutating func move(where isWanted: (Page) -> Bool) {
        if let found = pages.firstIndex(where: isWanted) { index = found }
    }
    /// The nearest pages before the current one, or after it, in their order.
    public func back(limit: Int) -> [Page] { Array(pages.prefix(backCount).suffix(max(limit, 0))) }
    public func forward(limit: Int) -> [Page] { Array(pages.suffix(forwardCount).prefix(max(limit, 0))) }
}

/// Which of the things to send go first.
///
/// What is sent with a context belongs together until a part is the last one. Parts of other contexts wait until then.
public struct SendOrder<Context: AnyObject, Item> {
    private var open: Context?
    private var waiting: [(context: Context, isEnd: Bool, item: Item)] = []

    public init() {}

    public mutating func add(_ item: Item, _ context: Context, isEnd: Bool) { waiting.append((context, isEnd, item)) }

    public mutating func next() -> Item? {
        guard let index = open == nil ? waiting.indices.first : waiting.firstIndex(where: { $0.context === open }) else { return nil }
        let (context, isEnd, item) = waiting.remove(at: index)
        open = isEnd ? nil : context
        return item
    }

    /// Everything that is left, in the order it came.
    public mutating func takeAll() -> [Item] {
        defer { (open, waiting) = (nil, []) }
        return waiting.map(\.item)
    }
}

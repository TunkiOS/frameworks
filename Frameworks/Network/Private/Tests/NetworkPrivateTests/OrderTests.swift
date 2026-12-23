import NetworkPrivate
import Testing

/// Which request gets which bytes, and what is sent when.
@Suite struct OrderTests {
    private typealias Box = Inbox<String, Int>
    private func text(_ delivery: Box.Delivery?) -> String {
        switch delivery {
        case nil: "waits"
        case .stream(let bytes, let isEnd): "stream \(bytes) \(isEnd)"
        case .message(let bytes, let label, let isEnd): "\(label) \(bytes) \(isEnd)"
        case .end(let reason): "end \(reason ?? 0)"
        case .tooLate(let reason): "late \(reason ?? 0)"
        case .invalid: "invalid"
        }
    }
    private func answer(_ box: inout Box, _ request: Box.Request) -> String {
        box.ask(request)
        return text(box.next())
    }

    @Test func streams() {
        var box = Box()
        #expect(answer(&box, .init(minimum: 3, maximum: 4)) == "waits")
        box.add([1, 2])
        #expect(text(box.next()) == "waits")
        box.add([3, 4, 5])
        #expect(text(box.next()) == "stream [1, 2, 3, 4] false")
        #expect(answer(&box, .init(minimum: 5, maximum: 4)) == "invalid")
        // The end gives a request less than it wanted.
        box.close()
        box.add([6])
        #expect(box.count == 1 && answer(&box, .init(minimum: 3, maximum: 4)) == "stream [5] true")
        #expect(answer(&box, .wholeMessage) == "late 0")
    }

    @Test func endings() {
        var box = Box()
        box.close(5)
        box.close(6)
        #expect(box.count == 0)
        #expect(answer(&box, .wholeMessage) == "end 5" && answer(&box, .wholeMessage) == "late 5")
    }

    @Test func brokenStreams() {
        var box = Box()
        box.add([1, 2])
        box.close(5)
        #expect(answer(&box, .init(minimum: 1, maximum: 1)) == "stream [1] false" && answer(&box, .wholeMessage) == "stream [2] false")
        #expect(answer(&box, .wholeMessage) == "end 5" && answer(&box, .wholeMessage) == "late 5")
    }

    @Test func messages() {
        var box = Box()
        box.add([1, 2, 3], "a", isEnd: true)
        box.add([4], "b", isEnd: false)
        #expect(answer(&box, .init(minimum: 1, maximum: 2)) == "a [1, 2] false" && answer(&box, .init(minimum: 1, maximum: 2)) == "a [3] true")
        #expect(answer(&box, .wholeMessage) == "waits")
        box.add([5], "b", isEnd: true)
        #expect(text(box.next()) == "b [4, 5] true" && box.count == 0)
    }

    private final class Context {}

    @Test func sending() {
        var order = SendOrder<Context, Int>()
        let one = Context(), other = Context()
        order.add(1, one, isEnd: false)
        order.add(2, other, isEnd: true)
        order.add(3, one, isEnd: true)
        order.add(4, one, isEnd: false)
        // What belongs together isn't interrupted.
        let sent = [order.next(), order.next(), order.next(), order.next(), order.next()]
        #expect(sent == [1, 3, 2, 4, nil])
        order.add(5, other, isEnd: true)
        #expect(order.next() == nil)
        #expect(order.takeAll() == [5] && order.next() == nil)
    }

    @Test func queues() {
        var queue = ByteQueue()
        queue.append([1, 2, 3])
        #expect(Array(queue.peek(2)) == [1, 2] && queue.take(2) == [1, 2] && queue.count == 1)
        queue.drop(9)
        #expect(queue.isEmpty && queue.takeAll() == [])
        // Many more bytes than are kept behind.
        for number in 0..<300 {
            queue.append([UInt8](repeating: UInt8(truncatingIfNeeded: number), count: 1000))
            let taken = queue.take(999)
            #expect(taken.count == 999)
        }
        #expect(queue.count == 300)
    }
}

import Testing
@testable import CarbonCorePrivate

// OSUtils.h's queues, from the Memory Management Utilities Reference.

@Suite struct ElementQueueTests {

    private typealias Element = UnsafeMutableRawPointer

    private static let word = MemoryLayout<Element?>.size

    /// Runs a test with a queue's header and three elements.
    private func withQueue(_ body: (ElementQueue, Element, [Element]) -> Void) {
        let header = Element.allocate(byteCount: 2 + 2 * Self.word, alignment: 8)
        header.initializeMemory(as: UInt8.self, repeating: 0, count: 2 + 2 * Self.word)
        let elements = (0 ..< 3).map { _ in Element.allocate(byteCount: 16, alignment: 8) }
        body(ElementQueue(header: header), header, elements)
        elements.forEach { $0.deallocate() }
        header.deallocate()
    }

    /// The elements from the first on, and the one that the header has for the last.
    private func contents(_ header: Element) -> ([Element], Element?) {
        var found: [Element] = [], next = header.loadUnaligned(fromByteOffset: 2, as: Element?.self)
        while let element = next {
            found.append(element)
            next = element.loadUnaligned(as: Element?.self)
        }
        return (found, header.loadUnaligned(fromByteOffset: 2 + Self.word, as: Element?.self))
    }

    @Test func addingAtTheEnd() {
        withQueue { queue, header, elements in
            #expect(contents(header) == ([], nil))
            elements.forEach(queue.add)
            #expect(contents(header) == (elements, elements[2]))
        }
    }

    @Test func removing() {
        withQueue { queue, header, elements in
            elements.forEach(queue.add)
            #expect(queue.remove(elements[1]) == 0)
            #expect(contents(header) == ([elements[0], elements[2]], elements[2]))
            #expect(queue.remove(elements[1]) == ElementQueue.notFound)
            #expect(queue.remove(elements[2]) == 0)
            #expect(contents(header) == ([elements[0]], elements[0]))
            #expect(queue.remove(elements[0]) == 0)
            #expect(contents(header) == ([], nil))
            queue.add(elements[1])
            #expect(contents(header) == ([elements[1]], elements[1]))
        }
    }
}

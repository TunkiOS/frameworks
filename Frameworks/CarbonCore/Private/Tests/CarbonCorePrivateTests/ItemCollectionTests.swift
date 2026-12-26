import Testing
@testable import CarbonCorePrivate

// The Collection Manager's items, from its reference, and attributes as TestCollectionAttributes observes them.

@Suite struct ItemCollectionTests {

    private let collection = ItemCollection()

    init() {
        _ = collection.add(tag: 2, id: 7, bytes: [1])
        _ = collection.add(tag: 1, id: 9, bytes: [2, 3])
        _ = collection.add(tag: 2, id: 8, bytes: [])
    }

    @Test func finding() {
        #expect(collection.items.count == 3 && collection.tags.count == 2 && collection.count(of: 2) == 2)
        let place = collection.position(tag: 1, id: 9)
        #expect(place.map { collection.items[$0].bytes } == [2, 3])
        #expect(collection.position(tag: 1, id: 8) == nil && collection.position(index: 0) == nil && collection.position(index: 4) == nil)
        #expect(collection.position(tag: 2, which: 2).map { collection.items[$0].id } == 8)
    }

    @Test func lockedItemsStay() {
        let place = collection.position(tag: 1, id: 9)!
        collection.setAttributes(at: place, which: 0x8000_0000, to: 0x8000_0000)
        #expect(collection.add(tag: 1, id: 9, bytes: [4]) == CollectionStatus.locked)
        #expect(collection.replace(at: place, bytes: []) == CollectionStatus.locked)
        #expect(collection.items[place].bytes == [2, 3])
    }

    @Test func attributes() {
        collection.setAttributes(at: 0, which: .max, to: .max)
        #expect(collection.items[0].attributes == ItemCollection.changeable)
        collection.purge(which: 1, matching: 1)
        #expect(collection.items.count == 2)
    }

    @Test func flattening() {
        let stream = collection.flattened().flatMap { $0 }
        let copy = ItemCollection()
        #expect(copy.unflatten(from: stream) == 0)
        #expect(copy.items == collection.items)
        #expect(copy.unflatten(from: Array(stream.prefix(3))) != 0)
        collection.empty()
        #expect(collection.items.isEmpty)
    }
}

import Testing
import SharedFileListPrivate

private func keys(_ list: ItemList<Int>) -> [String] { list.entries.map(\.key) }

@Suite struct ItemListTests {
    @Test func startsEmpty() {
        let list = ItemList<Int>()
        #expect(list.entries.isEmpty)
        #expect(list.limit == nil)
        #expect(ItemList<Int>(seed: 40).seed == 40)
        #expect(ItemList<Int>(limit: -3).limit == 0)
    }

    @Test func insertsFirstAndLast() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 1, at: .last)
        let b = list.insert(key: "b", payload: 2, at: .first)
        let c = list.insert(key: "c", payload: 3, at: .last)
        #expect(keys(list) == ["b", "a", "c"])
        #expect(a?.moved == false)
        #expect(Set([a?.id, b?.id, c?.id]).count == 3)
        #expect(a?.id != 0 && b?.id != 0 && c?.id != 0)
    }

    @Test func insertsAfterAnItem() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 1, at: .last)
        _ = list.insert(key: "c", payload: 3, at: .last)
        let b = list.insert(key: "b", payload: 2, at: .after(a?.id ?? 0))
        #expect(keys(list) == ["a", "b", "c"])
        #expect(b.map { list.index(of: $0.id) } == 1)
    }

    @Test func refusesAnUnknownPlace() {
        var list = ItemList<Int>()
        _ = list.insert(key: "a", payload: 1, at: .last)
        let seed = list.seed
        let lost = list.insert(key: "b", payload: 2, at: .after(999))
        #expect(lost == nil)
        #expect(keys(list) == ["a"])
        #expect(list.seed == seed)
    }

    @Test func sameKeyMovesTheItem() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 1, at: .last)
        _ = list.insert(key: "b", payload: 2, at: .last)
        let again = list.insert(key: "a", payload: 9, at: .last)
        #expect(keys(list) == ["b", "a"])
        #expect(again?.id == a?.id)
        #expect(again?.moved == true)
        #expect(list.entries.last?.payload == 9)
    }

    @Test func sameKeyAfterItselfStaysPut() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 1, at: .last)
        _ = list.insert(key: "b", payload: 2, at: .last)
        let again = list.insert(key: "a", payload: 5, at: .after(a?.id ?? 0))
        #expect(keys(list) == ["a", "b"])
        #expect(again?.id == a?.id)
        #expect(list.entries.first?.payload == 5)
    }

    @Test func seedChangesWithEveryChange() {
        var list = ItemList<Int>(seed: 7)
        var seen: Set<UInt32> = [list.seed]
        let a = list.insert(key: "a", payload: 1, at: .last)
        seen.insert(list.seed)
        let b = list.insert(key: "b", payload: 2, at: .last)
        seen.insert(list.seed)
        let moved = list.move(b?.id ?? 0, to: .first)
        seen.insert(list.seed)
        let removed = list.remove(a?.id ?? 0)
        seen.insert(list.seed)
        let emptied = list.removeAll()
        seen.insert(list.seed)
        #expect(moved && removed)
        #expect(emptied.count == 1)
        #expect(seen.count == 6)
    }

    @Test func seedWrapsAround() {
        var list = ItemList<Int>(seed: .max)
        _ = list.insert(key: "a", payload: 1, at: .last)
        #expect(list.seed == 0)
    }

    @Test func moves() {
        var list = ItemList<Int>()
        let ids = ["a", "b", "c"].map { list.insert(key: $0, payload: 0, at: .last)?.id ?? 0 }
        let toFront = list.move(ids[2], to: .first)
        #expect(toFront)
        #expect(keys(list) == ["c", "a", "b"])
        let afterA = list.move(ids[2], to: .after(ids[0]))
        #expect(afterA)
        #expect(keys(list) == ["a", "c", "b"])
        let toEnd = list.move(ids[0], to: .last)
        #expect(toEnd)
        #expect(keys(list) == ["c", "b", "a"])
    }

    @Test func refusesBadMoves() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 0, at: .last)?.id ?? 0
        let seed = list.seed
        let unknown = list.move(77, to: .first)
        let afterUnknown = list.move(a, to: .after(77))
        let afterItself = list.move(a, to: .after(a))
        #expect(!unknown && !afterUnknown && !afterItself)
        #expect(list.seed == seed)
    }

    @Test func removes() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 0, at: .last)?.id ?? 0
        let first = list.remove(a)
        let second = list.remove(a)
        #expect(first)
        #expect(!second)
        #expect(!list.contains(a))
    }

    @Test func removingAllOfNothingChangesNothing() {
        var list = ItemList<Int>(seed: 3)
        let ids = list.removeAll()
        #expect(ids.isEmpty)
        #expect(list.seed == 3)
    }

    @Test func boundDropsFromTheEnd() {
        var list = ItemList<Int>(limit: 2)
        let a = list.insert(key: "a", payload: 0, at: .first)
        _ = list.insert(key: "b", payload: 0, at: .first)
        let c = list.insert(key: "c", payload: 0, at: .first)
        #expect(keys(list) == ["c", "b"])
        #expect(c?.dropped == [a?.id ?? 0])
    }

    @Test func boundNeverDropsTheNewItem() {
        var list = ItemList<Int>(limit: 2)
        _ = list.insert(key: "a", payload: 0, at: .last)
        let b = list.insert(key: "b", payload: 0, at: .last)
        let c = list.insert(key: "c", payload: 0, at: .last)
        #expect(keys(list) == ["a", "c"])
        #expect(c?.dropped == [b?.id ?? 0])
    }

    @Test func boundOfNothingStillTakesOne() {
        var list = ItemList<Int>(limit: 0)
        let a = list.insert(key: "a", payload: 0, at: .last)
        #expect(a != nil)
        #expect(keys(list) == ["a"])
    }

    @Test func movingWithinABoundDropsNothing() {
        var list = ItemList<Int>(limit: 2)
        _ = list.insert(key: "a", payload: 0, at: .last)
        _ = list.insert(key: "b", payload: 0, at: .last)
        let again = list.insert(key: "a", payload: 0, at: .last)
        #expect(again?.dropped == [])
        #expect(keys(list) == ["b", "a"])
    }

    @Test func smallerBoundDrops() {
        var list = ItemList<Int>()
        let ids = ["a", "b", "c"].map { list.insert(key: $0, payload: 0, at: .last)?.id ?? 0 }
        let seed = list.seed
        let none = list.setLimit(5)
        #expect(none.isEmpty)
        #expect(list.seed == seed)
        let dropped = list.setLimit(1)
        #expect(dropped == [ids[2], ids[1]])
        #expect(keys(list) == ["a"])
        #expect(list.seed != seed)
        let lifted = list.setLimit(nil)
        #expect(lifted.isEmpty)
        #expect(list.limit == nil)
    }

    @Test func updatesPayloadWithoutANewSeed() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 1, at: .last)?.id ?? 0
        let seed = list.seed
        let done = list.update(a) { $0 += 10 }
        let lost = list.update(55) { $0 = 0 }
        #expect(done)
        #expect(!lost)
        #expect(list.entries.first?.payload == 11)
        #expect(list.seed == seed)
    }

    @Test func identifiersAreNotReusedAfterRemoval() {
        var list = ItemList<Int>()
        let a = list.insert(key: "a", payload: 0, at: .last)?.id ?? 0
        let gone = list.remove(a)
        let b = list.insert(key: "b", payload: 0, at: .last)?.id ?? 0
        #expect(gone)
        #expect(a != b)
    }
}

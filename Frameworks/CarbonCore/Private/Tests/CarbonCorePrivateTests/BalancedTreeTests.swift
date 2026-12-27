import Testing
@testable import CarbonCorePrivate

// The trees of AVLTree.h, from its declarations and what it says of each call.

@Suite struct BalancedTreeTests {

    /// Numbers of 32 bits, whose tens say which are the same.
    private final class Numbers {
        var disposed: [Int32] = []
        lazy var tree = BalancedTree(order: { a, b, _ in a.load(as: Int32.self) / 10 - b.load(as: Int32.self) / 10 }, size: { _ in 4 }, dispose: { self.disposed.append($0.load(as: Int32.self)) })
        func insert(_ value: Int32) -> Int16 { withUnsafeBytes(of: value) { tree.insert($0.baseAddress!) } }
        func remove(_ value: Int32) -> Int16 { withUnsafeBytes(of: value) { tree.remove($0.baseAddress!) } }
        func find(_ value: Int32) -> Int32? { withUnsafeBytes(of: value) { tree.find($0.baseAddress!)?.load(as: Int32.self) } }
        func all(backward: Bool = false) -> [Int32] {
            var values: [Int32] = []
            _ = tree.walk(backward: backward) { visit in
                #expect(abs(visit.balance) <= 1)
                if visit.stage == .between { values.append(visit.item.load(as: Int32.self)) }
                return 0
            }
            return values
        }
    }

    @Test func itemsInTheirOrder() {
        let numbers = Numbers()
        // Every one of 101 places once, in a mixed order.
        let values = (0..<101).map { Int32($0 * 37 % 101) * 10 }
        for value in values { #expect(numbers.insert(value) == 0) }
        #expect(numbers.tree.count == 101 && numbers.all() == values.sorted() && numbers.all(backward: true) == values.sorted().reversed())
        #expect(numbers.insert(55) == TreeStatus.alreadyThere && numbers.tree.count == 101 && numbers.find(55) == 50 && numbers.find(5000) == nil)
        #expect(numbers.tree.item(at: 1)?.load(as: Int32.self) == 0 && numbers.tree.item(at: 101)?.load(as: Int32.self) == 1000)
        #expect(numbers.tree.item(at: 0) == nil && numbers.tree.item(at: 102) == nil)
        for value in values where value % 30 == 0 { #expect(numbers.remove(value + 1) == 0) }
        #expect(numbers.all() == values.sorted().filter { $0 % 30 != 0 } && numbers.disposed.count == 34 && numbers.remove(0) == TreeStatus.notFound)
    }

    @Test func whatAWalkTells() {
        let numbers = Numbers()
        for value in [10, 20, 30, 40] as [Int32] { _ = numbers.insert(value) }
        var told: [String] = []
        let answer = numbers.tree.walk(backward: false) { visit in
            told.append("\(visit.item.load(as: Int32.self)) \(visit.stage.rawValue) \(visit.kind.rawValue) \(visit.level) \(visit.balance)")
            return visit.item.load(as: Int32.self) == 40 ? 1 : 0
        }
        #expect(answer == 1 && told == ["20 0 0 1 1", "10 0 3 2 0", "10 1 3 2 0", "10 2 3 2 0", "20 1 0 1 1", "30 0 2 2 1", "30 1 2 2 1", "40 0 3 3 0"])
    }

    @Test func changingDuringAWalk() {
        let numbers = Numbers()
        for value in 1...20 as ClosedRange<Int32> { _ = numbers.insert(value * 10) }
        var seen: [Int32] = []
        let answer = numbers.tree.walk(backward: false) { visit in
            guard visit.stage == .after else { return 0 }
            seen.append(visit.item.load(as: Int32.self))
            #expect(numbers.insert(5) == TreeStatus.isWalked)
            return numbers.remove(seen.last!)
        }
        #expect(answer == 0 && seen.sorted() == (1...20).map { $0 * 10 } && numbers.tree.count == 0 && numbers.insert(5) == 0)
    }

    @Test func removingAll() {
        let numbers = Numbers()
        for value in [30, 10, 20] as [Int32] { _ = numbers.insert(value) }
        #expect(numbers.tree.removeAll(backward: true) == 0 && numbers.disposed == [30, 20, 10] && numbers.tree.count == 0 && numbers.all().isEmpty)
    }
}

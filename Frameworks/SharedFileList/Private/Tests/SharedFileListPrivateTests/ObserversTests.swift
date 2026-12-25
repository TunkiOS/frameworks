import Testing
import SharedFileListPrivate

@Suite struct ObserversTests {
    private let one = Observer(runLoop: 1, mode: "default", callback: 10, context: 100)

    @Test func addsOnce() {
        var observers = Observers()
        observers.add(one)
        observers.add(one)
        #expect(observers.all == [one])
    }

    @Test func anyPartTellsRegistrationsApart() {
        var observers = Observers()
        observers.add(one)
        observers.add(Observer(runLoop: 2, mode: "default", callback: 10, context: 100))
        observers.add(Observer(runLoop: 1, mode: "other", callback: 10, context: 100))
        observers.add(Observer(runLoop: 1, mode: "default", callback: 11, context: 100))
        observers.add(Observer(runLoop: 1, mode: "default", callback: 10, context: 101))
        #expect(observers.all.count == 5)
        #expect(observers.all.first == one)
    }

    @Test func removesTheExactOne() {
        var observers = Observers()
        observers.add(one)
        let other = observers.remove(Observer(runLoop: 1, mode: "default", callback: 10, context: 0))
        #expect(!other)
        let first = observers.remove(one)
        let second = observers.remove(one)
        #expect(first)
        #expect(!second)
        #expect(observers.all.isEmpty)
    }
}

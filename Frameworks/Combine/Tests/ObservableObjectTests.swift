import Testing
import Combine

// What Apple's Combine does for an object with no @Published property,
// observed on macOS 27.0.1: objectWillChange is one publisher for the
// object's lifetime, different for each object, and what is sent through
// one read reaches subscribers of another.

private final class Unpublished: ObservableObject {
    var count = 0
}

private class UnpublishedBase: ObservableObject {}

private final class UnpublishedSubclass: UnpublishedBase {
    var name = ""
}

@Test func objectWithoutPublishedPropertiesKeepsOnePublisher() {
    let object = Unpublished()
    #expect(object.objectWillChange === object.objectWillChange)
}

@Test func subclassWithoutPublishedPropertiesKeepsOnePublisher() {
    let object = UnpublishedSubclass()
    #expect(object.objectWillChange === object.objectWillChange)
}

@Test func eachObjectHasItsOwnPublisher() {
    #expect(Unpublished().objectWillChange !== Unpublished().objectWillChange)
}

@Test func sendingThroughOneReadReachesSubscribersOfAnother() {
    let object = Unpublished()
    var received = 0
    let subscription = object.objectWillChange.sink { received += 1 }
    object.objectWillChange.send()
    object.objectWillChange.send()
    #expect(received == 2)
    subscription.cancel()
}

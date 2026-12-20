import Testing
@testable import MetricKitPrivate


import Foundation

@Test func subscribersAreRemovedByIdentity() {
    let service = MetricService()
    let subscriber = NSObject()
    let other = NSObject()
    service.add(subscriber)
    service.add(subscriber)
    service.add(other)
    #expect(service.subscriberCount == 3)
    service.remove(subscriber)
    #expect(service.subscriberCount == 1)
    service.remove(other)
    #expect(service.subscriberCount == 0)
}

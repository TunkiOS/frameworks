import Foundation
import Testing
@testable import UIKitPrivate


@Test func flexLength() {
    let resized = Autoresizing.resize(leading: 5, length: 10, trailing: 5, by: 20,
        leadingFlexible: false, lengthFlexible: true, trailingFlexible: false)
    #expect(resized.start == 5)
    #expect(resized.length == 30)
}
@Test func emptyFlexibleMargins() {
    let resized = Autoresizing.resize(leading: 0, length: 10, trailing: 0, by: 8,
        leadingFlexible: true, lengthFlexible: false, trailingFlexible: true)
    #expect(resized.start == 4)
    #expect(resized.length == 10)
}

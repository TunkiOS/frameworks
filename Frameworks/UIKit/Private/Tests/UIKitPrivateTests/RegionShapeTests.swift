import Testing
@testable import UIKitPrivate

// Regions, checked against -[UIRegion containsPoint:] on Mac Catalyst 27.0.

@Test func circlesIncludeTheirEdge() {
    let circle = RegionShape.circle(10)
    #expect(circle.contains(x: 0, y: 0) && circle.contains(x: 10, y: 0) && circle.contains(x: -9, y: 0))
    #expect(circle.contains(x: 7, y: 7) && !circle.contains(x: 7.1, y: 7.1) && !circle.contains(x: 20, y: 0))
}

@Test func rectanglesExcludeTheirEdge() {
    let rectangle = RegionShape.rectangle(20, 10)
    #expect(rectangle.contains(x: 0, y: 0) && rectangle.contains(x: -9, y: 0) && rectangle.contains(x: 9.99, y: 4.99))
    #expect(!rectangle.contains(x: 10, y: 0) && !rectangle.contains(x: -10, y: 0))
    #expect(!rectangle.contains(x: 0, y: 5) && !rectangle.contains(x: 0, y: -5))
}

@Test func regionsOfNoRadiusCoverEverything() {
    #expect(RegionShape.circle(0) == .infinite && RegionShape.circle(-5) == .infinite)
    #expect(RegionShape.rectangle(0, 0) == .empty && RegionShape.rectangle(-5, 5) == .empty)
}

@Test func inversesAreComplements() {
    let circle = RegionShape.circle(10)
    #expect(!circle.inverted.contains(x: 10, y: 0) && circle.inverted.contains(x: 7.1, y: 7.1))
    #expect(RegionShape.infinite.inverted == .empty && circle.inverted.inverted == circle)
}

@Test func combinationsFollowSetRules() {
    let circle = RegionShape.circle(10), rectangle = RegionShape.rectangle(20, 10)
    let difference = RegionShape.difference(circle, rectangle)
    #expect(difference.contains(x: 10, y: 0) && difference.contains(x: 7, y: 7) && !difference.contains(x: 0, y: 0))
    #expect(!RegionShape.difference(rectangle, circle).contains(x: 0, y: 0))
    #expect(RegionShape.union(circle, rectangle).contains(x: -9, y: 0))
    #expect(RegionShape.intersection(circle, rectangle).contains(x: 0, y: 0) && !RegionShape.intersection(circle, rectangle).contains(x: 7, y: 7))
}

@Test func shapesSurviveEncoding() {
    let shape = RegionShape.difference(.union(.circle(10), .rectangle(20, 10)), .inverse(.circle(radius: 3)))
    #expect(RegionShape(encoded: shape.encoded) == shape)
    #expect(RegionShape(encoded: [5, 2]) == nil && RegionShape(encoded: []) == nil && RegionShape(encoded: [0, 0]) == nil)
}

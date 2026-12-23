import Foundation
import Testing
@testable import UIKitPrivate

// Corner radii and corner configurations, as observed through the system's
// UIKit on Mac Catalyst 27.0.

@Test func cornerRadiusText() {
    #expect(CornerRadiusSpec.fixed(radius: 10).text == "fixed(radius: 10.0)")
    #expect(CornerRadiusSpec.containerConcentric(minimumRadius: 0).text == "containerConcentric(minimumRadius: 0.0)")
    #expect(CornerRadiusSpec.capsule.text == "capsule")
}

@Test func capsuleWithMaximumIsFixed() {
    #expect(CornerSpecs.capsule(maximumRadius: 20) == CornerSpecs.all(.fixed(radius: 20)))
    #expect(CornerSpecs.capsule(maximumRadius: nil) == CornerSpecs.all(.capsule))
    #expect(CornerSpecs.capsule(maximumRadius: nil).uniformGroups.isEmpty)
}

@Test func uniformGroupsSetConfigurationsApart() {
    #expect(CornerSpecs.uniform(.fixed(radius: 8)) != CornerSpecs.all(.fixed(radius: 8)))
    #expect(CornerSpecs.uniform(.fixed(radius: 8)).uniformGroups == [CornerSpecs.allCorners])
    #expect(CornerSpecs.edges(top: .fixed(radius: 4), bottom: .fixed(radius: 4)).uniformGroups == [3, 12])
    #expect(CornerSpecs.edges(left: .fixed(radius: 4), right: .fixed(radius: 4)).uniformGroups == [5, 10])
    #expect(CornerSpecs.edges(top: .fixed(radius: 4), bottom: .fixed(radius: 4)) != CornerSpecs.all(.fixed(radius: 4)))
}

@Test func singleEdgeConfigurations() {
    let top = CornerSpecs.edge(CornerSpecs.top, .fixed(radius: 6), .fixed(radius: 1), nil)
    #expect(top.topLeft == .fixed(radius: 6) && top.topRight == .fixed(radius: 6))
    #expect(top.bottomLeft == .fixed(radius: 1) && top.bottomRight == nil && top.uniformGroups == [3])
    let right = CornerSpecs.edge(CornerSpecs.right, .capsule, nil, .fixed(radius: 2))
    #expect(right.topRight == .capsule && right.bottomRight == .capsule)
    #expect(right.topLeft == nil && right.bottomLeft == .fixed(radius: 2) && right.uniformGroups == [10])
}

@Test func cornerConfigurationDescriptions() {
    let specs = CornerSpecs(topLeft: .fixed(radius: 8), topRight: nil, bottomLeft: .capsule, bottomRight: .containerConcentric(minimumRadius: 0))
    #expect(specs.swiftDescription == "UICornerConfiguration(topLeftRadius: .fixed(radius: 8.0), topRightRadius: .unspecified, bottomLeftRadius: .capsule, bottomRightRadius: .containerConcentric(minimumRadius: 0.0))")
    #expect(specs.objectFields == "topLeftRadius = fixed(radius: 8.0); topRightRadius = unspecified; bottomLeftRadius = capsule; bottomRightRadius = containerConcentric(minimumRadius: 0.0)")
    #expect(CornerSpecs.unspecified.objectFields.components(separatedBy: "unspecified").count == 5)
}

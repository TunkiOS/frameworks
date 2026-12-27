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

private func inset(_ x: Double, _ y: Double, _ radii: CornerSpecs.Radii) -> CornerSpecs.Container {
    CornerSpecs.Container(radii: radii, left: x, top: y, right: x, bottom: y)
}

private func same(_ radius: Double) -> CornerSpecs.Radii {
    CornerSpecs.Radii(topLeft: radius, topRight: radius, bottomLeft: radius, bottomRight: radius)
}

@Test func fixedAndCapsuleCornersFitTheirView() {
    #expect(CornerSpecs.all(.fixed(radius: 30)).radii(width: 200, height: 100, in: nil) == same(30))
    #expect(CornerSpecs.all(.fixed(radius: 80)).radii(width: 200, height: 100, in: nil) == same(50))
    #expect(CornerSpecs.all(.fixed(radius: -5)).radii(width: 200, height: 100, in: nil) == same(-5))
    #expect(CornerSpecs.capsule(maximumRadius: nil).radii(width: 200, height: 100, in: nil) == same(50))
    #expect(CornerSpecs.capsule(maximumRadius: 10).radii(width: 200, height: 100, in: nil) == same(10))
    #expect(CornerSpecs(topLeft: .fixed(radius: 8), topRight: nil, bottomLeft: .capsule, bottomRight: nil).radii(width: 40, height: 40, in: nil)
            == CornerSpecs.Radii(topLeft: 8, topRight: 0, bottomLeft: 20, bottomRight: 0))
}

@Test func concentricCornersFollowTheirContainer() {
    let concentric = CornerSpecs.all(.containerConcentric(minimumRadius: 0))
    #expect(concentric.radii(width: 180, height: 80, in: inset(10, 10, same(30))) == same(20))
    #expect(concentric.radii(width: 180, height: 60, in: inset(10, 20, same(30))) == same(10))
    #expect(CornerSpecs.all(.containerConcentric(minimumRadius: 8)).radii(width: 120, height: 60, in: inset(40, 40, same(30))) == same(8))
    #expect(concentric.radii(width: 100, height: 100, in: nil) == same(0))
    // Each corner by its own of the container's, and near one corner of it only.
    let four = CornerSpecs.Radii(topLeft: 5, topRight: 10, bottomLeft: 15, bottomRight: 20)
    #expect(concentric.radii(width: 192, height: 92, in: inset(4, 4, four)) == CornerSpecs.Radii(topLeft: 1, topRight: 6, bottomLeft: 11, bottomRight: 16))
    let near = CornerSpecs.Container(radii: same(30), left: 5, top: 5, right: 135, bottom: 55)
    #expect(concentric.radii(width: 60, height: 40, in: near) == CornerSpecs.Radii(topLeft: 20, topRight: 0, bottomLeft: 0, bottomRight: 0))
    #expect(CornerSpecs.all(.containerConcentric(minimumRadius: 6)).radii(width: 60, height: 40, in: near)
            == CornerSpecs.Radii(topLeft: 20, topRight: 6, bottomLeft: 6, bottomRight: 6))
    #expect(CornerSpecs.uniform(.containerConcentric(minimumRadius: 0)).radii(width: 60, height: 40, in: near) == same(20))
    #expect(CornerSpecs.edges(top: .containerConcentric(minimumRadius: 0), bottom: .containerConcentric(minimumRadius: 0)).radii(width: 60, height: 40, in: near)
            == CornerSpecs.Radii(topLeft: 20, topRight: 20, bottomLeft: 0, bottomRight: 0))
}

@Test func cornerRadiiAsArchived() {
    let kept: [(CornerRadiusSpec, String, Double)] = [
        (.fixed(radius: 3), "fixed", 3), (.containerConcentric(minimumRadius: 2), "containerConcentric", 2), (.capsule, "fixed", .greatestFiniteMagnitude),
    ]
    for (spec, kind, length) in kept {
        #expect(spec.archived.kind == kind && spec.archived.length == length)
        #expect(CornerRadiusSpec(archivedKind: kind, length: length) == spec)
    }
    #expect(CornerRadiusSpec(archivedKind: "other", length: 1) == nil)
}

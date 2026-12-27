import Testing
@testable import UIKitPrivate

// How shapes are described, as the system's UIKit does on Mac Catalyst 27.0.

@Test func shapesInText() {
    let all = ShapeGeometry.allCorners
    #expect(ShapeKind.rect(cornerRadius: 0, curve: 0, corners: all).text == "rect")
    #expect(ShapeKind.capsule.text == "capsule" && ShapeKind.circle.text == "circle")
    let rounded = ShapeKind.rect(cornerRadius: 3, curve: 0, corners: 3).text
    #expect(rounded.hasPrefix("rect(cornerRadius: 3.0, cornerCurve: ") && rounded.hasSuffix(", maskedCorners: UIRectCorner(rawValue: 3))"))
    #expect(ShapeKind.fixedRect(LayoutRect(x: 0, y: 0, width: 1, height: 1), cornerRadius: 2, curve: 0, corners: all).text.hasPrefix("fixedRect(cornerRadius: 2.0"))
}

@Test func resolvedCornersInText() {
    let all = ShapeGeometry.allCorners
    #expect(ShapeKind.rect(cornerRadius: 3, curve: 0, corners: all).resolvedCornerText == "")
    #expect(ShapeKind.rect(cornerRadius: 3, curve: 1, corners: all).resolvedCornerText == ", cornerCurve: circular")
    #expect(ShapeKind.rect(cornerRadius: 3, curve: 2, corners: 3).resolvedCornerText == ", cornerCurve: continuous, maskedCorners: UIRectCorner(rawValue: 3)")
    #expect(ShapeKind.capsule.resolvedCornerText == "")
}

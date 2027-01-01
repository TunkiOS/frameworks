import Testing
@testable import UIKitPrivate

@Test func buttonLayoutCentersTheGroup() {
    let layout = ButtonLayout()
    let content = layout.contentRect(bounds: Box(x: 0, y: 0, width: 200, height: 50))
    let title = layout.titleRect(content: content, titleWidth: 43, titleHeight: 21, imageWidth: 0)
    #expect(title == Box(x: 78.5, y: 14.5, width: 43, height: 21))
    let image = layout.imageRect(content: content, imageWidth: 20, imageHeight: 20, titleWidth: 40)
    #expect(image == Box(x: 70, y: 15, width: 20, height: 20))
    let after = layout.titleRect(content: content, titleWidth: 40, titleHeight: 20, imageWidth: 20)
    #expect(after == Box(x: 90, y: 15, width: 40, height: 20))
}

/// Titles of 21 and 35 points in buttons too low for them, and an image, measured on Mac Catalyst 27.0.
@Test func aTitleHigherThanItsRoomIsNotCut() {
    func title(_ alignment: Int, height: Double, title: Double) -> Box {
        ButtonLayout(verticalAlignment: alignment).titleRect(content: Box(x: 0, y: 0, width: 100, height: height), titleWidth: 33, titleHeight: title, imageWidth: 0)
    }
    #expect(title(0, height: 10, title: 21) == Box(x: 33.5, y: -5.5, width: 33, height: 21))
    #expect(title(0, height: 34, title: 35).y == -0.5 && title(0, height: 34, title: 35).height == 35)
    #expect(title(1, height: 10, title: 35).y == 0 && title(1, height: 10, title: 35).height == 35)
    #expect(title(2, height: 10, title: 35).y == -25 && title(2, height: 40, title: 21).y == 19)
    let image = ButtonLayout().imageRect(content: Box(x: 0, y: 0, width: 50, height: 10), imageWidth: 24, imageHeight: 24, titleWidth: 0)
    #expect(image == Box(x: 13, y: 0, width: 24, height: 10))
}

@Test func buttonLayoutAlignmentsAndInsets() {
    var layout = ButtonLayout(horizontalAlignment: 1, verticalAlignment: 1, contentInsets: EdgeInsets(top: 5, left: 10, bottom: 5, right: 10))
    let bounds = Box(x: 0, y: 0, width: 200, height: 50)
    let content = layout.contentRect(bounds: bounds)
    #expect(content == Box(x: 10, y: 5, width: 180, height: 40))
    #expect(layout.titleRect(content: content, titleWidth: 40, titleHeight: 20, imageWidth: 0) == Box(x: 10, y: 5, width: 40, height: 20))
    layout.horizontalAlignment = 2
    layout.verticalAlignment = 2
    #expect(layout.titleRect(content: content, titleWidth: 40, titleHeight: 20, imageWidth: 0) == Box(x: 150, y: 25, width: 40, height: 20))
    layout.horizontalAlignment = 0
    layout.verticalAlignment = 0
    layout.titleInsets = EdgeInsets(left: 20)
    #expect(layout.titleRect(content: content, titleWidth: 40, titleHeight: 20, imageWidth: 0).x == 90)
    #expect(layout.titleRect(content: content, titleWidth: 500, titleHeight: 20, imageWidth: 0).width == 160)
    let size = layout.fittingSize(titleWidth: 40, titleHeight: 20, imageWidth: 10, imageHeight: 30)
    #expect(size.width == 70 && size.height == 40)
}

@Test func buttonStyles() {
    #expect(ButtonStyle.plain.cornerStyle == 0 && ButtonStyle.glass.cornerStyle == 4)
    #expect(ButtonStyle.filled.backgroundCornerRadius == 17 && ButtonStyle.prominentGlass.backgroundCornerRadius == 5.95)
    #expect(!ButtonStyle.filled.updatesForSelection && ButtonStyle.tinted.updatesForSelection)
    #expect(ButtonStyle.filled.foregroundRole(enabled: true, highlighted: false) == .white)
    #expect(ButtonStyle.filled.backgroundRole(enabled: true, highlighted: false) == .tint(1))
    #expect(ButtonStyle.filled.backgroundRole(enabled: true, highlighted: true) == .tint(0.75))
    #expect(ButtonStyle.filled.backgroundRole(enabled: false, highlighted: false) == .gray(0.12))
    #expect(ButtonStyle.plain.backgroundRole(enabled: true, highlighted: true) == .clear)
    #expect(ButtonStyle.tinted.backgroundRole(enabled: true, highlighted: false) == .tint(0.18))
    #expect(ButtonStyle.bordered.backgroundRole(enabled: true, highlighted: false) == .gray(0.16))
    #expect(ButtonStyle.gray.foregroundRole(enabled: false, highlighted: false) == .disabledText)
    #expect(ButtonStyle.contentInsets(size: 0) == (7, 12))
    #expect(ButtonStyle.contentInsets(size: 3) == (15, 20))
    #expect(ButtonStyle.contentInsets(size: 1) == (5, 10))
}

@Test func edgeInsets() {
    let insets = EdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    #expect(insets.inset(Box(x: 0, y: 0, width: 10, height: 10)) == Box(x: 2, y: 1, width: 4, height: 6))
}

/// From right to left the image is after the title, but not where the two fill the button, and the insets stay on their
/// sides; an image of 20 and a title of 32 in 200 by 40, read on Mac Catalyst 27.0.
@Test func buttonLayoutFromRightToLeft() {
    let content = Box(x: 0, y: 0, width: 200, height: 40)
    func places(_ alignment: Int, title: EdgeInsets = .zero, image: EdgeInsets = .zero) -> [Double] {
        let layout = ButtonLayout(horizontalAlignment: alignment, titleInsets: title, imageInsets: image, rightToLeft: true)
        return [layout.imageRect(content: content, imageWidth: 20, imageHeight: 20, titleWidth: 32).x,
                layout.titleRect(content: content, titleWidth: 32, titleHeight: 20, imageWidth: 20).x]
    }
    #expect(places(0) == [106, 74] && places(1) == [32, 0] && places(2) == [180, 148])
    #expect(places(3) == [0, 20])
    #expect(places(1, title: EdgeInsets(left: 6)) == [32, 6])
}

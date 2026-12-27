import Foundation
import QuartzCore
import UIKit

// What a background configuration shows in a cell and a button, part by part, and its shadow. The parts, their order and
// places were recorded from the views of the system's UIKit on Mac Catalyst 27.0.

@MainActor private func draw(_ view: UIView, _ size: CGSize? = nil) -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: size ?? view.bounds.size, format: format).image { _ in
        _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
}

/// A picture two points wide and one high: red, then blue.
@MainActor private func twoColors() -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: 2, height: 1), format: format).image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        UIColor.blue.setFill()
        context.fill(CGRect(x: 1, y: 0, width: 1, height: 1))
    }
}

@MainActor private func makeCell(_ background: UIBackgroundConfiguration) -> UICollectionViewCell {
    let cell = UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    cell.automaticallyUpdatesBackgroundConfiguration = false
    cell.backgroundConfiguration = background
    cell.layoutIfNeeded()
    return cell
}

@MainActor private func parts(_ cell: UIView) -> [UIView] { cell.subviews.first?.subviews ?? [] }

/// Whether a part of a background is the program's view, or holds it and nothing else: the system rounds the program's view,
/// and here a view around it is rounded.
@MainActor private func shows(_ part: UIView, _ own: UIView) -> Bool { part === own || part.subviews == [own] }

@MainActor func runBackgroundDrawingTests() {
    // Insets, and the layout margins at the edges chosen.
    var background = UIBackgroundConfiguration.clear()
    background.backgroundColor = .green
    background.backgroundInsets = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    let cell = makeCell(background)
    check(cell.subviews.first?.frame == CGRect(x: 2, y: 1, width: 94, height: 46) && parts(cell).count == 1, "a color in the insets")
    cell.layoutMargins = UIEdgeInsets(top: 5, left: 10, bottom: 6, right: 20)
    background.edgesAddingLayoutMarginsToBackgroundInsets = [.leading, .bottom]
    check(background.edgesAddingLayoutMarginsToBackgroundInsets == [.leading, .bottom], "the edges are kept")
    cell.backgroundConfiguration = background
    cell.layoutIfNeeded()
    let expected = CGRect(x: 12, y: 1, width: 84, height: 50 - 1 - 3 - cell.layoutMargins.bottom)
    check(cell.subviews.first?.frame == expected, "with margins: \(String(describing: cell.subviews.first?.frame))")
    cell.semanticContentAttribute = .forceRightToLeft
    cell.setNeedsLayout()
    cell.layoutIfNeeded()
    check(cell.subviews.first?.frame.maxX == 100 - 2 - cell.layoutMargins.right, "from the right when the content runs that way")

    // Every part, from back to front.
    var full = UIBackgroundConfiguration.clear()
    full.backgroundColor = .green
    full.image = twoColors()
    full.imageContentMode = .left
    full.cornerRadius = 6
    full.strokeColor = .black
    full.strokeWidth = 2
    full.strokeOutset = 3
    let own = UIView()
    full.customView = own
    full.shadowProperties.opacity = 0.5
    full.shadowProperties.offset = CGSize(width: 1, height: 2)
    full.shadowProperties.radius = 4
    full.shadowProperties.color = .red
    let shown = makeCell(full)
    let views = parts(shown)
    check(views.count == 5 && shows(views[3], own), "a shadow, a color, an image, the program's view and an outline: \(views)")
    guard views.count == 5 else { return }
    let layer = views[0].layer
    check(layer.shadowOpacity == 0.5 && layer.shadowRadius == 4 && layer.shadowOffset == CGSize(width: 1, height: 2)
            && layer.shadowColor == UIColor.red.cgColor && views[0].backgroundColor == nil, "the shadow's view casts it and shows nothing else")
    check(views[1].backgroundColor == .green && views[1].layer.cornerRadius == 6 && views[1].clipsToBounds
            && views[1].layer.cornerCurve == .continuous, "the color is rounded")
    check((views[2] as? UIImageView)?.contentMode == .left && views[2].layer.cornerRadius == 6 && views[2].clipsToBounds, "so is the image")
    check(own.frame == CGRect(x: 0, y: 0, width: 100, height: 50), "the program's view fills the background")
    check(views[4].frame == CGRect(x: -3, y: -3, width: 106, height: 56) && views[4].layer.borderWidth == 2, "the outline is outside it")

    // Parts come and go with the configuration.
    var less = full
    less.customView = nil
    less.strokeWidth = 0
    less.shadowProperties.opacity = 0
    less.backgroundColor = .clear
    shown.backgroundConfiguration = less
    shown.layoutIfNeeded()
    check(parts(shown).count == 1 && parts(shown).first is UIImageView && own.superview == nil, "only the image is left")
    check(full.shadowProperties.opacity == 0.5, "the configuration it came from keeps its shadow")

    // What it looks like: the image is stretched over the color unless placed.
    var picture = UIBackgroundConfiguration.clear()
    picture.backgroundColor = .green
    picture.image = twoColors()
    let stretched = draw(makeCell(picture))
    check(pixel(stretched, 10, 25)[0] > 200 && pixel(stretched, 90, 25)[2] > 200, "the image fills the background")
    picture.imageContentMode = .center
    let centered = draw(makeCell(picture))
    check(near(pixel(centered, 10, 25), [0, 255, 0, 255]) && pixel(centered, 50, 24)[1] < 200, "or sits in its middle: \(pixel(centered, 50, 24))")

    // An effect takes the place of the color, which its content view shows.
    var effect = UIBackgroundConfiguration.clear()
    effect.visualEffect = UIBlurEffect(style: .light)
    effect.backgroundColor = .green
    let blurred = parts(makeCell(effect))
    check(blurred.count == 1 && (blurred[0] as? UIVisualEffectView)?.contentView.backgroundColor == .green, "an effect with a color")

    // No color of its own means the tint.
    var tinted = UIBackgroundConfiguration.clear()
    tinted.backgroundColor = nil
    let cellWithTint = makeCell(tinted)
    cellWithTint.tintColor = .orange
    cellWithTint.setNeedsLayout()
    cellWithTint.layoutIfNeeded()
    check(parts(cellWithTint).first?.backgroundColor == .orange, "the tint color without one")

    // A button shows the same parts under its content.
    var configuration = UIButton.Configuration.plain()
    configuration.title = "B"
    configuration.background = full
    let button = UIButton(configuration: configuration)
    button.frame = CGRect(x: 0, y: 0, width: 100, height: 50)
    button.layoutIfNeeded()
    let under = button.subviews.first?.subviews ?? []
    check(under.count == 5 && under[1].backgroundColor == .green && shows(under[3], own) && under[4].layer.borderWidth == 2, "a button's background: \(under)")
    check(button.titleLabel?.superview === button && button.subviews.first !== button.titleLabel, "under its title")

    // The color given to the background is shown whatever the style, the base color and the state.
    func shownColor(_ change: (inout UIButton.Configuration) -> Void) -> UIColor? {
        var configuration = UIButton.Configuration.filled()
        change(&configuration)
        configuration.background.strokeWidth = 1
        let button = UIButton(configuration: configuration)
        button.frame = CGRect(x: 0, y: 0, width: 100, height: 50)
        button.isHighlighted = true
        button.layoutIfNeeded()
        return button.subviews.first?.subviews.first { $0.backgroundColor != nil }?.backgroundColor
    }
    check(shownColor { $0.background.backgroundColor = .green; $0.baseBackgroundColor = .red } == .green, "the background's own color")
    check(shownColor { $0.background.backgroundColor = .clear } == nil, "clear among them")
    check(shownColor { $0.background = .clear(); $0.baseBackgroundColor = .red } == .red, "a background without one has the base color")
    button.configuration = .plain()
    button.layoutIfNeeded()
    check(own.window == nil && !own.isDescendant(of: button), "and it goes with the configuration")
}

/// The program's own view in a background: its touches and its layer. Recorded on Mac Catalyst 27.0.
@MainActor func runBackgroundCustomViewTests() {
    let middle = CGPoint(x: 50, y: 25)
    let own = UIControl()
    own.backgroundColor = .red
    var background = UIBackgroundConfiguration.clear()
    background.customView = own
    background.cornerRadius = 20

    // In a button, touches are the button's.
    var configuration = UIButton.Configuration.plain()
    configuration.background = background
    let button = UIButton(configuration: configuration)
    button.frame = CGRect(x: 0, y: 0, width: 100, height: 50)
    button.layoutIfNeeded()
    check(!own.isUserInteractionEnabled && button.hitTest(middle, with: nil) === button, "a button is hit, not the view in its background")
    own.isUserInteractionEnabled = true
    button.setNeedsLayout()
    button.layoutIfNeeded()
    check(own.isUserInteractionEnabled && button.hitTest(middle, with: nil) === button, "even when the program lets the view take touches")
    button.configuration = .plain()
    button.layoutIfNeeded()

    // In a cell, the background's are its own, unless the program lets its view take them.
    let cell = makeCell(background)
    cell.contentView.isUserInteractionEnabled = false
    check(!own.isUserInteractionEnabled && cell.hitTest(middle, with: nil) === cell.subviews.first, "a cell's background is hit")
    own.isUserInteractionEnabled = true
    background.strokeWidth = 1
    cell.backgroundConfiguration = background
    cell.layoutIfNeeded()
    check(own.isUserInteractionEnabled && cell.hitTest(middle, with: nil) === own, "or the view, which showing it again does not turn off")
    var plain = UIBackgroundConfiguration.clear()
    plain.backgroundColor = .green
    let other = makeCell(plain)
    other.contentView.isUserInteractionEnabled = false
    check(other.hitTest(middle, with: nil) === other.subviews.first, "a background without a view of the program's is hit too")

    // The corners are cut, and the view's layer is as the program left it.
    own.layer.cornerRadius = 3
    check(pixel(draw(cell), 1, 1)[3] == 0 && near(pixel(draw(cell), 50, 25), [255, 0, 0, 255]), "the corners are cut")
    background.strokeWidth = 0
    background.cornerRadius = 0
    cell.backgroundConfiguration = background
    cell.layoutIfNeeded()
    check(own.layer.cornerRadius == 3, "the view's own radius stays")
    own.layer.cornerRadius = 0
    check(near(pixel(draw(cell), 1, 1), [255, 0, 0, 255]), "square again without a radius")
    cell.backgroundConfiguration = nil
    cell.layoutIfNeeded()
    check(own.layer.cornerRadius == 0 && own.window == nil && !own.isDescendant(of: cell), "and the program gets it back")

    // The activity indicator is shown in place of the image.
    var busy = UIButton.Configuration.filled()
    busy.image = twoColors()
    busy.showsActivityIndicator = true
    busy.background.strokeWidth = 2
    let waiting = UIButton(configuration: busy)
    waiting.frame = CGRect(x: 0, y: 0, width: 100, height: 50)
    waiting.layoutIfNeeded()
    check(!waiting.subviews.contains { $0 is UIImageView && !$0.isHidden }, "no image beside the activity indicator")
    busy.showsActivityIndicator = false
    waiting.configuration = busy
    waiting.layoutIfNeeded()
    check(waiting.imageView.map { $0.isDescendant(of: waiting) && !$0.isHidden && $0.image != nil } == true, "and the image after it")
}

@MainActor func runBackgroundShadowTests() {
    let configuration = __UIBackgroundConfiguration.clear()
    let shadow = configuration.shadowProperties
    check(configuration.shadowProperties === shadow, "a configuration has one shadow object")
    check(shadow.color == UIColor(white: 0, alpha: 1) && shadow.opacity == 0 && shadow.radius == 0 && shadow.offset == .zero && shadow.path == nil,
          "a shadow starts black and unseen")
    let address = "0x" + String(UInt(bitPattern: Unmanaged.passUnretained(shadow).toOpaque()), radix: 16)
    check(shadow.description == "<UIShadowProperties: \(address); color = \(shadow.color);; opacity = 0.0; radius = 0.0; offset = (0.0, 0.0)>",
          "its description: \(shadow.description)")

    let path = UIBezierPath(rect: CGRect(x: 1, y: 2, width: 3, height: 4))
    shadow.path = path
    check(shadow.path !== path && shadow.path == path, "a path is copied")
    check(shadow.path?.hash != path.hash, "with a hash of its own")
    for change in [{ $0.lineWidth = 5 }, { $0.lineCapStyle = .round }, { $0.lineJoinStyle = .round }, { $0.miterLimit = 3 }, { $0.flatness = 3 },
                   { $0.usesEvenOddFillRule = true }, { $0.setLineDash([1, 2], count: 2, phase: 1) }, { $0.addLine(to: .zero) }] as [(UIBezierPath) -> Void] {
        let changed = path.copy() as! UIBezierPath
        change(changed)
        check(changed != path, "the outline and every attribute count in what is equal")
    }
    shadow.opacity = 0.5
    shadow.radius = 3
    shadow.offset = CGSize(width: 1, height: -1)
    shadow.color = .red
    configuration.imageContentMode = .center
    configuration.edgesAddingLayoutMarginsToBackgroundInsets = .top
    configuration.backgroundColor = .blue
    configuration.backgroundInsets = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    let copy = configuration.copy() as! __UIBackgroundConfiguration
    check(copy.isEqual(configuration) && copy.shadowProperties !== shadow && copy.shadowProperties.isEqual(shadow), "a copy has a shadow of its own")
    copy.shadowProperties.radius = 9
    check(shadow.radius == 3 && !copy.isEqual(configuration), "which counts in what is equal")

    // An archive keeps every value.
    let data = try? NSKeyedArchiver.archivedData(withRootObject: configuration, requiringSecureCoding: true)
    let read = data.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: __UIBackgroundConfiguration.self, from: $0) }
    check(read?.isEqual(configuration) == true, "an archived background reads back equal")
    check(read?.imageContentMode == .center && read?.edgesAddingLayoutMarginsToBackgroundInsets == .top && read?.shadowProperties.isEqual(shadow) == true,
          "with its content mode, edges and shadow")

    // And whether the program gave the color, which a button's base color then does not replace.
    func shownInButton(_ background: __UIBackgroundConfiguration) -> UIColor? {
        let filled = __UIButtonConfiguration.filled()
        filled.baseBackgroundColor = .red
        filled.background = background
        return filled.updatedConfiguration(for: UIButton(type: .system)).background.backgroundColor
    }
    func archived(_ background: __UIBackgroundConfiguration) -> __UIBackgroundConfiguration? {
        (try? NSKeyedArchiver.archivedData(withRootObject: background, requiringSecureCoding: true))
            .flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: __UIBackgroundConfiguration.self, from: $0) }
    }
    let uncolored = __UIBackgroundConfiguration.clear(), without = __UIBackgroundConfiguration.clear()
    without.backgroundColor = nil
    for (background, color) in [(configuration, UIColor.blue), (uncolored, .red), (without, nil)] as [(__UIBackgroundConfiguration, UIColor?)] {
        check(shownInButton(background) == color && archived(background).map(shownInButton) == .some(color), "a button's color with \(String(describing: color))")
    }

    // The values reach a cell set from Objective-C and come back.
    let cell = UICollectionViewCell(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    cell.setValue(configuration, forKey: "backgroundConfiguration")
    check(cell.backgroundConfiguration?.imageContentMode == .center && cell.backgroundConfiguration?.shadowProperties.radius == 3
            && cell.backgroundConfiguration?.edgesAddingLayoutMarginsToBackgroundInsets == .top, "a cell keeps them for Swift")
    check((cell.value(forKey: "backgroundConfiguration") as? __UIBackgroundConfiguration)?.shadowProperties.isEqual(shadow) == true, "and for Objective-C")
}

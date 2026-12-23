import Foundation
import UIKit

// The visual effects as values, and the effect views that show them, as
// the system's Mac Catalyst 27.0 UIKit gives them.

private func tail(_ object: NSObject) -> String {
    let text = object.description
    guard let end = text.firstIndex(of: ">") else { return text }
    return String(text[text.index(after: end)...]).trimmingCharacters(in: .whitespaces)
}

private func archived<T: NSObject & NSSecureCoding>(_ object: T) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true) else { return nil }
    return try? NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)
}

@available(iOS 26.1, macCatalyst 26.1, *)
func runVisualEffectTests() {
    let dark = UIBlurEffect(style: .dark)
    check(dark == UIBlurEffect(style: .dark) && dark !== UIBlurEffect(style: .dark), "blurs of one style are equal, not the same object")
    check(dark.hash == UIBlurEffect(style: .dark).hash, "and hash alike")
    check(dark != UIBlurEffect(style: .light), "other styles differ")
    check((dark.copy() as AnyObject) === dark, "a blur is its own copy")
    check(tail(dark) == "style=UIBlurEffectStyleDark", "a traditional blur prints its style")
    check(tail(UIBlurEffect(style: .systemMaterial)) == "material=6, blendingMode=1, emphasized=NO", "a material prints its number")
    check(tail(UIBlurEffect(style: .systemChromeMaterialDark)) == "material=3, blendingMode=1, emphasized=NO", "the dark chrome material")
    check(archived(dark) == dark, "a blur survives archiving")

    let vibrancy = UIVibrancyEffect(blurEffect: dark)
    check(vibrancy == UIVibrancyEffect(blurEffect: dark, style: .label), "vibrancy is for labels unless told otherwise")
    check(vibrancy != UIVibrancyEffect(blurEffect: UIBlurEffect(style: .light)), "vibrancy for another blur differs")
    check(tail(UIVibrancyEffect(blurEffect: dark, style: .fill)) == "style=UIBlurEffectStyleDark", "over a traditional blur the vibrancy style is not printed")
    check(tail(UIVibrancyEffect(blurEffect: UIBlurEffect(style: .systemMaterial), style: .fill))
          == "style=UIBlurEffectStyleSystemMaterial vibrancyStyle=UIVibrancyEffectStyleFill", "over a material it is")
    let fill = UIVibrancyEffect(blurEffect: UIBlurEffect(style: .systemMaterial), style: .fill)
    check(archived(fill) == fill, "vibrancy survives archiving")

    let glass = UIGlassEffect(style: .clear)
    check(!glass.isInteractive && glass.tintColor == nil, "glass starts still and untinted")
    glass.isInteractive = true
    glass.tintColor = .red
    let copied = glass.copy() as! UIGlassEffect
    check(copied !== glass && copied.isInteractive && copied.tintColor == .red && copied == glass, "a glass copy is a new equal effect")
    check(UIGlassEffect() == UIGlassEffect() && UIGlassEffect() != UIGlassEffect(style: .clear), "glass is equal by style")
    let tinted = UIGlassEffect()
    tinted.tintColor = .blue
    check(tinted != UIGlassEffect(), "and by tint")
    check(archived(glass) == glass, "glass survives archiving")

    let container = UIGlassContainerEffect()
    check(container.spacing == 0, "a container starts with no spacing")
    container.spacing = 3
    check((container.copy() as! UIGlassContainerEffect).spacing == 3 && container == container.copy() as! NSObject, "a container copies its spacing")

    check(tail(UIColorEffect(color: .red)) == "color=UIExtendedSRGBColorSpace 1 0 0 1", "a color effect prints its color")
    check(tail(UIColorEffect(color: nil)) == "color=UIExtendedGrayColorSpace 0 0", "no color is clear")
    check(UIColorEffect(color: .red) == UIColorEffect(color: .red) && UIColorEffect(color: .red) != UIColorEffect(color: .blue), "color effects are equal by color")
    let plain = UIVisualEffect()
    check(plain != UIVisualEffect() && (plain.copy() as AnyObject) === plain, "a plain effect equals only itself")

    let view = UIVisualEffectView(effect: dark)
    check(view.frame == .zero && view.effect == dark, "an effect view starts empty with its effect")
    check(view.contentView.autoresizingMask == [.flexibleWidth, .flexibleHeight], "the content view follows the effect view's size")
    view.frame = CGRect(x: 0, y: 0, width: 100, height: 50)
    view.layoutIfNeeded()
    check(view.contentView.frame == CGRect(x: 0, y: 0, width: 100, height: 50), "the content view fills the effect view")
    let child = UIView()
    view.contentView.addSubview(child)
    check(child.superview === view.contentView, "subviews go in the content view")
    check(UIVisualEffectView(frame: CGRect(x: 1, y: 2, width: 3, height: 4)).contentView.frame == CGRect(x: 0, y: 0, width: 3, height: 4),
          "an effect view made at a frame has a content view of its size")
    check(UIVisualEffectView(effect: nil).effect == nil, "an effect view can have no effect")
    let glassView = UIVisualEffectView(effect: glass)
    let kept = glassView.effect as? UIGlassEffect
    check(kept !== glass && kept?.isInteractive == true && kept?.tintColor == .red, "an effect view keeps a copy of glass")
    check(view.effect === dark, "and the blur itself, which is its own copy")
    let colored = UIVisualEffectView(effect: UIColorEffect(color: .red))
    check(colored.contentView.backgroundColor == .red, "a color effect colors the content view")

    let extensionView = UIBackgroundExtensionView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    check(extensionView.contentView == nil && extensionView.automaticallyPlacesContentView, "a background extension view starts empty and placing")
    let content = UIView()
    extensionView.contentView = content
    extensionView.layoutIfNeeded()
    check(content.superview === extensionView && content.frame == extensionView.bounds, "its content view fills it")
    let manual = UIView(frame: CGRect(x: 5, y: 5, width: 10, height: 10))
    extensionView.automaticallyPlacesContentView = false
    extensionView.contentView = manual
    extensionView.layoutIfNeeded()
    check(content.superview == nil && manual.frame == CGRect(x: 5, y: 5, width: 10, height: 10), "a new content view replaces the old, placed by hand")
    extensionView.contentView = nil
    check(manual.superview == nil, "no content view takes the last one out")

    // The Symbols classes are reached by name, as the tests do not link Symbols.
    if let replaceClass = NSClassFromString("NSSymbolReplaceContentTransition") as? NSObject.Type,
       let replace = replaceClass.perform(NSSelectorFromString("transition"))?.takeUnretainedValue(),
       let made = UISymbolContentTransition.perform(NSSelectorFromString("transitionWithContentTransition:"), with: replace)?.takeUnretainedValue() as? UISymbolContentTransition {
        let held = made.value(forKey: "contentTransition") as AnyObject?
        check(held != nil && held !== replace, "a symbol content transition keeps a copy of the transition")
        check(made.value(forKey: "options") != nil, "and default options")
        check((made.copy() as AnyObject) !== made, "a copy is a new transition")
        if let data = try? NSKeyedArchiver.archivedData(withRootObject: made, requiringSecureCoding: true),
           let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UISymbolContentTransition.self, from: data) {
            check(back.value(forKey: "contentTransition") != nil, "and it survives an archive")
        } else {
            check(false, "a symbol content transition can be archived")
        }
    }
}

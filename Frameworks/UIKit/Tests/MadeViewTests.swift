import Foundation
import UIKit

// Views and cells made with init and init(frame:), given what a program gives them, and archived. The values were
// recorded on Mac Catalyst 27.0 by making the same objects there. The initializers some headers mark unavailable are
// called through the runtime, as an Objective-C program without those marks, or a nib, calls them.

/// An object made with -init, whatever the class's header says of it.
func madeWithInit<Object: NSObject>(_ type: Object.Type) -> Object { (type as NSObject.Type).init() as! Object }

/// What is read back from an object's archive; nil when the class gives nothing back.
func readBack<Object: NSObject>(_ object: Object) -> Object? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? Object
}

/// What is read back from an object's secure archive, which lets no other class be the one archived; nil when the class
/// cannot be archived securely or gives nothing back.
func readBackSecurely<Object: NSObject>(_ object: Object) -> Object? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true) else { return nil }
    return (try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [type(of: object)], from: data)) as? Object
}

/// The name of the Objective-C exception the work raises, in a child process as in raisesInChild; nil for none.
func exceptionNameInChild(_ work: () -> Void) -> String? {
    var ends: [Int32] = [0, 0]
    guard pipe(&ends) == 0 else { return nil }
    raisedNamePipe = ends[1]
    let raised = raisesInChild {
        // The name is written before the handler of raisesInChild would run, which this one stands in for.
        NSSetUncaughtExceptionHandler { exception in
            let name = Array(exception.name.rawValue.utf8)
            write(raisedNamePipe, name, name.count)
            _exit(42)
        }
        work()
    }
    close(ends[1])
    var bytes = [UInt8](repeating: 0, count: 256)
    let count = read(ends[0], &bytes, bytes.count)
    close(ends[0])
    return raised && count > 0 ? String(decoding: bytes[..<count], as: UTF8.self) : nil
}
private nonisolated(unsafe) var raisedNamePipe: Int32 = -1

private final class SetUpView: UIView {
    var setUps = 0
    override init(frame: CGRect) { super.init(frame: frame); setUps += 1 }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

private final class SetUpCell: UITableViewCell {
    var setUps = 0
    var askedFrame = CGRect.null
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) { super.init(style: style, reuseIdentifier: reuseIdentifier); setUps += 1 }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

private final class SetUpEffectView: UIVisualEffectView {
    var setUps = 0
    override init(effect: UIVisualEffect?) { super.init(effect: effect); setUps += 1 }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

private final class SetUpController: UIViewController {
    var setUps = 0
    override init(nibName: String?, bundle: Bundle?) { super.init(nibName: nibName, bundle: bundle); setUps += 1 }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

/// A collection view that brings its own layout, whichever way it is made.
private final class OwnLayoutCollectionView: UICollectionView {
    static var givenNone = 0
    override init(frame: CGRect, collectionViewLayout: UICollectionViewLayout) {
        if isNil(collectionViewLayout) { Self.givenNone += 1 }
        super.init(frame: frame, collectionViewLayout: UICollectionViewFlowLayout())
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

/// Whether an argument declared as never nil is nil all the same.
@inline(never) private func isNil(_ object: AnyObject) -> Bool { unsafeBitCast(object, to: UInt.self) == 0 }

@MainActor func runMadeViewTests() {
    // A subclass's own designated initializer runs once, whichever way the object is made.
    check(SetUpView().setUps == 1 && madeWithInit(SetUpView.self).setUps == 1, "init sets a view's subclass up once, through init(frame:)")
    check(SetUpCell().setUps == 1 && SetUpCell(frame: .zero).setUps == 1, "init and init(frame:) set a cell's subclass up once, through its style")
    check(SetUpController().setUps == 1, "init sets a controller's subclass up once, through init(nibName:bundle:)")
    let effectSubclass = SetUpEffectView(frame: CGRect(x: 1, y: 2, width: 30, height: 40))
    check(effectSubclass.setUps == 1 && effectSubclass.frame == CGRect(x: 1, y: 2, width: 30, height: 40)
        && effectSubclass.contentView.frame == CGRect(x: 0, y: 0, width: 30, height: 40),
          "QUIRK: init(frame:) of an effect view goes through init(effect:), and the content fills the frame")

    // Sizes.
    check(UITableViewCell().frame.size == CGSize(width: 320, height: 44) && UITableViewCell(frame: CGRect(x: 1, y: 2, width: 3, height: 4)).frame
        == CGRect(x: 0, y: 0, width: 320, height: 44), "QUIRK: a cell made with init or init(frame:) is 320 by 44")
    check(UIPickerView().frame.size == CGSize(width: 320, height: 216), "QUIRK: a picker made with no size is 320 by 216")
    check(UIRefreshControl().frame.size == CGSize(width: 320, height: 60), "QUIRK: a refresh control is 320 by 60")
    check(UIWindow().frame.size == UIScreen.main.bounds.size, "a window made with init is as large as the screen")

    // Views that show a configuration show nothing until they have one.
    let list = madeWithInit(UIListContentView.self)
    list.layoutIfNeeded()
    check(list.subviews.isEmpty && list.intrinsicContentSize == CGSize(width: -1, height: 16) && list.sizeThatFits(.zero) == CGSize(width: 0, height: 16)
        && list.textLayoutGuide == nil && list.alpha == 1, "QUIRK: a list content view with no configuration shows nothing")
    check(readBack(list) == nil, "QUIRK: nor does it come back from an archive")
    var content = UIListContentConfiguration.cell()
    content.text = "t"
    list.configuration = content
    list.layoutIfNeeded()
    check(list.subviews.count == 1 && list.textLayoutGuide != nil && list.intrinsicContentSize.width > 16 && (list.configuration as? UIListContentConfiguration)?.text == "t",
          "and shows the one it is given")
    check((readBack(list)?.configuration as? UIListContentConfiguration)?.text == "t", "which is archived")

    let unavailable = madeWithInit(UIContentUnavailableView.self)
    unavailable.layoutIfNeeded()
    check(unavailable.subviews.isEmpty && unavailable.intrinsicContentSize == CGSize(width: -1, height: 16) && !unavailable.isScrollEnabled,
          "QUIRK: a content-unavailable view with no configuration shows nothing")
    check(readBack(unavailable) == nil, "QUIRK: nor does it come back from an archive")
    var empty = UIContentUnavailableConfiguration.empty()
    empty.text = "t"
    unavailable.configuration = empty
    unavailable.frame = CGRect(x: 1, y: 2, width: 300, height: 400)
    unavailable.isScrollEnabled = true
    unavailable.tag = 4
    unavailable.layoutIfNeeded()
    check(unavailable.subviews.count == 1 && unavailable.sizeThatFits(.zero).height > 16, "and shows the one it is given")
    let unavailableRead = readBack(unavailable)
    check((unavailableRead?.configuration as? UIContentUnavailableConfiguration)?.text == "t" && unavailableRead?.frame == unavailable.frame && unavailableRead?.tag == 4
        && unavailableRead?.subviews.count == 1, "which is archived with the view's own values")
    check(unavailableRead?.isScrollEnabled == false, "QUIRK: whether it scrolls is not archived")

    // An effect view's archive.
    let effect = UIVisualEffectView(effect: UIBlurEffect(style: .light))
    effect.frame = CGRect(x: 1, y: 2, width: 30, height: 40)
    effect.tag = 4
    let label = UILabel()
    label.text = "in"
    effect.contentView.addSubview(label)
    effect.contentView.backgroundColor = .red
    let effectRead = readBack(effect)
    check(effectRead?.frame == effect.frame && effectRead?.tag == 4 && effectRead?.effect is UIBlurEffect, "an effect view is archived with its frame and effect")
    check(effectRead?.contentView.frame == CGRect(x: 0, y: 0, width: 30, height: 40) && (effectRead?.contentView.subviews.first as? UILabel)?.text == "in"
        && effectRead?.contentView.subviews.count == 1 && effectRead?.contentView.backgroundColor == .red, "with what is in its content view, once")
    check(effectRead?.subviews.filter { $0 === effectRead?.contentView }.count == 1 && effectRead?.subviews.count == effect.subviews.count,
          "and one content view")
    let inside = effect.contentView
    (inside.alpha, inside.clipsToBounds, inside.isHidden, inside.tag) = (0.5, true, true, 7)
    (inside.tintColor, inside.contentMode, inside.isUserInteractionEnabled) = (.green, .center, false)
    (inside.isMultipleTouchEnabled, inside.isExclusiveTouch, inside.autoresizesSubviews) = (true, true, false)
    (inside.semanticContentAttribute, inside.restorationIdentifier) = (.forceRightToLeft, "r")
    (inside.preservesSuperviewLayoutMargins, inside.insetsLayoutMarginsFromSafeArea) = (true, false)
    inside.setContentHuggingPriority(.required, for: .horizontal)
    if let read = readBack(effect)?.contentView {
        check(read.alpha == 0.5 && read.clipsToBounds && read.isHidden && read.tag == 7, "a content view is read back with its transparency, clipping and tag")
        check(read.tintColor == .green && read.contentMode == .center && !read.isUserInteractionEnabled && read.isMultipleTouchEnabled
            && read.isExclusiveTouch && !read.autoresizesSubviews, "its tint, content mode and touches")
        check(read.semanticContentAttribute == .forceRightToLeft && read.restorationIdentifier == "r" && read.preservesSuperviewLayoutMargins
            && !read.insetsLayoutMarginsFromSafeArea && read.contentHuggingPriority(for: .horizontal) == .required, "and its direction, margins and priorities")
        check(type(of: read) == type(of: inside), "as a content view")
    } else {
        check(false, "an effect view is read back")
    }
    inside.transform = CGAffineTransform(scaleX: 2, y: 2)
    inside.autoresizingMask = []
    let scaled = readBack(effect)?.contentView
    check(scaled?.transform == inside.transform && scaled?.frame == CGRect(x: 0, y: 0, width: 30, height: 40) && scaled?.autoresizingMask == [.flexibleWidth, .flexibleHeight],
          "QUIRK: a content view read back fills the effect view, whatever its transform and resizing were")
    check(readBack(readBack(effect)!)?.contentView.subviews.count == 1, "and one read back can be archived again")
    let untouched = UIVisualEffectView(effect: UIBlurEffect(style: .light))
    untouched.tag = 3
    check(readBackSecurely(untouched)?.effect is UIBlurEffect && readBackSecurely(untouched)?.tag == 3, "an effect view can be in a secure archive")
    _ = untouched.contentView
    check(readBackSecurely(untouched) == nil, "QUIRK: but not once its content view has been asked for")

    // The other views' archives keep the view's own values.
    let input = UIInputView(frame: CGRect(x: 1, y: 2, width: 30, height: 40), inputViewStyle: .keyboard)
    input.allowsSelfSizing = true
    input.addSubview(UILabel())
    let inputRead = readBack(input)
    check(inputRead?.frame == input.frame && inputRead?.subviews.first is UILabel, "an input view is archived with its frame and subviews")
    check(inputRead?.inputViewStyle == .default && inputRead?.allowsSelfSizing == false, "QUIRK: but not its style or self-sizing")

    let cursor = UIStandardTextCursorView(frame: CGRect(x: 1, y: 2, width: 30, height: 40))
    check(cursor.isUserInteractionEnabled && cursor.tintColor == .systemBlue && !cursor.isBlinking, "QUIRK: a cursor view takes touches and is blue")
    cursor.tintColor = .red
    cursor.isBlinking = true
    let cursorRead = readBack(cursor)
    check(cursorRead?.frame == cursor.frame && cursorRead?.tintColor == .red && cursorRead?.isBlinking == false, "and is archived, but for its blinking")

    let popover = madeWithInit(UIPopoverBackgroundView.self)
    popover.frame = CGRect(x: 1, y: 2, width: 30, height: 40)
    popover.tag = 3
    check(readBack(popover)?.frame == popover.frame && readBack(popover)?.tag == 3, "a popover's background view is archived")
    check(exceptionNameInChild { _ = popover.arrowOffset } == "NSInternalInconsistencyException", "and has no arrow of its own")

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        let extending = madeWithInit(UIBackgroundExtensionView.self)
        extending.frame = CGRect(x: 1, y: 2, width: 50, height: 60)
        check(extending.contentView == nil && extending.automaticallyPlacesContentView, "a background extension view starts empty")
        extending.contentView = UILabel()
        extending.addSubview(UIView())
        extending.layoutIfNeeded()
        check(extending.contentView?.frame == CGRect(x: 0, y: 0, width: 50, height: 60), "and lays its content over its bounds")
        extending.automaticallyPlacesContentView = false
        let read = readBack(extending)
        check(read?.frame == extending.frame && read?.contentView is UILabel && read?.contentView?.superview === read && read?.subviews.count == 2
            && read?.automaticallyPlacesContentView == false, "which is archived once")
    }

    // An indicator with no size of its own.
    let spinner = UIActivityIndicatorView()
    check(spinner.isHidden && spinner.hidesWhenStopped && !spinner.isAnimating && spinner.style == .medium && spinner.frame == .zero, "an indicator starts stopped and hidden")
    check(readBack(spinner)?.frame == .zero, "QUIRK: an indicator is read back at the size it had")
    spinner.style = .large
    spinner.hidesWhenStopped = false
    spinner.color = .red
    spinner.startAnimating()
    let spinning = readBack(spinner)
    check(spinning?.isAnimating == true && spinning?.style == .large && spinning?.color == .red && spinning?.hidesWhenStopped == false && spinning?.isHidden == false,
          "and with its style, color and state")

    // A paste control.
    let look = UIPasteControl.Configuration()
    look.baseForegroundColor = .red
    look.cornerRadius = 4
    look.displayMode = .labelOnly
    let paste = UIPasteControl(configuration: look)
    paste.frame = CGRect(x: 1, y: 2, width: 30, height: 40)
    let pasteRead = readBack(paste)
    check(pasteRead?.configuration.baseForegroundColor == .red && pasteRead?.configuration.cornerRadius == 4 && pasteRead?.configuration.displayMode == .labelOnly
        && pasteRead?.frame == paste.frame, "a paste control is archived with its look")
    check(readBackSecurely(look)?.baseForegroundColor == .red && readBackSecurely(look)?.displayMode == .labelOnly, "whose look can be in a secure archive")
    check(madeWithInit(UIPasteControl.self).target == nil && readBack(look)?.cornerRadius == 4, "and one made with init has no target")

    // The web view, which only the runtime gives on Mac Catalyst.
    if let type = NSClassFromString("UIWebView") as? UIView.Type {
        let web = type.init(frame: CGRect(x: 1, y: 2, width: 30, height: 40))
        web.setValue(true, forKey: "scalesPageToFit")
        web.setValue(3, forKey: "paginationMode")
        web.setValue(5, forKey: "dataDetectorTypes")
        web.backgroundColor = .red
        _ = web.value(forKey: "scrollView")
        let read = readBack(web)
        check(read?.frame == web.frame && read?.backgroundColor == .red && read?.value(forKey: "scalesPageToFit") as? Bool == true
            && read?.value(forKey: "dataDetectorTypes") as? Int == 5, "a web view is archived with its scaling and detectors")
        check(read?.value(forKey: "paginationMode") as? Int == 0, "QUIRK: but not its pagination")
        check(read?.subviews.isEmpty == true, "and its own scroll view is made again")
    }

    // A collection view needs a layout, which a subclass may bring.
    let own = OwnLayoutCollectionView(frame: CGRect(x: 1, y: 2, width: 30, height: 40))
    check(own.collectionViewLayout is UICollectionViewFlowLayout && own.frame == CGRect(x: 1, y: 2, width: 30, height: 40)
        && OwnLayoutCollectionView().collectionViewLayout is UICollectionViewFlowLayout, "a collection view's subclass may bring its own layout")
    check(OwnLayoutCollectionView.givenNone == 2, "QUIRK: which is asked for with a nil one by init and init(frame:)")
}

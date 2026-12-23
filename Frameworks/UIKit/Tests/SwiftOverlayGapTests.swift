import Darwin
import Foundation
import UIKit

// The Swift overlay's alert and sheet initializers, event handler enumeration, popover source frames,
// literals, resources, font metrics, context menu and text item menu configurations. Every expectation
// was recorded from the system's UIKit on Mac Catalyst 27.0, and this file passes against it as well
// as ours.

private final class HandlerTarget: NSObject {
    @objc func act(_ sender: Any?) {}
    @objc func other() {}
}

private final class SourceItem: NSObject, UIPopoverPresentationControllerSourceItem {
    let rect: CGRect
    init(_ rect: CGRect) { self.rect = rect }
    func __frame(in referenceView: UIView) -> CGRect { rect }
}

/// The C library's fork, which Swift marks unavailable on Mac Catalyst.
@_silgen_name("fork") private func forkProcess() -> pid_t

/// Whether the block stops the program: it runs in a child process, which must die of a signal.
private func stopsTheProgram(_ body: () -> Void) -> Bool {
    fflush(stdout)
    let child = forkProcess()
    if child == 0 {
        // The child's output would repeat the parent's; it says nothing.
        let null = open("/dev/null", O_WRONLY)
        dup2(null, 1)
        dup2(null, 2)
        body()
        _exit(0)
    }
    var status: Int32 = 0
    waitpid(child, &status, 0)
    // A signal number in the low seven bits means the child was killed by it.
    return status & 0x7f != 0 && status & 0x7f != 0x7f
}

@MainActor func runSwiftOverlayGapTests() {
    // The variadic alert: the cancel button, then the others, none of them marked the first other one.
    let alert = UIAlertView(title: "T", message: "M", delegate: nil, cancelButtonTitle: "C", otherButtonTitles: "A", "B")
    check(alert.numberOfButtons == 3 && (0..<3).map { alert.buttonTitle(at: $0) } == ["C", "A", "B"], "an alert's buttons are the cancel one and the others")
    check(alert.cancelButtonIndex == 0 && alert.firstOtherButtonIndex == -1, "an alert's indexes: \(alert.cancelButtonIndex) \(alert.firstOtherButtonIndex)")
    check(alert.title == "T" && alert.message == "M" && alert.frame == .zero, "an alert keeps its title and message")
    let plainAlert = UIAlertView(title: "T", message: "M", delegate: nil, cancelButtonTitle: nil, otherButtonTitles: "A")
    check(plainAlert.numberOfButtons == 1 && plainAlert.cancelButtonIndex == -1 && plainAlert.firstOtherButtonIndex == -1, "an alert without a cancel button")

    // The variadic sheet: destructive, cancel, then the others.
    let sheet = UIActionSheet(title: "T", delegate: nil, cancelButtonTitle: "C", destructiveButtonTitle: "D", otherButtonTitles: "A", "B")
    check(sheet.numberOfButtons == 4 && (0..<4).map { sheet.buttonTitle(at: $0) } == ["D", "C", "A", "B"], "a sheet's buttons in order")
    check(sheet.destructiveButtonIndex == 0 && sheet.cancelButtonIndex == 1 && sheet.firstOtherButtonIndex == -1, "a sheet's indexes")
    check(sheet.title == "T" && sheet.actionSheetStyle.rawValue == 0, "a sheet keeps its title, with the default style")
    let plainSheet = UIActionSheet(title: nil, delegate: nil, cancelButtonTitle: nil, destructiveButtonTitle: nil, otherButtonTitles: "A")
    check(plainSheet.numberOfButtons == 1 && plainSheet.cancelButtonIndex == -1 && plainSheet.destructiveButtonIndex == -1
          && plainSheet.firstOtherButtonIndex == -1 && plainSheet.value(forKey: "title") == nil, "a sheet with only another button")

    // Event handlers come in the order they were added, each with every event it is for.
    let control = UIControl()
    let target = HandlerTarget()
    control.addTarget(target, action: #selector(HandlerTarget.act(_:)), for: [.touchUpInside, .valueChanged])
    control.addAction(UIAction(title: "x") { _ in }, for: .primaryActionTriggered)
    control.addTarget(nil, action: #selector(HandlerTarget.other), for: .editingChanged)
    control.addAction(UIAction(title: "y") { _ in }, for: [.touchDown, .touchUpInside])
    var handlers: [String] = []
    control.enumerateEventHandlers { action, pair, events, _ in
        let pairText = pair.map { "\($0.0 == nil ? "nil" : "target") \($0.1)" } ?? "none"
        handlers.append("\(action?.title ?? "none") \(pairText) \(events.rawValue)")
    }
    check(handlers == ["none target act: 4160", "x none 8192", "none nil other 131072", "y none 65"], "event handlers: \(handlers)")
    var visited = 0
    control.enumerateEventHandlers { _, _, _, stop in visited += 1; stop = true }
    check(visited == 1, "setting stop ends the enumeration")

    // A source item's frame: nil only for the null rectangle.
    let reference = UIView()
    for rect in [CGRect.zero, CGRect(x: 1, y: 2, width: 3, height: 4), .infinite, CGRect(x: 1, y: 1, width: -3, height: 0)] {
        check((SourceItem(rect) as any UIPopoverPresentationControllerSourceItem).frame(in: reference) == rect, "the frame \(rect) is kept")
    }
    check((SourceItem(.null) as any UIPopoverPresentationControllerSourceItem).frame(in: reference) == nil, "a null frame is nil")
    let lone = UIView(frame: CGRect(x: 5, y: 5, width: 10, height: 10))
    check((lone as any UIPopoverPresentationControllerSourceItem).frame(in: reference) == CGRect(x: 5, y: 5, width: 10, height: 10),
          "a view outside the reference view's tree gives its frame")

    // Literals and resources.
    let literal = UIColor(_colorLiteralRed: 0.5, green: 0.25, blue: 1.5, alpha: 0.75)
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    check(literal.getRed(&red, green: &green, blue: &blue, alpha: &alpha) && [red, green, blue, alpha] == [0.5, 0.25, 1.5, 0.75],
          "a color literal keeps components outside 0 to 1: \([red, green, blue, alpha])")
    let tenth = #colorLiteral(red: 0.1, green: 0.2, blue: 0.3, alpha: 1)
    check(tenth != UIColor(red: 0.1, green: 0.2, blue: 0.3, alpha: 1)
          && tenth == UIColor(red: CGFloat(Float(0.1)), green: CGFloat(Float(0.2)), blue: CGFloat(Float(0.3)), alpha: 1),
          "a color literal's components are single precision")
    let picture = UIGraphicsImageRenderer(size: CGSize(width: 3, height: 2)).image { _ in
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 3, height: 2))
    }
    let file = Bundle.main.bundleURL.appendingPathComponent("SwiftOverlayGapTests-literal.png")
    if (try? picture.pngData()?.write(to: file)) != nil {
        let named = UIImage(named: "SwiftOverlayGapTests-literal")
        let image = UIImage(imageLiteralResourceName: "SwiftOverlayGapTests-literal")
        check(named != nil && image.size == named?.size && image.scale == named?.scale, "an image literal is the named image: \(image.size)")
        try? FileManager.default.removeItem(at: file)
    }
    check(stopsTheProgram { _ = UIImage(imageLiteralResourceName: "SwiftOverlayGapTests-none") }, "an image literal naming no image stops the program")
    check(stopsTheProgram { _ = UIColor(resource: ColorResource(name: "SwiftOverlayGapTests-none", bundle: .main)) },
          "a color resource naming no color stops the program")

    // A text style's metrics are new metrics of that style each time.
    let metrics = UIFont.TextStyle.title1.metrics
    check(metrics.scaledValue(for: 10) == UIFontMetrics(forTextStyle: .title1).scaledValue(for: 10), "a text style's metrics scale as the style's")
    check(UIFont.TextStyle.body.metrics !== UIFont.TextStyle.body.metrics, "each read makes new metrics")

    check(URLResourceValues().thumbnailDictionary == nil, "resource values without thumbnails have none")

    // The context menu configuration's Swift initializer.
    let named = UIContextMenuConfiguration(identifier: "x" as NSString, previewProvider: nil, actionProvider: nil)
    check((named.identifier as? String) == "x", "a configuration keeps its identifier")
    let unnamed = UIContextMenuConfiguration(previewProvider: nil, actionProvider: nil)
    check(unnamed.identifier is NSUUID, "a configuration without an identifier gets a UUID: \(unnamed.identifier)")

    // Text item menu configurations with each kind of preview.
    let menu = UIMenu(title: "m", children: [])
    for preview in [UITextItem.MenuConfiguration.Preview.default, .view(UIView()), nil] as [UITextItem.MenuConfiguration.Preview?] {
        check(UITextItem.MenuConfiguration(preview: preview, menu: menu).isKind(of: NSClassFromString("UITextItemMenuConfiguration")!),
              "a text item menu configuration with the preview \(String(describing: preview))")
    }
}

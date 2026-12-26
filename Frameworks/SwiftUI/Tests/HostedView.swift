import Foundation
import MachO
import SwiftUI
#if targetEnvironment(macCatalyst)
import UIKit
#else
import AppKit
#endif

// The ordinary use of SwiftUI: a program built against the SDK, as an app is,
// that hosts a view in a window system's view, asks for its size and lays it
// out. Scripts/test-swiftuicore.sh runs it with the system's SwiftUI first,
// which checks the expectations, then with this repository's under the
// system's AppKit or UIKit. Given a directory, it also checks that SwiftUI is
// the one there.

var failures = 0
func check(_ isTrue: Bool, _ what: String) {
    if !isTrue { failures += 1; print("FAIL: \(what)") }
}

/// The sizes the view was laid out with.
final class Record {
    var sizes: [CGSize] = []
}

struct Hosted: View {
    let record: Record

    var body: some View {
        VStack(spacing: 0) {
            Text("Hello")
            Color.red.frame(width: 90, height: 50)
        }
        .background(GeometryReader { proxy -> Color in
            record.sizes.append(proxy.size)
            return Color.clear
        })
    }
}

MainActor.assumeIsolated {
    let record = Record()
    // An environment first: SwiftUICore reaches SwiftUI for it.
    _ = EnvironmentValues()
    #if targetEnvironment(macCatalyst)
    let controller = UIHostingController(rootView: Hosted(record: record))
    let fitting = controller.sizeThatFits(in: CGSize(width: 400, height: 400))
    let view: UIView = controller.view
    view.frame = CGRect(origin: .zero, size: fitting)
    view.setNeedsLayout()
    view.layoutIfNeeded()
    #else
    let view = NSHostingView(rootView: Hosted(record: record))
    let fitting = view.fittingSize
    view.frame = CGRect(origin: .zero, size: fitting)
    view.needsLayout = true
    view.layoutSubtreeIfNeeded()
    #endif
    // The text's height is the font's, so only the rest is exact.
    check(fitting.width == 90, "as wide as the widest child: \(fitting)")
    check(fitting.height > 60 && fitting.height < 100, "a line of text and 50 points high: \(fitting)")
    #if !targetEnvironment(macCatalyst)
    // UIKit's hosting view places its content in a window only, the system's
    // too, and a program without a bundle can't make one there.
    check(record.sizes.contains { $0.width == 90 && $0.height > 60 }, "the view is laid out: \(record.sizes)")
    #endif
}

if CommandLine.arguments.count > 1 {
    let paths = (0 ..< _dyld_image_count()).map { String(cString: _dyld_get_image_name($0)) }
    let loaded = paths.filter { ($0 as NSString).lastPathComponent == "SwiftUI" }
    check(loaded.count == 1 && loaded[0].hasPrefix(CommandLine.arguments[1]), "SwiftUI is the one built here: \(loaded)")
}
if failures == 0 { print("ok") }
exit(failures == 0 ? 0 : 1)

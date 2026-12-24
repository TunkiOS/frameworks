import CoreText
import Foundation
import UIKit

// NSTextAlignment and UIImage.ResizingMode have other raw values on Intel Mac Catalyst than on the iOS
// ABI, while the numbers in an archive are the same on both. Every expectation was recorded from the
// system's UIKit on Mac Catalyst 27.0, built for arm64-apple-ios18.0-macabi and for
// x86_64-apple-ios18.0-macabi (run under Rosetta), and this file passes against it as well as ours.

@_silgen_name("NSTextAlignmentToCTTextAlignment")
private func alignmentToCoreText(_ alignment: Int) -> UInt8

/// The archive of an object as its property list objects.
private func archivedObjects(_ object: NSObject) -> [[String: Any]] {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          let objects = plist["$objects"] as? [Any] else { return [] }
    return objects.compactMap { $0 as? [String: Any] }.filter { $0["$classes"] == nil }
}

/// The strings an archive holds.
private func archivedStrings(_ object: NSObject) -> [String] {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          let objects = plist["$objects"] as? [Any] else { return [] }
    return objects.compactMap { $0 as? String }
}

/// The value of a key in any object of an archive.
private func archived(_ object: NSObject, _ key: String) -> Any? {
    archivedObjects(object).lazy.compactMap { $0[key] }.first
}

/// An object archived, with its archive changed, then read back.
private func reread<T: NSObject>(_ object: T, change: (inout [String: Any]) -> Void) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          var plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          var objects = plist["$objects"] as? [Any] else { return nil }
    for index in objects.indices {
        if var values = objects[index] as? [String: Any], values["$classes"] == nil { change(&values); objects[index] = values }
    }
    plist["$objects"] = objects
    guard let changed = try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: changed) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? T
}

/// An interface file with one label for each alignment Interface Builder names, tagged 1 to 5.
private let alignedLabelsXIB = """
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.XIB" version="3.0" toolsVersion="23504" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" colorMatched="YES">
    <dependencies>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="23506"/>
    </dependencies>
    <objects>
        <placeholder placeholderIdentifier="IBFilesOwner" id="-1" userLabel="File's Owner"/>
        <placeholder placeholderIdentifier="IBFirstResponder" id="-2" customClass="UIResponder"/>
\(["left", "center", "right", "justified", "natural"].enumerated().map { index, name in """
        <label opaque="NO" userInteractionEnabled="NO" contentMode="left" tag="\(index + 1)" text="\(name)" textAlignment="\(name)" lineBreakMode="tailTruncation" id="l\(index + 1)">
            <rect key="frame" x="0.0" y="0.0" width="120" height="21"/>
            <fontDescription key="fontDescription" type="system" pointSize="17"/>
        </label>
""" }.joined(separator: "\n"))
    </objects>
</document>
"""

/// The labels of the interface file, compiled with the installed ibtool and loaded, by tag; nil when
/// ibtool cannot compile it. Foundation's Process is not in Mac Catalyst.
private func labelsFromCompiledNib() -> [Int: UILabel]? {
    let root = NSTemporaryDirectory() + "UIKitAlignmentTests-\(getpid())"
    defer { try? FileManager.default.removeItem(atPath: root) }
    try? FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
    let source = root + "/Aligned.xib", compiled = root + "/Aligned.nib"
    guard (try? alignedLabelsXIB.write(toFile: source, atomically: true, encoding: .utf8)) != nil else { return nil }
    var actions: posix_spawn_file_actions_t?
    posix_spawn_file_actions_init(&actions)
    defer { posix_spawn_file_actions_destroy(&actions) }
    posix_spawn_file_actions_addopen(&actions, 1, "/dev/null", O_WRONLY, 0)
    posix_spawn_file_actions_addopen(&actions, 2, "/dev/null", O_WRONLY, 0)
    let arguments = ["xcrun", "ibtool", "--compile", compiled, source, "--target-device", "ipad", "--minimum-deployment-target", "18.0"]
    var argv = arguments.map { strdup($0) } + [nil]
    defer { argv.forEach { free($0) } }
    var pid: pid_t = 0, status: Int32 = 0
    guard posix_spawnp(&pid, arguments[0], &actions, nil, &argv, environ) == 0 else { return nil }
    waitpid(pid, &status, 0)
    guard status == 0, FileManager.default.fileExists(atPath: compiled), let bundle = Bundle(path: root) else { return nil }
    let labels = UINib(nibName: "Aligned", bundle: bundle).instantiate(withOwner: nil, options: nil).compactMap { $0 as? UILabel }
    return Dictionary(labels.map { ($0.tag, $0) }, uniquingKeysWith: { first, _ in first })
}

func runAlignmentNumberingTests() {
    // The enums' own numbers follow the ABI.
    #if arch(x86_64)
    check(NSTextAlignment.right.rawValue == 1 && NSTextAlignment.center.rawValue == 2, "Intel Mac Catalyst numbers right before center")
    check(UIImage.ResizingMode.stretch.rawValue == 0 && UIImage.ResizingMode.tile.rawValue == 1, "Intel Mac Catalyst numbers stretch first")
    check([0, 1, 2, 3, 4].map { alignmentToCoreText($0) } == [0, 1, 2, 3, 4], "Core Text's numbers are the alignments' own")
    #else
    check(NSTextAlignment.center.rawValue == 1 && NSTextAlignment.right.rawValue == 2, "the iOS ABI numbers center before right")
    check(UIImage.ResizingMode.tile.rawValue == 0 && UIImage.ResizingMode.stretch.rawValue == 1, "the iOS ABI numbers tile first")
    check([0, 1, 2, 3, 4].map { alignmentToCoreText($0) } == [0, 2, 1, 3, 4], "Core Text trades center and right")
    #endif
    check(NSTextAlignment.left.rawValue == 0 && NSTextAlignment.justified.rawValue == 3 && NSTextAlignment.natural.rawValue == 4, "the other alignments")
    check(alignmentToCoreText(NSTextAlignment.center.rawValue) == CTTextAlignment.center.rawValue
          && alignmentToCoreText(NSTextAlignment.right.rawValue) == CTTextAlignment.right.rawValue
          && NSTextAlignment(CTTextAlignment.center) == .center && NSTextAlignment(CTTextAlignment.right) == .right, "the Core Text conversions keep the names")

    let alignments: [NSTextAlignment] = [.left, .center, .right, .justified, .natural]

    // Views write UITextAlignment in iOS order.
    let label = { (alignment: NSTextAlignment) -> UILabel in let label = UILabel(); label.text = "x"; label.textAlignment = alignment; return label }
    check(alignments.map { archived(label($0), "UITextAlignment") as? Int } == [0, 1, 2, 3, 4], "a label writes its alignment in iOS order")
    let read = [0, 1, 2, 3, 4, 5, -1, 17, 18].map { number in reread(label(.left)) { if $0["UITextAlignment"] != nil { $0["UITextAlignment"] = number } }?.textAlignment }
    check(read == [.left, .center, .right, .justified, .natural, .natural, .natural, .right, .center],
          "QUIRK: a label reads iOS order; an unknown number is cut to four bits of Core Text order, natural when nothing is left")
    check(alignments.allSatisfy { reread(label($0)) { $0["UITextAlignment"] = nil }?.textAlignment == .left }, "QUIRK: a label without an alignment is left aligned")

    // Text fields, search fields and text views write iOS order too, and read it back by name.
    let field = { (alignment: NSTextAlignment) -> UITextField in let field = UITextField(); field.text = "x"; field.textAlignment = alignment; return field }
    let searchField = { (alignment: NSTextAlignment) -> UISearchTextField in let field = UISearchTextField(); field.textAlignment = alignment; return field }
    let textView = { (alignment: NSTextAlignment) -> UITextView in let view = UITextView(); view.text = "x"; view.textAlignment = alignment; return view }
    check(alignments.map { ArchiveRecorder.written(field($0))["UITextAlignment"] as? Int } == [0, 1, 2, 3, 4], "a text field writes its alignment in iOS order")
    check(alignments.map { ArchiveRecorder.written(searchField($0))["UITextAlignment"] as? Int } == [0, 1, 2, 3, 4], "a search field writes its alignment in iOS order")
    check(alignments.map { ArchiveRecorder.written(textView($0))["UITextAlignment"] as? Int } == [0, 1, 2, 3, 4], "a text view writes its alignment in iOS order")
    check(alignments.map { archived(field($0), "UITextAlignment") as? Int } == [0, 1, 2, 3, 4], "and so it is in a keyed archive")
    check(alignments.allSatisfy { archivedRoundTrip(field($0))?.textAlignment == $0 && archivedRoundTrip(textView($0))?.textAlignment == $0 },
          "a text field and a text view come back with their alignment")
    let numbers = [0, 1, 2, 3, 4, 16, 17, 18, 19, 20, 256, 257]
    let named: [NSTextAlignment] = [.left, .center, .right, .justified, .natural, .left, .right, .center, .justified, .natural, .left, .right]
    check(numbers.map { UITextField(coder: ArchiveTable(["UITextAlignment": $0]))?.textAlignment } == named,
          "QUIRK: a text field reads iOS order, and past four bits the number wraps in Core Text order")
    check(numbers.map { UITextView(coder: ArchiveTable(["UITextAlignment": $0]))?.textAlignment } == named, "QUIRK: so does a text view")
    check(numbers.map { UISearchTextField(coder: ArchiveTable(["UITextAlignment": $0]))?.textAlignment } == named, "QUIRK: and a search field")
    let odd = [5, 6, 15, 21, -1, 255]
    check(odd.map { UITextField(coder: ArchiveTable(["UITextAlignment": $0]))?.textAlignment.rawValue } == [5, 6, 15, 5, 15, 15],
          "QUIRK: a text field keeps a number with no name, cut to four bits, where a label reads natural")
    check(odd.map { UITextView(coder: ArchiveTable(["UITextAlignment": $0]))?.textAlignment.rawValue } == [5, 6, 15, 5, 15, 15], "QUIRK: so does a text view")
    check(UITextField(coder: ArchiveTable([:]))?.textAlignment == .natural && UITextView(coder: ArchiveTable([:]))?.textAlignment == .natural,
          "without an alignment a text field and a text view stay natural")
    for (number, alignment) in [(1, NSTextAlignment.center), (2, .right)] {
        let style = UITextView(coder: ArchiveTable(["UITextAlignment": number, "UIText": "abc"]))?.attributedText?
            .attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle
        check(style?.alignment == alignment, "a text view's paragraph style has the alignment read: \(number)")
    }

    // Paragraph styles write NSAlignment in Core Text order, and none when left aligned.
    let style = { (alignment: NSTextAlignment) -> NSParagraphStyle in let style = NSMutableParagraphStyle(); style.alignment = alignment; return style }
    check(alignments.map { archived(style($0), "NSAlignment") as? Int } == [nil, 2, 1, 3, 4], "a paragraph style writes Core Text order")
    let styles = [0, 1, 2, 3, 4, 5, -1, 17].map { number in reread(style(.justified)) { if $0["NSAlignment"] != nil { $0["NSAlignment"] = number } }?.alignment.rawValue }
    check(styles == [NSTextAlignment.left, .right, .center, .justified, .natural].map(\.rawValue) + [5, 15, NSTextAlignment.right.rawValue],
          "QUIRK: a paragraph style reads Core Text order and keeps an unknown number cut to four bits")
    check(reread(style(.justified)) { $0["NSAlignment"] = nil }?.alignment == .left, "QUIRK: a style without an alignment is left aligned")
    let attributed = NSAttributedString(string: "x", attributes: [.paragraphStyle: style(.center)])
    check(archived(attributed, "NSAlignment") as? Int == 2, "an attributed string's style writes Core Text order too")

    // Tab stops write NSTextAlignment in Core Text order, with the old tab type for right and center.
    let tab = { (alignment: NSTextAlignment) in NSTextTab(textAlignment: alignment, location: 10) }
    check(alignments.map { archived(tab($0), "NSTextAlignment") as? Int } == [nil, 2, 1, 3, 4], "a tab stop writes Core Text order")
    check(alignments.map { archived(tab($0), "NSType") as? Int } == [nil, 2, 1, nil, nil], "a tab stop writes the old tab type")
    check(alignments.allSatisfy { archived(tab($0), "NSAlignment") == nil }, "QUIRK: a tab stop writes no NSAlignment")
    let tabs = [0, 1, 2, 3, 4].map { number in reread(tab(.justified)) { if $0["NSLocation"] != nil { $0["NSTextAlignment"] = number } }?.alignment }
    check(tabs == [.left, .right, .center, .justified, .natural], "a tab stop reads Core Text order")
    let oddTabs = [5, 15, 16, 17, 18, 20, -1, 255].map { number in reread(tab(.justified)) { if $0["NSLocation"] != nil { $0["NSTextAlignment"] = number } }?.alignment.rawValue }
    check(oddTabs == [5, 15] + [NSTextAlignment.left, .right, .center, .natural].map(\.rawValue) + [15, 15],
          "QUIRK: a tab stop keeps an unknown number cut to four bits, as a paragraph style does")
    let types = [0, 1, 2, 3].map { number in reread(tab(.justified)) { if $0["NSLocation"] != nil { $0["NSTextAlignment"] = nil; $0["NSType"] = number } }?.alignment }
    check(types == [.left, .right, .center, .natural], "QUIRK: without NSTextAlignment a tab stop reads its type, a decimal tab as natural")
    check(reread(tab(.center)) { if $0["NSLocation"] != nil { $0["NSType"] = 1 } }?.alignment == .center, "QUIRK: NSTextAlignment wins over NSType")
    check(reread(tab(.right)) { if $0["NSLocation"] != nil { $0["NSAlignment"] = 2 } }?.alignment == .right, "QUIRK: a tab stop does not read NSAlignment")

    // Resizable images write UIResizingMode as tile 0 and stretch 1, and their caps as a string.
    let pixel = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { _ in UIColor.red.setFill(); UIRectFill(CGRect(x: 0, y: 0, width: 4, height: 4)) }
    let caps = UIEdgeInsets(top: 1, left: 2, bottom: 0.5, right: 1.5)
    let tiled = pixel.resizableImage(withCapInsets: caps, resizingMode: .tile), stretched = pixel.resizableImage(withCapInsets: caps, resizingMode: .stretch)
    check(archived(tiled, "UIResizingMode") as? Int == 0 && archived(stretched, "UIResizingMode") as? Int == 1, "an image writes tile 0 and stretch 1")
    check(archived(stretched, "UICapInsets") != nil && archivedStrings(stretched).contains("{1, 2, 0.5, 1.5}"), "an image writes its caps as a string")
    check(archived(pixel, "UIResizingMode") == nil && archived(pixel, "UICapInsets") == nil, "an image that is not resizable writes neither")
    let plainCaps = [pixel.resizableImage(withCapInsets: .zero), pixel.resizableImage(withCapInsets: .zero, resizingMode: .tile),
                     pixel.resizableImage(withCapInsets: .zero).withRenderingMode(.alwaysTemplate)]
    check(plainCaps.allSatisfy { archived($0, "UIResizingMode") as? Int == 0 && archived($0, "UICapInsets") != nil && archivedStrings($0).contains("{0, 0, 0, 0}") },
          "QUIRK: a resizable image with no caps that tiles still writes its caps and mode")
    let zeroStretched = pixel.resizableImage(withCapInsets: .zero, resizingMode: .stretch)
    check(archived(zeroStretched, "UIResizingMode") as? Int == 1 && archived(zeroStretched, "UICapInsets") != nil, "a resizable image with no caps that stretches writes them too")
    let rereadPlainCaps = reread(plainCaps[0]) { _ in }
    check(rereadPlainCaps.map { archived($0, "UIResizingMode") as? Int == 0 && archived($0, "UICapInsets") != nil } == true, "a resizable image with no caps stays resizable when read back")
    let modes = [0, 1, 2, -1].map { number in reread(tiled) { if $0["UIResizingMode"] != nil { $0["UIResizingMode"] = number } }?.resizingMode }
    check(modes == [.tile, .stretch, .stretch, .stretch], "QUIRK: an image reads 0 as tile and any other number as stretch")
    let unmoded = reread(stretched) { $0["UIResizingMode"] = nil }
    check(unmoded?.resizingMode == .tile && unmoded?.capInsets == caps, "an image without a mode tiles, and keeps its caps")

    // A compiled nib numbers its labels' alignments the same way on both ABIs, so each label comes out
    // with the alignment Interface Builder names, whatever number that case has here.
    if let labels = labelsFromCompiledNib() {
        check((1...5).map { labels[$0]?.text } == ["left", "center", "right", "justified", "natural"], "the nib's labels load")
        check((1...5).map { labels[$0]?.textAlignment } == [.left, .center, .right, .justified, .natural], "a nib's labels keep their named alignments")
    } else {
        print("skip: the nib alignment test needs ibtool")
    }
}

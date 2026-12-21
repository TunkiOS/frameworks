import AppKit
import Foundation

// Nibs and storyboards. The interface files below are compiled with the
// installed ibtool when the tests run, into a bundle in a temporary
// directory; the tests are skipped when ibtool is not there. Values marked
// QUIRK were read from the system's AppKit (macOS 27.0.1) loading the same
// compiled files through its public API.

var nibLog: [String] = []

@objc(NibTestOwner) final class NibTestOwner: NSObject {
    @objc var window: NSWindow?
    @objc var button: NSButton?
    var pressed = 0
    @objc func pressed(_ sender: Any?) { pressed += 1 }
    override func awakeFromNib() { nibLog.append("owner awake window=\(window != nil) button=\(button != nil)") }
}

@objc(NibTestViewController) final class NibTestViewController: NSViewController {
    @objc var label: NSTextField?
    override func viewDidLoad() { super.viewDidLoad(); nibLog.append("viewDidLoad \(label?.stringValue ?? "nil")") }
    override func awakeFromNib() { super.awakeFromNib(); nibLog.append("vc awake") }
    override func prepare(for segue: NSStoryboardSegue, sender: Any?) {
        nibLog.append("prepare \(segue.identifier ?? "") \(segue.destinationController is NSViewController)")
    }
}

private let nibHeader = """
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.Cocoa.%@" version="3.0" toolsVersion="22505" targetRuntime="MacOSX.Cocoa" propertyAccessControl="none" useAutolayout="NO"%@>
    <dependencies>
        <plugIn identifier="com.apple.InterfaceBuilder.CocoaPlugin" version="22505"/>
    </dependencies>
"""

private let fieldXML = """
<textField fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="%@">
    <rect key="frame" x="18" y="200" width="200" height="16"/>
    <autoresizingMask key="autoresizingMask" flexibleMaxX="YES" flexibleMinY="YES"/>
    <textFieldCell key="cell" lineBreakMode="clipping" title="%@" id="%@">
        <font key="font" metaFont="system"/>
        <color key="textColor" name="labelColor" catalog="System" colorSpace="catalog"/>
        <color key="backgroundColor" name="textBackgroundColor" catalog="System" colorSpace="catalog"/>
    </textFieldCell>
</textField>
"""

private let buttonXML = """
<button fixedFrame="YES" translatesAutoresizingMaskIntoConstraints="NO" id="%@">
    <rect key="frame" x="14" y="13" width="96" height="32"/>
    <autoresizingMask key="autoresizingMask" flexibleMaxX="YES" flexibleMaxY="YES"/>
    <buttonCell key="cell" type="push" title="%@" bezelStyle="rounded" alignment="center" borderStyle="border" imageScaling="proportionallyDown" inset="2" id="%@">
        <behavior key="behavior" pushIn="YES" lightByBackground="YES" lightByGray="YES"/>
        <font key="font" metaFont="system"/>
    </buttonCell>
    <connections>%@</connections>
</button>
"""

private let windowXML = """
<window title="%@" allowsToolTipsWhenApplicationIsInactive="NO" autorecalculatesKeyViewLoop="NO" releasedWhenClosed="NO" animationBehavior="default" %@>
    <windowStyleMask key="styleMask" titled="YES" closable="YES" miniaturizable="YES" resizable="YES"/>
    <rect key="contentRect" x="196" y="240" width="480" height="270"/>
    <rect key="screenRect" x="0.0" y="0.0" width="1920" height="1055"/>
    %@
</window>
"""

private var simpleXIB: String {
    let button = String(format: buttonXML, "b1", "Press", "bc1", #"<action selector="pressed:" target="-2" id="a1"/>"#)
    let content = """
    <view key="contentView" id="cv1">
        <rect key="frame" x="0.0" y="0.0" width="480" height="270"/>
        <autoresizingMask key="autoresizingMask"/>
        <subviews>\(button)\(String(format: fieldXML, "t1", "Hello", "tc1"))</subviews>
    </view>
    """
    return String(format: nibHeader, "XIB", "") + """
    <objects>
        <customObject id="-2" userLabel="File's Owner" customClass="NibTestOwner">
            <connections>
                <outlet property="window" destination="w1" id="o1"/>
                <outlet property="button" destination="b1" id="o2"/>
            </connections>
        </customObject>
        <customObject id="-1" userLabel="First Responder" customClass="FirstResponder"/>
        <customObject id="-3" userLabel="Application" customClass="NSObject"/>
        \(String(format: windowXML, "Test Window", #"id="w1""#, content))
    </objects>
    </document>
    """
}

private var mainStoryboard: String {
    let window = String(format: windowXML, "Story Window", #"id="w2""#, #"<connections><outlet property="delegate" destination="wc1" id="d1"/></connections>"#)
        .replacingOccurrences(of: "<window ", with: #"<window key="window" "#)
    let button = String(format: buttonXML, "b2", "Next", "bc2", #"<segue destination="vc2" kind="sheet" identifier="ShowDetail" id="seg2"/>"#)
    let field = String(format: fieldXML, "t2", "Scene", "tc2")
    return String(format: nibHeader, "Storyboard.XIB", #" initialViewController="wc1""#) + """
    <scenes>
        <scene sceneID="s1"><objects>
            <windowController storyboardIdentifier="MainWindow" id="wc1" sceneMemberID="viewController">
                \(window)
                <connections>
                    <segue destination="vc1" kind="relationship" relationship="window.shadowedContentViewController" id="seg1"/>
                </connections>
            </windowController>
            <customObject id="fr1" userLabel="First Responder" customClass="NSResponder" sceneMemberID="firstResponder"/>
        </objects></scene>
        <scene sceneID="s2"><objects>
            <viewController storyboardIdentifier="Content" id="vc1" customClass="NibTestViewController" sceneMemberID="viewController">
                <view key="view" id="v1">
                    <rect key="frame" x="0.0" y="0.0" width="480" height="270"/>
                    <autoresizingMask key="autoresizingMask"/>
                    <subviews>\(field)\(button)</subviews>
                </view>
                <connections><outlet property="label" destination="t2" id="o3"/></connections>
            </viewController>
            <customObject id="fr2" userLabel="First Responder" customClass="NSResponder" sceneMemberID="firstResponder"/>
        </objects></scene>
        <scene sceneID="s3"><objects>
            <viewController storyboardIdentifier="Detail" id="vc2" sceneMemberID="viewController">
                <view key="view" id="v2">
                    <rect key="frame" x="0.0" y="0.0" width="200" height="100"/>
                    <autoresizingMask key="autoresizingMask"/>
                </view>
            </viewController>
            <customObject id="fr3" userLabel="First Responder" customClass="NSResponder" sceneMemberID="firstResponder"/>
        </objects></scene>
    </scenes>
    </document>
    """
}

private var menuXIB: String {
    String(format: nibHeader, "XIB", "") + """
    <objects>
        <customObject id="-2" userLabel="File's Owner" customClass="NSApplication"/>
        <customObject id="-1" userLabel="First Responder" customClass="FirstResponder"/>
        <menu title="Main Menu" systemMenu="main" id="m1">
            <items>
                <menuItem title="App" id="i1">
                    <menu key="submenu" title="App" id="m2">
                        <items>
                            <menuItem title="Hide" tag="7" keyEquivalent="h" id="i2">
                                <modifierMask key="keyEquivalentModifierMask" option="YES" command="YES"/>
                                <connections><action selector="hide:" target="-1" id="a2"/></connections>
                            </menuItem>
                            <menuItem isSeparatorItem="YES" id="i3"/>
                            <menuItem title="Quit" keyEquivalent="q" id="i4">
                                <connections><action selector="terminate:" target="-1" id="a4"/></connections>
                            </menuItem>
                        </items>
                    </menu>
                </menuItem>
            </items>
        </menu>
    </objects>
    </document>
    """
}

/// Compiles the interface files into a bundle's resources; nil when ibtool cannot.
private func compiledNibBundle() -> Bundle? {
    let root = NSTemporaryDirectory() + "NibTests-\(getpid())"
    let resources = root + "/Contents/Resources"
    try? FileManager.default.createDirectory(atPath: resources, withIntermediateDirectories: true)
    for (name, text, compiled) in [("Simple.xib", simpleXIB, "Simple.nib"), ("Menu.xib", menuXIB, "Menu.nib"), ("Main.storyboard", mainStoryboard, "Main.storyboardc")] {
        let source = root + "/" + name
        guard (try? text.write(toFile: source, atomically: true, encoding: .utf8)) != nil else { return nil }
        let tool = Process()
        tool.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
        tool.arguments = ["ibtool", "--compile", resources + "/" + compiled, source, "--minimum-deployment-target", "15.0"]
        tool.standardOutput = FileHandle.nullDevice
        tool.standardError = FileHandle.nullDevice
        guard (try? tool.run()) != nil else { return nil }
        tool.waitUntilExit()
        guard tool.terminationStatus == 0, FileManager.default.fileExists(atPath: resources + "/" + compiled) else { return nil }
    }
    return Bundle(path: root)
}

func runNibTests() {
    _ = NSApplication.shared
    guard let bundle = compiledNibBundle() else {
        print("skip: nib tests need ibtool")
        return
    }

    // A nib
    check(NSNib(nibNamed: "Missing", bundle: bundle) == nil, "a missing nib is nil")
    guard let nib = NSNib(nibNamed: "Simple", bundle: bundle) else { return check(false, "the nib is found") }
    nibLog = []
    let owner = NibTestOwner()
    var top: NSArray?
    check(nib.instantiate(withOwner: owner, topLevelObjects: &top), "instantiate")
    // QUIRK: the application placeholder is among the top-level objects, after the window.
    let topNames = (top as? [AnyObject] ?? []).map { NSStringFromClass(type(of: $0)) }.sorted()
    check(topNames == ["NSApplication", "NSWindow"], "top-level objects \(topNames)")
    // QUIRK: File's Owner hears -awakeFromNib once, after its outlets are set.
    check(nibLog == ["owner awake window=true button=true"], "owner awakes once connected \(nibLog)")

    guard let window = owner.window, let content = window.contentView, let button = owner.button else { return check(false, "outlets") }
    check(window.title == "Test Window" && window.contentRect(forFrameRect: window.frame).size == NSSize(width: 480, height: 270), "window title and size")
    check(window.styleMask.rawValue == 15 && !window.isReleasedWhenClosed, "window style and release")
    check(content.autoresizingMask == [] && content.autoresizesSubviews, "content view flags")
    check(button.superview === content && button.frame == NSRect(x: 14, y: 13, width: 96, height: 32), "button frame")
    check(button.autoresizingMask == [.maxXMargin, .maxYMargin] && button.tag == 0 && button.isEnabled, "button mask, tag, enabled")
    check(button.title == "Press" && button.bezelStyle == .rounded && button.isBordered && button.alignment == .center, "button title, bezel, alignment")
    check(button.keyEquivalent == "" && button.cell?.type == .textCellType, "button key equivalent and cell type")
    check(button.cell?.controlView === button && button.cell?.tag == 0, "button cell")
    check(button.action == NSSelectorFromString("pressed:") && button.target === owner, "button action and target")
    button.performClick(nil)
    check(owner.pressed == 1, "the action reaches the owner")

    let fields = content.subviews.compactMap { $0 as? NSTextField }
    check(fields.count == 1, "one field")
    if let field = fields.first {
        check(field.stringValue == "Hello" && field.autoresizingMask == [.maxXMargin, .minYMargin] && field.tag == 0, "field string, mask, tag")
        check(!field.isEditable && !field.isSelectable && !field.isBezeled && !field.isBordered && !field.drawsBackground, "label flags")
        check(field.textColor == NSColor.labelColor && field.backgroundColor == NSColor.textBackgroundColor, "label colors")
        check(field.lineBreakMode == .byClipping && field.cell?.wraps == false && field.font?.pointSize == 13, "label wrapping and font")
    }

    let second = NibTestOwner()
    check(nib.instantiate(withOwner: second, topLevelObjects: nil) && second.window != nil && second.window !== window, "a second load makes new objects")
    var loaded: NSArray?
    check(bundle.loadNibNamed("Simple", owner: NibTestOwner(), topLevelObjects: &loaded) && loaded?.count == 2, "bundle loads a nib")
    check(!bundle.loadNibNamed("Missing", owner: nil, topLevelObjects: nil), "bundle without the nib")
    check(!NSNib(nibData: Data([1, 2, 3]), bundle: nil).instantiate(withOwner: nil, topLevelObjects: nil), "bad nib data")
    if let data = try? Data(contentsOf: URL(fileURLWithPath: bundle.resourcePath! + "/Simple.nib")) {
        let fromData = NibTestOwner()
        check(NSNib(nibData: data, bundle: bundle).instantiate(withOwner: fromData, topLevelObjects: nil) && fromData.button?.title == "Press", "a nib from its bytes")
    }

    // A main menu
    var menuObjects: NSArray?
    check(bundle.loadNibNamed("Menu", owner: NSApplication.shared, topLevelObjects: &menuObjects), "a menu nib loads")
    let mainMenu = NSApplication.shared.mainMenu
    check(mainMenu?.title == "Main Menu" && mainMenu?.items.map(\.title) == ["App"], "the main menu of the nib")
    let appMenu = mainMenu?.items.first?.submenu
    check(appMenu?.items.count == 3 && appMenu?.items[1].isSeparatorItem == true && appMenu?.supermenu === mainMenu, "a submenu and a separator")
    if let hide = appMenu?.items.first {
        check(hide.title == "Hide" && hide.tag == 7 && hide.keyEquivalent == "h" && hide.keyEquivalentModifierMask == [.option, .command], "an item's title, tag and key")
        check(hide.action == NSSelectorFromString("hide:") && hide.target == nil && hide.isEnabled, "an item sent to the first responder")
    }
    check(appMenu?.items.last?.keyEquivalentModifierMask == .command, "the command key by default")

    // A storyboard
    nibLog = []
    let storyboard = NSStoryboard.storyboard(name: "Main", bundle: bundle)
    guard let controller = storyboard.instantiateInitialController() as? NSWindowController else { return check(false, "initial window controller") }
    check(controller.isWindowLoaded && controller.window?.title == "Story Window" && controller.storyboard === storyboard, "window controller and window")
    guard let scene = controller.contentViewController as? NibTestViewController else { return check(false, "content controller") }
    check(controller.window?.contentViewController === scene && controller.window?.windowController === controller, "window links")
    check(controller.window?.delegate === controller, "window delegate")
    check(scene.isViewLoaded && scene.nibName == "vc1-view-v1" && scene.storyboard === storyboard && scene.title == nil, "scene controller")
    check(scene.view.frame == NSRect(x: 0, y: 0, width: 480, height: 270) && scene.view.subviews.count == 2, "scene view")
    check(scene.label?.stringValue == "Scene", "scene outlet")
    check(scene.view.window === controller.window, "scene view in window")
    check(scene.view.nextResponder === scene, "scene responder chain")
    // QUIRK: a scene's controller hears -awakeFromNib twice, as File's Owner
    // of its view's nib and then in its scene's nib, with -viewDidLoad between.
    check(nibLog == ["vc awake", "viewDidLoad Scene", "vc awake"], "awake order \(nibLog)")

    let detail = storyboard.instantiateController(withIdentifier: "Detail") as? NSViewController
    check(detail?.isViewLoaded == false, "a view loads when asked for")
    check(detail?.view.frame.size == NSSize(width: 200, height: 100), "detail view")
    let next = scene.view.subviews.compactMap { $0 as? NSButton }.first
    check(next?.action == NSSelectorFromString("perform:") && next?.target != nil, "a segue's trigger")
    nibLog = []
    next?.performClick(nil)
    check(nibLog == ["prepare ShowDetail true"], "the trigger prepares and performs the segue \(nibLog)")
    nibLog = []
    scene.performSegue(withIdentifier: "ShowDetail", sender: nil)
    check(nibLog == ["prepare ShowDetail true"], "a segue performed by identifier")
    var handled = false
    NSStoryboardSegue.segue(identifier: "Custom", source: scene, destination: scene) { handled = true }.perform()
    check(handled, "a segue's handler runs when it is performed")
    let again = storyboard.instantiateController(withIdentifier: "Content") as? NibTestViewController
    check(again != nil && again !== scene && again?.isViewLoaded == false, "a controller made again")
    var created = 0
    let made = storyboard.instantiateController(withIdentifier: "Detail") { coder in
        created += 1
        return NSViewController(coder: coder)
    }
    check(created == 1 && made is NSViewController, "a creator block makes the controller")
}

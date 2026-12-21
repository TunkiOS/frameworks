import AppKit
import Foundation

// The older nib loading messages and the nib connector classes. The small
// interface file below is compiled with the installed ibtool; the loading
// tests are skipped without it. Values were read back from the system's own
// AppKit on macOS 27.0.1 with the same calls. The older loading messages are
// not offered to Swift by the system's headers, so they are sent as messages.

@objc(NibAdditionOwner) final class NibAdditionOwner: NSObject {
    @objc var box: NSBox?
    @objc func act(_ sender: Any?) {}
}

private let olderXIB = """
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.Cocoa.XIB" version="3.0" toolsVersion="22505" targetRuntime="MacOSX.Cocoa" propertyAccessControl="none" useAutolayout="NO">
    <dependencies><plugIn identifier="com.apple.InterfaceBuilder.CocoaPlugin" version="22505"/></dependencies>
    <objects>
        <customObject id="-2" userLabel="File's Owner" customClass="NibAdditionOwner">
            <connections><outlet property="box" destination="x1" id="o1"/></connections>
        </customObject>
        <customObject id="-1" userLabel="First Responder" customClass="FirstResponder"/>
        <customObject id="-3" userLabel="Application" customClass="NSObject"/>
        <box fixedFrame="YES" title="Older" translatesAutoresizingMaskIntoConstraints="NO" id="x1">
            <rect key="frame" x="0.0" y="0.0" width="120" height="80"/>
            <autoresizingMask key="autoresizingMask" flexibleMaxX="YES" flexibleMinY="YES"/>
            <view key="contentView" id="xc1"><rect key="frame" x="4" y="5" width="112" height="60"/></view>
        </box>
    </objects>
</document>
"""

private func olderNibBundle() -> Bundle? {
    let root = NSTemporaryDirectory() + "NibAdditionTests-\(getpid())"
    let resources = root + "/Contents/Resources"
    try? FileManager.default.createDirectory(atPath: resources, withIntermediateDirectories: true)
    let source = root + "/Older.xib"
    guard (try? olderXIB.write(toFile: source, atomically: true, encoding: .utf8)) != nil else { return nil }
    let tool = Process()
    tool.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    tool.arguments = ["ibtool", "--compile", resources + "/Older.nib", source, "--minimum-deployment-target", "15.0"]
    tool.standardOutput = FileHandle.nullDevice
    tool.standardError = FileHandle.nullDevice
    guard (try? tool.run()) != nil else { return nil }
    tool.waitUntilExit()
    guard tool.terminationStatus == 0 else { return nil }
    return Bundle(path: root)
}

private typealias LoadNibFile = @convention(c) (AnyObject, Selector, NSString?, NSDictionary?, OpaquePointer?) -> Bool

private func sendLoadNibFile(_ receiver: AnyObject, _ path: String, _ table: NSDictionary?) -> Bool {
    let selector = NSSelectorFromString("loadNibFile:externalNameTable:withZone:")
    guard let method = (receiver as? NSObject)?.method(for: selector) ?? (receiver as? NSObject.Type)?.method(for: selector) else { return false }
    return unsafeBitCast(method, to: LoadNibFile.self)(receiver, selector, path as NSString, table, nil)
}

func runNibAdditionTests() {
    _ = NSApplication.shared

    // Connectors. The system's headers leave the connector classes out, so
    // they are found by name and driven by key-value coding and messages.
    func connector(_ name: String) -> NSObject? { (NSClassFromString(name) as? NSObject.Type)?.init() }
    let establish = NSSelectorFromString("establishConnection")
    guard let control = connector("NSNibControlConnector"), let outlet = connector("NSNibOutletConnector"),
          let plain = connector("NSNibConnector") else { return check(false, "the connector classes") }
    let source = NSButton(frame: .zero)
    let destination = NibAdditionOwner()
    check(control.value(forKey: "source") == nil && control.value(forKey: "destination") == nil, "a new connector has no objects")
    control.setValue(source, forKey: "source")
    control.setValue(destination, forKey: "destination")
    control.setValue("act:", forKey: "label")
    control.perform(establish)
    check(source.target === destination && source.action == NSSelectorFromString("act:"), "a control connector sets target and action: \(String(describing: source.action))")
    // QUIRK: an action the destination does not answer leaves the source's action as it was.
    control.setValue("act", forKey: "label")
    control.perform(establish)
    check(source.action == NSSelectorFromString("act:"), "an action the destination does not answer is not set")
    control.setValue(nil, forKey: "destination")
    control.setValue("other", forKey: "label")
    control.perform(establish)
    check(source.target == nil && source.action == NSSelectorFromString("other"), "with no destination the label is the action as it is")
    let owner = NibAdditionOwner()
    let box = NSBox(frame: .zero)
    outlet.setValue(owner, forKey: "source")
    outlet.setValue(box, forKey: "destination")
    outlet.setValue("box", forKey: "label")
    outlet.perform(establish)
    check(owner.box === box, "an outlet connector sets the outlet")
    let other = NSBox(frame: .zero)
    outlet.perform(NSSelectorFromString("replaceObject:withObject:"), with: box, with: other)
    check(outlet.value(forKey: "destination") as AnyObject? === other && outlet.value(forKey: "source") as AnyObject? === owner, "the destination is replaced")
    plain.setValue(owner, forKey: "source")
    plain.setValue("box", forKey: "label")
    plain.perform(establish)
    check(owner.box === box, "a plain connector connects nothing")
    let labelled = connector("NSNibOutletConnector")
    labelled?.setValue("kept", forKey: "label")
    let archived = labelled.flatMap { try? NSKeyedArchiver.archivedData(withRootObject: $0, requiringSecureCoding: false) }
    check(archived != nil, "a connector archives")
    if let archived {
        let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archived)
        unarchiver?.requiresSecureCoding = false
        let read = unarchiver?.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSObject
        check(read?.value(forKey: "label") as? String == "kept", "a connector reads back its label")
    }

    guard let bundle = olderNibBundle() else {
        print("skip: older nib tests need ibtool")
        return
    }

    // Older loading
    let fileOwner = NibAdditionOwner()
    let topLevel = NSMutableArray()
    let table: NSDictionary = ["NSOwner": fileOwner, "NSTopLevelObjects": topLevel]
    check(sendLoadNibFile(Bundle.self, bundle.resourcePath! + "/Older.nib", table), "a nib file loads by path")
    check(fileOwner.box != nil, "the table's owner is connected")
    check(topLevel.contains { $0 is NSBox }, "the top-level objects are added to the table's array: \(topLevel)")
    check(!sendLoadNibFile(Bundle.self, bundle.resourcePath! + "/Missing.nib", nil), "a missing nib file does not load")

    let bundleOwner = NibAdditionOwner()
    check(sendLoadNibFile(bundle, "Older", ["NSOwner": bundleOwner]), "a bundle's nib loads by name")
    check(bundleOwner.box != nil, "the bundle's nib owner is connected")

    guard let nib = NSNib(nibNamed: "Older", bundle: bundle) else { return check(false, "the nib") }
    var objects: NSArray?
    typealias Instantiate = @convention(c) (NSNib, Selector, AnyObject?, UnsafeMutablePointer<NSArray?>) -> Bool
    let instantiate = NSSelectorFromString("instantiateNibWithOwner:topLevelObjects:")
    let nibOwner = NibAdditionOwner()
    check(unsafeBitCast(nib.method(for: instantiate), to: Instantiate.self)(nib, instantiate, nibOwner, &objects), "the older instantiation")
    check(nibOwner.box != nil && objects?.contains { $0 is NSBox } == true, "the older instantiation connects and returns its objects")
}

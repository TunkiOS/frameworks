import Foundation
import UIKit

// Nibs, storyboards and segues. The interface files below are compiled with
// the installed ibtool when the tests run, into a bundle in a temporary
// directory; the tests are skipped when ibtool is not there. The expected
// orders and values were read from the system's Mac Catalyst UIKit
// (macOS 27.0) loading the same compiled files through its public API.

var nibTestLog: [String] = []

@objc(NibTestHelper) final class NibTestHelper: NSObject {
    @objc var name: String? { didSet { nibTestLog.append("setName \(name ?? "nil")") } }
    @objc var count = 0
    @objc var partner: AnyObject? { didSet { nibTestLog.append("\(name ?? "nil") setPartner \(partner.map { NSStringFromClass(type(of: $0)) } ?? "nil")") } }
    override init() {
        super.init()
        nibTestLog.append("helper init")
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        nibTestLog.append("awake \(name ?? "nil") partner=\(partner != nil)")
    }
}

@objc(NibTestOwner) final class NibTestOwner: NSObject {
    @objc var helper: NibTestHelper? { didSet { nibTestLog.append("owner setHelper \(helper?.name ?? "nil")") } }
    @objc var helpers: [NibTestHelper] = [] { didSet { nibTestLog.append("owner setHelpers \(helpers.count)") } }
    override func awakeFromNib() {
        super.awakeFromNib()
        nibTestLog.append("owner awake")
    }
}

@objc(NibTestController) final class NibTestController: UIViewController {
    @objc var tagName: String? { didSet { nibTestLog.append("setTagName \(tagName ?? "nil") storyboard=\(storyboard != nil)") } }
    @objc var helper: NibTestHelper? { didSet { nibTestLog.append("\(tagName ?? "nil") setHelper") } }
    var identifierFromArchive: String?

    @objc required init?(coder: NSCoder) {
        identifierFromArchive = coder.decodeObject(forKey: "UIStoryboardIdentifier") as? String
        super.init(nibName: nil, bundle: nil)
        nibTestLog.append("initWithCoder \(identifierFromArchive ?? "nil")")
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        nibTestLog.append("awake \(tagName ?? "nil") storyboard=\(storyboard != nil)")
    }

    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool {
        nibTestLog.append("should \(identifier)")
        return true
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        let source = (segue.source as? NibTestController)?.tagName ?? "nil"
        let destination = (segue.destination as? NibTestController)?.tagName ?? "nil"
        nibTestLog.append("prepare \(segue.identifier ?? "nil") \(NSStringFromClass(type(of: segue))) src=\(source) dst=\(destination) sender=\(sender ?? "nil")")
    }
}

private let header = """
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.%@" version="3.0" toolsVersion="23504" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" colorMatched="YES"%@>
    <dependencies>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="23506"/>
    </dependencies>
"""

private let objectsXIB = String(format: header, "XIB", "") + """
    <objects>
        <placeholder placeholderIdentifier="IBFilesOwner" id="-1" userLabel="File's Owner" customClass="NibTestOwner">
            <connections>
                <outlet property="helper" destination="h1" id="c1"/>
                <outletCollection property="helpers" destination="h1" id="c2"/>
                <outletCollection property="helpers" destination="h2" id="c3"/>
            </connections>
        </placeholder>
        <placeholder placeholderIdentifier="IBFirstResponder" id="-2" customClass="UIResponder"/>
        <placeholder placeholderIdentifier="Extra" id="x1" userLabel="Extra" customClass="NibTestHelper">
            <connections>
                <outlet property="partner" destination="h2" id="c4"/>
            </connections>
        </placeholder>
        <customObject id="h1" customClass="NibTestHelper">
            <userDefinedRuntimeAttributes>
                <userDefinedRuntimeAttribute type="string" keyPath="name" value="first"/>
                <userDefinedRuntimeAttribute type="number" keyPath="count">
                    <integer key="value" value="7"/>
                </userDefinedRuntimeAttribute>
            </userDefinedRuntimeAttributes>
            <connections>
                <outlet property="partner" destination="-1" id="c5"/>
            </connections>
        </customObject>
        <customObject id="h2" customClass="NibTestHelper">
            <userDefinedRuntimeAttributes>
                <userDefinedRuntimeAttribute type="string" keyPath="name" value="second"/>
            </userDefinedRuntimeAttributes>
        </customObject>
    </objects>
</document>
"""

private func scene(_ id: String, identifier: String, tag: String, extra: String) -> String {
    """
        <scene sceneID="s\(id)">
            <objects>
                <viewController storyboardIdentifier="\(identifier)" id="vc\(id)" customClass="NibTestController" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="v\(id)">
                        <rect key="frame" x="0.0" y="0.0" width="320" height="480"/>
                    </view>
                    <userDefinedRuntimeAttributes>
                        <userDefinedRuntimeAttribute type="string" keyPath="tagName" value="\(tag)"/>
                    </userDefinedRuntimeAttributes>
                    \(extra)
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fr\(id)" sceneMemberID="firstResponder"/>
                <customObject id="h\(id)" customClass="NibTestHelper"/>
            </objects>
        </scene>
    """
}

private let mainStoryboard = String(format: header, "Storyboard.XIB", " useTraitCollections=\"YES\" initialViewController=\"vc1\"") + """
    <scenes>
    \(scene("1", identifier: "first", tag: "one", extra: """
                    <connections>
                        <segue destination="vc2" kind="presentation" identifier="modal" id="sg1"/>
                        <outlet property="helper" destination="h1" id="o1"/>
                    </connections>
    """))
    \(scene("2", identifier: "second", tag: "two", extra: ""))
    </scenes>
</document>
"""

/// Runs a tool with its output discarded; whether it succeeded. Foundation's
/// Process is not in Mac Catalyst.
private func run(_ arguments: [String]) -> Bool {
    var actions: posix_spawn_file_actions_t?
    posix_spawn_file_actions_init(&actions)
    defer { posix_spawn_file_actions_destroy(&actions) }
    posix_spawn_file_actions_addopen(&actions, 1, "/dev/null", O_WRONLY, 0)
    posix_spawn_file_actions_addopen(&actions, 2, "/dev/null", O_WRONLY, 0)
    var argv = arguments.map { strdup($0) } + [nil]
    defer { argv.forEach { free($0) } }
    var pid: pid_t = 0
    guard posix_spawnp(&pid, arguments[0], &actions, nil, &argv, environ) == 0 else { return false }
    var status: Int32 = 0
    waitpid(pid, &status, 0)
    return status == 0
}

/// Compiles the interface files into a bundle in a temporary directory;
/// nil when ibtool cannot.
private func compiledNibBundle() -> Bundle? {
    let root = NSTemporaryDirectory() + "UIKitNibTests-\(getpid())"
    try? FileManager.default.createDirectory(atPath: root + "/sources", withIntermediateDirectories: true)
    for (name, text, compiled) in [("Objects.xib", objectsXIB, "Objects.nib"), ("Main.storyboard", mainStoryboard, "Main.storyboardc")] {
        let source = root + "/sources/" + name
        guard (try? text.write(toFile: source, atomically: true, encoding: .utf8)) != nil else { return nil }
        let arguments = ["xcrun", "ibtool", "--compile", root + "/" + compiled, source, "--target-device", "ipad",
                         "--minimum-deployment-target", "18.0"]
        guard run(arguments), FileManager.default.fileExists(atPath: root + "/" + compiled) else { return nil }
    }
    return Bundle(path: root)
}

func runNibTests() {
    runGeometryCodingTests()
    guard let bundle = compiledNibBundle() else {
        print("skip: nib tests need ibtool")
        return
    }
    runNibInstantiationTests(bundle)
    runStoryboardTests(bundle)
}

private func runNibInstantiationTests(_ bundle: Bundle) {
    let nib = UINib(nibName: "Objects", bundle: bundle)
    let owner = NibTestOwner()
    let extra = NibTestHelper()
    extra.name = "extra"
    nibTestLog = []
    let top = nib.instantiate(withOwner: owner, options: [.externalObjects: ["Extra": extra]])
    // Runtime attributes, then the connections in the nib's order, then
    // -awakeFromNib for the objects made; not for File's Owner or the
    // object passed in. A custom object is made with -init.
    check(nibTestLog == ["helper init", "helper init", "setName first", "setName second", "owner setHelpers 2", "owner setHelper first",
                         "extra setPartner NibTestHelper", "first setPartner NibTestOwner", "awake first partner=true", "awake second partner=false"],
          "a nib's objects are made, set, connected and woken in order \(nibTestLog)")
    check(top.count == 2 && top.allSatisfy { $0 is NibTestHelper }, "the top-level objects leave the placeholders out")
    check(owner.helpers.count == 2 && owner.helpers[0] === owner.helper && extra.partner === owner.helpers[1], "outlets and outlet collections are connected")
    check(owner.helper?.count == 7, "a number attribute is set")

    // Each instantiation makes new objects.
    let again = nib.instantiate(withOwner: NibTestOwner(), options: [.externalObjects: ["Extra": extra]])
    check(again.count == 2 && (again[0] as AnyObject) !== (top[0] as AnyObject), "instantiating again makes new objects")

    // The same through NSBundle, and from the nib's bytes.
    let loaded = bundle.loadNibNamed("Objects", owner: NibTestOwner(), options: [.externalObjects: ["Extra": NibTestHelper()]])
    check(loaded?.count == 2, "NSBundle loads a nib")
    if let data = FileManager.default.contents(atPath: bundle.bundlePath + "/Objects.nib") {
        let fromData = UINib(data: data, bundle: bundle).instantiate(withOwner: NibTestOwner(), options: [.externalObjects: ["Extra": NibTestHelper()]])
        check(fromData.count == 2, "a nib made from bytes loads")
    } else {
        check(false, "the compiled nib is a file")
    }
    // QUIRK: a nib that is not there is still made; it raises when instantiated.
    _ = UINib(nibName: "Missing", bundle: bundle)
    _ = UINib(data: Data("junk".utf8), bundle: nil)

    let object = NSObject()
    object.awakeFromNib()
    object.prepareForInterfaceBuilder()
}

private func runStoryboardTests(_ bundle: Bundle) {
    let storyboard = UIStoryboard(name: "Main", bundle: bundle)
    nibTestLog = []
    guard let first = storyboard.instantiateInitialViewController() as? NibTestController else {
        return check(false, "the initial controller is made")
    }
    // The runtime attributes are set before the controller's storyboard is
    // connected; it has it by -awakeFromNib.
    check(nibTestLog == ["helper init", "initWithCoder first", "setTagName one storyboard=false", "one setHelper",
                         "awake nil partner=false", "awake one storyboard=true"],
          "a scene is made, set, connected and woken in order \(nibTestLog)")
    check(first.storyboard === storyboard && first.helper != nil && !first.isViewLoaded, "the controller has its storyboard and outlets")

    let again = storyboard.instantiateViewController(withIdentifier: "first")
    check(again !== first && (again as? NibTestController)?.tagName == "one", "each instantiation makes a new controller")

    var calls = 0
    let made = storyboard.instantiateViewController(withIdentifier: "second") { coder in
        calls += 1
        return NibTestController(coder: coder)
    }
    check(calls == 1 && (made as? NibTestController)?.tagName == "two", "a creator block makes the controller")
    let fallback = storyboard.instantiateViewController(withIdentifier: "second") { _ in nil }
    check((fallback as? NibTestController)?.tagName == "two", "a creator that returns nil leaves it to the storyboard")

    // A segue: the destination is made, the source prepares, then it is
    // performed; -shouldPerformSegueWithIdentifier:sender: is not asked.
    let stage = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    stage.rootViewController = first
    stage.makeKeyAndVisible()
    finishChanges()
    defer { stage.isHidden = true }
    nibTestLog = []
    first.performSegue(withIdentifier: "modal", sender: "me")
    check(nibTestLog == ["helper init", "initWithCoder second", "setTagName two storyboard=false", "awake nil partner=false", "awake two storyboard=true",
                         "prepare modal UIStoryboardSegue src=one dst=two sender=me"], "a segue is prepared for \(nibTestLog)")
    check((first.presentedViewController as? NibTestController)?.tagName == "two", "a presentation segue presents the destination")

    var ran = 0
    let segue = UIStoryboardSegue(identifier: nil, source: first, destination: again) { ran += 1 }
    segue.perform()
    check(ran == 1 && segue.identifier == nil && segue.source === first && segue.destination === again, "a segue runs its handler")
}

private func runGeometryCodingTests() {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    // Foundation's own point and rectangle messages share these Swift
    // names, so UIKit's are sent by selector.
    typealias EncodePoint = @convention(c) (NSCoder, Selector, CGPoint, NSString) -> Void
    typealias EncodeRect = @convention(c) (NSCoder, Selector, CGRect, NSString) -> Void
    let pointMessage = NSSelectorFromString("encodeCGPoint:forKey:"), rectMessage = NSSelectorFromString("encodeCGRect:forKey:")
    unsafeBitCast(archiver.method(for: pointMessage), to: EncodePoint.self)(archiver, pointMessage, CGPoint(x: 1.5, y: 2), "p")
    unsafeBitCast(archiver.method(for: rectMessage), to: EncodeRect.self)(archiver, rectMessage, CGRect(x: 1, y: 2, width: 3, height: 4), "r")
    archiver.encode(CGAffineTransform(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6), forKey: "t")
    archiver.encode(UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4), forKey: "e")
    archiver.encode(3, forKey: "n")
    archiver.finishEncoding()
    guard let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { return check(false, "the archive reads") }
    unarchiver.requiresSecureCoding = false
    // Geometry is archived as its string form.
    check(unarchiver.decodeObject(forKey: "p") as? String == "{1.5, 2}", "a point is archived as a string")
    check(unarchiver.decodeObject(forKey: "t") as? String == "[1, 2, 3, 4, 5, 6]", "a transform is archived as a list")
    check(unarchiver.decodeCGRect(forKey: "r") == CGRect(x: 1, y: 2, width: 3, height: 4), "a rectangle reads back")
    let insets = unarchiver.decodeUIEdgeInsets(forKey: "e")
    check(insets.top == 1 && insets.left == 2 && insets.bottom == 3 && insets.right == 4, "insets read back")
    check(unarchiver.decodeCGPoint(forKey: "missing") == .zero, "a missing point is zero")
    check(unarchiver.decodeCGAffineTransform(forKey: "missing") == .identity, "a missing transform is the identity")
    check(unarchiver.decodeCGPoint(forKey: "n") == .zero, "a number is no point")
}

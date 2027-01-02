import Foundation
import UIKit

// A small program made of a storyboard: a stack, a pushed page with another one embedded in it, a page over all, and
// segues that unwind from both. Its steps are compared like those of the other programs.

/// A page of the storyboard, which tells of its segues.
@objc(StoryPage) final class StoryPage: HeardPage {
    override func shouldPerformSegue(withIdentifier identifier: String, sender: Any?) -> Bool { hear("\(name).may(\(identifier))"); return true }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        hear("\(name).segue(\(segue.identifier ?? "-"),\(named(segue.source))>\(named(segue.destination)))")
    }
    @objc(backToList:) func backToList(_ segue: UIStoryboardSegue) { hear("\(name).back(\(segue.identifier ?? "-"),\(named(segue.source)))") }
    override func canPerformUnwindSegueAction(_ action: Selector, from: UIViewController, sender: Any?) -> Bool {
        let can = name == "List" && super.canPerformUnwindSegueAction(action, from: from, sender: sender)
        hear("\(name).can\(can ? 1 : 0)")
        return can
    }
}

private func scene(_ id: String, _ title: String, subviews: String = "", connections: String = "", exit: Bool = false) -> String {
    """
        <scene sceneID="s\(id)">
            <objects>
                <viewController storyboardIdentifier="\(title)" title="\(title)" id="\(id)" customClass="StoryPage" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="v\(id)">
                        <rect key="frame" x="0.0" y="0.0" width="390" height="800"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        \(subviews)
                    </view>
                    <navigationItem key="navigationItem" title="\(title)" id="n\(id)"/>
                    <connections>\(connections)</connections>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="f\(id)" sceneMemberID="firstResponder"/>
                \(exit ? "<exit id=\"x\(id)\" userLabel=\"Exit\" sceneMemberID=\"exit\"/>" : "")
            </objects>
        </scene>

    """
}

private let document = """
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="23000" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="NO" useTraitCollections="YES" initialViewController="nav">
    <dependencies><deployment identifier="iOS"/></dependencies>
    <scenes>
        <scene sceneID="snav">
            <objects>
                <navigationController title="Nav" id="nav" sceneMemberID="viewController">
                    <navigationBar key="navigationBar" contentMode="scaleToFill" id="bar"/>
                    <connections><segue destination="list" kind="relationship" relationship="rootViewController" id="g0"/></connections>
                </navigationController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fnav" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
\(scene("list", "List", connections: """
<segue destination="detail" kind="show" identifier="detail" id="g1"/>
<segue destination="edit" kind="presentation" identifier="edit" modalPresentationStyle="fullScreen" id="g2"/>
"""))
\(scene("detail", "Detail", subviews: """
<subviews><containerView opaque="NO" contentMode="scaleToFill" id="box">
    <rect key="frame" x="0.0" y="100" width="390" height="200"/>
    <connections><segue destination="part" kind="embed" identifier="part" id="g3"/></connections>
</containerView></subviews>
""", connections: """
<segue destination="xdetail" kind="unwind" identifier="home" unwindAction="backToList:" id="g4"/>
<segue destination="edit" kind="presentation" identifier="edit" modalPresentationStyle="fullScreen" id="g6"/>
""", exit: true))
\(scene("part", "Part"))
\(scene("edit", "Edit", connections: """
<segue destination="xedit" kind="unwind" identifier="done" unwindAction="backToList:" id="g5"/>
""", exit: true))
    </scenes>
</document>
"""

/// Where the storyboard and its bundle are while the test runs.
private let root = NSTemporaryDirectory() + "UIKitStoryboardProgram-\(getpid())"

/// The storyboard, compiled into a bundle of its own; nil without the tool for it.
private func storyboard() -> UIStoryboard? {
    let source = root + "/Program.storyboard", compiled = root + "/out/Program.storyboardc"
    try? FileManager.default.createDirectory(atPath: root + "/out", withIntermediateDirectories: true)
    guard (try? document.write(toFile: source, atomically: true, encoding: .utf8)) != nil else { return nil }
    var argv = ["xcrun", "ibtool", "--compile", compiled, source, "--target-device", "ipad", "--minimum-deployment-target", "18.0"].map { strdup($0) } + [nil]
    defer { argv.forEach { free($0) } }
    var pid: pid_t = 0, status: Int32 = 0
    guard posix_spawnp(&pid, "xcrun", nil, nil, &argv, environ) == 0 else { return nil }
    waitpid(pid, &status, 0)
    guard status == 0, let bundle = Bundle(path: root + "/out") else { return nil }
    return UIStoryboard(name: "Program", bundle: bundle)
}

@MainActor func storyboardProgram() {
    defer { try? FileManager.default.removeItem(atPath: root) }
    guard let storyboard = storyboard() else { return print("skip: the storyboard program needs ibtool") }
    let window = heardWindow(HeardPage("Start"))
    defer { window.isHidden = true; _ = heardCalls() }
    guard let nav = storyboard.instantiateInitialViewController() as? UINavigationController else { return check(false, "the storyboard has a stack") }
    func state() -> String {
        "\(titles(nav.viewControllers)) \(named(nav.visibleViewController)) \(named(nav.presentedViewController)) \(titles(nav.topViewController?.children)) \(nav.navigationBar.items?.count ?? 0)"
    }
    var top: UIViewController { nav.topViewController! }
    step("the storyboard", "Start.wD0 / List.load List.wA0 List.iA0 Start.dD0 List.dA0 List.dM+", "List List -  1", state) { window.rootViewController = nav }
    step("a push", "List.segue(detail,List>Detail) Detail.wM+ / Detail.load Detail.may(part) Detail.segue(part,Detail>Part) Part.load Part.wM+ Part.dM+ List.wD1 Detail.wA1M Part.wA1 Detail.iA1M Part.iA0 List.dD1 Detail.dA1M Part.dA1 Detail.dM+", "List,Detail Detail - Part 2", wait: 0.7, state) { top.performSegue(withIdentifier: "detail", sender: nil) }
    step("an unwinding pop", "List.can1 Detail.segue(home,Detail>List) List.back(home,Detail) Detail.wM- / Detail.wD1M Part.wD1 List.wA1 List.iA1 Detail.dD1M Part.dD1 Detail.dM- List.dA1", "List List -  1", wait: 0.7, state) { top.performSegue(withIdentifier: "home", sender: nil) }
    step("a page over all", "List.segue(edit,List>Edit) Edit.load / List.wD1 Edit.wA1P Edit.iA1P Edit.dA1P List.dD1", "List Edit Edit  1", wait: 0.7, state) { top.performSegue(withIdentifier: "edit", sender: nil) }
    step("its unwinding", "List.can1 Edit.segue(done,Edit>List) List.back(done,Edit) / Edit.wD1P List.wA1 List.iA0 List.dA1 Edit.dD1P", "List List -  1", wait: 0.7, state) { nav.presentedViewController?.performSegue(withIdentifier: "done", sender: nil) }
    step("both", "List.segue(detail,List>Detail) Detail.wM+ Detail.load Detail.may(part) Detail.segue(part,Detail>Part) Part.load Part.wM+ Part.dM+ List.wD1 Detail.wA1M Part.wA1 Detail.iA1M Part.iA0 List.dD1 Detail.dA1M Part.dA1 Detail.dM+ Detail.segue(edit,Detail>Edit) Edit.load / Detail.wD1 Part.wD1 Edit.wA1P Edit.iA1P Edit.dA1P Detail.dD1 Part.dD1", "List,Detail Edit Edit Part 2", wait: 1.2, state) {
        top.performSegue(withIdentifier: "detail", sender: nil)
        finishChanges(0.7)
        top.performSegue(withIdentifier: "edit", sender: nil)
    }
    step("the way back from both", "Part.can0 Detail.can0 Edit.can0 List.can1 Edit.segue(done,Edit>List) List.back(done,Edit) / Edit.wD1P Detail.wA1 Part.wA1 Part.iA0 Detail.iA0 Detail.dA1 Part.dA1 Edit.dD1P Detail.wM- Detail.wD1M Part.wD1 List.wA1 List.iA1 Detail.dD1M Part.dD1 Detail.dM- List.dA1", "List List -  1", wait: 1.2, state) { nav.presentedViewController?.performSegue(withIdentifier: "done", sender: nil) }
}

import UIKit

// What the groups of bar items and the system's tab items say of themselves and keep in an archive, and the bars whose standard
// appearance was read. Every value was read on Mac Catalyst 27.0.
@MainActor func runGroupCustomizationTests() {
    func expect(_ name: String, _ got: String, _ expected: String) { check(got == expected, "QUIRK: \(name) is\n\(got)\nand not\n\(expected)") }
    func line(_ object: NSObject) -> String {
        object.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression).replacingOccurrences(of: "\n", with: "/")
    }
    func items() -> [UIBarButtonItem] { [UIBarButtonItem(title: "t", style: .plain, target: nil, action: nil)] }
    func archive(_ object: NSObject) -> String {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
              let reader = try? NSKeyedUnarchiver(forReadingFrom: data), let all = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let values = (all["$objects"] as? [Any])?[1] as? [String: Any] else { return "nothing" }
        reader.requiresSecureCoding = false
        let back = (reader.decodeObject(forKey: "root") as? NSObject).map(line) ?? "nil"
        return values.filter { $0.value is NSNumber }.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: " ") + " | " + back
    }
    let optional = UIBarButtonItemGroup.optionalGroup(customizationIdentifier: "o", isInDefaultCustomization: false, representativeItem: nil, items: items())
    let shown = UIBarButtonItemGroup.optionalGroup(customizationIdentifier: "d", isInDefaultCustomization: true, representativeItem: nil, items: items())
    let full = UIBarButtonItemGroup.movableGroup(customizationIdentifier: "m", representativeItem: items()[0], items: items())
    expect("a fixed group", line(UIBarButtonItemGroup.fixedGroup(representativeItem: nil, items: items())), "<UIBarButtonItemGroup: P> barButtonItems={/\t<UIBarButtonItem: P> title='t'/}")
    expect("an optional one", line(optional), "<UIBarButtonItemGroup: P> customizationIdentifier='o' optional barButtonItems={/\t<UIBarButtonItem: P> title='t'/}")
    expect("one there at first", line(shown), "<UIBarButtonItemGroup: P> customizationIdentifier='d' optional default barButtonItems={/\t<UIBarButtonItem: P> title='t'/}")
    (full.isHidden, full.alwaysAvailable) = (true, true)
    expect("a movable one", line(full), "<UIBarButtonItemGroup: P> hidden customizationIdentifier='m' movable alwaysAvailable representativeItem=<UIBarButtonItem: P> title='t' barButtonItems={/\t<UIBarButtonItem: P> title='t'/}")
    expect("its archive", archive(full), "UICustomizationDisposition=1 UIGroupHidden=1 UIShowInOverflow=1 | <UIBarButtonItemGroup: P> hidden customizationIdentifier='m' movable alwaysAvailable representativeItem=<UIBarButtonItem: P> title='t' barButtonItems={/\t<UIBarButtonItem: P> title='t'/}")
    expect("the archive of an optional one", archive(optional), "UICustomizationDisposition=3 | <UIBarButtonItemGroup: P> customizationIdentifier='o' optional barButtonItems={/\t<UIBarButtonItem: P> title='t'/}")
    expect("of one there at first", archive(shown), "UICustomizationDisposition=2 | <UIBarButtonItemGroup: P> customizationIdentifier='d' optional default barButtonItems={/\t<UIBarButtonItem: P> title='t'/}")

    let tab = UITabBarItem(tabBarSystemItem: .topRated, tag: 3)
    expect("a system tab item", line(tab), "<UITabBarItem: P> systemItem=TopRated")
    expect("its archive", archive(tab), "UIEnabled=1 UISystemItem=3 UITag=3 | <UITabBarItem: P> systemItem=TopRated")
    (tab.title, tab.isEnabled) = ("x", false)
    expect("one with another title", line(tab), "<UITabBarItem: P> systemItem=TopRated disabled")
    expect("one of a program's own", line(UITabBarItem(title: "a", image: nil, tag: 1)), "<UITabBarItem: P> title='a'")

    let frame = CGRect(x: 0, y: 0, width: 300, height: 44)
    let (bar, tabs) = (UINavigationBar(frame: frame), UITabBar(frame: frame))
    bar.layoutIfNeeded()
    tabs.layoutIfNeeded()
    expect("bars", [bar, tabs].map { line($0).components(separatedBy: ">>").last ?? "" }.joined(separator: " |"), " no-scroll-edge-support |")
    _ = (bar.standardAppearance, tabs.standardAppearance, bar.compactAppearance, tabs.scrollEdgeAppearance)
    expect("bars asked for their appearances", [bar, tabs].map { line($0).components(separatedBy: ">>").last ?? "" }.joined(separator: " |"), " standardAppearance=P no-scroll-edge-support | standardAppearance=P")
}

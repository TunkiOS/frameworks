import Foundation
import UIKit

// Traits the program defines: watched by trait change registrations, and
// kept by an archived trait collection. What the system does was recorded on
// Mac Catalyst 27.0 with the same traits: the archive keeps each under
// `UITrait-` and its identifier, and a registration for one is called when it
// changes and not when another trait does.

private struct LevelTrait: UITraitDefinition {
    static let defaultValue = 0
    static let identifier = "org.example.archive.level"
}

private struct TagTrait: UITraitDefinition {
    static let defaultValue = "none"
    static let identifier = "org.example.archive.tag"
}

@MainActor
func runProgramTraitTests() {
    let view = UIView()
    var calls: [String] = []
    view.registerForTraitChanges([LevelTrait.self]) { (changed: UIView, previous: UITraitCollection) in
        calls.append("\(changed.traitCollection[LevelTrait.self]) was \(previous[LevelTrait.self])")
    }
    view.traitOverrides[LevelTrait.self] = 3
    view.updateTraitsIfNeeded()
    check(calls == ["3 was 0"], "a registration for a program's trait is called when it changes: \(calls)")
    view.traitOverrides[TagTrait.self] = "y"
    view.updateTraitsIfNeeded()
    check(calls.count == 1, "and not when another trait changes")

    // Overrides of a program's trait reach the environment and what it contains.
    let parent = UIView(), child = UIView()
    parent.addSubview(child)
    var changes: [String] = []
    child.registerForTraitChanges([LevelTrait.self]) { (changed: UIView, previous: UITraitCollection) in
        changes.append("\(changed.traitCollection[LevelTrait.self]) was \(previous[LevelTrait.self])")
    }
    parent.traitOverrides[LevelTrait.self] = 3
    parent.updateTraitsIfNeeded()
    check(parent.traitCollection[LevelTrait.self] == 3 && child.traitCollection[LevelTrait.self] == 3 && changes == ["3 was 0"],
          "a view's override of a program's trait reaches its subview: \(changes)")
    check("\(child.traitCollection)".contains("LevelTrait"), "whose collection lists it")
    // QUIRK (SwiftTraits.swift): an override with the default hides the container's value, and is not listed.
    child.traitOverrides[LevelTrait.self] = 0
    parent.updateTraitsIfNeeded()
    check(child.traitCollection[LevelTrait.self] == 0 && changes.last == "0 was 3" && child.traitOverrides.contains(LevelTrait.self)
          && !"\(child.traitCollection)".contains("LevelTrait"), "an override with the default hides the container's value")
    child.traitOverrides.remove(LevelTrait.self)
    parent.updateTraitsIfNeeded()
    check(child.traitCollection[LevelTrait.self] == 3 && changes.count == 3 && !child.traitOverrides.contains(LevelTrait.self),
          "and removing it shows the container's value again")
    let controller = UIViewController()
    controller.traitOverrides[LevelTrait.self] = 4
    controller.updateTraitsIfNeeded()
    check(controller.traitCollection[LevelTrait.self] == 4 && controller.view.traitCollection[LevelTrait.self] == 4,
          "a controller's override reaches its view")

    let traits = UITraitCollection { traits in
        traits[LevelTrait.self] = 7
        traits[TagTrait.self] = "x"
        traits.userInterfaceStyle = .dark
    }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: traits, requiringSecureCoding: true) else {
        return check(false, "a collection with a program's traits is archived")
    }
    let recorder = ArchiveRecorder()
    traits.encode(with: recorder)
    check((recorder.values["UITrait-org.example.archive.level"] as? NSNumber)?.intValue == 7
          && recorder.values["UITrait-org.example.archive.tag"] as? String == "x",
          "a program's traits are written under their identifiers: \(recorder.values.keys.sorted())")
    check(Set(recorder.values["UITraitEncodedKeys"] as? [String] ?? []) == ["UITrait-org.example.archive.level", "UITrait-org.example.archive.tag"],
          "and listed")
    if let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UITraitCollection.self, from: data) {
        check(back[LevelTrait.self] == 7 && back[TagTrait.self] == "x" && back.userInterfaceStyle == .dark,
              "a program's traits come back from an archive")
    } else { check(false, "a collection with a program's traits is read back") }
}

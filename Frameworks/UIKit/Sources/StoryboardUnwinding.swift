import Foundation

// Unwind segues: how one finds the controller it goes back to, and goes there.
//
// QUIRK: the order controllers are asked and told in was observed on Mac Catalyst 27.0 with the public methods overridden,
// pinned by runContainerProgramTests.
extension StoryboardSegueTemplate {
    /// Goes back from a controller to the one that can perform the segue's action; does nothing when none can.
    func unwind(from source: UIViewController, sender: Any?) {
        MainActor.assumeIsolated { goBack(from: source, sender: sender) }
    }

    @MainActor private func goBack(from source: UIViewController, sender: Any?) {
        guard let actionName else { return }
        let action = NSSelectorFromString(actionName), origin = (UIStoryboardUnwindSegueSource.self as NSObject.Type).init() as! UIStoryboardUnwindSegueSource
        (origin.record.source, origin.record.action, origin.record.sender) = (source, action, sender)
        guard let goal = StoryboardUnwinding(origin: origin, action: action).goal() else { return }
        let segue = made(from: source, to: goal) { [weak source, weak goal] segue in
            guard let source, let goal else { return }
            StoryboardUnwinding.go(from: source, to: goal, segue)
        }
        source.prepare(for: segue, sender: sender)
        ObjCMessage.send(goal, action, segue, nil)
        segue.perform()
    }
}

/// The search for the end of an unwind segue.
@MainActor
struct StoryboardUnwinding {
    let origin: UIStoryboardUnwindSegueSource
    let action: Selector

    /// The first controller that can perform the action: near the start of the segue first, and under each container the
    /// children before the container itself. A controller that was presented is asked as well, after the one that
    /// presented it from a container, if that is another one than the container.
    func goal() -> UIViewController? {
        var current = origin.sourceViewController, searched: UIViewController?
        while true {
            if let parent = current.parent {
                if let found = search(parent) { return found }
                current = parent
                continue
            }
            guard let presenter = current.state.presenting else { return nil }
            if let asker = current.state.presentedFrom, asker !== presenter {
                searched = asker
                if let found = search(asker) { return found }
            }
            if current === origin.sourceViewController, let found = search(current) { return found }
            if let found = search(presenter, without: searched) { return found }
            current = presenter
        }
    }

    private func search(_ controller: UIViewController, without searched: UIViewController? = nil) -> UIViewController? {
        for child in controller.allowedChildrenForUnwinding(from: origin) where child !== searched {
            if let found = search(child) { return found }
        }
        return controller.canPerformUnwindSegueAction(action, from: origin.sourceViewController, sender: origin.sender) ? controller : nil
    }

    /// Shows the goal: what covers it is dismissed, and once it is gone each container from the start to the goal, or from the one
    /// that presented, is told to show the next one.
    static func go(from source: UIViewController, to goal: UIViewController, _ segue: UIStoryboardSegue) {
        var goalPath = [goal]
        while let parent = goalPath.last?.parent { goalPath.append(parent) }
        var steps: [(UIViewController, UIViewController)] = [], current = source, covered: UIViewController?
        while !goalPath.contains(where: { $0 === current }) {
            if let parent = current.parent {
                steps.append((current, parent))
                current = parent
            } else if let presenter = current.state.presenting {
                steps = []
                (covered, current) = (presenter, presenter)
            } else {
                return
            }
        }
        if let index = goalPath.firstIndex(where: { $0 === current }) {
            for next in goalPath[..<index].reversed() {
                steps.append((current, next))
                current = next
            }
        }
        let arrive = { for (container, next) in steps { container.unwind(for: segue, towards: next) } }
        if let covered { covered.dismiss(animated: true, completion: arrive) } else { arrive() }
    }
}

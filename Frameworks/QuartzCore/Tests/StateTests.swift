import Foundation
import QuartzCore

private final class StateDelegate: NSObject, CAStateControllerDelegate {
    var names: [String] = []
    func stateController(_ controller: CAStateController, didSetStateOf layer: CALayer) {
        names.append("\(layer.name ?? "") \(controller.state(of: layer)?.name ?? "none")")
    }
}

private func setting(_ target: CALayer, _ keyPath: String, _ value: Any) -> CAStateSetValue {
    let element = CAStateSetValue()
    element.target = target
    element.keyPath = keyPath
    element.value = value
    return element
}

private func state(_ name: String, basedOn: String? = nil, _ elements: CAStateElement...) -> CAState {
    let state = CAState()
    state.name = name
    state.basedOn = basedOn
    for element in elements { state.addElement(element) }
    return state
}

/// States of layers. The expected values were read off the system's classes on macOS 27.0, which no public header declares.
func runStateTests() {
    let plain = CAState()
    check(plain.name == nil && plain.elements == nil && plain.isEnabled && !plain.isInitial && !plain.isLocked, "a state's defaults")
    check(plain.nextDelay == .infinity && plain.previousDelay == .infinity, "no delays")

    let root = CALayer(), child = CALayer()
    root.name = "root"
    child.name = "child"
    root.addSublayer(child)
    check(root.states == nil && root.state(withName: "a") == nil, "a layer has no states")
    let a = state("a", setting(child, "opacity", 0.5), setting(child, "zPosition", 3))
    let b = state("b", basedOn: "a", setting(child, "opacity", 0.25)), off = state("off", setting(child, "opacity", 0.125))
    off.isEnabled = false
    root.states = [a, b]
    root.addState(off)
    check(root.states?.count == 3 && root.state(withName: "b") === b, "a layer's states")
    let dependent = root.perform(NSSelectorFromString("dependentStatesOfState:"), with: a).takeUnretainedValue() as? NSSet
    check(dependent == NSSet(array: [a, b]), "a state and the one based on it")

    let element = a.elements![0], undo = CAState()
    check(element.targetName == "child" && element.matches(element.copy() as! CAStateElement) && !element.matches(a.elements![1]), "an element")
    element.apply(undo)
    check(child.opacity == 0.5 && undo.elements?.count == 1 && undo.elements?.first?.source === element, "an applied element")
    undo.elements?.first?.apply(nil)
    check(child.opacity == 1, "and undone")

    let controller = CAStateController(layer: root), delegate = StateDelegate()
    controller.delegate = delegate
    func expect(_ name: String?, _ opacity: Float, _ z: CGFloat, _ what: String) {
        check(controller.state(of: root)?.name == name && child.opacity == opacity && child.zPosition == z, what)
    }
    controller.setState(a, of: root)
    expect("a", 0.5, 3, "a state")
    controller.setState(b, of: root)
    expect("b", 0.25, 3, "a state based on another")
    controller.setState(b, of: root)
    controller.setState(off, of: root)
    expect("off", 0.125, 0, "a state that isn't enabled")
    child.opacity = 0.75
    controller.setState(state("other", setting(child, "opacity", 0)), of: root)
    expect(nil, 1, 0, "a state of no layer is none, and takes back what was set since")
    check(delegate.names == ["root a", "root b", "root off", "root none"], "what the delegate hears")

    let first = state("first", setting(child, "zPosition", 7))
    first.isInitial = true
    child.states = [first]
    controller.setState(a, of: root)
    controller.setInitialStatesOf(root)
    check(controller.state(of: root) == nil && controller.state(of: child) === first && child.zPosition == 7, "initial states")
    let changes = controller.removeAllStateChanges()
    check(controller.state(of: child) == nil && child.zPosition == 0, "no states")
    controller.restoreStateChanges(changes)
    check(controller.state(of: child) === first && child.zPosition == 7, "restored states")

    let added = CALayer(), add = CAStateAddElement(), remove = CAStateRemoveElement(), undoAdd = CAState(), undoRemove = CAState()
    add.target = root
    add.keyPath = "sublayers"
    add.object = added
    add.beforeObject = child
    add.apply(undoAdd)
    check(root.sublayers == [added, child] && undoAdd.elements?.first is CAStateRemoveElement, "an added layer")
    remove.target = root
    remove.keyPath = "sublayers"
    remove.object = added
    remove.apply(undoRemove)
    check(root.sublayers == [child], "a removed layer")
    undoRemove.elements?.first?.apply(nil)
    check(root.sublayers == [added, child], "is put back in its place")
    remove.object = CALayer()
    let nothing = CAState()
    remove.apply(nothing)
    check(nothing.elements == nil && root.sublayers?.count == 2, "nothing to remove")

    let copy = a.copy() as! CAState
    check(copy.name == "a" && copy.elements?.count == 2 && copy.elements?[0] !== element && copy.elements?[0].target === child, "a copied state")
}

import Foundation

@objc @implementation
extension CAStateController {
    /// A layer that is in a state, and what takes its changes back.
    fileprivate final class Change {
        let layer: CALayer, state: CAState, undo: CAState
        init(layer: CALayer, state: CAState, undo: CAState) {
            self.layer = layer
            self.state = state
            self.undo = undo
        }
    }

    /// What the controller keeps, in one object, so that the class's layout is plain.
    fileprivate final class Changes {
        var all: [Change] = []
    }

    let layer: CALayer?
    weak var delegate: CAStateControllerDelegate?
    @nonobjc private final let changes = Changes()

    @objc(initWithLayer:) init(layer: CALayer?) {
        self.layer = layer
        super.init()
    }

    @objc(stateOfLayer:) func state(of layer: CALayer) -> CAState? { changes.all.first { $0.layer === layer }?.state }

    // QUIRK: a state that isn't one of the layer's counts as none, and one that isn't enabled is set. Undoing puts back the values there
    // were before the state, whatever was set since. The delegate is told only when the state is another. Seen on macOS 27.0 by setting
    // states of layers; runStateTests pins it.
    @objc(setState:ofLayer:) func setState(_ state: CAState?, of layer: CALayer) {
        let states = layer.states ?? []
        let state = state.flatMap { state in states.contains { $0 === state } ? state : nil }
        guard state !== self.state(of: layer) else { return }
        if let index = changes.all.firstIndex(where: { $0.layer === layer }) {
            let change = changes.all.remove(at: index)
            for element in (change.undo.elements ?? []).reversed() { element.apply(nil) }
        }
        if let state {
            var chain: [CAState] = [], next: CAState? = state
            while let current = next, !chain.contains(where: { $0 === current }) {
                chain.append(current)
                next = current.basedOn.flatMap { layer.state(withName: $0) }
            }
            let undo = CAState()
            for element in chain.reversed().flatMap({ $0.elements ?? [] }) { element.apply(undo) }
            changes.all.append(Change(layer: layer, state: state, undo: undo))
        }
        delegate?.stateController?(self, didSetStateOf: layer)
    }

    @objc(setState:ofLayer:transitionSpeed:) func setState(_ state: CAState?, of layer: CALayer, transitionSpeed speed: Float) {
        setState(state, of: layer)
    }

    @objc(setInitialStatesOfLayer:) func setInitialStatesOf(_ layer: CALayer) {
        setState(layer.states?.first { $0.isInitial }, of: layer)
        for sublayer in layer.sublayers ?? [] { setInitialStatesOf(sublayer) }
    }

    @objc(setInitialStatesOfLayer:transitionSpeed:) func setInitialStatesOf(_ layer: CALayer, transitionSpeed speed: Float) {
        setInitialStatesOf(layer)
    }

    @objc func removeAllStateChanges() -> Any? {
        let removed = changes.all
        for change in removed.reversed() { setState(nil, of: change.layer) }
        return removed as NSArray
    }

    @objc(restoreStateChanges:) func restoreStateChanges(_ removed: Any?) {
        for change in removed as? [Change] ?? [] { setState(change.state, of: change.layer) }
    }
}

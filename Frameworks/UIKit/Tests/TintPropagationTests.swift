import UIKit

// When views hear of a tint change. Each case below was recorded by running the same steps
// against the system's UIKit on Mac Catalyst 27.0, on views made fresh for the case.

nonisolated(unsafe) var tintEvents: [String] = []

/// A view that writes its name to `tintEvents` when told of a tint change, and its moves too.
final class TintLoggedView: UIView {
    let name: String
    var logsMoves = false
    init(_ name: String) {
        self.name = name
        super.init(frame: .zero)
    }
    required init?(coder: NSCoder) { fatalError("not used") }
    override func tintColorDidChange() {
        super.tintColorDidChange()
        tintEvents.append(name)
    }
    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        if logsMoves { tintEvents.append("\(name).willMove") }
    }
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        if logsMoves { tintEvents.append("\(name).didMove") }
    }
}

/// A view with a tint and an adjustment mode of its own, made without logging them.
func tintView(_ name: String, tint: UIColor? = nil, mode: UIView.TintAdjustmentMode = .automatic) -> TintLoggedView {
    let view = TintLoggedView(name)
    view.tintColor = tint
    view.tintAdjustmentMode = mode
    return view
}

/// C with G inside it, G with H inside it.
func tintChain(c: TintLoggedView = TintLoggedView("C"), g: TintLoggedView = TintLoggedView("G")) -> (TintLoggedView, TintLoggedView, TintLoggedView) {
    let h = TintLoggedView("H")
    c.addSubview(g)
    g.addSubview(h)
    return (c, g, h)
}

/// The views told of a tint change while the steps run, in order.
func tintEventsDuring(_ steps: () -> Void) -> [String] {
    tintEvents = []
    steps()
    return tintEvents
}

func runTintPropagationTests() {
    testTintChangeReachesSubviews()
    testTintSetToSameValue()
    testTintWhenAdded()
    testTintWhenMoved()
    testTintWhenRemovedOrReordered()
    testSearchBarTintFollowsSuperview()
}

func testTintChangeReachesSubviews() {
    let root = TintLoggedView("P"), c = TintLoggedView("C"), g1 = TintLoggedView("G1"), g1a = TintLoggedView("G1a"), g2 = TintLoggedView("G2")
    root.addSubview(c)
    c.addSubview(g1)
    g1.addSubview(g1a)
    c.addSubview(g2)
    check(tintEventsDuring { root.tintColor = .red } == ["P", "C", "G1", "G1a", "G2"], "a tint reaches each view below, each before its subviews")
    check(tintEventsDuring { root.tintAdjustmentMode = .dimmed } == ["P", "C", "G1", "G1a", "G2"], "and so does dimming")

    // A view with its own tint stops a tint from above, but not dimming; one with its own mode stops dimming, but not a tint.
    let (c2, g, _) = tintChain()
    let top = tintView("P")
    top.addSubview(c2)
    g.tintColor = .green
    check(tintEventsDuring { top.tintColor = .red } == ["P", "C"], "a set tint keeps the one above from reaching it and its subviews")
    check(tintEventsDuring { top.tintAdjustmentMode = .dimmed } == ["P", "C", "G", "H"], "dimming passes a set tint")
    g.tintColor = nil
    g.tintAdjustmentMode = .normal
    check(tintEventsDuring { top.tintAdjustmentMode = .normal } == ["P", "C"], "a set mode keeps the one above from reaching it and its subviews")
    check(tintEventsDuring { top.tintColor = .blue } == ["P", "C", "G", "H"], "a tint passes a set mode")
}

func testTintSetToSameValue() {
    let (c, _, _) = tintChain()
    let root = tintView("P")
    root.addSubview(c)
    check(tintEventsDuring { root.tintColor = nil } == [], "no tint to no tint is no change")
    root.tintColor = .red
    check(tintEventsDuring { root.tintColor = .red } == [], "the same color again is no change")
    check(tintEventsDuring { root.tintColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1) } == [], "nor is an equal color")
    check(tintEventsDuring { root.tintColor = nil } == ["P", "C", "G", "H"], "taking it away is")
    check(tintEventsDuring { root.tintAdjustmentMode = .automatic } == [], "the same mode again is no change")
    // Normal and automatic look the same on a view with nothing above it, but going from one to the other is a change.
    check(tintEventsDuring { root.tintAdjustmentMode = .normal } == ["P", "C", "G", "H"], "automatic to normal is a change")
    check(tintEventsDuring { root.tintAdjustmentMode = .automatic } == ["P", "C", "G", "H"], "and back")
}

func testTintWhenAdded() {
    // Between willMoveToSuperview: and didMoveToSuperview, the moved view first, then the views below it.
    do {
        let (c, _, _) = tintChain()
        c.logsMoves = true
        let parent = tintView("P", tint: .red)
        check(tintEventsDuring { parent.addSubview(c) } == ["C.willMove", "C", "G", "H", "C.didMove"],
              "added under a tint, the view and the views below hear of it as it moves")
    }
    do {
        let (c, _, _) = tintChain()
        let parent = tintView("P")
        check(tintEventsDuring { parent.addSubview(c) } == [], "under nothing set, nothing changes")
    }
    do {
        let (c, _, _) = tintChain()
        let top = tintView("T", tint: .red), middle = tintView("M")
        top.addSubview(middle)
        check(tintEventsDuring { middle.addSubview(c) } == ["C", "G", "H"], "a tint further up counts")
    }
    do {
        let (c, _, _) = tintChain()
        let parent = tintView("P", mode: .normal)
        check(tintEventsDuring { parent.addSubview(c) } == ["C", "G", "H"], "a mode set above counts, normal too")
    }
    do {
        let (c, _, _) = tintChain(c: tintView("C", tint: .green))
        let parent = tintView("P", tint: .red)
        // QUIRK: the moved view with a tint of its own is not told, but the views below it with none are,
        // though their tint still comes from it; recorded on Mac Catalyst 27.0, pinned here.
        check(tintEventsDuring { parent.addSubview(c) } == ["G", "H"], "a view with its own tint added under a tint")
    }
    do {
        let (c, _, _) = tintChain(c: tintView("C", tint: .green))
        let parent = tintView("P", mode: .dimmed)
        check(tintEventsDuring { parent.addSubview(c) } == ["C", "G", "H"], "a view with its own tint added under dimming")
    }
    do {
        let (c, _, _) = tintChain(c: tintView("C", mode: .normal))
        let parent = tintView("P", mode: .dimmed)
        // QUIRK: the views below a view with its own mode are told of dimming above it, though it keeps
        // them from being dimmed; recorded on Mac Catalyst 27.0, pinned here.
        check(tintEventsDuring { parent.addSubview(c) } == ["G", "H"], "a view with its own mode added under dimming")
    }
    do {
        let (c, _, _) = tintChain(g: tintView("G", tint: .green, mode: .normal))
        let parent = tintView("P", tint: .red)
        check(tintEventsDuring { parent.addSubview(c) } == ["C", "H"], "the views below one with both set are still told")
    }
    for parent in [tintView("P", tint: .red), tintView("P", mode: .dimmed), tintView("P", tint: .red, mode: .dimmed)] {
        let (c, _, _) = tintChain(c: tintView("C", tint: .green, mode: .normal))
        // QUIRK: a moved view with both a tint and a mode of its own tells nobody, not even the views below
        // it that set neither; recorded on Mac Catalyst 27.0, pinned here.
        check(tintEventsDuring { parent.addSubview(c) } == [], "a view with both set added: \(tintEvents)")
    }
}

func testTintWhenMoved() {
    do {
        let (c, _, _) = tintChain()
        let first = tintView("P1", tint: .red), second = tintView("P2", tint: .red)
        first.addSubview(c)
        // QUIRK: moving to another view with a tint tells the views below though the color is the same;
        // recorded on Mac Catalyst 27.0, pinned here.
        check(tintEventsDuring { second.addSubview(c) } == ["C", "G", "H"], "moved from one tinted superview to another with the same color")
    }
    do {
        let (c, _, _) = tintChain()
        let first = tintView("P1", tint: .red), second = tintView("P2")
        first.addSubview(c)
        check(tintEventsDuring { second.addSubview(c) } == ["C", "G", "H"], "moved from under a tint to under none")
    }
    do {
        let (c, _, _) = tintChain()
        let parent = tintView("P", mode: .dimmed), inner = tintView("M")
        parent.addSubview(inner)
        parent.addSubview(c)
        check(tintEventsDuring { inner.addSubview(c) } == [], "moved under the same dimming, nothing changes")
    }
    do {
        let (c, g, _) = tintChain()
        let root = tintView("P")
        root.addSubview(c)
        check(tintEventsDuring { root.addSubview(g) } == [], "moved where nothing is set above either place")
    }
}

func testTintWhenRemovedOrReordered() {
    let (c, _, _) = tintChain()
    let parent = tintView("P", tint: .red, mode: .dimmed), sibling = tintView("S")
    parent.addSubview(sibling)
    parent.addSubview(c)
    check(tintEventsDuring { parent.insertSubview(c, at: 0) } == [], "reordering among the same subviews tells nobody")
    check(tintEventsDuring { parent.addSubview(c) } == [], "nor does adding to the same superview again")
    check(tintEventsDuring { parent.exchangeSubview(at: 0, withSubviewAt: 1) } == [], "nor does an exchange")
    // QUIRK: taking a view out from under a tint tells nobody, though its tint goes back to the default;
    // recorded on Mac Catalyst 27.0, pinned here.
    check(tintEventsDuring { c.removeFromSuperview() } == [], "removal tells nobody")
}

func testSearchBarTintFollowsSuperview() {
    let root = UIView(), bar = UISearchBar()
    root.addSubview(bar)
    root.tintColor = .red
    check(bar.tintColor == .red, "a search bar takes its superview's tint")
    root.tintColor = .blue
    check(bar.tintColor == .blue, "and follows it")
    bar.tintColor = .green
    check(bar.tintColor == .green && root.tintColor == .blue, "one set on the bar is its own")
}

import Foundation

@objc @implementation
extension UITrackingLayoutGuide {
    @nonobjc private var near: [UInt: [NSLayoutConstraint]] = [:]
    @nonobjc private var away: [UInt: [NSLayoutConstraint]] = [:]

    /// A set given nil or nothing is dropped, and its constraints are switched off, as for a guide that left the edge.
    @objc(setConstraints:activeWhenNearEdge:)
    func setConstraints(_ trackingConstraints: [NSLayoutConstraint]?, activeWhenNearEdge edge: NSDirectionalRectEdge) {
        guard let trackingConstraints, !trackingConstraints.isEmpty else {
            if let dropped = near.removeValue(forKey: edge.rawValue) { NSLayoutConstraint.deactivate(dropped) }
            return
        }
        near[edge.rawValue] = trackingConstraints
    }

    @objc(constraintsActiveWhenNearEdge:)
    func constraints(activeWhenNearEdge edge: NSDirectionalRectEdge) -> [NSLayoutConstraint] {
        near[edge.rawValue] ?? []
    }

    /// A set given nil or nothing is dropped and its constraints are left as they are.
    @objc(setConstraints:activeWhenAwayFromEdge:)
    func setConstraints(_ trackingConstraints: [NSLayoutConstraint]?, activeWhenAwayFrom edge: NSDirectionalRectEdge) {
        guard let trackingConstraints, !trackingConstraints.isEmpty else {
            away.removeValue(forKey: edge.rawValue)
            return
        }
        away[edge.rawValue] = trackingConstraints
    }

    @objc(constraintsActiveWhenAwayFromEdge:)
    func constraints(activeWhenAwayFrom edge: NSDirectionalRectEdge) -> [NSLayoutConstraint] {
        away[edge.rawValue] ?? []
    }

    // QUIRK: dropping every set leaves active constraints active; observed by removing the sets of guides in and out of a
    // window on Mac Catalyst 27.0, pinned by Tests/LayoutGuideAdditionsTests.swift.
    @objc func removeAllTrackedConstraints() {
        near = [:]
        away = [:]
    }
}

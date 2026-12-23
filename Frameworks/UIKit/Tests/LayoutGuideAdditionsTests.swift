import Foundation
import UIKit

// A layout guide's frame in other views, and what a tracking guide does with
// the constraint sets it keeps. Expected values were recorded from the
// system's UIKit on Mac Catalyst 27.0. The system's getters for the kept sets
// raise an exception there, so they are not compared.

func runLayoutGuideAdditionsTests() {
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let child = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 100))
    parent.addSubview(child)
    let guide = UILayoutGuide()
    check(guide.frame(in: child) == .zero, "a guide no view owns has an empty frame")
    child.addLayoutGuide(guide)
    NSLayoutConstraint.activate([
        guide.leadingAnchor.constraint(equalTo: child.leadingAnchor, constant: 5),
        guide.topAnchor.constraint(equalTo: child.topAnchor, constant: 6),
        guide.widthAnchor.constraint(equalToConstant: 7),
        guide.heightAnchor.constraint(equalToConstant: 8),
    ])
    parent.layoutIfNeeded()
    check(guide.frame(in: child) == CGRect(x: 5, y: 6, width: 7, height: 8), "a guide's frame in its owner is its layout frame")
    check(guide.frame(in: parent) == CGRect(x: 15, y: 26, width: 7, height: 8), "a guide's frame in another view is converted")

    // A tracking guide outside a window switches nothing on.
    let tracking = UITrackingLayoutGuide()
    parent.addLayoutGuide(tracking)
    let near = child.heightAnchor.constraint(equalToConstant: 11)
    let away = child.heightAnchor.constraint(equalToConstant: 22)
    tracking.setConstraints([near], activeWhenNearEdge: .top)
    tracking.setConstraints([away], activeWhenAwayFrom: .top)
    parent.layoutIfNeeded()
    check(!near.isActive && !away.isActive, "a tracking guide outside a window activates neither set")
    away.isActive = true
    tracking.removeAllTrackedConstraints()
    check(away.isActive, "dropping the sets leaves an active constraint active")
    away.isActive = false
}

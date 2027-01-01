import Foundation
import UIKit

// A property whose getter the header names, `getter=isHidden`, answers that name and not the property's own: the
// system's classes, asked through respondsToSelector: on Mac Catalyst 27.0, do not answer "hidden". They answer the
// setter, and key-value coding finds the value by the property's name.

/// A control that overrides getters the library itself asks.
private final class AlwaysSelected: UIButton {
    override var isSelected: Bool {
        get { true }
        set { super.isSelected = newValue }
    }
}

/// A program's class in the way of Objective-C, which overrides the getter by the name the header has.
private final class AlwaysHidden: UIView {
    override var isHidden: Bool {
        get { true }
        set { super.isHidden = newValue }
    }
}

@MainActor func runGetterNameTests() {
    let cases: [(AnyClass, [String])] = [
        (UIView.self, ["hidden", "opaque", "userInteractionEnabled"]),
        (UIWindow.self, ["hidden", "keyWindow"]),
        (UIScrollView.self, ["scrollEnabled", "pagingEnabled", "directionalLockEnabled", "tracking", "dragging", "decelerating", "zooming", "zoomBouncing"]),
        (UIGestureRecognizer.self, ["enabled"]),
        (UIDynamicAnimator.self, ["running"]),
        (UIDynamicItemBehavior.self, ["anchored"]),
        (UIMenuController.self, ["menuVisible"]),
        (UIFindInteraction.self, ["findNavigatorVisible"]),
        (UIBezierPath.self, ["empty"]),
        (UIUpdateLink.self, ["enabled"]),
        (UIUpdateInfo.self, ["immediatePresentationExpected", "lowLatencyEventDispatchConfirmed", "performingLowLatencyPhases"]),
        (UIApplication.self, ["idleTimerDisabled"]),
        (UIDropProposal.self, ["precise"]),
        (UICollectionViewLayoutAttributes.self, ["hidden"]),
        (UITextSelectionDisplayInteraction.self, ["activated"]),
        (UIFocusGuide.self, ["enabled"]),
        (UISceneWindowingBehaviors.self, ["closable", "miniaturizable"]),
        (UIControl.self, ["enabled", "selected", "highlighted", "tracking", "touchInside", "contextMenuInteractionEnabled", "symbolAnimationEnabled"]),
        (UIButton.self, ["enabled", "hovered", "held", "springLoaded", "pointerInteractionEnabled"]),
        (UISegmentedControl.self, ["springLoaded", "momentary"]),
        (UISlider.self, ["continuous"]),
        (UIStepper.self, ["continuous"]),
        (UISwitch.self, ["on"]),
        (UIRefreshControl.self, ["refreshing"]),
        (UIPageControlProgress.self, ["progressVisible"]),
        (UIPageControlTimerProgress.self, ["running"]),
        (UIActivityIndicatorView.self, ["animating"]),
        (UILabel.self, ["highlighted", "enabled"]),
        (UITextField.self, ["editing", "textDragActive", "textDropActive"]),
        (UITextView.self, ["editable", "selectable", "textDragActive", "textDropActive", "findInteractionEnabled", "writingToolsActive"]),
        (UITableView.self, ["prefetchingEnabled", "editing"]),
        (UITableViewCell.self, ["selected", "highlighted", "editing"]),
        (UICollectionView.self, ["prefetchingEnabled", "editing"]),
        (UICollectionViewCell.self, ["selected", "highlighted"]),
        (UIContentUnavailableView.self, ["scrollEnabled"]),
        (NSClassFromString("UIViewConfigurationState")!, ["disabled", "highlighted", "selected", "focused", "pinned"]),
        (NSClassFromString("UICellConfigurationState")!, ["editing", "expanded", "swiped", "reordering"]),
        (NSClassFromString("UICellAccessory")!, ["hidden"]),
        (NSClassFromString("UIContentUnavailableButtonProperties")!, ["enabled"]),
        (UIViewController.self, ["viewLoaded", "viewAppeared", "beingPresented", "beingDismissed", "movingToParentViewController", "movingFromParentViewController"]),
        (UINavigationController.self, ["navigationBarHidden", "toolbarHidden"]),
        (UITabBarController.Sidebar.self, ["hidden"]),
    ]
    for (type, names) in cases {
        for name in names {
            let getter = "is" + name.prefix(1).uppercased() + name.dropFirst()
            check(type.instancesRespond(to: NSSelectorFromString(getter)) && !type.instancesRespond(to: NSSelectorFromString(name)),
                  "\(type) answers \(getter) and not \(name)")
        }
    }
    let controller = UIViewController(), stack = UINavigationController()
    _ = controller.view
    stack.isNavigationBarHidden = true
    check(controller.value(forKey: "viewLoaded") as? Bool == true && stack.value(forKey: "navigationBarHidden") as? Bool == true, "a controller's are found by key")
    // Nor does a property that cannot be set answer a setter.
    let fixed: [(AnyClass, String)] = [
        (UIContextMenuInteraction.self, "setDelegate:"), (UIDragInteraction.self, "setDelegate:"), (UIDropInteraction.self, "setDelegate:"),
        (UIEditMenuInteraction.self, "setDelegate:"), (UIFindInteraction.self, "setDelegate:"), (UIScribbleInteraction.self, "setDelegate:"),
        (UIPointerInteraction.self, "setDelegate:"), (UILargeContentViewerInteraction.self, "setDelegate:"), (UIScreen.self, "setFocusedView:"),
        (UIAccessibilityLocationDescriptor.self, "setView:"), (NSTextViewportLayoutController.self, "setTextLayoutManager:"),
    ]
    for (type, setter) in fixed { check(!type.instancesRespond(to: NSSelectorFromString(setter)), "\(type) does not answer \(setter)") }
    let view = UIView()
    view.isHidden = true
    check(view.value(forKey: "hidden") as? Bool == true && view.value(forKey: "isHidden") as? Bool == true, "key-value coding knows both names")
    view.setValue(false, forKey: "hidden")
    check(!view.isHidden && view.responds(to: NSSelectorFromString("setHidden:")), "and sets by the property's")
    check(AlwaysHidden().value(forKey: "hidden") as? Bool == true, "a program's getter is the one that is asked")
    let control = AlwaysSelected()
    check(control.value(forKey: "selected") as? Bool == true, "a control's too")
    let field = UITextField()
    field.setValue(false, forKey: "enabled")
    check(!field.isEnabled && field.value(forKey: "enabled") as? Bool == false, "a control is set by the property's name")
}

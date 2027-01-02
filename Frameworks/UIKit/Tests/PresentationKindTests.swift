import Foundation
import UIKit

// A controller's preferences, editing, archiving and nib loading; popovers, sheets and their detents, the system
// transitions and percent-driven transitions; the old popover controller and the old alert view and action
// sheet. Checked against the system's Mac Catalyst UIKit (macOS 27.0). The members that raise exceptions are
// left out, as Swift cannot catch them.

final class PercentAnimator: NSObject, UIViewControllerAnimatedTransitioning {
    var animated = 0, context: (any UIViewControllerContextTransitioning)?
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0.5 }
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) { animated += 1; context = transitionContext }
}

final class PercentTransitioning: NSObject, UIViewControllerTransitioningDelegate {
    let animator = PercentAnimator()
    let interaction = UIPercentDrivenInteractiveTransition()
    func animationController(forPresented presented: UIViewController, presenting: UIViewController,
                             source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { animator }
    func interactionControllerForPresentation(using animator: any UIViewControllerAnimatedTransitioning)
        -> (any UIViewControllerInteractiveTransitioning)? { interaction }
}

final class LegacyAlertListener: NSObject, UIAlertViewDelegate, UIActionSheetDelegate {
    var heard: [String] = []
    func willPresent(_ alertView: UIAlertView) { heard.append("willPresent") }
    func didPresent(_ alertView: UIAlertView) { heard.append("didPresent") }
    func alertView(_ alertView: UIAlertView, willDismissWithButtonIndex buttonIndex: Int) { heard.append("willDismiss \(buttonIndex)") }
    func alertView(_ alertView: UIAlertView, didDismissWithButtonIndex buttonIndex: Int) { heard.append("didDismiss \(buttonIndex)") }
    func actionSheet(_ actionSheet: UIActionSheet, didDismissWithButtonIndex buttonIndex: Int) { heard.append("sheet \(buttonIndex)") }
}

final class UnwindTarget: UIViewController {
    @objc func backHere(_ segue: UIStoryboardSegue) {}
}

func runControllerPreferenceTests() {
    let controller = UIViewController()
    check(controller.supportedInterfaceOrientations == .all && controller.preferredInterfaceOrientationForPresentation == .portrait,
          "a controller supports every orientation and prefers portrait")
    check(controller.shouldAutorotate && controller.interfaceOrientation == .portrait, "it rotates, and is upright")
    check(controller.preferredStatusBarStyle == .default && !controller.prefersStatusBarHidden
          && controller.preferredStatusBarUpdateAnimation == .fade, "the status bar is default, shown, and fades")
    check(controller.childForStatusBarStyle == nil && controller.childForStatusBarHidden == nil
          && controller.childForHomeIndicatorAutoHidden == nil, "no child decides the status bar")
    check(!controller.prefersHomeIndicatorAutoHidden && controller.preferredScreenEdgesDeferringSystemGestures == []
          && !controller.prefersPointerLocked, "no system preference is set")
    check(controller.edgesForExtendedLayout == .all && !controller.extendedLayoutIncludesOpaqueBars
          && controller.automaticallyAdjustsScrollViewInsets,
          "layout extends under every edge, adjusting scroll insets")
    check(controller.contentScrollView(for: .top) == nil, "no content scroll view is set")
    let scroll = UIScrollView()
    controller.setContentScrollView(scroll, for: .top)
    check(controller.contentScrollView(for: .top) === scroll && controller.contentScrollView(for: .bottom) == nil,
          "a content scroll view is kept per edge")
    check(controller.performsActionsWhilePresentingModally, "it performs actions while presenting")
    check(controller.transitionCoordinator == nil && controller.preferredTransition == nil, "no transition is under way")

    let edit = controller.editButtonItem
    check(edit === controller.editButtonItem && edit.target === controller && edit.action == NSSelectorFromString("_toggleEditing:"),
          "the edit button is made once and toggles editing")
    check(edit.title == nil && edit.style == .plain, "it has no title and the plain style")
    controller.setEditing(true, animated: false)
    check(controller.isEditing && edit.style == .done, "editing makes the button done")
    _ = edit.target?.perform(edit.action, with: edit)
    check(!controller.isEditing && edit.style == .plain, "the button toggles editing back")

    let presented = UIViewController()
    presented.modalPresentationStyle = .popover
    let popover = presented.popoverPresentationController
    check(popover != nil && popover === presented.presentationController, "a popover style has its popover controller at once")
    check(presented.sheetPresentationController == nil, "a popover has no sheet controller")
    check(!presented.disablesAutomaticKeyboardDismissal, "a popover lets the keyboard go")
    let sheeted = UIViewController()
    check(sheeted.sheetPresentationController != nil && sheeted.popoverPresentationController == nil,
          "the automatic style has a sheet controller")
    check(sheeted.disablesAutomaticKeyboardDismissal, "a form sheet keeps the keyboard")
    sheeted.modalPresentationStyle = .fullScreen
    check(sheeted.sheetPresentationController == nil, "a full-screen presentation has no sheet")

    let target = UnwindTarget()
    let source = UIViewController()
    let action = #selector(UnwindTarget.backHere(_:))
    check(target.canPerformUnwindSegueAction(action, from: source, sender: nil), "a controller with the action can unwind")
    check(!source.canPerformUnwindSegueAction(action, from: target, sender: nil), "one without it cannot")
    check(!target.canPerformUnwindSegueAction(action, from: target, sender: nil), "nor can the source itself")
    let unwind = target.segueForUnwinding(to: target, from: source, identifier: "back")
    check(unwind?.identifier == "back" && unwind?.source === source && unwind?.destination === target,
          "an unwind segue goes from the source to the target")

    let parent = UIViewController()
    let first = UIViewController()
    let second = UIViewController()
    parent.addChild(first)
    parent.addChild(second)
    parent.view.addSubview(first.view)
    var finished: Bool?
    var animations = 0
    parent.transition(from: first, to: second, duration: 0, options: [], animations: { animations += 1 },
                      completion: { finished = $0 })
    check(animations == 1 && second.view.superview === parent.view, "the animations run and the new view is put in")
    check(finished == nil && first.view.superview === parent.view, "the old view stays until the next turn")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    check(finished == true && first.view.superview == nil, "then the old view goes and the transition finishes")
}

func runControllerArchivingTests() {
    let controller = UIViewController(nibName: nil, bundle: nil)
    controller.title = "Title"
    controller.restorationIdentifier = "restore"
    controller.modalPresentationStyle = .pageSheet
    controller.modalTransitionStyle = .crossDissolve
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    controller.encode(with: archiver)
    archiver.finishEncoding()
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
    unarchiver.requiresSecureCoding = false
    check(unarchiver.decodeObject(forKey: "UITitle") as? String == "Title"
          && unarchiver.decodeObject(forKey: "UIRestorationIdentifier") as? String == "restore",
          "a controller archives its title and restoration identifier")
    check(unarchiver.decodeInteger(forKey: "UIModalPresentationStyle") == UIModalPresentationStyle.pageSheet.rawValue
          && unarchiver.decodeInteger(forKey: "UIModalTransitionStyle") == UIModalTransitionStyle.crossDissolve.rawValue
          && unarchiver.containsValue(forKey: "UIAutoresizesArchivedViewToFullSize")
          && !unarchiver.decodeBool(forKey: "UIAutoresizesArchivedViewToFullSize"),
          "and its styles, with the resizing flag cleared as the system writes it")
    let read = UIViewController(coder: unarchiver)
    check(read?.title == "Title" && read?.restorationIdentifier == "restore" && read?.modalPresentationStyle == .pageSheet
          && read?.modalTransitionStyle == .crossDissolve, "a controller read back has the same state")
}

func runPresentationKindTests() {
    let presented = UIViewController()
    presented.preferredContentSize = CGSize(width: 100, height: 100)
    let plain = UIPresentationController(presentedViewController: presented, presenting: nil)
    check(plain.preferredContentSize == .zero, "a presentation controller prefers no size")
    check(plain.size(forChildContentContainer: presented, withParentContainerSize: CGSize(width: 3, height: 4))
          == CGSize(width: 3, height: 4), "a child gets the parent's size")

    let popover = UIPopoverPresentationController(presentedViewController: presented, presenting: nil)
    check(popover.permittedArrowDirections == .any && popover.arrowDirection == .unknown, "a popover may point any way, and does not yet")
    check(popover.sourceRect.isNull && !popover.canOverlapSourceViewRect && popover.sourceView == nil,
          "it has no source")
    check(popover.backgroundColor == nil && popover.popoverLayoutMargins == .zero && popover.popoverBackgroundViewClass == nil
          && popover.passthroughViews == nil, "it has the default look")
    check(popover.adaptivePresentationStyle == .formSheet, "it adapts to a form sheet")
    check(popover.adaptiveSheetPresentationController === popover.adaptiveSheetPresentationController,
          "its adaptive sheet is made once")

    let sheet = UISheetPresentationController(presentedViewController: presented, presenting: nil)
    check(sheet.detents.count == 1 && sheet.detents[0].identifier == .large, "a sheet rests only at large")
    check(sheet.selectedDetentIdentifier == nil && sheet.largestUndimmedDetentIdentifier == nil, "no detent is chosen or undimmed")
    check(sheet.__preferredCornerRadius == .greatestFiniteMagnitude, "the corner radius is the system's")
    check(!sheet.prefersGrabberVisible && !sheet.prefersEdgeAttachedInCompactHeight
          && !sheet.widthFollowsPreferredContentSizeWhenEdgeAttached && sheet.prefersScrollingExpandsWhenScrolledToEdge
          && !sheet.prefersPageSizing, "the sheet's preferences start as the system's")
    var changed = false
    sheet.animateChanges { changed = true; sheet.detents = [.medium(), .large()] }
    check(changed && sheet.detents.map(\.identifier) == [.medium, .large], "changes run at once")
    sheet.__preferredCornerRadius = 8
    check(sheet.__preferredCornerRadius == 8, "a corner radius can be set")
    check(UISheetPresentationController.Detent.medium().identifier.rawValue == "com.apple.UIKit.medium"
          && UISheetPresentationController.Detent.large().identifier.rawValue == "com.apple.UIKit.large", "the detents' names")
    check(UISheetPresentationController.Detent.medium() !== UISheetPresentationController.Detent.medium(), "each detent is new")
    let custom = UISheetPresentationController.Detent.__customDetent(withIdentifier: nil) { _ in 120 }
    check(custom.identifier.rawValue.hasPrefix("com.apple.UIKit.dynamic."), "a custom detent without a name gets a unique one")
    let named = UISheetPresentationController.Detent.__customDetent(withIdentifier: .init("mine")) { _ in 1 }
    check(named.identifier.rawValue == "mine", "a custom detent keeps its name")

    let interaction = UIPercentDrivenInteractiveTransition()
    check(interaction.duration == 0 && interaction.percentComplete == 0 && interaction.completionSpeed == 1
          && interaction.completionCurve.rawValue == 7 && interaction.timingCurve == nil && interaction.wantsInteractiveStart,
          "a percent-driven transition starts at rest")
    interaction.update(0.5)
    interaction.finish()
    check(interaction.percentComplete == 0, "updating with no transition does nothing")

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    let driven = UIViewController()
    let transitioning = PercentTransitioning()
    driven.modalPresentationStyle = .custom
    driven.transitioningDelegate = transitioning
    root.present(driven, animated: true)
    finishChanges()
    check(transitioning.animator.animated == 1 && transitioning.interaction.duration == 0.5,
          "an interaction controller runs the animator's animations")
    transitioning.interaction.update(0.25)
    check(transitioning.interaction.percentComplete == 0.25, "and follows the percentage")
    transitioning.interaction.finish()
    check(transitioning.interaction.percentComplete == 1, "finishing takes it to the end")
    transitioning.animator.context?.completeTransition(true)
    root.dismiss(animated: false)
    finishChanges()

    check(UIPopoverBackgroundView.wantsDefaultContentAppearance, "a popover background wants the default content look")

    let content = UIViewController()
    let old = UIPopoverController(contentViewController: content)
    check(old.contentViewController === content && old.contentSize == .zero && !old.isVisible && old.arrowDirection == .unknown,
          "an old popover starts hidden with its content")
    check(old.backgroundColor == nil && old.layoutMargins == .zero && old.backgroundViewClass == nil, "it has the default look")
    old.present(from: CGRect(x: 1, y: 2, width: 3, height: 4), in: root.view, permittedArrowDirections: .up, animated: false)
    finishChanges()
    check(old.isVisible && content.popoverPresentationController?.sourceRect == CGRect(x: 1, y: 2, width: 3, height: 4)
          && content.popoverPresentationController?.permittedArrowDirections == .up, "presenting it is a popover presentation")
    old.dismiss(animated: false)
    finishChanges()
    check(!old.isVisible, "dismissing it hides it")

    let segue = UIStoryboardPopoverSegue(identifier: "p", source: root, destination: content)
    check(segue.popoverController === segue.popoverController && segue.popoverController.contentViewController === content,
          "a popover segue's popover shows its destination")
    window.isHidden = true
}

func runLegacyAlertTests() {
    let alert = UIAlertView(frame: .zero)
    check(alert.numberOfButtons == 0 && alert.cancelButtonIndex == -1 && alert.firstOtherButtonIndex == -1 && !alert.isVisible,
          "an alert view starts with no buttons")
    check(alert.addButton(withTitle: "One") == 0 && alert.addButton(withTitle: "Two") == 1 && alert.buttonTitle(at: 1) == "Two",
          "buttons are added in order")
    check(alert.textField(at: 0) == nil, "the default style has no fields")
    alert.alertViewStyle = .loginAndPasswordInput
    check(alert.textField(at: 0)?.placeholder == "Login" && alert.textField(at: 0)?.isSecureTextEntry == false
          && alert.textField(at: 1)?.isSecureTextEntry == true && alert.textField(at: 2) == nil, "a login style has two fields")
    alert.alertViewStyle = .secureTextInput
    check(alert.textField(at: 0)?.placeholder == "Password" && alert.textField(at: 0)?.isSecureTextEntry == true,
          "a secure style has one hidden field")
    alert.alertViewStyle = .default

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 480))
    let root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    let listener = LegacyAlertListener()
    alert.delegate = listener
    alert.title = "T"
    alert.show()
    finishChanges(0.6)
    finishChanges()
    check(alert.isVisible && root.presentedViewController is UIAlertController, "showing presents an alert controller")
    let shown = root.presentedViewController as? UIAlertController
    check(shown?.title == "T" && shown?.actions.map { $0.title ?? "" } == ["One", "Two"], "with the alert's title and buttons")
    alert.dismiss(withClickedButtonIndex: 1, animated: false)
    finishChanges()
    check(!alert.isVisible && root.presentedViewController == nil, "dismissing takes it away")
    check(listener.heard == ["willPresent", "didPresent", "willDismiss 1", "didDismiss 1"], "the delegate hears it all, in order")

    let sheet = UIActionSheet(frame: .zero)
    check(sheet.numberOfButtons == 0 && sheet.cancelButtonIndex == -1 && sheet.destructiveButtonIndex == -1
          && sheet.actionSheetStyle == .default, "an action sheet starts empty, with the default style")
    sheet.addButton(withTitle: "Delete")
    sheet.addButton(withTitle: "Cancel")
    sheet.destructiveButtonIndex = 0
    sheet.cancelButtonIndex = 1
    sheet.delegate = listener
    sheet.show(in: root.view)
    finishChanges(0.6)
    finishChanges()
    let sheetShown = root.presentedViewController as? UIAlertController
    check(sheet.isVisible && sheetShown?.preferredStyle == .actionSheet
          && sheetShown?.actions.map(\.style) == [.destructive, .cancel], "a sheet is shown as an action sheet")
    sheet.dismiss(withClickedButtonIndex: 0, animated: false)
    finishChanges()
    check(!sheet.isVisible && listener.heard.last == "sheet 0", "dismissing tells the delegate")
    window.isHidden = true
}

final class CountingProvider: UIActivityItemProvider, @unchecked Sendable {
    var asked = 0
    override var item: Any {
        asked += 1
        return "worked out for \(activityType?.rawValue ?? "none")"
    }
}

func runSystemControllerTests() {
    for source in [UIImagePickerController.SourceType.photoLibrary, .camera, .savedPhotosAlbum] {
        check(!UIImagePickerController.isSourceTypeAvailable(source)
              && UIImagePickerController.availableMediaTypes(for: source) == nil, "no picker source is available here")
    }
    check(!UIImagePickerController.isCameraDeviceAvailable(.rear) && !UIImagePickerController.isFlashAvailable(for: .front)
          && UIImagePickerController.availableCaptureModes(for: .rear) == nil, "there is no camera")
    let picker = UIImagePickerController()
    check(picker.sourceType == .photoLibrary && picker.mediaTypes == ["public.image"] && !picker.allowsEditing,
          "a picker starts on the library, offering images")
    check(picker.videoMaximumDuration == 600 && picker.videoQuality == .typeMedium && raisesInChild { _ = picker.cameraFlashMode },
          "with the system's video settings, and no camera settings without a camera")
    check(raisesInChild { _ = picker.startVideoCapture() }, "recording cannot start (system)")
    check(!UIVideoEditorController.canEditVideo(atPath: "/tmp/video.mov"), "no video can be edited")
    let editor = UIVideoEditorController()
    check(editor.videoMaximumDuration == 600 && editor.videoQuality == .typeMedium, "an editor has the system's limits")
    check(!UIReferenceLibraryViewController.dictionaryHasDefinition(forTerm: "hello"), "no term has a definition")

    let plain = UISearchSuggestionItem(localizedSuggestion: "a", localizedDescription: "d", iconImage: nil)
    check(plain.localizedSuggestion == "a" && plain.localizedAttributedSuggestion == nil && plain.localizedDescription == "d"
          && plain.iconImage == nil && plain.representedObject == nil, "a plain suggestion keeps its strings")
    let attributed = NSAttributedString(string: "b")
    let rich = UISearchSuggestionItem(localizedAttributedSuggestion: attributed)
    check(rich.localizedSuggestion == nil && rich.localizedAttributedSuggestion === attributed, "an attributed one keeps its string")
    check(UISearchSuggestionItem(localizedSuggestion: "c") == UISearchSuggestionItem(localizedSuggestion: "c"),
          "suggestions of the same string are equal")

    let activity = UIActivity()
    check(activity.activityType == nil && activity.activityTitle == nil && activity.activityImage == nil
          && !activity.canPerform(withActivityItems: ["x"]) && activity.activityViewController == nil
          && UIActivity.activityCategory == .action, "a plain activity offers nothing and acts")
    let provider = CountingProvider(placeholderItem: "placeholder")
    check(provider.placeholderItem as? String == "placeholder" && provider.activityType == nil, "a provider keeps its placeholder")
    let sharing = UIActivityViewController(activityItems: ["x"], applicationActivities: nil)
    check(sharing.excludedActivityTypes == nil && sharing.modalPresentationStyle == .popover, "a share sheet is a popover")
    check(provider.activityViewControllerPlaceholderItem(sharing) as? String == "placeholder", "it stands in with the placeholder")
    let item = provider.activityViewController(sharing, itemForActivityType: .init("mail"))
    check(item as? String == "worked out for mail" && provider.asked == 1 && provider.activityType == nil,
          "asking for the item runs the operation once, for that kind")

    let configuration = UIActivityItemsConfiguration(objects: ["x" as NSString])
    check(configuration.itemProvidersForActivityItemsConfiguration.count == 1 && configuration.localObject == nil
          && configuration.metadataProvider == nil && configuration.previewProvider == nil, "a configuration makes a provider per object")
    check(configuration.activityItemsConfigurationSupports(interaction: .init("share")), "it supports sharing")
    configuration.metadataProvider = { key in key.rawValue == "title" ? "T" : nil }
    check(configuration.activityItemsConfigurationMetadata(key: .init("title")) as? String == "T",
          "metadata comes from its block")

    let search = UISearchController(searchResultsController: nil)
    let container = UISearchContainerViewController(searchController: search)
    check(container.searchController === search && container.children.isEmpty, "a search container keeps its controller")
}

final class NumberedPages: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    let pages = (0..<3).map { index -> UIViewController in
        let page = UIViewController()
        page.title = "\(index)"
        return page
    }
    var finished = 0
    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerBefore viewController: UIViewController) -> UIViewController? {
        pages.firstIndex(of: viewController).flatMap { $0 > 0 ? pages[$0 - 1] : nil }
    }
    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerAfter viewController: UIViewController) -> UIViewController? {
        pages.firstIndex(of: viewController).flatMap { $0 < pages.count - 1 ? pages[$0 + 1] : nil }
    }
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool,
                            previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
        self.finished += 1
    }
}

func runPageViewControllerTests() {
    let scrolling = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .vertical, options: nil)
    check(scrolling.spineLocation == .none && scrolling.gestureRecognizers.isEmpty && scrolling.navigationOrientation == .vertical
          && scrolling.viewControllers?.isEmpty == true, "scrolling pages have no spine and no recognizers")
    let curling = UIPageViewController(transitionStyle: .pageCurl, navigationOrientation: .horizontal, options: nil)
    check(curling.spineLocation == .min && !curling.isDoubleSided && curling.gestureRecognizers.count == 2,
          "curling pages have their spine at the edge and two recognizers")
    let middle = UIPageViewController(transitionStyle: .pageCurl, navigationOrientation: .horizontal,
                                      options: [.spineLocation: UIPageViewController.SpineLocation.mid.rawValue])
    check(middle.spineLocation == .mid && middle.isDoubleSided, "a middle spine is double-sided")

    let source = NumberedPages()
    var done: Bool?
    scrolling.setViewControllers([source.pages[0]], direction: .forward, animated: false) { done = $0 }
    check(done == nil && scrolling.children == [source.pages[0]], "the page becomes a child; the completion waits for the view")
    scrolling.loadViewIfNeeded()
    check(source.pages[0].view.superview === scrolling.view, "loading the view puts the page in it")
    scrolling.setViewControllers([source.pages[1]], direction: .forward, animated: false) { done = $0 }
    check(done == true && scrolling.children == [source.pages[1]] && source.pages[0].parent == nil
          && source.pages[0].view.superview == nil, "a new page replaces the old one")

    curling.dataSource = source
    curling.delegate = source
    curling.setViewControllers([source.pages[0]], direction: .forward, animated: false)
    curling.loadViewIfNeeded()
    let tap = curling.gestureRecognizers.compactMap { $0 as? UITapGestureRecognizer }.first
    check(tap?.view === curling.view, "the recognizers are on the view")
    _ = curling.perform(NSSelectorFromString("turnPage:"), with: nil)
    check(curling.viewControllers?.first === source.pages[1] && source.finished == 1,
          "turning forward shows the next page and tells the delegate")
}

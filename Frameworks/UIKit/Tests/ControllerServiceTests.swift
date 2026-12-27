import Foundation
import UIKit
import UniformTypeIdentifiers

// The system pickers, document controllers, a controller's services and the arrangement controller, checked
// against the system's Mac Catalyst UIKit (macOS 27.0). Members that raise are left out, as Swift cannot catch
// them; the arrangement classes are new in iOS 27.1 and are reached through the runtime, as the reference
// machine runs 27.0.

final class CountingPropertiesController: UIViewController {
    var updates = 0
    var unavailableUpdates = 0
    @available(iOS 26.0, macCatalyst 26.0, *)
    override func updateProperties() {
        super.updateProperties()
        updates += 1
    }
}

final class PreviewDelegate: NSObject, UIViewControllerPreviewingDelegate {
    func previewingContext(_ previewingContext: any UIViewControllerPreviewing, viewControllerForLocation location: CGPoint) -> UIViewController? { nil }
    func previewingContext(_ previewingContext: any UIViewControllerPreviewing, commit viewControllerToCommit: UIViewController) {}
}

final class ImportWatcher: NSObject, UIDocumentBrowserViewControllerDelegate {
    var imported: (URL, URL)?
    func documentBrowser(_ controller: UIDocumentBrowserViewController, didImportDocumentAt sourceURL: URL, toDestinationURL destinationURL: URL) {
        imported = (sourceURL, destinationURL)
    }
}

private func spin(_ seconds: TimeInterval = 0.2) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

func runSystemPickerTests() {
    let picker = UIColorPickerViewController()
    let black = picker.selectedColor
    var red: CGFloat = 1, green: CGFloat = 1, blue: CGFloat = 1, alpha: CGFloat = 0
    black.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    check(red == 0 && green == 0 && blue == 0 && alpha == 1 && picker.supportsAlpha
          && picker.value(forKey: "supportsEyedropper") as? Bool == true && picker.value(forKey: "maximumLinearExposure") as? Double == 1
          && picker.modalPresentationStyle == .formSheet,
          "a color picker picks opaque black, allows transparency and is a form sheet")
    picker.supportsAlpha = false
    picker.selectedColor = UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 0.5)
    check(picker.selectedColor.cgColor.alpha == 0.5, "a set color keeps its alpha")

    let well = UIColorWell(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    check(well.selectedColor == nil && well.supportsAlpha && well.value(forKey: "supportsEyedropper") as? Bool == true && well.value(forKey: "maximumLinearExposure") as? Double == 0
          && well.title == nil, "a color well starts with no color")
    well.selectedColor = .red
    check(well.selectedColor == .red, "it shows the color set")

    let configuration = UIFontPickerViewController.Configuration()
    check(!configuration.includeFaces && !configuration.displayUsingSystemFont && configuration.filteredTraits == []
          && configuration.filteredLanguagesPredicate == nil, "a font configuration filters nothing")
    check(UIFontPickerViewController.Configuration.filterPredicate(forFilteredLanguages: ["en", "ja"])?.predicateFormat == #"ANY {"en", "ja"} IN SELF"#
          && UIFontPickerViewController.Configuration.filterPredicate(forFilteredLanguages: []) == nil,
          "the language test asks for any of the languages, and an empty list gives none")
    configuration.includeFaces = true
    let fonts = UIFontPickerViewController(configuration: configuration)
    check(fonts.configuration !== configuration && fonts.configuration.includeFaces && fonts.selectedFontDescriptor == nil
          && fonts.modalPresentationStyle == .popover, "a font picker keeps its own copy and is a popover")
    check(fonts.configuration.description.hasSuffix("includeFaces: YES; displayUsingSystemFont: NO>"), "the configuration names its choices")

    // The preparation initializer names CloudKit types, so Swift does not import it here; it is called through
    // the runtime.
    typealias Prepare = @convention(c) (AnyObject, Selector, @convention(block) (AnyObject, AnyObject) -> Void) -> UICloudSharingController
    let prepareSelector = NSSelectorFromString("initWithPreparationHandler:")
    let blank = UICloudSharingController.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
    let preparation: @convention(block) (AnyObject, AnyObject) -> Void = { _, _ in }
    let sharing = send(blank, "initWithPreparationHandler:", as: Prepare.self)(blank, prepareSelector, preparation)
    check(sharing.value(forKey: "share") == nil && sharing.availablePermissions == [] && sharing.modalPresentationStyle == UIModalPresentationStyle.overFullScreen,
          "a sharing controller has no share and covers the screen")
    let source = sharing.activityItemSource()
    check(source.activityViewController(UIActivityViewController(activityItems: [], applicationActivities: nil), itemForActivityType: nil) == nil,
          "its item source has nothing to share")

    let restriction = UIActivityViewController.CollaborationModeRestriction(disabledMode: .collaborate)
    check(restriction.disabledMode == .collaborate && restriction.alertTitle == nil && restriction.alertDismissButtonTitle == nil
          && restriction.description.hasSuffix(">: disabledMode:collaborate alertTitle:(null) alertMessage:(null) alertDismissButtonTitle:(null) alertRecoverySuggestionButtonTitle:(null) alertRecoverySuggestionButtonLaunchURL:(null) allowContinueToMode:no"),
          "a plain restriction has no alert")
    let titled = UIActivityViewController.CollaborationModeRestriction(disabledMode: .sendCopy, alertTitle: "t", alertMessage: "m")
    check(titled.alertDismissButtonTitle == "OK", "a titled alert gets an OK button")
    let full = UIActivityViewController.CollaborationModeRestriction(disabledMode: .sendCopy, alertTitle: "t", alertMessage: "m",
                                                                      alertDismissButtonTitle: "d", alertRecoverySuggestionButtonTitle: "s",
                                                                      alertRecoverySuggestionButtonLaunch: URL(string: "https://x")!)
    let copy = full.copy() as! UIActivityViewController.CollaborationModeRestriction
    check(copy !== full && copy.alertRecoverySuggestionButtonTitle == "s", "a copy is another restriction with the same values")
    let archived = try? NSKeyedArchiver.archivedData(withRootObject: full, requiringSecureCoding: true)
    let back = archived.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIActivityViewController.CollaborationModeRestriction.self, from: $0) }
    check(back?.alertTitle == "t" && back?.alertRecoverySuggestionButtonLaunchURL == URL(string: "https://x") && back?.disabledMode == .sendCopy,
          "a restriction survives secure archiving")

    let zoom = UIViewController.Transition.ZoomOptions()
    zoom.dimmingColor = .red
    let zoomCopy = zoom.copy() as! UIViewController.Transition.ZoomOptions
    check(zoomCopy !== zoom && zoomCopy.dimmingColor == .red && zoom.dimmingVisualEffect == nil && zoom.interactiveDismissShouldBegin == nil,
          "zoom options copy into another object")

    let trait: AnyObject = NSClassFromString("UITraitSplitViewControllerLayoutEnvironment")!
    check(trait.value(forKey: "identifier") as? String == "UITraitSplitViewControllerLayoutEnvironment"
          && trait.value(forKey: "name") as? String == "SplitViewControllerLayoutEnvironment"
          && trait.value(forKey: "defaultValue") as? Int == 0 && trait.value(forKey: "affectsColorAppearance") as? Bool == false,
          "the split view layout trait names itself and defaults to none")
}

func runDocumentControllerTests() {
    let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("document-controller-tests-\(getpid())")
    try? FileManager.default.removeItem(at: directory)
    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let file = directory.appendingPathComponent("x.txt")
    try? Data("hi".utf8).write(to: file)

    let browser = UIDocumentBrowserViewController(forOpening: [.plainText])
    check(browser.allowedContentTypes == ["public.plain-text"] && browser.contentTypesForRecentDocuments == [.plainText]
          && browser.allowsDocumentCreation && !browser.allowsPickingMultipleItems && browser.browserUserInterfaceStyle == .white
          && browser.defaultDocumentAspectRatio == 0.75 && browser.customActions.isEmpty
          && browser.additionalLeadingNavigationBarButtonItems.isEmpty && browser.activeDocumentCreationIntent == nil
          && browser.modalPresentationStyle == .formSheet, "a browser has the system's defaults")
    check(UIDocumentBrowserViewController(forOpening: nil).allowedContentTypes == ["public.content"], "no types means any content")
    var revealed: (URL?, Error?)? = nil
    browser.revealDocument(at: file, importIfNeeded: false) { revealed = ($0, $1) }
    spin()
    check(revealed != nil && revealed?.0 == nil && revealed?.1 == nil, "revealing calls back with nothing revealed")
    var renamed: URL?
    browser.renameDocument(at: file, proposedName: "y") { url, _ in renamed = url }
    spin()
    let moved = directory.appendingPathComponent("y.txt")
    check(renamed == moved && FileManager.default.fileExists(atPath: moved.path), "renaming keeps the extension")
    let other = directory.appendingPathComponent("sub")
    try? FileManager.default.createDirectory(at: other, withIntermediateDirectories: true)
    let watcher = ImportWatcher()
    browser.delegate = watcher
    var imported: URL?
    browser.importDocument(at: moved, nextToDocumentAt: other.appendingPathComponent("neighbour.txt"), mode: .copy) { url, _ in imported = url }
    spin()
    check(imported == other.appendingPathComponent("y.txt") && watcher.imported?.1 == imported
          && FileManager.default.fileExists(atPath: moved.path), "importing copies next to the neighbour and tells the delegate")
    let transition = browser.transitionController(forDocumentAt: moved)
    check(transition.loadingProgress == nil && transition.targetView == nil && transition.transitionDuration(using: nil) == 0.5,
          "the opening animation takes half a second")

    let action = UIDocumentBrowserAction(identifier: "id", localizedTitle: "T", availability: .menu) { _ in }
    check(action.identifier == "id" && action.localizedTitle == "T" && action.availability == .menu && action.image == nil
          && action.supportedContentTypes == ["public.item"] && action.supportsMultipleItems, "an action applies to every item")

    let opening = UIDocumentPickerViewController(forOpeningContentTypes: [.plainText])
    check(opening.documentPickerMode == .open && !opening.allowsMultipleSelection && !opening.shouldShowFileExtensions
          && opening.directoryURL == nil && opening.modalPresentationStyle == .overFullScreen, "opening in place is open mode")
    check(UIDocumentPickerViewController(forOpeningContentTypes: [.plainText], asCopy: true).documentPickerMode == .import
          && UIDocumentPickerViewController(forExporting: [moved]).documentPickerMode == .moveToService
          && UIDocumentPickerViewController(forExporting: [moved], asCopy: true).documentPickerMode == .exportToService
          && UIDocumentPickerViewController(documentTypes: ["public.text"], in: .import).documentPickerMode == .import,
          "each initializer gives its mode")

    let provider = UIDocumentPickerExtensionViewController()
    provider.prepareForPresentation(in: .open)
    check(provider.documentPickerMode == .import && provider.originalURL == nil && provider.validTypes == nil
          && provider.documentStorageURL == nil, "a provider controller with no host stays empty")
    let menu = UIDocumentMenuViewController(documentTypes: ["public.text"], in: .import)
    menu.addOption(withTitle: "x", image: nil, order: .first) {}
    check(menu.delegate == nil, "a menu takes options of its own")

    let interaction = UIDocumentInteractionController(url: URL(fileURLWithPath: "/tmp/hello.txt"))
    check(interaction.name == "hello.txt" && interaction.uti == nil && interaction.icons.isEmpty && interaction.annotation == nil,
          "an interaction controller names its file and leaves the type unset")
    interaction.uti = "public.jpeg"
    interaction.url = URL(fileURLWithPath: "/tmp/b.pdf")
    check(interaction.uti == "public.jpeg" && interaction.name == "b.pdf", "a new file renames it and keeps the type")
    let recognizers = interaction.gestureRecognizers
    check(recognizers.count == 2 && recognizers[0] is UITapGestureRecognizer
          && (recognizers[1] as? UILongPressGestureRecognizer)?.minimumPressDuration == 0.5, "a tap previews and a long press shows options")
    check(!interaction.presentPreview(animated: false) && interaction.presentOpenInMenu(from: .zero, in: UIView(), animated: false)
          && interaction.presentOptionsMenu(from: .zero, in: UIView(), animated: false), "previews fail and menus answer yes")

    let document = TextDocument(fileURL: directory.appendingPathComponent("doc.txt"))
    try? Data("hello".utf8).write(to: document.fileURL)
    let shower = UIDocumentViewController(document: document)
    check(shower.document === document && shower.title == nil, "a document controller keeps its document")
    let group = shower.undoRedoItemGroup
    check(group.barButtonItems.count == 2, "it offers undo and redo")
    var opened: Bool?
    shower.openDocument { opened = $0 }
    spin()
    check(opened == true && document.documentState == [] && document.text == "hello", "it opens the document")
    var openedNothing: Bool?
    UIDocumentViewController(document: nil).openDocument { openedNothing = $0 }
    spin()
    check(openedNothing == false, "with no document opening fails")
    let options = shower.launchOptions
    check(options.primaryAction == nil && options.documentTargetView == nil && options.browserViewController.allowedContentTypes.isEmpty
          && !options.browserViewController.allowsDocumentCreation, "launch options start empty")
    let create = UIDocumentViewController.LaunchOptions.createDocumentAction(withIntent: .init("custom"))
    check(create.title == "Create Document" && create.identifier.rawValue == "com.apple.documents.action.create.document.custom",
          "the create action is named for its purpose")

    let properties = UIDocumentProperties(url: moved)
    check(!properties.wantsIconRepresentation
          && properties.dragItemsProvider == nil && properties.activityViewControllerProvider == nil, "properties from a file point at it")

    check(UIManagedDocument.persistentStoreName == "persistentStore", "the store's name is the system's")
    let managed = UIManagedDocument(fileURL: directory.appendingPathComponent("store.doc"))
    let context = managed.value(forKey: "managedObjectContext") as AnyObject
    let parent = context.value(forKey: "parentContext") as AnyObject?
    check(context.value(forKey: "concurrencyType") as? Int == 2 && parent?.value(forKey: "concurrencyType") as? Int == 1
          && managed.persistentStoreType(forFileType: "public.data") == "SQLite", "the context is on the main queue, its parent private")
    var saved: Bool?
    managed.save(to: managed.fileURL, for: .forCreating) { saved = $0 }
    spin(1)
    check(saved == true && FileManager.default.fileExists(atPath: managed.fileURL.appendingPathComponent("StoreContent/persistentStore").path),
          "saving puts the store in the package")
    try? FileManager.default.removeItem(at: directory)
}

/// A focus update context that belongs to no move of focus. A program cannot make one with `init`, which raises as the
/// system's does, so this one is only allocated.
private func focusContextWithoutMove() -> UIFocusUpdateContext { class_createInstance(UIFocusUpdateContext.self, 0) as! UIFocusUpdateContext }

func runControllerServiceTests() {
    let controller = UIViewController()
    check(controller.preferredFocusEnvironments.isEmpty && controller.parentFocusEnvironment == nil && controller.focusGroupIdentifier == nil
          && !controller.restoresFocusAfterTransition && controller.shouldUpdateFocus(in: focusContextWithoutMove()),
          "before its view loads a controller prefers nothing for focus")
    let parent = UIViewController()
    parent.addChild(controller)
    parent.view.addSubview(controller.view)
    check(controller.preferredFocusEnvironments.first as AnyObject? === controller.view && controller.parentFocusEnvironment as AnyObject? === parent.view,
          "with its view loaded it prefers the view, under the parent's view")

    check(controller.keyCommands == nil, "there are no key commands at first")
    let first = UIKeyCommand(input: "a", modifierFlags: [], action: #selector(NSObject.description))
    let second = UIKeyCommand(input: "a", modifierFlags: [], action: #selector(NSObject.description))
    controller.addKeyCommand(first)
    controller.addKeyCommand(second)
    check(controller.keyCommands?.count == 2, "adding appends")
    controller.removeKeyCommand(second)
    controller.addKeyCommand(first)
    controller.addKeyCommand(first)
    controller.removeKeyCommand(first)
    check(controller.keyCommands?.count == 2, "removing takes away one equal command")

    let delegate = PreviewDelegate()
    let source = UIView()
    let previewing = controller.registerForPreviewing(with: delegate, sourceView: source)
    check(previewing.sourceView === source && previewing.delegate === delegate && previewing.sourceRect.isNull
          && previewing.previewingGestureRecognizerForFailureRelationship.view == nil, "previewing gives an inert context")
    check(controller.previewActionItems.isEmpty && controller.extensionContext == nil && controller.searchDisplayController == nil
          && controller.interactionActivityTrackingBaseName == nil, "the other services are empty")

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        let counting = CountingPropertiesController()
        counting.updatePropertiesIfNeeded()
        check(counting.updates == 1, "the first update runs without being asked")
        counting.updatePropertiesIfNeeded()
        counting.setNeedsUpdateProperties()
        counting.updatePropertiesIfNeeded()
        check(counting.updates == 2, "later ones run when asked for")
    }

    let presentation = UIPresentationController(presentedViewController: controller, presenting: nil)
    check(presentation.preferredFocusEnvironments.first as AnyObject? === controller && presentation.shouldUpdateFocus(in: focusContextWithoutMove()),
          "a presentation controller prefers what it presents")

    check(UISearchController(searchResultsController: nil).transitionDuration(using: nil) == 0, "the search controller's own transition takes no time")
    let alert = UIAlertController(title: "t", message: nil, preferredStyle: .alert)
    check(!alert.isSpringLoaded, "an alert is not spring-loaded at first")
    alert.isSpringLoaded = true
    check(alert.isSpringLoaded, "it keeps the setting")
    let action = UIAlertAction(title: "x", style: .default, handler: nil)
    action.accessibilityIdentifier = "ident"
    check(action.accessibilityIdentifier == "ident" && (action.copy() as? UIAlertAction)?.accessibilityIdentifier == nil,
          "an action's identifier is not copied")
}

// Calls an Objective-C method through its implementation, for classes newer than the reference system.
private func send<T>(_ target: AnyObject, _ name: String, as type: T.Type) -> T {
    let selector = NSSelectorFromString(name)
    let implementation = class_getMethodImplementation(object_getClass(target), selector)!
    return unsafeBitCast(implementation, to: type)
}

func runArrangementTests() {
    typealias SetController = @convention(c) (AnyObject, Selector, AnyObject?, Int) -> Void
    typealias ControllerFor = @convention(c) (AnyObject, Selector, Int) -> AnyObject?
    typealias PlacementFor = @convention(c) (AnyObject, Selector, AnyObject) -> Int
    typealias Make = @convention(c) (AnyObject, Selector) -> AnyObject
    typealias Update = @convention(c) (AnyObject, Selector, AnyObject) -> Void

    guard let containerClass = NSClassFromString("UIArrangementViewController") as? UIViewController.Type,
          let splitClass = NSClassFromString("UISplitArrangement"), let overlayClass = NSClassFromString("UIOverlayArrangement") else {
        check(false, "the arrangement classes exist")
        return
    }
    let container = containerClass.init(nibName: nil, bundle: nil)
    let primary = UIViewController(), secondary = UIViewController()
    send(container, "setViewController:forPlacement:", as: SetController.self)(container, NSSelectorFromString("setViewController:forPlacement:"), primary, 1)
    send(container, "setViewController:forPlacement:", as: SetController.self)(container, NSSelectorFromString("setViewController:forPlacement:"), secondary, 2)
    let controllerFor = send(container, "viewControllerForPlacement:", as: ControllerFor.self)
    let placementFor = send(container, "placementForViewController:", as: PlacementFor.self)
    check(controllerFor(container, NSSelectorFromString("viewControllerForPlacement:"), 1) === primary
          && placementFor(container, NSSelectorFromString("placementForViewController:"), secondary) == 2
          && placementFor(container, NSSelectorFromString("placementForViewController:"), UIViewController()) == 0
          && container.children.count == 2 && primary.value(forKey: "arrangementViewController") as AnyObject? === container,
          "an arrangement keeps a child in each place")
    container.view.frame = CGRect(x: 0, y: 0, width: 400, height: 300)
    container.view.layoutIfNeeded()
    check(primary.view.frame == CGRect(x: 0, y: 0, width: 200, height: 300) && secondary.view.frame == CGRect(x: 200, y: 0, width: 200, height: 300),
          "a split arrangement shares the width")
    let overlay = send(overlayClass, "overlayArrangement", as: Make.self)(overlayClass, NSSelectorFromString("overlayArrangement"))
    send(container, "updateArrangement:", as: Update.self)(container, NSSelectorFromString("updateArrangement:"), overlay)
    check(primary.view.frame == container.view.bounds && secondary.view.frame == container.view.bounds, "an overlay gives each place the whole container")
    let state = send(container, "stateForPlacement:", as: ControllerFor.self)(container, NSSelectorFromString("stateForPlacement:"), 2)
    check(state?.value(forKey: "zIndex") as? Int == 1 && state?.value(forKey: "hidden") as? Bool == false, "the secondary place is in front")
    let split = send(splitClass, "splitArrangement", as: Make.self)(splitClass, NSSelectorFromString("splitArrangement"))
    check(split.value(forKey: "axes") as? Int == 1, "a split arrangement divides horizontally")
}

/// Document properties' link metadata. Reading it loads Link Presentation, which brings the system's own UIKit
/// into the process, so this runs after every other test.
func runDocumentMetadataTests() {
    let file = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("document-metadata-\(getpid()).txt")
    let properties = UIDocumentProperties(url: file)
    check(((properties.value(forKey: "metadata") as AnyObject?)?.value(forKey: "originalURL") as? URL) == file,
          "properties from a file point at it")
}

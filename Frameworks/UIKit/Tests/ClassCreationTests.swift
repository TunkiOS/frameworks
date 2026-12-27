import Foundation
import UIKit

// What a program gets when it makes each class of UIKit with nothing, and when it copies and archives what it made.
//
// The table was recorded from the system's UIKit on Mac Catalyst 27.0 by sending `init`, `copy` and, through a keyed
// archiver and unarchiver without secure coding, by archiving a new object, for each class in a process of its own. The
// test does the same with the UIKit built here, each class in a child process, since most of what is looked for is an
// exception or the end of the program.

/// A class to a line: its name, how `init` ends, and then, where it makes an object, how a copy and an archive of the
/// object end.
///
/// - `ok`: an object. `nil`: none. `-`: the class does not conform to NSCopying or NSCoding. `unwritten`: the archiver
///   gives no data.
/// - A name of an exception: it is raised. `signal_5` and the like: the program is stopped.
/// - `absent`: Mac Catalyst 27.0 has no class of the name.
let classCreationTable = """
NSDataAsset NSInvalidArgumentException
NSDiffableDataSourceSectionSnapshot ok ok -
NSDiffableDataSourceSectionTransaction ok - -
NSDiffableDataSourceTransaction ok - -
NSLayoutManager ok - ok
NSTextContainer ok - ok
NSTextContentManager ok - ok
NSTextContentStorage ok - ok
NSTextElement ok - -
NSTextLayoutFragment nil
NSTextLayoutManager ok - ok
NSTextLineFragment ok - ok
NSTextListElement ok - -
NSTextParagraph ok - -
NSTextRange ok - -
NSTextSelectionNavigation ok - -
NSTextSelection ok - ok
NSTextStorage ok ok ok
NSTextViewportLayoutController ok - -
NSUIViewToolbarItem NSInternalInconsistencyException
UIAcceleration ok - -
UIAccelerometer ok - -
UIAccessibilityCustomAction NSInvalidArgumentException
UIAccessibilityCustomRotorItemResult ok - -
UIAccessibilityCustomRotorSearchPredicate ok - -
UIAccessibilityCustomRotor ok - -
UIAccessibilityElement ok - -
UIAccessibilityLocationDescriptor ok - -
UIActionSheet ok - ok
UIAction ok ok ok
UIActivityCollaborationModeRestriction ok ok ok
UIActivityIndicatorView ok - ok
UIActivityItemProvider ok - -
UIActivityItemsConfiguration ok - -
UIActivityViewController ok - ok
UIActivity ok - -
UIAlertAction ok ok -
UIAlertController ok - ok
UIAlertView ok - ok
UIApplicationShortcutIcon ok ok -
UIApplicationShortcutItem NSInvalidArgumentException
UIApplication NSInternalInconsistencyException
UIArrangementViewController absent
UIArrangementViewState absent
UIArrangement absent
UIAttachmentBehavior NSInvalidArgumentException
UIBackgroundConfiguration ok ok ok
UIBackgroundExtensionView ok - signal_5
UIBandSelectionInteraction ok - -
UIBarAppearance ok ok ok
UIBarButtonItemAppearance ok ok ok
UIBarButtonItemBadge ok ok ok
UIBarButtonItemGroup ok - ok
UIBarButtonItemStateAppearance NSInvalidArgumentException
UIBarButtonItem ok - ok
UIBarItem ok - ok
UIBarMinimization ok ok ok
UIBezierPath ok ok ok
UIBlurEffect ok ok ok
UIButtonConfiguration ok ok ok
UIButton ok - ok
UICalendarSelectionMultiDate ok - -
UICalendarSelectionSingleDate ok - -
UICalendarSelectionWeekOfYear ok - -
UICalendarSelection ok - -
UICalendarViewDecoration ok - -
UICalendarView ok - ok
UICanvasFeedbackGenerator ok - -
UICellAccessoryCheckmark ok ok ok
UICellAccessoryCustomView ok ok nil
UICellAccessoryDelete ok ok ok
UICellAccessoryDetail ok ok ok
UICellAccessoryDisclosureIndicator ok ok ok
UICellAccessoryInsert ok ok ok
UICellAccessoryLabel ok ok nil
UICellAccessoryMultiselect ok ok ok
UICellAccessoryOutlineDisclosure ok ok ok
UICellAccessoryPopUpMenu ok ok nil
UICellAccessoryReorder ok ok ok
UICellAccessory ok ok ok
UICellConfigurationState ok NSInternalInconsistencyException nil
UICloudSharingController ok - ok
UICollectionLayoutListConfiguration NSInvalidArgumentException
UICollectionReusableView ok - ok
UICollectionViewCellRegistration ok - -
UICollectionViewCell ok - ok
UICollectionViewCompositionalLayoutConfiguration ok ok -
UICollectionViewCompositionalLayout ok - ok
UICollectionViewController ok - ok
UICollectionViewDiffableDataSourceReorderingHandlers ok ok -
UICollectionViewDiffableDataSourceSectionSnapshotHandlers ok ok -
UICollectionViewDiffableDataSource ok - -
UICollectionViewDropPlaceholder ok - -
UICollectionViewDropProposal NSInternalInconsistencyException
UICollectionViewFlowLayoutInvalidationContext ok - -
UICollectionViewFlowLayout ok - ok
UICollectionViewFocusUpdateContext NSInternalInconsistencyException
UICollectionViewLayoutAttributes ok ok -
UICollectionViewLayoutInvalidationContext ok - -
UICollectionViewLayout ok - ok
UICollectionViewListCell ok - ok
UICollectionViewPlaceholder ok - -
UICollectionViewSupplementaryRegistration ok - -
UICollectionViewTransitionLayout NSInternalInconsistencyException
UICollectionViewUpdateItem ok ok -
UICollectionView NSInvalidArgumentException
UICollisionBehavior ok - -
UIColorEffect ok ok ok
UIColorPickerViewController ok - ok
UIColorWell ok - ok
UIColor ok NSInvalidArgumentException unwritten
UICommandAlternate ok ok ok
UICommand ok ok ok
UIContentUnavailableButtonProperties ok ok ok
UIContentUnavailableConfigurationState ok NSInternalInconsistencyException nil
UIContentUnavailableConfiguration ok ok ok
UIContentUnavailableImageProperties ok ok ok
UIContentUnavailableTextProperties ok ok ok
UIContentUnavailableView ok - nil
UIContextMenuConfiguration ok - -
UIContextMenuInteraction ok - -
UIContextMenuSystem ok - -
UIContextualAction ok - -
UIControl ok - ok
UIConversationContext ok - -
UIConversationEntry ok - -
UICornerConfiguration ok ok NSInvalidUnarchiveOperationException
UICornerRadius ok ok ok
UICubicTimingParameters ok ok ok
UIDatePicker ok - ok
UIDeferredMenuElementProvider ok - -
UIDeferredMenuElement ok ok ok
UIDevice ok - -
UIDictationPhrase ok - ok
UIDocumentBrowserAction ok ok ok
UIDocumentBrowserTransitionController signal_11
UIDocumentBrowserViewController ok - ok
UIDocumentInteractionController ok - -
UIDocumentMenuViewController NSInvalidArgumentException
UIDocumentPickerExtensionViewController ok - ok
UIDocumentPickerViewController NSInvalidArgumentException
UIDocumentProperties ok - -
UIDocumentViewControllerLaunchOptions ok - -
UIDocumentViewController ok - ok
UIDocument NSInternalInconsistencyException
UIDragInteraction ok - -
UIDragItem ok - -
UIDragPreviewParameters ok ok -
UIDragPreviewTarget NSInternalInconsistencyException
UIDragPreview ok ok -
UIDropInteraction ok - -
UIDropProposal NSInternalInconsistencyException
UIDynamicAnimator ok - -
UIDynamicBehavior ok - -
UIDynamicItemBehavior ok - -
UIDynamicItemGroup ok - -
UIEditMenuConfiguration ok - -
UIEditMenuInteraction ok - -
UIEventAttributionView ok - ok
UIEventAttribution ok ok -
UIEvent ok - -
UIFeedbackGenerator ok - -
UIFieldBehavior Invalid initialization
UIFindInteraction ok - -
UIFindSession ok - -
UIFocusAnimationCoordinator ok - -
UIFocusDebugger ok - -
UIFocusEffect ok ok -
UIFocusGuide ok - ok
UIFocusHaloEffect ok ok -
UIFocusMovementHint ok ok -
UIFocusSystem NSInternalInconsistencyException
UIFocusUpdateContext NSInternalInconsistencyException
UIFontDescriptor ok ok ok
UIFontMetrics NSInvalidArgumentException
UIFontPickerViewControllerConfiguration ok ok ok
UIFontPickerViewController ok - ok
UIFont ok ok signal_11
UIGestureRecognizer ok - ok
UIGlassContainerEffect ok ok ok
UIGlassEffect ok ok ok
UIGraphicsImageRendererContext ok - -
UIGraphicsImageRendererFormat ok ok -
UIGraphicsImageRenderer ok - -
UIGraphicsPDFRendererContext ok - -
UIGraphicsPDFRendererFormat ok ok -
UIGraphicsPDFRenderer ok - -
UIGraphicsRendererContext ok - -
UIGraphicsRendererFormat ok ok -
UIGraphicsRenderer ok - -
UIGravityBehavior ok - -
UIHingeInteractionUpdate absent
UIHingeInteraction absent
UIHinge absent
UIHoverAutomaticEffect ok ok -
UIHoverGestureRecognizer ok - ok
UIHoverHighlightEffect ok ok -
UIHoverLiftEffect ok ok -
UIHoverStyle ok ok -
UIImageAsset ok - ok
UIImageConfiguration ok ok ok
UIImagePickerController ok - ok
UIImageReaderConfiguration ok ok -
UIImageReader ok - -
UIImageSymbolConfiguration ok ok ok
UIImageView ok - ok
UIImage ok ok ok
UIImpactFeedbackGenerator ok - -
UIIndirectScribbleInteraction ok - -
UIInputSuggestion ok - -
UIInputViewController ok - ok
UIInputView ok - ok
UIInterpolatingMotionEffect ok nil nil
UIKeyCommand ok ok ok
UIKeyboardLayoutGuide ok - ok
UIKey ok ok ok
UIKitAppearanceProxy absent
UIKitCloudSharingItemSource absent
UIKitDeclaredWeakBox absent
UIKitInertPreviewingContext absent
UILabel ok - ok
UILargeContentViewerInteraction ok - -
UILayoutGuide ok - ok
UILexiconEntry ok ok -
UILexicon ok ok -
UIListContentConfiguration ok ok ok
UIListContentImageProperties ok ok ok
UIListContentTextProperties ok ok ok
UIListContentView ok - nil
UIListSeparatorConfiguration ok ok ok
UILocalNotification ok ok ok
UILocalizedIndexedCollation ok - -
UILongPressGestureRecognizer ok - ok
UIMailConversationContext ok - -
UIMailConversationEntry ok - -
UIMainMenuSystemConfiguration ok ok -
UIMainMenuSystem ok - -
UIManagedDocument NSInternalInconsistencyException
UIMarkupTextPrintFormatter ok ok -
UIMenuController ok - -
UIMenuDisplayPreferences ok ok ok
UIMenuElement ok ok ok
UIMenuItem ok - -
UIMenuSystemFindElementGroupConfiguration ok ok -
UIMenuSystem ok - -
UIMenu ok ok ok
UIMessageConversationContext ok - -
UIMessageConversationEntry ok - -
UIMotionEffectGroup ok nil nil
UIMotionEffect ok nil nil
UIMutableApplicationShortcutItem NSInvalidArgumentException
UIMutableUserNotificationAction ok ok ok
UIMutableUserNotificationCategory ok ok ok
UINavigationBarAppearance ok ok ok
UINavigationBar ok - ok
UINavigationController ok - ok
UINavigationItem ok - ok
UINib ok - -
UINotificationFeedbackGenerator ok - -
UIOpenURLContext ok - -
UIOverlayArrangementViewProperties absent
UIOverlayArrangement absent
UIPageControlProgress ok - -
UIPageControlTimerProgress ok - -
UIPageControl ok - ok
UIPageViewController ok - ok
UIPanGestureRecognizer ok - ok
UIPasteConfiguration ok ok ok
UIPasteControlConfiguration ok - ok
UIPasteControl ok - ok
UIPasteboard ok - -
UIPencilHoverPose signal_5
UIPencilInteractionSqueeze signal_5
UIPencilInteractionTap signal_5
UIPencilInteraction ok - -
UIPercentDrivenInteractiveTransition ok - -
UIPhotoSearchSuggestion ok - -
UIPickerView ok - ok
UIPinchGestureRecognizer ok - ok
UIPointerAccessory ok ok -
UIPointerEffect ok ok -
UIPointerHighlightEffect ok ok -
UIPointerHoverEffect ok ok -
UIPointerInteraction ok - -
UIPointerLiftEffect ok ok -
UIPointerLockState ok - -
UIPointerRegionRequest ok - -
UIPointerRegion ok ok -
UIPointerShape ok ok -
UIPointerStyle ok ok -
UIPopoverBackgroundView ok - ok
UIPopoverController NSGenericException
UIPopoverPresentationController NSGenericException
UIPresentationController NSInvalidArgumentException
UIPressesEvent ok - -
UIPress ok - -
UIPreviewActionGroup ok ok -
UIPreviewAction ok ok -
UIPreviewInteraction ok - -
UIPreviewParameters ok ok -
UIPreviewTarget NSInternalInconsistencyException
UIPrintFormatter ok ok -
UIPrintInfo NSGenericException
UIPrintInteractionController ok - -
UIPrintPageRenderer ok - -
UIPrintPaper ok - -
UIPrintServiceExtension ok - -
UIPrinterDestination ok - nil
UIPrinterPickerController ok - -
UIPrinter NSGenericException
UIProgressView ok - ok
UIPushBehavior ok - -
UIReferenceLibraryViewController NSInvalidArgumentException
UIRefreshControl ok - ok
UIRegion ok ok ok
UIResolvedShape ok ok -
UIResponder ok - -
UIRotationGestureRecognizer ok - ok
UISceneAccessoryRegistration signal_5
UISceneAccessory ok - -
UISceneActivationConditions ok ok ok
UISceneActivationRequestOptions ok ok -
UISceneClosureConfirmation ok ok ok
UISceneConfiguration ok ok ok
UISceneConnectionOptions ok - -
UISceneDestructionCondition ok ok ok
UISceneDestructionRequestOptions ok - -
UISceneOpenExternalURLOptions ok - -
UISceneOpenURLOptions ok - -
UISceneSessionActivationRequest ok ok -
UISceneSession ok - ok
UISceneSizeRestrictions ok - -
UISceneSystemProtectionManager ok - -
UISceneWindowingBehaviors ok - -
UISceneWindowingControlStyle signal_5
UIScene ok - -
UIScreenEdgePanGestureRecognizer ok - ok
UIScreenMode ok - -
UIScreenshotService ok - -
UIScreen signal_5
UIScribbleInteraction ok - -
UIScrollEdgeEffectStyle ok - -
UIScrollEdgeEffect ok - -
UIScrollEdgeElementContainerInteraction ok - -
UIScrollView ok - ok
UISearchBar ok - ok
UISearchContainerViewController ok - ok
UISearchController ok - ok
UISearchDisplayController NSGenericException
UISearchSuggestionItem ok - -
UISearchTab ok - -
UISearchTextField ok - ok
UISearchToken ok - -
UISegmentedControl ok - ok
UISelectionFeedbackGenerator ok - -
UIShadowProperties ok ok ok
UIShapeResolutionContext ok - -
UIShape ok ok -
UISheetPresentationControllerDetent ok - unwritten
UISheetPresentationController NSInvalidArgumentException
UISimpleTextPrintFormatter ok ok -
UISliderTick signal_5
UISliderTrackConfiguration signal_5
UISlider ok - ok
UISmartReplySuggestion ok - -
UISnapBehavior NSInvalidArgumentException
UISplitArrangementDimensionRange absent
UISplitArrangementDimension absent
UISplitArrangementViewProperties absent
UISplitArrangement absent
UISplitViewController ok - ok
UISpringLoadedInteraction ok - -
UISpringTimingParameters ok ok ok
UIStackView ok - ok
UIStandardTextCursorView ok - ok
UIStatusBarManager ok - -
UIStepper ok - ok
UIStoryboardPopoverSegue NSInvalidArgumentException
UIStoryboardSegue NSInvalidArgumentException
UIStoryboardUnwindSegueSource signal_11
UIStoryboard ok - -
UISwipeActionsConfiguration ok - -
UISwipeGestureRecognizer ok - ok
UISwitch ok - ok
UISymbolContentTransition ok ok ok
UISymbolEffectCompletionContext ok - -
UITabAccessory ok - -
UITabBarAppearance ok ok ok
UITabBarControllerSidebar ok - -
UITabBarController ok - ok
UITabBarItemAppearance ok ok ok
UITabBarItemStateAppearance NSInvalidArgumentException
UITabBarItem ok - ok
UITabBar ok - ok
UITabGroup ok - -
UITabSidebarItemRequest ok - -
UITabSidebarItem ok ok -
UITabSidebarScrollTarget ok - -
UITableViewCell ok - ok
UITableViewController ok - ok
UITableViewDiffableDataSource ok - -
UITableViewDropPlaceholder ok - -
UITableViewDropProposal NSInternalInconsistencyException
UITableViewFocusUpdateContext NSInternalInconsistencyException
UITableViewHeaderFooterView ok - ok
UITableViewPlaceholder ok - -
UITableViewRowAction ok ok -
UITableView ok - ok
UITab ok - -
UITapGestureRecognizer ok - ok
UITargetedDragPreview NSInternalInconsistencyException
UITargetedPreview NSInternalInconsistencyException
UITextChecker ok - -
UITextCursorDropPositionAnimator ok - -
UITextDragPreviewRenderer ok - -
UITextDropProposal NSInternalInconsistencyException
UITextField ok - ok
UITextFormattingCoordinator ok - -
UITextFormattingViewControllerChangeValue ok ok ok
UITextFormattingViewControllerComponentGroup ok ok ok
UITextFormattingViewControllerComponent ok ok ok
UITextFormattingViewControllerConfiguration ok ok ok
UITextFormattingViewControllerFormattingDescriptor ok ok ok
UITextFormattingViewControllerFormattingStyle ok ok ok
UITextFormattingViewController ok - ok
UITextInputAssistantItem ok - -
UITextInputContext ok - -
UITextInputMode ok - nil
UITextInputPasswordRules ok ok ok
UITextInputStringTokenizer ok - -
UITextInteraction ok - -
UITextItemMenuConfiguration ok - -
UITextItemMenuPreview ok - -
UITextItem ok - -
UITextLoupeSession ok - -
UITextPlaceholder ok - -
UITextPosition ok - -
UITextRange ok - -
UITextSearchOptions ok - -
UITextSearchingFindSession ok - -
UITextSelectionDisplayInteraction ok - -
UITextSelectionRect ok - -
UITextView ok - ok
UITitlebar ok - -
UIToolTipConfiguration ok - -
UIToolTipInteraction ok - -
UIToolbarAppearance ok ok ok
UIToolbar ok - ok
UITouch ok - -
UITrackingLayoutGuide ok - ok
UITraitAccessibilityContrast ok - -
UITraitActiveAppearance ok - -
UITraitCollection ok ok ok
UITraitDisplayGamut ok - -
UITraitDisplayScale ok - -
UITraitForceTouchCapability ok - -
UITraitHDRHeadroomUsageLimit ok - -
UITraitHorizontalSizeClass ok - -
UITraitImageDynamicRange ok - -
UITraitLayoutDirection ok - -
UITraitLegibilityWeight ok - -
UITraitListEnvironment ok - -
UITraitNavigationTitleAlignment absent
UITraitPreferredContentSizeCategory ok - -
UITraitResolvesNaturalAlignmentWithBaseWritingDirection ok - -
UITraitSceneCaptureState ok - -
UITraitSplitViewControllerLayoutEnvironment ok - -
UITraitSystemPrefersReducedResourceUsage ok - -
UITraitTabAccessoryEnvironment ok - -
UITraitToolbarItemPresentationSize ok - -
UITraitTypesettingLanguage ok - -
UITraitUserInterfaceIdiom ok - -
UITraitUserInterfaceLevel ok - -
UITraitUserInterfaceStyle ok - -
UITraitVerticalSizeClass ok - -
UIUpdateActionPhase ok - -
UIUpdateInfo ok - -
UIUpdateLink ok - -
UIUserNotificationAction ok ok ok
UIUserNotificationCategory ok ok ok
UIUserNotificationSettings ok ok ok
UIVibrancyEffect ok ok ok
UIVideoEditorController ok - ok
UIViewConfigurationState ok NSInternalInconsistencyException nil
UIViewControllerTransition ok - -
UIViewController ok - ok
UIViewLayoutRegion signal_5
UIViewPrintFormatter ok ok -
UIViewPropertyAnimator ok ok -
UIViewReservedRegionIdentifier absent
UIViewReservedRegionKind absent
UIViewReservedRegion absent
UIView ok - ok
UIVisualEffectView ok - ok
UIVisualEffect ok ok ok
UIWebView ok - ok
UIWindowSceneActivationAction ok ok NSInternalInconsistencyException
UIWindowSceneActivationConfiguration ok ok -
UIWindowSceneActivationInteraction ok - -
UIWindowSceneActivationRequestOptions ok ok -
UIWindowSceneDestructionRequestOptions ok - -
UIWindowSceneDragInteraction ok - -
UIWindowSceneGeometryPreferencesIOS ok - -
UIWindowSceneGeometryPreferencesMac ok - -
UIWindowSceneGeometryPreferences ok - -
UIWindowSceneGeometry ok ok -
UIWindowScenePlacement ok ok -
UIWindowSceneProminentPlacement ok ok -
UIWindowSceneStandardPlacement ok ok -
UIWindowScene ok - -
UIWindow NSInternalInconsistencyException
UIWritingToolsCoordinatorAnimationParameters ok - -
UIWritingToolsCoordinatorContext ok - -
UIWritingToolsCoordinator ok - -
UIZoomTransitionAlignmentRectContext ok - -
UIZoomTransitionInteractionContext ok - -
UIZoomTransitionOptions ok ok -
UIZoomTransitionSourceViewProviderContext ok - -
"""

/// Classes of TextKit 2 that stop the program where the system makes one of no text, here and in this repository's
/// AppKit. They aren't checked.
let uncheckedTextKitClasses: Set<String> = [
    "NSTextElement",
    "NSTextLayoutFragment",
    "NSTextLineFragment",
    "NSTextListElement",
    "NSTextParagraph",
    "NSTextRange",
    "NSTextSelection",
    "NSTextSelectionNavigation",
    "NSTextViewportLayoutController",
]

/// Classes that end otherwise here on purpose, with how they end. The system stops the program where these are made
/// with nothing (a font, where it is read back), by a fault of its own rather than by an exception that says why; no program can rely on that, and
/// making one here does no harm. A corner configuration, which the system reads from a secure archive only, is read
/// from any.
///
/// Mac Catalyst has no motion effects, so its copies and archives of one are nil; here they are what iOS documents. A
/// background extension view is read from an archive, where the system stops the program. The system refuses a window
/// only in a program with no application. A sheet's detent has no NSCoding, where the system's says it has and gives
/// no data.
let deliberateEndings: [String: String] = [
    "UIBackgroundExtensionView": "ok - ok",
    "UICornerConfiguration": "ok ok ok",
    "UIDocumentBrowserTransitionController": "ok - -",
    "UIFont": "ok ok ok",
    "UIInterpolatingMotionEffect": "ok ok ok",
    "UIMotionEffect": "ok ok ok",
    "UIMotionEffectGroup": "ok ok ok",
    "UISceneAccessoryRegistration": "ok - -",
    "UISceneWindowingControlStyle": "ok - -",
    "UIScreen": "ok - -",
    "UISheetPresentationControllerDetent": "ok - -",
    "UIStoryboardUnwindSegueSource": "ok - -",
    "UIViewLayoutRegion": "ok - -",
    "UIWindow": "ok - ok",
]

/// Where a child process says how a step ended.
nonisolated(unsafe) private var endingsOutput: Int32 = -1

/// Writes the end of a step from the child process, without the allocations a stopped program may not do.
private func sayEnding(_ text: StaticString) { _ = write(endingsOutput, text.utf8Start, text.utf8CodeUnitCount) }

/// Runs a step in a child process and answers what it wrote.
private func endings(_ work: () -> Void) -> String {
    typealias Fork = @convention(c) () -> pid_t
    var ends: [Int32] = [0, 0]
    guard pipe(&ends) == 0 else { return "no pipe" }
    let child = unsafeBitCast(dlsym(UnsafeMutableRawPointer(bitPattern: -2), "fork"), to: Fork.self)()
    if child == 0 {
        endingsOutput = ends[1]
        dup2(open("/dev/null", O_WRONLY), STDERR_FILENO)
        NSSetUncaughtExceptionHandler { exception in
            let name = exception.name.rawValue
            _ = name.withCString { write(endingsOutput, $0, strlen($0)) }
            _exit(0)
        }
        signal(SIGTRAP) { _ in sayEnding("signal_5"); _exit(0) }
        signal(SIGILL) { _ in sayEnding("signal_4"); _exit(0) }
        signal(SIGABRT) { _ in sayEnding("signal_6"); _exit(0) }
        signal(SIGSEGV) { _ in sayEnding("signal_11"); _exit(0) }
        signal(SIGBUS) { _ in sayEnding("signal_10"); _exit(0) }
        signal(SIGALRM) { _ in sayEnding("no_end"); _exit(0) }
        alarm(10)
        work()
        _exit(0)
    }
    close(ends[1])
    var bytes: [UInt8] = [], buffer = [UInt8](repeating: 0, count: 256)
    while case let count = read(ends[0], &buffer, buffer.count), count > 0 { bytes += buffer[..<count] }
    close(ends[0])
    var status: Int32 = 0
    waitpid(child, &status, 0)
    return String(decoding: bytes, as: UTF8.self)
}

/// How making, copying and archiving an object of the class end, in the words of the table.
private func endings(ofMaking name: String) -> String {
    guard let type = exportedClass(name) as? NSObject.Type else { return "absent" }
    func make() -> NSObject? { type.perform(NSSelectorFromString("new"))?.takeRetainedValue() as? NSObject }
    func copy(_ object: NSObject) {
        guard object.conforms(to: NSCopying.self) else { return sayEnding("-") }
        sayEnding(object.perform(NSSelectorFromString("copy")) == nil ? "nil" : "ok")
    }
    func archive(_ object: NSObject) {
        guard object.conforms(to: NSCoding.self) else { return sayEnding("-") }
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
              let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return sayEnding("unwritten") }
        reader.requiresSecureCoding = false
        sayEnding(reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) == nil ? "nil" : "ok")
    }
    let made = endings {
        guard let object = make() else { return sayEnding("nil") }
        sayEnding("ok ")
        copy(object)
        sayEnding(" ")
        archive(object)
    }
    // A copy that raises ends the child, so the archive is made in another.
    guard made.hasPrefix("ok "), made.split(separator: " ").count == 2 else { return made }
    return made + " " + endings { if let object = make() { archive(object) } }
}

/// The UIKit built here, for finding its classes: AppKit, which is in a Mac Catalyst program too, has some of the same
/// names.
nonisolated(unsafe) private let builtUIKit = class_getImageName(UIView.self).flatMap { dlopen($0, RTLD_NOLOAD | RTLD_NOW) }

/// The class of the name that the UIKit built here exports, itself or from what it is built over.
private func exportedClass(_ name: String) -> AnyClass? {
    guard let symbol = dlsym(builtUIKit, "OBJC_CLASS_$_" + name) else { return nil }
    return unsafeBitCast(symbol, to: AnyClass.self)
}

/// The names of the classes in the UIKit built here that it exports.
private func exportedClassNames() -> [String] {
    var count: UInt32 = 0
    guard let image = class_getImageName(UIView.self), let names = objc_copyClassNamesForImage(image, &count) else { return [] }
    defer { free(names) }
    return (0..<Int(count)).map { String(cString: names[$0]) }.filter { exportedClass($0) != nil }
}

/// The argument that has the test program make the classes, and nothing else.
let classCreationArgument = "--class-creation"

/// Runs the program again to make the classes: a child process of one that has drawn text and opened windows is
/// stopped when it does so too.
func runClassCreationTests() {
    guard let program = CommandLine.arguments.first else { return check(false, "the program has a name") }
    fflush(stdout)
    var child: pid_t = 0
    var argv = [strdup(program), strdup(classCreationArgument), nil]
    defer { argv.forEach { free($0) } }
    guard posix_spawn(&child, program, nil, nil, &argv, environ) == 0 else { return check(false, "the program runs itself again") }
    var status: Int32 = 0
    waitpid(child, &status, 0)
    check(status == 0, "every class is made, copied and archived as the table says")
}

/// Makes each class of the table, in the program run again.
func makeRecordedClasses() {
    var recorded: [String: String] = [:]
    for line in classCreationTable.split(separator: "\n") {
        let parts = line.split(separator: " ", maxSplits: 1).map(String.init)
        recorded[parts[0]] = parts[1]
    }
    // The project's own classes that are exported are not a program's to make.
    let missing = exportedClassNames().filter { recorded[$0] == nil && !$0.hasPrefix("_") }
    check(missing.isEmpty, "every exported class is in the table of what making one does; not there: \(missing.sorted())")
    check(uncheckedTextKitClasses.isSubset(of: recorded.keys), "the classes that aren't checked are in the table")
    for (name, ending) in recorded.sorted(by: { $0.key < $1.key }) where ending != "absent" && !uncheckedTextKitClasses.contains(name) {
        let expected = deliberateEndings[name] ?? ending
        let found = endings(ofMaking: name)
        check(found == expected, "\(name)'s init, copy and archive end in: \(expected) (here: \(found))")
    }
}

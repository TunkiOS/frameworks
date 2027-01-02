# UIKit

UIKit as a framework of its own: the Objective-C interface is the headers in
`include/UIKit/`, written for this project from Apple's public documentation, and
every class behind them is Swift, declared with `@objc @implementation`. A
program built against the SDK sees plain Objective-C classes, so it can
subclass them from Objective-C or Swift, generic Swift subclasses included
(`Tests/ResponderTests.swift` checks that).

Build and test, on a Mac with Xcode:

    Scripts/build-implemented-framework.sh UIKit <output directory>
    Scripts/test-implemented-framework.sh UIKit

`FRAMEWORK_TARGET` picks the target: Mac Catalyst (`arm64-apple-ios18.0-macabi`,
or `x86_64-` for Intel) by default, which Mac Catalyst programs, Darwin
loaders and Tunki OS share; `arm64-apple-macos15.0` and the iOS and
simulator triples work too.

The test script builds for the architecture it runs as. Intel Mac Catalyst
numbers `NSTextAlignment` and `UIImageResizingMode` differently, and the tests
of that numbering compile only there, so on an Apple silicon Mac run the
tests once more under Rosetta before changing either enum or what archives
them:

    arch -x86_64 Scripts/test-implemented-framework.sh UIKit

`FRAMEWORK_TEST_TARGET` does the same without running the compiler under
Rosetta, and reaches the other targets:

    FRAMEWORK_TEST_TARGET=x86_64-apple-ios18.0-macabi Scripts/test-implemented-framework.sh UIKit
    FRAMEWORK_TEST_TARGET=arm64-apple-ios18.0 Scripts/test-implemented-framework.sh UIKit
    FRAMEWORK_TEST_TARGET=arm64-apple-ios18.0 Scripts/test-uikit-headers.sh
    Scripts/test-uikit-abi.sh arm64-apple-ios18.0

- **Intel Mac Catalyst** runs the whole test program and the header programs.
  One expectation differs there and is written for both: Objective-C's `BOOL`
  is a `signed char`, so a method's type encoding and a property's attributes
  have `c` where arm64 has `B` (`Tests/UnsignedIntegerTests.swift`,
  `Tests/PropertyAttributeTests.swift`), as the system's UIKit reports under
  Rosetta.
- **iOS** (`arm64-apple-ios18.0`) is compiled and linked, not run: an iOS
  program does not start on a Mac (the system stops it as it is launched).
  The test program and the header programs are built against the framework,
  the Swift header tests compare the compiler's diagnostics with the ones the
  SDK's UIKit gives, and the Swift 6 files are type-checked.
- **The iOS simulator** runs the same test program and header programs, where
  an iOS simulator runtime is installed:

      Scripts/test-uikit-ios-simulator.sh [arm64|x86_64 ...]

  It builds for `<arch>-apple-ios18.0-simulator` (the Mac's architecture
  unless told), uses a booted iOS device or creates and boots one for the
  newest runtime, and starts each program with `xcrun simctl spawn`, giving
  the simulator's loader the build directory as `DYLD_FRAMEWORK_PATH`
  (`simctl` hands a variable named `SIMCTL_CHILD_…` to the program without
  the prefix). So every library that asks for UIKit, QuartzCore,
  CoreLocation or CoreMotion by name gets the one built here.
  `Tests/LoadedImageTests.swift` fails the program unless `UIView` comes
  from the `UIKit.framework` beside it and no second UIKit or UIKitCore is
  loaded with it. It checks that as the program starts and again after every
  test but the last, on Mac Catalyst too. The last test reads document
  properties' link metadata, which loads the system's Link Presentation:
  - on Mac Catalyst 27.0 that library brings the system's UIKit, UIKitCore
    and `libswiftUIKit` into the process beside this one (seen with
    `DYLD_PRINT_LIBRARIES`), so no test may follow it; the test program
    checks only that `UIView` is still this framework's afterwards;
  - under `DYLD_FRAMEWORK_PATH` the test is not run, and the program prints
    a line that says so. The experiment that can be made without a simulator,
    the Mac Catalyst program started with `DYLD_FRAMEWORK_PATH` set to its
    build directory, stops inside `dlopen` at that test with an uncaught
    exception, `dlsym(…, _UIApplicationIsExtension): symbol not found`: a
    system library was given this UIKit and looked up a private symbol in
    it. With the test left out, that program passes with one UIKit loaded
    from start to end.

  The second check found a test that had passed only because it ran after
  the system's UIKit was loaded: the `UIPopoverControllerDelegate` protocol
  was the system's, and this framework did not have it
  (`Sources/UIPopoverControllerDelegate.m` now does). Mac Catalyst still
  loads the system's QuartzCore beside the one built here from the start,
  since system libraries ask for it by path and that run sets no
  `DYLD_FRAMEWORK_PATH`.

  CI runs the script in both iOS jobs, whose image lists iOS 27 runtimes:
  arm64 must run there, and x86_64 runs translated if the image's simulator
  starts an x86_64 program (the script tries a small one first).
  It exits with 69 where there is no runtime, or none for an architecture
  that was asked for. No runtime is the state of the Mac this was written
  on (Xcode 27.3 with `xcrun simctl list runtimes` empty), so no simulator
  run has been seen at all: whether the simulator's own libraries start over
  this UIKit under `DYLD_FRAMEWORK_PATH` is not known, and the tests'
  expectations are still those of Mac Catalyst 27.0 alone. What that Mac
  shows without a runtime: a simulator program started directly stops in the
  host's loader with `DYLD_ROOT_PATH not set for simulator program`; with
  `DYLD_ROOT_PATH` set to the simulator SDK it stops with `dyld_sim file
  could not be opened` (the SDK has stubs and no loader; `dyld_sim` comes
  with a runtime); and `simctl` can create no device to spawn it in.
- **`Scripts/test-uikit-abi.sh <target>`** checks what the build links of
  SwiftUI's libraries, compares it with the SDK's declarations and exports,
  and fails on a difference that
  `Tests/ABI/known-gaps-ios.txt` or `known-gaps-maccatalyst.txt` does not
  list. The iOS comparison shows what the Mac Catalyst one cannot: what the
  SDK makes unavailable on Mac Catalyst is absent from its reference there.
  A header test can say what only one platform reports, with
  `expected-ios-error` or `expected-catalyst-error`
  (`Tests/Headers/ConversationAvailability.swift`).

What the library must keep to:

- The framework's headers, not the SDK's, define `UIKit` while it builds, and
  the build puts Catalyst's own frameworks directory (where the SDK's UIKit
  lives) off the search path.
- A stored property of a type whose size can change under library evolution
  (`Date`, say) can't live in an `@implementation`; it goes in a final
  object kept in an `@nonobjc` property.
- Everything is built over the public interfaces of the frameworks below it.
  UIKit sits on this repository's QuartzCore, listed in `Dependencies`: the
  build script builds it first, into the same output directory, so the
  `QuartzCore` UIKit sees is ours and not the SDK's. CoreLocation and
  CoreMotion are listed too, for the body protocols `UIView` adopts
  (`CLBodyIdentifiable` and `CMBodyIdentifiable`, in
  `Sources/UIViewBodyIdentifiable.m`); only their headers are used.
- SwiftUICore, which UIKit is over as well, is the SDK's at build time, for
  one protocol: see "`UITraitBridgedEnvironmentKey`" below.

## Present

- `UIEvent`: type, subtype and timestamp, with the event type and subtype constants.
- `UIResponder`: the responder chain (`nextResponder`), first responder
  hand-over, action routing through `canPerformAction:withSender:` and
  `targetForAction:withSender:`, the undo manager of the chain, and the
  editing actions, and the touch and motion messages, which go up the chain
  unless an override handles them.
- `UITouch`: phase, tap count, timestamp, and the location in window
  coordinates, with the phase, touch type and property constants. Type, force,
  angles, size, precise location and estimated properties are a finger's until
  whoever makes the touch sets them.
- `UIEvent` also carries the touches of a touch event (`allTouches`), its
  modifier keys and buttons, and the coalesced and predicted touches it was
  given. "Events other than touches" below lists the other kinds.
- `UIColor`: RGB, gray and HSB colors and their component getters,
  `colorWithAlphaComponent:`, the `CGColor`, equality, hashing and
  description, the basic colors and the light-appearance system colors.
- `UIScreen`: the main screen's size in points, scale, native bounds and
  scale, as state a platform layer can configure. Until it does, the screen
  is what Mac Catalyst reports with no window scene, 960 by 600 points at
  scale 2, and on iOS a phone's 390 by 844 points at scale 3.
- `UIView`: `frame`, `bounds`, `center` and `transform` held by a `CALayer`
  (`layerClass` picks its class), the view's layer being its delegate with
  implicit animations off; `hidden`, `alpha`, `opaque`, `backgroundColor`,
  `clipsToBounds`, `userInteractionEnabled`, `tag` and `viewWithTag:`; the
  subview tree (`addSubview:`, the `insertSubview:` forms, `exchange…`,
  bring to front and send to back, `removeFromSuperview`, `superview`,
  `subviews`, `window`, `isDescendantOfView:`) with its layers kept in step
  and the hooks `didAddSubview:`, `willRemoveSubview:`, `willMoveToSuperview:`,
  `didMoveToSuperview`, `willMoveToWindow:` and `didMoveToWindow`;
  `hitTest:withEvent:` and `pointInside:withEvent:`; point and rect
  conversion between views (through the layers, so transforms count; `nil`
  is the window, or the topmost view without one); autoresizing masks, the
  flexible parts sharing a change in proportion to their sizes;
  `setNeedsLayout`, `layoutIfNeeded` and `layoutSubviews`;
  `setNeedsDisplay`, `setNeedsDisplayInRect:` and `drawRect:`, called with a
  current context when the layer is displayed (`displayIfNeeded` or
  `_compatDisplayIfNeeded`), its bitmap becoming the layer's contents;
  `drawViewHierarchyInRect:afterScreenUpdates:` and
  `snapshotViewAfterScreenUpdates:` (background colors, contents, placement,
  opacity and clipping of the view and its subviews); `UIView` is a `UIResponder` whose next
  responder is its superview, or the owning responder (`_compatSetOwning…`,
  for a view controller later) when one is set.
- `UIWindow`: a hidden view the size of the screen to start with,
  `windowLevel`, `makeKeyWindow`, `makeKeyAndVisible`, `isKeyWindow` and the
  key window callbacks, `sendEvent:` (a new touch is hit tested in the window
  and goes, with its later phases, to the hit view, up the responder chain
  from there), conversion between windows, and a first responder of its own:
  becoming first responder takes it from the window's previous one, and a
  view that leaves its window resigns.
- `UITouch`: `window`, `view`, `locationInView:` and `previousLocationInView:`;
  `UIEvent`: `touchesForView:` and `touchesForWindow:`.
- Private `_compat` selectors on `UITouch` and `UIEvent` let the code that
  delivers touches (and the tests) make and update them.
- `UIApplication`: the shared application, the delegate protocol with its
  optional lifecycle methods, `applicationState`, `keyWindow`, `windows`
  (by level), `sendEvent:` (touches go to the window they began in, or the
  front visible window containing them), `sendAction:to:from:forEvent:`
  (explicit target, or the first responder and its chain, then the sender's,
  ending at the application and its delegate), `canOpenURL:` and
  `openURL:options:completionHandler:` as state (registered schemes, a list
  of opened URLs). A window's next responder is the application. No run
  loop: the platform layer calls the `_compat` lifecycle methods
  (launch, active, inactive, background, terminate), installs an event pump
  that `_compatPumpEvents` runs, and calls `_compatAdvanceTimeTo:` so gesture
  holds and waits can end.
- `UIViewController`: lazy view loading (`loadView`, `viewDidLoad`,
  `loadViewIfNeeded`, `viewIfLoaded`), the owning-responder link to its view,
  appearance callbacks (driven by `UIWindow.rootViewController` and by
  presentation, forwarded to children), layout callbacks around the view's
  layout, parent and child containment with `willMove`/`didMove`, and
  presentation as state (`presentViewController:`, `dismissViewController…`,
  presented and presenting controllers, a full-screen presentation covering
  the presenter). `UIWindow.rootViewController` puts the root's view in the
  window.
- `UIGestureRecognizer` with its state machine (possible, began, changed,
  ended, cancelled, failed), targets and actions, the delegate protocol,
  `requireGestureRecognizerToFail:`, `cancelsTouchesInView`,
  `delaysTouchesBegan` and `delaysTouchesEnded`, simultaneous recognition,
  and `UIView`'s `gestureRecognizers`, `addGestureRecognizer:` and
  `removeGestureRecognizer:`. `UIWindow.sendEvent:` hands touches to the
  recognizers of the hit view and its superviews before the views see them,
  and cancels or holds back the view's touches as the recognizers decide.
  `UITapGestureRecognizer` (taps and fingers required, a movement and a time
  limit), `UILongPressGestureRecognizer` (duration, allowable movement,
  fingers) and `UIPanGestureRecognizer` (translation, velocity, finger
  counts), `UIPinchGestureRecognizer` (scale and velocity of the gap between
  two fingers), `UIRotationGestureRecognizer` (rotation and velocity of the line
  between two fingers, counting past a half turn), `UISwipeGestureRecognizer`
  (a direction set and finger count), `UIScreenEdgePanGestureRecognizer`
  (edges of the window; a pan limited to one finger) and `UIRectEdge`. The
  pan's finger counts and the tap's counts are kept as given, and the pan's
  maximum starts at the largest 32-bit number, as the system's does.
- `UINavigationController`: the stack as state and containment (`viewControllers`,
  push, pop, pop to a controller or the root, `topViewController`,
  `visibleViewController`), the delegate's will and did show, bar hidden flags as
  values, and `UIViewController.navigationController`. The top controller's view
  is put in place, with the appearance callbacks, while the navigation
  controller is on screen. A delegate's animator runs an animated change,
  alone or driven interactively; without one the change is at once.
- `UITabBarController`: the tab list, `selectedIndex` and `selectedViewController`,
  the delegate's should and did select (for a user choice, `_compatUserSelectIndex:`),
  and `UIViewController.tabBarController`; only the selected tab's view is in
  place and takes part in appearance.
- Bars: `UIBarItem`, `UIBarButtonItem` (system and space items, primary
  actions, customization kept per state and metrics, `_compatPerformFromSender:`),
  `UIBarButtonItemGroup`, `UIBarButtonItemBadge`; `UIBarAppearance` and its
  navigation bar, toolbar and tab bar subclasses with the bar button and tab
  bar item appearances; `UINavigationItem`; `UINavigationBar` (its stack, the
  delegate's say over pushes and pops, `_compatTapBackButton`), `UIToolbar`,
  `UITabBar` (selection, customizing, `_compatSelectItem:`) and `UITabBarItem`,
  each drawing its background, shadow and titles. The navigation controller
  has its navigation bar and toolbar, which follow the stack, the interactive
  pop (`_compatInteractivePop`), bar-hiding gestures, bar classes and
  `showViewController:sender:`. View controllers have navigation and tab bar
  items that follow their title, toolbar items and `hidesBottomBarWhenPushed`.
  The tab bar controller has its tab bar, a More controller for the tabs past
  the fourth on a compact width, and `customizableViewControllers`
  (see "Large titles, search and container controllers"). The default
  background of tool and tab bars has the system's blur effect and hairline;
  neither is drawn until the program sets a look, and symbol images are not
  drawn either.
- What controllers and bars answer before a program sets anything
  (`Tests/ControllerDefaultTests.swift`): an automatic presentation style read
  as the one it stands for; the program's bundle as the nib's; the old layout
  guides along the safe area; the pop gestures and Command-[ of a navigation
  controller once its view is loaded; a tab bar controller's view loaded as it
  is made; the controllers asked about focus and the status bar; a page view
  controller that curls, and its archive; a collection view controller with no
  layout; the split view's column widths and the size they want together, and
  all column properties and methods raising in the classic style; the camera
  properties of an image picker raising without a camera; the bars' own heights
  in Auto Layout, and those and the other starting values of bars read from an
  archive that says nothing of them.
- Search, split views and tabs: `UISearchBar` (text, prompt, buttons, scope
  bar, images and offsets kept per icon and state, drawing; code's changes do
  not reach the delegate), `UISearchController` (its search bar, the updater
  told of text changes, activation through the delegate or in a window);
  `UISplitViewController` in the classic and column styles (columns in
  navigation controllers, hiding and showing columns, widths, collapsing
  below a regular width, show and show detail, the column-only properties
  raising in the classic style); `UITab`, `UITabGroup`, and the tab bar
  controller's tabs (`initWithTabs:`, `selectedTab`, `tabForIdentifier:`,
  hidden tabs, the tab delegate methods, a hidden tab bar).
- Drawing: the context stack (`UIGraphicsGetCurrentContext`, push and pop),
  image contexts, `UIRectFill`, `UIRectFrame` (which uses the stroke color, as
  the system's does), `UIRectClip`, `UIGraphicsImageRenderer` with its format
  and contexts, and `UIColor`'s `set`, `setFill` and `setStroke`.
- `UIImage`: a `CGImage` with a scale and orientation; drawing with blend mode
  and opacity, as a pattern, and resizable with caps, which are cut, stretched
  and repeated as the system does at every size; equality by what an image shows
  and is set to (`runImageDrawingTests`); rendering mode, tint,
  alignment insets; `imageNamed:` over images the program registers
  (`_compatRegisterImage:named:`). No file is read or written.
- `UIBezierPath`: building, transforming, reversing and inspecting paths, fill,
  stroke and clip with width, caps, joins, dashes and fill rule, and a
  description that lists the elements as the system's does
  (`PathDescription` in UIKitPrivate; a coordinate of negative zero prints
  as `0` here, its sign lost where the element is added to the path).
- Text: `NSString` and `NSAttributedString` measuring and drawing with font,
  color, kern and paragraph style (alignment, line breaking, spacing, indents),
  set by Core Text; `NSStringDrawingContext`. With
  `NSStringDrawingOptionsResolvesNaturalAlignmentWithBaseWritingDirection` a
  natural alignment, and a justified paragraph's last line, go to the right
  when the paragraph runs right to left: by its style's base writing
  direction, or else by its first strongly directional character
  (UIKitPrivate's `ParagraphDirection`, over the table of the Unicode
  Character Database's strong classes that
  `Scripts/generate-uikit-strong-directions.py` writes into
  `StrongDirectionTable.swift`); measuring is the same with and
  without it, as on the system (`Tests/NaturalAlignmentDrawingTests.swift`).
  Without the option a natural alignment follows the user's language
  (`+[NSParagraphStyle defaultWritingDirectionForLanguage:]` for no language).
  A style's base writing direction orders the runs of a line and says which
  side the indents are on (`Tests/StringLineTests.swift`). Text with blocks or
  tables is measured and drawn in them, without their backgrounds and
  borders, as the system draws it: cut off at the height of the rectangle, or
  on one line where it is drawn on a baseline. Swift's factories of paths that
  have initializers are spelled `_compatPath` for Objective-C's sake.
- `UIFont`: the system font (regular, bold, italic, by weight, monospaced),
  named fonts from a small table or else installed, families, and metrics from
  the Core Text font. It and `UIFontDescriptor` are toll-free bridged with this
  repository's Core Text (`Tests/FontBridgingTests.swift`), over which these tests
  pass too (`Scripts/test-uikit-coretext.sh`), but for some of `NamedFontTests`: a font
  with digits of one width is another one once described or archived, some bold,
  slanted and condensed forms of the system font and its default design have another
  name or use, and so has the body's font in a design. Swift's `UIFont(name:size:)` is
  spelled `UIFont.font(withName:size:)` here.
- Auto Layout: `NSLayoutConstraint` (activation, priorities, the item and
  anchor forms, the visual format language), `NSLayoutAnchor` and its axis and
  dimension kinds, `UILayoutGuide`, and `UIView`'s constraints, hugging and
  compression resistance, intrinsic and fitting sizes and alignment rects.
  The constraint and the anchors are
  [CoreAutoLayout](../CoreAutoLayout/README.md)'s classes, the framework
  under UIKit and AppKit that UIKit re-exports; the solver, the guides and
  the reading of the visual format are UIKit's.
  A Cassowary solver lays out a whole view tree at once, left to right only.
  Ambiguity is not detected (`hasAmbiguousLayout` is NO, and
  `exerciseAmbiguityInLayout` does nothing), and a stack view's own
  constraints are solved but not listed in `constraints`.
- Margins and safe area: `layoutMargins` and the directional form,
  preserving the superview's margins, `safeAreaInsets` inherited from
  superviews and a controller's `additionalSafeAreaInsets`, and the margins,
  safe area and readable content guides. A window adds no insets of its own.
  The readable part of a view wider than 1008 points is 920 wide
  (`runReadableGuideTests`), and both follow the size of the body font, which
  they do not under Mac Catalyst, as an iPhone's or iPad's do.
- `UIStackView`: every distribution and alignment, spacing (default, system
  and custom), hidden views, baseline and margins-relative arrangement.
- View animation: the block forms (plain, spring, perceptual spring,
  keyframes, transitions and system deletion), the forms from before blocks,
  `performWithoutAnimation:` and `inheritedAnimationDuration`, made of Core
  Animation animations on the views' layers. Completions run on the main queue
  once the animations have stopped.
  Transitions are cross-fades whatever the transition option, and what their
  block changes is animated beside them.
- `UIViewPropertyAnimator` with `UICubicTimingParameters` and
  `UISpringTimingParameters`: start, pause, scrub, reverse, stop and finish,
  completions and added animations. Scrubbing holds the layers' animations at
  the place asked for; the views have their final values meanwhile.
- `UIView`'s `contentMode` (as the layer's contents gravity), `tintColor`
  inherited and dimmed, `tintAdjustmentMode`, `multipleTouchEnabled`,
  `exclusiveTouch` (both decide which touches of an event reach a view, as
  documented; recognizers get them all; scroll, text and collection views take
  several touches from the start, as observed), `UICoordinateSpace`, and interactions
  (`UIInteraction`, `addInteraction:`).
- `tintColorDidChange` as the system's UIKit sends it: when a view's color or
  adjustment mode changes to another value, to the view and the views below
  that take that part from it; and when a view moves to a superview where the
  view that sets either part is another one, to the views at and below it that
  take that part from above, between `willMoveToSuperview:` and
  `didMoveToSuperview`. Removal tells nobody. In some longer sequences the
  system's choice also depends on where a view's tint came from before an
  earlier removal, or on the colors themselves; those cases are not
  reproduced.
- Presentation: `UIPresentationController` with its default answers, custom
  presentation controllers and animators from a transitioning delegate (run
  at once with a transition context), `showViewController:sender:` and
  `showDetailViewController:sender:` through the target for the action,
  appearance transitions begun by hand, and appearance callbacks of a child
  whose view joins a window after its parent appeared. `preferredContentSize`
  and the content container callbacks are kept and forwarded, with no
  adaptation to size classes.
- `UIApplication`'s remaining state: background tasks (identifiers from 1;
  nothing suspends the app, so the time left is unlimited and a task expires
  only through `_compatExpireBackgroundTasks`), the status bar as values
  (style, hidden, orientation and a 20-point frame across the screen),
  ignoring interaction events, the badge number, shake to edit, shortcut
  items, supported orientations from the delegate or the `Info.plist`, the
  old `openURL:`, and the lifecycle notifications. `UIApplicationMain` makes
  the application (of the principal class) and the delegate, launches, and
  runs the main run loop; `_compatLaunchWithDelegateClassName:info:` does the
  same short of the run loop.
- Scenes: `UIScene`, `UIWindowScene`, `UISceneSession`, `UISceneConfiguration`,
  the connection and URL options, `UIOpenURLContext` and the activation
  conditions. An app whose `Info.plist` has a scene manifest, or whose
  delegate configures scenes, connects one window scene at launch (its class
  and delegate class from the configuration), and every scene follows the
  application to the foreground, active, inactive and background, telling its
  delegate and posting the scene notifications. A window can be made for a
  scene (`initWithWindowScene:`, `windowScene`). Destroying a session
  disconnects its scene.
- Quick actions, old notifications and the rest of the scene API:
  `UIApplicationShortcutItem`, its mutable variant and icons (equal by value;
  the immutable ones copy to themselves); `UILocalNotification` and the
  `UIUserNotificationSettings`, category and action classes with their mutable
  variants, archived under the system's keys; `UIScreenMode` (one mode, the
  screen's native size with square pixels) and the screen's coordinate
  spaces; `UIResponder.userActivity` and `NSUserActivity` as an item provider;
  activation requests, placements, destruction conditions, closure
  confirmations (the system's Close and Cancel buttons follow the app's), the
  window scene's geometry, windowing behaviours, status bar manager,
  screenshot service, system protection manager and, on Mac Catalyst, title
  bar; geometry requests that turn the interface to a supported orientation
  (`UISceneErrorDomain` 101 when none is supported, 100 for a Mac frame);
  the default-app category status (always unavailable); secure archives of
  scene configurations (role and class names under the system's keys),
  sessions and activation conditions; the new-window action (hidden, or
  standing in for its alternate, while one scene is shown) and the
  activation interaction (no gesture).
- Honest stand-ins: there is no push service (registering for remote
  notifications fails), old local notifications are kept but never shown,
  alternate icons are unsupported, battery and proximity are unknown and off,
  only one scene connects and scene accessories are never available.
  `UIWebView` keeps its settings and tells its delegate that every load
  failed (`NSFeatureUnsupportedError`); the system's still loads on Mac
  Catalyst. An activity's item provider data is our own archive, not the
  system's format.
- `UIDevice` (one device, an iPhone running iOS of the host's version until
  `_compatConfigureWithModel:…` says otherwise; orientation as the platform
  layer reports it, with notifications while asked for) and `UIScreen`'s
  traits, brightness, overscan values, application frame and display links.
- Traits: `UITraitCollection` with every built-in trait, merging, containing,
  comparing, changed traits, the current collection per thread and
  `performAsCurrentTraitCollection:`; the trait classes with their
  identifiers, names and defaults; programs' own traits through the
  `CGFloat`, `NSInteger` and object methods; the content size category
  functions.
- `UIColor`: dynamic colors (`colorWithDynamicProvider:`,
  `resolvedColorWithTraitCollection:`; a dynamic color reads the current
  traits wherever its components are needed), the system and semantic colors
  (label, link, separator, background, grouped background, fill, text and the
  system tints) with the light, dark and high-contrast values the system's
  Mac Catalyst UIKit gives, pattern colors drawn as Core Graphics patterns,
  and named colors registered by the program (`_compatRegisterColor:named:`).
- `UIImage` from files and data through Image I/O (`imageWithData:`,
  `imageWithContentsOfFile:`, the orientation the data records, the scale a
  file's `@2x` name gives), PNG and JPEG encoding, `imageNamed:` that falls
  back to the main bundle's files (the best `@Nx` and `~iphone`/`~ipad`
  variant for the screen), and `UIImageConfiguration` and
  `UIImageSymbolConfiguration` as values. `systemImageNamed:` gives an image
  the program registered (`_compatRegisterSystemImage:named:`), else the
  symbol drawn from the Cacao package's `CacaoSymbols`: about 600 names and
  their `.fill` variants, from Phosphor Icons, so they look like Phosphor's,
  not Apple's. The image is drawn black at the main screen's scale, sized for
  the configuration's point size or text style (17 points by default), scale
  and weight, with a baseline; an image view tints it. A configuration
  applied to it draws it again. Each image is square, where the system's
  follow each symbol's shape. Unknown names are nil. One color only: no
  hierarchical, palette or multicolor layers, and variable values are
  ignored.
- `UIImageView`: the image, or the highlighted image while highlighted, in
  the layer's contents at the image's scale, with the content mode turned
  into the layer's gravity (which view drawing now follows); the image's
  size as the view's fitting and intrinsic size; template images painted in
  the tint color, which comes from the superviews when not set; animation
  images shown in turn on a main run loop timer, a thirtieth of a second each
  unless a duration is set, for the repeat count or until stopped. Symbol
  effects are not written.
- `UIAlertController` and `UIAlertAction` as values: title, message, style,
  severity, buttons in the order added, one cancel button, a preferred
  button that must be one of them, and text fields for alerts only, with the
  system's exception messages. Nothing draws an alert: a platform layer shows
  it and reports the choice through `_compatChooseAction:`, which dismisses
  the alert and runs the button's block.
- `UIPasteboard`, kept in the process: the general pasteboard, named and
  unique ones, items of typed values, the change count and change
  notifications, and strings, URLs, images and colors as items of UIKit's
  types, item providers and objects (read when they are set, and taken away
  at their expiration date), and pattern detection: whether text is a
  number, a probable web address or search, and, through the data detector,
  whether it holds a link, phone number, mail address, postal address, date
  or flight. An image is written as an image, HEIC, PNG and JPEG; a string
  that is an address is a URL too; `string`, `url`, `image`, `color`, `types`
  and the data and value of a type are the first item's, and `hasStrings` and
  its like look at the types of all, kinds of them included
  (`runPasteboardKindTests`). Two things are as iOS documents them and not as
  the Mac does them: `addItems` adds to the items, where the Mac replaces
  them, and a change's notification names the types added and removed. Nothing
  reaches the system's pasteboard, so other apps do not
  see what is copied; local-only and concealed items are kept like any
  other; shipment tracking numbers and money amounts are never detected,
  and the patterns found inside text give no values, as their DataDetection
  match objects cannot be made.
- Nibs and storyboards: `UINib`, `-[NSBundle loadNibNamed:owner:options:]`
  and `UIStoryboard` read compiled nibs and storyboards (NIBArchive, and the
  keyed archives of older apps), make their objects through
  `-initWithCoder:` with a `UINibDecoder`, stand File's Owner and the
  placeholders in, set runtime attributes, connect outlets, outlet
  collections and actions, send `-awakeFromNib` and show the visible
  windows, in the system's order. Storyboards instantiate controllers by
  identifier, with creator blocks, and give them their storyboard and
  segues; `UIStoryboardSegue` and `-performSegueWithIdentifier:sender:`
  prepare and perform presentation, show and embed segues and custom
  segue classes. `NSCoder`'s geometry coding writes and reads the
  system's strings. Views and controllers decode as far as their own
  `-initWithCoder:` goes. Unwind segues ask the controllers as the system does, tell
  the one that is gone back to, and dismiss and pop what is over it
  (`runContainerProgramTests`).
  font; widths of the system font, text styles (`preferredFontForTextStyle:`),
  `fontWithDescriptor:size:`, its descriptor, and archiving.
- `UIFontDescriptor`: attributes, the system font's usages and the text
  styles' faces as the system describes them, symbolic traits, designs, faces,
  families, matrices and matching. `UIFontMetrics`: scaling by text style.
  Dynamic Type sizes follow Apple's published table for each content size
  category; on Mac Catalyst the system always uses the large size, and so does
  a font asked for with no trait collection here.
- `NSParagraphStyle`, `NSMutableParagraphStyle` and `NSTextTab`: every
  property, the twelve default tab stops, adding and removing stops, copying,
  equality and archiving. These, `NSShadow`, `NSStringDrawingContext`,
  `NSAdaptiveImageGlyph`, `NSTextList`, the text blocks and tables,
  `NSTextAttachment` and `NSTextAttachmentViewProvider` are implemented once,
  in `Frameworks/UIFoundation`,
  which UIKit links and re-exports as the system's UIKit does; AppKit uses
  the same classes.
- `UILabel`: text and attributed text (the label's font, color and alignment
  fill in what the attributes leave out), number of lines, line break mode,
  sizes (`sizeThatFits:`, `intrinsicContentSize`, `textRectForBounds:limitedToNumberOfLines:`,
  rounded up to the pixel), drawing centered top to bottom, highlighted and
  disabled colors, and shrinking the font to fit.
- Text input: `UIKeyInput`, `UITextInput`, `UITextInputDelegate`,
  `UITextInputTokenizer` and `UITextInputTraits` with their types;
  `UITextPosition`, `UITextRange` and `UITextSelectionRect` as the abstract
  classes the system has; `UITextInputStringTokenizer` for characters, words,
  sentences, paragraphs and the document (lines are taken to be paragraphs, as
  there is no layout to break them).
- `UITextChecker`: misspelled words, guesses and completions from the
  system's English word list (`/usr/share/dict/words`), ignored and learned
  words. English is the only language; grammar checking finds nothing.
- TextKit, written to match AppKit's text system in this repository:
  `NSTextStorage` (edits, processing, its delegate and notifications),
  `NSTextContainer` (size, padding, exclusion paths, line fragments, archiving),
  `NSLayoutManager` (lazy layout of the whole text by Core Text's typesetter,
  glyphs one for each UTF-16 unit, line fragments, bounding rectangles, hit
  testing, temporary attributes, drawing glyphs, backgrounds, underlines and
  strikethroughs into the current context, and its delegate's line and
  paragraph spacing, its say over breaks at words and hyphens, and the line
  rectangles and baselines it sets); `NSTextList` with its markers;
  `NSTextBlock`, `NSTextTable` and `NSTextTableBlock` (sizes, widths, colors,
  rectangles and archiving), whose paragraphs the layout manager sets in
  blocks inside each other and in rows of cells, with spans, shared borders
  and rows that go to the next container whole, and whose backgrounds and
  borders it draws (`TextBlockLayout` in UIKitPrivate); the TextKit 2 classes (`NSTextContentStorage`,
  `NSTextLayoutManager`, `NSTextElement`, `NSTextParagraph`,
  `NSTextListElement`, `NSTextLayoutFragment`, `NSTextLineFragment`,
  `NSTextRange`, `NSTextSelection`, `NSTextSelectionNavigation` and
  `NSTextViewportLayoutController`), laid out through a layout manager of
  their own.
- `UITextField`: text that is never nil, attributed text and placeholders
  filled in from the default attributes, border styles, the clear button and
  side views with the system's rectangles, intrinsic sizes, editing through
  `UITextInput` with its delegate, notifications and control events (a line
  break asks the delegate to return instead of entering, and one in text
  that is set becomes a space), secure entry drawn as a disc for each UTF-16
  unit, at the size and in the color of the character it hides and as far
  apart as the system sets them, `-init` made through a zero frame, and a
  line too wide for the text rectangle drawn as its paragraph style says
  while the field is not edited: cut with an ellipsis at its tail, its head
  or its middle, left whole, or wrapped onto the lines that fit
  (`LineTruncation` in UIKitPrivate). The cut follows the order the
  characters are read in, also in lines of Hebrew or Arabic letters and
  digits, and the ellipsis is written as the first character left out is.
  The first character's paragraph style stands for the whole attributed
  text, the alignment is read from and written to it, and a natural
  alignment sets a right-to-left line against the right edge. The line is
  centered by the height of its first character's font. With
  `adjustsFontSizeToFitWidth` the font shrinks in whole points to no less
  than `minimumFontSize` when the field is laid out, and `font` and the
  attributed text report the shrunk size. A later layout goes on from that
  size as the system's does: down where the line is too wide, unless the
  minimum is now above it, and up by whole points to the given size where
  there is room, to no less than the minimum; a secure field measures its
  discs for this. The line of discs is centered by the ascent and descent
  of the font it hides. `drawText(in:)` sets the line for
  the field's own text rectangle moved to the origin and takes its argument
  only for whether to draw, as the system's does.
- `UITextView`: a scroll view over TextKit, on TextKit 2 until TextKit 1's
  layout manager is asked for, with the system's container inset and padding,
  text, fonts, colors and alignment over the whole text, typing attributes,
  selection, `sizeThatFits:`, drawing, `UITextInput` geometry from the layout
  manager, and editing with its delegate and notifications.

- `UIControl`: enabled, selected and highlighted state, content alignments,
  touch tracking (begin, continue, end, cancel, touch inside), targets and
  actions, `UIAction` handlers by identifier, sending through
  `UIApplication`, the event handler enumeration, and the menu and tooltip
  flags as values. `UIMenuElement` and `UIAction` keep their titles, images,
  identifiers, attributes and state, copy, compare and archive.
- `UISwitch`, `UISlider`, `UIStepper`, `UIProgressView` and
  `UIActivityIndicatorView`: values, limits and stepping, the system's fixed
  sizes, per-state images, dragging and tapping, `observedProgress`, and
  drawing with plain shapes.
- `UIButton`: kinds, titles, colors and images per state with the system's
  fallbacks, the content, title and image rectangles, fitting sizes, the
  primary action's title, `changesSelectionAsPrimaryAction`, configurations
  and their update handler. `UIButtonConfiguration` and
  `UIBackgroundConfiguration` keep every value, start from each style's
  observed values and resolve the background color for the state and tint; a
  color the program gives a button's background stays in every state. A touch
  up inside sends the button's primary action event after itself.
- The controls' tint: a system button's titles, its configuration's colors,
  a slider's minimum track and a progress view's bar take the view's
  `tintColor` and redraw from `tintColorDidChange`; a disabled system button's
  title is the tint's gray, faded. Buttons, segmented controls, date pickers
  and text fields call `invalidateIntrinsicContentSize` when their titles,
  images, segments, mode, limits, font, placeholder, text or border change.
  The other controls draw no tint, as the system's do not.
- `UIScrollView`: content offset, size and insets (the adjusted inset takes
  the safe area in as the behavior says), bouncing, directional lock, paging,
  deceleration rates, indicators, `scrollRectToVisible:animated:`, animated
  offsets, zooming with the pinch recognizer and `zoomToRect:animated:`, and
  every delegate callback, driven by its pan recognizer and the touches'
  timestamps. Velocity, deceleration, rubber banding and spring-back come from
  the Cacao package's `CacaoScrollPhysics`. Differences: the indicators are
  sublayers, not subviews; there is no delayed-touches recognizer; zooming is
  not animated; `contentLayoutGuide`, `frameLayoutGuide` and the edge effects
  are still generated declarations.
- `UITableView`, `UITableViewCell`, `UITableViewHeaderFooterView` and
  `UITableViewController`: sections and rows from the data source, row, header
  and footer heights from the delegate or the table's properties with the
  plain, grouped and inset grouped metrics measured on Mac Catalyst 27.0,
  floating headers in plain tables, cell and header reuse with registered
  classes, rectangle and point queries, scrolling to rows, selection in code
  and by tapping (with the delegate's questions and the selection
  notification), batch updates checked against the data source (cells and the
  selection follow their rows), reloading and reconfiguring rows, editing
  mode with the cells' transitions, and cell accessories. Rows, headers and
  footers size themselves from their constraints or content. Header and
  footer titles, separators, accessories, editing controls, the section index
  and swipe actions are drawn; what swiping does follows the documentation,
  as it could not be observed. While editing, a drag of a row's reorder
  control moves it, within its section or to another, asking the delegate for
  the place and telling the data source once (`TableReordering.swift`).
  `UITableViewDataSourcePrefetching` is called as documented (the system never
  calls it on Mac Catalyst 27.0). Updates are not animated, and the completion
  of `performBatchUpdates:completion:` is called at once. In a table or
  collection view with `isSpringLoaded`, a drag held over a row or item
  highlights and then selects it (`SpringLoadedLists.swift`), also while the
  finger is still; that it selects is our reading, as activation could not be
  observed. Rows can be dragged and dropped, scroll while held at the edge, and
  have focus ("Dragging, dropping and focus" below).
- `UICollectionView`, `UICollectionViewCell`, `UICollectionReusableView`,
  `UICollectionViewLayout`, `UICollectionViewLayoutAttributes` and
  `UICollectionViewFlowLayout`: sections and items from the data source, the
  flow layout's lines, spacing, insets, headers and footers from its delegate or
  properties in either direction, cell and supplementary view reuse,
  decoration views, rectangle and point queries, scrolling to items, selection
  in code and by tapping, and batch updates checked against the data source.
  Updates are not animated; the completion of `performBatchUpdates:completion:`
  runs on the main queue's next turn, as observed. Cells of a flow layout
  with an `estimatedItemSize` size themselves, headers and footers can be
  pinned, and the prefetching data source is told what is ahead and what no
  longer is (`PrefetchWindow.swift` in UIKitPrivate). Items can be dragged,
  dropped and focused as rows can. Not written: reuse of decoration views.
- `UICollectionViewCompositionalLayout` and its description classes
  (`NSCollectionLayoutSection`, `…Group`, `…Item`, `…Dimension`, `…Size`,
  `…Spacing`, `…EdgeSpacing`, `…Anchor`, `…SupplementaryItem`,
  `…BoundarySupplementaryItem`, `…DecorationItem`, `…GroupCustomItem`),
  its configuration and `UICollectionLayoutSectionOrthogonalScrollingProperties`:
  section providers, fractional, absolute and estimated sizes measured from
  cells' preferred attributes, fixed and flexible spacing, nested and custom
  groups, item supplementaries, section and layout headers and footers, pinned
  headers, background decorations and either scrolling direction, with the
  frames observed on Mac Catalyst (the arithmetic is UIKitPrivate's
  `CompositionalLayout.swift`). Sections that scroll across are laid out in
  one line but do not scroll on their own; `visualDescription` is our own text.
- The layouts' subclassing hooks: invalidation contexts (also the flow
  layout's), update items, `UICollectionViewTransitionLayout` (interpolating
  the two layouts' frames), the update, transition and direction hooks with
  their documented defaults, a flow layout's fading appearing and disappearing
  items, interactive movement of items, interactive layout transitions, nib
  registration and the presentation index translations (the identity, as
  no change is ever waiting).
- `UIContextualAction`, `UISwipeActionsConfiguration` and
  `UITableViewRowAction` as values, shown by tables and list layouts when a
  row is swiped, on either side, with a full swipe carrying out the first
  (`SwipeActionsLayout.swift`);
  `UIDropProposal`, `UICollectionViewDropProposal`, `UITableViewDropProposal`
  and the collection and table placeholders as values.
- `UILocalizedIndexedCollation` for English: sections A to Z and "#", a
  string's section by its first letter with diacritics folded away and other
  scripts read in Latin letters, and a localized sort (UIKitPrivate's
  `IndexedCollation.swift`). Other languages' collations are not written.
- `UICollectionViewController`, which makes its collection view with its
  layout and serves as its data source and delegate; a nil collection view set
  after the view loads stays nil and leaves the view in place, as on Mac
  Catalyst 27.0.
- Tables' and cells' smaller members: nib registration of cells and header
  and footer views, the presentation index translations, `textLabel`,
  `detailTextLabel` and `imageView` laid out for each cell style as measured
  (UIKitPrivate's `CellLabelLayout.swift`), the pre-3.0 cell properties, a
  header or footer's labels, and `UITableViewController`'s `initWithCoder:`,
  which reads nothing from the archive yet.
- Content configurations: `UIContentConfiguration`, `UIContentView` and the
  configuration states (`UIViewConfigurationState`,
  `UICellConfigurationState`); `UIListContentConfiguration` with its text and
  image properties and every preset, shown by `UIListContentView` (UIKitPrivate's
  `ListContentLayout.swift`); `UIContentUnavailableConfiguration` (empty,
  loading and search), its state and `UIContentUnavailableView`
  (`ContentUnavailableLayout.swift`); cells', header and footer views' content
  and background configurations, configuration states and update handlers;
  `UICollectionViewListCell`; the cell accessories as values; cell and
  supplementary registrations with `dequeueConfigured…`; and list sections
  (`UICollectionLayoutListConfiguration`, `UIListSeparatorConfiguration`) with
  each appearance's insets, headers and footers as measured
  (`ListSectionMetrics.swift`). A list cell shows its accessories in the
  system's order (`ListCellLayout.swift`), and list sections their separators,
  swipe actions and backgrounds. The rows at the ends of an inset grouped
  section have rounded outer corners, in tables too (`SectionCorners.swift`;
  circular arcs, where the system's are continuous). A pop-up menu accessory
  is a button that opens its menu.
- The collection diffable data source's section snapshots
  (`apply(_:to:animatingDifferences:)`, `snapshot(for:)`) and its reordering
  and section snapshot handlers, kept as values; moving an item asks
  `canReorderItem`. The handler values store what the system's do (the
  Objective-C handlers object, then a field for each block), so reflection
  shows the same thing, and a value read back from a data source has the
  blocks on its object and none in its fields, as observed. The data source
  hands out the object it keeps, the same one on every read, so a block set
  on a value read from it is asked without setting the value back, and keeps
  a copy of what it is given. The reordering handlers are called with a
  transaction before and after a move, and an outline disclosure opens and
  closes its item through the section snapshot handlers
  (`DiffableReordering.swift`).
- Diffable data sources: `NSDiffableDataSourceSnapshot` (the class is
  [CollectionViewCore](../CollectionViewCore/README.md)'s, the framework
  under UIKit and AppKit that UIKit re-exports, as are the description
  classes of a compositional layout above),
  `NSDiffableDataSourceSectionSnapshot`, `UITableViewDiffableDataSource` and
  `UICollectionViewDiffableDataSource`, both as the Objective-C classes (the
  Swift `…Reference` classes) and as the Swift overlay's generic types in
  `Sources/Overlay/Diffable.swift`. Applying a snapshot updates the view by
  the differences, asking only for new and reloaded items' cells, except that
  a table applied without animation asks for every visible cell, as observed.
- `UIRefreshControl`: a scroll view's (or a table view controller's) refresh
  control sits across the top of what shows, sized as measured on Mac Catalyst
  27.0, shows while the content is pulled, and starts refreshing (sending value
  changed) when the content is let go more than its height past the top; while
  it refreshes the content rests below it. It does not begin outside a window,
  as observed. The pull distance that starts it is our choice, the title is not
  drawn and the spinner does not turn.
- `UIPageControl`: pages kept in range, hiding for a single page, the dots'
  sizes measured on Mac Catalyst 27.0 in each direction, per-page images
  (which raise for a page out of range, as observed), and a tap moving one page
  toward the side of the current dot it lands on. Natural direction is left to
  right whatever the language; dragging along the dots, the background, the
  images and `progress` are kept but not shown.
- `NSIndexPath`'s `section`, `row` and `item`.
- `UISegmentedControl`, `UIDatePicker` and `UIPickerView`: segments with
  titles, images, actions, widths and selection, taps, and the system's
  sizes; a date picker's date, limits, minute interval, count-down, styles
  and sizes, drawn as text; a picker view's columns and rows from its data
  source, selection, row sizes and taps on rows, drawn as titles.
- Menus: `UIMenu` (generated identifiers, single selection that keeps one
  child on, the selected elements, replacing children, copying, comparing by
  identifier, archiving), `UIMenuDisplayPreferences`, `UICommand`,
  `UICommandAlternate` and `UIKeyCommand` (values, the system's equality and
  descriptions, archiving, `performWithSender:target:` sending the action
  through the application), `UIAction`'s remaining `UIMenuLeaf` members, and
  a responder's `keyCommands`, `buildMenuWithBuilder:` and
  `validateCommand:`. `UIMenuSystem.mainSystem` builds a menu bar from the
  standard menus (application, File, Edit, Format, View, Window, Help and the
  groups the menu identifiers name, empty and with English titles) through
  the application's and its delegate's `buildMenuWithBuilder:`, then hands
  each command to `validateCommand:` of the responder that would perform it;
  `_compatRootMenu` gives the result to a platform layer, which draws it.
- Menus on screen (`MenuPresentation.swift`, `MenuList.swift`): holding a
  finger still or pressing the secondary button on a view with a
  `UIContextMenuInteraction` (or `_compatPresentMenuAtLocation:`) asks the
  delegate and puts the menu over the view's window, beside the delegate's
  targeted previews, the preview provider's controller or, without either, a
  picture of the view, with the window dimmed. A preview is made smaller, to
  0.4 of its size, to leave room for the menu, which covers one that stays too
  tall. Of nested views only the innermost that gives a menu shows one. The
  delegate gets animators
  whose animations run with the menu's; a tap on the preview tells it, and the
  preview fills the window when it prefers `.pop`. A button's menu opens the
  same way without a preview, or as a touch lands when it is the primary
  action, and the finger may slide on to an element; `performPrimaryAction`
  opens it too. A bar button item's menu opens by a touch on its navigation bar
  or toolbar, or by holding the item when it has an action of its own;
    `_compatShowMenuFromView:rect:` shows it too. A row shows its element's
  image, title,
  subtitle and state; hidden elements are left out, disabled ones cannot be
  chosen, destructive ones are red, and `keepsMenuPresented` ones leave the
  menu open with their new state. A menu in the menu opens in its place under a
  row that leads back; inline menus are sections, small and medium elements
  stand beside each other, and a palette is one row that scrolls. A deferred
  element shows its title until its provider answers. Commands are validated,
  and disabled when nothing would perform them. A single-selection menu keeps
  one element on across the menus in it, and a pop-up button (a menu as the
  primary action that changes the selection) or bar button item keeps one on
  and takes its title. A menu above its button starts at the button, unless
  the element order is fixed. Tables and collection views show the menus their
  delegates give for rows and items, with a preview of each and their number
  (`ListContextMenus.swift`). Keys go to an open menu before the first responder:
  the arrows, Home and End move through it, Return and Space choose, Escape puts
  it away, and typing goes to a title that starts so, unless a configuration's
  `allowsTypeSelect` is off. A configuration's action provider is offered the
  editing commands the responder chain performs, then what each responder's
  `buildMenuWithBuilder:` adds to the context system. The look is this
  framework's own.
- `UIView` in archives: `initWithCoder:` reads a view's geometry (the frame,
  or the bounds, center and transform), subviews, appearance, touch and
  resizing values, constraints, layout guides, priorities, margins,
  restoration identifier and semantic content attribute under the keys nibs
  use, and `encodeWithCoder:` writes them, leaving out values at their
  defaults as the system does. Subclasses read only what `UIView` reads.
- Appearance proxies: `+appearance` and its containment and trait forms on
  `UIView` and `UIBarItem` record setters. A view takes them each time it
  enters a window. The most specific proxy wins: any containment beats
  none, then the container found farther out, then the longer chain, the
  nearer class and a matching trait condition. A value the program set
  itself, even nil, is never replaced. An item in a bar keeps its own
  properties and is drawn with its proxies' values beside them
  (`runAppearanceBarItemDrawingTests`).
- Printing: `UIPrintInfo` (defaults, its dictionary, copying, and archiving
  under the system's keys),
  `UIPrintPaper` (US Letter as the best paper for an empty list, else the
  smallest that fits), `UIPrintFormatter` and its text, markup and view
  subclasses (page counts and rectangles from the content's height),
  `UIPrintPageRenderer` (formatters by page, header and footer heights,
  the paper and printable rectangles it is given through key-value coding),
  `UIPrinter`, `UIPrinterDestination` and `UIPrintServiceExtension`. There is
  no print system: `UIPrintInteractionController.isPrintingAvailable` is NO,
  nothing is printable, and presenting a print or printer picker panel fails
  at once with `UIPrintErrorNotAvailable`.
- More of `UIViewController`: rotation (every orientation supported,
  portrait preferred; the old `shouldAutorotateToInterfaceOrientation:`
  allows only portrait), the status bar, home indicator, pointer lock and
  screen-edge preferences, editing and its Edit button, extended layout and
  content scroll views, the old top and bottom layout guides, unwind segue
  members, `transitionFromViewController:toViewController:...`, archiving
  (`encodeWithCoder:` and `initWithCoder:` with the system's keys) and
  loading the view from the controller's nib, its storyboard's nib or the nib
  named after its class.
- Kinds of presentation: `UIPopoverPresentationController` (made at once for
  the popover style; in a compact width it becomes a form sheet, or what its
  delegate says, and back when the width grows), `UISheetPresentationController`
  and its detents (medium, large and custom ones with generated names),
  `UIViewControllerTransition`'s system transitions, and
  `UIPercentDrivenInteractiveTransition`, which an interaction controller
  given by a transitioning delegate uses to drive the animator's animations;
  `UIPopoverBackgroundView` (its arrow members must be overridden),
  `UIPopoverController` and `UIStoryboardPopoverSegue` through popover
  presentations, and a presentation controller's content-container answers.
- `UIAlertView` and `UIActionSheet`: their buttons, text fields and
  delegate calls; shown through an alert controller over the key window.
- System controllers with no service behind them, which report it: no image
  picker source, camera or flash is available (choosing a source raises),
  `UIVideoEditorController` can edit nothing, the dictionary defines no term,
  and `UIActivityViewController` offers no activity; `UIActivity`,
  `UIActivityItemProvider` (working out its item when asked),
  `UIActivityItemsConfiguration` (item providers, metadata and preview
  blocks), `UISearchSuggestionItem` and `UISearchContainerViewController`
  keep what they are given.
- `UIPageViewController`: one or two pages as children, laid out along the
  spine, the page counts the style and spine need, and curling pages turned
  by a pan or a tap through the data source and delegate. An animated change
  slides the pages in either style; the curl itself is not drawn. A page turned on screen hears that it
  appears, and the one it replaces that it disappears, each once.
- `UIDocument`: reading and writing its file in a queue of its own (data, or a
  file wrapper for a package), the file type from the extension, the
  document's state and its notification, change counting from the app and
  the undo manager, saving unsaved changes on close, reverting, and file
  access one block at a time; activity state and renaming from the title.
- `UIManagedDocument`: a main-queue context over a private-queue parent that
  owns a SQLite store in the package's `StoreContent` folder, with Core Data
  loaded at run time.
- Document browsers, pickers and menus: their defaults and modes, revealing,
  renaming and importing next to a file, the opening animator, browser
  actions, document view controllers that open their document and offer
  undo and redo, launch options and document properties. There is no Files
  service, so nothing is listed or picked, and `UIDocumentInteractionController`
  has no previews (presenting one answers no) or apps to open in.
- System pickers with no service behind them, which show nothing and choose
  only what the program sets: the color picker and well, the font picker
  and its configuration, `UICloudSharingController` (no iCloud), and
  `UIScreenshotService` (no screenshots). `UISearchDisplayController`
  raises when made, as the system does for current SDKs.
- Collaboration mode restrictions, zoom transition options (transitions run
  without animation, so the providers are not asked), and the split view
  layout environment trait class.
- A controller's focus answers, key commands, inert 3D Touch previewing, property updates, and the
  content-unavailable configuration and its updates; spring-loaded alerts and
  action identifiers.
- Arrangement view controllers (iOS 27.1): a primary and a secondary child,
  laid side by side by a split arrangement from their dimension ranges, or
  stacked by an overlay arrangement. They follow the declarations and
  documentation only, as the reference system (27.0) does not have them.
- How they look on screen: see "Bar items, sheets and popovers on screen".

- Dynamics: `UIDynamicAnimator` (for a reference view or a collection view
  layout, stepping sixty times a second on the main run loop, pausing once
  every item has rested a quarter of a second and telling its delegate),
  `UIDynamicBehavior` with children and actions, `UIGravityBehavior` (1000
  points a second squared per unit), `UIPushBehavior` (continuous and
  instantaneous, offset from centre), `UIAttachmentBehavior` (springs, rods,
  ropes, slides, pins and welds), `UISnapBehavior`, `UICollisionBehavior`
  (reference bounds, line and path boundaries, item contacts, delegate
  reports), `UIDynamicItemBehavior`, `UIFieldBehavior` (every kind and
  custom blocks, over a `UIRegion`) and `UIDynamicItemGroup`; the simulation
  is `DynamicsWorld` in UIKitPrivate. Items collide as their unrotated bounds
  rectangles, whatever their `collisionBoundsType`.
- `UIRegion`: circles, rectangles, inverses, unions, differences and
  intersections, copying and archiving. Mac Catalyst 27.0 gives odd answers
  for some combinations (an intersection of a circle and a rectangle holding
  points outside the circle, a union with an empty region holding nothing);
  these follow plain set rules instead.
- Motion effects: `UIMotionEffect`, `UIInterpolatingMotionEffect` (numbers
  and geometry values interpolated along the tilt) and `UIMotionEffectGroup`
  (values on one key path added), copying and archiving, and a view's
  `motionEffects`. Mac Catalyst answers nil for every offset and for a copy;
  these follow the documented iOS behaviour. There is no device motion, so
  effects never move a view.
- `UIAccelerometer` and `UIAcceleration`: with no accelerometer, the
  delegate hears, at the update interval (held between a hundredth of a
  second and a second), of a device held still and upright in the
  interface's orientation. Mac Catalyst never calls it. Swift cannot use
  these obsoleted classes, so they are written in Objective-C.
- Feedback generators (`UIImpactFeedbackGenerator`,
  `UINotificationFeedbackGenerator`, `UISelectionFeedbackGenerator`,
  `UICanvasFeedbackGenerator`): kept as interactions of their view; there is
  no haptic engine, so feedback does nothing.
- `UIUpdateLink`, `UIUpdateInfo` and `UIUpdateActionPhase`: an enabled link's
  own timer starts each update at its preferred rate, and actions run in
  phase order while the link's view is in a window. The low-latency phases
  are skipped and never confirmed. Mac Catalyst does not have these classes;
  they follow the iOS documentation.
- `UIEventAttribution` (the report endpoint from the main bundle's
  `NSAdvertisingAttributionReportEndpoint`) and `UIEventAttributionView`
  (takes no touches).
- Accessibility: `UIAccessibilityElement`, `UIAccessibilityCustomAction`,
  `UIAccessibilityCustomRotor` with its search predicate and item result,
  `UIAccessibilityLocationDescriptor`, the description properties on
  `NSObject` (kept), and the focus, action, hit-test and container methods,
  which give the system's defaults. No assistive technology runs: posting a
  notification does nothing, the focused element is nil, every "is running"
  or "is enabled" query answers no except video autoplay and shake to undo,
  which are on by default, Guided Access requests are refused (after a turn
  of the main queue, as the system does), and Zoom calls do nothing. Screen
  conversion uses the view's window; a view in no window keeps its
  coordinates.
- Interactions: drag and drop within the process. `UIDragInteraction`,
  `UIDropInteraction`, `UIDragItem` and the session protocols run a drag that
  begins with a long press on the source, or that a platform layer drives
  (`_compatBeginDragAtLocation:`, `_compatMoveDragToLocation:`,
  `_compatDropDrag`): the source's items, the lift and its previews, the
  drop targets found by hit-testing with their enter, update, exit, perform,
  conclude and end calls, the operation a proposal resolves to, and object
  loading from the dropped items. `UISpringLoadedInteraction` activates a
  target held under a drag; the previews (`UIPreviewParameters`,
  `UIPreviewTarget`, `UITargetedPreview`, `UIDragPreview` and their drag
  forms, URL previews and text line outlines) keep their values as the
  system's do. `NSItemProvider`'s UIKit additions. `UIShape`,
  `UIResolvedShape` and `UIShapeResolutionContext` resolve shapes against
  content bounds. `UIHoverStyle` and its effects, a view's `hoverStyle`,
  `UIHoverGestureRecognizer`.
  `UIPointerInteraction` asks its delegate for regions and styles as hover
  events of a pointer move over the views: the interaction nearest to the front
  that gives a region has the pointer (`PointerEffects.swift`). A highlight,
  lift, hover or automatic effect draws a light plate, and a raised one a
  shadow, over the view in the effect's shape; a lift, and a hover effect that
  prefers scaled content, show a larger copy of the view in its place. A view's
  `hoverStyle` and a
  button's `isPointerInteractionEnabled`, with its style provider, make a
  pointer interaction of their own. `UIPointerStyle`, `UIPointerRegion`,
  `UIPointerShape`, the pointer effects and accessories keep the system's
  values, equality and descriptions; a scene's `pointerLockState` is never
  locked. The focus environment of views and controllers (parents,
  preferences, containers, items in a rectangle, effects and groups),
  `UIFocusSystem` per window scene, `UIFocusGuide`, `UIFocusUpdateContext`,
  `UIFocusAnimationCoordinator`, `UIFocusEffect` and `UIFocusHaloEffect`,
  `UIFocusMovementHint` and `UIFocusDebugger`, whose commands give text.
  `UIKey`, `UIPress`, `UIPressesEvent` and the press methods of
  `UIResponder`, which pass presses on to the next responder ("Events other than
  touches" below has how they and focus work).
  `UIPasteConfiguration` (the types a class reads, secure coding), a
  responder's `pasteConfiguration`, `UIPasteControl` and its configuration.
  `UIToolTipInteraction` and a control's `toolTip`, whose tip shows near the
  pointer once it has been still for a second (`ToolTips.swift`),
  `UIBandSelectionInteraction`,
  `UILargeContentViewerInteraction` and a view's large content values,
  `UIPencilInteraction` with its taps, squeezes and hover poses,
  `UIScribbleInteraction`, `UIIndirectScribbleInteraction`, `UIHinge` and
  `UIHingeInteraction`, `UIScrollEdgeElementContainerInteraction` and
  `UIWindowSceneDragInteraction`.
- Views, events and layout: `NSValue`'s geometry boxes; a view's semantic
  content attribute and layout direction, anchor point and content scale
  (the layer's), `coordinateSpace`, `frameInView:`, `endEditing:`, resizable
  snapshots, property updates (`setNeedsUpdateProperties`, run before
  layout) and restoration identifier; an event's buttons and the touches it
  gives a recognizer, `UIEventButtonMaskForButtonNumber`; a touch's precise
  locations and azimuth (a finger's); remote-control commands passed up the
  responder chain; recognizers' allowed touch types, one type at a time,
  the event filter (the recognizer's, then the delegate's), the view's say in
  beginning, archives, a tap's required buttons, a pan's scroll types (kept)
  and the taps before a long press; a scroll view's content and frame
  guides (a sized content guide sets the content size), visible size and
  edge effects (kept); a layout guide's `frameInView:`; tracking guides'
  constraint sets (kept); a view's layout regions (safe area, margins
  and readable content, with corner adaptation, which Mac Catalyst windows
  never need; their insets, directional insets and cached guides) and bar
  regions, a strip inside the safe area written from the documentation; no
  reserved regions, as a Mac has neither hinge nor occlusion; appearance
  proxies, which record setters, answer what they recorded and apply it
  when a view enters a window (most specific proxy last, containment by
  views and controllers, traits) without overriding properties the program
  set, and reach bar items when their bar enters a window; a responder's
  Touch Bar, kept once `makeTouchBar` makes one.

- Text input and editing: the standard editing actions of `UITextField` and
  `UITextView` (`canPerformAction:withSender:` for cut, copy, paste, delete,
  select and select all by first responder, editability, selection and
  secure entry, and the actions themselves on `UIPasteboard`); editing with
  fingers and a pointer (a tap or a click places the insertion point, two
  select a word, three a paragraph or all of a field, a hold carries the
  insertion point, and drags select, by words after a double click, move an
  end of the selection or, with Shift, extend it), the insertion point and
  selection views while editing, the clear button, and secure entry's effect
  on the other traits and on the first thing typed; a search bar's field,
  cancel, scope, bookmark and results list buttons as views, with the calls to
  its delegate and to its search controller;
  `UIEditMenuInteraction` and `UIEditMenuConfiguration` (the menu is built
  from the delegate or the suggested actions, and shown as a row of buttons
  in the window of the view, in a look of our own, until a choice, a touch
  elsewhere in the window or the view leaving it), `UIMenuController` and
  `UIMenuItem` over it; `UIFindInteraction` with a find bar at the foot of
  the view (count, next and previous, options and replacement), which goes
  along when the view moves,
  `UIFindSession`, `UITextSearchingFindSession` (searching, ordering,
  highlighting, replacing one or all) and `UITextSearchOptions`, with
  `UITextView` searchable through the Objective-C and Swift protocols and
  `findInteractionEnabled`; `UITextInputMode` (the preferred language and
  emoji), `UITextInputAssistantItem` (empty groups), `UITextInputContext`,
  `UITextInputPasswordRules`, `UITextPlaceholder`, `UIDictationPhrase`,
  `UILexicon`, `UIInputSuggestion` and the conversation context classes;
  `UIInputView`, `UIInputViewController` (its proxy has no document,
  the lexicon comes back empty), a responder's input views and assistant
  item, the keyboard layout guide (the keyboard is always away; tracked
  constraints are turned on only in a window); `UISearchTextField` and
  `UISearchToken` (a token stands for one character before the text, and is
  drawn as a rounded box with its icon and name), and a search bar's `searchTextField`, which holds
  its text and placeholder and shares its input traits with the bar; `NSShadow`, drawn under text by string drawing
  and TextKit; `NSTextAttachment` (data, picture, bounds, view provider
  classes by file type), `NSTextAttachmentViewProvider` and attachment
  strings, their room, pictures and views in laid out text; hyphenation where
  the user's language has a dictionary (the hyphen is drawn, and is no glyph
  of the layout manager as the system's is, and Core Foundation's dictionary
  leaves out some places the system breaks at: "ternation-al" here where the
  system has "terna-tional"); `UITextItem`: links, attachments
  and tags of a text view that is not edited, used through its delegate, and
  the links, phone numbers and addresses `dataDetectorTypes` asks for;
  `UITextInteraction`, `UITextSelectionDisplayInteraction`
  with `UIStandardTextCursorView`, `UITextCursorDropPositionAnimator`,
  `UITextFormattingCoordinator` (no font panel), `UITextItem.MenuConfiguration`
  and its preview, `UIWritingToolsCoordinator.Context`, the `NSString`
  drawing and sizing methods that take a font (laid out through the
  attribute ones; the font shrinks a point at a time), attribute fixing of
  mutable attributed strings (fonts and stray attachments),
  `UITextDragPreviewRenderer` (the picture and line rectangles of dragged
  text), the `UITextFormattingViewController` configuration classes, and
  attributed strings as plain text documents and item provider data (plain
  text and archived strings); the interaction state,
  paste configuration, sizing rule and drag options of text fields and views.
  Standing in for what cannot be done here: `UITextLoupeSession` begins no
  session, `UIWritingToolsCoordinator.isWritingToolsAvailable` is NO and the
  coordinator stays inactive, starts no text effects and shows no grammar
  suggestions, searches run at once on the main thread, the assistant item has none of the system's shortcut
  groups, `UITextFormattingViewController` shows an
  empty view, and RTF, RTFD, HTML and web archive documents end in an
  error.

## Declared, not written

The rest of UIKit's public Objective-C interface is declared by generated
headers, `include/UIKit/UIKitDeclared*.h`, with their implementations in
`Sources/UIKitDeclared.m`. `Scripts/generate-uikit-declarations.py` writes
them from the ABI inventory's scans of the SDK (`Scripts/abi-inventory`; run
`scan` for `arm64-ios` and `arm64-maccatalyst` first):

    python3 Scripts/generate-uikit-declarations.py . --values Frameworks/UIKit/Constants.tsv

Only names, types and layouts come from the scans. What the hand-written
headers declare is left out, so writing behavior by hand and running the
generator again shrinks the output.

The declarations' parameter names, types, typedef names, nullability and
lightweight generics are read from the compiler's parse of the SDK's headers,
and their availability from the reference scans of
`Scripts/check-framework-abi.sh` for iOS and Mac Catalyst
(`.build/abi-coverage/<target>/reference/UIKit.json`). Where a type is not
declared here, the declaration falls back to its type encoding; the generator
counts those and lists them in `.build/uikit-declared-unsupported.txt` (two
are left: AppKit's `NSToolbarItemIdentifier` constants). What the SDK makes
unavailable on Mac Catalyst is built for it here, so that unavailability is
left out.

The attributes that decide how Swift isolates and imports a declaration come
from the same parse: `NS_SWIFT_UI_ACTOR`, `NS_SWIFT_NONISOLATED`,
`NS_SWIFT_SENDABLE`, `NS_SWIFT_DISABLE_ASYNC`, `NS_SWIFT_ASYNC_NAME` and the
like on classes, protocols, members and constants, and `NS_NOESCAPE` on a
parameter. A member of a main-actor category of a class that is not on the
main actor (the accessibility categories of `NSObject`) carries the attribute
itself, because the generated category is one per class. The compiler's type
of a block does not say where an attribute stood inside its declarator, so
those (`void (^NS_SWIFT_UI_ACTOR handler)(void)`, `void (NS_NOESCAPE ^)(void)`)
are placed from the SDK's declaration, found by the header and line of its
reference scan record, as a block property's parameter names are; one that
cannot be placed is counted and listed in
`.build/uikit-declared-unsupported.txt` (none now).
`Tests/Headers/IsolationAttributes.swift` pins the diagnostics Swift gives
for them, against the SDK's UIKit and this one, and
`Tests/IsolationAttributeTests.swift` what a program sees.

`Scripts/sync-header-availability.py` does the same for the hand-written
headers: it rewrites their iOS and Mac Catalyst availability from a coverage
report and lists what it cannot place.

The stub policy:

- A method or function with no behavior yet stops the program with a message
  naming the class and selector. It does not return a guess.
- A settable property of a category is plain storage, kept with associated
  objects; a read-only one answers zero or nil. A new class's properties are
  synthesized.
- A class that the SDK says conforms to a protocol the hand-written headers
  leave out adopts it in a generated category, and the protocol's required
  methods that nothing in the class or its superclasses declares are stubbed,
  so `conformsToProtocol:` does not promise a selector that is missing.
  `UICoordinateSpace` is not adopted (the scan has no definition of it).
- A member the SDK declares again on a subclass gets no stub when a
  hand-written superclass declares it, so the subclass inherits the behavior
  (the initializers of `UIPasteControl`). The hand-written headers declare
  the others again themselves: the archive initializers of collection and
  table views, cells and header-footer views, the table view controller's
  nib initializer, a `UILabel`'s `userInteractionEnabled`, a `UISearchBar`'s
  `tintColor` and `inputAssistantItem` (the field's, as on Mac Catalyst
  27.0), and the typed `delegate` of the image picker and video editor.
- `NSCoding` is adopted that way too: a Swift subclass of `UIView` or
  `UIViewController` that has its own initializers must provide
  `init(coder:)`, as with the system's UIKit.

Constants: the values of the exported constants are in `Constants.tsv`
(name, kind, value). They were read by `dlsym` from the system's own Mac
Catalyst UIKit on Darwin 27.0 (black-box, through the public symbol names),
and a name that library does not export is marked `MISSING` there. The
geometry functions (`NSStringFromCGRect`, `UIEdgeInsetsFromString` and the
others) are written by hand in `Sources/UIGeometry.m` and tested against the
system's output in `Tests/GeometryTests.swift`.

The header-only helpers are `static inline` functions and `static const`
values, as in the SDK, and `UIKit.apinotes` gives them the SDK's Swift names:
the make functions are the structures' initializers, the orientation tests
and `UIFloatRange.isInfinite` are properties (`UIDeviceOrientation.isFlat`),
the equality tests and `UIPointerAccessoryPositionMake` are private to Swift,
and the deprecated `NSUnderlinePattern…`, `NSUnderlineByWord` and
`UITextWritingDirection…` constants are Objective-C only. `CGRect.inset(by:)`
and the text forms on `NSCoder` (`NSCoder.string(for:)`, `NSCoder.cgRect(for:)`,
`NSCoder.uiEdgeInsets(for:)` and the others) are written in the overlay,
emitted into the client, because the compiler maps a C function onto another
module's type only from Apple's SDK; the overlay also keeps
`UIEdgeInsetsInsetRect`, `NSStringFromCGRect`, `CGRectFromString` and the like
as obsoleted names that point to them, as the SDK's renaming does. For the
same reason the overlay declares `CTTextAlignment.init(_:)` over
`NSTextAlignmentToCTTextAlignment` (`Sources/Overlay/TextAlignment.swift`,
pinned by `Tests/Headers/TextAlignmentNames.swift`); `NSTextAlignment.init(_:)`
is on UIKit's own type and comes from the header.
`UIGeometry.h` brings in the insets and
offsets, `UIPointerAccessory.h` declares the pointer accessory,
`NSAttributedString.h` declares `NSUnderlineStyle` and its older names, and
`UI_USER_INTERFACE_IDIOM()` gives the device's idiom. The helpers and
constants carry the SDK's availability.
`Tests/GeometryFunctionNameTests.swift` and `Scripts/test-uikit-headers.sh`
(Objective-C programs and Swift `-verify` checks in `Tests/Headers`, run
against the SDK's UIKit and this one) pin them.

UIKit is a `[system]` module for whoever imports it, as the SDK's is:
`include/module.modulemap` says so, and the `SystemModule` file makes
`Scripts/build-implemented-framework.sh` write the attribute into the built
framework's module map. Two things follow for a client. Swift takes an
`NSUInteger` in the headers as `Int` (counts, indexes, and the raw value of a
typed constant such as `UIBackgroundTaskIdentifier`), where it used to be
`UInt`; only the raw values of `NS_ENUM` and `NS_OPTIONS` types stay `UInt`.
Source written against the earlier module with `UInt` for those needs `Int`
now, as it does against the SDK. And the compiler no longer reports warnings
from UIKit's own headers in a client's build (nullability, deprecation and the
like), whether the client is Swift or Objective-C with modules: a mistake in a
header shows only where the headers are included as text, as UIKit's own
Objective-C sources include them, or with `-Wsystem-headers`.

UIKit's own Swift is compiled without the attribute: the build script writes
it into the module map after the Swift is compiled, and the package's
`PackageHeaders/module.modulemap` does not have it. There `NSUInteger` is
`UInt`, and that is what the implementations take and give. It matters to the
Objective-C runtime: Swift writes a member's type encoding from its Swift
type, so an `Int` member would be signed (`q`) where the system's is unsigned
(`Q`), and key-value coding would give -1 for the largest unsigned number.
A client that sets -1 through the `Int` interface sets that largest number,
which the recognizers and a text container keep as given, a tab bar
controller ignores, and no glyph has as its index; other indexed members
still stop the program on a number past the largest `Int`.
`Tests/UnsignedIntegerTests.swift` pins those edges, the encodings of the `NSUInteger` members and the key-value coding
against the system's, and `Tests/Headers/UnsignedIntegerTypes.swift` pins the
Swift types against the SDK's UIKit and this one. One difference is left: a
client of the Swift package (not of the built framework) still sees `UInt`.
`+[UIBarButtonItemBadge badgeWithCount:]` takes a signed number (`q`) in
the system's UIKit on Mac Catalyst 27.0 although its header says
`NSUInteger`, and so it does here: Objective-C implements it
(`Sources/UIBarButtonItemBadgeCount.m`), a negative count is kept and shown,
and the text is written for the locale (`Tests/BadgeCountTests.swift`).

Every method of every class this framework implements was compared with the
system's method of the same class and selector on Mac Catalyst 27.0, for the
selectors the SDK's headers declare: 7969 type encodings are the same and 63
differ. None of the 63 changes how a call is made; a method signature read
from the runtime shows them. They are left because Swift writes an
encoding from the Swift type and each would need an Objective-C method in
its place:
- `hash` of 50 classes is signed (`q`) where the system's is unsigned (`Q`):
  Swift's override of `NSObject`'s `hash` is an `Int`. The system's own
  classes written in Swift (`UICornerRadius`, `UICornerConfiguration`,
  `UIBarMinimization`) are signed too.
- `lineBreakMode` and `setLineBreakMode:` of `NSParagraphStyle`,
  `NSMutableParagraphStyle` and `NSTextContainer` are signed (`q`), as the
  SDK's `NSLineBreakMode` is; the system's are unsigned (`Q`).
- `CGPath`, `setCGPath:` and `bezierPathWithCGPath:` of `UIBezierPath` mark
  the path constant (`r^{CGPath=}`), which the system's do not.
- `contentInsets` and `setContentInsets:` of `NSCollectionLayoutItem` and
  `NSCollectionLayoutSection` name the SDK's `NSDirectionalEdgeInsets`; the
  system's name a structure of its own with the same four numbers.
- `-[UITextDragPreviewRenderer adjustFirstLineRect:bodyRect:lastLineRect:textOrigin:]`
  lacks the `inout` mark (`N`) on its three rectangles.

Core Image's `CIColor` and `CIImage` initializers that take UIKit objects, and
`UNNotificationResponse.targetScene`, are written by hand over those
frameworks' public headers (`CIColor+UIKitAdditions.h` and the others of that
name); the image initializer takes the bitmap as it is, without the image's
orientation and scale, as the system's does on Mac Catalyst 27.0
(`Tests/CoreImageTests.swift`).

Against the SDK's declarations (`Scripts/test-uikit-abi.sh`), what is left is
the same on Mac Catalyst arm64 and on iOS arm64: 4 differences, which are 2
missing declarations and their 2 symbols. No declaration differs.
All are listed in `Tests/ABI/known-gaps-<platform>.txt` and here:

- Missing symbols: the two constants below. The 58 initializing entry points no
  compiler emits (see "Swift API") are counted apart.
- Missing data: `UIPasteboardOptionConcealed` and
  `UIWindowSceneSessionRoleCameraCaptureAccessory`. The SDK introduces the
  first in iOS 27.3 and the second in iOS 27.1, no installed runtime exports
  them, and their values cannot be observed.
- On Mac Catalyst only: what UIKit adds to AppKit's
  `NSToolbarItem`, `NSMenuToolbarItem` and `NSSharingServicePicker…Item`,
  and `NSUIViewToolbarItem`, UIKit's own subclass of `NSToolbarItem`. They
  are declared over this repository's AppKit headers
  (`NSToolbar+UIKitAdditions.h`, `NSTouchBar+UIKitAdditions.h`) and written
  in `Sources/NSToolbarUIKitAdditions.m`, and for that UIKit is linked to
  this repository's AppKit on Catalyst (`Dependencies.macabi`). The headers
  compile together: the types the SDK's two frameworks share (the text
  system, Auto Layout, the collection layouts, the diffable snapshot,
  `NSDirectionalEdgeInsets`, the attributed-string keys) have one
  declaration on Catalyst, UIKit's, as in the SDK, and AppKit's headers
  declare them for macOS only (`Scripts/test-appkit-catalyst.sh` compiles the
  two umbrella headers together, in either order, as text and as modules).
  A program loads both, and a class name is then the class of whichever
  image the Objective-C runtime saw first, AppKit's. The classes whose name
  matters, because an archive or Foundation's attribute conversion looks them
  up by it, are therefore in frameworks under both kits: `UIFoundation`
  (paragraph styles, tab stops, shadows, lists, blocks, tables and
  attachments), `CollectionViewCore` and `CoreAutoLayout`
  (`Tests/SharedClassTests.swift` checks it). Sixteen classes are still
  implemented by each kit: `NSDataAsset`, `NSTextStorage`, `NSLayoutManager`,
  `NSTextContainer`, `NSTextRange`, `NSTextSelection`,
  `NSTextSelectionNavigation`, `NSTextElement`, `NSTextParagraph`,
  `NSTextListElement`, `NSTextContentManager`, `NSTextContentStorage`,
  `NSTextLayoutManager`, `NSTextLayoutFragment`, `NSTextLineFragment` and
  `NSTextViewportLayoutController`. UIKit's own code and programs linked to
  it get UIKit's by symbol. What does not work on Mac Catalyst is looking one
  up by name: `NSClassFromString`, or reading a text storage, layout manager
  or text container that was archived by itself back as UIKit's class.
  They lay text out with each kit's own engine (`UIKitPrivate`,
  `AppKitPrivate`), which has to move under both kits with them.
  `Scripts/test-uikit-coretext.sh` prints how many there are.
  What the additions do is written from `Tests/CatalystToolbarAdditions.m`,
  the record of what the system's do on Mac Catalyst 27.0, which
  `Scripts/test-appkit-catalyst.sh` runs with the system's UIKit and AppKit
  and `Scripts/test-uikit-coretext.sh` with this repository's two: what an
  item made from a bar button item takes from it (its name as label and
  help text; a border with a picture, an action or a menu; the target only
  with an action; each system item's own name and symbol, whatever title
  and image it was given; a menu toolbar item for a menu; an empty picture
  of one point for an item with nothing to show), that a space, the page
  curl and an unknown system item raise, that `itemMenuFormRepresentation`
  and `itemMenu` are nil until set and copy what they are given, that the
  sharing items keep their `activityItemsConfiguration` as it is, that a
  copy of an item has none of the three, that `NSUIViewToolbarItem` is a
  toolbar item whose view is set with `setUIView:`, and that `UIResponder`
  adopts `NSTouchBarProvider`. Not in the record, because the system's view
  item cannot be made in a program with no running application: a bar
  button item with a custom view gives an `NSUIViewToolbarItem` showing that
  view, as Apple documents since macOS 13
  (`Tests/ToolbarAdditionsTests.swift`), with nothing else taken from the
  bar button item. The two system items the SDK does not name (100 and 101,
  which the system makes items from) raise here, as every other unnamed
  number does. `apple.writing.tools`, the Writing Tools item's symbol, has
  no drawing in the symbol library, and is drawn here as a pencil with a
  spark.
- Differing declarations: `UIApplication`'s `statusBarHidden`,
  `statusBarOrientation` and `statusBarStyle` are read-only in a category of
  their own instead of the class's interface, and
  `UITabBarController.selectedViewController`,
  `UIViewController.parentViewController` and
  `UIPrintFormatter.printPageRenderer` are in categories too, with their
  accessors written in Objective-C so that the runtime reports their
  attributes as the system's does (see "Property attributes at run time").
  `UICommand` declares `init` (the SDK makes it unavailable) so that
  `UIKeyCommand` can override it in Swift; `UIKeyCommand.action` is not
  nullable; `UIAccessibilityCustomRotorSearchPredicate.currentItem` is
  nullable, as a new predicate has none;
  `UIMenu`, `UICommand`, `UICommandAlternate`, `UIContextMenuConfiguration`
  and `UIMenuSystem` have an extra designated initializer, which their
  factories and Swift's initializers call.
  The update link classes are declared without Mac Catalyst's
  unavailability; the factories
  of the feedback generators, the attachment behaviour and the update link
  are declared in categories, so that Objective-C makes each an instance of
  the class it is sent to.

## Events other than touches

Whatever delivers touches delivers the other events by the same call,
`-[UIApplication sendEvent:]`, which finds the window, and tells the time with
`_compatAdvanceTimeTo:`. Each kind has a maker next to that of touch events:

| Event | Made by | Goes to |
| --- | --- | --- |
| Key press | `_compatPressWithKey:timestamp:`, `_compatEventWithPresses:timestamp:` | the first responder of the key window, and the press recognizers from it up |
| Hover | `_compatHoverEventWithTouch:distance:` | the hover recognizers under the pointer or pen |
| Scroll | `_compatScrollEventWithWindowLocation:delta:discrete:phase:timestamp:` | the pan recognizers under the pointer that allow its kind, scroll views' among them |
| Trackpad pinch and turn | `_compatTransformEventWithWindowLocation:scale:rotation:phase:timestamp:` | the pinch and rotation recognizers under the pointer, scroll views' among them |
| Shake | `_compatMotionEventWithSubtype:phase:timestamp:` | the first responder of the key window |
| Remote control button | `_compatRemoteControlEventWithSubtype:timestamp:` | the first responder, between `beginReceivingRemoteControlEvents` and its end |
| Better pencil values | `_compatEstimationUpdateEventWithTouches:timestamp:` | the view and recognizers of the touch |

A key press that every responder passes on then does the first of these that
applies: what the first responder or the focused item does with keys of its own
(the internal protocol `KeyEventHandling`, which other views can adopt; a compact
date picker's fields step and move with the arrows by it), a key command that
wants priority over the system, typing and moving the insertion point in a text
input, a move of focus (Tab between focus groups, arrows within one), another key
command, a command of the main menu, typing into a plain `UIKeyInput`. On Mac
Catalyst the menu bar takes its shortcuts before the program sees the key; here,
as on iOS, the responder chain comes first. A held key repeats; in an open menu
only the arrows do, and a key stops once a menu opens or closes under it.

A shake that every responder passes on asks whether to undo or redo what the first
responder's undo manager has last, unless `applicationSupportsShakeToEdit` is off.

At a focused row or item Return does what a tap does, and Space only selects or
deselects. Taps and Return also perform the primary action
(`tableView:performPrimaryActionForRowAtIndexPath:` and the collection view's).

Focus moves by those keys and by requests, and once something has it, along with
the first responder. A trackpad's scroll stays with the window it began in. How the keys and the focus values
behave was observed on Mac Catalyst 27.0; the way focus, hovering and scrolling
move follows the documentation, since a program cannot make those events there,
and the system moves focus only in the program in front.

## Dragging, dropping and focus

A long press on a view with an enabled `UIDragInteraction` lifts it and the drag
follows the finger to the drop interactions under it in the window it began in.
Taps of other fingers add items, and no gesture of theirs calls the drag off. A
program can keep a drop session, or a list's coordinator, and read and load its
items after the drop. What repeats while the finger is still (scrolling at an
edge, a spring-loaded row about to open) runs as the application's time goes on
(`_compatAdvanceTimeTo:`). How long the lift takes, how fast an edge scrolls and
how small the preview gets are our choice: nothing documents them, and a program
cannot make touches on the system it was compared with.

Tables and collection views (`ListDragAndDrop.swift`, `TableDragAndDrop.swift`,
`CollectionDragAndDrop.swift`) drag the row their drag delegate gives items for
(the other selected rows do not come along by themselves), and drop through a
coordinator, whose items land in rows, in rectangles or in placeholders until
their data has loaded. Placeholders at one place come in in the order they were
added, whichever is committed first. (On Mac Catalyst 27.0 a collection view
does not keep that order when a middle one of three or more is committed first;
a table does.) A list without a drop delegate takes no drops.

Under a drag that proposes to insert, the section's cells are drawn where the
drop would have them
(`ListDropGap.swift`); their frames stay. Data a drop session loads for longer
than half a second shows its progress
with a button to cancel, unless `progressIndicatorStyle` is none.

Text fields and text views (`TextDragAndDrop.swift`) drag their selection, and
move it within the view, copy it elsewhere, or insert what is dropped, as their
`textDragDelegate` and `textDropDelegate` say. `UITextDropProposal` chooses what
the text replaces. Text that takes time to load goes in where it was dropped,
also when the dragged text was taken out before it. An item's local object goes
in place of what its provider holds where it is a string, an attributed string,
which keeps its attributes in a text view, or an address. What the delegates are
asked, and with what, was observed on Mac Catalyst 27.0.

Cells of tables and collection views can have focus (`ListFocus.swift`). The
arrows go on to rows out of sight, which the list scrolls to; a focused cell
that is scrolled out of sight stays in the list and keeps focus. `allowsFocus`,
`selectionFollowsFocus`, `remembersLastFocusedIndexPath` and the delegates'
answers count. When the focused item leaves its window, is hidden or can no
longer have focus (disabled, transparent, or taking no
interaction), focus moves
on at the main queue's next turn: near the same path in a list, else to an item
of the nearest view around it that has one. A controller with
`restoresFocusAfterTransition` gives focus back to the item it had last. Which
cells can have focus and where a list sends it were observed; the rest follows
the documentation.

## Bar items, sheets and popovers on screen

What bars and presentations do with the members that say how they look and act.
"Observed" is on Mac Catalyst 27.0; the tests are `TabAccessoryTests`,
`BarItemDrawingTests`, `ItemGroupTests`, `SheetTests`, `TabOverflowTests` and
`MenuElementTests`.

- `UITabBarController`: the bottom accessory over the bar or in its row, with
  the trait that tells its content which; `contentLayoutGuide`; the bar made
  small by the user's scrolling as `tabBarMinimizeBehavior` says (when it does
  was observed for the program's scrolling only, and its look is ours); the
  prominent tab apart from the others; a chosen group selects its default
  child. A bar the program hid through its own `isHidden` is shown in a
  compact width when a controller with `hidesBottomBarWhenPushed` leaves the
  stack, and stays hidden in a regular one, as observed.
- Bar items: images, badges and tints drawn as the item says;
  `paddingRemoved`; a drag of the
  program held over an item with `springLoaded` does its action. The highlight
  the system shows meanwhile is not drawn: a program cannot observe it.
- Navigation items: item groups, which are shown by their `representativeItem`
  where the bar has no room, the last first; center groups, the overflow button
  with the items that do not fit and `additionalOverflowItems`,
  `overflowPresentationSource` and the title menu, with a header and commands
  for the `documentProperties`, and renaming in the title through the
  `renameDelegate` (`BarRenamingTests`). Short
  of room, the last group is its representative and then nothing, before the
  first one changes, as on the system (`BarOverflow.grouping`): with two groups
  of two items there is a width where neither representative shows, and no
  overflow button for what is missing. The widths of titles and the spaces
  between items are this implementation's. The bar hides for a swipe, a tap,
  the keyboard or a compact height when the navigation controller says so, and
  again after the program showed it.
- Sheets have their detents, grabber, corners, dimming, drags and delegate
  calls; popovers their size, arrow side and passthrough views. Both, and a
  presentation controller of the program's own, are in a container over the
  window, which hears of layouts and of its content's preferred size.
  `backgroundEffect` of a presentation and of a detent is drawn behind the
  content. A popover points at its source item, or bar button item, before
  its source view. An animator of the program has the content until it
  completes the transition; the sheet or popover then has it back, until the
  dismissal's animator takes it (`DismissalAnimatorTests`).
- Popovers and sheets ask their delegate for the style and the controller to
  adapt to as the width changes (`AdaptationTests`). A sheet has a page's size
  or a form's as `prefersPageSizing` says, is over its `sourceView`, and grows
  as its content is scrolled past the top when
  `prefersScrollingExpandsWhenScrolledToEdge` says so, as documented. A
  popover is drawn by its `popoverBackgroundViewClass` (`SheetSizingTests`).
  How near the top and bottom a form sheet over its source may come was seen
  in one window only.
- The user arranges a tab bar controller's tabs in the sidebar, after its Edit
  button: he hides the tabs that have `allowsHiding`, and moves those of a
  group with `allowsReordering`. The delegate hears of it when he is done, and
  it is kept in the user defaults under the `customizationIdentifier`
  (`SidebarActionTests`). A program cannot make the system's sidebar edit, so
  its look, when the delegate is told and the saved form are ours.
- `UIMainMenuSystem.Configuration`: see "`UIMainMenuSystem`" above.

Kept, and why nothing reads them:

- `UIBarButtonItem.axisBehavior`, `UINavigationItem.verticalBarCompressionBehavior`
  and `UINavigationController.barContainerBehavior` are newer than the system
  observed, and are about vertical bars, which are not here.
- `UINavigationItem.navigationBarMinimization`: a navigation bar here gets no
  smaller as the user scrolls. The system's does so for touches only, which a
  program cannot make, so it was not observed.
- `UIBarButtonItem.possibleTitles`: the system does not use them either
  (observed).
- `UISplitViewController.preferredSecondaryColumnWidth` and its fraction: they
  do not change the columns beside each other on the system either (observed).
- `UITab.isHiddenByDefault`: it hides nothing by itself on the system either
  (observed), and is for taking the user's arrangement back, which the sidebar
  here has no command for.
- `UISceneConnectionOptions.cloudKitShareMetadata` is always nil: a program is
  opened from an iCloud share by a platform layer.
- `UIWritingToolsCoordinatorAnimationParameters` are never made: the
  coordinator is inactive (Writing Tools is not available here), so it runs no
  animation to describe.

## Missing

What is not written, and what each waits on:

- **No platform layer for it yet.** A second scene, scene storyboards, state
  restoration (accepted, does nothing), remote and local notifications
  (registering for remote ones fails; old local ones are kept, never shown),
  alternate icons, battery and proximity (unknown and off), window scene
  geometry requests (refused), `UIScreen`'s modes, device rotation, drags to
  and from other apps, the system pasteboard, pencil hardware, handwriting
  recognition, hinge sensors, moving scene windows.
- **Not delivered yet.** Touch, press, hover and scroll events are delivered
  ("Events other than touches" above), once something makes them: nothing here
  reads a keyboard, pointer, pen, motion sensor or remote control, which is
    for a platform layer. Focus is not drawn (effects are kept). The list of a
  program's shortcuts that holding Command shows is not
  drawn; the titles it needs are kept. Shortcuts are not adapted to other
  keyboard layouts or mirrored for right-to-left ones.
- **Not drawn.** Glass, which the system draws outside the layer tree, so that a
  rendering of its views shows nothing of it to observe. The background effects
  of bars, which draw their background and their titles together. The pointer
  itself, with a style's shape, beam, accessories and latching axes, which is
  for a platform layer (`_compatCurrentStyle`). The paste prompt,
  which asks about what another program copied, while the pasteboard is this
  program's own. A switch's on and off images
  (documented to have no effect). Large titles do not turn into the small one's
  place as they collapse, and search bars and titles do not glide between two
  bars' contents: a navigation bar dissolves from one item to the next. The
  system's own movement has not been recorded, and a program sees only the
  places before and after it.
- **Bars and presentations.** What is only kept, and why, is listed under "Bar
  items, sheets and popovers on screen".
- **Resources.** The system's symbols and compiled asset catalogs are not
  included; symbol images, named colors and data assets come from what a
  program registers.
- **Drag and drop.** Drags to and from other programs, which need a platform
  layer, and from one window of the program to another. Rows in other sections do
  not make room for a drop in one: whether the system's do could not be
  observed, since its rows do not move outside of an app's window. Text
  dragged elsewhere is plain.
- **Archives.** Controllers, windows, bars, text fields, text views and
  search bars read and write the system's keys (see "Archives of controllers,
  bars and text" below). Still missing: system archives whose views are
  private classes, such as a search bar's field, which stand in as plain
  views.
- **Appearance proxies.** On Mac Catalyst 27.0 a proxy's title attributes reach
  the items of a navigation bar as they are drawn, key by key under the item's own,
  and no getter shows them; so it is here. The items of toolbars and tab bars did not
  follow their proxies there, and do here, as documented for iOS, which was not
  compared on a device or simulator.
- **Text.** TextKit 2 lays a vertical container's lines out as the system does
  (see "Known differences in drawing" for what is left), and ends the text
  where a container's height or number of lines does (`runLimitedContainerTests`).
  `NSTypesetter` is no part of UIKit. The magnifier while the insertion point is
  carried is not drawn: its look was not observed, and no public document
  gives it. Dates, flights, addresses, telephone numbers and links are detected,
  with the links the system gives a delegate (`runDetectedDataTests`); the system
  writes them into the text's attributes some time after it was shown, and here
  the text stays as it was. Shipments are not: Foundation's detector has no kind
  for them. Neither detects money or measurements in a text view. The commands
  of a text view for bold, italic and underlined text are not done: on Mac
  Catalyst the font manager decides what a mixed selection becomes, and for the
  font styles no rule was found that gives each observed answer. A
  search bar does not turn its cancel button off by itself while the field is
  not edited (its archive's `UIAutoDisableCancelButton` is kept): the system
  shows no cancel button on Mac Catalyst, where it could be observed.
- **Other frameworks.** Foundation finds UIKit's attribute scope by itself
  only in UIKitCore's image, so name it with `including: \.uiKit`.
- **Swift.** The 61 symbols that need SwiftUI, which is built on UIKit (see
  "Swift API"); `DeveloperToolsSupport.Preview`'s four UIKit initializers
  (see "Swift API").
- **Not in any installed runtime.** `UIPasteboardOptionConcealed` (iOS
  27.3) and `UIWindowSceneSessionRoleCameraCaptureAccessory` (iOS 27.1).

## Known differences in drawing
Compared with the system's UIKit on macOS (Darwin 27.0), Mac Catalyst:
the system
squeezes a line a little to keep a word on it when wrapping, where these lines
break before the word; the system font is not tracked, so its
text is a few percent narrower; a truncated line ends at a different letter.
A text field's line is cut where the system cuts one whose paragraph style
does not tighten, and nothing is squeezed or tightened here. The system
squeezes and tightens by amounts that belong to the font, and no rule was
found for them: in Menlo Regular a whole line of width T is drawn in a room
W, its letters closer, while T is at most 1.05 W, in the tail, head and
middle modes and whatever `allowsDefaultTighteningForTruncation` says, and
with tightening allowed the letters of a cut line are 0.03 of the font size
closer; lines of `n` and of `H` in Menlo Bold, Courier, Monaco, Helvetica,
Helvetica Neue, Times New Roman, Verdana and the system font are cut as soon
as they are half a point too wide, tightening or not; and the discs of a
secure field are 0.039 of the font size closer at 10 points, 0.034 at 14,
0.032 at 17, 0.015 at 20 and 0.014 at 28 when their line is cut with
tightening allowed. A line with a mark that is a
character of its own, over or under a letter, is set lower by the system's
`drawText(in:)`, by a part of the font size that belongs to the font: 0.25 in
Menlo, 0.39 in Helvetica, 0.27 in Times New Roman, 0.33 in Courier, 0.24 in
Georgia, 0.2 in Helvetica Neue and 0.15 in Verdana and the system font,
whatever the mark. Nothing in the fonts' metrics was found to give these, and
nothing is lowered here. The insertion points and selections of a field with
several lines are as much lower in the system, while its drawn lines are not. A
field's line sits where its
first font's line height centers it, not where a label's rounding would.
A cut in the middle keeps the system's letters in most rooms, not all: of
10663 rooms probed with Menlo letters of two sizes, 542 differ. The system
lets a letter stay before the ellipsis a little before half the room holds
it, by an amount that shrinks as more letters stay (eight letters at 28
points before ten at 14: the first from 47.5 points where half the room
holds it from 51, the second from 82.5 not 84.5, the third from 117, the
fourth from 151; eighteen `n` of Helvetica at 20 points: from 60.5, 84, 107
and 129.5 points; 26 discs of a secure field in 100 points: five and four,
here four and five), and ten letters at 14 points before eight at 28 keep
nine and five only from 177.5 points though they fit from 169.
`CTLineCreateTruncatedLine` keeps the two sides equal and does not fit
these, and a room narrower than the ellipsis was not fitted either. The discs of a secure field are the system
font's U+2981, and for text in the system font itself its U+F79A, 7.24 points
across at 17 points; at 28 points they are half a point wider here than in the
system. With the ellipsis of a cut line in the system font, which is not tracked
here, a disc more or fewer can stay. Whether the font shrinks while
the field is edited was not probed. The rectangles of the text, the clear button and the side views
are the system's (`TextFieldLayout`), except that a clear button whose corner
comes out at exactly half a point near the bounds' start (half a point down,
or 0.5, 1.5 or 2.5 across) is moved back to the whole point before by the
system and on to the next here.

`UIFont.lineHeight` is the font's ascent and descent, each taken to the
nearest whole point, as in the system. A line of drawn text
(`size()`, `boundingRect`, `draw(at:)`, `draw(in:)`, labels, fields, buttons
and cells) is as high, except that a system font of 21 points or less has
its descent taken up to a whole point, and that some older fonts get a fifth
of that height more above the line while they have no leading. Those fonts
are a list of PostScript names (Helvetica, Courier, Palatino, Hoefler Text,
Didot, Times-Roman and others in `LineMetrics`) found by measuring every
installed font: nothing in a font's metrics told them from the rest
(Chalkboard-Bold is one and Chalkboard, with the same metrics, is not), so a
font the list lacks is set without it. A layout manager's line adds the
font's leading, and a text view that still has its TextKit 2 layout manager
rounds a system font's descent at every size.

The font of a text style (`preferredFont(forTextStyle:)`, the same at
another size, or one made from its descriptor) is set otherwise, as in the
system: its `lineHeight` is the ascent and the descent unrounded (20.02 for
the body style, where the 17-point system font has 20), its `leading` is
what those leave of the style's distance between baselines (22 for the
body), and its line in drawn text is as tall as the line height under an
ascent taken to a whole point, unless the font is of 21 points or less and
its ascent rounds upward, where it is the system font's line. A text view's
TextKit 2 layout keeps the unrounded height at every size. The styles'
distances between baselines are those observed on Mac Catalyst, where a
style has one size whatever text size is asked for; at the other text
sizes, which the fonts here follow as on iOS, the distance is taken in
proportion to the size, which was not observed. A font that
`UIFontMetrics` scales from a style's font is still that style's. The extra
large title styles have the 36 and 28 points seen on Mac Catalyst at every
text size, since no other was observed.

A text view without text fits one line, to a whole pixel, and its insets
across, with its TextKit 1 layout manager the line fragment padding too. A
caret is a point wide, from a point above its line to half a point below it.
A field without text is as high as its font's line, to a whole point, and at
least 21.5 points. An attributed string without characters measures 14 points
high. A field whose text names several fonts asks for the width its text would
have in the first of them alone. All of these are the system's.

Several lines of drawn text are set as the system sets them. White space at the
end of a line counts in its width, and a line break at the end of the text adds
an empty line. In a text style's font each line but the last is as high as the
style's distance between baselines, so that two lines of the body style are
42.02 points high (22 and 20.02), and `usesFontLeading` adds a font's leading
to every line. Without `usesLineFragmentOrigin` the first line alone is
measured and drawn, on a baseline at the rectangle's origin. Lines that do not
fit the height asked for are left out of the measure, an empty one after the
last line break too, and a label centers the lines that fit it. A field placed
by constraints keeps the size it was laid out at until its intrinsic size is
invalidated, which a clear button, a side view or secure entry does not do.
A paragraph whose line break mode clips or truncates is one line, but in a
label, and a label of one line that wraps by words shows the letters that fit.
A tab with no stop on
its line starts the next one (in TextKit 1 in text that runs right to left too), a container without a height or a width has no end,
a cell that asks for more rows than its table has runs into the text below, and a
font's leading stays as it is where a paragraph changes the height of its lines.
In TextKit 1 a font that stands in for one without a letter has its own height,
and a container whose `layoutOrientation` is vertical has the system's lines, with
the characters of a font for vertical text turned in the middle of them.

What still differs in laid out text:

- A line cut in the middle keeps the letters Core Text keeps, which in some rooms
  are fewer than the system's or others, and an ellipsis is as wide as the font
  has it, where the system squeezes the cut line a little.
- `truncatesLastVisibleLine` cuts the last line of a block and of a cell alone in
  its row, as in the system. It does nothing in a cell beside others: what the
  system cuts there changed with the heights of the other cells and the order of
  their texts, and a dozen tables gave no rule. The system also sets the cut line
  of a block apart from those over it by the block's padding, and does not come
  back from laying out blocks of some heights.
- Spaces at the end of a wrapped line that has no room for them run over the
  line's first letters in a paragraph that runs right to left and is aligned to
  the left in the system's TextKit 1; here the line stays at the edge.
- In a paragraph that runs right to left the system's TextKit 2 keeps a tab past
  the edge on the line it ends, and places some of these lines outside the
  container (150 points to the left of it for a stop at 200), for which no rule
  was found.
- The system stores rare sequences in other fonts than here: a Han character or a
  Devanagari letter with a Latin accent, a joiner alone, a text-style sun in
  Menlo, a letter in an enclosing circle.
- Vertical lines of PingFang, Songti and Menlo can be half a point lower or
  higher than the system's.
- Of two text views that show one text over two containers, the system's second
  has no position at any point, in a window or without one, and its first gives
  the selection rectangles of both. Here each answers for its own part
  (`runLinkedTextTests`). The rectangle around a range of complex text takes in
  the font boxes of the next container's first line in the system, and here
  those of its own container alone. Lines of both directions that are as wide
  stay apart there after the first container; here they are joined.
- `glyphRange(forBoundingRect:in:)` answers other glyphs for some rectangles
  beside the text, and the glyphs of reordered scripts (Devanagari) and of a
  carriage return with its line feed are numbered as Core Text has them.
- Selection rectangles of lines that run right to left in TextKit 1 reach the
  text's own edge; the system's are a few points wider or narrower.
- A string measured with a minimum scale factor keeps its size. The system
  shrinks a text without a paragraph style, but to sizes that still do not fit
  the height asked for, for which no rule was found.
- A truncated line in a width without room for a letter and the ellipsis is not
  cut here, and lines with an indent wider than their room start at other places.

The ellipsis's squeeze, the letters a line cut in the middle keeps and the
numbering of glyphs are Core Text's to change, and are not made up for here.

Checked against the
system from 8 to 40 points for the system font, Helvetica, Menlo, Times New Roman,
Courier and Georgia; what still differs there: the widths of text in a
system font below 20 points, which is tracked in the system and not here; and
system fonts of the rounded and serif designs, which are not made here and
take another font's lines. Making an italic system font's Core Text font
was seen to load system libraries whose string drawing categories then take
the place of these in the process.

## Portable Swift module

The new UIKitPrivate module contains the portable autoresizing arithmetic used by UIView, the application, scene and trait models: background tasks, the status bar, orientation masks and orientation requests, the scene manifest and lifecycle steps, trait values and their descriptions, the system color palette, image file lookup and symbol configuration values, alert rules, the in-process pasteboard store, and the nib archive reader with its root lists, connections and storyboard information; and the bars' arithmetic: bar heights, navigation bar layout and back-button title fitting, toolbar spacing, tab placement and the More tab, the choice of a bar's appearance, background configurations, navigation stack changes, split view columns and search bar layout. Other UIKit implementation areas still need extraction.

It also holds the controls' value logic: event masks and target tables,
touch tracking, value ranges and stepping, per-state value tables, slider
geometry, button layout and the button styles' colors, segment widths,
date limits and intervals, and picker columns.

It also holds the menu tree a menu builder edits (`MenuTree.swift`) and the
menu values with rules of their own: generated identifiers, the names
descriptions give options and modifier keys, and single selection
(`MenuValues.swift`); how a menu's elements fall into sections and rows
(`MenuListing.swift`) and where a menu and its preview go
(`MenuPlacement.swift`); and which corners of a grouped section's row are
round (`SectionCorners.swift`).

UIKitPrivate also holds the scroll view's geometry and motion
(`ScrollGeometry.swift`, `ScrollMotion.swift`), the table's row and section
geometry (`TableLayout.swift`), the flow layout's lines and sections
(`FlowLayout.swift`), the compositional layout's sections, groups and
supplementary items (`CompositionalLayout.swift`), batch updates of sectioned lists
(`ListUpdate.swift`), the diffable snapshot models (`Snapshot.swift`) and a
page control's dots (`PageIndicators.swift`). It is
a dynamic library built with SwiftPM (`Private/PackageBuild`) because it
depends on a package:

- [Cacao](https://github.com/PureSwift/Cacao) (MIT), from 0.8.3: its
  `CacaoScrollPhysics` product, for scrolling velocity, deceleration, rubber
  banding and spring-back, and its `CacaoSymbols` product, for the drawings
  of system symbols. Those drawings come from Phosphor Icons (MIT), whose
  notice Cacao's `ThirdPartyLicenses.md` carries.

It also holds the constraint solver (`LayoutSolver`), the model a view tree
is turned into (`ConstraintLayout`), the visual format parser, the stack
view's arrangement, spring and cubic timing curves, content mode placement
and the inset arithmetic of margins and safe areas, tested in
`Private/Tests` on macOS and Linux.

The dynamics simulation (`DynamicsWorld.swift`: bodies, forces, impulses,
ties, slides, snaps, fields and collisions), regions (`RegionShape.swift`),
and the motion effect and accelerometer arithmetic (`MotionValues.swift`)
are in UIKitPrivate too.

## Swift API

The SDK puts UIKit's Swift API (its `.swiftinterface`) in the UIKit binary
itself; `libswiftUIKit` only re-exports UIKit. Ours is compiled into the
framework from `Sources/Overlay/`, which the framework build
(`Scripts/build-implemented-framework.sh`) includes and the SwiftPM target
leaves out. The built framework has the interface and no compiled module, as the
SDK's has (`InterfaceOnly`): from a compiled one, a program's subclass of
an Objective-C class would inherit no convenience initializer.
`UIKit.swift` declares the whole interface, with stubs that stop
the program; the areas written so far are in their own files:

- `Geometry.swift`: bridging, equality and coding of `UIEdgeInsets`,
  `NSDirectionalEdgeInsets`, `UIOffset` and `UIFloatRange`.
- `Traits.swift`: the trait definition protocols, the system's 24 traits with
  their names, identifiers and defaults as the system reports them, the
  `UIMutableTraits` accessors, and `UITraitOverrides`, which views, view
  controllers, presentation controllers and window scenes keep. The overrides
  are not yet applied to trait collections, and `UITraitCollection`'s Swift
  subscripts are still stubs: both wait on the trait collection's storage.
- `Messages.swift`: the 73 notification `Message` types, their names, and how
  they are read from and written to notifications.
- `Values.swift`: `IndexPath`'s rows, items and sections, the ordering of
  `UIContentSizeCategory` (over `UIContentSizeCategoryCompareToCategory`,
  still a stub), and the arithmetic of `_UIKitNumericRawRepresentable`.
- `ContentConfiguration.swift`: `UIListContentConfiguration` with the
  margins, fonts, colors and paddings of each style as the system reports
  them, how a disabled state changes each style, and the view and cell
  configuration states. Its content view is still a stub.
- `BackgroundConfiguration.swift`: `UIBackgroundConfiguration`, a value over
  the Objective-C configuration, with each list style's color and corners and
  how a cell's selection, focus, swipe, reordering and disabling change them,
  and `UIShadowProperties`. Each style's starting color, corners and stroke come from
  `BackgroundPreset` in UIKitPrivate, which the Objective-C class factories
  read too.

Their tests are in `Tests/OverlayTests.swift`. They run against the system's
UIKit on Mac Catalyst as well, and pass there.

Left out of the interface:

- 54 symbols that need SwiftUI, of the 61 the SDK's UIKit exports under
  SwiftUI's name. The other 7 are `UITraitBridgedEnvironmentKey`'s, which is
  declared (see below). These are in extensions of SwiftUI's types (`ColorScheme`, `DynamicTypeSize`, `LayoutDirection`,
  `Transaction`, `Animation.uiViewAnimation`, `Color(_uiColor:)`,
  `EnvironmentValues` bridged keys, six keys' conformances to the protocol
  and others). A further 182 exports belong to types the interface does not
  declare (`UIHostingViewBase`, `UICorePlatformViewHost` and the like) and
  have SwiftUI's types in their signatures; they are not written either.
- `UINavigationItemRenameDelegate` and `UINavigationItem.renameDelegate` are
  Swift declarations here, so the Objective-C protocol and property are
  refined for Swift in `UINavigationItem.h`, as the SDK hides them from Swift.
  The Swift property is kept in the Objective-C one.

`UIKit.swift` keeps only what no area file has taken; the four
`DeveloperToolsSupport.Preview` initializers are its last stubs, and stay
stubs. The system's make a preview without calling the body (counted on Mac
Catalyst 27.0), but there is no public way to make one: `Preview` declares no
public initializer, the default `PreviewRegistry.preview` stops the program
outside the preview canvas, and the initializers DeveloperToolsSupport
exports take a `PreviewSource` or `RegistrySource`, protocols its interface
does not declare. Writing them would mean guessing those protocols'
requirements.

Five members are exported, as the SDK's `.tbd` lists them, but left out of
the interface. Their behaviour was observed on Mac Catalyst 27.0 by calling
the system's with chosen values; the tests reach them by their symbols:

- `UIListContentConfiguration._minimumHeight(for:)`: the least height of a
  row, set only by the content's style and the trait collection's idiom
  (`ListContentMinimumHeight` in UIKitPrivate). Under Mac Catalyst the iPad
  idiom keeps 77% of the phone height.
- `UICollectionLayoutListConfiguration._cornerRadius`,
  `_hasCompactSectionSpacing`, `_willBeginSwipingHandler` and
  `_didEndSwipingHandler`: values kept in the configuration, with copies
  changing on their own. A negative corner radius reads back nil. A list
  section made from the configuration showed no change from any of them, so
  our list sections don't use them either.

The SDK's `.tbd` lists an initializing entry point (`fc`) beside the
allocating one (`fC`) of each Swift convenience initializer in an extension
of an Objective-C class. The compiler emits only `fC` for those, so no
program can refer to `fc`, and the system's UIKit does not export them
either (checked with `dlsym` on Mac Catalyst 27.0).
`Scripts/check-framework-abi.sh` lists them apart, under
`unemittedInitializingEntryPoints`.

It also holds the text logic: Dynamic Type sizes and content size categories
(`DynamicType.swift`), line heights (`LineMetrics.swift`), label sizes and
shrinking (`LabelLayout.swift`), character, word, sentence and paragraph
boundaries (`TextBoundaries.swift`), the editing model of a text input with
its selection and marked text (`TextEditing.swift`), the spelling
dictionary (`SpellingDictionary.swift`), moving by character, word and paragraph
(`TextNavigation.swift`), and the line fragments of a container
(`LineFragmentGeometry` in `LineMetrics.swift`).

## Controls: what changed since the lists above

Now present, and no longer missing as the lists above say:

- Reading controls, labels and image views from an archive, and writing them:
  `UIControl`, `UIButton` (its type, configuration, values per state, insets
  and flags; a nib's `UIButtonContent` objects are read), `UISwitch`,
  `UISlider`, `UIStepper`, `UISegmentedControl` (a nib's `UISegment` views are
  read for their titles, images, widths and offsets and then dropped),
  `UIPageControl`, `UIProgressView`, `UIActivityIndicatorView`,
  `UIDatePicker`, `UIPickerView`, `UIRefreshControl`, `UILabel` and
  `UIImageView`, with the keys the system writes. Colors and images in them
  are only archived once `UIColor` and `UIImage` archive themselves.
- A button's `titleLabel`, `imageView` and `subtitleLabel`, made when first
  asked for and kept up to date at layout; title shadows; symbol
  configurations per state; a configuration's subtitle, activity indicator
  and pop-up mark, drawn, with the title and subtitle fonts of each size;
  `isHeld` and `isHovered` (always NO).
- The slider's track configuration (`UISliderTrackConfiguration`,
  `UISliderTick`, `UISlider.TrackConfiguration`), its ticks drawn and its
  value fitted to them; the behavioral style of buttons and sliders
  (always the pad style).
- `UIPageControlProgress` and `UIPageControlTimerProgress`, and a page
  control's progress capsule and background.
- `UICalendarView` with `UICalendarSelectionSingleDate`,
  `UICalendarSelectionMultiDate` and `UICalendarSelectionWeekOfYear`, and
  decorations (default, image and custom views).
- `UILabel.adjustsFontForContentSizeCategory` and
  `UIPickerView.showsSelectionIndicator`, kept.
- A segmented control's background and divider images and content position
  adjustments for the default bar metrics, drawn, with the images' height and
  room for the dividers in its size; those for other metrics are kept.
- `UIImageView`'s symbol effects from Objective-C, which are kept
  until removed and then end unfinished, with a
  `UISymbolEffectCompletionContext` for the handler (they share one list
  with the effects added in Swift, so either language ends the other's; an
  effect added in Swift is seen from Objective-C without its configuration,
  and the scale, appear, disappear and draw effects end as the others do,
  not in the system's own ways), and content
  transitions, which set the image at once and call no handler; and
  `-[UIBackgroundConfiguration updatedConfigurationForState:]`, which gives a
  copy (the list styles' state changes are applied by the Swift
  `updated(for:)`).

Differences from the SDK's declarations: `UICalendarSelection`'s `init` is
available rather than unavailable, as the subclasses' initializers call it;
`UISliderTick`, `UISliderTrackConfiguration` and `UICalendarViewDecoration`
have an extra designated initializer (`initWithCompat…`) that their factories
call. `-[UIPageControlTimerProgress setDuration:forPage:]` changes a page's
duration as documented; the system's appears to keep the preferred duration.

A timer progress does not run without a window.

## Masks, backgrounds and text size bounds

- `UIView.maskView`: the mask is in the hierarchy under the view, with its
  window, traits and layout, but not among its subviews; its alpha decides
  what is drawn, and hit testing does not follow it, as observed. Adding the
  current mask as a subview of the same view raises an exception.
- `minimumContentSizeCategory` and `maximumContentSizeCategory` hold the text
  size a view takes from what holds it, so its subviews' too, and
  `appliedContentSizeCategoryLimitsDescription` lists the bounds in the
  system's format. A window's own bounds change nothing, as observed.
- Every part of a background configuration is shown, in cells, headers and
  buttons: shadow (`UIShadowProperties`), effect or color, image with its
  content mode, the program's view and the stroke, in the insets and the
  layout margins of the edges chosen (`BackgroundView.swift`). The program's
  view takes no touches unless the program turns them on again, and never in a
  button. It is in a view of ours that has the round corners, where the
  system's background holds and clips it directly.
- `adjustsImageSizeForAccessibilityContentSizeCategory` enlarges the images of
  image views and of buttons without a configuration at the accessibility text
  sizes. A text attachment keeps it, without effect, as observed.
- `springLoaded` on buttons and segmented controls, under a drag of this
  program. What the system does when one is activated could not be observed:
  here it is what a tap does.
- A window's `safeAreaAspectFitLayoutGuide`, a table's `separatorEffect`,
  `UIListContentView.configuration` from Objective-C, and
  `accessibilityIdentifier` on every class that has it. A tab does not hand
  its identifier to its tab bar item.
- Values that change nothing else, on the system either, as far as it could be
  observed (`runKeptValueTests`, `runAccessibilityIdentifierTests`):
  `UILabel.sizingRule`, `UIResponder.activityItemsConfiguration`,
  `NSStringDrawingContext.minimumTrackingAdjustment`,
  `accessibilityIgnoresInvertColors`; `segmentedControlStyle` always reads 5.
  `UIButtonConfiguration.symbolContentTransition` is kept and the symbol
  changes at once, without the transition.
- A held stepper steps again after half a second and then ten times a second.
  Apple says that it repeats and not how often, and a program cannot hold the
  system's, so the times are ours. A page control's page follows a finger that
  goes along the dots by more than half the way between two, which is ours too.
- Not written: `UIButton.showsTouchWhenHighlighted` is kept only; how it looks
  was not observed.

## Graphics: colors, images, renderers and effects

This section replaces what the lists above say is missing about colors,
images, fonts, renderers, visual effects and drawing.

Present:

- `UIColor`: Display P3, Core Image, exposure and content headroom colors,
  prominence, accessibility names, secure coding with the system's keys, the
  item provider type, and the three old textured background colors. Dynamic,
  trait, pattern, named and system colors, and `UIFont`'s descriptors, text
  styles, Dynamic Type, `UIFontMetrics` and weights, were already written.
- `UIImage`: images of Core Image images, animated images (from frames or
  numbered files), baselines, configurations, symbol configurations,
  `traitCollection`, `imageAsset`, renderer formats, right-to-left
  flipping, images prepared for display and thumbnails, secure coding, item
  providers, the old stretchable caps, the five preconfigured symbol images,
  `UIImageHEICRepresentation`, and the conversions between symbol and font
  weights. `UIImageWriteToSavedPhotosAlbum` reports an error, as there is no
  photo library.
- `UIImageAsset`, which picks an image by traits and the nearest scale, and
  `NSDataAsset`, which finds the data a program registered for a bundle
  (`+_compatRegisterData:typeIdentifier:named:bundle:`).
- `UIImageSymbolConfiguration` from text styles and fonts, variable value
  and color rendering modes, and secure coding of configurations.
- `UIBezierPath` secure coding, in the system's format.
- Renderers: the base `UIGraphicsRenderer` and its protected API, preferred
  formats, formats for trait collections, the extended range (16-bit
  extended sRGB), PNG and JPEG data, and the PDF renderer, context and
  format, with the older `UIGraphicsBeginPDFContextTo…` functions.
- Paths and renderers on any thread: `UIBezierPath` and the renderer classes
  carry no main-actor isolation and are not Sendable, as in the SDK. Each
  thread has its own context stack, the main screen is made under a lock, and
  `GraphicsConcurrencyTests.swift` renders from many threads at once, with
  `Tests/Swift6` typechecked in the Swift 6 language mode.
- Visual effects: `UIVisualEffect`, `UIBlurEffect`, `UIVibrancyEffect`,
  `UIGlassEffect`, `UIGlassContainerEffect`, `UIColorEffect`,
  `UIVisualEffectView`, and `UIBackgroundExtensionView`. A blur is a QuartzCore
  backdrop layer with the style's filters and the grays the system lays over it,
  vibrancy a filter on the content view's layer, and a color effect the content
  view's color (`EffectRecipes` in UIKitPrivate). The adaptable styles follow
  the interface style. `EffectDrawingTests` holds the colors the system gave.
  Left out: the bit of the desktop's color that Mac Catalyst adds to materials.
- Drawing a view hierarchy now walks layers. It draws sublayers that are not
  views, borders, shadows (with or without a shadow path), masks, filters,
  backdrops, compositing filters, and corners as QuartzCore outlines them:
  circular or continuous, on only some sides, or with a radius each. A transform
  with depth
  is drawn in perspective, a layer's own and the one for its sublayers
  (`PlaneProjection.swift`), with each layer flat in the one above it. `resizableSnapshotViewFromRect:`
  snapshots part of a view. One drawing shows all layers as they are at one
  moment, also while an animation runs.

## Bars, menus and traits

Written since the lists above, which they replace where the two differ:

- Trait environments: views, view controllers, presentation controllers and
  window scenes have trait collections built from their container's, their
  `traitOverrides` and `overrideUserInterfaceStyle`, update them with
  `updateTraitsIfNeeded` (and before layout in a window), and call trait
  change registrations (block, target and action, own action) before
  `traitCollectionDidChange:`. `setOverrideTraitCollection:forChildViewController:`
  applies to children. The Swift `registerForTraitChanges` methods and
  `UITraitOverrides` writing through to the Objective-C overrides are in
  `Overlay/Traits.swift`. Change matching is `TraitChangeMatching` in UIKitPrivate.
- Trait collections: `tabAccessoryEnvironment`,
  `splitViewControllerLayoutEnvironment`, `navigationTitleAlignment`,
  `verticalBarEdge` (always unspecified: no vertical bar is shown),
  `systemTraitsAffectingVerticalBarEdge`, the four trait classes of those
  traits, `traitCollectionWithTabAccessoryEnvironment:`, and secure coding in
  the system's keys (`TraitArchive` in UIKitPrivate).
- Menus of controls: `contextMenuInteraction` and its delegate methods, a
  button's menu turning the interaction on, and `showsMenuAsPrimaryAction`
  showing the menu in place of the primary action ("Menus on screen" above).
- `UIDeferredMenuElement` (cached and uncached, focus-based),
  `UIPreviewInteraction`, `UIPreviewAction` and `UIPreviewActionGroup`,
  `UISearchTab`, `UITabAccessory` and bar minimization.
- The Swift initializers of `UIMenu`, `UIAction` and `UICommand` and the
  `UIBarMinimization` value (`Overlay/Menus.swift`).
- Archiving bar items, tab bar items, item groups, badges, navigation items,
  bar appearances and item appearances, in the system's keys and with the
  system's rule of writing only changed values (`BarItemArchive` and
  `ItemAppearanceArchive` in UIKitPrivate). Badges are not written by their
  items, as on the system; a badge's count is written as the count, since the
  system's own value for it changes from one process to the next. Images of
  items are not written, as on the system. An appearance writes the style of a
  background left as it was configured, and every value and image of one that
  was changed, so that what a program took away stays away
  (`runBarAppearanceArchiveTests`).
- `performBatchUpdates:`, the animated setters of the bottom accessory and
  prominent tab, `frameInView:` of items (zero for one that is in no bar), and the finished images of tab bar items.
- `UIMainMenuSystem`: the shared system is the main menu system, and a build
  handler set with a configuration builds the menu bar in place of the
  responders' `buildMenuWithBuilder:`. The configuration's preferences take standard
  commands out of the menu bar, and its finding configuration chooses which
  commands finding has. The groups that a configuration does not choose start
  empty; the system's have commands too.
- The "Scan Text" action of `captureTextFromCamera(responder:identifier:)`.
  Its standard symbol image, `text.viewfinder`, has no drawing here, so it
  is nil.
- A bar button item's symbol effects, which are not played; a symbol image
  set with a content transition is set at once.

Window-based trait behaviour (traits of views in a window, scene changes)
follows the documentation; it could not be observed outside an app on Mac
Catalyst.

## Large titles, search and container controllers

In a window, as the system's UIKit does on Mac Catalyst 27.0:

- A navigation controller lays its bar out below the safe area, gives its
  content the safe area the bars leave, and places content that does not extend
  under a bar below it. A view in a window hears of its safe area as it is
  added, moved or resized, and a scroll view takes it into its adjusted inset
  then. Custom views, title views and search bars are subviews of the bar, and a
  touch on a button in a navigation bar, a toolbar or a tab bar does its action.
  What a bar shows keeps clear of a sidebar or an inspector over its sides.
- Large titles: `prefersLargeTitles`, each item's `largeTitleDisplayMode`, the
  attributes and subtitles, and the collapse with the scroll view the program
  names or the first one found. The scroll edge appearance shows while the
  content is at its top. When a program's scrolling has the title appear or go, the
  content moves along by its 52 points (`NavigationBarRuleTests`); not in an
  animated scroll, and not under a finger, which public API cannot observe.
- A search bar in the bar, under the title or in the row, hidden by scrolling
  when the item says so, and the search controller's presentation over the
  content with the results as its child. In a compact width an automatic
  or centered placement is under the title and an integrated one in the row, as
  on the system. Where a toolbar shows and the item allows it, an integrated one
  is in the toolbar, at `searchBarPlacementBarButtonItem` or at the end: that is
  the iPhone's documented behavior and could not be observed on Mac Catalyst.
- Animated tab changes, pushes and pops through the delegate's animator and
  interaction controller, undone when cancelled. Without one a push or pop
  slides, and the interactive pop gestures take a pop along with the finger; it
  goes on or back where that lifts. A tab without one changes at once. The bars, a search,
  the tab sidebar and split view columns take their new places at once, as a
  program sees them, and are drawn sliding there.
- A controller's `contentUnavailableConfiguration` over its view, also over a
  table that scrolls, updated before a layout when asked for.
- A search controller's suggestions in a list over the results.
- The large content viewer where the view's traits have an accessibility text
  size, which a trait override can give; the program's own category is always
  large, and `UILargeContentViewerInteraction.isEnabled` says no.
- The More list of the tabs past the fourth in a compact width, and its Edit
  button, which rearranges `customizableViewControllers` in the same list, in
  the order of the tabs (the system shows the bar's items instead). The delegate
  hears of every tab.
- The sidebar of a controller made of tabs in a regular width: tabs, groups and
  their actions with the items its delegate makes, header, footer and bottom
  bar, and the delegates' swipe actions, context menus, drags and drops. The
  tab bar takes no drops. While it shows, the tab bar is out of the view, with
  `isHidden` as the program set it.
- The split view controller's side columns over the secondary one, with a shade
  that takes them away, where there is no room beside it: under 760 points for
  two columns, 789 and 977 for three (`SplitOverlayTests`). The classic style
  keeps its columns beside each other.
- The split view controller's inspector column, which narrows or hides the side
  columns when it needs their room, and a sheet when collapsed. A side column
  asked for while it is hidden so comes over the secondary one
  (`InspectorColumnTests`). Under about 1080 points
  the primary column of two goes for the inspector, and with the overlay
  behavior the two take each other's place (`InspectorRoomTests`). The sheet could
  not be observed on Mac Catalyst 27.0, where presenting one from a collapsed
  split view stops the program: here a sheet dismissed in any way tells the
  delegate as `hide(_:)` does, and one whose controller is replaced stays up.
- A bar item added to a bar in a window is styled by its appearance proxies as
  it is added.
- In a compact size class the columns of a split view are on the navigation
  controller of the first, up to the one the delegate chooses, under one bar
  with the items of all; or the compact column shows alone
  (`SplitCollapseTests`). A split view whose first column is to show alone, and a
  classic one that has collapsed, stop the program on Mac Catalyst 27.0: here
  they do what their documentation says. In a window the width tells too, as a
  window here has the screen's size class whatever its width.
- The calls controllers and delegates get for pushes, pops, new stacks, tabs,
  presentations and dismissals, `viewIsAppearing(_:)` among them, in the
  system's order and with what the controllers say of it meanwhile
  (`ControllerCallbackTests`), and a transition coordinator for them
  (`TransitionCoordinatorTests`). A presentation with an animator of the program
  lasts until the animator completes it, and is undone when it was cancelled. A
  finger that drives a change holds the animations of `UIView`'s blocks, those
  given to the coordinator in any view among them; all else in the window goes on.
  The margins of a controller's view follow the width and the safe area (`ControllerMarginTests`).

- Changes come when the system makes them. In a window, a navigation controller's
  stack is what the program made it when the call returns, while its views, its bar and
  the appearance calls follow as the window is next laid out, so several changes before
  that are one. With no window they are done in the call. A tab selected without an
  animation changes in the call, one with an animator starts in the next pass of the run
  loop, and a new root controller's view goes in at once and is announced in the run
  loop. The columns of a split view join it as it is first laid out. An emptied stack
  tells the delegate `didShow` with no controller (`runDeferredChangeTests`,
  `runNavigationChangeTests`, `runSplitStartTests`).
- A container that leaves the window, is covered or comes back in the same turn as a
  change in it ends with each controller told only what became of it. A stack's change
  that was not shown yet is given up as its controller goes, and what is on top comes with
  it when it is back; a push in the turn that brings the stack back slides, unless the
  stack was never seen. A presentation starts after the tab change before it. Pages set
  without an animation end all changes that go on or wait
  (`runInterruptedChangeTests`, `runInterruptedPageTests`).
- A controller that was presented is let go with its presentation controller once it is
  dismissed, and another presentation gets a new one. A controller with a custom style has
  the one its transitioning delegate makes, or none (`runPresentationReleaseTests`).
- Presentations and dismissals take place in the run loop, one after the other, and a
  dismissal of several takes them all down with the one on top. A full-screen one has a
  container view of its own, and its coordinator's duration is 0 before the animation
  runs (`runDeferredPresentationTests`).
- Hiding the selected `UITab` leaves it selected, and new tabs that stand in for others
  let go of the old ones silently (`runHiddenTabTests`, `runContainerTransitionTests`).
- Once a finger lifts, a percent-driven change goes on with a spring, or with the curve
  it was given. A change that is cancelled gives back what a `UIView.transition(with:)`
  block changed, and a block that also changes a view in no window waits for the finger
  (`runInteractiveEndTests`).
- A push or pop that is laid out inside an animation block of the program slides for its
  own time, and an animator of the delegate for the block's (`runSlideInBlockTests`).
- A change that its animator gives up because its container left the window is undone
  without telling the page that stays that it appears, until the container is back
  (`runInterruptedChangeTests`).
- A controller is asked for its orientations as its view comes into a window without an
  animation, a navigation controller answering with its delegate's
  (`runOrientationAskingTests`).

These were compared with the system step by step, as small programs, with every call the
controllers and delegates get and what the public properties say after each step
(`runContainerProgramTests`): tabs with stacks, large titles and a search; a split view
with a list and details, also in a compact width; pages in a full-screen presentation; a
form sheet with detents, an alert and a popover; a container of the program's own; a
presentation of the program's own with a driven dismissal; and a storyboard with segues,
an embedded controller and unwinding. What is drawn, the finger that drives a pop or a
sheet, state restoration, several scenes and the iPhone idiom were not compared in this
way.

Two calls in one turn of the run loop were compared too, with the return of the container
after them: a push, a pop, a tab and a page set, with and without animation, each with a
change of tab, of root and a full-screen presentation. Three or more calls were compared only
for a few combinations. A split view in such a turn was not.

What still differs there:

- Hiding or showing a side column tells its controllers in the call, where the system
  does at the next layout or later.
- An unanimated sheet or popover calls its completion, as documented. On Mac Catalyst
  27.0 it was not called in the time the tests wait, for reasons that were not found.
  Without a window neither calls it.
- As a search ends its results updater is called once, by the system three times.
- The system calls a tab animator's `animationEnded(_:)` twice, says that the first page
  over all is moving to its parent while it appears, and does not ask the delegate for an
  animator for the second of two tab changes in one turn: these are not reproduced.
- An emptied tab list takes the last view out; the system leaves it there.
- When only the middle one of several presentations dismissed at once has an animator,
  the system tells the others that they are gone later than is done here.
- A page controller that scrolls and is given another page before it came to rest goes
  straight on to that. The system's order of calls then followed no rule that was found.
- Pages that are to curl one after the other do so one at a time, and those that do not
  come to it are told that they did not finish. The system starts them over each other, has
  a page that waited appear and disappear in the call that ends it, and tells the
  completions later, one of them that it finished.
- With a pop and a change of tab or root in one turn, the system tells the controller
  under the popped one, which nobody saw, that it disappears; here the one that was seen
  hears it.
- An animated tab change is given up when the tab bar controller leaves the window in the
  same turn. The system runs its animator out of sight and tells the old tab that it
  disappeared only as the controller is back.
- A push or pop right before a full-screen presentation is in place under it, without an
  animation. When the presentation is not animated, the system animates the change after
  the dismissal. The blocks given to the coordinator of a change that is given up run here,
  and never there.
- A push in the turn of a dismissal, a new stack in that turn, and a push that is laid out
  and then leaves the window: the system tells some of the calls later than here, and in
  the last case leaves the new controller appearing until it is back.
- Unwinding was compared for one stack and a presentation over it; one that starts in
  another tab, or that no controller takes, follows the documentation.
- A keyframe animation that a percent-driven change holds has no curve over its whole,
  as the system's has.
- A program that moves a view again while a finger holds an animation of the same value
  keeps what it set when the change goes on; the system then gives the view the value of
  the held animation. When the change is cancelled both give back the value from before.
- After a pop that is cancelled out of sight, or any change that is as another root
  controller comes, the system says that the page that stays appeared; here it hears that
  only as it is seen again.
- The navigation bar grows and shrinks along with a push or pop (`runBarResizeTests`); on
  Mac Catalyst 27.0 it has its new height at once.
- The view of a tab chosen inside an animation block, or of a page that is loaded in one,
  takes its size with the block's animation; the system's has it at once.
- A navigation controller on screen does not defer the system's gestures at the
  leading edge.
- `viewWillTransition(to:with:)` is not sent: nothing here resizes a window by
  itself, and the system did not send it for a frame that a program set either.
- Not compared, as public API cannot send touches or reach them: a drag that a
  nested scroll view leaves to the one around it (the system's
  `gestureRecognizerShouldBegin(_:)` says yes whatever the content's size), a
  drag along the tab bar, which the system follows with a recognizer of its
  own, and the rotation of a device.

## Controls: wheels, fields and transformers

These items from the list above are now present:

- **Date picker wheels.** In the wheels style a picker view fills the date
  picker. Its columns follow the mode and the locale's field order, and the
  repeating columns have 10,000 rows. Spinning sets the date, kept inside the
  limits, and sends value changed.
- **Inline date picker.** The inline style shows a calendar view whose single
  selected day is the picker's, limited to its dates. The date and time mode
  adds a time row under it.
- **Compact date picker.** The compact style shows one text field per part of
  the locale's short numeric format. A field being edited takes digits, and
  A or P for the half of the day.
- **Sizes and count-downs.** A picker takes its style's size when the style
  changes. A compact picker and a calendar read a count-down of 0, and wheels of
  dates the time of day. Count-downs keep at least one step. These were observed
  on the system.
- **Picker row views and spinning.** Each column is a scroll view of row
  views, using the scroll view's own dragging and coasting, and comes to rest
  on a row. The delegate is asked for the views of the rows in sight. Only
  the selected row and its neighbours give theirs back through
  `view(forRow:forComponent:)`.
- **Switch title.** In the Mac idiom a switch is a check box with its title
  beside it. Outside it, setting a title raises, as the system does. The
  sliding size depends on the idiom.
- **Text attribute transformers.** A button configuration's text attribute
  transformers are carried in the Objective-C configuration's blocks and
  applied when the button draws.
- **UIKit's attribute scope.** `AttributeScopes.UIKitAttributes` has its keys
  and stored members.
- **Color transformers.** The grayscale, preferred tint and monochrome tint
  transformers behave as observed on the system, both as Objective-C blocks
  and as Swift values. `UIBackgroundConfiguration` has its `hashValue`.

The wheels do not go round in a loop: a repeating column ends after its
10,000 rows.

## Collections and tables: what changed since the lists above

- Reading scroll views, tables, table cells, header and footer views,
  collection views, reusable views and collection cells from an archive, and
  writing them, under the keys the system uses, on top of a view's own
  values. A scroll view keeps its content size and insets, indicator insets
  and their adjustment, and its scrolling, bouncing, zooming and touch
  handling flags. A table keeps its style, separator style (under the three
  keys the system writes, reading only the newest), sizes, selection flags,
  separator inset and colors, index colors, and header, footer and background
  views. A cell keeps its style, identifier, content view, labels, background
  and accessory views, accessory types, indentation, selection style,
  separator inset and focus style. A collection view keeps its layout (a flow
  layout when the archive has none, where the system raises), background
  view, selection flags and prefetching. A new table bounces vertically, as
  on the system. Cells keep their editing style, their list content
  configuration (as the system does, no other kind) and a list cell its
  indentation and accessories; a header or footer view in a table writes its
  alignment, title width and whether it floats. The prototype cells, headers
  and footers of a storyboard's table or collection view are read
  (`PrototypeNibs.swift`), with keys checked by black-box decoding.
- `UITableViewFocusUpdateContext` and `UICollectionViewFocusUpdateContext`,
  with their index paths, which tables and collection views give their
  delegates when focus moves.
- `UICellAccessoryPopUpMenu`'s menu and change handler are written (the Bars
  list above predates them), with tests of copying and secure archiving.

A table cell's `separatorInset` reads as set, past the cell's layout
margins, as on the system.

## Swift overlay: scenes, arrangements and bars

Written, and no longer stubs in `Sources/Overlay/UIKit.swift`:

- `Scenes.swift`: `UISceneSessionActivationRequest` (a value over the
  Objective-C request, equal only to itself or an unchanged copy, as the
  system's is) and `UIApplication.activateSceneSession(for:errorHandler:)`;
  the standard, prominent, push and replace placements and
  `ActivationRequestOptions.placement`; the optional geometry preferences
  (`interfaceOrientations` is nil for an empty mask, `systemFrame` for the
  null rectangle); `UIScene.DestructionCondition` and
  `destructionConditions`; `UIApplication.openNotificationSettingsURLString`,
  `isDefault(_:)` and the default-category error keys; the generic storyboard
  instantiation methods; `UIDocumentViewController.LaunchOptions.background`;
  and the Swift initializers of `UIWindowScene.ActivationAction` and
  `ActivationConfiguration`.
- `Arrangements.swift`: `UISplitArrangement`, `UIOverlayArrangement` and
  the Swift members of `UIArrangementViewController`, handed to the
  Objective-C classes. They are iOS 27.1 API, which this Mac (Mac Catalyst
  27.0) does not run, so they follow Apple's documentation, and their checks
  in `Tests/SceneBarOverlayTests.swift` run only on 27.1. The sizes are
  modelled in UIKitPrivate (`ArrangementValues.swift`). A Swift arrangement
  starts allowing both axes, as the documentation's portrait and landscape
  layouts say; an arrangement type of a program's own is ignored.
- `Bars.swift`: the Swift initializers of `UIBarButtonItem`,
  `creatingOptionalGroup(customizationIdentifier:isInDefaultCustomization:)`,
  symbol effects (nothing is drawn, so they change nothing and a content
  transition sets the image), `UIBarButtonItemVisibilityPriority` steps and
  order, `UINavigationItem`'s attributed titles and
  `navigationBarMinimization`, the rename delegate's defaults,
  `UITabSidebarItem`'s Swift members and `UIMenuBuilder`'s command methods.
- `UITabSidebarItem.swift`: `UITabSidebarItem` and its request, in place of
  the generated stubs. An item from a request starts with the sidebar cell
  content filled in from the tab or action, the sidebar cell background and
  no accessories. `+itemFromRequest:` is `_compatItem(from:)` to Swift
  (`@implementation` would make `init(request:)` an instance method), and
  `-[UITabSidebarItemRequest initForCompatTab:action:]` makes requests.
- `UIBarButtonItemVisibility.h`: the visibility priority type and constants,
  hand-written so that Swift sees `.standard`, `.low` and `.high`.
- `DiffableTransactions.swift` and `LayoutGroups.swift`: the diffable
  transactions, whose differences are worked out from their snapshots, and
  the older names of the repeating layout groups.

## Views, images and corners in Swift: what changed since the lists above

The overlay's view, view controller, trait, image and presentation members are
written, in their own files under `Sources/Overlay/`, with tests in
`Tests/ViewOverlayTests.swift` that pass against the system's UIKit as well:

- `TraitCollection.swift` and `Traits.swift`: `UITraitCollection`'s Swift
  subscripts, `replacing(_:value:)` and `init(_:value:)` for every kind of
  trait, and traits a program defines in Swift. Such a trait is kept under its
  type's name, described by it after the system's traits, removed when set to
  its default, and counted by `changedTraits(from:)`. An object's
  `traitOverrides` pass it on to the object and what it contains (an override
  with the default hides the container's value), trait change
  registrations watch it, and an archived collection writes it under
  `UITrait-` and its identifier, as the system does; a value that is neither a
  string nor a number is left out of the archive.
  `systemTraitsAffectingVerticalBarEdge` (27.1) is empty: no vertical bar is
  shown here.
- `ViewInvalidating.swift`: `@UIView.Invalidating` and its invalidations,
  which run in order and only when the value changes. The configuration
  invalidation reaches buttons, cells and header and footer views.
- `Corners.swift`, with `UICornerRadius` and `UICornerConfiguration` in
  Objective-C (`Sources/UICornerConfiguration.swift`) over `CornerSpecs` in
  UIKitPrivate, and a view's `cornerConfiguration`. Setting one makes the
  layer's corner curve continuous and gives it a radius for each corner, also in
  the layouts that follow: capsules, and corners concentric with those of the
  nearest superview that has a configuration.
- `ViewController.swift`: `@ViewLoading`, `setContentScrollView(_:)`, the
  content-unavailable configuration and state, the presentation transitions
  and the zoom's alignment rectangle provider.
- `Views.swift`: the spring animation (over the damped spring animation) and
  the playground quick look. `_boundaryLayoutRegions` is empty.
- `Images.swift`: `UIImage(resource:)`, `baselineOffsetFromBottom`, the
  variable-value symbol initializers, `UIImageReader`, the image view's
  symbol effects and `UISymbolContentTransition`. A reader keeps a
  configuration object of its own and the decoding options of the settings
  it was made with, as the system's does, so a write to the value
  `configuration` answers changes the reader; its thumbnails are ImageIO's,
  limited by the larger side of the preferred size. The options that ask
  for high dynamic range are kept and shown but not used: no image here has
  it. Effects are not drawn, so
  they behave as on a view out of a window: one that plays once never
  finishes, one that plays until removed ends unfinished when removed.
- `Presentation.swift`: custom sheet detents, the sheet's preferred corner
  radius, the button's pointer style provider, the paste control's corner
  style, `UIPasteConfiguration`'s generic members, the font picker's language
  filter, and the descriptions of view and cell configuration states.
- `UISaveVideoAtPathToSavedPhotosAlbum` reports that there is no photo
  library, `UIVideoAtPathIsCompatibleWithSavedPhotosAlbum` returns no, and
  `_NSDictionaryOfVariableBindings` (behind `NSDictionaryOfVariableBindings`)
  is written.

Differences: a collection made with `UITraitCollection(traitsFrom:)` keeps
every collection's Swift traits, where the system keeps only the first's. A
`UISymbolContentTransition` made in Objective-C, or copied, reads in Swift as
the replace transition with default options.

## Interactions, dynamics, menus and effects made with `init`

A plain `init` makes the interactions, dynamic behaviors and animators, menus
and their parts, pointer, hover and focus values, feedback generators, update
links and Writing Tools objects that the system makes with one, in the state,
and with the description, they have on Mac Catalyst 27.0
(`runMadeInteractionTests`, `runMadeDynamicsTests`, `runMadeMenuTests`,
`runMadePointerTests`). Where the system raises, an exception of the same name
is raised (`runRefusedInitTests`): attachments, snaps, fields, targeted
previews and their targets, drop proposals, focus systems and focus update
contexts. The text formatting classes are copied and read back from archives
under the system's keys (`runFormattingArchiveTests`).

What differs from Mac Catalyst 27.0 on purpose:

- An edit menu interaction made with `init` can be added to a view, where the
  system raises, and shows no menu until it is asked to.
- A large content viewer interaction has its exclusion recognizer before it is
  in a view; the system's is nil until then.
- An update link keeps `requiresContinuousUpdates`, which stops the program
  on the system's Mac Catalyst, where the SDK leaves the class out.
- A menu without an identifier is equal to itself; the system's is not, so an
  array would not find it.
- A formatting style with a font or a color is read back with its attributes;
  the system's is read back with none. Styles without values are equal.
- A drag interaction is on where `UIDragInteraction.isEnabledByDefault` is:
  for every idiom but the phone's, which a program with no bundle has here and
  not on the system.
- `UIDynamicAnimator`'s `init` does not go through `init(referenceView:)`,
  since a Swift subclass would be handed a view that is not there. The system
  passes it nil.
- A drag item without data dropped on text gives no text but that of its local
  object, and is not taken alone, where the system raises
  (`runTextPasteTests`).
- A nil item given from Objective-C to a snap or an attachment, and nil
  parameters given to a drag preview, are not refused, where the system
  raises: the headers declare them never nil.
- A font picker's configuration archives its faces, system font and traits in
  a formatting configuration; its language test is lost, as the system's is,
  and the languages it was made from are not written.

## Archives of controllers, bars and text

`-initWithCoder:` and `-encodeWithCoder:` of `UIViewController`,
`UINavigationController`, `UITabBarController`, `UISplitViewController`,
`UISearchController`, `UIAlertController`, `UIWindow`, `UINavigationBar`,
`UITabBar`, `UIToolbar`, `UISearchBar`, `UITextField` and `UITextView` use the
keys the system's classes write, learned by archiving them on Mac Catalyst
27.0 and decoding them from coders that answer from a table, and the same
storyboard compiled by ibtool loads into the same state (tests in
`Tests/ContainerArchivingTests.swift`, `Tests/BarArchivingTests.swift` and
`Tests/TextArchivingTests.swift`). Values at their defaults are left out, as
the system leaves them. Image configurations write their traits and locale.
A view that overrides its interface style writes it in a trait collection of its
own (`UIViewLocalOverrideTraitCollection`), as the system's does. The storyboard tests fail on a machine whose ibtool cannot compile the
document, unless `UIKIT_TESTS_WITHOUT_IBTOOL` is set in the environment.

What the system does that the documentation does not say, each marked
`QUIRK:` where it is written: a controller's children get their parent from
their own archive, not from the parent's list; a decoded tab bar controller
selects no tab until it appears; a decoded alert is an action sheet with no
message or actions; a window from an archive is shown unless it is hidden,
and puts in its root's view, the root appearing, when it is made key and
visible, shown after being hidden, or laid out while shown (the appearing is
checked on our windows only: the system's need a running application); the
bars read a translucence of 2 as opaque, and write the tint they were given
under a view's key; a search controller keeps whether its scope bar shows by
itself as its scope bar activation (anything but manual), in an archive too;
a text field writes text given with attributes both plain and attributed,
and a field read from an archive writes its text that way whatever it read; a text field read with no capitalization key capitalizes nothing;
a text field and a text view write their alignment in iOS order on Intel Mac
Catalyst too, and keep an archived number that names none, cut to four bits;
a search bar has its field's input traits, starting with no correction and
a Return key that reads "search" and is off while the field is empty, writes
each numbered trait that is not zero and always the two flags, and keeps a
new bar's value for a trait its archive leaves out, so a trait set to zero
does not survive an archive; a search field writes whether its tokens may be
copied and deleted, and the color behind them once the program set one, and
reads a flag its archive leaves out as off; tokens are not archived, and
the characters that stood for them are dropped from the text
(`Tests/SearchArchivingTests.swift`, `Tests/AlignmentNumberingTests.swift`);
a search bar keeps the values of keys no property shows
(`UIAllowsInlineScopeBar`, `UIHidesBackground`, `UIShowsSeparator` and the
like) and writes them again, reads and writes that it is disabled and its two
position adjustments, and leaves its own views out
(`Tests/SearchBarEditingTests.swift`);
a controller's cleared scroll view inset flag is not written and reads back
as set; a decoded tab bar controller's rearrangeable tabs and bar items are
only the archive's own until it appears; a text field's color flag follows
whether the program set a color.

The test program runs beside the system's UIKit, which the system's other
frameworks load, so a class this framework does not have (a storyboard's
`_UILayoutGuide`, written for documents that do not use safe areas) would be
taken from there; the test storyboard uses safe areas for that reason. In a
process with this framework alone such an object is left out.

## Views, lists, tabs and their configurations made with `init`

A class whose header offers only longer initializers can still be made with
`init` or `initWithFrame:` by a nib, the runtime or Objective-C, and the
system then either makes an object or raises. Each class of this group does
what the system's was seen to do on Mac Catalyst 27.0
(`Tests/MadeViewTests.swift`, `Tests/MadeConfigurationTests.swift`):

- `UIView`'s `init` and `UIViewController`'s go through their designated
  initializers, so a program's subclass is set up once by either. The few
  classes that start with a size of their own are in `Sources/MadeViews.m`,
  since a Swift class cannot override a convenience initializer.
- The build leaves out the binary Swift module (`InterfaceOnly`), so programs
  read the Swift interface, as they do with the SDK. The binary one lists
  initializers the interface does not, which kept a program's subclass from
  inheriting `init()`.
- An object whose `init` raises is still made by the framework where a program
  gets one, as an item appearance's states are (`Sources/MadeWithInit.swift`).
- Configuration states, list separators, content-unavailable configurations,
  cell accessories, effect views, paste controls and web views are archived
  under the system's keys.
- States, separators, content-unavailable configurations, paste control looks
  and all cell accessories but one with a view can be in secure archives. As
  on the system, a state's custom values are left out of one, and an effect
  view can be in one only until its content view is asked for.

Where this differs from the system, on purpose:

- What Mac Catalyst alone answers is left out: a controller's Touch Bar and an
  alert's popover style. Private classes the system names in public properties
  (a navigation or tab bar controller's view, the More controller, a search
  bar's field, an input controller's text proxy) are plain ones of the public
  class here, and a bar's or search bar's own gestures, pointer interactions,
  focus guides, constraints and subviews are not there to list, since what the
  bar shows is drawn. A status bar style of 3 is what the system's navigation
  controller answers only with no window.
- The text formatting panel, which has no contents here, has no children and
  prefers no size, and a cloud sharing controller does not load its view as it
  is made.
- A property declared as never nil never answers nil. The system's does in an
  object made with `init`: a tab's title and identifier, an accessory's text,
  font, menu or view, the parts of a content-unavailable configuration,
  separator colors, the configuration of a list content view. So does a
  controller's old top and bottom layout guides before its view is loaded, and
  the layout of a collection view controller made without one. Here they are
  empty, or the default, so a Swift program does not stop when it reads them;
  a text given to such a content-unavailable configuration is kept, where the
  system forgets it. Its `updatedConfigurationForState:` has the measures it was
  given, zero too, and an empty configuration's in place of the others, as the
  system's has (`runUpdatedConfigurationTests`).
- A tab group made with `init` takes children, and a tab with no controller can
  be a tab bar controller's; the system raises.
- `UIWindow` can be made with `init` in a program with no application. The
  system refuses only there, so no program that has an application sees it.
- A `UIBackgroundExtensionView` can be read from an archive; the system's stops
  the program.

Not done:

- `UIInputView`'s tint is the default one or the one set. The system's is a
  black or white of its own look, whatever is set; that look is not drawn here.
- An accessory's description is the system's. The views of a list cell that
  shows accessories are of this framework's own classes, their images are not
  symbols with the system's names, and a configuration's background reads as the
  color it has here, where the system names a private color.

## What objects print, and the names they answer to

A view's `description` has its class, address and frame, then whatever differs
from a new view's, what its class adds, and its layer. Layout guides, images,
image configurations, layout attributes, timing curves, alert actions, menus,
actions and key commands, swipe actions, drag and menu previews, the screen, and
scene sessions print the system's lines too (`Sources/ViewDescriptions.swift`,
`Tests/ObjectDescriptionTests.swift`), and so do gesture recognizers, with their
targets and the recognizers that wait for each other
(`Sources/RecognizerDescriptions.swift`, `Tests/GestureDescriptionTests.swift`),
and fonts, font descriptors, paragraph styles, tab stops, text lists, text
containers, text selections, layout managers, effects and the geometry of a window
scene (`Tests/TextObjectDescriptionTests.swift`).
The methods are in `Sources/ValueDescriptions.m`: a Swift override of
`description` would add a symbol to what UIKit exports.

A scroll view's pan and pinch recognizers do not hold back the end of a touch
from the view, as the system's do not.

A view's `contentScaleFactor` is 1 at first. One that overrides `drawRect:` gets
the screen's as it enters a window (`runContentScaleTests`). Drawn outside a
window into a finer picture, its drawing is made at the screen's scale.

A property whose getter the header names, as `getter=isHidden`, answers that name
and not its own (`hidden`), as the system's does. In Swift the name goes on the
getter, `@objc(hidden) var isHidden: Bool { @objc(isHidden) get { ... } }`; a
separate function called `isHidden` beside the property leaves the class
answering both. `Tests/GetterNameTests.swift` checks this.

Still different:

- A navigation bar's, toolbar's and tab bar's description lists the appearances
  that were set (`runBarDescriptionTests`) or asked for, a system tab item's its
  `systemItem`, and a group's whether it can be moved or left out
  (`runGroupCustomizationTests`). A text field's leaves out
  the private object that draws its background. A scene configuration's gives its
  name, where the system's gives the address of the name, which tells a reader
  nothing (`runObjectDescriptionTests`). A symbol's gives no
  insets of its content and the size of the symbol as it is drawn here (21 by 21
  points for `star`, 22 by 21 in the system): the symbols are not Apple's. A
  layout manager's leaves out the lines on the nodes and bytes of the system's own
  trees of glyphs and lines, which are not there to count. The
  space a system font's gives (`spc`) is narrower below 20 points, as its text is.
- A scroll view's recognizers send their actions to an object of its own, which
  their descriptions name, where the system's send them to the scroll view.
- `UIDevice` names an iPhone, and the traits with it. On Mac Catalyst the system
  names an iPad or a Mac, which is that platform's answer and not iOS's.
- A window scene has no `sizeRestrictions`, a drag interaction is off until it is
  turned on, and a Writing Tools coordinator's `behavior` is none: an iPhone's
  answers, where Mac Catalyst has restrictions, an interaction that is on, and
  the complete behavior.
- A key command made with `init` allows automatic localization and mirroring, and
  size restrictions and windowing behaviors made so allow everything, where the
  system's allow nothing. The ones a program is given by a factory or a scene
  are as the system's.

## Objects made with nothing, copies and archives

`Tests/ClassCreationTests.swift` has a line for each class UIKit exports: how
`init`, a copy and an archive of a new object end in the system's UIKit on Mac
Catalyst 27.0, an object, none, or an exception by name. The test does the same
here, each class in a child process. A list in it names the few that end
otherwise on purpose.

- Values, scenes, renderers, shapes and accessibility objects made with `init`
  have nothing in them, and properties the SDK declares non-null answer nil
  until they are set. A color made so raises an exception when its values are
  needed, but for a subclass that gives a `CGColor`; asked for its components
  (`getRed`, `getWhite`, `getHue`), it answers yes and gives none.
- What else such objects start with is the system's too, and pinned with the exact
  values by `Tests/ObjectDefaultTests.swift`: a renderer context has no context
  and no format, an event is of no kind (its type is -1), a touch has no taps, a
  scene session has an empty user info, a scene configuration is for no role. The
  classes of TextKit 2 are the exception to the first point: their texts, ranges
  and lists are empty where the system's answer nil. A union with a
  range made so is nowhere, and a list item can be made with no contents, marker
  attributes or children, where the system's answer nil.
- Classes the system refuses to make raise an exception of the same name:
  `UIApplication` after the first, `UIDocument`, the document pickers,
  `UIReferenceLibraryViewController`, `UIPrintInfo`, `UIPrinter`, `UIFontMetrics`,
  `UIStoryboardSegue`, `UIAccessibilityCustomAction`,
  `UIApplicationShortcutItem` and `NSDataAsset`.
- Making `UIScreen`, `UISceneAccessoryRegistration`,
  `UISceneWindowingControlStyle`, `UIViewLayoutRegion`,
  `UIDocumentBrowserTransitionController` or `UIStoryboardUnwindSegueSource`
  with nothing, or reading back an archived font made so, stops a program on the
  system by a fault, with no exception to say why. Here it makes an object,
  which does no harm.
- Copies and archives that the headers do not declare and the system's classes
  make: `Sources/UndeclaredConformances.m` lists most of them. Gesture
  recognizers write the system's keys (`Sources/UIGestureRecognizerArchiving.m`).
  A corner configuration can only be read with secure coding.
- A font descriptor made with `init` can be used like any other, from several
  threads too (`runValueOddityTests`). What ends by a fault now and then is the
  matching of fonts in a child made by `fork`, as `ClassCreationTests` makes them:
  Core Text asks another process for the fonts, which a forked child may not do.
  The system's ends so there as well.

Still different: `UIWindowScene.sizeRestrictions` is nil, where a scene made
with `init` on Mac Catalyst has one; and a `UIKey` with no text can be copied,
which raises an exception in the system. Describing one raises here too
(`runEmptyKeyTests`).

Values behave as the system's where that is unexpected, too (`ValueOddityTests`):
a shape inset twice is one inside the other, and keeps the radius and the frame it
was given; two `UIUserNotificationSettings` made with `init` are not equal; a
subclass of `UIColor` that gives a `CGColor` and nothing else cannot be drawn with
or made fainter; and a view that draws itself stays blank once a program takes its
layer's contents away, until it is marked; a label is drawn again for a new size,
as the other controls that draw themselves here are, and a program's own view is
not. Such a view is still drawn by
`layer.render(in:)`, which asks the layer's delegate, the right way up
(`runRenderedLayerTests`).

What a view does for itself (laying out, drawing, making its constraints, hearing
of a new tint) runs with the view's own traits as the current ones, and is done
again when a trait it read changes, and not for others (`runTraitReadTests`). On
Mac Catalyst a window's own new style lays out every view in it, which is not
done here. In a context UIKit made, shadows fall downward and are measured in
points, and a pattern's tiles start where the drawing did
(`runContextShadowTests`): Core Graphics' base space is set for it, by a function
it exports and declares in no header. UIKit takes two such functions by name,
`CGContextSetBaseCTM` and `CGContextGetBaseCTM`. This repository's Core Graphics
has neither yet; over it a pattern gets a matrix made from where the drawing
started (`PatternTilesTests`), and a shadow is measured in the bitmap's pixels
with y growing upward. A layer that is no view's and has a pattern
color for its background shows the tiles the right way up here; the system's
`layer.render(in:)` turns each over.

A view that draws itself starts on its background color, and on black where it
says that it is opaque and has none (`runOpaqueDrawingTests`).


Animations have the system's keys, and a completion is called as the animations
stop, with false when they were taken off (`runAnimatedChangeTests`,
`runAnimationEndTests`). What still differs: completions that are due at one
moment come in the order they were made, and in the system in another; the
animations' begin times are filled in at once; and a transition's page curl or
flip is a fade with a direction.

A property animator holds and moves what blocks, keyframes and transitions inside
its own change as it does the rest, runs to its end when nobody keeps it, and
keeps none of its views (`runAnimatorBlockTests`). What still differs: letting go
of one that is paused or stopped raises in the system and not here; the fraction
of one with a spring follows the spring here, past 1 where that does, and an
ease in and out there; and a repeating block that is paused stands where its pass
is here, and at an end there.

A rectangle with round corners has the system's path, also where a side has no
room for the curves of its corners (`runRoundedPathTests`, `runSqueezedPathTests`).

A resizable image drawn in a context of another scale than its own has its parts
where they belong here; the system cuts some of them off.

## What controls, text and lists start with

`Tests/ControlDefaultTests.swift` has the properties of new controls, labels,
stack views and cells that were compared with the system's on Mac Catalyst 27.0,
in a program with a window, and `Tests/TextInputOptionTests.swift` those of text
inputs:

- Text fields, search fields and text views have the newer input traits (inline
  prediction, math completion, grammar checking, password rules, the number pad
  popover, the writing tools' and the conversation's), archived under the
  system's keys by the class that archives each, and the optional members of
  `UITextInput`: attributed text, placeholders, dictation and the floating
  cursor. The traits are values; nothing here predicts, checks or completes.
- A text view, and a text field while it is edited, has its own undo manager
  (`Sources/TextUndo.swift`, `Tests/TextUndoTests.swift`). One undo takes back
  everything typed, deleted and replaced since the last undo or redo, and the
  actions the program registered between. The delegate is asked about each
  change, which it can refuse. Setting the text, also as it is typed or undone,
  leaves the changes to be taken back from the places they had; only with none
  made since the last undo or redo are the earlier ones forgotten.
- A table cell's label and separator go by the margins the table gives the cell,
  or by the cell's or its content view's own (`runTableCellMarginTests`).
- The separator of a cell with an image starts at the title, as the text below
  it does, and the rows of an inset grouped table are at the table's margins
  (`Sources/UITableViewCellPlacement.swift`, `Tests/TableCellLayoutTests.swift`).
- A cell that measures itself goes by the distance between two lines of its
  title's font, its line height and leading, in every text style and font
  (`Tests/TableCellLayoutTests.swift`).
- A label tells constraints of its new size when its text, font or number of
  lines changes, and of nothing when it is given the same again
  (`runLabelResizeTests`, `runSettledLayoutTests`).
- The headers and footers of an inset grouped table follow its margins and its
  width while they are on show, and are measured at the width of their content
  (`runHeaderMarginTests`). A content configuration of the delegate's stands
  where a title does, 16 points into a header and 32 in an inset grouped table
  (`runHeaderContentTests`). The labels of a header the delegate makes start at
  the table's margin, or 16 points from its edge (20 in a table wider than 402)
  where that is less, and each has its own place down the header
  (`runHeaderLabelTests`, `runHeaderLabelMarginTests`). A text too long for the
  table is cut 16 points before the other side; in a grouped table the system's
  reaches out of the table uncut.
- While a cell is edited its content moves in by 24 points from the margin and
  has margins of its own, and a line stands between an accessory and the reorder
  control (`runEditedCellTests`).
- Where the text runs from right to left (`Tests/MirroredLayoutTests.swift`): a
  table cell is the mirror image of one that runs from left to right, in every
  style, with its image, labels, indentation, accessories, editing and reorder
  controls, separator and swipe actions, and a section index is at the left.
  Constraints, margins and guides with a leading and a trailing side change
  sides, those with a left and a right do not; a distance made with
  `anchorWithOffset(to:)` goes by the directions of the views at its ends and
  not by that of the view that holds it (`runMirroredDistanceTests`). A drag
  across a row of a list shows the actions of the end it uncovers
  (`runListSwipeTests`). A flow layout turns its places
  around, and the collection view turns those of a compositional layout and of
  one that asks for it. Buttons, text fields, sliders, segmented controls, page
  controls and list content change the sides of their parts.
- On a Mac the system moves every view that constraints place to a whole point;
  here it is at a whole pixel, as on a screen of an iPhone.
- The detail, information, add and close kinds of a button draw a picture of
  their own, 26 by 26 points and 22 by 21 for the close button, and a button's
  title taller than its content reaches out of it uncut
  (`Tests/ButtonKindTests.swift`). The pictures are drawn here
  (`Sources/CellGlyphs.swift`); the system's are its symbols.
- The image of a disabled button that is not a custom one has the gray of its
  disabled title, and a configuration's image the color of its title
  (`runButtonImageColorTests`). While it is pressed, a custom button's image is
  darker, and every other kind's fades to 0.2 of its opacity, 0.4 in the dark
  style; an image of no rendering mode is a template in those
  (`Tests/PressedButtonTests.swift`).
- A button with a configuration places its image, title and subtitle by the
  image's placement, the paddings and both alignments
  (`runButtonPlacementTests`).
- A gray made with a white value is in the extended gray space of gamma 2.2
  (`runGrayColorTests`).
- A search field is 28 points high with a system font of 12 points or its text
  style's usual size, and grows with the font's line; with a font given by name
  it is 28 points high (`Tests/ButtonKindTests.swift`).
- The system spacing between baselines grows with the fonts: the lower line's
  height and what the upper font goes below its baseline more than the lower one
  does (`Private/Sources/UIKitPrivate/BaselineSpacing.swift`,
  `Tests/BaselineSpacingTests.swift`). A vertical stack's system spacing with
  baselines is the same one.
- An empty text field's baseline is 16 points below its line's top, whatever its
  font, and a label that shrinks its font to fit keeps the baseline of the font
  it was given (`Tests/BaselineTests.swift`).
- Text typed with `insertText:alternatives:style:` keeps its other readings in a
  text view as the attribute `NSTextAlternatives`, until a letter is typed in or
  next to the word or its end is deleted; a text field keeps none. They go
  through a secure archive under the system's names, marked as of low
  confidence when they were typed with that style
  (`Sources/TextAlternatives.swift`, `Tests/TextAlternativeTests.swift`).
- Moving text by a drag within one text is no change to its undo manager, which
  goes on to take back what was typed before by its place
  (`Tests/TextDragDropTests.swift`).
- Constraints between baselines use the line of text of the view each side names
  (`Sources/UIView+Baselines.swift`, `Tests/BaselineTests.swift`): labels,
  fields, text views that do not scroll, buttons, segments, images with a
  baseline and stack views, which also line their views up by it and space them
  by it. Before, a baseline was the view's top or bottom.
- Constraints, guides and stacks go by a view's alignment rectangle; an image
  view has its image's.
- `layoutMargins` adds the safe area and the margins the view preserves, as the
  margins guide does.
- A button without a configuration has room above and below its title, and a
  least width of 30 points, only while it has no image, background image or
  content insets (`Tests/ButtonTests.swift`); a background image is the least
  size of the button.
- Focus groups, effects and whether a text can be focused follow the window the
  view is in (`Tests/FocusMovementTests.swift`).

Different on purpose, because the system's answer belongs to the Mac, to the
way its views are built, or to the moment it was asked:

- What a view is made of: the private views, gesture recognizers, feedback
  generators and constraints inside the system's controls and cells. The ones
  here are listed where they are public classes. A segmented control draws its
  segments, so it is its own view for baselines, where the system names a label;
  `textInputView` is the text field or view itself, which its rectangles are
  measured in.
- The names of the system font, and the colors of an activity indicator.
- A label, a text view and a calendar say they are not opaque, which their
  layers are not on the system either.
- `supportsTextReplacement` follows `isEditable`, as documented.
- A new text view's `contentSize` is zero until it is laid out. The system's is
  a height with no width, and not the same each time it was asked.
- A label's background is nil, which draws as the system's clear color does.
- `UICollectionViewLayoutAttributes` made with `init` are a cell's, and the
  text properties and list configurations made so have the defaults of those the
  factories make, where the system's have zeros.
- `UIScrollView.directionalPressGestureRecognizer` is never nil, as declared.
- The parts of a list's or a content-unavailable configuration made with `init`
  are the defaults and not nil; see "Views, lists, tabs and their
  configurations made with `init`".
- A baseline goes with the height a view has. The system's goes with one it had
  before, and there is no single rule for how long. After a new height, with no
  window, a field, an image view, a button and a segmented control keep the old
  baseline until they are laid out again; in a window an image view and a plain
  button follow at once, a field's first baseline and a configured button's stay
  until something unrelated changes, and a segmented control takes one layout
  more, or several.
- A table that is turned around while it is shown turns all of its cells. The
  system moves their labels and separators and leaves the content and the
  accessories where they were until the rows are loaded again. A collection view
  turned back to left to right shows its cells as before, where the system leaves
  them mirrored.
- The width a text field with a left view asks for from right to left is that of
  its parts, so that its text fits. The system's is no such sum: with a left view
  of 20 points a field without a border asks for 110 points for a text of 135,
  and for -1 for one of 17. With a right view alone both ask for the text's
  width, the view's and a clear button's room (`runMirroredFieldSizeTests`).
- Where a button's title and image fill it, the image keeps its width; the
  system widens both in proportion, and so stretches the image.

Not done:

- `insertInputSuggestion:` tells the delegate of a suggestion, as documented for
  iOS 18.4, and no more; the suggestions come from the system's keyboard, and
  under Mac Catalyst the system's method tells nobody.
- Where a text set by the program is too short to have the place a change is
  taken back from, or a placeholder was taken out before typed text, the system's
  undo raises `NSRangeException`, while it does not where the text is as long or
  longer. Here what is there is replaced, on purpose: an exception at a shake of
  the phone is not something a program can count on.

## Constraints, stacks, updates and pickers compared step by step

Small programs were run over the system's UIKit on Mac Catalyst 27.0 and over
this one, with several changes in a row and a layout after each. What they
showed is pinned in `Tests/UpdateAndStackTests.swift`, in
`Tests/MirroredLayoutTests.swift` (`runMirroredConstraintTests`,
`runScrolledConstraintTests`) and in UIKitPrivate's `LayoutTests` and
`CompositionalLayoutTests`:

- A constraint of a greater priority is held before all those of a smaller one
  together, however many they are; the solver used to weigh their sum.
- A multiplied place counts from the superview of the second item, or from the
  item where it holds the constraint. A constraint tied to a scroll view from
  inside goes to its content and can give it its size. Only a scroll view's own
  bounds origin counts.
- A scroll view that changes size keeps its offset within its content.
- A stack keeps a hidden view's size across its axis and does not grow for it, and
  is empty with every view hidden. A proportional fill counts the stack's spacing
  and not a view's own. Even centers give way to views that resist compression at
  150 or more.
- A cell with list content, and the content's view, is never lower than the
  content's least height: 52 points on a phone, 44 for a sidebar row
  (`runListCellHeightTests`).
- A view's background follows the style of the view when that changes. List content
  has the label colors, and a list's cells the background colors, which follow it
  too (`Tests/StyleChangeTests.swift`).
- A table loads its rows again for a new text size, bold text or another scale, and
  keeps its selection and offset.
- A stack view is archived with the views it arranges and how, under the system's
  keys, a switch with its style and a date picker with its limits.
- A diffable snapshot applied to a view in a window changes the rows that differ,
  with or without animation, and keeps what stays selected: a table drops the
  selection of a row that is reloaded, a collection view keeps it.
- In a compositional layout a group whose items run out takes the length of those
  it has, a group that scrolls across is measured in the whole container, and the
  offset of a boundary item makes its section longer or shorter.
- A picker selects its last row after fewer rows were loaded, at the next layout.
  A calendar's days have no time zone, and those outside a new range are no longer
  selected.
- A slider's images keep their size, 11 points from the track, and count in the
  slider's.

Left as it is, with what was tried:

- The days a picker with wheels shows follow its limits when those cross; the
  system's wheels keep the last day they had.
- Under Mac Catalyst the system shows an iPad's rows at 0.77 of their height, so
  that an empty list cell is 40 points high. Here they have a phone's.

## Lists, sections and resized views where the system puts them

What changed since the lists above, each compared with the system's UIKit on Mac
Catalyst 27.0 by the tests named, which hold the system's places line by line:

- Tables place cells, accessories, editing controls, separators, section titles
  and the section index by the table's margins, the safe area
  (`insetsContentViewsToSafeArea`) and the readable width
  (`cellLayoutMarginsFollowReadableWidth`), in both directions, also as these
  change (`runTableSafeAreaTests`, `runTableReadableWidthTests`,
  `runHeaderSafeAreaTests`).
- The heights of headers and footers that have no view, title, height or estimate,
  and the space at the ends of a table, which header and footer views take away
  (`runTableEndTests`). Empty rows of a plain table, in both directions
  (`runFillerRowTests`).
- Rows and items stay where they are as others come, go and are measured
  (`runTableUpdatePlaceTests`, `runCollectionUpdatePlaceTests`); scrolling to one
  leaves room for floating headers and footers (`runTableScrollPlaceTests`,
  `runCollectionScrollPlaceTests`). The content and its offset have changed when an
  update returns, so an offset set next is the one the content keeps.
- Sections of a compositional layout that scroll by themselves: each kind of
  paging, scrolling to an item, the handler of the items on show, and where they
  are after an update (`runSectionScrollingTests`, `runSectionDragTests`), after an
  animated scroll from far away (`runSectionScrollToTests`) and after a change of
  layout (`runSectionLayoutChangeTests`).
- What sections are measured from, and the margins of list cells
  (`runContentInsetsReferenceTests`, `runListMarginTests`).
- The text of a cell for its indentation, separator inset, margins and image, in
  editing and out of a table too, two texts of two sizes on one line, and space
  above the headers of grouped tables (`runIndentedCellTests`,
  `runHeaderPaddingTests`); cells read back from an archive
  (`runCellReadBackTests`).
- Views that preserve their superview's margins hear of them as they change above,
  and what is placed by their margin guides follows (`runGuideTests`).
- What can be selected and stays selected: allowing several rows allows selecting,
  in editing too, and beginning or ending editing clears the selection unless
  several rows can be selected before and in it (`runListSelectionTests`).
- Autoresized views have their edges on whole pixels (`runAutoresizedPixelTests`),
  and a view with a transform is resized by its frame (`runTurnedResizeTests`).
  A stack gives the room left over to the first of the views that hug least along
  its axis, also after the axis changed (`runStackRoomTests`).
- Labels, text views and buttons are as high as their text is in the width they
  are given by constraints (`runWrappedTextLayoutTests`).
- Text a program inserts into a field or text view, or deletes, is not asked about,
  whether it is edited or not; what the keys type is. A line feed of the program's
  ends a field's editing, and other line breaks become spaces. The delegate hears
  of a selection that moved, then of the change, also at rest, and of a selection
  that setting the text moved (`runInsertedTextTests`).

Different on purpose:

- A wide table that is made with a safe area or readable width and shown at once
  keeps some margins of before it on the system until they change again; here they
  are right from the start.
- Under Mac Catalyst the system makes the rows of a table higher than about 917
  points at least 49 points high, and their top and bottom margins larger, as on
  the largest iPad. Here they are a phone's 44 in every table.
- A label that wrapped keeps the narrow width on the system when its superview
  becomes wider without a change of its constraints; here it wraps afresh.
- Cells of an inset grouped table are in a view of the section on the system, so
  that their frames begin at 0 there. Here they are in the table, as documented.

Not done:

- Selecting a range of a field that is not edited tells its delegate here, and not
  on the system.
- A list's disclosure mark takes 14 points on the system and 10.5 here, so the
  content beside it is 3.5 points wider.
- A paged section asked to center an item that is not in the middle of a page went
  to the page after the one the item's middle is nearest to in one of five tries;
  no rule was found, and here it is the nearest.
- The handler of a section that scrolls is told the section's own top as the
  vertical offset while it scrolls on the system; here it is the view's offset.
- The system asks a layout for `targetContentOffset(forProposedContentOffset:)` as a
  batch of changes ends, and does not follow the answer; here it is not asked.
- With a positive `estimatedSectionHeaderHeight` the system keeps the estimate for
  a header that has no constraints; here such a header has 28 points.

## Header fidelity: what still differs from the SDK

`Scripts/check-framework-abi.sh UIKit arm64-apple-ios18.0-macabi …` compares
the headers and Swift interface with the SDK's. What it still reports, and
why:

- **Property attributes at run time.** `UIApplication`'s three status bar
  properties, `UIViewController.parentViewController`,
  `UITabBarController.selectedViewController`, `UIBarButtonItem.buttonGroup`,
  `UIPrintFormatter.printPageRenderer` and the `view` of
  `UIFeedbackGenerator` and `UIContextMenuInteraction` have their accessors
  in Objective-C categories (`Sources/UnretainedReferences.m`), so that
  `property_getAttributes` reports what the system's does (`TB,R,N,GisStatusBarHidden`,
  `T@"UIViewController",R,W,N` and so on), and the weak ones go nil when
  what they point to is freed. One part still differs: for `buttonGroup`,
  `printPageRenderer` and the generator's and interaction's `view` the
  system also names a backing instance variable (`V_buttonGroup`), which a
  category does not have. Other properties implemented in Swift still have
  the attributes the Swift compiler writes.
- **Types of other frameworks not used yet.** AppKit is in this
  repository, but UIKit's headers do not import it: the two
  `NSToolbar…SidebarTrackingSeparatorItemIdentifier` constants are
  `NSString *` where the SDK has AppKit's `NSToolbarItemIdentifier`;
  `UIResponder` does not adopt AppKit's `NSTouchBarProvider`. Importing it
  is not possible yet: see "Missing on Mac Catalyst only" above.

Members the SDK declares in a category that has no availability are in the
same category here, so that they do not take their class's: `UIView`'s
`UIViewGeometry`, `UIViewHierarchy` and `UIViewRendering`,
`UIGestureRecognizer`'s `UIGestureRecognizerProtected`,
`UICollectionViewLayout`'s `UISubclassingHooks` and
`UIReorderingSupportHooks`, and `UIColorSystemColors`
for `UIColor`'s `lightTextColor` and `darkTextColor`. Each has its own
`@objc(Category) @implementation` extension in the class's source file; the
selectors and the exported symbols are the same as with one interface
(`CategoryPlacementTests.swift`).

Where the SDK declares a member non-null but the system answers nil, the
member is declared in a category with the SDK's type, and the class's own
`@implementation` answers nil, as observed on Mac Catalyst 27.0. This covers
`UIAccessibilityCustomRotorSearchPredicate.currentItem`,
`UIDictationPhrase.text`, `UILexiconEntry`'s strings and
`insertSnapshot:afterItem:`. `UIGraphicsImageRenderer(bounds:format:)` is
declared in a category too, because a subclass cannot narrow an inherited
initializer's format class. `UIScreen` adopts `UICoordinateSpace` in a
category kept out of the headers (`UIScreenCoordinateSpace.m`), as the system's
does.

Declarations reported missing:

- `UIPasteboardOptionConcealed` and
  `UIWindowSceneSessionRoleCameraCaptureAccessory` (see "Missing").
The comparison for Mac Catalyst reports these two and their two exports, four
differences in all (`Tests/ABI/known-gaps-maccatalyst.txt`). It could not be run for a
time: `swift-symbolgraph-extract` did not finish on a UIKit that imports this
repository's AppKit. AppKit's headers named enumerations of its own
(`NSTextTabType`, `NSLayoutConstraintOrientation`, `NSSpellingState`,
`NSTypesetterBehavior`) as members of classes that UIKit's headers define on
Mac Catalyst. `Scripts/appkit-placeholders.py` now gives them that Swift name
on macOS only, where the SDK has them.

For iOS (`arm64-apple-ios18.0`, and the simulator the same) the comparison
reports nothing more. What the SDK leaves out of Mac Catalyst is declared as
the SDK declares it:

- The values of `UITextFormattingViewController.FormattingStyle` and
  `FormattingDescriptor` and the two user-info keys of
  `UIApplication.CategoryDefaultError` are stored, as the SDK's are
  (`Tests/Headers/TextFormattingAvailability.swift`).
- `UITextFormattingViewController`, its delegate, component, configuration,
  style, descriptor and change-value classes, the component keys and sizes,
  the alignment, list, highlight and change-type names with every constant of
  theirs, and `UITextView.textFormattingConfiguration` are unavailable on Mac
  Catalyst in the headers, as in the SDK's. Objective-C sees each of them
  unavailable by itself (`Tests/Headers/Diagnostics/TextFormattingUnavailable.m`,
  type-checked with clang's `-verify` by `Scripts/test-uikit-headers.sh`). They
  are still built there, and a text view still answers the property's
  selectors, as the system's library does on Mac Catalyst 27.0
  (`Tests/TextFormattingAvailabilityTests.swift`).
- `UITextFormattingViewControllerChangeValue` is hand-written now: it holds
  its values, archives them and is copied to a new object. Nothing here makes one, since
  the panel's controls are not drawn.
- The Swift `FormattingDescriptor` is converted from and to the Objective-C
  descriptor on every read and write of a panel's `formattingDescriptor`.
  Those two conversions are not exercised by any test: the Swift type is
  unavailable on Mac Catalyst and no iOS program can be run here. What they
  rely on in the Objective-C descriptor is pinned on Mac Catalyst 27.0 (a new
  one has no list of fonts or colors, a line height of 0 and empty sets; a
  copy keeps every value). Going through a panel, an empty list of fonts or
  colors becomes no list and a line height that is not above 0 becomes none.

The static inline functions and static constants of the headers are matched
to the SDK's too: the scan names a static declaration of a header that is not
a system header after its file (`c:UIEdgeInsets.h@F@UIEdgeInsetsMake`), and
`Scripts/check-framework-abi.sh` puts those in the SDK's form before it
compares, so their availability and types are checked like any other's.

Swift declarations reported missing or changed: none, from 203.

`Scripts/check-framework-abi.sh` lists 80 more apart, each under a rule that
`Scripts/abi-inventory` describes and tests (`abi/swiftdecls.py`). A rule reads
the compiler's ABI descriptors of the SDK's module and of this one and the
binary's exported symbols; it names no declaration, and a declaration that
fails one of its conditions is reported as missing.

- `compilerDerivedSwiftMembers`, 34: `hashValue`, `hash(into:)` and `==`
  members the compiler derives here and the SDK's interface prints. Each has
  the SDK's mangled name, types and availability, its type conforms to the
  protocol on both sides, and the binary exports the function, or the getter
  and the property descriptor.
- `storedSwiftPropertiesBehindCustomMirrors`, 46: properties of the list
  content configuration, its image and text properties, and the view, cell and
  content-unavailable configuration states, which the SDK computes and this
  library stores. None of the types is frozen, the accessors and property
  descriptors are all exported, and every one of the types is
  `CustomReflectable` on both sides with a mirror that has no children, so no
  stored field shows (`Tests/ListContentReflectionTests.swift`). The size
  `MemoryLayout` gives for these types is not the system's (a list content
  configuration is one reference there); a type that is not frozen promises
  none.

The cell accessory values, the collection data source's handler values,
`UIImageReader` and its `Configuration`, and the arrangement values
(`UIOverlayArrangement.ViewProperties`, `UISplitArrangement.DimensionRange` and
`ViewProperties`) store their fields as the SDK's do, in the same order and
with the same private fields, so reflection shows the same thing. The constants
that could be stored (`standardDimension`, `automaticInsets`,
`UIImageReader.default`, `openNotificationSettingsURLString` and
`ContentHuggingElements`) are, and their getters are still exported.

The list content values, the content-unavailable state and
`UIShadowProperties` describe themselves as the system's do: one line with the
Objective-C class's name, an address and the fields that are set
(`ListContentDescription` in UIKitPrivate has the rules). Not reproduced: the
names of an image's preset color transformers (`Grayscale`, `Preferred Tint`,
`Monochrome Tint`; every transformer prints as `Custom` here), the text that
the system's text properties carry when read from a configuration that has
one, and the descriptions fonts and symbol configurations give of
themselves. A Bezier path's description is the system's, so a shadow's path
prints with its elements.

The check also lists the Swift declarations whose availability on the target
differs from the SDK's (`swiftAvailabilityDifferences`), which the coverage
step does not compare. Three are left, all initializers Swift makes for types
of the headers: `NSDirectionalEdgeInsets.init()` and
`init(top:leading:bottom:trailing:)` (the SDK's are from Mac Catalyst 13.1,
the first there is) and `UIWindowScene.PresentationStyle.init(rawValue:)`
(deprecated in 17.0 in the SDK). `SwiftAvailabilityDifferences.txt` names
them, and the check fails, with an `error:` line and exit status 3, for any
other: the tests are built for one deployment target and cannot tell one
introduction version from another, so this is what keeps a declaration's
availability from drifting.

`UIColor`, `UIImage`, `UIFont`, `UIFontDescriptor` and `UIFontMetrics` are
`NS_SWIFT_SENDABLE`, as in the SDK. Their values are written only while the
object is being made. The values filled in on first use are kept under
locks: a color's Core Graphics color, an image's own asset, a font's
metrics and Core Text font. The drawn symbols and the named colors and
images already were. `SendableValueTests.swift` asks for each from many
threads at once. The diffable data sources print `@MainActor
@preconcurrency` and the SDK's availability on each member.

## `UITraitBridgedEnvironmentKey`

`Sources/Overlay/TraitBridging.swift` declares the protocol as the SDK's UIKit
does: it refines `SwiftUICore.EnvironmentKey` and is marked as originally
SwiftUI's (iOS and tvOS 26.0). So UIKit links SwiftUICore, and every program
that loads UIKit loads that library too, as on the system.

- **What it exports.** The seven symbols the SDK's stub lists, under SwiftUI's
  name (`$s7SwiftUI28UITraitBridgedEnvironmentKey…`: the protocol descriptor,
  the base conformance descriptor, the requirements' base descriptor, and a
  method descriptor and a dispatch thunk for each requirement). Each has the
  stub's `$ld$previous` entry too, which the linker reads: it binds a program
  built for a system before 26.0 to SwiftUI's install name instead.
  `PreviousInstallNames.json` gives the compiler that name, by way of
  `swiftc-flags`.
- **What SwiftUI has.** A type alias to the protocol and none of the symbols.
  It re-exports UIKit, so a program that looks for them in SwiftUI finds them
  here (`Frameworks/SwiftUI/README.md`).
- **What it is built with.** The SDK's SwiftUICore, its interface and its stub,
  as for any framework of the system's: the library with that install name is
  found at run time. Nothing of SwiftUI is built for it. The compiler refuses
  the import in a source file, since the SDK's interface says that the module
  is a part of SwiftUI, so `Scripts/build-implemented-framework.sh` reads it
  from a copy that does not say so, for the modules named in `SDKInterfaces`;
  the stub names UIKit among the libraries that may link it. The SwiftPM
  targets leave the overlay out, and need none of this.
- **What it needs of SwiftUICore.** One symbol, `EnvironmentKey`'s protocol
  descriptor. `Tests/ABI/swiftuicore-symbols.txt` lists what UIKit binds:
  `Scripts/test-uikit-abi.sh` fails when that changes, or when UIKit links
  SwiftUI, and `Scripts/test-swiftuicore.sh` looks for each symbol in this
  repository's SwiftUICore.
- **What starts with it.** SwiftUICore binds names of UIFoundation, QuartzCore
  and Core Text, private ones too, so a UIKit program starts only where those
  have them. This repository's do. `Scripts/test-uikit-swiftuicore.sh` runs a
  plain program (`Tests/SwiftUICore/PlainProgram.swift`: a navigation
  controller, a table, a stack view and text) on Mac Catalyst over this
  repository's five together, after the system's. They are over the system's
  CoreGraphics: this repository's lacks names both UIKit and SwiftUICore bind.

`Tests/SwiftUICore/TraitBridging.swift` is a program with a key of its own that
writes and reads a trait through the protocol. `Scripts/test-uikit-headers.sh`
runs it on Mac Catalyst over the system's UIKit and then over this one, with
the system's SwiftUICore for both. `Frameworks/SwiftUI/Tests/BridgedTrait.swift`
adds the environment and hosted views, over the system's UIKit. This
repository's SwiftUI has not been run over its UIKit: SwiftUI binds 22 names of
UIKit that only the system has (`_UIUpdateSequence…` and the like).

Not placed as the SDK has them are six keys' conformances to the protocol, which
its UIKit exports (four of them on iOS, without `ReduceDesktopTintingKey` and
`MaxAllowedSystemUIContentHeadroomKey`):

- `AppearsActiveKey` and `TypesettingConfigurationKey` are `package` types of
  SwiftUICore. UIKit could name them only if it were compiled into SwiftUI's
  package, against its module and not its interface, and no framework here is
  built on another's private module. The second conforms in SwiftUI, where it
  did before; what the first does is written where SwiftUI makes the traits.
- `ReduceDesktopTintingKey` is private to its file in SwiftUICore.
- `ToolbarSystemVerticalBarEdgeKey`, `ToolbarVerticalBarEdgeInternalKey` and
  `MaxAllowedSystemUIContentHeadroomKey` are not written.

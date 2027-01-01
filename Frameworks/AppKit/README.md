# AppKit

AppKit as a framework of its own, built the way UIKit is: the Objective-C
interface is the headers in `include/<Name>/`, written for this project from Apple's
public documentation and the SDK's declarations, and every class behind them
is Swift, declared with `@objc @implementation`. A program built against the
SDK sees plain Objective-C classes, so it can subclass them from Objective-C
or Swift.

Build and test, on a Mac with Xcode:

    Scripts/build-implemented-framework.sh AppKit <output directory>
    Scripts/test-implemented-framework.sh AppKit

AppKit builds for macOS (`arm64-apple-macos15.0` by default); `FRAMEWORK_TARGET`
picks another, `x86_64-apple-macos15.0` for Intel.

Programs written in Swift import AppKit's textual interface, not its binary
module (the `InterfaceOnly` file), so that they can override what the headers'
classes declare. The names those programs use and AppKit's own Swift spells
otherwise are in `ClientNotes.apinotes`. The older attribute-based
accessibility methods of every object are visible to Swift, since programs
override them; the members of the `NSAccessibility` protocol that the headers
repeat on classes are not.

What the library must keep to:

- The framework's headers, not the SDK's, define `AppKit` while it builds.
- Swift names the SDK's API notes give (`mouseDown(with:)`, `tryToPerform(_:with:)`)
  are set in the headers with `NS_SWIFT_NAME`, since nothing else carries them.
- A property whose getter has another name (`isARepeat`) keeps the property's
  selector in the Swift declaration and names the getter's on its `get`, so
  both the property and the getter exist for the runtime.
- A view's designated initializers are `init(frame:)` and `init(coder:)`, as in
  the SDK's headers. `init` makes a view through `init(frame:)` with an empty
  frame, and the controls' class methods (`radioButtonWithTitle:target:action:`
  and the like) through `init`, so a subclass's own initializer runs and the
  subclass is what they give (`ViewTests`). AppKit's own Swift subclasses of a
  view are made with `init(frame:)`.
- A type that the text headers of another module may declare again (the
  paragraph style, the tab stop, the text attachment and its layout protocol,
  the line fragment, the adaptive image glyph, the line break modes and the
  underline styles) is declared as the SDK's header declares it: the same
  protocols, members, types and order, and for an enumeration the same
  enumerators and the same ones given a value. A compiler that sees both
  declarations takes any difference for an error.
- Everything is built over the public interfaces of the frameworks below it.

## Present

- `NSEvent`: the event kinds, masks, modifier flags and phases with their
  values, and the read-only properties of key, mouse, scroll, gesture and
  application events. The base class is an application-defined event with
  every detail zero; a subclass reports its own. `window` (by window number)
  and `trackingArea`; the factory methods for mouse, key and other events,
  and `subtype`.
- `NSResponder`: the responder chain (`nextResponder`, not retained), first
  responder hand-over, every event message passed up the chain,
  `tryToPerform:with:`, key equivalents, service requestors and the undo
  manager of the chain.

- `NSCursor`: the standard shapes as shared objects, the current cursor, the
  push and pop stack, counted hiding and the set-on-mouse flags. It holds
  state only; a platform backend shows it.

- `NSView`: frame and bounds with frame and bounds rotation, bounds scale and
  origin, flipped coordinates, the subview tree and its hooks, hit testing,
  conversion of points, sizes and rectangles between views, tags, hiding,
  alpha, layer backing over the QuartzCore layers of this repository,
  autoresizing by the documented arithmetic, the layout and display marks, and
  tracking areas as state.
- Drawing in views: `display`, `displayIfNeeded`, `setNeedsDisplayInRect:`,
  `drawRect:` in a context with the view's coordinates, flip and clip,
  `lockFocus`, `visibleRect`, and
  `bitmapImageRepForCachingDisplayInRect:` with
  `cacheDisplayInRect:toBitmapImageRep:`. A window draws its views over its
  background colour into a bitmap of its own, which a backend takes with
  `_compatRenderedBitmap`; only a visible window draws from the display
  methods.
- Auto Layout: `NSLayoutConstraint`, the anchor classes (`NSLayoutAnchor`
  and its x, y and dimension kinds, including system spacing and the
  difference of two anchors), `NSLayoutGuide`, and the layout members of
  `NSView`: its anchors, `constraints` with add and remove, activation,
  intrinsic content size, hugging and compression resistance priorities,
  `fittingSize`, alignment rectangles, and layout guides. The visual format
  language is read by `AppKitPrivate`, which also holds the constraint solver
  (a simplex solver with weighted strengths). `layoutSubtreeIfNeeded` solves
  the whole tree the view is in: views that translate their autoresizing
  masks keep their frames as the mask would resize them, views with
  constraints are placed by them, and the rest stay where they are. Frames are
  rounded to the backing scale of the window or main screen. Constraints on a
  guide stand for a rectangle of its own that is empty until constrained.
  Constraints place a view's alignment rectangle. Safe area insets (the
  additional ones and the part of the superview's safe area a view
  overlaps), `safeAreaRect`, `safeAreaLayoutGuide` and `layoutMarginsGuide`
  (20 points inside the safe area) are kept; a window's content view grows to
  meet its content's required constraints; `hasAmbiguousLayout` reports, in a
  window, a view the constraints leave undecided. A visual format that cannot
  be read raises `NSInvalidArgumentException`.
- `NSStackView`: arranged views in a row or column with spacing, custom
  spacing, edge insets, alignment, the five distributions, detaching of hidden
  views, gravity groups and the priorities as state. The arrangement is
  computed by `AppKitPrivate` and placed by the stack's own layout; inside
  Auto Layout the stack takes the size its views need. A row too short for
  its views shrinks those resisting compression below priority 500, a view
  whose visibility priority is "not visible" is detached, and rows align
  first and last baselines. Other visibility priorities do not hide views as
  the stack narrows.
- Scroll views: `NSScrollView` with its clip view, scrollers, rulers,
  borders, scroller styles and autohiding, content insets, magnification,
  line and page scrolling, scroll-wheel and scroller tracking with momentum,
  floating subviews and the find bar slot; `NSClipView` with bounds
  constraining and copies-on-scroll state; `NSScroller` with its parts, knob
  geometry and widths; `NSRulerView` with its markers and thickness.
- Containers: `NSBox` (title positions, box types, borders, fills and
  separators), `NSSplitView` (dividers, holding priorities, collapsing,
  arranged subviews and the delegate's constraints), `NSTabView` and
  `NSTabViewItem` (tab positions and borders, selection, the delegate and
  content rectangles) and `NSGridView` with its rows, columns and cells
  (placement, padding, spacing, hidden tracks and merged cells).
- `NSTrackingArea`: the rectangle, options, owner and user info of an area.
- `NSWindow`: frame and content rectangles by style, the content view,
  title, style, show and hide, key and main status, the first responder,
  the delegate protocol, the screen, and `sendEvent:` routing of mouse and
  key events. Its settings (level, movability, hiding, collection and
  animation behavior, title visibility, toolbar style, subtitle, represented
  file, sharing, size limits, increments and aspect ratios), centering,
  cascading and constraining to a screen, backing conversions, child windows,
  sheets with their completion handlers, and saved frames by name. It shows
  nothing; a platform backend reads the state.
- `NSScreen`: frame, visible frame, scale and name, which a backend sets
  through the `_compat` methods.
- `NSApplication`: the shared application, its delegate, activation policy,
  active, hidden and running state, `windows`, `keyWindow` and `mainWindow`,
  the event queue (`postEvent:atStart:`, `nextEvent`, `discardEvents`),
  `sendEvent:` routing, `sendAction:to:from:` and `targetForAction:` through
  the responder chains, `run`/`stop:` and `terminate:` with
  `applicationShouldTerminate:`. A platform backend feeds it through
  `_compatSetEventSource:`, `_compatSetActive:` and
  `_compatSetTerminationHandler:`; no operating system call is made here.
  The modal loop (`runModalForWindow:`, `stopModal`, `abortModal`),
  `orderedWindows` and `enumerateWindowsWithOptions:usingBlock:`, presentation
  options, occlusion state, the services menu and provider as state,
  `hideOtherApplications:`, `unhideAllApplications:` and
  `preventWindowOrdering`. The application icon and attention requests are
  under Dock below.
- `NSMenu` and `NSMenuItem`: the item tree, titles, key equivalents and
  masks, target and action, state, enabled and hidden flags, separators,
  section headers, submenus, copying, change notifications, `update` with
  `NSMenuItemValidation`, and `performKeyEquivalent:`. `NSApplication.mainMenu`.
  Tracking an open menu through the application's events (`popUpMenuPositioningItem:atLocation:inView:`,
  `popUpContextMenu:withEvent:forView:`, `cancelTracking`), with the mouse, the arrow keys, type-select and
  submenus; the delegate's update, highlight, open and close messages; menu sizes and the font; the highlighted
  item; the remaining item properties; keyed coding of menus and items; and the menu bar model a backend reads
  through `_compatMenuBarEntries`, `_compatPrepareMenuBarMenuAtPath:` and `_compatChooseMenuBarItemAtPath:`.
- `NSViewController`: view loading (`loadView` loads the controller's nib, the one a storyboard names or the one
  named for its class, and makes an empty view when there is none), `viewDidLoad` and the appearance callbacks, the represented object, the title (which a window's content view controller gives the
  window), children, and presentation through an animator, as a sheet, as a window or in a popover, with
  `dismissViewController:` and `dismissController:`, the storyboard it came from and its segues.
- `NSWindowController`: the window, given, made from a storyboard scene or loaded from its nib (by name or path,
  with its owner as File's Owner), the frame autosave name, cascading, the document and the window title taken
  from it, and showing and closing. `NSWindow.contentViewController`,
  `windowController` and `windowWithContentViewController:`, and title bar accessory controllers.
- `NSSplitViewController` and `NSSplitViewItem` (the factories' sizing and collapsing values, toggling the sidebar
  and inspector), `NSTabViewController` (its items, selection and title), `NSPageController` (the arranged
  objects, history navigation, the delegate's controllers) and `NSTitlebarAccessoryViewController`.
- `NSPopover`: showing against a rectangle of a view on the preferred edge or where the screen has room, content
  size, behavior, `performClose:` with the delegate's consent, and the show and close notifications.
- `NSColor`: the device, calibrated, sRGB, Display P3, gray and CMYK
  factories, hue/saturation/brightness, the standard colors, and the named
  system colors with their light-appearance values.
- `NSGraphicsContext`: contexts over a `CGContext` and over 8 bit bitmaps,
  the current context and its save/restore stack (kept with CoreGraphics's),
  flipping, antialiasing, interpolation, compositing and pattern phase.
  `NSColor.setFill`, `setStroke`, `set`, `drawSwatch` and `cgColor`.
- `NSBezierPath`: path building, arcs, rounded rectangles, fill, stroke and
  clip, winding rules, line width, caps, joins and dashes, transforms,
  containment, bounds, flattening, reversal and `CGPath` conversion. The
  `NSRectFill`, `NSFrameRect` and `NSRectClip` families and their `CGRect`
  forms in Swift.
- Text: `NSString` and `NSAttributedString` drawing and measuring over
  CoreText, with font, colors, kern, underline, strike through, the paragraph
  style's alignment, wrapping, truncation and spacing, and `NSTextAttachment`
  images; `NSStringDrawingContext` and the drawing methods that take one.
- Text documents: `NSAttributedString` reading and writing of plain text, Rich
  Text Format, RTFD (as a directory or flat) and HTML, with their document
  attributes, the readable and writable type lists, and the
  `NSMutableAttributedString` fix-ups, alignment and writing direction setters.
  The formats are read and written by `AppKitPrivate`. Word, Word XML,
  OpenDocument and web archive documents are not read or written.
- `NSParagraphStyle`, `NSTextTab`, `NSShadow`, `NSStringDrawingContext`,
  `NSAdaptiveImageGlyph`, `NSTextList`, the text blocks and tables,
  `NSTextAttachment` and `NSTextAttachmentViewProvider` are implemented once, in `Frameworks/UIFoundation`,
  which AppKit links and re-exports as the system's AppKit does; UIKit uses
  the same classes.
- `NSParagraphStyle`: tab stops (`NSTextTab`), writing direction,
  hyphenation, tightening, header level, text lists and text blocks as
  state. `NSTextList` markers in every numbering and bullet format. `NSTextBlock`, `NSTextTable` and `NSTextTableBlock` keep
  their sizes, edge widths and colors, give content and bounds rectangles,
  and are archived with secure coding in the system's key layout.
- `NSTextAttachment`: data, file wrapper and type, the lazily made
  `NSTextAttachmentCell`, layout padding and the attachment view flags.
- `NSImage`: size, the name registry (`imageNamed:`, `setName:`), the list of
  representations, the template flag and the alignment rectangle; images from
  and to `CGImage`, `drawInRect:fromRect:operation:fraction:`,
  `drawAtPoint:fromRect:operation:fraction:` and lock focus.
  `NSImageRep` and `NSBitmapImageRep` hold raw pixel buffers (chunky and planar
  layouts, the 32 byte row rule, 8 and 16 bit samples) with `colorAt`,
  `setColor`, `getPixel`, `setPixel` and `CGImage`.
- `NSGradient`: colors at locations in a color space (sRGB unless given), stops
  kept sorted, a lone color given a twin, `interpolatedColorAtLocation:`,
  drawing along a line, at an angle across a rectangle or path, between
  circles and radially, and coding.
- `NSShadow`: offset, blur radius and color (black at a third by default),
  `set` on the current context, copying and coding.
- `NSColorList`: ordered named colors made by name and found by name, with
  insertion (a key the list has moves to the index), replacement, removal and change notifications, and `.clr` files
  in the system's keyed-archive layout (read, written, found in the Colors
  folders and removed).
- `NSColor` secure coding in the archive layout the system reads and writes
  (calibrated, device, gray, CMYK and catalog colors, others with their
  components and color space).
- `NSPasteboard` and `NSPasteboardItem`: named and unique pasteboards in this
  process, change counts, items with flavors, the older type names listed
  next to the current ones, promised data from the owner or a data provider,
  property lists, and `writeObjects`/`readObjects` for strings, URLs and
  pasteboard items.
- Window depths: `NSWindow.Depth.bestDepth`, `availableDepths`, `bitsPerPixel`,
  `bitsPerSample`, `isPlanar`, `colorSpaceName` and
  `NSColorSpaceName.numberOfColorComponents`.
- Image files over ImageIO: `NSBitmapImageRep(data:)`, `imageReps(with:)`,
  `representation(using:properties:)` for TIFF, BMP, GIF, JPEG (with
  `NSImageCompressionFactor`), PNG and JPEG 2000, `tiffRepresentation`, and
  `NSImage(data:)`, `NSImage(contentsOf...)` and `tiffRepresentation`.
- `NSFont`: system, bold, weighted, monospaced and user fonts with their
  metrics as state (the system face's metrics scale linearly with size), the
  standard sizes, equality by name and size, the Helvetica and Menlo bold and
  italic faces, `fontDescriptor` and `fontWithDescriptor:size:`, the covered
  characters, glyph advances and bounds through CoreText (one at a time or in
  bulk, by `CGGlyph`, `NSGlyph` or packed glyphs), glyphs by name, fonts made
  with a matrix, the user's chosen fonts kept in the defaults, the screen and
  printer fonts, `preferredFontForTextStyle:options:` and archiving. Any other
  installed font is made by name and measured through CoreText.
  `NSFontManager` tells its traits and weight and converts it to bold and
  italic, but doesn't step its weight or list its family.
- Toll-free bridging of `NSFont`, `NSFontDescriptor` and `NSFontCollection`
  with this repository's CoreText (`Scripts/test-font-bridging.sh`).
- `NSFontManager`: the selected font, trait, weight, size, family and face
  conversions over a table of families (in `AppKitPrivate`), available fonts
  and members, `changeFont:` actions and the standard collections.
  `NSFontPanel`: the shared panel, its accessory view, enabling and the
  conversion of a font; the panel draws no font lists.
- `NSFontDescriptor`: attributes, symbolic traits, design and name
  resolution through CoreText, secure coding.
- `NSTextStorage`, `NSTextContainer`, `NSLayoutManager`: editing with
  notifications and delegate calls, exclusion paths, line fragments from a
  CoreText typesetter, bounding rects, hit testing and drawing, and the
  typesetter, attachment scaling, screen font and hyphenation settings. Tabs go
  to their paragraph's stops, one with no stop on its line starts the next, and a
  container without a width or a height has no end there, in drawn strings too;
  with no stops at all a drawn string still has those lines, where the system
  measures the first alone.
  `NSTypesetter` and `NSATSTypesetter`: settings, the shared typesetter,
  paragraph-at-a-time layout with CoreText line breaks, tab stops, control
  character actions and the glyph storage calls handed to the layout manager.
- TextKit 2: `NSTextRange`, `NSTextContentManager`, `NSTextContentStorage`,
  `NSTextLayoutManager` and `NSTextViewportLayoutController`, with locations as
  offsets into the text storage and layout done by a TextKit 1 layout manager
  that the TextKit 2 one keeps; text elements and paragraphs, layout and line
  fragments, selections, selection navigation and the attachment view
  provider registry.
- `NSText`, `NSTextView`: editing, selection, movement and deletion commands,
  mouse selection, typing attributes, notifications and drawing; undo with
  coalesced typing, several selected ranges, marked text and the text input
  client methods, link and attachment clicks, paging by the visible height,
  the ruler and font panel hooks as state, and the spelling commands; the
  kerning, ligature, baseline, outline, script and underline commands, word
  completion, the pasteboard and drag types under their older names, reading
  and writing the selection, smart insertion and deletion, text checking
  marks, highlights, RTF and RTFD in and out, and the text view factories.
  Selection and word logic are in `AppKitPrivate`.
- The field editor: `NSWindow`'s `fieldEditor:forObject:` and
  `endEditingFor:`, `NSCell`'s edit and select methods and `NSControl`'s
  `currentEditor`, with the return, tab and backtab movements.
- `NSTextInputContext`: one per text view, turning key events into text or
  commands through the standard key bindings (in `AppKitPrivate`).
- `NSSpellChecker`: checking, guesses, completions, ignored and learned
  words against the system word list `/usr/share/dict/words` (in
  `AppKitPrivate`), and the spelling and substitutions panels as hidden
  panels; spelling and orthography checking results, answered at once or
  later on another thread, and candidates from the guesses. Grammar is not
  checked; `NSTextCheckingController` keeps its client and checks nothing.
- `NSCell`, `NSActionCell`, `NSButtonCell`, `NSTextFieldCell`: values and their
  conversions between text and numbers (grouped digits as a control shows
  them), formatter hooks, the state and its next state with the mixed state,
  the editable and selectable coupling, the button type masks, the tracking
  loop, cell attributes, sizes and the title, image and drawing rectangles,
  hit testing, copying, and drawing of text cells, push buttons, check boxes
  and radio buttons. `NSImageCell` and `NSImageView`: the image with its
  alignment, scaling and frame styles.
- `NSControl`: target and action, tag, enabled, values, `sendAction:to:`,
  `sendActionOn:`, `performClick:`, and following the mouse for cells that ask
  for it.
- `NSButton`: title, state, type (push, switch, radio and the rest), key
  equivalent, bezel state, `performClick:` with radio groups, and the
  factory methods.
- `NSTextField`, `NSSecureTextField`: value, placeholder, editable and
  selectable, editing through the window's field editor with the delegate
  calls, notifications and validation, and bullets in a secure field; attributed
  placeholders and labels, tightening, line break strategy and text completion
  as state. `NSSearchField` and `NSSearchFieldCell`: recent searches with their
  limit and autosave name, the menu template, the button cells and rectangles,
  and when the search string is sent.

- `NSSlider`, `NSSliderCell`, `NSStepper`, `NSStepperCell`,
  `NSProgressIndicator`, `NSLevelIndicator`, `NSLevelIndicatorCell`: ranges and
  clamping, tick marks and snapping, the slider's knob, bar and tick geometry
  and mouse tracking, stepper steps with wrapping, the progress value and
  `observedProgress`, level thresholds and tick values. The numbers live in
  `AppKitPrivate`. The slider steps with the arrow keys (a twentieth of the
  range, the alternate increment, the next tick, wrapping when circular) and
  the page keys, and draws its bar, tick marks and knob. `NSSliderAccessory`
  and `NSSliderAccessoryBehavior`: the standard behaviors move the slider to
  an end or step it, the others send a message or call a block. Auto-repeat
  and the level indicator's colors and rating images are not written.
- `NSSwitch`: its state, the click that turns it over and mouse tracking.
- Cells and controls: control events (`addTarget:action:forControlEvents:`),
  the older entry types, number formats and mnemonics, button tints,
  accelerator levels and compression, cell drag images and cursor rects.

- `NSSegmentedControl`, `NSSegmentedCell`: segments with label, image, width,
  tag, menu, tool tip and flags, the selection by tracking mode, and clicks
  (the segment the mouse went down in, toggled in select-any, let go after
  the action when momentary). Segments are drawn, with alignment and menu
  indicators, and the key segment moves.
- `NSBrowser`, `NSBrowserCell`: columns of rows from the delegate (item,
  matrix or row-count delegates), paths, the selection in each column, column
  widths and frames, titles, matrices and the delegate's messages; drawing.
- `NSRuleEditor`, `NSPredicateEditor`, `NSPredicateEditorRowTemplate`: rows
  in the four nesting modes, criteria from the delegate or the templates, the
  criteria new rows take, the predicate built from the delegate's parts or the
  templates, rows built from a predicate, template matching, archiving and
  templates from an entity's attributes; rows are laid out as pop-ups, labels
  and views with add and remove buttons.
- `NSDictionaryController`, `NSDictionaryControllerKeyValuePair`: a pair for
  each entry, included, excluded and localized keys, and adding, renaming and
  removing entries through the pairs.
- `NSCollectionViewItem` (outlets, copies and dragging components),
  `NSMenuItemBadge`, `NSTableViewRowAction`, the base `NSColorPicker` and
  `NSColorSampler` (a session ends at once, as a cancelled one does).
- Collection view layouts: compositional layouts (items, groups, sections,
  boundary and decoration items), invalidation contexts, update items,
  transition layouts, drop targets and gap indicators; supplementary views
  registered by class or nib.
- `NSPathControl`, `NSPathCell`, `NSPathComponentCell`: the location, a
  component cell for each part of its path, style and colors, as state.
- `NSTableView`, `NSTableColumn`: columns with header and data cells, the
  row count from the data source, the selection rules (single, multiple,
  empty, command and shift clicks, arrow keys) and notification, rows of
  their own heights, `tile`, cell-based drawing (background, alternating
  colors, grid, selection), view-based rows with the delegate's cell views
  reused after their rows go, and sorting through the header with indicator
  images and the highlighted column, row actions, the drag masks, validation
  of select and deselect all, the pre-10.9 calls, and archiving a column and
  its cells. `NSTableHeaderView`, `NSTableHeaderCell`, `NSTableRowView`,
  `NSTableCellView`.
- `NSOutlineView`: the data-source tree, expanding and collapsing (with
  children, and nil for the whole tree), levels, parents, child indexes, item
  and row lookups, disclosure clicks and keys, and the selection kept across
  changes.
- `NSCollectionView`: data-source items placed by `NSCollectionViewFlowLayout`
  or `NSCollectionViewGridLayout`, the content and prototype grid, registered
  item classes, selection and hit testing.
- `NSMatrix`, `NSForm`, `NSFormCell`: the cell grid, its modes and selection
  rules, sizing, actions and decoding from archives. `NSPopUpButton`, `NSPopUpButtonCell`,
  `NSMenuItemCell`: items, the chosen item, pull-down menus, sizes.
  `NSComboBox`, `NSComboBoxCell`: their own list or a data source, the
  chosen index and completion. `NSColorWell` and `NSColorPanel`: the shared
  panel's color, action and settings, with the color lists it is given.
- Bindings: `bind:toObject:withKeyPath:options:`, `unbind:`,
  `infoForBinding:`, `exposedBindings` and the editor protocols, for text
  fields, buttons, sliders, pop-ups, combo boxes, segmented controls,
  matrices, tab views and progress indicators. `NSController`,
  `NSObjectController`, `NSArrayController`, `NSTreeController`, `NSTreeNode`,
  `NSUserDefaultsController`.
- `NSStatusBar`, `NSStatusItem`, `NSStatusBarButton`: items, lengths,
  buttons, menus, visibility and autosave names, as state.
- `NSDatePicker`, `NSDatePickerCell`: the date inside optional limits, style,
  mode, elements, calendar, locale and time zone.

- Nibs and storyboards: `NSNib`, `-[NSBundle loadNibNamed:owner:topLevelObjects:]`,
  `NSStoryboard` and `NSStoryboardSegue`, with the controllers above. Compiled nibs are read in all three forms ibtool and
  older tools write (NIBArchive, keyed archives and typedstreams), flat or as
  `.nib` directories, from the bundle's resources and its Base and English
  localizations. Loading makes the objects through `-initWithCoder:` with a
  coder over the archive, stands in the owner, the application and the
  placeholders passed in, turns window templates into windows and custom
  objects, views and class swappers into the classes they name (a class
  from the main program is found under its module), makes the outlet,
  action, runtime attribute and tool tip connections, sends `-awakeFromNib`
  and shows the windows marked visible. `-initWithCoder:` reads the archived
  state of `NSView`, `NSControl`, `NSButton`, `NSTextField`, the cells,
  `NSMenu` (the main, services, help and windows menus become the
  application's) and `NSMenuItem`, the containers (stack, split, scroll,
  tab, box and grid views), tables and outlines, text views with their
  storage, layout managers and containers, matrices, combo boxes, date
  pickers, sliders, toolbars, drawers, popovers, controllers, constraints,
  guides, colors, color spaces and shadows, and `-encodeWithCoder:` writes
  the same keys. A
  storyboard makes its controllers scene by scene, loads a view
  controller's view from its own nib when it is first asked for, and
  performs the segues of its triggers with `prepareForSegue:sender:`.
  The archive formats are read in `AppKitPrivate` (`NibArchive`,
  `NibObjectData`, `StoryboardInfo`).

- Documents: `NSDocument` and `NSDocumentController` with document types
  from the bundle's `CFBundleDocumentTypes`, reading, writing and reverting
  through URLs, file wrappers and data, autosave settings, change counts,
  window controllers and the recent documents list.
- Printing: `NSPrintInfo` with the system's defaults and paper names,
  `NSPrintOperation` writing PDF (to data, a path, or the job's save URL),
  paginating views that give their own page ranges, `NSPrinter` over the
  printing system's printer list, `NSPageLayout`, `NSPrintPanel` and
  `NSHelpManager`. There are no print or page setup dialogs: the panels
  answer at once as if accepted.
- Panels: `NSPanel` (floating, key only if needed, working when modal, never
  main), and `NSSavePanel` and `NSOpenPanel`, made with `init` or their
  factory methods, with the system's defaults, allowed types and their delegate hooks. A panel shows nothing by
  itself: it asks the file chooser the platform installs in
  `AppKitPrivate.FileChoosers.current`, and cancels at once when none is
  installed.
- Workspace: `NSWorkspace` over Launch Services (opening files, URLs and
  applications, default applications, the trash, copies, file system
  information, file labels), `NSWorkspace.OpenConfiguration`, and
  `NSRunningApplication` over the process table.
- `NSSound` over the system audio player: named sounds from the bundle and
  the sound folders, playing, pausing, volume, looping, the delegate,
  coding and the pasteboard.
- Toolbars: `NSToolbar`, `NSToolbarItem` and `NSToolbarItemGroup` with the
  delegate's items, insertion and removal notifications, the configuration
  dictionary and the window's `toolbar`, which loads the default items. The
  toolbar is state only: nothing draws it yet, and there is no
  customization sheet.
- Dock: `NSDockTile` for the application and for windows, the application
  icon (`applicationIconImage`, kept as a copy, else the bundle's icon) and
  user attention requests, numbered in order. The badge, the application
  icon, the picture that `display` renders from the content view, attention
  requests and Dock menu changes go to the sink the platform installs in `AppKitPrivate.DockTileSinks.current`;
  the default sink drops them.
- Sharing: `NSSharingService` (block services, and the system's named
  services with the items each takes; Mail starts a message through a
  mailto: address, the others report failure) and `NSSharingServicePicker`,
  which has no picker to show and tells its delegate nothing was chosen.
- Image representations: `NSPDFImageRep` over Core Graphics PDF,
  `NSCustomImageRep`, `NSCachedImageRep`, and `NSEPSImageRep`, which like the
  system's never makes one. The system's named images come at the system's
  sizes and template flags, but blank.
- Views, further: rectangles being drawn, subview sorting, frame and bounds
  change notifications, backing alignment and backing and layer conversions,
  the key view loop with reading-order Tab and `recalculateKeyViewLoop`,
  `performKeyEquivalent:` through the subviews, focus ring type, tool tips
  (kept, not shown), tracking rectangles over tracking areas, drag types and
  the old `dragImage:` drag inside the application, full screen mode, and
  gesture recognizers. The members the SDK deprecated before 10.9, which Swift
  does not import, and the unretained key view links are written in
  Objective-C.
- Windows, further: zooming, full screen, content borders, the miniwindow
  title, ordering, occlusion, key view selection, flushing, cursor rectangle
  switches, drag types, the old base conversions, the event queue through
  the application, tabbing settings (there are no tabs) and restoration
  settings.
- Events, further: characters with other modifiers by the U.S. layout, events
  from Core Graphics events, the pointer, buttons and modifiers the
  application last sent, local monitors (global monitors never fire),
  periodic events, and the standard intervals.
- `NSResponder`: key interpretation by the standard key bindings, the menu
  and user activity (its touch bar is under Touch Bar below).
- `NSScreen`: depth, device description, colour space, backing alignment,
  safe area and the extended range and refresh figures of a plain screen.
- `NSApplication`: modal sessions, old-style sheets with a delegate's
  selector, Window menu titles, the colour panel and ordered documents; the
  About panel, services and remote notifications do nothing.
- `NSCursor`: cursors made from an image and hot spot (not shown).
- Gesture recognizers: click, pan, press, magnification and rotation, with
  their delegate, button masks and delays. A window gives a recognizer its
  view's mouse events first; a gesture under way takes them, and events a
  recognizer delays are held until it fails.
- Animation: `NSAnimation` with its curves, blocking modes, progress marks
  and linked start and stop, `NSViewAnimation` of frames and fades, and
  `NSAnimationContext` groups (changes take effect at once).
- `NSDrawer`, shown as a borderless child window beside its parent;
  `NSDraggingItem`; `NSGlassEffectView`, drawn as a rounded tinted fill.

- Touch Bar: `NSTouchBar` (items from the templates, then those made
  before, then the bar's own spaces, then the delegate; coding),
  `NSTouchBarItem`, `NSCustomTouchBarItem`, `NSGroupTouchBarItem` (its bar,
  label, direction, equal widths, item width, alert style and compression
  options), the button, colour picker, picker, slider, stepper, popover,
  sharing service picker and candidate list items (their views, defaults,
  labels and actions), the responder's `touchBar` and `makeTouchBar`, and
  the view's `allowedTouchTypes`. Whether a bar is on a Touch Bar, and
  showing a popover's bar, are asked of the sink in
  `AppKitPrivate.TouchBarSinks.current`, which by default has none.
- Scrubbers: `NSScrubber` (data source count on reload, insertions,
  removals and moves that keep the selection on its item, batch updates,
  selection, mode, alignment, selection styles, background colour and view,
  item classes and nibs by identifier, and laying out the visible items'
  views), `NSScrubberLayout`, `NSScrubberFlowLayout` (items in a row, sized
  by the delegate when it answers), `NSScrubberProportionalLayout`,
  `NSScrubberLayoutAttributes`, `NSScrubberSelectionStyle` and its two
  standard styles' views, and the text and image item views. The geometry is
  in `AppKitPrivate.ScrubberGeometry`.
- Accessibility: every responder, cell, menu, menu item, slider accessory and
  `NSAccessibilityElement` keeps every property of the `NSAccessibility`
  protocol, and answers what it is before it is told: the role, subrole and
  flags of its class, button cells by kind, windows by style, titles,
  labels, values, minimum and maximum values, parents and children of
  views, controls, windows, menus and the application, and the states of
  windows. Text field cells answer for their characters, and for lines when
  they can be typed in. Pressing, picking, stepping, cancelling and raising
  act on the object. Objects answer the older attribute interface from these
  (attribute names and values, settable attributes, parameterized
  attributes, actions, overrides). Custom actions and rotors keep what they
  are given; colours name themselves. The role and action descriptions,
  `NSAccessibilityFrameInView` and `NSAccessibilityPointInView` work;
  notifications go to the sink in `AppKitPrivate.AccessibilitySinks.current`,
  which by default drops them.
- Alerts: `NSAlert` (its text, buttons with their return codes and key
  equivalents, icon, style, suppression button, accessory view, help and
  layout), and the older panel functions, which build an alert. Running one
  modally returns the first button's code, as nobody can be asked here.
- Speech: `NSSpeechSynthesizer` over the system's speech synthesis, with its
  voices, rate, volume, properties and delegate messages, and
  `NSSpeechRecognizer`, which keeps its commands and hears nothing.
- `NSWorkspace` additions: the open configuration, icons for files and
  types, file labels, the older launching and file operation methods, and
  authorization.
- Drawing: `NSAffineTransform`'s `set`, `concat` and path transforms; the
  tiled rectangle, bezel and groove functions; the older graphics context
  parts (`graphicsPort`, `focusStack`, `CIContext`, `attributes`, and
  `graphicsContextWithGraphicsPort:flipped:`); pattern colors, which tile
  their image when filled; colors from Core Image and from asset catalogs
  (through `AppKitPrivate.AssetCatalogs.reader`, which finds nothing by
  default), and `NSDataAsset` through the same reader.
- `NSImage`: copying, archiving (`NSImageData`, `NSReps`, a name, `NSSize`),
  `imageWithSize:flipped:drawingHandler:`, the older composite and dissolve
  methods and flags, the file and pasteboard types, `bestRepresentation`,
  symbol images (through `AppKitPrivate.SymbolImages.provider`, none by
  default), and `NSBundle`'s `imageForResource:`.
- `NSCIImageRep`, which renders its Core Image image when drawn, and
  `NSBitmapImageRep`'s `colorSpace` and `initWithFocusedViewRect:`, which
  copies pixels from the current bitmap context.
- Printing: the older `NSPrinter` queries, the Printing Manager accessors of
  `NSPrintInfo`, and the older `NSPrintPanel` methods.
- OpenGL: `NSOpenGLPixelFormat`, `NSOpenGLContext`, `NSOpenGLPixelBuffer`,
  `NSOpenGLView` and the global options, over the system's CGL. Surfaces go to
  the host in `AppKitPrivate.OpenGLSurfaces.host`, which does nothing by
  default.
- Toolbar items: `NSMenuToolbarItem`, `NSSearchToolbarItem` and
  `NSTrackingSeparatorToolbarItem`.
- Nibs: the older loading methods of `NSNib` and `NSBundle`, and the
  connector classes `NSNibConnector`, `NSNibOutletConnector` and
  `NSNibControlConnector`.
- Classes without public declarations that programs find by name: the
  objects of nib documents (`NSCustomObject`, `NSCustomView`,
  `NSCustomResource`, `NSWindowTemplate`, `NSIBObjectData`,
  `NSNibBindingConnector`, `NSButtonImageSource`, `NSSegmentItem`,
  `NSStackViewContainer`, `NSTextViewSharedData`), `NSKeyBindingManager`
  with bindings of several keys, `NSTableViewStyleData`,
  `NSImageTextFieldCell`, the toolbar's spaces, `NSToolbarView`,
  `NSPopoverFrame`, `NSGlassView`, `NSColorSpaceColor`, `NSPreferences` and
  `NSPreferencesModule`, `_NSServiceEntry`,
  `_NSConstraintBasedLayoutHostingView` and
  `NSAccessibilityRemoteUIElement`. `NSToolbarView` lays out and draws a
  toolbar's items, but windows do not show it. The service entries hold no
  services, a remote element has only its token, and, as on the Mac now, no
  preferences window can be made.
- Methods without public declarations that programs call, in
  `PrivateMembers.swift`: on cells and buttons, fonts, images, menus, views,
  windows, scroll views, split view items, tables, toolbars, touch bars and
  text. A window or view can be told that a live resize begins and ends. The
  ones whose effect has no counterpart here do nothing: saving table columns
  and split view positions, the edge fades of scroll views, icon services for
  Dock tiles and activation of panels keep at most what was set. A view's
  `_sharedData` is the text view itself.
- `NSDocument`: `presentedItemURL`, `locked` and
  `shouldCloseWindowController:delegate:shouldCloseSelector:contextInfo:`;
  `printDocument:` and `runPageLayout:` do nothing. Its activities and file
  access in order, duplicating, moving, locking and unlocking its file,
  printing to PDF, the file presenter callbacks, its handoff activity,
  scripting commands and specifier, and restoring its windows and state;
  `NSDocumentController`'s Share menu item and archiving.
- `NSPersistentDocument`: its Core Data context, model and store, reading,
  writing and reverting through the store.
- `NSFilePromiseReceiver`, which reads promises from a pasteboard and writes
  the promised files through their provider.
- Graphics and services: the bezel, dotted frame and pixel functions, PDF
  graphics contexts from attributes and rendering intents, paths from glyphs
  and Core Graphics paths; `NSPDFInfo`, paper sizes by name, print settings
  and EPS operations; pattern detection, filtering, file contents and file
  wrappers on pasteboards; `NSOpenGLLayer`, OpenGL pixel format data and
  pixel buffers; the sharing collaboration and preview item classes;
  `NSMovie`, `NSPICTImageRep`, `NSSound`'s older channel mapping and type
  lists, and the older services, interface style, binding and glyph packing
  functions.
- `NSFilePromiseProvider`, which writes the file promise types and property
  lists to a pasteboard, and `NSCreateFileContentsPboardType`.
- `NSImage.SymbolConfiguration`: its factories, laying one configuration over
  another, copying, secure coding and equality (it draws no symbols).
- `NSSplitViewController`'s split view and its delegate methods,
  `NSSplitViewItem`'s accessories (`NSSplitViewItemAccessoryViewController`,
  stacked above and below the pane's content) and `NSScrollEdgeEffectStyle`;
  `NSTabViewController`'s tab view, which is its view, and its delegate
  methods.
- `NSCollectionViewDiffableDataSource` (applying a snapshot reloads the
  collection view; differences are not animated). `NSDiffableDataSourceSnapshot`
  and the classes a compositional layout is described with
  (`NSCollectionLayoutSection`, `…Group`, `…Item` and the rest) are not
  AppKit's own: they are
  [CollectionViewCore](../CollectionViewCore/README.md)'s, the framework
  under AppKit and UIKit, which AppKit re-exports as it does UIFoundation.
- `NSScrollView`'s older sizing class methods, `NSTextFieldCell`'s
  `setUpFieldEditorAttributes:`, `NSFontPanel.worksWhenModal`, and
  `NSViewController`'s `extensionContext` (nil) and `sourceItemView`.
- `NSApplicationMain`, which makes the shared application of the Info.plist's
  principal class, loads the main nib or storyboard (its menu and its initial
  controller) and runs it; `NSApplicationLoad`, `NSBeep` (silent),
  `NSCountWindows` and `NSWindowList`.
- Every member of `NSView`, `NSWindow`, `NSWindowController`, `NSApplication`,
  `NSEvent`, `NSResponder`, `NSScreen`, `NSCursor` and `NSTouch`, and of the
  protocols they adopt: among them view printing and EPS and PDF output, the
  animator and default animations, layout regions, corner configurations and
  effective corner radii, pressure configurations, focus ring and live
  resize members, dragging sessions, window tabs and tab groups
  (`NSWindowTab`, `NSWindowTabGroup`), window validation of the standard
  actions, tablet and touch details of events, swipe tracking, and archiving
  and copying events.
- Every member of the gesture recognizers (subclass hooks, failure
  requirements, pressure configuration), `NSViewCornerConfiguration`,
  `NSViewCornerRadii`, `NSViewCornerRadius`, `NSAlignmentFeedbackFilter` and
  haptic feedback (performed through a sink that is silent by default),
  `NSUserInterfaceCompressionOptions`, `NSGlassEffectView`,
  `NSTitlebarAccessoryViewController`, `NSPopover` (showing from a toolbar
  item), `NSScroller`, `NSScrollView` (find bar, refresh controller, scroll
  gesture), `NSBox`, `NSViewController` (editing, transitions, extension
  requests), `NSSplitViewController` and `NSTabViewController` (its toolbar
  delegate methods), and `NSRefreshController`.

AppKit's headers import QuartzCore's, so `Scripts/build-implemented-framework.sh`
builds the in-repo QuartzCore into the output directory first.

## Platform backend

`Sources/Platform.swift` puts the application on a real system through the
platform layer of [TunkiOS/Platform](https://github.com/TunkiOS/Platform),
whose contract is `include/TKP.h` and its extension headers. When the first
`NSApplication` is made, AppKit opens the library that `TKP_PLATFORM_LIBRARY`
names, or `libTunkiPlatform.dylib`, looks up `TKPGetInterface` and starts it.
Without the library, AppKit keeps its own state as before. Only the C table is
used, so any provider of it will do. The headers come from `$TKP_INCLUDE`, or
from a `tunki-platform` checkout beside this repository's.

Backed:

- The event loop. `nextEventMatchingMask:untilDate:inMode:dequeue:` waits in
  the platform's `pumpEvents`, through `_compatSetEventSource:`. Callbacks that
  could start a loop of their own (closing a window, choosing a menu item,
  opening a URL, terminating) run after the pump returns. `terminate:` ends
  through `_compatSetTerminationHandler:`, which takes the platform windows
  down and shuts the platform down.
- Input as `NSEvent`s. Pointer phases and buttons become mouse-down,
  mouse-up, drag and move events per button, with click counts and deltas.
  Wheel and touch-pad motion becomes precise scroll events. Pinch, rotate and
  swipe become magnify, rotate and swipe events. Keys go from HID usages to
  virtual key codes, with their text: a key's text that arrives in a separate
  text event is joined to the key. Modifier keys make flag changes, and caps
  lock toggles. Text with no key goes to the first responder's `insertText`.
  The logic is in `AppKitPrivate` (`HIDKeyMap`, `PlatformInput`).
- Application activation, the platform's request to terminate, and opened
  URLs and files, which go to the delegate.
- `NSScreen`, from the monitors extension (`org.tunki.monitors`): bounds, work
  area as the visible frame, scale, refresh rate and name, primary first, and
  again when the displays change. The core table's displays are the fallback.
- `NSWindow`. A window gets a platform window the first time it is shown.
  Title, content frame, visibility, size limits, minimizing, activation of
  the key window and closing all follow it. The platform's resizes, moves,
  focus changes and close requests come back to it. State, limits and
  activation need the windowing extension (`org.tunki.windowing`).
- Drawing. The window's views are drawn into its backing bitmap, which is
  the contents of a root `CALayer`. QuartzCore's `LayerCompositor` turns that
  layer into BGRA frames, and the display extension's `present`
  (`org.tunki.display`) shows them. A window is drawn again when a view
  needs display or the platform asks for a redraw.
- The main menu as the menu bar, and status items with their picture, tip
  and menu, through the desktop extension (`org.tunki.desktop`). A chosen
  item is validated and its action sent. The light or dark scheme sets
  `AppleInterfaceStyle` in the registration domain, so a setting of the
  person's own still wins.
- The general pasteboard and the platform's clipboard. Text the application
  copies goes to the clipboard, and so does the first type with a MIME type
  when there is no text (`PlatformClipboardTypes`). Text another application
  copied comes in when the application or a window becomes active.

Not backed yet:

- Display links: frames are drawn when something changed, not in step with
  the display, and layer animations advance only when something else draws.
  Rendering to a native surface (`presentSurface`, surface leases) is not
  used either.
- Layer-backed views' own layers. The compositor's tree is the window's
  bitmap only.
- Popups and dialogs as child windows (`setParent`, roles). Fullscreen and
  zoom through the platform's window states. Cursors, icons and pointer lock.
- Text composition (marked text), the caret position and the purpose of text
  fields for input methods, and dragging in and out.
- Mouse entered and exited events, and relative pointer motion.
- Pasteboard types other than text coming in from the clipboard, and more
  than one type going out.
- Accent colour, contrast and reduced motion. Notifications, file dialogs,
  media keys and power.

`Tests/MockPlatform.c` is a platform library for the tests.
`Scripts/test-implemented-framework.sh` builds it and names it in
`TKP_PLATFORM_LIBRARY`. `Tests/PlatformTests.swift` checks the backend through
it, in a copy of the test program of its own, so that the other tests start
from an application the backend has not touched.

## Missing

The `NSApp` global and the exported string constants, notification names
among them (Swift cannot define data symbols here; the notifications are
posted under their documented names). The effect of presentation options and of the services
menu, the real effect of hiding and activating, and
`applicationShouldTerminateAfterLastWindowClosed:`.
In `NSMenu`: drawing the menus and the menu bar (a backend draws them from the
state kept here), alternate items shown on a modifier, and status menus. In view
controllers: animated transitions, and the split view and tab view themselves
(`splitView`, `tabView`). In `NSPopover`:
the arrow drawn, transient closing and detaching. In
`NSColor`: the remaining color-space integration and conversions (only the identity and
the catalog values are exact), blended, highlighted and shadowed colors,
and dynamic colors. In drawing: bitmap
contexts of 16 bit, floating point, planar or unpremultiplied pixels, EPS
output,
glyph methods of `NSBezierPath`, layer contents and layer drawing (a view is
drawn by its `drawRect:` alone), and `NSWindow` contexts on a screen. In text:
laying text out at tab stops and in lists and
blocks, the Swift `String` forms of
the drawing methods and `NSAttributedString(attachment:)` as an initializer;
line heights and pixel placement follow the system's for
the fonts tried and are not exact for every font. Reading a component that
a color does not have, or giving a factory a bad kind, gives 0 or nil here
where the Mac raises.
Showing any cursor. In `NSView`: the safe area a window's title bar and toolbar add,
drawing the focus ring, showing tool tips, and snapshots. In `NSWindow`: the
effect of levels and collection behavior, minimum and maximum sizes as a
constraint on resizing, showing tabs, and key equivalents. Tablet and touch
events come only from programs, never from devices. In `NSResponder`: error
presentation. Haptic feedback is felt only through a platform sink, and the
glass effect container is a placeholder. In `NSImage`:
the pictures of the standard named images. In the text system:
grammar checking, the find, spacing, link, list and table panels, dragging
the selection and its drag image, Quick Look items, speaking, Writing Tools,
system font widths, vertical fonts, and text highlights drawn as backgrounds;
the members for these are in place and do nothing or give empty answers. In the controls: the
convenience constructors that size a field to its text do not (frames stay
zero), attributed strings in the field editor,
`setCellClass:`, `NSColorSpaceName` constants other than the RGB and white
ones, accessibility, and the other
controls (`NSTokenField` and so on). Combo box lists are never shown or
tracked; the color panel draws no pickers. In path controls:
path items and drawing. `NSComboButton` and the members of the control
classes not listed above remain placeholders. The rule editor's formatting
dictionary is kept but does not reword rows, and its row objects and "rows"
binding are not made; the color sampler shows no loupe. In tables: the inset style's padding, `scrollRowToVisible:`,
real in-place editing, drag and drop, table bindings, hidden rows, column
selection, dragging and resizing, and cell view reuse by identifier. In collection views: the flow
delegate's per-item sizes and archived layouts. In bindings: the marker
constants and option descriptions. Status items never appear in a menu bar. The system's Swift overlay shows
`NSButton` and `NSTextField` factories as initializers and `NSFont(name:size:)`
and `NSImage(named:)` as initializers; here they are class methods
(`NSButton.button(title:target:action:)`, `NSFont.font(withName:size:)`,
`NSImage.imageNamed(_:)`), because an implemented initializer cannot stand for
a class method. In scrolling: touch and trackpad gestures beyond the scroll wheel, and
drawing of scrollers and rulers. `NSSplitView` stores its autosave name
without saving positions. Tabs are not drawn. `NSGridRow`, `NSGridColumn` and `NSGridCell` made directly
rather than by their grid view are not refused as on the Mac.
In nibs and storyboards: segues
other than a custom one's handler show their destination in a window of its
own rather than as a sheet, popover or modal; `NSWindowController` keeps no
segues of its own; and there is no main storyboard. `NSNib(nibNamed:bundle:)`
gives nil for a nib that is not there, where the Mac raises. `NSStoryboard`
and `NSStoryboardSegue` factories are class methods here
(`NSStoryboard.storyboard(name:bundle:)`), for the reason above, and the
controller creator blocks are escaping.
Swift subclasses in programs do not inherit the convenience initializers of a
class whose designated initializer is written in Swift (`NSDocument`,
`NSPrintInfo` and others), because that initializer is in the built Swift
module; Objective-C subclasses are not affected. The
print job dispositions and the toolbar identifiers are declared by hand, from
when the placeholder generator did not carry the Swift names that the SDK's
API notes give global constants; it now writes them on the placeholders, as
`swift_name`.
In the Touch Bar: the application's customization palette, and showing
anything. Scrubbers: item views are not given their identifier, and nothing
scrolls them. Accessibility: the unignored-element functions, which return
what they are given; positions and frames of text ranges, and lines that
wrap (each line ends only at a line break); colour names
follow the system's words but may differ for colours between its steps.
The accessibility types (`NSAccessibility.Role`
and the rest) import into Swift as strings here, and the functions keep their
C names, because there is no `NSAccessibility` namespace for them.
Printing, page layout and printer panels show nothing and print nothing; a
document's versions browser, renaming, moving and sharing panels show nothing,
and its error sheets are shown as alerts; `NSPersistentDocument` needs the
program to link Core Data; an `NSFilePromiseReceiver` only receives promises
made by an `NSFilePromiseProvider` in the same process;
`NSTableViewDiffableDataSource`, `NSTintConfiguration` and
`NSMediaLibraryBrowserController` are placeholders.
And every other class of AppKit.

## Shared color implementation

`AppKitPrivate` exposes platform-independent color conversion and built-in
color-space descriptors for use by the native framework and Linux providers.
The native `NSColorSpace` class exposes the SDK's documented initializer,
property, model and factory interface, using Core Graphics for the underlying
space and ICC profiles. It supports built-in spaces and secure coding; listing
all installed device profiles and full NSColor color-space integration remain
pending.

## Appearance

`AppKitPrivate` shares appearance name resolution and matching. The native
NSAppearance class implements its constructors, standard string constants,
vibrancy, thread-local drawing appearance, nested drawing scopes, and secure
coding of the appearance name. NSApplication, NSWindow and NSView expose
appearance customization and resolve inherited appearances through the
application, window, and view hierarchy. Appearance source changes resolve
dynamically; KVO delivery from an arbitrary custom appearance source and
desktop accessibility integration remain incomplete. Custom appearance-file
loading is also pending; a bundled application receives nil for unsupported
appearance resource requests.

`Scripts/test-appkit-appearance.sh` exercises SDK clients against the system
and standalone implementations.

The shared system color catalog resolves 67 named colors for Aqua, Dark Aqua,
Vibrant Light, and Vibrant Dark drawing appearances, using the standard
appearance palette and default accent color.
`Scripts/test-appkit-color-palette.sh` compares their component values with
the system framework using public SDK calls. Dynamic color providers, legacy tint and color-space interfaces,
color blending, system effects and extended-range exposure are also available.
The system effects use appearance-specific overlay arithmetic; individual
8-bit color components may differ slightly from the SDK's quantization.
`Scripts/test-appkit-color-effects.sh` checks these APIs and HDR headroom.


## Placeholders

`Scripts/appkit-placeholders.py` writes what the SDK's AppKit headers declare
and the hand-written headers do not: `include/AppKit/AppKitPlaceholderTypes.h`
(forward declarations, enums, typedefs, structs), `AppKitPlaceholders.h`
(classes, protocols, categories, functions, constants) and the bodies in
`Sources/Placeholders.m`, which stop the program with a message naming the
method. A placeholder property of a new class is plain stored state. The
exported constants are defined in `Sources/PlaceholderData.m` with the values
read from the installed library's data symbols. Members the hand-written
headers already declare are never emitted; those a hand-written superclass
declares are declared without a body, so the superclass answers. Categories
on `NSObject` (informal protocols) are declared, hidden from Swift, and have
no bodies. Protocol members missing from hand-written protocols were added in
place. Protocol adoption (`NSCoding`, `NSCopying` and the like) is declared on
the classes that adopt them in the SDK, and the script also writes a body
for each required member of those protocols that the class or a class above
it does not already answer, so that a class that conforms answers every
required message; a body stops the program with a message naming it. A
class that adopts `NSCoding` therefore has a required `init(coder:)` for its
Swift subclasses, as in the SDK.

The Swift names of types come from the SDK's API notes (`Scripts/appkit-placeholders.py`
reads `AppKit.apinotes` for the classes, protocols, enumerations, typedefs and
constants the placeholders declare) and are written as `swift_name`, `swift_wrapper` and
`swift_bridged_typedef` attributes. What a header cannot carry, a generic
class imported without its parameters, goes into `include/AppKit/AppKit.apinotes`,
which the build copies into the framework's headers. Enumerations the SDK
numbers by target (`NSTextAlignment`, `NSImageResizingMode`) follow
`TARGET_ABI_USES_IOS_VALUES`.

The placeholder classes stay Objective-C. They are 14,000 members printed from
the SDK's headers, with their selectors, nullability, blocks, generics and
out-parameters as the headers state them, and an `@objc @implementation` body
would have to be a hand translation of each. The ones that matter are written
by hand in Swift as the headers are written; when a class gets real behavior,
write its declarations in a hand-written header and its body in Swift, then
run the script again: its entries leave the placeholder files.

`NSLayoutConstraint` and `NSMutableFontCollection` are placeholders here and
classes of lower layers of the system's own libraries, so a test program that
loads both prints "implemented in both"; the class stays here because the
framework must export its class symbol, and the duplicate disappears when the
system's AppKit is not loaded beside this one.

## Swift API

`Sources/Overlay/AppKit.swift` declares the API of the SDK's module interface
that has no Objective-C header: `NSTableViewDiffableDataSource`, `NSDiffableDataSourceSnapshot`,
the notification messages, the suggestion items, `NSView.Invalidations`, the
`NSHorizontalDirection` and `NSVerticalDirection` enumerations, `NSImage` and
`NSColor` initializers from resources and the rest. It started as the output of
`Scripts/stub-interface.py` over the interface (declarations only; its inlinable
bodies are dropped), with these changes: members the hand-written Swift already
has were removed; `appending(_:)` returns a delegate type of its own whose
methods are stubs; the `Transferable` conformances of `NSImage`, `NSSound` and
`NSColor` carry small `DataRepresentation`s (TIFF, audio, an archive), because
an opaque result type cannot be a stub; the notification-message extensions
carry `@available(macOS 26.0, *)` because the build's deployment target is
older than the interface's.

The file imports Swift modules the SDK provides for its declarations:
`CoreTransferable`, `Symbols`, `DeveloperToolsSupport`, `DataDetection`,
`OSLog`, `UniformTypeIdentifiers`, `OpenGL`, `IOKit`, `CoreText` and `Accessibility`.
Those that are Swift-only (`CoreTransferable`, `Symbols`, `DeveloperToolsSupport`)
are kept: the SDK's own Swift API for this framework is declared in terms of
them. The dependency rule is that a framework never imports another framework's
private Swift module (for example, AppKit does not import `CoreDataPrivate`);
the SDK's public modules, Objective-C or Swift, are allowed.

## ABI inventory (Xcode 27.3 SDK)

Before the placeholders, arm64 macOS: 14,477 missing declarations, 54
differing, 4,044 missing symbols.

| Target | Missing declarations | Differing | Missing symbols |
|---|---|---|---|
| arm64-macos | 0 | 0 | 0 |
| x86_64-macos | 0 | 0 | 0 |
| arm64-maccatalyst | 0 | 0 | 0 |
| x86_64-maccatalyst | 0 | 0 | 0 |

References the SDK declares as not retained (`NSApplication.keyWindow` and
`mainWindow`, `NSEvent.window` and `NSWindow.firstResponder` `weak`;
`NSCell.controlView`, `NSMenuItem.menu` and `parentItem`, `NSText.delegate`,
`NSLayoutManager.textStorage`, `NSTextContainer.layoutManager` and
`NSTextView.textContainer`, `layoutManager` and `textStorage` `assign`;
`NSView.window` and `superview` `unsafe_unretained`) are declared with the
SDK's ownership in `UnretainedReferences` categories. Swift cannot give a
computed property that ownership, so their accessors are written in
Objective-C (`Sources/UnretainedReferences.m`) over what the Swift classes keep
behind private selectors. Every such reference is kept weak or held by the
receiver, so where the system's `assign` reference would dangle after its
object is freed, this one reads nil.

Eight `convenience init`s of the SDK's Swift API (`NSColor(resource:)`,
`NSImage(resource:)`, `NSImage(imageLiteralResourceName:)`,
`NSAdaptiveImageGlyph(_:)`, `NSMenuItemBadge(from:)` and three `NSPopUpButton`
initializers) are exported with their initializing entry point as well as the
allocating one, as the SDK lists them. The compiler emits only the allocating
one for a convenience initializer, so each initializing one is a consuming
method under its mangled name (`Sources/Overlay/InitializingEntryPoints.swift`)
with the same calling convention: it initializes the object it is given by
sending it the initializer message, or, where the result is a shared object (a
named image or color), initializes and releases it and returns that object
(`-initCompatReplacedBy:`, `Sources/AppKitInitializers.m`).

Mac Catalyst processes load the macOS framework: the SDK's AppKit is one
zippered binary. Built for a Catalyst target,
`Scripts/build-implemented-framework.sh` builds AppKit for macOS with the
Catalyst target as its variant. The same headers serve Catalyst programs as the
SDK's do: `NSColor` and what names it, and the appearance customization members,
are unavailable there; the toolbar item's image and tint, and the placeholders
that name an image or a color, are of UIKit's types there; and the protocols
the SDK leaves out on Catalyst are adopted under `#if !TARGET_OS_IPHONE`.

The types the SDK's AppKit and UIKit share are declared here for macOS only,
under `#if !TARGET_OS_IPHONE`, as the SDK's AppKit headers do: the text system
(`NSLayoutManager`, `NSTextStorage`, `NSTextContainer`, the TextKit 2 classes,
`NSParagraphStyle`, `NSTextTab`, `NSTextList`, the text tables, `NSShadow`,
`NSTextAttachment`, string drawing and the attributed-string keys and document
reading), Auto Layout (`NSLayoutConstraint` and the anchors), the
`NSCollectionLayout…` classes, `NSDiffableDataSourceSnapshot`, `NSDataAsset`,
`NSAdaptiveImageGlyph`, `NSDirectionalEdgeInsets` and their enumerations, and
the members both frameworks add to Foundation's classes (the index path's
section and item, `awakeFromNib`, the item provider's presentation size, the
Core Image color of a color). A Catalyst program has all of these from UIKit's
headers, and one declaration of each. Where a declaration that stays visible
on Catalyst names one of them, the class or the enumeration is named ahead
(an enumeration with the width UIKit gives it), so `AppKit.h` still compiles
alone there. The placeholder generator does the same for what it writes, by
the SDK's Catalyst scans: what UIKit's scan declares and AppKit's does not is
for macOS only.
Catalyst programs still see more of the hand-written headers than the SDK
shows them (most of AppKit is unavailable on Catalyst in the SDK); that is not
counted above. `Scripts/test-appkit-catalyst.sh` compiles `AppKit.h` for Mac
Catalyst, as text and as a module, compiles it together with this
repository's `UIKit.h` in either order, as text and as modules, compiles
`Tests/CatalystAdoptions.m` (the protocols the classes adopt there) against
the SDK's headers and these, each with its UIKit's header first, and
runs `Tests/CatalystABI.m` (toolbar and Touch Bar items) there with the
system's AppKit and with this one.

The headers can be used together with this repository's UIKit, and the two
binaries are loaded together by every Mac Catalyst program that uses that
UIKit, which is linked to this AppKit. The Objective-C runtime gives a class
name to the first image that registers it, AppKit, so the shared classes that
are looked up by name are implemented in frameworks under both kits: the
paragraph styles, tab stops, shadows, lists, tables, attachments and drawing
contexts in UIFoundation, the collection layouts' parts and the diffable
snapshot in CollectionViewCore, and the constraint and its anchors in
[CoreAutoLayout](../CoreAutoLayout/README.md). The system has them in the same
places. `NSDataAsset`, the text storage, the layout manager, the text
container and the TextKit 2 classes, which the system keeps in UIFoundation
too, are still each kit's own; UIKit's README says what that means for a
program.

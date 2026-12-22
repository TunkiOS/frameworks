#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

@class NSAccessibilityCustomRotor, NSAccessibilityCustomAction;

NS_ASSUME_NONNULL_BEGIN

/// The least an object gives assistive technology: where it is and what
/// holds it.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityElement <NSObject>
@required
/// Where the element is, in screen coordinates.
- (NSRect)accessibilityFrame;
/// The element that holds this one.
- (nullable id)accessibilityParent;
@optional
/// Whether the element has the keyboard focus.
- (BOOL)isAccessibilityFocused;
/// A name tests and scripts find the element by.
- (NSString *)accessibilityIdentifier;
@end

/// An element that only holds others.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityGroup <NSAccessibilityElement>
@end

/// An element that is pressed.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityButton <NSAccessibilityElement>
@required
/// The words that name the button.
- (nullable NSString *)accessibilityLabel;
/// Presses the button; answers whether it was pressed.
- (BOOL)accessibilityPerformPress;
@end

/// A button that turns something on or off.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilitySwitch <NSAccessibilityButton>
@required
/// The switch's state in words.
- (nullable NSString *)accessibilityValue;
@optional
/// Turns the switch on.
- (BOOL)accessibilityPerformIncrement;
/// Turns the switch off.
- (BOOL)accessibilityPerformDecrement;
@end

/// A button that is one of a set of choices.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityRadioButton <NSAccessibilityButton>
@required
/// One when chosen, zero otherwise.
- (nullable NSNumber *)accessibilityValue;
@end

/// A button that is checked or not.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityCheckBox <NSAccessibilityButton>
@required
/// One when checked, zero when not, two when mixed.
- (nullable NSNumber *)accessibilityValue;
@end

/// Text that is shown and not edited.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityStaticText <NSAccessibilityElement>
@required
/// The text.
- (nullable NSString *)accessibilityValue;
@optional
/// The text of a range, with its attributes.
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range;
/// The part of the text that can be seen.
- (NSRange)accessibilityVisibleCharacterRange;
@end

/// Text that can be read a line or a range at a time.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityNavigableStaticText <NSAccessibilityStaticText>
@required
/// The text of a range.
- (nullable NSString *)accessibilityStringForRange:(NSRange)range;
/// The line a character is on.
- (NSInteger)accessibilityLineForIndex:(NSInteger)index;
/// The characters of a line.
- (NSRange)accessibilityRangeForLine:(NSInteger)lineNumber;
/// Where a range of the text is, in screen coordinates.
- (NSRect)accessibilityFrameForRange:(NSRange)range;
@end

/// An element that shows how far something has got.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityProgressIndicator <NSAccessibilityGroup>
@required
/// How far it has got.
- (nullable NSNumber *)accessibilityValue;
@end

/// An element that steps a value up and down.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityStepper <NSAccessibilityElement>
@required
/// The words that name the stepper.
- (nullable NSString *)accessibilityLabel;
/// Steps the value up.
- (BOOL)accessibilityPerformIncrement;
/// Steps the value down.
- (BOOL)accessibilityPerformDecrement;
@optional
/// The value stepped.
- (nullable id)accessibilityValue;
@end

/// An element that picks a value along a track.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilitySlider <NSAccessibilityElement>
@required
/// The words that name the slider.
- (nullable NSString *)accessibilityLabel;
/// The value picked.
- (nullable id)accessibilityValue;
/// Moves the value up a step.
- (BOOL)accessibilityPerformIncrement;
/// Moves the value down a step.
- (BOOL)accessibilityPerformDecrement;
@end

/// A picture.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityImage <NSAccessibilityElement>
@required
/// The words that describe the picture.
- (nullable NSString *)accessibilityLabel;
@end

/// An element that shows more controls while the pointer is over it.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityContainsTransientUI <NSAccessibilityElement>
@required
/// Shows the extra controls.
- (BOOL)accessibilityPerformShowAlternateUI;
/// Hides the extra controls again.
- (BOOL)accessibilityPerformShowDefaultUI;
/// Whether the extra controls are showing.
- (BOOL)isAccessibilityAlternateUIVisible;
@end

@protocol NSAccessibilityRow;

/// Rows and columns of elements.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityTable <NSAccessibilityGroup>
@required
/// The words that name the table.
- (nullable NSString *)accessibilityLabel;
/// Every row.
- (nullable NSArray<id<NSAccessibilityRow>> *)accessibilityRows;
@optional
/// The selected rows.
- (nullable NSArray<id<NSAccessibilityRow>> *)accessibilitySelectedRows;
/// Selects these rows.
- (void)setAccessibilitySelectedRows:(NSArray<id<NSAccessibilityRow>> *)selectedRows;
/// The rows that can be seen.
- (nullable NSArray<id<NSAccessibilityRow>> *)accessibilityVisibleRows;
/// Every column.
- (nullable NSArray *)accessibilityColumns;
/// The columns that can be seen.
- (nullable NSArray *)accessibilityVisibleColumns;
/// The selected columns.
- (nullable NSArray *)accessibilitySelectedColumns;
/// The group of column headers.
- (nullable NSString *)accessibilityHeaderGroup API_DEPRECATED_WITH_REPLACEMENT("accessibilityHeader", macos(10.9,10.14));
/// The selected cells.
- (nullable NSArray *)accessibilitySelectedCells;
/// The cells that can be seen.
- (nullable NSArray *)accessibilityVisibleCells;
/// The headers of the rows.
- (nullable NSArray *)accessibilityRowHeaderUIElements;
/// The headers of the columns.
- (nullable NSArray *)accessibilityColumnHeaderUIElements;
@end

/// A table whose rows open to show rows of their own.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityOutline <NSAccessibilityTable>
@end

/// A table of one column.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityList <NSAccessibilityTable>
@end

/// A row of a table.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityRow <NSAccessibilityGroup>
@required
/// The row's place in its table.
- (NSInteger)accessibilityIndex;
@optional
/// How deep in an outline the row is.
- (NSInteger)accessibilityDisclosureLevel;
@end

/// A canvas whose items can be moved about.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityLayoutArea <NSAccessibilityGroup>
@required
/// The words that name the canvas.
- (NSString *)accessibilityLabel;
/// The items on the canvas.
- (nullable NSArray *)accessibilityChildren;
/// The selected items.
- (nullable NSArray *)accessibilitySelectedChildren;
/// The item with the focus.
@property (readonly, strong) id accessibilityFocusedUIElement;
@end

/// An item on a canvas.
NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION
@protocol NSAccessibilityLayoutItem <NSAccessibilityGroup>
@optional
/// Moves or resizes the item.
- (void)setAccessibilityFrame:(NSRect)frame;
@end

/// An object that makes elements from the tokens it handed out.
API_AVAILABLE(macos(10.13))
@protocol NSAccessibilityElementLoading <NSObject>
@required
/// The element a token stands for.
- (nullable id<NSAccessibilityElement>)accessibilityElementWithToken:(NSAccessibilityLoadingToken)token;
@optional
/// The range of the element's text a token stands for.
- (NSRange)accessibilityRangeInTargetElementWithToken:(NSAccessibilityLoadingToken)token;
@end

/// Everything an element can tell assistive technology, and the actions it
/// can be asked to perform.
@protocol NSAccessibility <NSObject>
@required
/// Whether the object is an element of its own.
@property (getter = isAccessibilityElement) BOOL accessibilityElement API_AVAILABLE(macos(10.10));
/// Where the element is, in screen coordinates.
@property NSRect accessibilityFrame API_AVAILABLE(macos(10.10));
/// Whether the element has the keyboard focus.
@property (getter = isAccessibilityFocused) BOOL accessibilityFocused API_AVAILABLE(macos(10.10));
/// The point a click on the element goes to.
@property NSPoint accessibilityActivationPoint API_AVAILABLE(macos(10.10));
/// The window or sheet the element is in.
@property (nullable, weak) id accessibilityTopLevelUIElement API_AVAILABLE(macos(10.10));
/// The address the element shows.
@property (nullable, copy) NSURL *accessibilityURL API_AVAILABLE(macos(10.10));
/// The element's value.
@property (nullable, strong) id accessibilityValue API_AVAILABLE(macos(10.10));
/// Words describing the value.
@property (nullable, copy) NSString *accessibilityValueDescription API_AVAILABLE(macos(10.10));
/// The children that can be seen.
@property (nullable, copy) NSArray *accessibilityVisibleChildren API_AVAILABLE(macos(10.10));
/// The kind of role, more narrowly.
@property (nullable, copy) NSAccessibilitySubrole accessibilitySubrole API_AVAILABLE(macos(10.10));
/// The visible title.
@property (nullable, copy) NSString *accessibilityTitle API_AVAILABLE(macos(10.10));
/// The element that serves as the title.
@property (nullable, weak) id accessibilityTitleUIElement API_AVAILABLE(macos(10.10));
/// What follows a splitter.
@property (nullable, copy) NSArray *accessibilityNextContents API_AVAILABLE(macos(10.10));
/// Which way the element runs.
@property NSAccessibilityOrientation accessibilityOrientation API_AVAILABLE(macos(10.10));
/// The button that shows what does not fit.
@property (nullable, strong) id accessibilityOverflowButton API_AVAILABLE(macos(10.10));
/// The element that holds this one.
@property (nullable, weak) id accessibilityParent API_AVAILABLE(macos(10.10));
/// The text shown while the field is empty.
@property (nullable, copy) NSString *accessibilityPlaceholderValue API_AVAILABLE(macos(10.10));
/// What comes before a splitter.
@property (nullable, copy) NSArray *accessibilityPreviousContents API_AVAILABLE(macos(10.10));
/// What kind of thing the element is.
@property (nullable, copy) NSAccessibilityRole accessibilityRole API_AVAILABLE(macos(10.10));
/// Words for the role.
@property (nullable, copy) NSString *accessibilityRoleDescription API_AVAILABLE(macos(10.10));
/// A search field's search button.
@property (nullable, strong) id accessibilitySearchButton API_AVAILABLE(macos(10.10));
/// A search field's menu.
@property (nullable, strong) id accessibilitySearchMenu API_AVAILABLE(macos(10.10));
/// Whether the element is selected.
@property (getter = isAccessibilitySelected) BOOL accessibilitySelected API_AVAILABLE(macos(10.10));
/// The selected children.
@property (nullable, copy) NSArray *accessibilitySelectedChildren API_AVAILABLE(macos(10.10));
/// The elements this one is the title of.
@property (nullable, copy) NSArray *accessibilityServesAsTitleForUIElements API_AVAILABLE(macos(10.10));
/// The menu showing for the element.
@property (nullable, strong) id accessibilityShownMenu API_AVAILABLE(macos(10.10));
/// The lowest value.
@property (nullable, strong) id accessibilityMinValue API_AVAILABLE(macos(10.10));
/// The highest value.
@property (nullable, strong) id accessibilityMaxValue API_AVAILABLE(macos(10.10));
/// Elements that go with this one.
@property (nullable, copy) NSArray *accessibilityLinkedUIElements API_AVAILABLE(macos(10.10));
/// The window the element is in.
@property (nullable, weak) id accessibilityWindow API_AVAILABLE(macos(10.10));
/// A name tests and scripts find the element by.
@property (nullable, copy) NSString *accessibilityIdentifier API_AVAILABLE(macos(10.10));
/// A hint about what the element does.
@property (nullable, copy) NSString *accessibilityHelp API_AVAILABLE(macos(10.10));
/// The name of the file the element shows.
@property (nullable, copy) NSString *accessibilityFilename API_AVAILABLE(macos(10.10));
/// Whether the element is open.
@property (getter = isAccessibilityExpanded) BOOL accessibilityExpanded API_AVAILABLE(macos(10.10));
/// Whether the element's content has unsaved changes.
@property (getter = isAccessibilityEdited) BOOL accessibilityEdited API_AVAILABLE(macos(10.10));
/// Whether the element can be used.
@property (getter = isAccessibilityEnabled) BOOL accessibilityEnabled API_AVAILABLE(macos(10.10));
/// The elements the element holds.
@property (nullable, copy) NSArray *accessibilityChildren API_AVAILABLE(macos(10.10));
/// The children in the order they are visited.
@property (nullable, copy) NSArray <id<NSAccessibilityElement>> *accessibilityChildrenInNavigationOrder API_AVAILABLE(macos(10.13));
/// A field's button that clears it.
@property (nullable, strong) id accessibilityClearButton API_AVAILABLE(macos(10.10));
/// A dialog's button that cancels it.
@property (nullable, strong) id accessibilityCancelButton API_AVAILABLE(macos(10.10));
/// Whether the element shows content that is kept from screen captures.
@property (getter = isAccessibilityProtectedContent) BOOL accessibilityProtectedContent API_AVAILABLE(macos(10.10));
/// The elements that are the element's content.
@property (nullable, copy) NSArray *accessibilityContents API_AVAILABLE(macos(10.10));
/// A short name for the element.
@property (nullable, copy) NSString *accessibilityLabel API_AVAILABLE(macos(10.10));
/// Whether the element's extra controls are showing.
@property (getter = isAccessibilityAlternateUIVisible) BOOL accessibilityAlternateUIVisible API_AVAILABLE(macos(10.10));
/// Elements that have the focus along with this one.
@property (nullable, copy) NSArray *accessibilitySharedFocusElements API_AVAILABLE(macos(10.10));
/// Whether the element must be filled in.
@property (getter=isAccessibilityRequired) BOOL accessibilityRequired API_AVAILABLE(macos(10.12));
/// The rotors that move through the element's parts.
@property (copy) NSArray<NSAccessibilityCustomRotor *> *accessibilityCustomRotors API_AVAILABLE(macos(10.13));
/// Names a user can speak or type to reach the element.
@property (nullable, copy) NSArray<NSString *> *accessibilityUserInputLabels API_AVAILABLE(macos(14.0));
/// The input labels with attributes.
@property (nullable, copy) NSArray<NSAttributedString *> *accessibilityAttributedUserInputLabels API_AVAILABLE(macos(14.0));

/// The element that has the focus in the application.
@property (nullable, strong) id accessibilityApplicationFocusedUIElement API_AVAILABLE(macos(10.10));
/// The application's main window.
@property (nullable, strong) id accessibilityMainWindow API_AVAILABLE(macos(10.10));
/// Whether the application is hidden.
@property (getter = isAccessibilityHidden) BOOL accessibilityHidden API_AVAILABLE(macos(10.10));
/// Whether the application is in front.
@property (getter = isAccessibilityFrontmost) BOOL accessibilityFrontmost API_AVAILABLE(macos(10.10));
/// The application's key window.
@property (nullable, strong) id accessibilityFocusedWindow API_AVAILABLE(macos(10.10));
/// The application's windows.
@property (nullable, copy) NSArray *accessibilityWindows API_AVAILABLE(macos(10.10));
/// The menu bar of status items.
@property (nullable, weak) id accessibilityExtrasMenuBar API_AVAILABLE(macos(10.10));
/// The application's menu bar.
@property (nullable, weak) id accessibilityMenuBar API_AVAILABLE(macos(10.10));

/// A browser's column titles.
@property (nullable, copy) NSArray *accessibilityColumnTitles API_AVAILABLE(macos(10.10));

/// Whether a grid runs row by row.
@property (getter = isAccessibilityOrderedByRow) BOOL accessibilityOrderedByRow API_AVAILABLE(macos(10.10));

/// The units across a canvas.
@property NSAccessibilityUnits accessibilityHorizontalUnits API_AVAILABLE(macos(10.10));
/// The units down a canvas.
@property NSAccessibilityUnits accessibilityVerticalUnits API_AVAILABLE(macos(10.10));
/// Words for the units across.
@property (nullable, copy) NSString *accessibilityHorizontalUnitDescription API_AVAILABLE(macos(10.10));
/// Words for the units down.
@property (nullable, copy) NSString *accessibilityVerticalUnitDescription API_AVAILABLE(macos(10.10));
/// A point on screen in the canvas's units.
- (NSPoint)accessibilityLayoutPointForScreenPoint:(NSPoint)point API_AVAILABLE(macos(10.10));
/// A size on screen in the canvas's units.
- (NSSize)accessibilityLayoutSizeForScreenSize:(NSSize)size API_AVAILABLE(macos(10.10));
/// A point in the canvas's units on screen.
- (NSPoint)accessibilityScreenPointForLayoutPoint:(NSPoint)point API_AVAILABLE(macos(10.10));
/// A size in the canvas's units on screen.
- (NSSize)accessibilityScreenSizeForLayoutSize:(NSSize)size API_AVAILABLE(macos(10.10));

/// A canvas item's handles.
@property (nullable, copy) NSArray *accessibilityHandles API_AVAILABLE(macos(10.10));

/// The level that counts as a warning.
@property (nullable, strong) id accessibilityWarningValue API_AVAILABLE(macos(10.10));
/// The level that counts as critical.
@property (nullable, strong) id accessibilityCriticalValue API_AVAILABLE(macos(10.10));

/// Whether an outline row is open.
@property (getter = isAccessibilityDisclosed) BOOL accessibilityDisclosed API_AVAILABLE(macos(10.10));
/// The row an outline row is under.
@property (nullable, weak) id accessibilityDisclosedByRow API_AVAILABLE(macos(10.10));
/// The rows under an outline row.
@property (nullable, strong) id accessibilityDisclosedRows API_AVAILABLE(macos(10.10));
/// How deep an outline row is.
@property NSInteger accessibilityDisclosureLevel API_AVAILABLE(macos(10.10));

/// A ruler's markers.
@property (nullable, copy) NSArray *accessibilityMarkerUIElements API_AVAILABLE(macos(10.10));
/// Where a ruler's markers are.
@property (nullable, strong) id accessibilityMarkerValues API_AVAILABLE(macos(10.10));
/// The group a ruler's markers are in.
@property (nullable, strong) id accessibilityMarkerGroupUIElement API_AVAILABLE(macos(10.10));
/// A ruler's units.
@property NSAccessibilityUnits accessibilityUnits API_AVAILABLE(macos(10.10));
/// Words for a ruler's units.
@property (nullable, copy) NSString *accessibilityUnitDescription API_AVAILABLE(macos(10.10));
/// What kind of ruler marker the element is.
@property NSAccessibilityRulerMarkerType accessibilityRulerMarkerType API_AVAILABLE(macos(10.10));
/// Words for the marker's kind.
@property (nullable, copy) NSString *accessibilityMarkerTypeDescription API_AVAILABLE(macos(10.10));

/// The scroll bar across.
@property (nullable, strong) id accessibilityHorizontalScrollBar API_AVAILABLE(macos(10.10));
/// The scroll bar down.
@property (nullable, strong) id accessibilityVerticalScrollBar API_AVAILABLE(macos(10.10));

/// The only values a slider takes.
@property (nullable, copy) NSArray<NSNumber *> *accessibilityAllowedValues API_AVAILABLE(macos(10.10));
/// A slider's labels.
@property (nullable, copy) NSArray *accessibilityLabelUIElements API_AVAILABLE(macos(10.10));
/// The value a slider label stands for.
@property float accessibilityLabelValue API_AVAILABLE(macos(10.10));

/// A split view's dividers.
@property (nullable, copy) NSArray *accessibilitySplitters API_AVAILABLE(macos(10.10));

/// A stepper's down button.
@property (nullable, strong) id accessibilityDecrementButton API_AVAILABLE(macos(10.10));
/// A stepper's up button.
@property (nullable, strong) id accessibilityIncrementButton API_AVAILABLE(macos(10.10));

/// A tab view's tabs.
@property (nullable, copy) NSArray *accessibilityTabs API_AVAILABLE(macos(10.10));

/// A table's header.
@property (nullable, strong) id accessibilityHeader API_AVAILABLE(macos(10.10));
/// How many columns there are.
@property NSInteger accessibilityColumnCount API_AVAILABLE(macos(10.10));
/// How many rows there are.
@property NSInteger accessibilityRowCount API_AVAILABLE(macos(10.10));
/// The element's place among its kind.
@property NSInteger accessibilityIndex API_AVAILABLE(macos(10.10));
/// Every column.
@property (nullable, copy) NSArray *accessibilityColumns API_AVAILABLE(macos(10.10));
/// Every row.
@property (nullable, copy) NSArray *accessibilityRows API_AVAILABLE(macos(10.10));
/// The rows that can be seen.
@property (nullable, copy) NSArray *accessibilityVisibleRows API_AVAILABLE(macos(10.10));
/// The selected rows.
@property (nullable, copy) NSArray *accessibilitySelectedRows API_AVAILABLE(macos(10.10));
/// The columns that can be seen.
@property (nullable, copy) NSArray *accessibilityVisibleColumns API_AVAILABLE(macos(10.10));
/// The selected columns.
@property (nullable, copy) NSArray *accessibilitySelectedColumns API_AVAILABLE(macos(10.10));
/// Which way a column is sorted.
@property NSAccessibilitySortDirection accessibilitySortDirection API_AVAILABLE(macos(10.10));

/// The headers of the rows.
@property (nullable, copy) NSArray *accessibilityRowHeaderUIElements API_AVAILABLE(macos(10.10));
/// The selected cells.
@property (nullable, copy) NSArray *accessibilitySelectedCells API_AVAILABLE(macos(10.10));
/// The cells that can be seen.
@property (nullable, copy) NSArray *accessibilityVisibleCells API_AVAILABLE(macos(10.10));
/// The headers of the columns.
@property (nullable, copy) NSArray *accessibilityColumnHeaderUIElements API_AVAILABLE(macos(10.10));
/// The cell at a column and row.
- (nullable id)accessibilityCellForColumn:(NSInteger)column row:(NSInteger)row API_AVAILABLE(macos(10.10));

/// The rows a cell spans.
@property NSRange accessibilityRowIndexRange API_AVAILABLE(macos(10.10));
/// The columns a cell spans.
@property NSRange accessibilityColumnIndexRange API_AVAILABLE(macos(10.10));

/// The line the insertion point is on.
@property NSInteger accessibilityInsertionPointLineNumber API_AVAILABLE(macos(10.10));
/// The part of text shared with other elements.
@property NSRange accessibilitySharedCharacterRange API_AVAILABLE(macos(10.10));
/// The elements that share the text.
@property (nullable, copy) NSArray *accessibilitySharedTextUIElements API_AVAILABLE(macos(10.10));
/// The part of the text that can be seen.
@property NSRange accessibilityVisibleCharacterRange API_AVAILABLE(macos(10.10));
/// How many characters the text has.
@property NSInteger accessibilityNumberOfCharacters API_AVAILABLE(macos(10.10));
/// The selected text.
@property (nullable, copy) NSString *accessibilitySelectedText API_AVAILABLE(macos(10.10));
/// The selected characters.
@property NSRange accessibilitySelectedTextRange API_AVAILABLE(macos(10.10));
/// Every selected run of characters.
@property (nullable, copy) NSArray<NSValue *> *accessibilitySelectedTextRanges API_AVAILABLE(macos(10.10));
/// The text of a range, with its attributes.
- (nullable NSAttributedString *)accessibilityAttributedStringForRange:(NSRange)range API_AVAILABLE(macos(10.10));
/// The characters of a line.
- (NSRange)accessibilityRangeForLine:(NSInteger)line API_AVAILABLE(macos(10.10));
/// The text of a range.
- (nullable NSString *)accessibilityStringForRange:(NSRange)range API_AVAILABLE(macos(10.10));
/// The characters at a point on screen.
- (NSRange)accessibilityRangeForPosition:(NSPoint)point API_AVAILABLE(macos(10.10));
/// The whole character at an index.
- (NSRange)accessibilityRangeForIndex:(NSInteger)index API_AVAILABLE(macos(10.10));
/// Where a range of the text is, in screen coordinates.
- (NSRect)accessibilityFrameForRange:(NSRange)range API_AVAILABLE(macos(10.10));
/// A range of the text as Rich Text Format.
- (nullable NSData *)accessibilityRTFForRange:(NSRange)range API_AVAILABLE(macos(10.10));
/// The run of characters sharing a style with the one at an index.
- (NSRange)accessibilityStyleRangeForIndex:(NSInteger)index API_AVAILABLE(macos(10.10));
/// The line a character is on.
- (NSInteger)accessibilityLineForIndex:(NSInteger)index API_AVAILABLE(macos(10.10));

/// A window's toolbar button.
@property (nullable, strong) id accessibilityToolbarButton API_AVAILABLE(macos(10.10));
/// Whether the window is modal.
@property (getter = isAccessibilityModal) BOOL accessibilityModal API_AVAILABLE(macos(10.10));
/// An element this one stands in for.
@property (nullable, strong) id accessibilityProxy API_AVAILABLE(macos(10.10));
/// Whether the window is the main one.
@property (getter = isAccessibilityMain) BOOL accessibilityMain API_AVAILABLE(macos(10.10));
/// A window's full screen button.
@property (nullable, strong) id accessibilityFullScreenButton API_AVAILABLE(macos(10.10));
/// A window's resize area.
@property (nullable, strong) id accessibilityGrowArea API_AVAILABLE(macos(10.10));
/// The address of the document a window shows.
@property (nullable, copy) NSString *accessibilityDocument API_AVAILABLE(macos(10.10));
/// A window's default button.
@property (nullable, strong) id accessibilityDefaultButton API_AVAILABLE(macos(10.10));
/// A window's close button.
@property (nullable, strong) id accessibilityCloseButton API_AVAILABLE(macos(10.10));
/// A window's zoom button.
@property (nullable, strong) id accessibilityZoomButton API_AVAILABLE(macos(10.10));
/// A window's minimize button.
@property (nullable, strong) id accessibilityMinimizeButton API_AVAILABLE(macos(10.10));
/// Whether the window is in the Dock.
@property (getter = isAccessibilityMinimized) BOOL accessibilityMinimized API_AVAILABLE(macos(10.10));

/// Actions of the program's own that the element offers.
@property (nullable, copy) NSArray<NSAccessibilityCustomAction *> *accessibilityCustomActions API_AVAILABLE(macos(10.13));
/// Cancels; answers whether it did.
- (BOOL)accessibilityPerformCancel API_AVAILABLE(macos(10.10));
/// Confirms; answers whether it did.
- (BOOL)accessibilityPerformConfirm API_AVAILABLE(macos(10.10));
/// Steps the value down; answers whether it did.
- (BOOL)accessibilityPerformDecrement API_AVAILABLE(macos(10.10));
/// Deletes; answers whether it did.
- (BOOL)accessibilityPerformDelete API_AVAILABLE(macos(10.10));
/// Steps the value up; answers whether it did.
- (BOOL)accessibilityPerformIncrement API_AVAILABLE(macos(10.10));
/// Picks the element, as a menu item is picked; answers whether it did.
- (BOOL)accessibilityPerformPick API_AVAILABLE(macos(10.10));
/// Presses the element; answers whether it did.
- (BOOL)accessibilityPerformPress API_AVAILABLE(macos(10.10));
/// Brings the window to the front; answers whether it did.
- (BOOL)accessibilityPerformRaise API_AVAILABLE(macos(10.10));
/// Shows the extra controls; answers whether it did.
- (BOOL)accessibilityPerformShowAlternateUI API_AVAILABLE(macos(10.10));
/// Hides the extra controls; answers whether it did.
- (BOOL)accessibilityPerformShowDefaultUI API_AVAILABLE(macos(10.10));
/// Shows the element's menu; answers whether it did.
- (BOOL)accessibilityPerformShowMenu API_AVAILABLE(macos(10.10));

/// Whether assistive technology may call a method of this protocol on the
/// element.
- (BOOL)isAccessibilitySelectorAllowed:(SEL)selector API_AVAILABLE(macos(10.10));
@end

NS_ASSUME_NONNULL_END

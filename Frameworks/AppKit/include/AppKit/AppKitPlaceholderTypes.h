// Written by Scripts/appkit-placeholders.py from the SDK's declarations.
// The types that the placeholders, and the hand-written headers that name them, need.
#import <Foundation/Foundation.h>
#import <ApplicationServices/ApplicationServices.h>
#import <CoreData/NSAttributeDescription.h>
#import <CoreData/NSManagedObjectContext.h>
#import <CoreFoundation/CFBase.h>
#import <CoreFoundation/CFCGTypes.h>
#import <CoreFoundation/CFCharacterSet.h>
#import <CoreFoundation/CFDate.h>
#import <CoreFoundation/CFDictionary.h>
#import <CoreFoundation/CFRunLoop.h>
#import <CoreFoundation/CoreFoundation.h>
#import <CoreGraphics/CGContext.h>
#import <CoreGraphics/CGDirectDisplay.h>
#import <CoreGraphics/CGGeometry.h>
#import <CoreGraphics/CGImage.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreImage/CIColor.h>
#import <CoreImage/CIImage.h>
#import <CoreText/CTParagraphStyle.h>
#import <CoreText/CTRunDelegate.h>
#import <IOKit/hidsystem/IOLLEvent.h>
#import <OpenGL/CGLTypes.h>
#import <OpenGL/gltypes.h>
#import <QuartzCore/CAOpenGLLayer.h>
#import <Symbols/NSSymbolEffect.h>

NS_ASSUME_NONNULL_BEGIN

@class CADisplayLink;
@class CALayer;
@class CAMediaTimingFunction;
@class CIContext;
@class CIFilter;
@class CIImage;
@class CKContainer;
@class CKShare;
@class CKShareMetadata;
@class INIntent;
@class NSATSTypesetter;
@class NSAccessibilityCustomAction;
@class NSAccessibilityCustomRotor;
@class NSAccessibilityCustomRotorItemResult;
@class NSAccessibilityCustomRotorSearchParameters;
@class NSAccessibilityElement;
@class NSAdaptiveImageGlyph;
@class NSAffineTransform;
@class NSAlert;
@class NSAlignmentFeedbackFilter;
@class NSAnimation;
@class NSAnimationContext;
@class NSAppearance;
@class NSAppleEventDescriptor;
@class NSArray;
@class NSArrayController;
@class NSAttributeDescription;
@class NSAttributedString;
@class NSBackgroundExtensionView;
@class NSBezierPath;
@class NSBindingSelectionMarker;
@class NSBitmapImageRep;
@class NSBox;
@class NSBrowser;
@class NSBrowserCell;
@class NSBundle;
@class NSButton;
@class NSButtonCell;
@class NSButtonTouchBarItem;
@class NSCIImageRep;
@class NSCachedImageRep;
@class NSCalendar;
@class NSCandidateListTouchBarItem;
@class NSCell;
@class NSClickGestureRecognizer;
@class NSClipView;
@class NSCloseCommand;
@class NSCollectionLayoutAnchor;
@class NSCollectionLayoutBoundarySupplementaryItem;
@class NSCollectionLayoutDecorationItem;
@class NSCollectionLayoutDimension;
@class NSCollectionLayoutEdgeSpacing;
@class NSCollectionLayoutGroup;
@class NSCollectionLayoutGroupCustomItem;
@class NSCollectionLayoutItem;
@class NSCollectionLayoutSection;
@class NSCollectionLayoutSize;
@class NSCollectionLayoutSpacing;
@class NSCollectionLayoutSupplementaryItem;
@class NSCollectionView;
@class NSCollectionViewCompositionalLayout;
@class NSCollectionViewCompositionalLayoutConfiguration;
@class NSCollectionViewDiffableDataSource;
@class NSCollectionViewFlowLayout;
@class NSCollectionViewFlowLayoutInvalidationContext;
@class NSCollectionViewGridLayout;
@class NSCollectionViewItem;
@class NSCollectionViewLayout;
@class NSCollectionViewLayoutAttributes;
@class NSCollectionViewLayoutInvalidationContext;
@class NSCollectionViewTransitionLayout;
@class NSCollectionViewUpdateItem;
@class NSColor;
@class NSColorList;
@class NSColorPanel;
@class NSColorPicker;
@class NSColorPickerTouchBarItem;
@class NSColorSampler;
@class NSColorSpace;
@class NSColorWell;
@class NSComboBox;
@class NSComboBoxCell;
@class NSComboButton;
@class NSControl;
@class NSController;
@class NSCursor;
@class NSCustomImageRep;
@class NSCustomTouchBarItem;
@class NSData;
@class NSDataAsset;
@class NSDate;
@class NSDatePicker;
@class NSDatePickerCell;
@class NSDictionary;
@class NSDictionaryController;
@class NSDictionaryControllerKeyValuePair;
@class NSDiffableDataSourceSnapshot;
@class NSDockTile;
@class NSDocument;
@class NSDocumentController;
@class NSDraggingImageComponent;
@class NSDraggingItem;
@class NSDraggingSession;
@class NSDrawer;
@class NSEPSImageRep;
@class NSEntityDescription;
@class NSError;
@class NSEvent;
@class NSException;
@class NSFetchRequest;
@class NSFilePromiseProvider;
@class NSFilePromiseReceiver;
@class NSFileWrapper;
@class NSFont;
@class NSFontAssetRequest;
@class NSFontCollection;
@class NSFontDescriptor;
@class NSFontManager;
@class NSFontPanel;
@class NSForm;
@class NSFormCell;
@class NSFormatter;
@class NSGestureRecognizer;
@class NSGlassEffectContainerView;
@class NSGlassEffectView;
@class NSGlyphGenerator;
@class NSGlyphInfo;
@class NSGradient;
@class NSGraphicsContext;
@class NSGridCell;
@class NSGridColumn;
@class NSGridRow;
@class NSGridView;
@class NSGroupTouchBarItem;
@class NSHapticFeedbackManager;
@class NSHelpManager;
@class NSImage;
@class NSImageCell;
@class NSImageRep;
@class NSImageSymbolConfiguration;
@class NSImageView;
@class NSIndexPath;
@class NSIndexSet;
@class NSInputManager;
@class NSInputServer;
@class NSItemBadge;
@class NSItemProvider;
@class NSLayoutAnchor;
@class NSLayoutConstraint;
@class NSLayoutDimension;
@class NSLayoutGuide;
@class NSLayoutManager;
@class NSLayoutXAxisAnchor;
@class NSLayoutYAxisAnchor;
@class NSLevelIndicator;
@class NSLevelIndicatorCell;
@class NSLocale;
@class NSLock;
@class NSMagnificationGestureRecognizer;
@class NSManagedObjectContext;
@class NSManagedObjectModel;
@class NSMatrix;
@class NSMediaLibraryBrowserController;
@class NSMenu;
@class NSMenuItem;
@class NSMenuItemBadge;
@class NSMenuItemCell;
@class NSMenuToolbarItem;
@class NSMovie;
@class NSMutableArray;
@class NSMutableData;
@class NSMutableDictionary;
@class NSMutableFontCollection;
@class NSMutableIndexSet;
@class NSMutableSet;
@class NSNib;
@class NSNibConnector;
@class NSNibControlConnector;
@class NSNibOutletConnector;
@class NSNotification;
@class NSNotificationCenter;
@class NSObjectController;
@class NSOpenGLContext;
@class NSOpenGLLayer;
@class NSOpenGLPixelBuffer;
@class NSOpenGLPixelFormat;
@class NSOpenGLView;
@class NSOpenPanel;
@class NSOperationQueue;
@class NSOrthography;
@class NSOutlineView;
@class NSPDFImageRep;
@class NSPDFInfo;
@class NSPDFPanel;
@class NSPICTImageRep;
@class NSPageController;
@class NSPageLayout;
@class NSPanGestureRecognizer;
@class NSPanel;
@class NSParagraphStyle;
@class NSPasteboard;
@class NSPasteboardItem;
@class NSPathCell;
@class NSPathComponentCell;
@class NSPathControl;
@class NSPathControlItem;
@class NSPersistentDocument;
@class NSPickerTouchBarItem;
@class NSPointerArray;
@class NSPopUpButton;
@class NSPopUpButtonCell;
@class NSPopover;
@class NSPopoverTouchBarItem;
@class NSPredicate;
@class NSPredicateEditor;
@class NSPredicateEditorRowTemplate;
@class NSPressGestureRecognizer;
@class NSPressureConfiguration;
@class NSPreviewRepresentingActivityItem;
@class NSPrintInfo;
@class NSPrintOperation;
@class NSPrintPanel;
@class NSPrinter;
@class NSProgressIndicator;
@class NSRefreshController;
@class NSRotationGestureRecognizer;
@class NSRuleEditor;
@class NSRulerMarker;
@class NSRulerView;
@class NSRunningApplication;
@class NSSavePanel;
@class NSScreen;
@class NSScriptCommand;
@class NSScriptObjectSpecifier;
@class NSScrollEdgeEffectStyle;
@class NSScrollView;
@class NSScroller;
@class NSScrubber;
@class NSScrubberArrangedView;
@class NSScrubberFlowLayout;
@class NSScrubberImageItemView;
@class NSScrubberItemView;
@class NSScrubberLayout;
@class NSScrubberLayoutAttributes;
@class NSScrubberProportionalLayout;
@class NSScrubberSelectionStyle;
@class NSScrubberSelectionView;
@class NSScrubberTextItemView;
@class NSSearchField;
@class NSSearchFieldCell;
@class NSSearchToolbarItem;
@class NSSecureTextField;
@class NSSecureTextFieldCell;
@class NSSegmentedCell;
@class NSSegmentedControl;
@class NSSet;
@class NSShadow;
@class NSSharingCollaborationModeRestriction;
@class NSSharingService;
@class NSSharingServicePicker;
@class NSSharingServicePickerToolbarItem;
@class NSSharingServicePickerTouchBarItem;
@class NSSlider;
@class NSSliderAccessory;
@class NSSliderAccessoryBehavior;
@class NSSliderCell;
@class NSSliderTouchBarItem;
@class NSSortDescriptor;
@class NSSound;
@class NSSpeechRecognizer;
@class NSSpeechSynthesizer;
@class NSSpellChecker;
@class NSSplitView;
@class NSSplitViewController;
@class NSSplitViewItem;
@class NSSplitViewItemAccessoryViewController;
@class NSStackView;
@class NSStatusBar;
@class NSStatusBarButton;
@class NSStatusItem;
@class NSStatusItemExpandedInterfaceSession;
@class NSStepper;
@class NSStepperCell;
@class NSStepperTouchBarItem;
@class NSStoryboard;
@class NSStoryboardSegue;
@class NSString;
@class NSStringDrawingContext;
@class NSSwitch;
@class NSTabView;
@class NSTabViewController;
@class NSTabViewItem;
@class NSTableCellView;
@class NSTableColumn;
@class NSTableHeaderCell;
@class NSTableHeaderView;
@class NSTableRowView;
@class NSTableView;
@class NSTableViewDiffableDataSource;
@class NSTableViewRowAction;
@class NSText;
@class NSTextAlternatives;
@class NSTextAttachment;
@class NSTextAttachmentCell;
@class NSTextAttachmentViewProvider;
@class NSTextBlock;
@class NSTextCheckingController;
@class NSTextContainer;
@class NSTextContentManager;
@class NSTextContentStorage;
@class NSTextElement;
@class NSTextField;
@class NSTextFinder;
@class NSTextInputContext;
@class NSTextInsertionIndicator;
@class NSTextLayoutFragment;
@class NSTextLayoutManager;
@class NSTextLineFragment;
@class NSTextList;
@class NSTextListElement;
@class NSTextParagraph;
@class NSTextPreview;
@class NSTextRange;
@class NSTextSelection;
@class NSTextSelectionManager;
@class NSTextSelectionNavigation;
@class NSTextStorage;
@class NSTextTab;
@class NSTextTable;
@class NSTextTableBlock;
@class NSTextView;
@class NSTextViewportLayoutController;
@class NSTimeZone;
@class NSTimer;
@class NSTintConfiguration;
@class NSTitlebarAccessoryViewController;
@class NSTokenField;
@class NSTokenFieldCell;
@class NSToolbar;
@class NSToolbarItem;
@class NSToolbarItemGroup;
@class NSTouch;
@class NSTouchBar;
@class NSTouchBarItem;
@class NSTrackingArea;
@class NSTrackingSeparatorToolbarItem;
@class NSTreeController;
@class NSTreeNode;
@class NSTypesetter;
@class NSURL;
@class NSUUID;
@class NSUndoManager;
@class NSUserActivity;
@class NSUserDefaults;
@class NSUserDefaultsController;
@class NSUserInterfaceCompressionOptions;
@class NSValue;
@class NSView;
@class NSViewAnimation;
@class NSViewController;
@class NSViewCornerConfiguration;
@class NSViewCornerRadii;
@class NSViewCornerRadius;
@class NSViewLayoutRegion;
@class NSVisualEffectView;
@class NSWindow;
@class NSWindowController;
@class NSWindowTab;
@class NSWindowTabGroup;
@class NSWorkspace;
@class NSWorkspaceAuthorization;
@class NSWorkspaceOpenConfiguration;
@class NSWritingToolsCoordinator;
@class NSWritingToolsCoordinatorAnimationParameters;
@class NSWritingToolsCoordinatorContext;
@class QTMovie;
@class UTType;
@protocol CTAdaptiveImageProviding;
@protocol NSAccessibility;
@protocol NSAccessibilityButton;
@protocol NSAccessibilityCheckBox;
@protocol NSAccessibilityColor;
@protocol NSAccessibilityContainsTransientUI;
@protocol NSAccessibilityCustomRotorItemLoadDelegate;
@protocol NSAccessibilityCustomRotorItemSearchDelegate;
@protocol NSAccessibilityElement;
@protocol NSAccessibilityElementLoading;
@protocol NSAccessibilityGroup;
@protocol NSAccessibilityImage;
@protocol NSAccessibilityLayoutArea;
@protocol NSAccessibilityLayoutItem;
@protocol NSAccessibilityList;
@protocol NSAccessibilityNavigableStaticText;
@protocol NSAccessibilityOutline;
@protocol NSAccessibilityProgressIndicator;
@protocol NSAccessibilityRadioButton;
@protocol NSAccessibilityRow;
@protocol NSAccessibilitySlider;
@protocol NSAccessibilityStaticText;
@protocol NSAccessibilityStepper;
@protocol NSAccessibilitySwitch;
@protocol NSAccessibilityTable;
@protocol NSAlertDelegate;
@protocol NSAlignmentFeedbackToken;
@protocol NSAnimatablePropertyContainer;
@protocol NSAnimationDelegate;
@protocol NSApplicationDelegate;
@protocol NSBrowserDelegate;
@protocol NSCandidateListTouchBarItemDelegate;
@protocol NSChangeSpelling;
@protocol NSCloudSharingServiceDelegate;
@protocol NSCloudSharingValidation;
@protocol NSCollectionLayoutContainer;
@protocol NSCollectionLayoutEnvironment;
@protocol NSCollectionLayoutVisibleItem;
@protocol NSCollectionViewDataSource;
@protocol NSCollectionViewDelegate;
@protocol NSCollectionViewDelegateFlowLayout;
@protocol NSCollectionViewElement;
@protocol NSCollectionViewPrefetching;
@protocol NSCollectionViewSectionHeaderView;
@protocol NSColorChanging;
@protocol NSColorPickingCustom;
@protocol NSColorPickingDefault;
@protocol NSComboBoxCellDataSource;
@protocol NSComboBoxDataSource;
@protocol NSComboBoxDelegate;
@protocol NSDatePickerCellDelegate;
@protocol NSDockTilePlugIn;
@protocol NSDraggingDestination;
@protocol NSDraggingInfo;
@protocol NSDraggingSource;
@protocol NSDrawerDelegate;
@protocol NSEditor;
@protocol NSEditorRegistration;
@protocol NSExtensionRequestHandling;
@protocol NSFilePromiseProviderDelegate;
@protocol NSFontChanging;
@protocol NSGestureRecognizerDelegate;
@protocol NSGlyphStorage;
@protocol NSHapticFeedbackPerformer;
@protocol NSIgnoreMisspelledWords;
@protocol NSImageDelegate;
@protocol NSInputServerMouseTracker;
@protocol NSInputServiceProvider;
@protocol NSLayoutManagerDelegate;
@protocol NSMatrixDelegate;
@protocol NSMenuDelegate;
@protocol NSMenuItem;
@protocol NSOpenSavePanelDelegate;
@protocol NSOutlineViewDataSource;
@protocol NSOutlineViewDelegate;
@protocol NSPageControllerDelegate;
@protocol NSPasteboardItemDataProvider;
@protocol NSPasteboardReading;
@protocol NSPasteboardTypeOwner;
@protocol NSPasteboardWriting;
@protocol NSPathCellDelegate;
@protocol NSPathControlDelegate;
@protocol NSPopoverDelegate;
@protocol NSPreviewRepresentableActivityItem;
@protocol NSPrintPanelAccessorizing;
@protocol NSRuleEditorDelegate;
@protocol NSScrubberDataSource;
@protocol NSScrubberDelegate;
@protocol NSScrubberFlowLayoutDelegate;
@protocol NSSearchFieldDelegate;
@protocol NSSeguePerforming;
@protocol NSServicesMenuRequestor;
@protocol NSSharingServiceDelegate;
@protocol NSSharingServicePickerDelegate;
@protocol NSSharingServicePickerToolbarItemDelegate;
@protocol NSSharingServicePickerTouchBarItemDelegate;
@protocol NSSoundDelegate;
@protocol NSSpeechRecognizerDelegate;
@protocol NSSpeechSynthesizerDelegate;
@protocol NSSplitViewDelegate;
@protocol NSSpringLoadingDestination;
@protocol NSStackViewDelegate;
@protocol NSStandardKeyBindingResponding;
@protocol NSStatusItemExpandedInterfaceDelegate;
@protocol NSTabViewDelegate;
@protocol NSTableViewDataSource;
@protocol NSTableViewDelegate;
@protocol NSTextAttachmentCell;
@protocol NSTextAttachmentContainer;
@protocol NSTextAttachmentLayout;
@protocol NSTextCheckingClient;
@protocol NSTextContent;
@protocol NSTextContentManagerDelegate;
@protocol NSTextContentStorageDelegate;
@protocol NSTextDelegate;
@protocol NSTextElementProvider;
@protocol NSTextFieldDelegate;
@protocol NSTextFinderBarContainer;
@protocol NSTextFinderClient;
@protocol NSTextInput;
@protocol NSTextInputClient;
@protocol NSTextInputTraits;
@protocol NSTextLayoutManagerDelegate;
@protocol NSTextLayoutOrientationProvider;
@protocol NSTextLocation;
@protocol NSTextSelectionDataSource;
@protocol NSTextSelectionManagerDelegate;
@protocol NSTextStorageDelegate;
@protocol NSTextStorageObserving;
@protocol NSTextViewDelegate;
@protocol NSTextViewportLayoutControllerDelegate;
@protocol NSTextViewportRenderingSurface;
@protocol NSTextViewportRenderingSurfaceKey;
@protocol NSTokenFieldCellDelegate;
@protocol NSTokenFieldDelegate;
@protocol NSToolbarDelegate;
@protocol NSToolbarItemValidation;
@protocol NSTouchBarDelegate;
@protocol NSTouchBarProvider;
@protocol NSUserActivityRestoring;
@protocol NSUserInterfaceCompression;
@protocol NSUserInterfaceItemIdentification;
@protocol NSUserInterfaceItemSearching;
@protocol NSViewContentSelectionInfo;
@protocol NSViewControllerPresentationAnimator;
@protocol NSViewLayerContentScaleDelegate;
@protocol NSViewToolTipOwner;
@protocol NSWindowDelegate;
@protocol NSWindowRestoration;
@protocol NSWritingToolsCoordinatorDelegate;
@protocol QLPreviewItem;

enum {
 NSTextReadInapplicableDocumentTypeError = 65806,
 NSTextWriteInapplicableDocumentTypeError = 66062,
 NSTextReadWriteErrorMinimum = 65792,
 NSTextReadWriteErrorMaximum = 66303,
 NSFontAssetDownloadError = 66304,
 NSFontErrorMinimum = 66304,
 NSFontErrorMaximum = 66335,
 NSServiceApplicationNotFoundError = 66560,
 NSServiceApplicationLaunchFailedError = 66561,
 NSServiceRequestTimedOutError = 66562,
 NSServiceInvalidPasteboardDataError = 66563,
 NSServiceMalformedServiceDictionaryError = 66564,
 NSServiceMiscellaneousError = 66800,
 NSServiceErrorMinimum = 66560,
 NSServiceErrorMaximum = 66817,
 NSSharingServiceNotConfiguredError = 67072,
 NSSharingServiceErrorMinimum = 67072,
 NSSharingServiceErrorMaximum = 67327,
 NSWorkspaceAuthorizationInvalidError = 67328,
 NSWorkspaceErrorMinimum = 67328,
 NSWorkspaceErrorMaximum = 67455,
 NSWindowSharingRequestAlreadyRequested = 67456,
 NSWindowSharingRequestNoEligibleSession = 67457,
 NSWindowSharingRequestUnspecifiedError = 67458,
 NSWindowSharingErrorMinimum = 67456,
 NSWindowSharingErrorMaximum = 67466,
 NSPasteboardMiscellaneousError = 67584,
 NSPasteboardCommunicationError = 67585,
 NSPasteboardInvalidArgumentError = 67586,
 NSPasteboardContentsNotAvailableError = 67587,
 NSPasteboardErrorMinimum = 67584,
 NSPasteboardErrorMaximum = 67839
};

enum __attribute__((enum_extensibility(open))) NSFocusRingPlacement : NSUInteger;

typedef enum NSFocusRingPlacement NSFocusRingPlacement;

enum NSFocusRingPlacement : NSUInteger {
 NSFocusRingOnly = 0,
 NSFocusRingBelow = 1,
 NSFocusRingAbove = 2
};

enum __attribute__((enum_extensibility(open))) NSFocusRingType : NSUInteger;

typedef enum NSFocusRingType NSFocusRingType;

enum NSFocusRingType : NSUInteger {
 NSFocusRingTypeDefault = 0,
 NSFocusRingTypeNone = 1,
 NSFocusRingTypeExterior = 2
};

enum __attribute__((enum_extensibility(open))) NSColorRenderingIntent : NSInteger;

typedef enum NSColorRenderingIntent NSColorRenderingIntent;

enum NSColorRenderingIntent : NSInteger {
 NSColorRenderingIntentDefault ,
 NSColorRenderingIntentAbsoluteColorimetric ,
 NSColorRenderingIntentRelativeColorimetric ,
 NSColorRenderingIntentPerceptual ,
 NSColorRenderingIntentSaturation
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.Depth"))) NSWindowDepth : int32_t;
typedef enum NSWindowDepth NSWindowDepth __attribute__((swift_name("NSWindow.Depth")));
enum __attribute__((swift_name("NSWindow.Depth"))) NSWindowDepth : int32_t {
 NSWindowDepthTwentyfourBitRGB = 520,
 NSWindowDepthSixtyfourBitRGB = 528,
 NSWindowDepthOnehundredtwentyeightBitRGB = 544
};

enum __attribute__((enum_extensibility(open))) NSDisplayGamut : NSInteger;

typedef enum NSDisplayGamut NSDisplayGamut;

enum NSDisplayGamut : NSInteger {
 NSDisplayGamutSRGB = 1,
 NSDisplayGamutP3
};

typedef NSString *NSDeviceDescriptionKey __attribute__((swift_wrapper(struct)));

enum __attribute__((enum_extensibility(open))) NSAnimationEffect : NSUInteger;

typedef enum NSAnimationEffect NSAnimationEffect;

enum NSAnimationEffect : NSUInteger {
 NSAnimationEffectDisappearingItemDefault = 0,
 NSAnimationEffectPoof = 10
};

typedef NSString *NSGraphicsContextAttributeKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSGraphicsContext.AttributeKey")));
typedef NSString *NSGraphicsContextRepresentationFormatName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSGraphicsContext.RepresentationFormatName")));
typedef NSString *NSAccessibilityAttributeName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.Attribute")));
typedef NSString *NSAccessibilityParameterizedAttributeName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.ParameterizedAttribute")));
typedef NSString *NSAccessibilityAnnotationAttributeKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.AnnotationAttributeKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAccessibility.AnnotationPosition"))) NSAccessibilityAnnotationPosition : NSInteger;
typedef enum NSAccessibilityAnnotationPosition NSAccessibilityAnnotationPosition __attribute__((swift_name("NSAccessibility.AnnotationPosition")));
enum __attribute__((swift_name("NSAccessibility.AnnotationPosition"))) NSAccessibilityAnnotationPosition : NSInteger {
 NSAccessibilityAnnotationPositionFullRange ,
 NSAccessibilityAnnotationPositionStart ,
 NSAccessibilityAnnotationPositionEnd
};

typedef NSString *NSAccessibilityFontAttributeKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.FontAttributeKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAccessibility.Orientation"))) NSAccessibilityOrientation : NSInteger;
typedef enum NSAccessibilityOrientation NSAccessibilityOrientation __attribute__((swift_name("NSAccessibility.Orientation")));
enum __attribute__((swift_name("NSAccessibility.Orientation"))) NSAccessibilityOrientation : NSInteger {
 NSAccessibilityOrientationUnknown = 0,
 NSAccessibilityOrientationVertical = 1,
 NSAccessibilityOrientationHorizontal = 2
};

typedef NSString *NSAccessibilityOrientationValue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.OrientationValue")));
typedef NSString *NSAccessibilitySortDirectionValue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.SortDirectionValue")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAccessibility.SortDirection"))) NSAccessibilitySortDirection : NSInteger;
typedef enum NSAccessibilitySortDirection NSAccessibilitySortDirection __attribute__((swift_name("NSAccessibility.SortDirection")));
enum __attribute__((swift_name("NSAccessibility.SortDirection"))) NSAccessibilitySortDirection : NSInteger {
 NSAccessibilitySortDirectionUnknown = 0,
 NSAccessibilitySortDirectionAscending = 1,
 NSAccessibilitySortDirectionDescending = 2
};

typedef NSString *NSAccessibilityRulerMarkerTypeValue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.RulerMarkerTypeValue")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAccessibility.RulerMarkerType"))) NSAccessibilityRulerMarkerType : NSInteger;
typedef enum NSAccessibilityRulerMarkerType NSAccessibilityRulerMarkerType __attribute__((swift_name("NSAccessibility.RulerMarkerType")));
enum __attribute__((swift_name("NSAccessibility.RulerMarkerType"))) NSAccessibilityRulerMarkerType : NSInteger {
 NSAccessibilityRulerMarkerTypeUnknown = 0,
 NSAccessibilityRulerMarkerTypeTabStopLeft = 1,
 NSAccessibilityRulerMarkerTypeTabStopRight = 2,
 NSAccessibilityRulerMarkerTypeTabStopCenter = 3,
 NSAccessibilityRulerMarkerTypeTabStopDecimal = 4,
 NSAccessibilityRulerMarkerTypeIndentHead = 5,
 NSAccessibilityRulerMarkerTypeIndentTail = 6,
 NSAccessibilityRulerMarkerTypeIndentFirstLine = 7
};

typedef NSString *NSAccessibilityRulerUnitValue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.RulerUnitValue")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAccessibility.Units"))) NSAccessibilityUnits : NSInteger;
typedef enum NSAccessibilityUnits NSAccessibilityUnits __attribute__((swift_name("NSAccessibility.Units")));
enum __attribute__((swift_name("NSAccessibility.Units"))) NSAccessibilityUnits : NSInteger {
 NSAccessibilityUnitsUnknown = 0,
 NSAccessibilityUnitsInches = 1,
 NSAccessibilityUnitsCentimeters = 2,
 NSAccessibilityUnitsPoints = 3,
 NSAccessibilityUnitsPicas = 4
};

typedef NSString *NSAccessibilityActionName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSAccessibility.Action")));
typedef NSString *NSAccessibilityNotificationName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.Notification")));
typedef NSString *NSAccessibilityRole __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.Role")));
typedef NSString *NSAccessibilitySubrole __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.Subrole")));
typedef NSString *NSAccessibilityNotificationUserInfoKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAccessibility.NotificationUserInfoKey")));
enum __attribute__((enum_extensibility(open))) NSAccessibilityPriorityLevel : NSInteger;

typedef enum NSAccessibilityPriorityLevel NSAccessibilityPriorityLevel;

enum NSAccessibilityPriorityLevel : NSInteger {
 NSAccessibilityPriorityLow = 10,
 NSAccessibilityPriorityMedium = 50,
 NSAccessibilityPriorityHigh = 90
};

typedef id<NSSecureCoding,NSObject> NSAccessibilityLoadingToken;

typedef NSString *NSAccessibilitySearchKey __attribute__((swift_wrapper(enum)));

typedef NSUInteger NSAccessibilityDateTimeComponentsFlags;

enum {
 NSAccessibilityHourMinuteDateTimeComponentsFlag = 12,
 NSAccessibilityHourMinuteSecondDateTimeComponentsFlag = 14,
 NSAccessibilityYearMonthDateTimeComponentsFlag = 192,
 NSAccessibilityYearMonthDayDateTimeComponentsFlag = 224
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAccessibilityCustomRotor.SearchDirection"))) NSAccessibilityCustomRotorSearchDirection : NSInteger;
typedef enum NSAccessibilityCustomRotorSearchDirection NSAccessibilityCustomRotorSearchDirection __attribute__((swift_name("NSAccessibilityCustomRotor.SearchDirection")));
enum __attribute__((swift_name("NSAccessibilityCustomRotor.SearchDirection"))) NSAccessibilityCustomRotorSearchDirection : NSInteger {
 NSAccessibilityCustomRotorSearchDirectionPrevious ,
 NSAccessibilityCustomRotorSearchDirectionNext
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAccessibilityCustomRotor.RotorType"))) NSAccessibilityCustomRotorType : NSInteger;
typedef enum NSAccessibilityCustomRotorType NSAccessibilityCustomRotorType __attribute__((swift_name("NSAccessibilityCustomRotor.RotorType")));
enum __attribute__((swift_name("NSAccessibilityCustomRotor.RotorType"))) NSAccessibilityCustomRotorType : NSInteger {
 NSAccessibilityCustomRotorTypeCustom = 0,
 NSAccessibilityCustomRotorTypeAny = 1,
 NSAccessibilityCustomRotorTypeAnnotation ,
 NSAccessibilityCustomRotorTypeBoldText ,
 NSAccessibilityCustomRotorTypeHeading ,
 NSAccessibilityCustomRotorTypeHeadingLevel1 ,
 NSAccessibilityCustomRotorTypeHeadingLevel2 ,
 NSAccessibilityCustomRotorTypeHeadingLevel3 ,
 NSAccessibilityCustomRotorTypeHeadingLevel4 ,
 NSAccessibilityCustomRotorTypeHeadingLevel5 ,
 NSAccessibilityCustomRotorTypeHeadingLevel6 ,
 NSAccessibilityCustomRotorTypeImage ,
 NSAccessibilityCustomRotorTypeItalicText ,
 NSAccessibilityCustomRotorTypeLandmark ,
 NSAccessibilityCustomRotorTypeLink ,
 NSAccessibilityCustomRotorTypeList ,
 NSAccessibilityCustomRotorTypeMisspelledWord ,
 NSAccessibilityCustomRotorTypeTable ,
 NSAccessibilityCustomRotorTypeTextField ,
 NSAccessibilityCustomRotorTypeUnderlinedText ,
 NSAccessibilityCustomRotorTypeVisitedLink ,
 NSAccessibilityCustomRotorTypeAudiograph
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWorkspace.IconCreationOptions"))) NSWorkspaceIconCreationOptions : NSUInteger;
typedef enum NSWorkspaceIconCreationOptions NSWorkspaceIconCreationOptions __attribute__((swift_name("NSWorkspace.IconCreationOptions")));
enum __attribute__((swift_name("NSWorkspace.IconCreationOptions"))) NSWorkspaceIconCreationOptions : NSUInteger {
 NSExcludeQuickDrawElementsIconCreationOption = 1 << 1,
 NSExclude10_4ElementsIconCreationOption = 1 << 2
};

typedef NSString *NSWorkspaceDesktopImageOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSWorkspace.DesktopImageOptionKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWorkspace.AuthorizationType"))) NSWorkspaceAuthorizationType : NSInteger;
typedef enum NSWorkspaceAuthorizationType NSWorkspaceAuthorizationType __attribute__((swift_name("NSWorkspace.AuthorizationType")));
enum __attribute__((swift_name("NSWorkspace.AuthorizationType"))) NSWorkspaceAuthorizationType : NSInteger {
 NSWorkspaceAuthorizationTypeCreateSymbolicLink ,
 NSWorkspaceAuthorizationTypeSetAttributes ,
 NSWorkspaceAuthorizationTypeReplaceFile
};

typedef NSString *NSWorkspaceFileOperationName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSWorkspace.FileOperationName")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWorkspace.LaunchOptions"))) NSWorkspaceLaunchOptions : NSUInteger;
typedef enum NSWorkspaceLaunchOptions NSWorkspaceLaunchOptions __attribute__((swift_name("NSWorkspace.LaunchOptions")));
enum __attribute__((swift_name("NSWorkspace.LaunchOptions"))) NSWorkspaceLaunchOptions : NSUInteger {
 NSWorkspaceLaunchAndPrint = 2,
 NSWorkspaceLaunchWithErrorPresentation = 64,
 NSWorkspaceLaunchInhibitingBackgroundOnly = 128,
 NSWorkspaceLaunchWithoutAddingToRecents = 256,
 NSWorkspaceLaunchWithoutActivation = 512,
 NSWorkspaceLaunchAsync = 65536,
 NSWorkspaceLaunchNewInstance = 524288,
 NSWorkspaceLaunchAndHide = 1048576,
 NSWorkspaceLaunchAndHideOthers = 2097152,
 NSWorkspaceLaunchDefault = NSWorkspaceLaunchAsync,
 NSWorkspaceLaunchAllowingClassicStartup = 131072,
 NSWorkspaceLaunchPreferringClassic = 262144
};

typedef NSString *NSWorkspaceLaunchConfigurationKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSWorkspace.LaunchConfigurationKey")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTouch.Phase"))) NSTouchPhase : NSUInteger;
typedef enum NSTouchPhase NSTouchPhase __attribute__((swift_name("NSTouch.Phase")));
enum __attribute__((swift_name("NSTouch.Phase"))) NSTouchPhase : NSUInteger {
 NSTouchPhaseBegan = 1U << 0,
 NSTouchPhaseMoved = 1U << 1,
 NSTouchPhaseStationary = 1U << 2,
 NSTouchPhaseEnded = 1U << 3,
 NSTouchPhaseCancelled = 1U << 4,
 NSTouchPhaseTouching = NSTouchPhaseBegan | NSTouchPhaseMoved | NSTouchPhaseStationary,
 NSTouchPhaseAny = (9223372036854775807L * 2UL + 1UL)
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTouch.TouchType"))) NSTouchType : NSInteger;
typedef enum NSTouchType NSTouchType __attribute__((swift_name("NSTouch.TouchType")));
enum __attribute__((swift_name("NSTouch.TouchType"))) NSTouchType : NSInteger {
 NSTouchTypeDirect ,
 NSTouchTypeIndirect
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTouch.TouchTypeMask"))) NSTouchTypeMask : NSUInteger;
typedef enum NSTouchTypeMask NSTouchTypeMask __attribute__((swift_name("NSTouch.TouchTypeMask")));
enum __attribute__((swift_name("NSTouch.TouchTypeMask"))) NSTouchTypeMask : NSUInteger {
 NSTouchTypeMaskDirect = (1 << NSTouchTypeDirect),
 NSTouchTypeMaskIndirect = (1 << NSTouchTypeIndirect)
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSEvent.PointingDeviceType"))) NSPointingDeviceType : NSUInteger;
typedef enum NSPointingDeviceType NSPointingDeviceType __attribute__((swift_name("NSEvent.PointingDeviceType")));
enum __attribute__((swift_name("NSEvent.PointingDeviceType"))) NSPointingDeviceType : NSUInteger {
 NSPointingDeviceTypeUnknown = 0,
 NSPointingDeviceTypePen = 1,
 NSPointingDeviceTypeCursor = 2,
 NSPointingDeviceTypeEraser = 3
};

static const NSPointingDeviceType NSUnknownPointingDevice = NSPointingDeviceTypeUnknown;

static const NSPointingDeviceType NSPenPointingDevice = NSPointingDeviceTypePen;

static const NSPointingDeviceType NSCursorPointingDevice = NSPointingDeviceTypeCursor;

static const NSPointingDeviceType NSEraserPointingDevice = NSPointingDeviceTypeEraser;

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSEvent.ButtonMask"))) NSEventButtonMask : NSUInteger;
typedef enum NSEventButtonMask NSEventButtonMask __attribute__((swift_name("NSEvent.ButtonMask")));
enum __attribute__((swift_name("NSEvent.ButtonMask"))) NSEventButtonMask : NSUInteger {
 NSEventButtonMaskPenTip = 1,
 NSEventButtonMaskPenLowerSide = 2,
 NSEventButtonMaskPenUpperSide = 4
};

static const NSEventButtonMask NSPenTipMask = NSEventButtonMaskPenTip;

static const NSEventButtonMask NSPenLowerSideMask = NSEventButtonMaskPenLowerSide;

static const NSEventButtonMask NSPenUpperSideMask = NSEventButtonMaskPenUpperSide;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSEvent.GestureAxis"))) NSEventGestureAxis : NSInteger;
typedef enum NSEventGestureAxis NSEventGestureAxis __attribute__((swift_name("NSEvent.GestureAxis")));
enum __attribute__((swift_name("NSEvent.GestureAxis"))) NSEventGestureAxis : NSInteger {
 NSEventGestureAxisNone = 0,
 NSEventGestureAxisHorizontal ,
 NSEventGestureAxisVertical
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSEvent.SwipeTrackingOptions"))) NSEventSwipeTrackingOptions : NSUInteger;
typedef enum NSEventSwipeTrackingOptions NSEventSwipeTrackingOptions __attribute__((swift_name("NSEvent.SwipeTrackingOptions")));
enum __attribute__((swift_name("NSEvent.SwipeTrackingOptions"))) NSEventSwipeTrackingOptions : NSUInteger {
 NSEventSwipeTrackingLockDirection = 1 << 0,
 NSEventSwipeTrackingClampGestureAmount = 1 << 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSEvent.PressureBehavior"))) NSPressureBehavior : NSInteger;
typedef enum NSPressureBehavior NSPressureBehavior __attribute__((swift_name("NSEvent.PressureBehavior")));
enum __attribute__((swift_name("NSEvent.PressureBehavior"))) NSPressureBehavior : NSInteger {
 NSPressureBehaviorUnknown = -1,
 NSPressureBehaviorPrimaryDefault = 0,
 NSPressureBehaviorPrimaryClick = 1,
 NSPressureBehaviorPrimaryGeneric = 2,
 NSPressureBehaviorPrimaryAccelerator = 3,
 NSPressureBehaviorPrimaryDeepClick = 5,
 NSPressureBehaviorPrimaryDeepDrag = 6
};

enum {
 NSUpArrowFunctionKey = 63232,
 NSDownArrowFunctionKey = 63233,
 NSLeftArrowFunctionKey = 63234,
 NSRightArrowFunctionKey = 63235,
 NSF1FunctionKey = 63236,
 NSF2FunctionKey = 63237,
 NSF3FunctionKey = 63238,
 NSF4FunctionKey = 63239,
 NSF5FunctionKey = 63240,
 NSF6FunctionKey = 63241,
 NSF7FunctionKey = 63242,
 NSF8FunctionKey = 63243,
 NSF9FunctionKey = 63244,
 NSF10FunctionKey = 63245,
 NSF11FunctionKey = 63246,
 NSF12FunctionKey = 63247,
 NSF13FunctionKey = 63248,
 NSF14FunctionKey = 63249,
 NSF15FunctionKey = 63250,
 NSF16FunctionKey = 63251,
 NSF17FunctionKey = 63252,
 NSF18FunctionKey = 63253,
 NSF19FunctionKey = 63254,
 NSF20FunctionKey = 63255,
 NSF21FunctionKey = 63256,
 NSF22FunctionKey = 63257,
 NSF23FunctionKey = 63258,
 NSF24FunctionKey = 63259,
 NSF25FunctionKey = 63260,
 NSF26FunctionKey = 63261,
 NSF27FunctionKey = 63262,
 NSF28FunctionKey = 63263,
 NSF29FunctionKey = 63264,
 NSF30FunctionKey = 63265,
 NSF31FunctionKey = 63266,
 NSF32FunctionKey = 63267,
 NSF33FunctionKey = 63268,
 NSF34FunctionKey = 63269,
 NSF35FunctionKey = 63270,
 NSInsertFunctionKey = 63271,
 NSDeleteFunctionKey = 63272,
 NSHomeFunctionKey = 63273,
 NSBeginFunctionKey = 63274,
 NSEndFunctionKey = 63275,
 NSPageUpFunctionKey = 63276,
 NSPageDownFunctionKey = 63277,
 NSPrintScreenFunctionKey = 63278,
 NSScrollLockFunctionKey = 63279,
 NSPauseFunctionKey = 63280,
 NSSysReqFunctionKey = 63281,
 NSBreakFunctionKey = 63282,
 NSResetFunctionKey = 63283,
 NSStopFunctionKey = 63284,
 NSMenuFunctionKey = 63285,
 NSUserFunctionKey = 63286,
 NSSystemFunctionKey = 63287,
 NSPrintFunctionKey = 63288,
 NSClearLineFunctionKey = 63289,
 NSClearDisplayFunctionKey = 63290,
 NSInsertLineFunctionKey = 63291,
 NSDeleteLineFunctionKey = 63292,
 NSInsertCharFunctionKey = 63293,
 NSDeleteCharFunctionKey = 63294,
 NSPrevFunctionKey = 63295,
 NSNextFunctionKey = 63296,
 NSSelectFunctionKey = 63297,
 NSExecuteFunctionKey = 63298,
 NSUndoFunctionKey = 63299,
 NSRedoFunctionKey = 63300,
 NSFindFunctionKey = 63301,
 NSHelpFunctionKey = 63302,
 NSModeSwitchFunctionKey = 63303
};

typedef NSString *NSPasteboardType __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSPasteboard.PasteboardType")));
typedef NSString *NSPasteboardName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSPasteboard.Name")));
enum __attribute__((enum_extensibility(open))) NSPasteboardAccessBehavior : NSInteger;

typedef enum NSPasteboardAccessBehavior NSPasteboardAccessBehavior;

enum __attribute__((swift_name("NSPasteboard.AccessBehavior"))) NSPasteboardAccessBehavior : NSInteger {
 NSPasteboardAccessBehaviorDefault = 0,
 NSPasteboardAccessBehaviorAsk = 1,
 NSPasteboardAccessBehaviorAlwaysAllow = 2,
 NSPasteboardAccessBehaviorAlwaysDeny = 3
};

typedef NSString *NSPasteboardDetectionPattern __attribute__((swift_wrapper(enum)));

typedef NSString *NSPasteboardMetadataType __attribute__((swift_wrapper(enum)));

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPasteboard.ContentsOptions"))) NSPasteboardContentsOptions : NSUInteger;
typedef enum NSPasteboardContentsOptions NSPasteboardContentsOptions __attribute__((swift_name("NSPasteboard.ContentsOptions")));
enum __attribute__((swift_name("NSPasteboard.ContentsOptions"))) NSPasteboardContentsOptions : NSUInteger {
 NSPasteboardContentsCurrentHostOnly = 1 << 0
};

typedef NSString *NSPasteboardReadingOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPasteboard.ReadingOptionKey")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPasteboard.WritingOptions"))) NSPasteboardWritingOptions : NSUInteger;
typedef enum NSPasteboardWritingOptions NSPasteboardWritingOptions __attribute__((swift_name("NSPasteboard.WritingOptions")));
enum __attribute__((swift_name("NSPasteboard.WritingOptions"))) NSPasteboardWritingOptions : NSUInteger {
 NSPasteboardWritingPromised = 1 << 9
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPasteboard.ReadingOptions"))) NSPasteboardReadingOptions : NSUInteger;
typedef enum NSPasteboardReadingOptions NSPasteboardReadingOptions __attribute__((swift_name("NSPasteboard.ReadingOptions")));
enum __attribute__((swift_name("NSPasteboard.ReadingOptions"))) NSPasteboardReadingOptions : NSUInteger {
 NSPasteboardReadingAsData = 0,
 NSPasteboardReadingAsString = 1 << 0,
 NSPasteboardReadingAsPropertyList = 1 << 1,
 NSPasteboardReadingAsKeyedArchive = 1 << 2
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.ActivationOptions"))) NSApplicationActivationOptions : NSUInteger;
typedef enum NSApplicationActivationOptions NSApplicationActivationOptions __attribute__((swift_name("NSApplication.ActivationOptions")));
enum __attribute__((swift_name("NSApplication.ActivationOptions"))) NSApplicationActivationOptions : NSUInteger {
 NSApplicationActivateAllWindows = 1 << 0,
 NSApplicationActivateIgnoringOtherApps = 1 << 1
};

typedef NSString *NSNibName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSNib.Name")));
typedef NSString *NSUserInterfaceItemIdentifier __attribute__((swift_wrapper(struct)));

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAnimation.Curve"))) NSAnimationCurve : NSUInteger;
typedef enum NSAnimationCurve NSAnimationCurve __attribute__((swift_name("NSAnimation.Curve")));
enum __attribute__((swift_name("NSAnimation.Curve"))) NSAnimationCurve : NSUInteger {
 NSAnimationEaseInOut ,
 NSAnimationEaseIn ,
 NSAnimationEaseOut ,
 NSAnimationLinear
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAnimation.BlockingMode"))) NSAnimationBlockingMode : NSUInteger;
typedef enum NSAnimationBlockingMode NSAnimationBlockingMode __attribute__((swift_name("NSAnimation.BlockingMode")));
enum __attribute__((swift_name("NSAnimation.BlockingMode"))) NSAnimationBlockingMode : NSUInteger {
 NSAnimationBlocking ,
 NSAnimationNonblocking ,
 NSAnimationNonblockingThreaded
};

typedef float NSAnimationProgress __attribute__((swift_name("NSAnimation.Progress")));
typedef NSString *NSViewAnimationKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSViewAnimation.Key")));
typedef NSString *NSViewAnimationEffectName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSViewAnimation.EffectName")));
typedef NSString *NSAnimatablePropertyKey __attribute__((swift_bridged_typedef));

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSDragOperation : NSUInteger;

typedef enum NSDragOperation NSDragOperation;

enum NSDragOperation : NSUInteger {
 NSDragOperationNone = 0,
 NSDragOperationCopy = 1,
 NSDragOperationLink = 2,
 NSDragOperationGeneric = 4,
 NSDragOperationPrivate = 8,
 NSDragOperationMove = 16,
 NSDragOperationDelete = 32,
 NSDragOperationEvery = (9223372036854775807L * 2UL + 1UL),
 NSDragOperationAll_Obsolete = 15,
 NSDragOperationAll = NSDragOperationAll_Obsolete
};

enum __attribute__((enum_extensibility(open))) NSDraggingFormation : NSInteger;

typedef enum NSDraggingFormation NSDraggingFormation;

enum NSDraggingFormation : NSInteger {
 NSDraggingFormationDefault = 0,
 NSDraggingFormationNone ,
 NSDraggingFormationPile ,
 NSDraggingFormationList ,
 NSDraggingFormationStack
};

enum __attribute__((enum_extensibility(open))) NSDraggingContext : NSInteger;

typedef enum NSDraggingContext NSDraggingContext;

enum NSDraggingContext : NSInteger {
 NSDraggingContextOutsideApplication = 0,
 NSDraggingContextWithinApplication
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSDraggingItemEnumerationOptions : NSUInteger;

typedef enum NSDraggingItemEnumerationOptions NSDraggingItemEnumerationOptions;

enum NSDraggingItemEnumerationOptions : NSUInteger {
 NSDraggingItemEnumerationConcurrent = NSEnumerationConcurrent,
 NSDraggingItemEnumerationClearNonenumeratedImages = (1UL << 16)
};

enum __attribute__((enum_extensibility(open))) NSSpringLoadingHighlight : NSInteger;

typedef enum NSSpringLoadingHighlight NSSpringLoadingHighlight;

enum NSSpringLoadingHighlight : NSInteger {
 NSSpringLoadingHighlightNone = 0,
 NSSpringLoadingHighlightStandard ,
 NSSpringLoadingHighlightEmphasized
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSSpringLoadingOptions : NSUInteger;

typedef enum NSSpringLoadingOptions NSSpringLoadingOptions;

enum NSSpringLoadingOptions : NSUInteger {
 NSSpringLoadingDisabled = 0,
 NSSpringLoadingEnabled = 1UL << 0,
 NSSpringLoadingContinuousActivation = 1UL << 1,
 NSSpringLoadingNoHover = 1UL << 3
};

enum __attribute__((enum_extensibility(open))) NSUserInterfaceLayoutDirection : NSInteger;

typedef enum NSUserInterfaceLayoutDirection NSUserInterfaceLayoutDirection;

enum NSUserInterfaceLayoutDirection : NSInteger {
 NSUserInterfaceLayoutDirectionLeftToRight = 0,
 NSUserInterfaceLayoutDirectionRightToLeft = 1
};

enum __attribute__((enum_extensibility(open))) NSUserInterfaceLayoutOrientation : NSInteger;

typedef enum NSUserInterfaceLayoutOrientation NSUserInterfaceLayoutOrientation;

enum NSUserInterfaceLayoutOrientation : NSInteger {
 NSUserInterfaceLayoutOrientationHorizontal = 0,
 NSUserInterfaceLayoutOrientationVertical = 1
};

enum __attribute__((enum_extensibility(open))) NSBorderType : NSUInteger;

typedef enum NSBorderType NSBorderType;

enum NSBorderType : NSUInteger {
 NSNoBorder = 0,
 NSLineBorder = 1,
 NSBezelBorder = 2,
 NSGrooveBorder = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSView.LayerContentsRedrawPolicy"))) NSViewLayerContentsRedrawPolicy : NSInteger;
typedef enum NSViewLayerContentsRedrawPolicy NSViewLayerContentsRedrawPolicy __attribute__((swift_name("NSView.LayerContentsRedrawPolicy")));
enum __attribute__((swift_name("NSView.LayerContentsRedrawPolicy"))) NSViewLayerContentsRedrawPolicy : NSInteger {
 NSViewLayerContentsRedrawNever = 0,
 NSViewLayerContentsRedrawOnSetNeedsDisplay = 1,
 NSViewLayerContentsRedrawDuringViewResize = 2,
 NSViewLayerContentsRedrawBeforeViewResize = 3,
 NSViewLayerContentsRedrawCrossfade = 4
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSView.LayerContentsPlacement"))) NSViewLayerContentsPlacement : NSInteger;
typedef enum NSViewLayerContentsPlacement NSViewLayerContentsPlacement __attribute__((swift_name("NSView.LayerContentsPlacement")));
enum __attribute__((swift_name("NSView.LayerContentsPlacement"))) NSViewLayerContentsPlacement : NSInteger {
 NSViewLayerContentsPlacementScaleAxesIndependently = 0,
 NSViewLayerContentsPlacementScaleProportionallyToFit = 1,
 NSViewLayerContentsPlacementScaleProportionallyToFill = 2,
 NSViewLayerContentsPlacementCenter = 3,
 NSViewLayerContentsPlacementTop = 4,
 NSViewLayerContentsPlacementTopRight = 5,
 NSViewLayerContentsPlacementRight = 6,
 NSViewLayerContentsPlacementBottomRight = 7,
 NSViewLayerContentsPlacementBottom = 8,
 NSViewLayerContentsPlacementBottomLeft = 9,
 NSViewLayerContentsPlacementLeft = 10,
 NSViewLayerContentsPlacementTopLeft = 11
};

typedef NSInteger NSTrackingRectTag __attribute__((swift_name("NSView.TrackingRectTag")));
typedef NSInteger NSToolTipTag __attribute__((swift_name("NSView.ToolTipTag")));
typedef NSString *NSViewFullScreenModeOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSView.FullScreenModeOptionKey")));
typedef NSString *NSDefinitionOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSView.DefinitionOptionKey")));
typedef NSString *NSDefinitionPresentationType __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSView.DefinitionPresentationType")));
enum __attribute__((enum_extensibility(open))) NSViewExclusiveGestureBehavior : NSInteger;

typedef enum NSViewExclusiveGestureBehavior NSViewExclusiveGestureBehavior;

enum {
 NSEnterCharacter = 3,
 NSBackspaceCharacter = 8,
 NSTabCharacter = 9,
 NSNewlineCharacter = 10,
 NSFormFeedCharacter = 12,
 NSCarriageReturnCharacter = 13,
 NSBackTabCharacter = 25,
 NSDeleteCharacter = 127,
 NSLineSeparatorCharacter = 8232,
 NSParagraphSeparatorCharacter = 8233
};

enum __attribute__((enum_extensibility(open))) NSTextMovement : NSInteger;

typedef enum NSTextMovement NSTextMovement;

enum NSTextMovement : NSInteger {
 NSTextMovementReturn = 16,
 NSTextMovementTab = 17,
 NSTextMovementBacktab = 18,
 NSTextMovementLeft = 19,
 NSTextMovementRight = 20,
 NSTextMovementUp = 21,
 NSTextMovementDown = 22,
 NSTextMovementCancel = 23,
 NSTextMovementOther = 0
};

enum {
 NSIllegalTextMovement = 0,
 NSReturnTextMovement = 16,
 NSTabTextMovement = 17,
 NSBacktabTextMovement = 18,
 NSLeftTextMovement = 19,
 NSRightTextMovement = 20,
 NSUpTextMovement = 21,
 NSDownTextMovement = 22,
 NSCancelTextMovement = 23,
 NSOtherTextMovement = 0
};

enum {
 NSTextWritingDirectionEmbedding = (0 << 1),
 NSTextWritingDirectionOverride = (1 << 1)
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSParagraphStyle.LineBreakStrategy"))) NSLineBreakStrategy : NSUInteger;
typedef enum NSLineBreakStrategy NSLineBreakStrategy __attribute__((swift_name("NSParagraphStyle.LineBreakStrategy")));
enum __attribute__((swift_name("NSParagraphStyle.LineBreakStrategy"))) NSLineBreakStrategy : NSUInteger {
 NSLineBreakStrategyNone = 0,
 NSLineBreakStrategyPushOut = 1 << 0,
 NSLineBreakStrategyHangulWordPriority = 1 << 1,
 NSLineBreakStrategyStandard = 65535
};

typedef NSString *NSTextTabOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSTextTab.OptionKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSParagraphStyle.TextTabType"))) NSTextTabType : NSUInteger;
typedef enum NSTextTabType NSTextTabType __attribute__((swift_name("NSParagraphStyle.TextTabType")));
enum __attribute__((swift_name("NSParagraphStyle.TextTabType"))) NSTextTabType : NSUInteger {
 NSLeftTabStopType = 0,
 NSRightTabStopType,
 NSCenterTabStopType,
 NSDecimalTabStopType
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSCell.Attribute"))) NSCellAttribute : NSUInteger;
typedef enum NSCellAttribute NSCellAttribute __attribute__((swift_name("NSCell.Attribute")));
enum __attribute__((swift_name("NSCell.Attribute"))) NSCellAttribute : NSUInteger {
 NSCellDisabled = 0,
 NSCellState = 1,
 NSPushInCell = 2,
 NSCellEditable = 3,
 NSChangeGrayCell = 4,
 NSCellHighlighted = 5,
 NSCellLightsByContents = 6,
 NSCellLightsByGray = 7,
 NSChangeBackgroundCell = 8,
 NSCellLightsByBackground = 9,
 NSCellIsBordered = 10,
 NSCellHasOverlappingImage = 11,
 NSCellHasImageHorizontal = 12,
 NSCellHasImageOnLeftOrBottom = 13,
 NSCellChangesContents = 14,
 NSCellIsInsetButton = 15,
 NSCellAllowsMixedState = 16
};

enum : NSUInteger {
 NSScaleProportionally = 0,
 NSScaleToFit = 1,
 NSScaleNone = 2
};

enum : NSUInteger {
 NSControlSizeExtraLarge = 4
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSCell.HitResult"))) NSCellHitResult : NSUInteger;
typedef enum NSCellHitResult NSCellHitResult __attribute__((swift_name("NSCell.HitResult")));
enum __attribute__((swift_name("NSCell.HitResult"))) NSCellHitResult : NSUInteger {
 NSCellHitNone = 0,
 NSCellHitContentArea = 1 << 0,
 NSCellHitEditableTextArea = 1 << 1,
 NSCellHitTrackableArea = 1 << 2
};

enum {
 NSAnyType = 0,
 NSIntType = 1,
 NSPositiveIntType = 2,
 NSFloatType = 3,
 NSPositiveFloatType = 4,
 NSDoubleType = 6,
 NSPositiveDoubleType = 7
};

enum __attribute__((enum_extensibility(open))) NSMenuItemImageVisibility : NSInteger;

typedef enum NSMenuItemImageVisibility NSMenuItemImageVisibility;

enum __attribute__((enum_extensibility(open))) NSMenuPresentationStyle : NSInteger;

typedef enum NSMenuPresentationStyle NSMenuPresentationStyle;

enum __attribute__((enum_extensibility(open))) NSMenuSelectionMode : NSInteger;

typedef enum NSMenuSelectionMode NSMenuSelectionMode;

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSMenu.Properties"))) NSMenuProperties : NSUInteger;
typedef enum NSMenuProperties NSMenuProperties __attribute__((swift_name("NSMenu.Properties")));
enum __attribute__((swift_name("NSMenu.Properties"))) NSMenuProperties : NSUInteger {
 NSMenuPropertyItemTitle = 1 << 0,
 NSMenuPropertyItemAttributedTitle = 1 << 1,
 NSMenuPropertyItemKeyEquivalent = 1 << 2,
 NSMenuPropertyItemImage = 1 << 3,
 NSMenuPropertyItemEnabled = 1 << 4,
 NSMenuPropertyItemAccessibilityDescription = 1 << 5
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPrinter.TableStatus"))) NSPrinterTableStatus : NSUInteger;
typedef enum NSPrinterTableStatus NSPrinterTableStatus __attribute__((swift_name("NSPrinter.TableStatus")));
enum __attribute__((swift_name("NSPrinter.TableStatus"))) NSPrinterTableStatus : NSUInteger {
 NSPrinterTableOK = 0,
 NSPrinterTableNotFound = 1,
 NSPrinterTableError = 2
};

typedef NSString *NSPrinterTypeName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSPrinter.TypeName")));
typedef NSString *NSPrinterPaperName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSPrinter.PaperName")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPrintInfo.PaperOrientation"))) NSPaperOrientation : NSInteger;
typedef enum NSPaperOrientation NSPaperOrientation __attribute__((swift_name("NSPrintInfo.PaperOrientation")));
enum __attribute__((swift_name("NSPrintInfo.PaperOrientation"))) NSPaperOrientation : NSInteger {
 NSPaperOrientationPortrait = 0,
 NSPaperOrientationLandscape = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPrintInfo.PaginationMode"))) NSPrintingPaginationMode : NSUInteger;
typedef enum NSPrintingPaginationMode NSPrintingPaginationMode __attribute__((swift_name("NSPrintInfo.PaginationMode")));
enum __attribute__((swift_name("NSPrintInfo.PaginationMode"))) NSPrintingPaginationMode : NSUInteger {
 NSPrintingPaginationModeAutomatic = 0,
 NSPrintingPaginationModeFit = 1,
 NSPrintingPaginationModeClip = 2
};

typedef NSString *NSPrintInfoAttributeKey __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSPrintInfo.AttributeKey")));
typedef NSString *NSPrintJobDispositionValue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPrintInfo.JobDisposition")));
typedef NSString *NSPrintInfoSettingKey __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSPrintInfo.SettingKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPrintInfo.Orientation"))) NSPrintingOrientation : NSUInteger;
typedef enum NSPrintingOrientation NSPrintingOrientation __attribute__((swift_name("NSPrintInfo.Orientation")));
enum __attribute__((swift_name("NSPrintInfo.Orientation"))) NSPrintingOrientation : NSUInteger {
 NSPortraitOrientation = 0,
 NSLandscapeOrientation = 1
};

static const NSPrintingPaginationMode NSAutoPagination = NSPrintingPaginationModeAutomatic;

static const NSPrintingPaginationMode NSFitPagination = NSPrintingPaginationModeFit;

static const NSPrintingPaginationMode NSClipPagination = NSPrintingPaginationModeClip;

typedef NSString *NSBindingName __attribute__((swift_wrapper(struct)));

typedef NSString *NSBindingOption __attribute__((swift_wrapper(enum)));

typedef NSString *NSBindingInfoKey __attribute__((swift_wrapper(enum)));

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSDocument.ChangeType"))) NSDocumentChangeType : NSUInteger;
typedef enum NSDocumentChangeType NSDocumentChangeType __attribute__((swift_name("NSDocument.ChangeType")));
enum __attribute__((swift_name("NSDocument.ChangeType"))) NSDocumentChangeType : NSUInteger {
 NSChangeDone = 0,
 NSChangeUndone = 1,
 NSChangeRedone = 5,
 NSChangeCleared = 2,
 NSChangeReadOtherContents = 3,
 NSChangeAutosaved = 4,
 NSChangeDiscardable = 256
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSDocument.SaveOperationType"))) NSSaveOperationType : NSUInteger;
typedef enum NSSaveOperationType NSSaveOperationType __attribute__((swift_name("NSDocument.SaveOperationType")));
enum __attribute__((swift_name("NSDocument.SaveOperationType"))) NSSaveOperationType : NSUInteger {
 NSSaveOperation = 0,
 NSSaveAsOperation = 1,
 NSSaveToOperation = 2,
 NSAutosaveInPlaceOperation = 4,
 NSAutosaveElsewhereOperation = 3,
 NSAutosaveAsOperation = 5,
 NSAutosaveOperation = 3
};

typedef double NSAppKitVersion __attribute__((swift_wrapper(struct)));

static const NSAppKitVersion NSAppKitVersionNumber10_0 = 577;

static const NSAppKitVersion NSAppKitVersionNumber10_1 = 620;

static const NSAppKitVersion NSAppKitVersionNumber10_2 = 663;

static const NSAppKitVersion NSAppKitVersionNumber10_2_3 = 663.60000000000002;

static const NSAppKitVersion NSAppKitVersionNumber10_3 = 743;

static const NSAppKitVersion NSAppKitVersionNumber10_3_2 = 743.13999999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_3_3 = 743.20000000000005;

static const NSAppKitVersion NSAppKitVersionNumber10_3_5 = 743.24000000000001;

static const NSAppKitVersion NSAppKitVersionNumber10_3_7 = 743.33000000000004;

static const NSAppKitVersion NSAppKitVersionNumber10_3_9 = 743.36000000000001;

static const NSAppKitVersion NSAppKitVersionNumber10_4 = 824;

static const NSAppKitVersion NSAppKitVersionNumber10_4_1 = 824.10000000000002;

static const NSAppKitVersion NSAppKitVersionNumber10_4_3 = 824.23000000000002;

static const NSAppKitVersion NSAppKitVersionNumber10_4_4 = 824.33000000000004;

static const NSAppKitVersion NSAppKitVersionNumber10_4_7 = 824.40999999999997;

static const NSAppKitVersion NSAppKitVersionNumber10_5 = 949;

static const NSAppKitVersion NSAppKitVersionNumber10_5_2 = 949.26999999999998;

static const NSAppKitVersion NSAppKitVersionNumber10_5_3 = 949.33000000000004;

static const NSAppKitVersion NSAppKitVersionNumber10_6 = 1038;

static const NSAppKitVersion NSAppKitVersionNumber10_7 = 1138;

static const NSAppKitVersion NSAppKitVersionNumber10_7_2 = 1138.23;

static const NSAppKitVersion NSAppKitVersionNumber10_7_3 = 1138.3199999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_7_4 = 1138.47;

static const NSAppKitVersion NSAppKitVersionNumber10_8 = 1187;

static const NSAppKitVersion NSAppKitVersionNumber10_9 = 1265;

static const NSAppKitVersion NSAppKitVersionNumber10_10 = 1343;

static const NSAppKitVersion NSAppKitVersionNumber10_10_2 = 1344;

static const NSAppKitVersion NSAppKitVersionNumber10_10_3 = 1347;

static const NSAppKitVersion NSAppKitVersionNumber10_10_4 = 1348;

static const NSAppKitVersion NSAppKitVersionNumber10_10_5 = 1348;

static const NSAppKitVersion NSAppKitVersionNumber10_10_Max = 1349;

static const NSAppKitVersion NSAppKitVersionNumber10_11 = 1404;

static const NSAppKitVersion NSAppKitVersionNumber10_11_1 = 1404.1300000000001;

static const NSAppKitVersion NSAppKitVersionNumber10_11_2 = 1404.3399999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_11_3 = 1404.3399999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_12 = 1504;

static const NSAppKitVersion NSAppKitVersionNumber10_12_1 = 1504.5999999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_12_2 = 1504.76;

static const NSAppKitVersion NSAppKitVersionNumber10_13 = 1561;

static const NSAppKitVersion NSAppKitVersionNumber10_13_1 = 1561.0999999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_13_2 = 1561.2;

static const NSAppKitVersion NSAppKitVersionNumber10_13_4 = 1561.4000000000001;

static const NSAppKitVersion NSAppKitVersionNumber10_14 = 1671;

static const NSAppKitVersion NSAppKitVersionNumber10_14_1 = 1671.0999999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_14_2 = 1671.2;

static const NSAppKitVersion NSAppKitVersionNumber10_14_3 = 1671.3;

static const NSAppKitVersion NSAppKitVersionNumber10_14_4 = 1671.4000000000001;

static const NSAppKitVersion NSAppKitVersionNumber10_14_5 = 1671.5;

static const NSAppKitVersion NSAppKitVersionNumber10_15 = 1894;

static const NSAppKitVersion NSAppKitVersionNumber10_15_1 = 1894.0999999999999;

static const NSAppKitVersion NSAppKitVersionNumber10_15_2 = 1894.2;

static const NSAppKitVersion NSAppKitVersionNumber10_15_3 = 1894.3;

static const NSAppKitVersion NSAppKitVersionNumber10_15_4 = 1894.4000000000001;

static const NSAppKitVersion NSAppKitVersionNumber10_15_5 = 1894.5;

static const NSAppKitVersion NSAppKitVersionNumber10_15_6 = 1894.5999999999999;

static const NSAppKitVersion NSAppKitVersionNumber11_0 = 2022;

static const NSAppKitVersion NSAppKitVersionNumber11_1 = 2022.2;

static const NSAppKitVersion NSAppKitVersionNumber11_2 = 2022.3;

static const NSAppKitVersion NSAppKitVersionNumber11_3 = 2022.4000000000001;

static const NSAppKitVersion NSAppKitVersionNumber11_4 = 2022.5;

static const NSAppKitVersion NSAppKitVersionNumber11_5 = 2022.5999999999999;

static const NSAppKitVersion NSAppKitVersionNumber12_0 = 2113;

static const NSAppKitVersion NSAppKitVersionNumber12_1 = 2113.1999999999998;

static const NSAppKitVersion NSAppKitVersionNumber12_2 = 2113.3000000000002;

static const NSAppKitVersion NSAppKitVersionNumber12_3 = 2113.4000000000001;

static const NSAppKitVersion NSAppKitVersionNumber12_4 = 2113.5;

static const NSAppKitVersion NSAppKitVersionNumber12_5 = 2113.5999999999999;

static const NSAppKitVersion NSAppKitVersionNumber13_0 = 2299;

static const NSAppKitVersion NSAppKitVersionNumber13_1 = 2299.3000000000002;

static const NSAppKitVersion NSAppKitVersionNumber13_2 __attribute__((swift_name("macOS13_2"))) = 2299.3000000000002;

static const NSAppKitVersion NSAppKitVersionNumber13_3 __attribute__((swift_name("macOS13_3"))) = 2299.4000000000001;

static const NSAppKitVersion NSAppKitVersionNumber13_4 __attribute__((swift_name("macOS13_4"))) = 2299.5;

static const NSAppKitVersion NSAppKitVersionNumber13_5 __attribute__((swift_name("macOS13_5"))) = 2299.5999999999999;

static const NSAppKitVersion NSAppKitVersionNumber13_6 __attribute__((swift_name("macOS13_6"))) = 2299.6999999999998;

static const NSAppKitVersion NSAppKitVersionNumber14_0 __attribute__((swift_name("macOS14_0"))) = 2487;

static const NSAppKitVersion NSAppKitVersionNumber14_1 __attribute__((swift_name("macOS14_1"))) = 2487.1999999999998;

typedef NSInteger NSModalResponse __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSApplication.ModalResponse")));
static const NSModalResponse NSModalResponseStop = (-1000);

static const NSModalResponse NSModalResponseAbort = (-1001);

static const NSModalResponse NSModalResponseContinue = (-1002);

enum {
 NSUpdateWindowsRunLoopOrdering = 500000
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.PresentationOptions"))) NSApplicationPresentationOptions : NSUInteger;
typedef enum NSApplicationPresentationOptions NSApplicationPresentationOptions __attribute__((swift_name("NSApplication.PresentationOptions")));
enum __attribute__((swift_name("NSApplication.PresentationOptions"))) NSApplicationPresentationOptions : NSUInteger {
 NSApplicationPresentationDefault = 0,
 NSApplicationPresentationAutoHideDock = (1 << 0),
 NSApplicationPresentationHideDock = (1 << 1),
 NSApplicationPresentationAutoHideMenuBar = (1 << 2),
 NSApplicationPresentationHideMenuBar = (1 << 3),
 NSApplicationPresentationDisableAppleMenu = (1 << 4),
 NSApplicationPresentationDisableProcessSwitching = (1 << 5),
 NSApplicationPresentationDisableForceQuit = (1 << 6),
 NSApplicationPresentationDisableSessionTermination = (1 << 7),
 NSApplicationPresentationDisableHideApplication = (1 << 8),
 NSApplicationPresentationDisableMenuBarTransparency = (1 << 9),
 NSApplicationPresentationFullScreen = (1 << 10),
 NSApplicationPresentationAutoHideToolbar = (1 << 11),
 NSApplicationPresentationDisableCursorLocationAssistance = (1 << 12),
 NSApplicationPresentationDisableScreenCornerInteractions = (1 << 15)
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.OcclusionState"))) NSApplicationOcclusionState : NSUInteger;
typedef enum NSApplicationOcclusionState NSApplicationOcclusionState __attribute__((swift_name("NSApplication.OcclusionState")));
enum __attribute__((swift_name("NSApplication.OcclusionState"))) NSApplicationOcclusionState : NSUInteger {
 NSApplicationOcclusionStateVisible = 1UL << 1
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.WindowListOptions"))) NSWindowListOptions : NSInteger;
typedef enum NSWindowListOptions NSWindowListOptions __attribute__((swift_name("NSApplication.WindowListOptions")));
enum __attribute__((swift_name("NSApplication.WindowListOptions"))) NSWindowListOptions : NSInteger {
 NSWindowListOrderedFrontToBack = (1 << 0)
};

struct _NSModalSession;

typedef struct _NSModalSession *NSModalSession __attribute__((swift_name("NSApplication.ModalSession")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.RequestUserAttentionType"))) NSRequestUserAttentionType : NSUInteger;
typedef enum NSRequestUserAttentionType NSRequestUserAttentionType __attribute__((swift_name("NSApplication.RequestUserAttentionType")));
enum __attribute__((swift_name("NSApplication.RequestUserAttentionType"))) NSRequestUserAttentionType : NSUInteger {
 NSCriticalRequest = 0,
 NSInformationalRequest = 10
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.DelegateReply"))) NSApplicationDelegateReply : NSUInteger;
typedef enum NSApplicationDelegateReply NSApplicationDelegateReply __attribute__((swift_name("NSApplication.DelegateReply")));
enum __attribute__((swift_name("NSApplication.DelegateReply"))) NSApplicationDelegateReply : NSUInteger {
 NSApplicationDelegateReplySuccess = 0,
 NSApplicationDelegateReplyCancel = 1,
 NSApplicationDelegateReplyFailure = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.PrintReply"))) NSApplicationPrintReply : NSUInteger;
typedef enum NSApplicationPrintReply NSApplicationPrintReply __attribute__((swift_name("NSApplication.PrintReply")));
enum __attribute__((swift_name("NSApplication.PrintReply"))) NSApplicationPrintReply : NSUInteger {
 NSPrintingCancelled = 0,
 NSPrintingSuccess = 1,
 NSPrintingReplyLater = 2,
 NSPrintingFailure = 3
};

typedef NSString *NSAboutPanelOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSApplication.AboutPanelOptionKey")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSApplication.RemoteNotificationType"))) NSRemoteNotificationType : NSUInteger;
typedef enum NSRemoteNotificationType NSRemoteNotificationType __attribute__((swift_name("NSApplication.RemoteNotificationType")));
enum __attribute__((swift_name("NSApplication.RemoteNotificationType"))) NSRemoteNotificationType : NSUInteger {
 NSRemoteNotificationTypeNone = 0,
 NSRemoteNotificationTypeBadge = 1 << 0,
 NSRemoteNotificationTypeSound = 1 << 1,
 NSRemoteNotificationTypeAlert = 1 << 2
};

typedef NSString *NSServiceProviderName __attribute__((swift_bridged_typedef));

enum {
 NSRunStoppedResponse = (-1000),
 NSRunAbortedResponse = (-1001),
 NSRunContinuesResponse = (-1002)
};

typedef NSString *NSColorListName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSColorList.Name")));
static const NSAppKitVersion NSAppKitVersionNumberWithPatternColorLeakFix = 641.;

typedef NSString *NSHelpBookName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSHelpManager.BookName")));
typedef NSString *NSHelpAnchorName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSHelpManager.AnchorName")));
typedef NSString *NSHelpManagerContextHelpKey __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSHelpManager.ContextHelpKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAlert.Style"))) NSAlertStyle : NSUInteger;
typedef enum NSAlertStyle NSAlertStyle __attribute__((swift_name("NSAlert.Style")));
enum __attribute__((swift_name("NSAlert.Style"))) NSAlertStyle : NSUInteger {
 NSAlertStyleWarning = 0,
 NSAlertStyleInformational = 1,
 NSAlertStyleCritical = 2
};

static const NSModalResponse NSAlertFirstButtonReturn = 1000;

static const NSModalResponse NSAlertSecondButtonReturn = 1001;

static const NSModalResponse NSAlertThirdButtonReturn = 1002;

static const NSAlertStyle NSWarningAlertStyle = NSAlertStyleWarning;

static const NSAlertStyle NSInformationalAlertStyle = NSAlertStyleInformational;

static const NSAlertStyle NSCriticalAlertStyle = NSAlertStyleCritical;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSBox.TitlePosition"))) NSTitlePosition : NSUInteger;
typedef enum NSTitlePosition NSTitlePosition __attribute__((swift_name("NSBox.TitlePosition")));
enum __attribute__((swift_name("NSBox.TitlePosition"))) NSTitlePosition : NSUInteger {
 NSNoTitle = 0,
 NSAboveTop = 1,
 NSAtTop = 2,
 NSBelowTop = 3,
 NSAboveBottom = 4,
 NSAtBottom = 5,
 NSBelowBottom = 6
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSBox.BoxType"))) NSBoxType : NSUInteger;
typedef enum NSBoxType NSBoxType __attribute__((swift_name("NSBox.BoxType")));
enum __attribute__((swift_name("NSBox.BoxType"))) NSBoxType : NSUInteger {
 NSBoxPrimary = 0,
 NSBoxSeparator = 2,
 NSBoxCustom = 4
};

static const NSBoxType NSBoxSecondary = (NSBoxType)1;

static const NSBoxType NSBoxOldStyle = (NSBoxType)3;

enum __attribute__((enum_extensibility(open))) NSControlBorderShape : NSInteger;

typedef enum NSControlBorderShape NSControlBorderShape;

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSControlEvents : NSUInteger;

typedef enum NSControlEvents NSControlEvents;

enum : NSUInteger {
 NSBezelStyleToolbar = 11,
 NSBezelStyleAccessoryBarAction = 12,
 NSBezelStyleAccessoryBar = 13,
 NSBezelStylePushDisclosure = 14,
 NSBezelStyleBadge = 15,
 NSBezelStyleGlass = 16
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSButton.GradientType"))) NSGradientType : NSUInteger;
typedef enum NSGradientType NSGradientType __attribute__((swift_name("NSButton.GradientType")));
enum __attribute__((swift_name("NSButton.GradientType"))) NSGradientType : NSUInteger {
 NSGradientNone = 0,
 NSGradientConcaveWeak = 1,
 NSGradientConcaveStrong = 2,
 NSGradientConvexWeak = 3,
 NSGradientConvexStrong = 4
};

enum __attribute__((enum_extensibility(open))) NSTintProminence : NSInteger;

typedef enum NSTintProminence NSTintProminence;

enum NSTintProminence : NSInteger {
 NSTintProminenceAutomatic = 0,
 NSTintProminenceNone ,
 NSTintProminencePrimary ,
 NSTintProminenceSecondary
};

typedef NSString *NSTouchBarItemIdentifier __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSTouchBarItem.Identifier")));
typedef float NSTouchBarItemPriority __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSTouchBarItem.Priority")));
static const NSTouchBarItemPriority NSTouchBarItemPriorityHigh = 1000;

static const NSTouchBarItemPriority NSTouchBarItemPriorityNormal = 0;

static const NSTouchBarItemPriority NSTouchBarItemPriorityLow = -1000;

typedef NSString *NSTouchBarCustomizationIdentifier __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSTouchBar.CustomizationIdentifier")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPopover.Appearance"))) NSPopoverAppearance : NSInteger;
typedef enum NSPopoverAppearance NSPopoverAppearance __attribute__((swift_name("NSPopover.Appearance")));
enum __attribute__((swift_name("NSPopover.Appearance"))) NSPopoverAppearance : NSInteger {
 NSPopoverAppearanceMinimal = 0,
 NSPopoverAppearanceHUD = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPopover.Behavior"))) NSPopoverBehavior : NSInteger;
typedef enum NSPopoverBehavior NSPopoverBehavior __attribute__((swift_name("NSPopover.Behavior")));
enum __attribute__((swift_name("NSPopover.Behavior"))) NSPopoverBehavior : NSInteger {
 NSPopoverBehaviorApplicationDefined = 0,
 NSPopoverBehaviorTransient = 1,
 NSPopoverBehaviorSemitransient = 2
};

typedef NSString *NSPopoverCloseReasonValue __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPopover.CloseReason")));
typedef NSString *NSStoryboardName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSStoryboard.Name")));
typedef NSString *NSStoryboardSceneIdentifier __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSStoryboard.SceneIdentifier")));
typedef id _Nullable (^NSStoryboardControllerCreator)(NSCoder * _Nonnull __strong);

typedef NSString *NSStoryboardSegueIdentifier __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSStoryboardSegue.Identifier")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSViewController.TransitionOptions"))) NSViewControllerTransitionOptions : NSUInteger;
typedef enum NSViewControllerTransitionOptions NSViewControllerTransitionOptions __attribute__((swift_name("NSViewController.TransitionOptions")));
enum __attribute__((swift_name("NSViewController.TransitionOptions"))) NSViewControllerTransitionOptions : NSUInteger {
 NSViewControllerTransitionNone = 0,
 NSViewControllerTransitionCrossfade = 1,
 NSViewControllerTransitionSlideUp = 16,
 NSViewControllerTransitionSlideDown = 32,
 NSViewControllerTransitionSlideLeft = 64,
 NSViewControllerTransitionSlideRight = 128,
 NSViewControllerTransitionSlideForward = 320,
 NSViewControllerTransitionSlideBackward = 384,
 NSViewControllerTransitionAllowUserInteraction = 4096
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSCollectionView.DropOperation"))) NSCollectionViewDropOperation : NSInteger;
typedef enum NSCollectionViewDropOperation NSCollectionViewDropOperation __attribute__((swift_name("NSCollectionView.DropOperation")));
enum __attribute__((swift_name("NSCollectionView.DropOperation"))) NSCollectionViewDropOperation : NSInteger {
 NSCollectionViewDropOn = 0,
 NSCollectionViewDropBefore = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSCollectionViewItem.HighlightState"))) NSCollectionViewItemHighlightState : NSInteger;
typedef enum NSCollectionViewItemHighlightState NSCollectionViewItemHighlightState __attribute__((swift_name("NSCollectionViewItem.HighlightState")));
enum __attribute__((swift_name("NSCollectionViewItem.HighlightState"))) NSCollectionViewItemHighlightState : NSInteger {
 NSCollectionViewItemHighlightNone = 0,
 NSCollectionViewItemHighlightForSelection = 1,
 NSCollectionViewItemHighlightForDeselection = 2,
 NSCollectionViewItemHighlightAsDropTarget = 3
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSCollectionView.ScrollPosition"))) NSCollectionViewScrollPosition : NSUInteger;
typedef enum NSCollectionViewScrollPosition NSCollectionViewScrollPosition __attribute__((swift_name("NSCollectionView.ScrollPosition")));
enum __attribute__((swift_name("NSCollectionView.ScrollPosition"))) NSCollectionViewScrollPosition : NSUInteger {
 NSCollectionViewScrollPositionNone = 0,
 NSCollectionViewScrollPositionTop = 1 << 0,
 NSCollectionViewScrollPositionCenteredVertically = 1 << 1,
 NSCollectionViewScrollPositionBottom = 1 << 2,
 NSCollectionViewScrollPositionNearestHorizontalEdge = 1 << 9,
 NSCollectionViewScrollPositionLeft = 1 << 3,
 NSCollectionViewScrollPositionCenteredHorizontally = 1 << 4,
 NSCollectionViewScrollPositionRight = 1 << 5,
 NSCollectionViewScrollPositionLeadingEdge = 1 << 6,
 NSCollectionViewScrollPositionTrailingEdge = 1 << 7,
 NSCollectionViewScrollPositionNearestVerticalEdge = 1 << 8
};

typedef NSString *NSCollectionViewSupplementaryElementKind __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSCollectionView.SupplementaryElementKind")));
enum __attribute__((enum_extensibility(open))) NSCollectionElementCategory : NSInteger;

typedef enum NSCollectionElementCategory NSCollectionElementCategory;

enum NSCollectionElementCategory : NSInteger {
 NSCollectionElementCategoryItem,
 NSCollectionElementCategorySupplementaryView,
 NSCollectionElementCategoryDecorationView,
 NSCollectionElementCategoryInterItemGap
};

typedef NSString *NSCollectionViewDecorationElementKind __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSCollectionView.DecorationElementKind")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSCollectionView.UpdateAction"))) NSCollectionUpdateAction : NSInteger;
typedef enum NSCollectionUpdateAction NSCollectionUpdateAction __attribute__((swift_name("NSCollectionView.UpdateAction")));
enum __attribute__((swift_name("NSCollectionView.UpdateAction"))) NSCollectionUpdateAction : NSInteger {
 NSCollectionUpdateActionInsert ,
 NSCollectionUpdateActionDelete ,
 NSCollectionUpdateActionReload ,
 NSCollectionUpdateActionMove ,
 NSCollectionUpdateActionNone
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSCollectionView.ScrollDirection"))) NSCollectionViewScrollDirection : NSInteger;
typedef enum NSCollectionViewScrollDirection NSCollectionViewScrollDirection __attribute__((swift_name("NSCollectionView.ScrollDirection")));
enum __attribute__((swift_name("NSCollectionView.ScrollDirection"))) NSCollectionViewScrollDirection : NSInteger {
 NSCollectionViewScrollDirectionVertical,
 NSCollectionViewScrollDirectionHorizontal
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSDirectionalRectEdge : NSUInteger;

typedef enum NSDirectionalRectEdge NSDirectionalRectEdge;

enum NSDirectionalRectEdge : NSUInteger {
 NSDirectionalRectEdgeNone = 0,
 NSDirectionalRectEdgeTop = 1 << 0,
 NSDirectionalRectEdgeLeading = 1 << 1,
 NSDirectionalRectEdgeBottom = 1 << 2,
 NSDirectionalRectEdgeTrailing = 1 << 3,
 NSDirectionalRectEdgeAll = NSDirectionalRectEdgeTop | NSDirectionalRectEdgeLeading | NSDirectionalRectEdgeBottom | NSDirectionalRectEdgeTrailing
};

struct NSDirectionalEdgeInsets {
 CGFloat top ;
 CGFloat leading ;
 CGFloat bottom ;
 CGFloat trailing ;
};

typedef struct NSDirectionalEdgeInsets NSDirectionalEdgeInsets;

enum __attribute__((enum_extensibility(open))) NSRectAlignment : NSInteger;

typedef enum NSRectAlignment NSRectAlignment;

enum NSRectAlignment : NSInteger {
 NSRectAlignmentNone = 0,
 NSRectAlignmentTop ,
 NSRectAlignmentTopLeading ,
 NSRectAlignmentLeading ,
 NSRectAlignmentBottomLeading ,
 NSRectAlignmentBottom ,
 NSRectAlignmentBottomTrailing ,
 NSRectAlignmentTrailing ,
 NSRectAlignmentTopTrailing
};

typedef NSCollectionLayoutSection * _Nullable (^NSCollectionViewCompositionalLayoutSectionProvider)(NSInteger, id<NSCollectionLayoutEnvironment> _Nonnull __strong);

enum __attribute__((enum_extensibility(open))) NSCollectionLayoutSectionOrthogonalScrollingBehavior : NSInteger;

typedef enum NSCollectionLayoutSectionOrthogonalScrollingBehavior NSCollectionLayoutSectionOrthogonalScrollingBehavior;

enum NSCollectionLayoutSectionOrthogonalScrollingBehavior : NSInteger {
 NSCollectionLayoutSectionOrthogonalScrollingBehaviorNone ,
 NSCollectionLayoutSectionOrthogonalScrollingBehaviorContinuous ,
 NSCollectionLayoutSectionOrthogonalScrollingBehaviorContinuousGroupLeadingBoundary ,
 NSCollectionLayoutSectionOrthogonalScrollingBehaviorPaging ,
 NSCollectionLayoutSectionOrthogonalScrollingBehaviorGroupPaging ,
 NSCollectionLayoutSectionOrthogonalScrollingBehaviorGroupPagingCentered
};

typedef void (^NSCollectionLayoutSectionVisibleItemsInvalidationHandler)(NSArray<id<NSCollectionLayoutVisibleItem>> * _Nonnull __strong, NSPoint, id<NSCollectionLayoutEnvironment> _Nonnull __strong);

typedef NSArray<NSCollectionLayoutGroupCustomItem *> * _Nonnull (^NSCollectionLayoutGroupCustomItemProvider)(id<NSCollectionLayoutEnvironment> _Nonnull __strong);

typedef NSString *NSCollectionViewTransitionLayoutAnimatedKey __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSCollectionViewTransitionLayout.AnimatedKey")));
typedef NSCollectionViewItem * _Nullable (^NSCollectionViewDiffableDataSourceItemProvider)(NSCollectionView * _Nonnull __strong, NSIndexPath * _Nonnull __strong, id _Nonnull __strong);

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSHorizontalDirections : NSUInteger;

typedef enum NSHorizontalDirections NSHorizontalDirections;

enum NSHorizontalDirections : NSUInteger {
 NSHorizontalDirectionsLeft = (1 << 0),
 NSHorizontalDirectionsRight = (1 << 1),
 NSHorizontalDirectionsAll = (NSHorizontalDirectionsLeft | NSHorizontalDirectionsRight)
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSVerticalDirections : NSUInteger;

typedef enum NSVerticalDirections NSVerticalDirections;

enum NSVerticalDirections : NSUInteger {
 NSVerticalDirectionsUp = (1 << 0),
 NSVerticalDirectionsDown = (1 << 1),
 NSVerticalDirectionsAll = (NSVerticalDirectionsUp | NSVerticalDirectionsDown)
};

static const NSAppKitVersion NSAppKitVersionNumberWithDockTilePlugInSupport = 1001.;

typedef uint32_t NSFontSymbolicTraits;

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSFontDescriptor.SymbolicTraits"))) NSFontDescriptorSymbolicTraits : uint32_t;
typedef enum NSFontDescriptorSymbolicTraits NSFontDescriptorSymbolicTraits __attribute__((swift_name("NSFontDescriptor.SymbolicTraits")));
enum __attribute__((swift_name("NSFontDescriptor.SymbolicTraits"))) NSFontDescriptorSymbolicTraits : uint32_t {
 NSFontDescriptorTraitItalic = 1U << 0,
 NSFontDescriptorTraitBold = 1U << 1,
 NSFontDescriptorTraitExpanded = 1U << 5,
 NSFontDescriptorTraitCondensed = 1U << 6,
 NSFontDescriptorTraitMonoSpace = 1U << 10,
 NSFontDescriptorTraitVertical = 1U << 11,
 NSFontDescriptorTraitUIOptimized = 1U << 12,
 NSFontDescriptorTraitTightLeading = 1U << 15,
 NSFontDescriptorTraitLooseLeading = 1U << 16,
 NSFontDescriptorTraitEmphasized = NSFontDescriptorTraitBold,
 NSFontDescriptorClassMask = 4026531840U,
 NSFontDescriptorClassUnknown = 0U << 28,
 NSFontDescriptorClassOldStyleSerifs = 1U << 28,
 NSFontDescriptorClassTransitionalSerifs = 2U << 28,
 NSFontDescriptorClassModernSerifs = 3U << 28,
 NSFontDescriptorClassClarendonSerifs = 4U << 28,
 NSFontDescriptorClassSlabSerifs = 5U << 28,
 NSFontDescriptorClassFreeformSerifs = 7U << 28,
 NSFontDescriptorClassSansSerif = 8U << 28,
 NSFontDescriptorClassOrnamentals = 9U << 28,
 NSFontDescriptorClassScripts = 10U << 28,
 NSFontDescriptorClassSymbolic = 12U << 28
};

typedef NSString *NSFontDescriptorAttributeName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSFontDescriptor.AttributeName")));
typedef NSString *NSFontDescriptorTraitKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFontDescriptor.TraitKey")));
typedef NSString *NSFontDescriptorVariationKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFontDescriptor.VariationKey")));
typedef NSString *NSFontDescriptorFeatureKey __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSFontDescriptor.FeatureKey")));
typedef CGFloat NSFontWidth __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSFont.Width")));
typedef NSString *NSFontDescriptorSystemDesign __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFontDescriptor.SystemDesign")));
typedef NSString *NSFontTextStyle __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFont.TextStyle")));
typedef NSString *NSFontTextStyleOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFont.TextStyleOptionKey")));
typedef uint32_t NSFontFamilyClass;

enum {
 NSFontUnknownClass = 0 << 28,
 NSFontOldStyleSerifsClass = 1 << 28,
 NSFontTransitionalSerifsClass = 2 << 28,
 NSFontModernSerifsClass = 3 << 28,
 NSFontClarendonSerifsClass = 4 << 28,
 NSFontSlabSerifsClass = 5 << 28,
 NSFontFreeformSerifsClass = 7 << 28,
 NSFontSansSerifClass = 8 << 28,
 NSFontOrnamentalsClass = 9 << 28,
 NSFontScriptsClass = 10 << 28,
 NSFontSymbolicClass = 12 << 28
};

enum {
 NSFontFamilyClassMask = 4026531840U
};

enum {
 NSFontItalicTrait = (1 << 0),
 NSFontBoldTrait = (1 << 1),
 NSFontExpandedTrait = (1 << 5),
 NSFontCondensedTrait = (1 << 6),
 NSFontMonoSpaceTrait = (1 << 10),
 NSFontVerticalTrait = (1 << 11),
 NSFontUIOptimizedTrait = (1 << 12)
};

typedef unsigned int NSGlyph;

enum {
 NSControlGlyph = 16777215,
 NSNullGlyph = 0
};

enum __attribute__((enum_extensibility(open))) NSFontRenderingMode : NSUInteger;

typedef enum NSFontRenderingMode NSFontRenderingMode;

enum NSFontRenderingMode : NSUInteger {
 NSFontDefaultRenderingMode = 0,
 NSFontAntialiasedRenderingMode = 1,
 NSFontIntegerAdvancementsRenderingMode = 2,
 NSFontAntialiasedIntegerAdvancementsRenderingMode = 3
};

enum __attribute__((enum_extensibility(open))) NSMultibyteGlyphPacking : NSUInteger;

typedef enum NSMultibyteGlyphPacking NSMultibyteGlyphPacking;

enum NSMultibyteGlyphPacking : NSUInteger {
 NSNativeShortGlyphPacking = 5
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSFontAssetRequest.Options"))) NSFontAssetRequestOptions : NSUInteger;
typedef enum NSFontAssetRequestOptions NSFontAssetRequestOptions __attribute__((swift_name("NSFontAssetRequest.Options")));
enum __attribute__((swift_name("NSFontAssetRequest.Options"))) NSFontAssetRequestOptions : NSUInteger {
 NSFontAssetRequestOptionUsesStandardUI = 1 << 0
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSFontCollection.Visibility"))) NSFontCollectionVisibility : NSUInteger;
typedef enum NSFontCollectionVisibility NSFontCollectionVisibility __attribute__((swift_name("NSFontCollection.Visibility")));
enum __attribute__((swift_name("NSFontCollection.Visibility"))) NSFontCollectionVisibility : NSUInteger {
 NSFontCollectionVisibilityProcess = (1UL << 0),
 NSFontCollectionVisibilityUser = (1UL << 1),
 NSFontCollectionVisibilityComputer = (1UL << 2)
};

typedef NSString *NSFontCollectionMatchingOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFontCollection.MatchingOptionKey")));
typedef NSString *NSFontCollectionName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSFontCollection.Name")));
typedef NSString *NSFontCollectionUserInfoKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFontCollection.UserInfoKey")));
typedef NSString *NSFontCollectionActionTypeKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSFontCollection.ActionTypeKey")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFontTraitMask : NSUInteger;

typedef enum NSFontTraitMask NSFontTraitMask;

enum NSFontTraitMask : NSUInteger {
 NSItalicFontMask = 1,
 NSBoldFontMask = 2,
 NSUnboldFontMask = 4,
 NSNonStandardCharacterSetFontMask = 8,
 NSNarrowFontMask = 16,
 NSExpandedFontMask = 32,
 NSCondensedFontMask = 64,
 NSSmallCapsFontMask = 128,
 NSPosterFontMask = 256,
 NSCompressedFontMask = 512,
 NSFixedPitchFontMask = 1024,
 NSUnitalicFontMask = 16777216
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSFontCollectionOptions : NSUInteger;

typedef enum NSFontCollectionOptions NSFontCollectionOptions;

enum NSFontCollectionOptions : NSUInteger {
 NSFontCollectionApplicationOnlyMask = 1 << 0
};

enum __attribute__((enum_extensibility(open))) NSFontAction : NSUInteger;

typedef enum NSFontAction NSFontAction;

enum NSFontAction : NSUInteger {
 NSNoFontChangeAction = 0,
 NSViaPanelFontAction = 1,
 NSAddTraitFontAction = 2,
 NSSizeUpFontAction = 3,
 NSSizeDownFontAction = 4,
 NSHeavierFontAction = 5,
 NSLighterFontAction = 6,
 NSRemoveTraitFontAction = 7
};

static const NSAppKitVersion NSAppKitVersionNumberWithCustomSheetPosition = 686.;

static const NSAppKitVersion NSAppKitVersionNumberWithDeferredWindowDisplaySupport = 1019.;

static const NSModalResponse NSModalResponseOK = 1;

static const NSModalResponse NSModalResponseCancel = 0;

enum {
 NSDisplayWindowRunLoopOrdering = 600000,
 NSResetCursorRectsRunLoopOrdering = 700000
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.SharingType"))) NSWindowSharingType : NSUInteger;
typedef enum NSWindowSharingType NSWindowSharingType __attribute__((swift_name("NSWindow.SharingType")));
enum __attribute__((swift_name("NSWindow.SharingType"))) NSWindowSharingType : NSUInteger {
 NSWindowSharingNone = 0,
 NSWindowSharingReadOnly = 1
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.CollectionBehavior"))) NSWindowCollectionBehavior : NSUInteger;
typedef enum NSWindowCollectionBehavior NSWindowCollectionBehavior __attribute__((swift_name("NSWindow.CollectionBehavior")));
enum __attribute__((swift_name("NSWindow.CollectionBehavior"))) NSWindowCollectionBehavior : NSUInteger {
 NSWindowCollectionBehaviorDefault = 0,
 NSWindowCollectionBehaviorCanJoinAllSpaces = 1 << 0,
 NSWindowCollectionBehaviorMoveToActiveSpace = 1 << 1,
 NSWindowCollectionBehaviorManaged = 1 << 2,
 NSWindowCollectionBehaviorTransient = 1 << 3,
 NSWindowCollectionBehaviorStationary = 1 << 4,
 NSWindowCollectionBehaviorParticipatesInCycle = 1 << 5,
 NSWindowCollectionBehaviorIgnoresCycle = 1 << 6,
 NSWindowCollectionBehaviorFullScreenPrimary = 1 << 7,
 NSWindowCollectionBehaviorFullScreenAuxiliary = 1 << 8,
 NSWindowCollectionBehaviorFullScreenNone = 1 << 9,
 NSWindowCollectionBehaviorFullScreenAllowsTiling = 1 << 11,
 NSWindowCollectionBehaviorFullScreenDisallowsTiling = 1 << 12,
 NSWindowCollectionBehaviorPrimary = 1 << 16,
 NSWindowCollectionBehaviorAuxiliary = 1 << 17,
 NSWindowCollectionBehaviorCanJoinAllApplications = 1 << 18
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.AnimationBehavior"))) NSWindowAnimationBehavior : NSInteger;
typedef enum NSWindowAnimationBehavior NSWindowAnimationBehavior __attribute__((swift_name("NSWindow.AnimationBehavior")));
enum __attribute__((swift_name("NSWindow.AnimationBehavior"))) NSWindowAnimationBehavior : NSInteger {
 NSWindowAnimationBehaviorDefault = 0,
 NSWindowAnimationBehaviorNone = 2,
 NSWindowAnimationBehaviorDocumentWindow = 3,
 NSWindowAnimationBehaviorUtilityWindow = 4,
 NSWindowAnimationBehaviorAlertPanel = 5
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.NumberListOptions"))) NSWindowNumberListOptions : NSUInteger;
typedef enum NSWindowNumberListOptions NSWindowNumberListOptions __attribute__((swift_name("NSWindow.NumberListOptions")));
enum __attribute__((swift_name("NSWindow.NumberListOptions"))) NSWindowNumberListOptions : NSUInteger {
 NSWindowNumberListAllApplications = 1 << 0,
 NSWindowNumberListAllSpaces = 1 << 4
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.OcclusionState"))) NSWindowOcclusionState : NSUInteger;
typedef enum NSWindowOcclusionState NSWindowOcclusionState __attribute__((swift_name("NSWindow.OcclusionState")));
enum __attribute__((swift_name("NSWindow.OcclusionState"))) NSWindowOcclusionState : NSUInteger {
 NSWindowOcclusionStateVisible = 1UL << 1
};

typedef NSInteger NSWindowLevel __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSWindow.Level")));
static const NSWindowLevel NSNormalWindowLevel = ((CGWindowLevel)0);

static const NSWindowLevel NSFloatingWindowLevel = ((CGWindowLevel)3);

static const NSWindowLevel NSSubmenuWindowLevel = ((CGWindowLevel)3);

static const NSWindowLevel NSTornOffMenuWindowLevel = ((CGWindowLevel)3);

static const NSWindowLevel NSMainMenuWindowLevel = ((CGWindowLevel)24);

static const NSWindowLevel NSStatusWindowLevel = ((CGWindowLevel)25);

static const NSWindowLevel NSModalPanelWindowLevel = ((CGWindowLevel)8);

static const NSWindowLevel NSPopUpMenuWindowLevel = ((CGWindowLevel)101);

static const NSWindowLevel NSScreenSaverWindowLevel = ((CGWindowLevel)1000);

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.SelectionDirection"))) NSSelectionDirection : NSUInteger;
typedef enum NSSelectionDirection NSSelectionDirection __attribute__((swift_name("NSWindow.SelectionDirection")));
enum __attribute__((swift_name("NSWindow.SelectionDirection"))) NSSelectionDirection : NSUInteger {
 NSDirectSelection = 0,
 NSSelectingNext ,
 NSSelectingPrevious
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.ButtonType"))) NSWindowButton : NSUInteger;
typedef enum NSWindowButton NSWindowButton __attribute__((swift_name("NSWindow.ButtonType")));
enum __attribute__((swift_name("NSWindow.ButtonType"))) NSWindowButton : NSUInteger {
 NSWindowCloseButton ,
 NSWindowMiniaturizeButton ,
 NSWindowZoomButton ,
 NSWindowToolbarButton ,
 NSWindowDocumentIconButton ,
 NSWindowDocumentVersionsButton = 6
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.TitleVisibility"))) NSWindowTitleVisibility : NSInteger;
typedef enum NSWindowTitleVisibility NSWindowTitleVisibility __attribute__((swift_name("NSWindow.TitleVisibility")));
enum __attribute__((swift_name("NSWindow.TitleVisibility"))) NSWindowTitleVisibility : NSInteger {
 NSWindowTitleVisible = 0,
 NSWindowTitleHidden = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.ToolbarStyle"))) NSWindowToolbarStyle : NSInteger;
typedef enum NSWindowToolbarStyle NSWindowToolbarStyle __attribute__((swift_name("NSWindow.ToolbarStyle")));
enum __attribute__((swift_name("NSWindow.ToolbarStyle"))) NSWindowToolbarStyle : NSInteger {
 NSWindowToolbarStyleAutomatic ,
 NSWindowToolbarStyleExpanded ,
 NSWindowToolbarStylePreference ,
 NSWindowToolbarStyleUnified ,
 NSWindowToolbarStyleUnifiedCompact
};

static const NSTimeInterval NSEventDurationForever = 1.7976931348623157E+308;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.UserTabbingPreference"))) NSWindowUserTabbingPreference : NSInteger;
typedef enum NSWindowUserTabbingPreference NSWindowUserTabbingPreference __attribute__((swift_name("NSWindow.UserTabbingPreference")));
enum __attribute__((swift_name("NSWindow.UserTabbingPreference"))) NSWindowUserTabbingPreference : NSInteger {
 NSWindowUserTabbingPreferenceManual ,
 NSWindowUserTabbingPreferenceAlways ,
 NSWindowUserTabbingPreferenceInFullScreen
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.TabbingMode"))) NSWindowTabbingMode : NSInteger;
typedef enum NSWindowTabbingMode NSWindowTabbingMode __attribute__((swift_name("NSWindow.TabbingMode")));
enum __attribute__((swift_name("NSWindow.TabbingMode"))) NSWindowTabbingMode : NSInteger {
 NSWindowTabbingModeAutomatic ,
 NSWindowTabbingModePreferred ,
 NSWindowTabbingModeDisallowed
};

enum __attribute__((enum_extensibility(open))) NSTitlebarSeparatorStyle : NSInteger;

typedef enum NSTitlebarSeparatorStyle NSTitlebarSeparatorStyle;

enum NSTitlebarSeparatorStyle : NSInteger {
 NSTitlebarSeparatorStyleAutomatic ,
 NSTitlebarSeparatorStyleNone ,
 NSTitlebarSeparatorStyleLine ,
 NSTitlebarSeparatorStyleShadow
};

typedef NSString *NSWindowFrameAutosaveName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSWindow.FrameAutosaveName")));
typedef NSString *NSWindowPersistableFrameDescriptor __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSWindow.PersistableFrameDescriptor")));
typedef NSString *NSWindowTabbingIdentifier __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSWindow.TabbingIdentifier")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSWindow.BackingLocation"))) NSWindowBackingLocation : NSUInteger;
typedef enum NSWindowBackingLocation NSWindowBackingLocation __attribute__((swift_name("NSWindow.BackingLocation")));
enum __attribute__((swift_name("NSWindow.BackingLocation"))) NSWindowBackingLocation : NSUInteger {
 NSWindowBackingLocationDefault = 0,
 NSWindowBackingLocationVideoMemory = 1,
 NSWindowBackingLocationMainMemory = 2
};

static const NSWindowButton NSWindowFullScreenButton = (NSWindowButton)7;

static const NSWindowLevel NSDockWindowLevel = ((CGWindowLevel)20);

static const NSWindowSharingType NSWindowSharingReadWrite __attribute__((swift_name("NSWindowSharingType.readWrite"))) = (NSWindowSharingType)2;

enum {
 NSAlertDefaultReturn = 1,
 NSAlertAlternateReturn = 0,
 NSAlertOtherReturn = -1,
 NSAlertErrorReturn = -2
};

enum {
 NSOKButton = NSModalResponseOK,
 NSCancelButton = NSModalResponseCancel
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSFontPanel.ModeMask"))) NSFontPanelModeMask : NSUInteger;
typedef enum NSFontPanelModeMask NSFontPanelModeMask __attribute__((swift_name("NSFontPanel.ModeMask")));
enum __attribute__((swift_name("NSFontPanel.ModeMask"))) NSFontPanelModeMask : NSUInteger {
 NSFontPanelModeMaskFace = 1 << 0,
 NSFontPanelModeMaskSize = 1 << 1,
 NSFontPanelModeMaskCollection = 1 << 2,
 NSFontPanelModeMaskUnderlineEffect = 1 << 8,
 NSFontPanelModeMaskStrikethroughEffect = 1 << 9,
 NSFontPanelModeMaskTextColorEffect = 1 << 10,
 NSFontPanelModeMaskDocumentColorEffect = 1 << 11,
 NSFontPanelModeMaskShadowEffect = 1 << 12,
 NSFontPanelModeMaskAllEffects = 1048320,
 NSFontPanelModesMaskStandardModes = 65535,
 NSFontPanelModesMaskAllModes = 4294967295U
};

enum {
 NSFontPanelFaceModeMask = 1 << 0,
 NSFontPanelSizeModeMask = 1 << 1,
 NSFontPanelCollectionModeMask = 1 << 2,
 NSFontPanelUnderlineEffectModeMask = 1 << 8,
 NSFontPanelStrikethroughEffectModeMask = 1 << 9,
 NSFontPanelTextColorEffectModeMask = 1 << 10,
 NSFontPanelDocumentColorEffectModeMask = 1 << 11,
 NSFontPanelShadowEffectModeMask = 1 << 12,
 NSFontPanelAllEffectsModeMask = 1048320,
 NSFontPanelStandardModesMask = 65535,
 NSFontPanelAllModesMask = 4294967295U
};

enum {
 NSFPPreviewButton = 131,
 NSFPRevertButton = 130,
 NSFPSetButton = 132,
 NSFPPreviewField = 128,
 NSFPSizeField = 129,
 NSFPSizeTitle = 133,
 NSFPCurrentField = 134
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSMatrix.Mode"))) NSMatrixMode : NSUInteger;
typedef enum NSMatrixMode NSMatrixMode __attribute__((swift_name("NSMatrix.Mode")));
enum __attribute__((swift_name("NSMatrix.Mode"))) NSMatrixMode : NSUInteger {
 NSRadioModeMatrix = 0,
 NSHighlightModeMatrix = 1,
 NSListModeMatrix = 2,
 NSTrackModeMatrix = 3
};

enum __attribute__((enum_extensibility(open))) NSGlassEffectViewStyle : NSInteger;

typedef enum NSGlassEffectViewStyle NSGlassEffectViewStyle;

enum __attribute__((swift_name("NSGlassEffectView.Style"))) NSGlassEffectViewStyle : NSInteger {
 NSGlassEffectViewStyleRegular ,
 NSGlassEffectViewStyleClear
};

enum __attribute__((enum_extensibility(open))) NSMenuItemBadgeType : NSInteger;

typedef enum NSMenuItemBadgeType NSMenuItemBadgeType;

enum __attribute__((swift_name("NSMenuItemBadge.BadgeType"))) NSMenuItemBadgeType : NSInteger {
 NSMenuItemBadgeTypeNone = 0,
 NSMenuItemBadgeTypeUpdates ,
 NSMenuItemBadgeTypeNewItems ,
 NSMenuItemBadgeTypeAlerts
};

typedef NSString *NSImageHintKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSImageRep.HintKey")));
enum {
 NSImageRepMatchesDevice = 0
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSImage.LayoutDirection"))) NSImageLayoutDirection : NSInteger;
typedef enum NSImageLayoutDirection NSImageLayoutDirection __attribute__((swift_name("NSImage.LayoutDirection")));
enum __attribute__((swift_name("NSImage.LayoutDirection"))) NSImageLayoutDirection : NSInteger {
 NSImageLayoutDirectionUnspecified = -1,
 NSImageLayoutDirectionLeftToRight = 2,
 NSImageLayoutDirectionRightToLeft = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSBitmapImageRep.TIFFCompression"))) NSTIFFCompression : NSUInteger;
typedef enum NSTIFFCompression NSTIFFCompression __attribute__((swift_name("NSBitmapImageRep.TIFFCompression")));
enum __attribute__((swift_name("NSBitmapImageRep.TIFFCompression"))) NSTIFFCompression : NSUInteger {
 NSTIFFCompressionNone = 1,
 NSTIFFCompressionCCITTFAX3 = 3,
 NSTIFFCompressionCCITTFAX4 = 4,
 NSTIFFCompressionLZW = 5,
 NSTIFFCompressionJPEG = 6,
 NSTIFFCompressionNEXT = 32766,
 NSTIFFCompressionPackBits = 32773,
 NSTIFFCompressionOldJPEG = 32865
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSBitmapImageRep.FileType"))) NSBitmapImageFileType : NSUInteger;
typedef enum NSBitmapImageFileType NSBitmapImageFileType __attribute__((swift_name("NSBitmapImageRep.FileType")));
enum __attribute__((swift_name("NSBitmapImageRep.FileType"))) NSBitmapImageFileType : NSUInteger {
 NSBitmapImageFileTypeTIFF ,
 NSBitmapImageFileTypeBMP ,
 NSBitmapImageFileTypeGIF ,
 NSBitmapImageFileTypeJPEG ,
 NSBitmapImageFileTypePNG ,
 NSBitmapImageFileTypeJPEG2000
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSBitmapImageRep.LoadStatus"))) NSImageRepLoadStatus : NSInteger;
typedef enum NSImageRepLoadStatus NSImageRepLoadStatus __attribute__((swift_name("NSBitmapImageRep.LoadStatus")));
enum __attribute__((swift_name("NSBitmapImageRep.LoadStatus"))) NSImageRepLoadStatus : NSInteger {
 NSImageRepLoadStatusUnknownType = -1,
 NSImageRepLoadStatusReadingHeader = -2,
 NSImageRepLoadStatusWillNeedAllData = -3,
 NSImageRepLoadStatusInvalidData = -4,
 NSImageRepLoadStatusUnexpectedEOF = -5,
 NSImageRepLoadStatusCompleted = -6
};

enum : NSUInteger {
 NSBitmapFormatSixteenBitLittleEndian = 256,
 NSBitmapFormatThirtyTwoBitLittleEndian = 512,
 NSBitmapFormatSixteenBitBigEndian = 1024,
 NSBitmapFormatThirtyTwoBitBigEndian = 2048
};

typedef NSString *NSBitmapImageRepPropertyKey __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSBitmapImageRep.PropertyKey")));
static const NSBitmapImageFileType NSTIFFFileType = NSBitmapImageFileTypeTIFF;

static const NSBitmapImageFileType NSBMPFileType = NSBitmapImageFileTypeBMP;

static const NSBitmapImageFileType NSGIFFileType = NSBitmapImageFileTypeGIF;

static const NSBitmapImageFileType NSJPEGFileType = NSBitmapImageFileTypeJPEG;

static const NSBitmapImageFileType NSPNGFileType = NSBitmapImageFileTypePNG;

static const NSBitmapImageFileType NSJPEG2000FileType = NSBitmapImageFileTypeJPEG2000;

static const NSAppKitVersion NSAppKitVersionNumberWithContinuousScrollingBrowser = 680.;

static const NSAppKitVersion NSAppKitVersionNumberWithColumnResizingBrowser = 685.;

typedef NSString *NSBrowserColumnsAutosaveName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSBrowser.ColumnsAutosaveName")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSBrowser.ColumnResizingType"))) NSBrowserColumnResizingType : NSUInteger;
typedef enum NSBrowserColumnResizingType NSBrowserColumnResizingType __attribute__((swift_name("NSBrowser.ColumnResizingType")));
enum __attribute__((swift_name("NSBrowser.ColumnResizingType"))) NSBrowserColumnResizingType : NSUInteger {
 NSBrowserNoColumnResizing = 0,
 NSBrowserAutoColumnResizing = 1,
 NSBrowserUserColumnResizing = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSBrowser.DropOperation"))) NSBrowserDropOperation : NSUInteger;
typedef enum NSBrowserDropOperation NSBrowserDropOperation __attribute__((swift_name("NSBrowser.DropOperation")));
enum __attribute__((swift_name("NSBrowser.DropOperation"))) NSBrowserDropOperation : NSUInteger {
 NSBrowserDropOn ,
 NSBrowserDropAbove
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSColorPanel.Mode"))) NSColorPanelMode : NSInteger;
typedef enum NSColorPanelMode NSColorPanelMode __attribute__((swift_name("NSColorPanel.Mode")));
enum __attribute__((swift_name("NSColorPanel.Mode"))) NSColorPanelMode : NSInteger {
 NSColorPanelModeNone = -1,
 NSColorPanelModeGray = 0,
 NSColorPanelModeRGB = 1,
 NSColorPanelModeCMYK = 2,
 NSColorPanelModeHSB = 3,
 NSColorPanelModeCustomPalette = 4,
 NSColorPanelModeColorList = 5,
 NSColorPanelModeWheel = 6,
 NSColorPanelModeCrayon = 7
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSColorPanel.Options"))) NSColorPanelOptions : NSUInteger;
typedef enum NSColorPanelOptions NSColorPanelOptions __attribute__((swift_name("NSColorPanel.Options")));
enum __attribute__((swift_name("NSColorPanel.Options"))) NSColorPanelOptions : NSUInteger {
 NSColorPanelGrayModeMask = 1,
 NSColorPanelRGBModeMask = 2,
 NSColorPanelCMYKModeMask = 4,
 NSColorPanelHSBModeMask = 8,
 NSColorPanelCustomPaletteModeMask = 16,
 NSColorPanelColorListModeMask = 32,
 NSColorPanelWheelModeMask = 64,
 NSColorPanelCrayonModeMask = 128,
 NSColorPanelAllModesMask = 65535
};

static const NSColorPanelMode NSNoModeColorPanel = NSColorPanelModeNone;

static const NSColorPanelMode NSGrayModeColorPanel = NSColorPanelModeGray;

static const NSColorPanelMode NSRGBModeColorPanel = NSColorPanelModeRGB;

static const NSColorPanelMode NSCMYKModeColorPanel = NSColorPanelModeCMYK;

static const NSColorPanelMode NSHSBModeColorPanel = NSColorPanelModeHSB;

static const NSColorPanelMode NSCustomPaletteModeColorPanel = NSColorPanelModeCustomPalette;

static const NSColorPanelMode NSColorListModeColorPanel = NSColorPanelModeColorList;

static const NSColorPanelMode NSWheelModeColorPanel = NSColorPanelModeWheel;

static const NSColorPanelMode NSCrayonModeColorPanel = NSColorPanelModeCrayon;

enum __attribute__((enum_extensibility(open))) NSColorWellStyle : NSInteger;

typedef enum NSColorWellStyle NSColorWellStyle;

enum __attribute__((swift_name("NSColorWell.Style"))) NSColorWellStyle : NSInteger {
 NSColorWellStyleDefault = 0,
 NSColorWellStyleMinimal ,
 NSColorWellStyleExpanded
};

enum __attribute__((enum_extensibility(closed))) NSCursorFrameResizePosition : NSUInteger;

typedef enum NSCursorFrameResizePosition NSCursorFrameResizePosition;

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSCursorFrameResizeDirections : NSUInteger;

typedef enum NSCursorFrameResizeDirections NSCursorFrameResizeDirections;

enum NSCursorFrameResizeDirections : NSUInteger {
 NSCursorFrameResizeDirectionsInward = (1 << 0),
 NSCursorFrameResizeDirectionsOutward = (1 << 1),
 NSCursorFrameResizeDirectionsAll = (NSCursorFrameResizeDirectionsInward | NSCursorFrameResizeDirectionsOutward)
};

static const NSAppKitVersion NSAppKitVersionNumberWithCursorSizeSupport = 682.;

typedef NSString *NSDraggingImageComponentKey __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSDraggingItem.ImageComponentKey")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSGradient.DrawingOptions"))) NSGradientDrawingOptions : NSUInteger;
typedef enum NSGradientDrawingOptions NSGradientDrawingOptions __attribute__((swift_name("NSGradient.DrawingOptions")));
enum __attribute__((swift_name("NSGradient.DrawingOptions"))) NSGradientDrawingOptions : NSUInteger {
 NSGradientDrawsBeforeStartingLocation = (1 << 0),
 NSGradientDrawsAfterEndingLocation = (1 << 1)
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSGestureRecognizer.State"))) NSGestureRecognizerState : NSInteger;
typedef enum NSGestureRecognizerState NSGestureRecognizerState __attribute__((swift_name("NSGestureRecognizer.State")));
enum __attribute__((swift_name("NSGestureRecognizer.State"))) NSGestureRecognizerState : NSInteger {
 NSGestureRecognizerStatePossible ,
 NSGestureRecognizerStateBegan ,
 NSGestureRecognizerStateChanged ,
 NSGestureRecognizerStateEnded ,
 NSGestureRecognizerStateCancelled ,
 NSGestureRecognizerStateFailed ,
 NSGestureRecognizerStateRecognized = NSGestureRecognizerStateEnded
};

typedef float NSLayoutPriority __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSLayoutConstraint.Priority")));
static const NSLayoutPriority NSLayoutPriorityRequired = 1000;

static const NSLayoutPriority NSLayoutPriorityDefaultHigh = 750;

static const NSLayoutPriority NSLayoutPriorityDragThatCanResizeWindow = 510;

static const NSLayoutPriority NSLayoutPriorityWindowSizeStayPut = 500;

static const NSLayoutPriority NSLayoutPriorityDragThatCannotResizeWindow = 490;

static const NSLayoutPriority NSLayoutPriorityDefaultLow = 250;

static const NSLayoutPriority NSLayoutPriorityFittingSizeCompression = 50;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutConstraint.Orientation"))) NSLayoutConstraintOrientation : NSInteger;
typedef enum NSLayoutConstraintOrientation NSLayoutConstraintOrientation __attribute__((swift_name("NSLayoutConstraint.Orientation")));
enum __attribute__((swift_name("NSLayoutConstraint.Orientation"))) NSLayoutConstraintOrientation : NSInteger {
 NSLayoutConstraintOrientationHorizontal = 0,
 NSLayoutConstraintOrientationVertical = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutConstraint.Relation"))) NSLayoutRelation : NSInteger;
typedef enum NSLayoutRelation NSLayoutRelation __attribute__((swift_name("NSLayoutConstraint.Relation")));
enum __attribute__((swift_name("NSLayoutConstraint.Relation"))) NSLayoutRelation : NSInteger {
 NSLayoutRelationLessThanOrEqual = -1,
 NSLayoutRelationEqual = 0,
 NSLayoutRelationGreaterThanOrEqual = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutConstraint.Attribute"))) NSLayoutAttribute : NSInteger;
typedef enum NSLayoutAttribute NSLayoutAttribute __attribute__((swift_name("NSLayoutConstraint.Attribute")));
enum __attribute__((swift_name("NSLayoutConstraint.Attribute"))) NSLayoutAttribute : NSInteger {
 NSLayoutAttributeLeft = 1,
 NSLayoutAttributeRight ,
 NSLayoutAttributeTop ,
 NSLayoutAttributeBottom ,
 NSLayoutAttributeLeading ,
 NSLayoutAttributeTrailing ,
 NSLayoutAttributeWidth ,
 NSLayoutAttributeHeight ,
 NSLayoutAttributeCenterX ,
 NSLayoutAttributeCenterY ,
 NSLayoutAttributeLastBaseline ,
 NSLayoutAttributeBaseline = NSLayoutAttributeLastBaseline,
 NSLayoutAttributeFirstBaseline ,
 NSLayoutAttributeNotAnAttribute = 0
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutConstraint.FormatOptions"))) NSLayoutFormatOptions : NSUInteger;
typedef enum NSLayoutFormatOptions NSLayoutFormatOptions __attribute__((swift_name("NSLayoutConstraint.FormatOptions")));
enum __attribute__((swift_name("NSLayoutConstraint.FormatOptions"))) NSLayoutFormatOptions : NSUInteger {
 NSLayoutFormatAlignAllLeft = (1 << NSLayoutAttributeLeft),
 NSLayoutFormatAlignAllRight = (1 << NSLayoutAttributeRight),
 NSLayoutFormatAlignAllTop = (1 << NSLayoutAttributeTop),
 NSLayoutFormatAlignAllBottom = (1 << NSLayoutAttributeBottom),
 NSLayoutFormatAlignAllLeading = (1 << NSLayoutAttributeLeading),
 NSLayoutFormatAlignAllTrailing = (1 << NSLayoutAttributeTrailing),
 NSLayoutFormatAlignAllCenterX = (1 << NSLayoutAttributeCenterX),
 NSLayoutFormatAlignAllCenterY = (1 << NSLayoutAttributeCenterY),
 NSLayoutFormatAlignAllLastBaseline = (1 << NSLayoutAttributeLastBaseline),
 NSLayoutFormatAlignAllFirstBaseline = (1 << NSLayoutAttributeFirstBaseline),
 NSLayoutFormatAlignAllBaseline = NSLayoutFormatAlignAllLastBaseline,
 NSLayoutFormatAlignmentMask = 65535,
 NSLayoutFormatDirectionLeadingToTrailing = 0 << 16,
 NSLayoutFormatDirectionLeftToRight = 1 << 16,
 NSLayoutFormatDirectionRightToLeft = 2 << 16,
 NSLayoutFormatDirectionMask = 3 << 16
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSImage.LoadStatus"))) NSImageLoadStatus : NSUInteger;
typedef enum NSImageLoadStatus NSImageLoadStatus __attribute__((swift_name("NSImage.LoadStatus")));
enum __attribute__((swift_name("NSImage.LoadStatus"))) NSImageLoadStatus : NSUInteger {
 NSImageLoadStatusCompleted ,
 NSImageLoadStatusCancelled ,
 NSImageLoadStatusInvalidData ,
 NSImageLoadStatusUnexpectedEOF ,
 NSImageLoadStatusReadError
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSImage.CacheMode"))) NSImageCacheMode : NSUInteger;
typedef enum NSImageCacheMode NSImageCacheMode __attribute__((swift_name("NSImage.CacheMode")));
enum __attribute__((swift_name("NSImage.CacheMode"))) NSImageCacheMode : NSUInteger {
 NSImageCacheDefault ,
 NSImageCacheAlways ,
 NSImageCacheBySize ,
 NSImageCacheNever
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSImage.ResizingMode"))) NSImageResizingMode : NSInteger;
typedef enum NSImageResizingMode NSImageResizingMode __attribute__((swift_name("NSImage.ResizingMode")));
enum __attribute__((swift_name("NSImage.ResizingMode"))) NSImageResizingMode : NSInteger {
#if TARGET_ABI_USES_IOS_VALUES
 NSImageResizingModeTile = 0,
 NSImageResizingModeStretch = 1
#else
 NSImageResizingModeStretch = 0,
 NSImageResizingModeTile = 1
#endif
};

enum __attribute__((enum_extensibility(open))) NSImageSymbolScale : NSInteger;

typedef enum NSImageSymbolScale NSImageSymbolScale;

enum __attribute__((enum_extensibility(open))) NSImageSymbolVariableValueMode : NSInteger;

typedef enum NSImageSymbolVariableValueMode NSImageSymbolVariableValueMode;

enum __attribute__((enum_extensibility(open))) NSImageSymbolColorRenderingMode : NSInteger;

typedef enum NSImageSymbolColorRenderingMode NSImageSymbolColorRenderingMode;

enum __attribute__((enum_extensibility(open))) NSImageAlignment : NSUInteger;

typedef enum NSImageAlignment NSImageAlignment;

enum NSImageAlignment : NSUInteger {
 NSImageAlignCenter = 0,
 NSImageAlignTop ,
 NSImageAlignTopLeft ,
 NSImageAlignTopRight ,
 NSImageAlignLeft ,
 NSImageAlignBottom ,
 NSImageAlignBottomLeft ,
 NSImageAlignBottomRight ,
 NSImageAlignRight
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSImageView.FrameStyle"))) NSImageFrameStyle : NSUInteger;
typedef enum NSImageFrameStyle NSImageFrameStyle __attribute__((swift_name("NSImageView.FrameStyle")));
enum __attribute__((swift_name("NSImageView.FrameStyle"))) NSImageFrameStyle : NSUInteger {
 NSImageFrameNone = 0,
 NSImageFramePhoto ,
 NSImageFrameGrayBezel ,
 NSImageFrameGroove ,
 NSImageFrameButton
};

enum __attribute__((enum_extensibility(open))) NSImageDynamicRange : NSInteger;

typedef enum NSImageDynamicRange NSImageDynamicRange;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScrubber.Mode"))) NSScrubberMode : NSInteger;
typedef enum NSScrubberMode NSScrubberMode __attribute__((swift_name("NSScrubber.Mode")));
enum __attribute__((swift_name("NSScrubber.Mode"))) NSScrubberMode : NSInteger {
 NSScrubberModeFixed = 0,
 NSScrubberModeFree
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScrubber.Alignment"))) NSScrubberAlignment : NSInteger;
typedef enum NSScrubberAlignment NSScrubberAlignment __attribute__((swift_name("NSScrubber.Alignment")));
enum __attribute__((swift_name("NSScrubber.Alignment"))) NSScrubberAlignment : NSInteger {
 NSScrubberAlignmentNone = 0,
 NSScrubberAlignmentLeading ,
 NSScrubberAlignmentTrailing ,
 NSScrubberAlignmentCenter
};

typedef NSString *NSSharingServiceName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSSharingService.Name")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSharingService.SharingContentScope"))) NSSharingContentScope : NSInteger;
typedef enum NSSharingContentScope NSSharingContentScope __attribute__((swift_name("NSSharingService.SharingContentScope")));
enum __attribute__((swift_name("NSSharingService.SharingContentScope"))) NSSharingContentScope : NSInteger {
 NSSharingContentScopeItem ,
 NSSharingContentScopePartial ,
 NSSharingContentScopeFull
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSharingService.CloudKitOptions"))) NSCloudKitSharingServiceOptions : NSUInteger;
typedef enum NSCloudKitSharingServiceOptions NSCloudKitSharingServiceOptions __attribute__((swift_name("NSSharingService.CloudKitOptions")));
enum __attribute__((swift_name("NSSharingService.CloudKitOptions"))) NSCloudKitSharingServiceOptions : NSUInteger {
 NSCloudKitSharingServiceStandard = 0,
 NSCloudKitSharingServiceAllowPublic = 1 << 0,
 NSCloudKitSharingServiceAllowPrivate = 1 << 1,
 NSCloudKitSharingServiceAllowReadOnly = 1 << 4,
 NSCloudKitSharingServiceAllowReadWrite = 1 << 5
};

typedef CGFloat NSSliderAccessoryWidth __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSSliderAccessory.Width")));
typedef NSString *NSSpeechSynthesizerVoiceName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechSynthesizer.VoiceName")));
typedef NSString *NSVoiceAttributeKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechSynthesizer.VoiceAttributeKey")));
typedef NSString *NSSpeechDictionaryKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechSynthesizer.DictionaryKey")));
typedef NSString *NSVoiceGenderName __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechSynthesizer.VoiceGender")));
typedef NSString *NSSpeechPropertyKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechSynthesizer.SpeechPropertyKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSpeechSynthesizer.Boundary"))) NSSpeechBoundary : NSUInteger;
typedef enum NSSpeechBoundary NSSpeechBoundary __attribute__((swift_name("NSSpeechSynthesizer.Boundary")));
enum __attribute__((swift_name("NSSpeechSynthesizer.Boundary"))) NSSpeechBoundary : NSUInteger {
 NSSpeechImmediateBoundary = 0,
 NSSpeechWordBoundary ,
 NSSpeechSentenceBoundary
};

typedef NSString *NSSpeechMode __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechPropertyKey.Mode")));
typedef NSString *NSSpeechStatusKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechPropertyKey.StatusKey")));
typedef NSString *NSSpeechErrorKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechPropertyKey.ErrorKey")));
typedef NSString *NSSpeechSynthesizerInfoKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechPropertyKey.SynthesizerInfoKey")));
typedef NSString *NSSpeechPhonemeInfoKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechPropertyKey.PhonemeInfoKey")));
typedef NSString *NSSpeechCommandDelimiterKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpeechPropertyKey.CommandDelimiterKey")));
typedef NSString *NSTextCheckingOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSSpellChecker.OptionKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSpellChecker.CorrectionResponse"))) NSCorrectionResponse : NSInteger;
typedef enum NSCorrectionResponse NSCorrectionResponse __attribute__((swift_name("NSSpellChecker.CorrectionResponse")));
enum __attribute__((swift_name("NSSpellChecker.CorrectionResponse"))) NSCorrectionResponse : NSInteger {
 NSCorrectionResponseNone ,
 NSCorrectionResponseAccepted ,
 NSCorrectionResponseRejected ,
 NSCorrectionResponseIgnored ,
 NSCorrectionResponseEdited ,
 NSCorrectionResponseReverted
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSpellChecker.CorrectionIndicatorType"))) NSCorrectionIndicatorType : NSInteger;
typedef enum NSCorrectionIndicatorType NSCorrectionIndicatorType __attribute__((swift_name("NSSpellChecker.CorrectionIndicatorType")));
enum __attribute__((swift_name("NSSpellChecker.CorrectionIndicatorType"))) NSCorrectionIndicatorType : NSInteger {
 NSCorrectionIndicatorTypeDefault = 0,
 NSCorrectionIndicatorTypeReversion ,
 NSCorrectionIndicatorTypeGuesses
};

typedef NSString *NSSplitViewAutosaveName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSSplitView.AutosaveName")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSplitView.DividerStyle"))) NSSplitViewDividerStyle : NSInteger;
typedef enum NSSplitViewDividerStyle NSSplitViewDividerStyle __attribute__((swift_name("NSSplitView.DividerStyle")));
enum __attribute__((swift_name("NSSplitView.DividerStyle"))) NSSplitViewDividerStyle : NSInteger {
 NSSplitViewDividerStyleThick = 1,
 NSSplitViewDividerStyleThin = 2,
 NSSplitViewDividerStylePaneSplitter = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSplitViewItem.Behavior"))) NSSplitViewItemBehavior : NSInteger;
typedef enum NSSplitViewItemBehavior NSSplitViewItemBehavior __attribute__((swift_name("NSSplitViewItem.Behavior")));
enum __attribute__((swift_name("NSSplitViewItem.Behavior"))) NSSplitViewItemBehavior : NSInteger {
 NSSplitViewItemBehaviorDefault ,
 NSSplitViewItemBehaviorSidebar ,
 NSSplitViewItemBehaviorContentList ,
 NSSplitViewItemBehaviorInspector
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSplitViewItem.CollapseBehavior"))) NSSplitViewItemCollapseBehavior : NSInteger;
typedef enum NSSplitViewItemCollapseBehavior NSSplitViewItemCollapseBehavior __attribute__((swift_name("NSSplitViewItem.CollapseBehavior")));
enum __attribute__((swift_name("NSSplitViewItem.CollapseBehavior"))) NSSplitViewItemCollapseBehavior : NSInteger {
 NSSplitViewItemCollapseBehaviorDefault ,
 NSSplitViewItemCollapseBehaviorPreferResizingSplitViewWithFixedSiblings ,
 NSSplitViewItemCollapseBehaviorPreferResizingSiblingsWithFixedSplitView ,
 NSSplitViewItemCollapseBehaviorUseConstraints
};

enum {
 NSFileHandlingPanelCancelButton = NSModalResponseCancel,
 NSFileHandlingPanelOKButton = NSModalResponseOK
};

enum __attribute__((enum_extensibility(open))) NSPageLayoutResult : NSInteger;

typedef enum NSPageLayoutResult NSPageLayoutResult;

enum __attribute__((swift_name("NSPageLayout.Result"))) NSPageLayoutResult : NSInteger {
 NSPageLayoutResultCancelled = 0,
 NSPageLayoutResultChanged
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPopUpButton.ArrowPosition"))) NSPopUpArrowPosition : NSUInteger;
typedef enum NSPopUpArrowPosition NSPopUpArrowPosition __attribute__((swift_name("NSPopUpButton.ArrowPosition")));
enum __attribute__((swift_name("NSPopUpButton.ArrowPosition"))) NSPopUpArrowPosition : NSUInteger {
 NSPopUpNoArrow = 0,
 NSPopUpArrowAtCenter = 1,
 NSPopUpArrowAtBottom = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPrintOperation.PageOrder"))) NSPrintingPageOrder : NSInteger;
typedef enum NSPrintingPageOrder NSPrintingPageOrder __attribute__((swift_name("NSPrintOperation.PageOrder")));
enum __attribute__((swift_name("NSPrintOperation.PageOrder"))) NSPrintingPageOrder : NSInteger {
 NSDescendingPageOrder = -1,
 NSSpecialPageOrder = 0,
 NSAscendingPageOrder = 1,
 NSUnknownPageOrder = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPrintOperation.RenderingQuality"))) NSPrintRenderingQuality : NSInteger;
typedef enum NSPrintRenderingQuality NSPrintRenderingQuality __attribute__((swift_name("NSPrintOperation.RenderingQuality")));
enum __attribute__((swift_name("NSPrintOperation.RenderingQuality"))) NSPrintRenderingQuality : NSInteger {
 NSPrintRenderingQualityBest ,
 NSPrintRenderingQualityResponsive
};

enum __attribute__((enum_extensibility(open))) NSPrintPanelResult : NSInteger;

typedef enum NSPrintPanelResult NSPrintPanelResult;

enum __attribute__((swift_name("NSPrintPanel.Result"))) NSPrintPanelResult : NSInteger {
 NSPrintPanelResultCancelled = 0,
 NSPrintPanelResultPrinted
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPrintPanel.Options"))) NSPrintPanelOptions : NSUInteger;
typedef enum NSPrintPanelOptions NSPrintPanelOptions __attribute__((swift_name("NSPrintPanel.Options")));
enum __attribute__((swift_name("NSPrintPanel.Options"))) NSPrintPanelOptions : NSUInteger {
 NSPrintPanelShowsCopies = 1 << 0,
 NSPrintPanelShowsPageRange = 1 << 1,
 NSPrintPanelShowsPaperSize = 1 << 2,
 NSPrintPanelShowsOrientation = 1 << 3,
 NSPrintPanelShowsScaling = 1 << 4,
 NSPrintPanelShowsPrintSelection = 1 << 5,
 NSPrintPanelShowsPageSetupAccessory = 1 << 8,
 NSPrintPanelShowsPreview = 1 << 17
};

typedef NSString *NSPrintPanelJobStyleHint __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPrintPanel.JobStyleHint")));
typedef NSString *NSPrintPanelAccessorySummaryKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPrintPanel.AccessorySummaryKey")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPDFPanel.Options"))) NSPDFPanelOptions : NSInteger;
typedef enum NSPDFPanelOptions NSPDFPanelOptions __attribute__((swift_name("NSPDFPanel.Options")));
enum __attribute__((swift_name("NSPDFPanel.Options"))) NSPDFPanelOptions : NSInteger {
 NSPDFPanelShowsPaperSize = 1 << 2,
 NSPDFPanelShowsOrientation = 1 << 3,
 NSPDFPanelRequestsParentDirectory = 1 << 24
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSMediaLibraryBrowserController.Library"))) NSMediaLibrary : NSUInteger;
typedef enum NSMediaLibrary NSMediaLibrary __attribute__((swift_name("NSMediaLibraryBrowserController.Library")));
enum __attribute__((swift_name("NSMediaLibraryBrowserController.Library"))) NSMediaLibrary : NSUInteger {
 NSMediaLibraryAudio = 1UL << 0,
 NSMediaLibraryImage = 1UL << 1,
 NSMediaLibraryMovie = 1UL << 2
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSScreenTouchCapabilities : NSUInteger;

typedef enum NSScreenTouchCapabilities NSScreenTouchCapabilities;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScroller.UsableParts"))) NSUsableScrollerParts : NSUInteger;
typedef enum NSUsableScrollerParts NSUsableScrollerParts __attribute__((swift_name("NSScroller.UsableParts")));
enum __attribute__((swift_name("NSScroller.UsableParts"))) NSUsableScrollerParts : NSUInteger {
 NSNoScrollerParts = 0,
 NSOnlyScrollerArrows = 1,
 NSAllScrollerParts = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScroller.Part"))) NSScrollerPart : NSUInteger;
typedef enum NSScrollerPart NSScrollerPart __attribute__((swift_name("NSScroller.Part")));
enum __attribute__((swift_name("NSScroller.Part"))) NSScrollerPart : NSUInteger {
 NSScrollerNoPart = 0,
 NSScrollerDecrementPage = 1,
 NSScrollerKnob = 2,
 NSScrollerIncrementPage = 3,
 NSScrollerDecrementLine = 4,
 NSScrollerIncrementLine = 5,
 NSScrollerKnobSlot = 6
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScroller.Style"))) NSScrollerStyle : NSInteger;
typedef enum NSScrollerStyle NSScrollerStyle __attribute__((swift_name("NSScroller.Style")));
enum __attribute__((swift_name("NSScroller.Style"))) NSScrollerStyle : NSInteger {
 NSScrollerStyleLegacy = 0,
 NSScrollerStyleOverlay = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScroller.KnobStyle"))) NSScrollerKnobStyle : NSInteger;
typedef enum NSScrollerKnobStyle NSScrollerKnobStyle __attribute__((swift_name("NSScroller.KnobStyle")));
enum __attribute__((swift_name("NSScroller.KnobStyle"))) NSScrollerKnobStyle : NSInteger {
 NSScrollerKnobStyleDefault = 0,
 NSScrollerKnobStyleDark = 1,
 NSScrollerKnobStyleLight = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScroller.ArrowPosition"))) NSScrollArrowPosition : NSUInteger;
typedef enum NSScrollArrowPosition NSScrollArrowPosition __attribute__((swift_name("NSScroller.ArrowPosition")));
enum __attribute__((swift_name("NSScroller.ArrowPosition"))) NSScrollArrowPosition : NSUInteger {
 NSScrollerArrowsMaxEnd = 0,
 NSScrollerArrowsMinEnd = 1,
 NSScrollerArrowsDefaultSetting = 0,
 NSScrollerArrowsNone = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScroller.Arrow"))) NSScrollerArrow : NSUInteger;
typedef enum NSScrollerArrow NSScrollerArrow __attribute__((swift_name("NSScroller.Arrow")));
enum __attribute__((swift_name("NSScroller.Arrow"))) NSScrollerArrow : NSUInteger {
 NSScrollerIncrementArrow = 0,
 NSScrollerDecrementArrow = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextFinder.Action"))) NSTextFinderAction : NSInteger;
typedef enum NSTextFinderAction NSTextFinderAction __attribute__((swift_name("NSTextFinder.Action")));
enum __attribute__((swift_name("NSTextFinder.Action"))) NSTextFinderAction : NSInteger {
 NSTextFinderActionShowFindInterface = 1,
 NSTextFinderActionNextMatch = 2,
 NSTextFinderActionPreviousMatch = 3,
 NSTextFinderActionReplaceAll = 4,
 NSTextFinderActionReplace = 5,
 NSTextFinderActionReplaceAndFind = 6,
 NSTextFinderActionSetSearchString = 7,
 NSTextFinderActionReplaceAllInSelection = 8,
 NSTextFinderActionSelectAll = 9,
 NSTextFinderActionSelectAllInSelection = 10,
 NSTextFinderActionHideFindInterface = 11,
 NSTextFinderActionShowReplaceInterface = 12,
 NSTextFinderActionHideReplaceInterface = 13
};

typedef NSString *NSPasteboardTypeTextFinderOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPasteboardType.TextFinderOptionKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextFinder.MatchingType"))) NSTextFinderMatchingType : NSInteger;
typedef enum NSTextFinderMatchingType NSTextFinderMatchingType __attribute__((swift_name("NSTextFinder.MatchingType")));
enum __attribute__((swift_name("NSTextFinder.MatchingType"))) NSTextFinderMatchingType : NSInteger {
 NSTextFinderMatchingTypeContains = 0,
 NSTextFinderMatchingTypeStartsWith = 1,
 NSTextFinderMatchingTypeFullWord = 2,
 NSTextFinderMatchingTypeEndsWith = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScrollView.Elasticity"))) NSScrollElasticity : NSInteger;
typedef enum NSScrollElasticity NSScrollElasticity __attribute__((swift_name("NSScrollView.Elasticity")));
enum __attribute__((swift_name("NSScrollView.Elasticity"))) NSScrollElasticity : NSInteger {
 NSScrollElasticityAutomatic = 0,
 NSScrollElasticityNone = 1,
 NSScrollElasticityAllowed = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSScrollView.FindBarPosition"))) NSScrollViewFindBarPosition : NSInteger;
typedef enum NSScrollViewFindBarPosition NSScrollViewFindBarPosition __attribute__((swift_name("NSScrollView.FindBarPosition")));
enum __attribute__((swift_name("NSScrollView.FindBarPosition"))) NSScrollViewFindBarPosition : NSInteger {
 NSScrollViewFindBarPositionAboveHorizontalRuler = 0,
 NSScrollViewFindBarPositionAboveContent = 1,
 NSScrollViewFindBarPositionBelowContent = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSegmentedControl.SwitchTracking"))) NSSegmentSwitchTracking : NSUInteger;
typedef enum NSSegmentSwitchTracking NSSegmentSwitchTracking __attribute__((swift_name("NSSegmentedControl.SwitchTracking")));
enum __attribute__((swift_name("NSSegmentedControl.SwitchTracking"))) NSSegmentSwitchTracking : NSUInteger {
 NSSegmentSwitchTrackingSelectOne = 0,
 NSSegmentSwitchTrackingSelectAny = 1,
 NSSegmentSwitchTrackingMomentary = 2,
 NSSegmentSwitchTrackingMomentaryAccelerator = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSegmentedControl.Style"))) NSSegmentStyle : NSInteger;
typedef enum NSSegmentStyle NSSegmentStyle __attribute__((swift_name("NSSegmentedControl.Style")));
enum __attribute__((swift_name("NSSegmentedControl.Style"))) NSSegmentStyle : NSInteger {
 NSSegmentStyleAutomatic = 0,
 NSSegmentStyleRounded = 1,
 NSSegmentStyleRoundRect = 3,
 NSSegmentStyleTexturedSquare = 4,
 NSSegmentStyleSmallSquare = 6,
 NSSegmentStyleSeparated = 8,
 NSSegmentStyleTexturedRounded = 2,
 NSSegmentStyleCapsule = 5
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSegmentedControl.Distribution"))) NSSegmentDistribution : NSInteger;
typedef enum NSSegmentDistribution NSSegmentDistribution __attribute__((swift_name("NSSegmentedControl.Distribution")));
enum __attribute__((swift_name("NSSegmentedControl.Distribution"))) NSSegmentDistribution : NSInteger {
 NSSegmentDistributionFit = 0,
 NSSegmentDistributionFill ,
 NSSegmentDistributionFillEqually ,
 NSSegmentDistributionFillProportionally
};

enum __attribute__((enum_extensibility(open))) NSSegmentedControlRole : NSInteger;

typedef enum NSSegmentedControlRole NSSegmentedControlRole;

enum __attribute__((swift_name("NSSegmentedControl.Role"))) NSSegmentedControlRole : NSInteger {
 NSSegmentedControlRoleAutomatic = 0,
 NSSegmentedControlRoleTabs = 1,
 NSSegmentedControlRoleValueSelection = 2
};

enum __attribute__((enum_extensibility(open))) NSSharingCollaborationMode : NSInteger;

typedef enum NSSharingCollaborationMode NSSharingCollaborationMode;

enum NSSharingCollaborationMode : NSInteger {
 NSSharingCollaborationModeSendCopy ,
 NSSharingCollaborationModeCollaborate
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSlider.TickMarkPosition"))) NSTickMarkPosition : NSUInteger;
typedef enum NSTickMarkPosition NSTickMarkPosition __attribute__((swift_name("NSSlider.TickMarkPosition")));
enum __attribute__((swift_name("NSSlider.TickMarkPosition"))) NSTickMarkPosition : NSUInteger {
 NSTickMarkPositionBelow = 0,
 NSTickMarkPositionAbove = 1,
 NSTickMarkPositionLeading = NSTickMarkPositionAbove,
 NSTickMarkPositionTrailing = NSTickMarkPositionBelow
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSSlider.SliderType"))) NSSliderType : NSUInteger;
typedef enum NSSliderType NSSliderType __attribute__((swift_name("NSSlider.SliderType")));
enum __attribute__((swift_name("NSSlider.SliderType"))) NSSliderType : NSUInteger {
 NSSliderTypeLinear = 0,
 NSSliderTypeCircular = 1
};

static const NSTickMarkPosition NSTickMarkBelow = NSTickMarkPositionBelow;

static const NSTickMarkPosition NSTickMarkAbove = NSTickMarkPositionAbove;

static const NSTickMarkPosition NSTickMarkLeft = NSTickMarkPositionLeading;

static const NSTickMarkPosition NSTickMarkRight = NSTickMarkPositionTrailing;

static const NSSliderType NSLinearSlider = NSSliderTypeLinear;

static const NSSliderType NSCircularSlider = NSSliderTypeCircular;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSStackView.Gravity"))) NSStackViewGravity : NSInteger;
typedef enum NSStackViewGravity NSStackViewGravity __attribute__((swift_name("NSStackView.Gravity")));
enum __attribute__((swift_name("NSStackView.Gravity"))) NSStackViewGravity : NSInteger {
 NSStackViewGravityTop = 1,
 NSStackViewGravityLeading = 1,
 NSStackViewGravityCenter = 2,
 NSStackViewGravityBottom = 3,
 NSStackViewGravityTrailing = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSStackView.Distribution"))) NSStackViewDistribution : NSInteger;
typedef enum NSStackViewDistribution NSStackViewDistribution __attribute__((swift_name("NSStackView.Distribution")));
enum __attribute__((swift_name("NSStackView.Distribution"))) NSStackViewDistribution : NSInteger {
 NSStackViewDistributionGravityAreas = -1,
 NSStackViewDistributionFill = 0,
 NSStackViewDistributionFillEqually ,
 NSStackViewDistributionFillProportionally ,
 NSStackViewDistributionEqualSpacing ,
 NSStackViewDistributionEqualCentering
};

typedef float NSStackViewVisibilityPriority __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSStackView.VisibilityPriority")));
static const NSStackViewVisibilityPriority NSStackViewVisibilityPriorityMustHold = 1000;

static const NSStackViewVisibilityPriority NSStackViewVisibilityPriorityDetachOnlyIfNecessary = 900;

static const NSStackViewVisibilityPriority NSStackViewVisibilityPriorityNotVisible = 0;

static const CGFloat NSStackViewSpacingUseDefault = 3.40282347E+38F;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSGridCell.Placement"))) NSGridCellPlacement : NSInteger;
typedef enum NSGridCellPlacement NSGridCellPlacement __attribute__((swift_name("NSGridCell.Placement")));
enum __attribute__((swift_name("NSGridCell.Placement"))) NSGridCellPlacement : NSInteger {
 NSGridCellPlacementInherited = 0,
 NSGridCellPlacementNone ,
 NSGridCellPlacementLeading ,
 NSGridCellPlacementTop = NSGridCellPlacementLeading,
 NSGridCellPlacementTrailing ,
 NSGridCellPlacementBottom = NSGridCellPlacementTrailing,
 NSGridCellPlacementCenter ,
 NSGridCellPlacementFill
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSGridRow.Alignment"))) NSGridRowAlignment : NSInteger;
typedef enum NSGridRowAlignment NSGridRowAlignment __attribute__((swift_name("NSGridRow.Alignment")));
enum __attribute__((swift_name("NSGridRow.Alignment"))) NSGridRowAlignment : NSInteger {
 NSGridRowAlignmentInherited = 0,
 NSGridRowAlignmentNone ,
 NSGridRowAlignmentFirstBaseline ,
 NSGridRowAlignmentLastBaseline
};

enum __attribute__((enum_extensibility(open))) NSTextCursorAccessoryPlacement : NSInteger;

typedef enum NSTextCursorAccessoryPlacement NSTextCursorAccessoryPlacement;

enum NSTextCursorAccessoryPlacement : NSInteger {
 NSTextCursorAccessoryPlacementUnspecified ,
 NSTextCursorAccessoryPlacementBackward ,
 NSTextCursorAccessoryPlacementForward ,
 NSTextCursorAccessoryPlacementInvisible ,
 NSTextCursorAccessoryPlacementCenter ,
 NSTextCursorAccessoryPlacementOffscreenLeft ,
 NSTextCursorAccessoryPlacementOffscreenTop ,
 NSTextCursorAccessoryPlacementOffscreenRight ,
 NSTextCursorAccessoryPlacementOffscreenBottom
};

enum __attribute__((enum_extensibility(open))) NSTextInputTraitType : NSInteger;

typedef enum NSTextInputTraitType NSTextInputTraitType;

enum NSTextInputTraitType : NSInteger {
 NSTextInputTraitTypeDefault ,
 NSTextInputTraitTypeNo ,
 NSTextInputTraitTypeYes
};

enum __attribute__((enum_extensibility(open))) NSWritingToolsBehavior : NSInteger;

typedef enum NSWritingToolsBehavior NSWritingToolsBehavior;

enum NSWritingToolsBehavior : NSInteger {
 NSWritingToolsBehaviorNone = -1,
 NSWritingToolsBehaviorDefault = 0,
 NSWritingToolsBehaviorComplete ,
 NSWritingToolsBehaviorLimited
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSWritingToolsResultOptions : NSUInteger;

typedef enum NSWritingToolsResultOptions NSWritingToolsResultOptions;

enum NSWritingToolsResultOptions : NSUInteger {
 NSWritingToolsResultDefault = 0,
 NSWritingToolsResultPlainText = 1 << 0,
 NSWritingToolsResultRichText = 1 << 1,
 NSWritingToolsResultList = 1 << 2,
 NSWritingToolsResultTable = 1 << 3,
 NSWritingToolsResultPresentationIntent = 1 << 4
};

typedef NSString *NSTextContentType __attribute__((swift_wrapper(enum)));

enum __attribute__((enum_extensibility(open))) NSTextInsertionIndicatorDisplayMode : NSInteger;

typedef enum NSTextInsertionIndicatorDisplayMode NSTextInsertionIndicatorDisplayMode;

enum __attribute__((swift_name("NSTextInsertionIndicator.DisplayMode"))) NSTextInsertionIndicatorDisplayMode : NSInteger {
 NSTextInsertionIndicatorDisplayModeAutomatic = 0,
 NSTextInsertionIndicatorDisplayModeHidden ,
 NSTextInsertionIndicatorDisplayModeVisible
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSTextInsertionIndicatorAutomaticModeOptions : NSInteger;

typedef enum NSTextInsertionIndicatorAutomaticModeOptions NSTextInsertionIndicatorAutomaticModeOptions;

enum __attribute__((swift_name("NSTextInsertionIndicator.AutomaticModeOptions"))) NSTextInsertionIndicatorAutomaticModeOptions : NSInteger {
 NSTextInsertionIndicatorAutomaticModeOptionsShowEffectsView = 1 << 0,
 NSTextInsertionIndicatorAutomaticModeOptionsShowWhileTracking = 1 << 1
};

enum : NSInteger {
 NSUnderlineStylePatternDashDot = 768,
 NSUnderlineStylePatternDashDotDot = 1024
};

enum __attribute__((enum_extensibility(open))) NSWritingDirectionFormatType : NSInteger;

typedef enum NSWritingDirectionFormatType NSWritingDirectionFormatType;

enum NSWritingDirectionFormatType : NSInteger {
 NSWritingDirectionEmbedding = (0 << 1),
 NSWritingDirectionOverride = (1 << 1)
};

typedef NSString *NSTextEffectStyle __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAttributedString.TextEffectStyle")));
typedef NSString *NSTextHighlightStyle __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSAttributedString.TextHighlightStyle")));
typedef NSString *NSTextHighlightColorScheme __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSAttributedString.TextHighlightColorScheme")));
typedef NSString *NSAttributedStringDocumentType __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSAttributedString.DocumentType")));
typedef NSString *NSTextLayoutSectionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSAttributedString.TextLayoutSectionKey")));
enum __attribute__((enum_extensibility(open))) NSTextScalingType : NSInteger;

typedef enum NSTextScalingType NSTextScalingType;

enum NSTextScalingType : NSInteger {
 NSTextScalingStandard = 0,
 NSTextScalingiOS
};

typedef NSString *NSAttributedStringDocumentAttributeKey __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSAttributedString.DocumentAttributeKey")));
typedef NSString *NSAttributedStringDocumentReadingOptionKey __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSAttributedString.DocumentReadingOptionKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSAttributedString.SpellingState"))) NSSpellingState : NSInteger;
typedef enum NSSpellingState NSSpellingState __attribute__((swift_name("NSAttributedString.SpellingState")));
enum __attribute__((swift_name("NSAttributedString.SpellingState"))) NSSpellingState : NSInteger {
 NSSpellingStateSpellingFlag = (1 << 0),
 NSSpellingStateGrammarFlag = (1 << 1)
};

enum {
 NSNoUnderlineStyle = 0,
 NSSingleUnderlineStyle
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSTextStorageEditActions : NSUInteger;

typedef enum NSTextStorageEditActions NSTextStorageEditActions;

enum NSTextStorageEditActions : NSUInteger {
 NSTextStorageEditedAttributes = (1 << 0),
 NSTextStorageEditedCharacters = (1 << 1)
};

typedef NSUInteger NSTextStorageEditedOptions;

enum {
 NSShowControlGlyphs = (1 << 0),
 NSShowInvisibleGlyphs = (1 << 1),
 NSWantsBidiLevels = (1 << 2)
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutManager.TextLayoutOrientation"))) NSTextLayoutOrientation : NSInteger;
typedef enum NSTextLayoutOrientation NSTextLayoutOrientation __attribute__((swift_name("NSLayoutManager.TextLayoutOrientation")));
enum __attribute__((swift_name("NSLayoutManager.TextLayoutOrientation"))) NSTextLayoutOrientation : NSInteger {
 NSTextLayoutOrientationHorizontal = 0,
 NSTextLayoutOrientationVertical = 1
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutManager.GlyphProperty"))) NSGlyphProperty : NSInteger;
typedef enum NSGlyphProperty NSGlyphProperty __attribute__((swift_name("NSLayoutManager.GlyphProperty")));
enum __attribute__((swift_name("NSLayoutManager.GlyphProperty"))) NSGlyphProperty : NSInteger {
 NSGlyphPropertyNull = (1 << 0),
 NSGlyphPropertyControlCharacter = (1 << 1),
 NSGlyphPropertyElastic = (1 << 2),
 NSGlyphPropertyNonBaseCharacter = (1 << 3)
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutManager.ControlCharacterAction"))) NSControlCharacterAction : NSInteger;
typedef enum NSControlCharacterAction NSControlCharacterAction __attribute__((swift_name("NSLayoutManager.ControlCharacterAction")));
enum __attribute__((swift_name("NSLayoutManager.ControlCharacterAction"))) NSControlCharacterAction : NSInteger {
 NSControlCharacterActionZeroAdvancement = (1 << 0),
 NSControlCharacterActionWhitespace = (1 << 1),
 NSControlCharacterActionHorizontalTab = (1 << 2),
 NSControlCharacterActionLineBreak = (1 << 3),
 NSControlCharacterActionParagraphBreak = (1 << 4),
 NSControlCharacterActionContainerBreak = (1 << 5)
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLayoutManager.TypesetterBehavior"))) NSTypesetterBehavior : NSInteger;
typedef enum NSTypesetterBehavior NSTypesetterBehavior __attribute__((swift_name("NSLayoutManager.TypesetterBehavior")));
enum __attribute__((swift_name("NSLayoutManager.TypesetterBehavior"))) NSTypesetterBehavior : NSInteger {
 NSTypesetterLatestBehavior = -1,
 NSTypesetterOriginalBehavior = 0,
 NSTypesetterBehavior_10_2_WithCompatibility = 1,
 NSTypesetterBehavior_10_2 = 2,
 NSTypesetterBehavior_10_3 = 3,
 NSTypesetterBehavior_10_4 = 4
};

enum {
 NSGlyphAttributeSoft = 0,
 NSGlyphAttributeElastic = 1,
 NSGlyphAttributeBidiLevel = 2,
 NSGlyphAttributeInscribe = 5
};

enum __attribute__((enum_extensibility(open))) NSGlyphInscription : NSUInteger;

typedef enum NSGlyphInscription NSGlyphInscription;

enum NSGlyphInscription : NSUInteger {
 NSGlyphInscribeBase = 0,
 NSGlyphInscribeBelow = 1,
 NSGlyphInscribeAbove = 2,
 NSGlyphInscribeOverstrike = 3,
 NSGlyphInscribeOverBelow = 4
};

enum __attribute__((enum_extensibility(open))) NSLineSweepDirection : NSUInteger;

typedef enum NSLineSweepDirection NSLineSweepDirection;

enum NSLineSweepDirection : NSUInteger {
 NSLineSweepLeft = 0,
 NSLineSweepRight = 1,
 NSLineSweepDown = 2,
 NSLineSweepUp = 3
};

enum __attribute__((enum_extensibility(open))) NSLineMovementDirection : NSUInteger;

typedef enum NSLineMovementDirection NSLineMovementDirection;

enum NSLineMovementDirection : NSUInteger {
 NSLineDoesntMove = 0,
 NSLineMovesLeft = 1,
 NSLineMovesRight = 2,
 NSLineMovesDown = 3,
 NSLineMovesUp = 4
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTokenField.TokenStyle"))) NSTokenStyle : NSUInteger;
typedef enum NSTokenStyle NSTokenStyle __attribute__((swift_name("NSTokenField.TokenStyle")));
enum __attribute__((swift_name("NSTokenField.TokenStyle"))) NSTokenStyle : NSUInteger {
 NSTokenStyleDefault ,
 NSTokenStyleNone ,
 NSTokenStyleRounded ,
 NSTokenStyleSquared ,
 NSTokenStylePlainSquared
};

static const NSTokenStyle NSDefaultTokenStyle = NSTokenStyleDefault;

static const NSTokenStyle NSPlainTextTokenStyle = NSTokenStyleNone;

static const NSTokenStyle NSRoundedTokenStyle = NSTokenStyleRounded;

typedef NSString *NSToolbarIdentifier __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSToolbar.Identifier")));
typedef NSString *NSToolbarItemIdentifier __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSToolbarItem.Identifier")));
typedef NSString *NSToolbarUserInfoKey __attribute__((swift_wrapper(enum)));

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSToolbar.DisplayMode"))) NSToolbarDisplayMode : NSUInteger;
typedef enum NSToolbarDisplayMode NSToolbarDisplayMode __attribute__((swift_name("NSToolbar.DisplayMode")));
enum __attribute__((swift_name("NSToolbar.DisplayMode"))) NSToolbarDisplayMode : NSUInteger {
 NSToolbarDisplayModeDefault,
 NSToolbarDisplayModeIconAndLabel,
 NSToolbarDisplayModeIconOnly,
 NSToolbarDisplayModeLabelOnly
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSToolbar.SizeMode"))) NSToolbarSizeMode : NSUInteger;
typedef enum NSToolbarSizeMode NSToolbarSizeMode __attribute__((swift_name("NSToolbar.SizeMode")));
enum __attribute__((swift_name("NSToolbar.SizeMode"))) NSToolbarSizeMode : NSUInteger {
 NSToolbarSizeModeDefault,
 NSToolbarSizeModeRegular,
 NSToolbarSizeModeSmall
};

enum __attribute__((enum_extensibility(open))) NSToolbarItemStyle : NSInteger;

typedef enum NSToolbarItemStyle NSToolbarItemStyle;

enum __attribute__((swift_name("NSToolbarItem.Style"))) NSToolbarItemStyle : NSInteger {
 NSToolbarItemStylePlain,
 NSToolbarItemStyleProminent
};

typedef NSInteger NSToolbarItemVisibilityPriority __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSToolbarItem.VisibilityPriority")));
static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityStandard = 0;

static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityLow = -1000;

static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityHigh = 1000;

static const NSToolbarItemVisibilityPriority NSToolbarItemVisibilityPriorityUser = 2000;

enum __attribute__((enum_extensibility(open))) NSViewLayoutRegionAdaptivityAxis : NSInteger;

typedef enum NSViewLayoutRegionAdaptivityAxis NSViewLayoutRegionAdaptivityAxis;

enum NSViewLayoutRegionAdaptivityAxis : NSInteger {
 NSViewLayoutRegionAdaptivityAxisNone ,
 NSViewLayoutRegionAdaptivityAxisHorizontal ,
 NSViewLayoutRegionAdaptivityAxisVertical
};

enum __attribute__((enum_extensibility(open))) NSComboButtonStyle : NSInteger;

typedef enum NSComboButtonStyle NSComboButtonStyle;

enum __attribute__((swift_name("NSComboButton.Style"))) NSComboButtonStyle : NSInteger {
 NSComboButtonStyleSplit = 0,
 NSComboButtonStyleUnified = 1
};

enum {
 NSAttachmentCharacter = 65532
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSTextAttachmentViewProviderReusePolicy : NSUInteger;

typedef enum NSTextAttachmentViewProviderReusePolicy NSTextAttachmentViewProviderReusePolicy;

enum NSTextAttachmentViewProviderReusePolicy : NSUInteger {
 NSTextAttachmentViewProviderReusePolicyOnScrollingOutOfViewport = 1 << 0,
 NSTextAttachmentViewProviderReusePolicyOnEditingInlineParagraphs = 1 << 1
};

enum __attribute__((enum_extensibility(open))) NSSelectionGranularity : NSUInteger;

typedef enum NSSelectionGranularity NSSelectionGranularity;

enum NSSelectionGranularity : NSUInteger {
 NSSelectByCharacter = 0,
 NSSelectByWord = 1,
 NSSelectByParagraph = 2
};

enum __attribute__((enum_extensibility(open))) NSSelectionAffinity : NSUInteger;

typedef enum NSSelectionAffinity NSSelectionAffinity;

enum NSSelectionAffinity : NSUInteger {
 NSSelectionAffinityUpstream = 0,
 NSSelectionAffinityDownstream = 1
};

enum __attribute__((enum_extensibility(open))) NSFindPanelAction : NSUInteger;

typedef enum NSFindPanelAction NSFindPanelAction;

enum NSFindPanelAction : NSUInteger {
 NSFindPanelActionShowFindPanel = 1,
 NSFindPanelActionNext = 2,
 NSFindPanelActionPrevious = 3,
 NSFindPanelActionReplaceAll = 4,
 NSFindPanelActionReplace = 5,
 NSFindPanelActionReplaceAndFind = 6,
 NSFindPanelActionSetFindString = 7,
 NSFindPanelActionReplaceAllInSelection = 8,
 NSFindPanelActionSelectAll = 9,
 NSFindPanelActionSelectAllInSelection = 10
};

typedef NSString *NSPasteboardTypeFindPanelSearchOptionKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSPasteboardType.FindPanelSearchOptionKey")));
enum __attribute__((enum_extensibility(open))) NSFindPanelSubstringMatchType : NSUInteger;

typedef enum NSFindPanelSubstringMatchType NSFindPanelSubstringMatchType;

enum NSFindPanelSubstringMatchType : NSUInteger {
 NSFindPanelSubstringMatchTypeContains = 0,
 NSFindPanelSubstringMatchTypeStartsWith = 1,
 NSFindPanelSubstringMatchTypeFullWord = 2,
 NSFindPanelSubstringMatchTypeEndsWith = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.DropOperation"))) NSTableViewDropOperation : NSUInteger;
typedef enum NSTableViewDropOperation NSTableViewDropOperation __attribute__((swift_name("NSTableView.DropOperation")));
enum __attribute__((swift_name("NSTableView.DropOperation"))) NSTableViewDropOperation : NSUInteger {
 NSTableViewDropOn ,
 NSTableViewDropAbove
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.ColumnAutoresizingStyle"))) NSTableViewColumnAutoresizingStyle : NSUInteger;
typedef enum NSTableViewColumnAutoresizingStyle NSTableViewColumnAutoresizingStyle __attribute__((swift_name("NSTableView.ColumnAutoresizingStyle")));
enum __attribute__((swift_name("NSTableView.ColumnAutoresizingStyle"))) NSTableViewColumnAutoresizingStyle : NSUInteger {
 NSTableViewNoColumnAutoresizing = 0,
 NSTableViewUniformColumnAutoresizingStyle ,
 NSTableViewSequentialColumnAutoresizingStyle ,
 NSTableViewReverseSequentialColumnAutoresizingStyle ,
 NSTableViewLastColumnOnlyAutoresizingStyle ,
 NSTableViewFirstColumnOnlyAutoresizingStyle
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.GridLineStyle"))) NSTableViewGridLineStyle : NSUInteger;
typedef enum NSTableViewGridLineStyle NSTableViewGridLineStyle __attribute__((swift_name("NSTableView.GridLineStyle")));
enum __attribute__((swift_name("NSTableView.GridLineStyle"))) NSTableViewGridLineStyle : NSUInteger {
 NSTableViewGridNone = 0,
 NSTableViewSolidVerticalGridLineMask = 1 << 0,
 NSTableViewSolidHorizontalGridLineMask = 1 << 1,
 NSTableViewDashedHorizontalGridLineMask = 1 << 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.RowSizeStyle"))) NSTableViewRowSizeStyle : NSInteger;
typedef enum NSTableViewRowSizeStyle NSTableViewRowSizeStyle __attribute__((swift_name("NSTableView.RowSizeStyle")));
enum __attribute__((swift_name("NSTableView.RowSizeStyle"))) NSTableViewRowSizeStyle : NSInteger {
 NSTableViewRowSizeStyleDefault = -1,
 NSTableViewRowSizeStyleCustom = 0,
 NSTableViewRowSizeStyleSmall = 1,
 NSTableViewRowSizeStyleMedium = 2,
 NSTableViewRowSizeStyleLarge = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.Style"))) NSTableViewStyle : NSInteger;
typedef enum NSTableViewStyle NSTableViewStyle __attribute__((swift_name("NSTableView.Style")));
enum __attribute__((swift_name("NSTableView.Style"))) NSTableViewStyle : NSInteger {
 NSTableViewStyleAutomatic ,
 NSTableViewStyleFullWidth ,
 NSTableViewStyleInset ,
 NSTableViewStyleSourceList ,
 NSTableViewStylePlain
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.SelectionHighlightStyle"))) NSTableViewSelectionHighlightStyle : NSInteger;
typedef enum NSTableViewSelectionHighlightStyle NSTableViewSelectionHighlightStyle __attribute__((swift_name("NSTableView.SelectionHighlightStyle")));
enum __attribute__((swift_name("NSTableView.SelectionHighlightStyle"))) NSTableViewSelectionHighlightStyle : NSInteger {
 NSTableViewSelectionHighlightStyleNone = -1,
 NSTableViewSelectionHighlightStyleRegular = 0,
 NSTableViewSelectionHighlightStyleSourceList = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.DraggingDestinationFeedbackStyle"))) NSTableViewDraggingDestinationFeedbackStyle : NSInteger;
typedef enum NSTableViewDraggingDestinationFeedbackStyle NSTableViewDraggingDestinationFeedbackStyle __attribute__((swift_name("NSTableView.DraggingDestinationFeedbackStyle")));
enum __attribute__((swift_name("NSTableView.DraggingDestinationFeedbackStyle"))) NSTableViewDraggingDestinationFeedbackStyle : NSInteger {
 NSTableViewDraggingDestinationFeedbackStyleNone = -1,
 NSTableViewDraggingDestinationFeedbackStyleRegular = 0,
 NSTableViewDraggingDestinationFeedbackStyleSourceList = 1,
 NSTableViewDraggingDestinationFeedbackStyleGap = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.RowActionEdge"))) NSTableRowActionEdge : NSInteger;
typedef enum NSTableRowActionEdge NSTableRowActionEdge __attribute__((swift_name("NSTableView.RowActionEdge")));
enum __attribute__((swift_name("NSTableView.RowActionEdge"))) NSTableRowActionEdge : NSInteger {
 NSTableRowActionEdgeLeading ,
 NSTableRowActionEdgeTrailing
};

typedef NSString *NSTableViewAutosaveName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSTableView.AutosaveName")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableView.AnimationOptions"))) NSTableViewAnimationOptions : NSUInteger;
typedef enum NSTableViewAnimationOptions NSTableViewAnimationOptions __attribute__((swift_name("NSTableView.AnimationOptions")));
enum __attribute__((swift_name("NSTableView.AnimationOptions"))) NSTableViewAnimationOptions : NSUInteger {
 NSTableViewAnimationEffectNone = 0,
 NSTableViewAnimationEffectFade = 1,
 NSTableViewAnimationEffectGap = 2,
 NSTableViewAnimationSlideUp = 16,
 NSTableViewAnimationSlideDown = 32,
 NSTableViewAnimationSlideLeft = 48,
 NSTableViewAnimationSlideRight = 64
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableColumn.ResizingOptions"))) NSTableColumnResizingOptions : NSUInteger;
typedef enum NSTableColumnResizingOptions NSTableColumnResizingOptions __attribute__((swift_name("NSTableColumn.ResizingOptions")));
enum __attribute__((swift_name("NSTableColumn.ResizingOptions"))) NSTableColumnResizingOptions : NSUInteger {
 NSTableColumnNoResizing = 0,
 NSTableColumnAutoresizingMask = (1 << 0),
 NSTableColumnUserResizingMask = (1 << 1)
};

typedef NSTableRowView * _Nonnull (^NSTableViewDiffableDataSourceRowProvider)(NSTableView * _Nonnull __strong, NSInteger, id _Nonnull __strong);

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTableViewRowAction.Style"))) NSTableViewRowActionStyle : NSInteger;
typedef enum NSTableViewRowActionStyle NSTableViewRowActionStyle __attribute__((swift_name("NSTableViewRowAction.Style")));
enum __attribute__((swift_name("NSTableViewRowAction.Style"))) NSTableViewRowActionStyle : NSInteger {
 NSTableViewRowActionStyleRegular ,
 NSTableViewRowActionStyleDestructive
};

enum {
 NSOutlineViewDropOnItemIndex = -1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextSelection.Granularity"))) NSTextSelectionGranularity : NSInteger;
typedef enum NSTextSelectionGranularity NSTextSelectionGranularity __attribute__((swift_name("NSTextSelection.Granularity")));
enum __attribute__((swift_name("NSTextSelection.Granularity"))) NSTextSelectionGranularity : NSInteger {
 NSTextSelectionGranularityCharacter,
 NSTextSelectionGranularityWord,
 NSTextSelectionGranularityParagraph,
 NSTextSelectionGranularityLine,
 NSTextSelectionGranularitySentence
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextSelection.Affinity"))) NSTextSelectionAffinity : NSInteger;
typedef enum NSTextSelectionAffinity NSTextSelectionAffinity __attribute__((swift_name("NSTextSelection.Affinity")));
enum __attribute__((swift_name("NSTextSelection.Affinity"))) NSTextSelectionAffinity : NSInteger {
 NSTextSelectionAffinityUpstream = 0,
 NSTextSelectionAffinityDownstream = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextSelectionNavigation.Direction"))) NSTextSelectionNavigationDirection : NSInteger;
typedef enum NSTextSelectionNavigationDirection NSTextSelectionNavigationDirection __attribute__((swift_name("NSTextSelectionNavigation.Direction")));
enum __attribute__((swift_name("NSTextSelectionNavigation.Direction"))) NSTextSelectionNavigationDirection : NSInteger {
 NSTextSelectionNavigationDirectionForward,
 NSTextSelectionNavigationDirectionBackward,
 NSTextSelectionNavigationDirectionRight,
 NSTextSelectionNavigationDirectionLeft,
 NSTextSelectionNavigationDirectionUp,
 NSTextSelectionNavigationDirectionDown
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextSelectionNavigation.Destination"))) NSTextSelectionNavigationDestination : NSInteger;
typedef enum NSTextSelectionNavigationDestination NSTextSelectionNavigationDestination __attribute__((swift_name("NSTextSelectionNavigation.Destination")));
enum __attribute__((swift_name("NSTextSelectionNavigation.Destination"))) NSTextSelectionNavigationDestination : NSInteger {
 NSTextSelectionNavigationDestinationCharacter,
 NSTextSelectionNavigationDestinationWord,
 NSTextSelectionNavigationDestinationLine,
 NSTextSelectionNavigationDestinationSentence,
 NSTextSelectionNavigationDestinationParagraph,
 NSTextSelectionNavigationDestinationContainer,
 NSTextSelectionNavigationDestinationDocument
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextSelectionNavigation.Modifier"))) NSTextSelectionNavigationModifier : NSUInteger;
typedef enum NSTextSelectionNavigationModifier NSTextSelectionNavigationModifier __attribute__((swift_name("NSTextSelectionNavigation.Modifier")));
enum __attribute__((swift_name("NSTextSelectionNavigation.Modifier"))) NSTextSelectionNavigationModifier : NSUInteger {
 NSTextSelectionNavigationModifierExtend = (1 << 0),
 NSTextSelectionNavigationModifierVisual = (1 << 1),
 NSTextSelectionNavigationModifierMultiple = (1 << 2)
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextSelectionNavigation.WritingDirection"))) NSTextSelectionNavigationWritingDirection : NSInteger;
typedef enum NSTextSelectionNavigationWritingDirection NSTextSelectionNavigationWritingDirection __attribute__((swift_name("NSTextSelectionNavigation.WritingDirection")));
enum __attribute__((swift_name("NSTextSelectionNavigation.WritingDirection"))) NSTextSelectionNavigationWritingDirection : NSInteger {
 NSTextSelectionNavigationWritingDirectionLeftToRight = 0,
 NSTextSelectionNavigationWritingDirectionRightToLeft = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextSelectionNavigation.LayoutOrientation"))) NSTextSelectionNavigationLayoutOrientation : NSInteger;
typedef enum NSTextSelectionNavigationLayoutOrientation NSTextSelectionNavigationLayoutOrientation __attribute__((swift_name("NSTextSelectionNavigation.LayoutOrientation")));
enum __attribute__((swift_name("NSTextSelectionNavigation.LayoutOrientation"))) NSTextSelectionNavigationLayoutOrientation : NSInteger {
 NSTextSelectionNavigationLayoutOrientationHorizontal = 0,
 NSTextSelectionNavigationLayoutOrientationVertical = 1
};

enum __attribute__((enum_extensibility(open))) NSTextSelectionMode : NSInteger;

typedef enum NSTextSelectionMode NSTextSelectionMode;

enum __attribute__((swift_name("NSTextSelectionManager.Mode"))) NSTextSelectionMode : NSInteger {
 NSTextSelectionModeEditable ,
 NSTextSelectionModeSelectable ,
 NSTextSelectionModeNonInteractive
};

enum : NSInteger {
 NSStringDrawingOptionsResolvesNaturalAlignmentWithBaseWritingDirection = 512,
 NSStringDrawingDisableScreenFontSubstitution = 4,
 NSStringDrawingOneShot = 16
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSRulerView.Orientation"))) NSRulerOrientation : NSUInteger;
typedef enum NSRulerOrientation NSRulerOrientation __attribute__((swift_name("NSRulerView.Orientation")));
enum __attribute__((swift_name("NSRulerView.Orientation"))) NSRulerOrientation : NSUInteger {
 NSHorizontalRuler ,
 NSVerticalRuler
};

typedef NSString *NSRulerViewUnitName __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSRulerView.UnitName")));
enum {
 NSNoInterfaceStyle = 0,
 NSNextStepInterfaceStyle = 1,
 NSWindows95InterfaceStyle = 2,
 NSMacintoshInterfaceStyle = 3
};

typedef NSUInteger NSInterfaceStyle;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSProgressIndicator.Style"))) NSProgressIndicatorStyle : NSUInteger;
typedef enum NSProgressIndicatorStyle NSProgressIndicatorStyle __attribute__((swift_name("NSProgressIndicator.Style")));
enum __attribute__((swift_name("NSProgressIndicator.Style"))) NSProgressIndicatorStyle : NSUInteger {
 NSProgressIndicatorStyleBar = 0,
 NSProgressIndicatorStyleSpinning = 1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSProgressIndicator.Thickness"))) NSProgressIndicatorThickness : NSUInteger;
typedef enum NSProgressIndicatorThickness NSProgressIndicatorThickness __attribute__((swift_name("NSProgressIndicator.Thickness")));
enum __attribute__((swift_name("NSProgressIndicator.Thickness"))) NSProgressIndicatorThickness : NSUInteger {
 NSProgressIndicatorPreferredThickness = 14,
 NSProgressIndicatorPreferredSmallThickness = 10,
 NSProgressIndicatorPreferredLargeThickness = 18,
 NSProgressIndicatorPreferredAquaThickness = 12
};

static const NSProgressIndicatorStyle NSProgressIndicatorBarStyle = NSProgressIndicatorStyleBar;

static const NSProgressIndicatorStyle NSProgressIndicatorSpinningStyle = NSProgressIndicatorStyleSpinning;

static const NSAppKitVersion NSAppKitVersionNumberWithDirectionalTabs = 631.;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTabView.TabType"))) NSTabViewType : NSUInteger;
typedef enum NSTabViewType NSTabViewType __attribute__((swift_name("NSTabView.TabType")));
enum __attribute__((swift_name("NSTabView.TabType"))) NSTabViewType : NSUInteger {
 NSTopTabsBezelBorder = 0,
 NSLeftTabsBezelBorder = 1,
 NSBottomTabsBezelBorder = 2,
 NSRightTabsBezelBorder = 3,
 NSNoTabsBezelBorder = 4,
 NSNoTabsLineBorder = 5,
 NSNoTabsNoBorder = 6
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTabView.TabPosition"))) NSTabPosition : NSUInteger;
typedef enum NSTabPosition NSTabPosition __attribute__((swift_name("NSTabView.TabPosition")));
enum __attribute__((swift_name("NSTabView.TabPosition"))) NSTabPosition : NSUInteger {
 NSTabPositionNone = 0,
 NSTabPositionTop = 1,
 NSTabPositionLeft = 2,
 NSTabPositionBottom = 3,
 NSTabPositionRight = 4
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTabView.TabViewBorderType"))) NSTabViewBorderType : NSUInteger;
typedef enum NSTabViewBorderType NSTabViewBorderType __attribute__((swift_name("NSTabView.TabViewBorderType")));
enum __attribute__((swift_name("NSTabView.TabViewBorderType"))) NSTabViewBorderType : NSUInteger {
 NSTabViewBorderTypeNone = 0,
 NSTabViewBorderTypeLine = 1,
 NSTabViewBorderTypeBezel = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTabViewController.TabStyle"))) NSTabViewControllerTabStyle : NSInteger;
typedef enum NSTabViewControllerTabStyle NSTabViewControllerTabStyle __attribute__((swift_name("NSTabViewController.TabStyle")));
enum __attribute__((swift_name("NSTabViewController.TabStyle"))) NSTabViewControllerTabStyle : NSInteger {
 NSTabViewControllerTabStyleSegmentedControlOnTop = 0,
 NSTabViewControllerTabStyleSegmentedControlOnBottom ,
 NSTabViewControllerTabStyleToolbar ,
 NSTabViewControllerTabStyleUnspecified = -1
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTabViewItem.State"))) NSTabState : NSUInteger;
typedef enum NSTabState NSTabState __attribute__((swift_name("NSTabViewItem.State")));
enum __attribute__((swift_name("NSTabViewItem.State"))) NSTabState : NSUInteger {
 NSSelectedTab = 0,
 NSBackgroundTab = 1,
 NSPressedTab = 2
};

static const CGFloat NSVariableStatusItemLength = -1.;

static const CGFloat NSSquareStatusItemLength = -2.;

typedef NSString *NSStatusItemAutosaveName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSStatusItem.AutosaveName")));
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSStatusItem.Behavior"))) NSStatusItemBehavior : NSUInteger;
typedef enum NSStatusItemBehavior NSStatusItemBehavior __attribute__((swift_name("NSStatusItem.Behavior")));
enum __attribute__((swift_name("NSStatusItem.Behavior"))) NSStatusItemBehavior : NSUInteger {
 NSStatusItemBehaviorRemovalAllowed = (1 << 1),
 NSStatusItemBehaviorTerminationOnRemoval = (1 << 2)
};

typedef NSString *NSSoundName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSSound.Name")));
typedef NSString *NSSoundPlaybackDeviceIdentifier __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSSound.PlaybackDeviceIdentifier")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSDrawer.State"))) NSDrawerState : NSUInteger;
typedef enum NSDrawerState NSDrawerState __attribute__((swift_name("NSDrawer.State")));
enum __attribute__((swift_name("NSDrawer.State"))) NSDrawerState : NSUInteger {
 NSDrawerClosedState = 0,
 NSDrawerOpeningState = 1,
 NSDrawerOpenState = 2,
 NSDrawerClosingState = 3
};

enum __attribute__((enum_extensibility(open))) NSOpenGLGlobalOption : uint32_t;

typedef enum NSOpenGLGlobalOption NSOpenGLGlobalOption;

enum NSOpenGLGlobalOption : uint32_t {
 NSOpenGLGOFormatCacheSize = 501,
 NSOpenGLGOClearFormatCache = 502,
 NSOpenGLGORetainRenderers = 503,
 NSOpenGLGOUseBuildCache = 506,
 NSOpenGLGOResetLibrary = 504
};

enum {
 NSOpenGLPFAAllRenderers = 1,
 NSOpenGLPFATripleBuffer = 3,
 NSOpenGLPFADoubleBuffer = 5,
 NSOpenGLPFAAuxBuffers = 7,
 NSOpenGLPFAColorSize = 8,
 NSOpenGLPFAAlphaSize = 11,
 NSOpenGLPFADepthSize = 12,
 NSOpenGLPFAStencilSize = 13,
 NSOpenGLPFAAccumSize = 14,
 NSOpenGLPFAMinimumPolicy = 51,
 NSOpenGLPFAMaximumPolicy = 52,
 NSOpenGLPFASampleBuffers = 55,
 NSOpenGLPFASamples = 56,
 NSOpenGLPFAAuxDepthStencil = 57,
 NSOpenGLPFAColorFloat = 58,
 NSOpenGLPFAMultisample = 59,
 NSOpenGLPFASupersample = 60,
 NSOpenGLPFASampleAlpha = 61,
 NSOpenGLPFARendererID = 70,
 NSOpenGLPFANoRecovery = 72,
 NSOpenGLPFAAccelerated = 73,
 NSOpenGLPFAClosestPolicy = 74,
 NSOpenGLPFABackingStore = 76,
 NSOpenGLPFAScreenMask = 84,
 NSOpenGLPFAAllowOfflineRenderers = 96,
 NSOpenGLPFAAcceleratedCompute = 97,
 NSOpenGLPFAOpenGLProfile = 99,
 NSOpenGLPFAVirtualScreenCount = 128,
 NSOpenGLPFAStereo = 6,
 NSOpenGLPFAOffScreen = 53,
 NSOpenGLPFAFullScreen = 54,
 NSOpenGLPFASingleRenderer = 71,
 NSOpenGLPFARobust = 75,
 NSOpenGLPFAMPSafe = 78,
 NSOpenGLPFAWindow = 80,
 NSOpenGLPFAMultiScreen = 81,
 NSOpenGLPFACompliant = 83,
 NSOpenGLPFAPixelBuffer = 90,
 NSOpenGLPFARemotePixelBuffer = 91
};

typedef uint32_t NSOpenGLPixelFormatAttribute;

enum {
 NSOpenGLProfileVersionLegacy = 4096,
 NSOpenGLProfileVersion3_2Core = 12800,
 NSOpenGLProfileVersion4_1Core = 16640
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSOpenGLContext.Parameter"))) NSOpenGLContextParameter : NSInteger;
typedef enum NSOpenGLContextParameter NSOpenGLContextParameter __attribute__((swift_name("NSOpenGLContext.Parameter")));
enum __attribute__((swift_name("NSOpenGLContext.Parameter"))) NSOpenGLContextParameter : NSInteger {
 NSOpenGLContextParameterSwapInterval = 222,
 NSOpenGLContextParameterSurfaceOrder = 235,
 NSOpenGLContextParameterSurfaceOpacity = 236,
 NSOpenGLContextParameterSurfaceBackingSize = 304,
 NSOpenGLContextParameterReclaimResources = 308,
 NSOpenGLContextParameterCurrentRendererID = 309,
 NSOpenGLContextParameterGPUVertexProcessing = 310,
 NSOpenGLContextParameterGPUFragmentProcessing = 311,
 NSOpenGLContextParameterHasDrawable = 314,
 NSOpenGLContextParameterMPSwapsInFlight = 315,
 NSOpenGLContextParameterSwapRectangle = 200,
 NSOpenGLContextParameterSwapRectangleEnable = 201,
 NSOpenGLContextParameterRasterizationEnable = 221,
 NSOpenGLContextParameterStateValidation = 301,
 NSOpenGLContextParameterSurfaceSurfaceVolatile = 306
};

static const NSOpenGLContextParameter NSOpenGLCPSwapInterval = NSOpenGLContextParameterSwapInterval;

static const NSOpenGLContextParameter NSOpenGLCPSurfaceOrder = NSOpenGLContextParameterSurfaceOrder;

static const NSOpenGLContextParameter NSOpenGLCPSurfaceOpacity = NSOpenGLContextParameterSurfaceOpacity;

static const NSOpenGLContextParameter NSOpenGLCPSurfaceBackingSize = NSOpenGLContextParameterSurfaceBackingSize;

static const NSOpenGLContextParameter NSOpenGLCPReclaimResources = NSOpenGLContextParameterReclaimResources;

static const NSOpenGLContextParameter NSOpenGLCPCurrentRendererID = NSOpenGLContextParameterCurrentRendererID;

static const NSOpenGLContextParameter NSOpenGLCPGPUVertexProcessing = NSOpenGLContextParameterGPUVertexProcessing;

static const NSOpenGLContextParameter NSOpenGLCPGPUFragmentProcessing = NSOpenGLContextParameterGPUFragmentProcessing;

static const NSOpenGLContextParameter NSOpenGLCPHasDrawable = NSOpenGLContextParameterHasDrawable;

static const NSOpenGLContextParameter NSOpenGLCPMPSwapsInFlight = NSOpenGLContextParameterMPSwapsInFlight;

static const NSOpenGLContextParameter NSOpenGLCPSwapRectangle = NSOpenGLContextParameterSwapRectangle;

static const NSOpenGLContextParameter NSOpenGLCPSwapRectangleEnable = NSOpenGLContextParameterSwapRectangleEnable;

static const NSOpenGLContextParameter NSOpenGLCPRasterizationEnable = NSOpenGLContextParameterRasterizationEnable;

static const NSOpenGLContextParameter NSOpenGLCPStateValidation = NSOpenGLContextParameterStateValidation;

static const NSOpenGLContextParameter NSOpenGLCPSurfaceSurfaceVolatile = NSOpenGLContextParameterSurfaceSurfaceVolatile;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSToolbarItemGroup.SelectionMode"))) NSToolbarItemGroupSelectionMode : NSInteger;
typedef enum NSToolbarItemGroupSelectionMode NSToolbarItemGroupSelectionMode __attribute__((swift_name("NSToolbarItemGroup.SelectionMode")));
enum __attribute__((swift_name("NSToolbarItemGroup.SelectionMode"))) NSToolbarItemGroupSelectionMode : NSInteger {
 NSToolbarItemGroupSelectionModeSelectOne = 0,
 NSToolbarItemGroupSelectionModeSelectAny = 1,
 NSToolbarItemGroupSelectionModeMomentary = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSToolbarItemGroup.ControlRepresentation"))) NSToolbarItemGroupControlRepresentation : NSInteger;
typedef enum NSToolbarItemGroupControlRepresentation NSToolbarItemGroupControlRepresentation __attribute__((swift_name("NSToolbarItemGroup.ControlRepresentation")));
enum __attribute__((swift_name("NSToolbarItemGroup.ControlRepresentation"))) NSToolbarItemGroupControlRepresentation : NSInteger {
 NSToolbarItemGroupControlRepresentationAutomatic,
 NSToolbarItemGroupControlRepresentationExpanded,
 NSToolbarItemGroupControlRepresentationCollapsed
};

enum __attribute__((enum_extensibility(open))) NSToolbarItemGroupRole : NSInteger;

typedef enum NSToolbarItemGroupRole NSToolbarItemGroupRole;

enum __attribute__((swift_name("NSToolbarItemGroup.Role"))) NSToolbarItemGroupRole : NSInteger {
 NSToolbarItemGroupRoleAutomatic = 0,
 NSToolbarItemGroupRoleTabs = 1,
 NSToolbarItemGroupRoleValueSelection = 2
};

enum __attribute__((enum_extensibility(open))) NSCharacterCollection : NSUInteger;

typedef enum NSCharacterCollection NSCharacterCollection;

enum NSCharacterCollection : NSUInteger {
 NSIdentityMappingCharacterCollection = 0,
 NSAdobeCNS1CharacterCollection = 1,
 NSAdobeGB1CharacterCollection = 2,
 NSAdobeJapan1CharacterCollection = 3,
 NSAdobeJapan2CharacterCollection = 4,
 NSAdobeKorea1CharacterCollection = 5
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) NSTypesetterControlCharacterAction : NSUInteger;

typedef enum NSTypesetterControlCharacterAction NSTypesetterControlCharacterAction;

enum NSTypesetterControlCharacterAction : NSUInteger {
 NSTypesetterZeroAdvancementAction = (1 << 0),
 NSTypesetterWhitespaceAction = (1 << 1),
 NSTypesetterHorizontalTabAction = (1 << 2),
 NSTypesetterLineBreakAction = (1 << 3),
 NSTypesetterParagraphBreakAction = (1 << 4),
 NSTypesetterContainerBreakAction = (1 << 5)
};

typedef NSString *NSSearchFieldRecentsAutosaveName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSSearchField.RecentsAutosaveName")));
static const NSInteger NSSearchFieldRecentsTitleMenuItemTag = 1000;

static const NSInteger NSSearchFieldRecentsMenuItemTag = 1001;

static const NSInteger NSSearchFieldClearRecentsMenuItemTag = 1002;

static const NSInteger NSSearchFieldNoRecentsMenuItemTag = 1003;

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextList.Options"))) NSTextListOptions : NSUInteger;
typedef enum NSTextListOptions NSTextListOptions __attribute__((swift_name("NSTextList.Options")));
enum __attribute__((swift_name("NSTextList.Options"))) NSTextListOptions : NSUInteger {
 NSTextListPrependEnclosingMarker = (1 << 0)
};

typedef NSString *NSTextListMarkerFormat __attribute__((swift_wrapper(struct))) __attribute__((swift_name("NSTextList.MarkerFormat")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextBlock.ValueType"))) NSTextBlockValueType : NSInteger;
typedef enum NSTextBlockValueType NSTextBlockValueType __attribute__((swift_name("NSTextBlock.ValueType")));
enum __attribute__((swift_name("NSTextBlock.ValueType"))) NSTextBlockValueType : NSInteger {
 NSTextBlockValueTypeAbsolute = 0,
 NSTextBlockValueTypePercentage = 1,
 NSTextBlockAbsoluteValueType __attribute__((swift_name("absoluteValueType"))) = NSTextBlockValueTypeAbsolute,
 NSTextBlockPercentageValueType __attribute__((swift_name("percentageValueType"))) = NSTextBlockValueTypePercentage
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextBlock.Dimension"))) NSTextBlockDimension : NSInteger;
typedef enum NSTextBlockDimension NSTextBlockDimension __attribute__((swift_name("NSTextBlock.Dimension")));
enum __attribute__((swift_name("NSTextBlock.Dimension"))) NSTextBlockDimension : NSInteger {
 NSTextBlockDimensionWidth = 0,
 NSTextBlockDimensionMinimumWidth = 1,
 NSTextBlockDimensionMaximumWidth = 2,
 NSTextBlockDimensionHeight = 4,
 NSTextBlockDimensionMinimumHeight = 5,
 NSTextBlockDimensionMaximumHeight = 6,
 NSTextBlockWidth = NSTextBlockDimensionWidth,
 NSTextBlockMinimumWidth = NSTextBlockDimensionMinimumWidth,
 NSTextBlockMaximumWidth = NSTextBlockDimensionMaximumWidth,
 NSTextBlockHeight = NSTextBlockDimensionHeight,
 NSTextBlockMinimumHeight = NSTextBlockDimensionMinimumHeight,
 NSTextBlockMaximumHeight = NSTextBlockDimensionMaximumHeight
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextBlock.Layer"))) NSTextBlockLayer : NSInteger;
typedef enum NSTextBlockLayer NSTextBlockLayer __attribute__((swift_name("NSTextBlock.Layer")));
enum __attribute__((swift_name("NSTextBlock.Layer"))) NSTextBlockLayer : NSInteger {
 NSTextBlockLayerPadding = -1,
 NSTextBlockLayerBorder = 0,
 NSTextBlockLayerMargin = 1,
 NSTextBlockPadding = NSTextBlockLayerPadding,
 NSTextBlockBorder = NSTextBlockLayerBorder,
 NSTextBlockMargin = NSTextBlockLayerMargin
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextBlock.VerticalAlignment"))) NSTextBlockVerticalAlignment : NSInteger;
typedef enum NSTextBlockVerticalAlignment NSTextBlockVerticalAlignment __attribute__((swift_name("NSTextBlock.VerticalAlignment")));
enum __attribute__((swift_name("NSTextBlock.VerticalAlignment"))) NSTextBlockVerticalAlignment : NSInteger {
 NSTextBlockVerticalAlignmentTop = 0,
 NSTextBlockVerticalAlignmentMiddle = 1,
 NSTextBlockVerticalAlignmentBottom = 2,
 NSTextBlockVerticalAlignmentBaseline = 3,
 NSTextBlockTopAlignment __attribute__((swift_name("topAlignment"))) = NSTextBlockVerticalAlignmentTop,
 NSTextBlockMiddleAlignment __attribute__((swift_name("middleAlignment"))) = NSTextBlockVerticalAlignmentMiddle,
 NSTextBlockBottomAlignment __attribute__((swift_name("bottomAlignment"))) = NSTextBlockVerticalAlignmentBottom,
 NSTextBlockBaselineAlignment __attribute__((swift_name("baselineAlignment"))) = NSTextBlockVerticalAlignmentBaseline
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextTable.LayoutAlgorithm"))) NSTextTableLayoutAlgorithm : NSInteger;
typedef enum NSTextTableLayoutAlgorithm NSTextTableLayoutAlgorithm __attribute__((swift_name("NSTextTable.LayoutAlgorithm")));
enum __attribute__((swift_name("NSTextTable.LayoutAlgorithm"))) NSTextTableLayoutAlgorithm : NSInteger {
 NSTextTableLayoutAlgorithmAutomatic = 0,
 NSTextTableLayoutAlgorithmFixed = 1,
 NSTextTableAutomaticLayoutAlgorithm __attribute__((swift_name("automaticLayoutAlgorithm"))) = NSTextTableLayoutAlgorithmAutomatic,
 NSTextTableFixedLayoutAlgorithm __attribute__((swift_name("fixedLayoutAlgorithm"))) = NSTextTableLayoutAlgorithmFixed
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSDatePicker.Style"))) NSDatePickerStyle : NSUInteger;
typedef enum NSDatePickerStyle NSDatePickerStyle __attribute__((swift_name("NSDatePicker.Style")));
enum __attribute__((swift_name("NSDatePicker.Style"))) NSDatePickerStyle : NSUInteger {
 NSDatePickerStyleTextFieldAndStepper = 0,
 NSDatePickerStyleClockAndCalendar = 1,
 NSDatePickerStyleTextField = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSDatePicker.Mode"))) NSDatePickerMode : NSUInteger;
typedef enum NSDatePickerMode NSDatePickerMode __attribute__((swift_name("NSDatePicker.Mode")));
enum __attribute__((swift_name("NSDatePicker.Mode"))) NSDatePickerMode : NSUInteger {
 NSDatePickerModeSingle = 0,
 NSDatePickerModeRange = 1
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSDatePicker.ElementFlags"))) NSDatePickerElementFlags : NSUInteger;
typedef enum NSDatePickerElementFlags NSDatePickerElementFlags __attribute__((swift_name("NSDatePicker.ElementFlags")));
enum __attribute__((swift_name("NSDatePicker.ElementFlags"))) NSDatePickerElementFlags : NSUInteger {
 NSDatePickerElementFlagHourMinute = 12,
 NSDatePickerElementFlagHourMinuteSecond = 14,
 NSDatePickerElementFlagTimeZone = 16,
 NSDatePickerElementFlagYearMonth = 192,
 NSDatePickerElementFlagYearMonthDay = 224,
 NSDatePickerElementFlagEra = 256
};

static const NSDatePickerStyle NSTextFieldAndStepperDatePickerStyle = NSDatePickerStyleTextFieldAndStepper;

static const NSDatePickerStyle NSClockAndCalendarDatePickerStyle = NSDatePickerStyleClockAndCalendar;

static const NSDatePickerStyle NSTextFieldDatePickerStyle = NSDatePickerStyleTextField;

static const NSDatePickerMode NSSingleDateMode = NSDatePickerModeSingle;

static const NSDatePickerMode NSRangeDateMode = NSDatePickerModeRange;

static const NSDatePickerElementFlags NSHourMinuteDatePickerElementFlag = NSDatePickerElementFlagHourMinute;

static const NSDatePickerElementFlags NSHourMinuteSecondDatePickerElementFlag = NSDatePickerElementFlagHourMinuteSecond;

static const NSDatePickerElementFlags NSTimeZoneDatePickerElementFlag = NSDatePickerElementFlagTimeZone;

static const NSDatePickerElementFlags NSYearMonthDatePickerElementFlag = NSDatePickerElementFlagYearMonth;

static const NSDatePickerElementFlags NSYearMonthDayDatePickerElementFlag = NSDatePickerElementFlagYearMonthDay;

static const NSDatePickerElementFlags NSEraDatePickerElementFlag = NSDatePickerElementFlagEra;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLevelIndicator.Style"))) NSLevelIndicatorStyle : NSUInteger;
typedef enum NSLevelIndicatorStyle NSLevelIndicatorStyle __attribute__((swift_name("NSLevelIndicator.Style")));
enum __attribute__((swift_name("NSLevelIndicator.Style"))) NSLevelIndicatorStyle : NSUInteger {
 NSLevelIndicatorStyleRelevancy ,
 NSLevelIndicatorStyleContinuousCapacity ,
 NSLevelIndicatorStyleDiscreteCapacity ,
 NSLevelIndicatorStyleRating
};

static const NSLevelIndicatorStyle NSRelevancyLevelIndicatorStyle = NSLevelIndicatorStyleRelevancy;

static const NSLevelIndicatorStyle NSContinuousCapacityLevelIndicatorStyle = NSLevelIndicatorStyleContinuousCapacity;

static const NSLevelIndicatorStyle NSDiscreteCapacityLevelIndicatorStyle = NSLevelIndicatorStyleDiscreteCapacity;

static const NSLevelIndicatorStyle NSRatingLevelIndicatorStyle = NSLevelIndicatorStyleRating;

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSLevelIndicator.PlaceholderVisibility"))) NSLevelIndicatorPlaceholderVisibility : NSInteger;
typedef enum NSLevelIndicatorPlaceholderVisibility NSLevelIndicatorPlaceholderVisibility __attribute__((swift_name("NSLevelIndicator.PlaceholderVisibility")));
enum __attribute__((swift_name("NSLevelIndicator.PlaceholderVisibility"))) NSLevelIndicatorPlaceholderVisibility : NSInteger {
 NSLevelIndicatorPlaceholderVisibilityAutomatic = 0,
 NSLevelIndicatorPlaceholderVisibilityAlways = 1,
 NSLevelIndicatorPlaceholderVisibilityWhileEditing = 2
};

typedef NSString *NSRuleEditorPredicatePartKey __attribute__((swift_wrapper(enum))) __attribute__((swift_name("NSRuleEditor.PredicatePartKey")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSRuleEditor.NestingMode"))) NSRuleEditorNestingMode : NSUInteger;
typedef enum NSRuleEditorNestingMode NSRuleEditorNestingMode __attribute__((swift_name("NSRuleEditor.NestingMode")));
enum __attribute__((swift_name("NSRuleEditor.NestingMode"))) NSRuleEditorNestingMode : NSUInteger {
 NSRuleEditorNestingModeSingle ,
 NSRuleEditorNestingModeList ,
 NSRuleEditorNestingModeCompound ,
 NSRuleEditorNestingModeSimple
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSRuleEditor.RowType"))) NSRuleEditorRowType : NSUInteger;
typedef enum NSRuleEditorRowType NSRuleEditorRowType __attribute__((swift_name("NSRuleEditor.RowType")));
enum __attribute__((swift_name("NSRuleEditor.RowType"))) NSRuleEditorRowType : NSUInteger {
 NSRuleEditorRowTypeSimple ,
 NSRuleEditorRowTypeCompound
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPathControl.Style"))) NSPathStyle : NSInteger;
typedef enum NSPathStyle NSPathStyle __attribute__((swift_name("NSPathControl.Style")));
enum __attribute__((swift_name("NSPathControl.Style"))) NSPathStyle : NSInteger {
 NSPathStyleStandard ,
 NSPathStylePopUp = 2,
 NSPathStyleNavigationBar = 1
};

typedef NSString *NSPageControllerObjectIdentifier __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSPageController.ObjectIdentifier")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPageController.TransitionStyle"))) NSPageControllerTransitionStyle : NSInteger;
typedef enum NSPageControllerTransitionStyle NSPageControllerTransitionStyle __attribute__((swift_name("NSPageController.TransitionStyle")));
enum __attribute__((swift_name("NSPageController.TransitionStyle"))) NSPageControllerTransitionStyle : NSInteger {
 NSPageControllerTransitionStyleStackHistory ,
 NSPageControllerTransitionStyleStackBook ,
 NSPageControllerTransitionStyleHorizontalStrip
};

typedef NSString *NSTextInputSourceIdentifier __attribute__((swift_bridged_typedef));

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSVisualEffectView.Material"))) NSVisualEffectMaterial : NSInteger;
typedef enum NSVisualEffectMaterial NSVisualEffectMaterial __attribute__((swift_name("NSVisualEffectView.Material")));
enum __attribute__((swift_name("NSVisualEffectView.Material"))) NSVisualEffectMaterial : NSInteger {
 NSVisualEffectMaterialTitlebar = 3,
 NSVisualEffectMaterialSelection = 4,
 NSVisualEffectMaterialMenu = 5,
 NSVisualEffectMaterialPopover = 6,
 NSVisualEffectMaterialSidebar = 7,
 NSVisualEffectMaterialHeaderView = 10,
 NSVisualEffectMaterialSheet = 11,
 NSVisualEffectMaterialWindowBackground = 12,
 NSVisualEffectMaterialHUDWindow = 13,
 NSVisualEffectMaterialFullScreenUI = 15,
 NSVisualEffectMaterialToolTip = 17,
 NSVisualEffectMaterialContentBackground = 18,
 NSVisualEffectMaterialUnderWindowBackground = 21,
 NSVisualEffectMaterialUnderPageBackground = 22,
 NSVisualEffectMaterialAppearanceBased = 0,
 NSVisualEffectMaterialLight = 1,
 NSVisualEffectMaterialDark = 2,
 NSVisualEffectMaterialMediumLight = 8,
 NSVisualEffectMaterialUltraDark = 9
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSVisualEffectView.BlendingMode"))) NSVisualEffectBlendingMode : NSInteger;
typedef enum NSVisualEffectBlendingMode NSVisualEffectBlendingMode __attribute__((swift_name("NSVisualEffectView.BlendingMode")));
enum __attribute__((swift_name("NSVisualEffectView.BlendingMode"))) NSVisualEffectBlendingMode : NSInteger {
 NSVisualEffectBlendingModeBehindWindow ,
 NSVisualEffectBlendingModeWithinWindow
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSVisualEffectView.State"))) NSVisualEffectState : NSInteger;
typedef enum NSVisualEffectState NSVisualEffectState __attribute__((swift_name("NSVisualEffectView.State")));
enum __attribute__((swift_name("NSVisualEffectView.State"))) NSVisualEffectState : NSInteger {
 NSVisualEffectStateFollowsWindowActiveState ,
 NSVisualEffectStateActive ,
 NSVisualEffectStateInactive
};

typedef NSString *NSDataAssetName __attribute__((swift_bridged_typedef)) __attribute__((swift_name("NSDataAsset.Name")));
enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSHapticFeedbackManager.FeedbackPattern"))) NSHapticFeedbackPattern : NSInteger;
typedef enum NSHapticFeedbackPattern NSHapticFeedbackPattern __attribute__((swift_name("NSHapticFeedbackManager.FeedbackPattern")));
enum __attribute__((swift_name("NSHapticFeedbackManager.FeedbackPattern"))) NSHapticFeedbackPattern : NSInteger {
 NSHapticFeedbackPatternGeneric = 0,
 NSHapticFeedbackPatternAlignment ,
 NSHapticFeedbackPatternLevelChange
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSHapticFeedbackManager.PerformanceTime"))) NSHapticFeedbackPerformanceTime : NSUInteger;
typedef enum NSHapticFeedbackPerformanceTime NSHapticFeedbackPerformanceTime __attribute__((swift_name("NSHapticFeedbackManager.PerformanceTime")));
enum __attribute__((swift_name("NSHapticFeedbackManager.PerformanceTime"))) NSHapticFeedbackPerformanceTime : NSUInteger {
 NSHapticFeedbackPerformanceTimeDefault = 0,
 NSHapticFeedbackPerformanceTimeNow ,
 NSHapticFeedbackPerformanceTimeDrawCompleted
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPickerTouchBarItem.SelectionMode"))) NSPickerTouchBarItemSelectionMode : NSInteger;
typedef enum NSPickerTouchBarItemSelectionMode NSPickerTouchBarItemSelectionMode __attribute__((swift_name("NSPickerTouchBarItem.SelectionMode")));
enum __attribute__((swift_name("NSPickerTouchBarItem.SelectionMode"))) NSPickerTouchBarItemSelectionMode : NSInteger {
 NSPickerTouchBarItemSelectionModeSelectOne = 0,
 NSPickerTouchBarItemSelectionModeSelectAny = 1,
 NSPickerTouchBarItemSelectionModeMomentary = 2
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSPickerTouchBarItem.ControlRepresentation"))) NSPickerTouchBarItemControlRepresentation : NSInteger;
typedef enum NSPickerTouchBarItemControlRepresentation NSPickerTouchBarItemControlRepresentation __attribute__((swift_name("NSPickerTouchBarItem.ControlRepresentation")));
enum __attribute__((swift_name("NSPickerTouchBarItem.ControlRepresentation"))) NSPickerTouchBarItemControlRepresentation : NSInteger {
 NSPickerTouchBarItemControlRepresentationAutomatic = 0,
 NSPickerTouchBarItemControlRepresentationExpanded = 1,
 NSPickerTouchBarItemControlRepresentationCollapsed = 2
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextContentManager.EnumerationOptions"))) NSTextContentManagerEnumerationOptions : NSUInteger;
typedef enum NSTextContentManagerEnumerationOptions NSTextContentManagerEnumerationOptions __attribute__((swift_name("NSTextContentManager.EnumerationOptions")));
enum __attribute__((swift_name("NSTextContentManager.EnumerationOptions"))) NSTextContentManagerEnumerationOptions : NSUInteger {
 NSTextContentManagerEnumerationOptionsNone = 0,
 NSTextContentManagerEnumerationOptionsReverse = (1 << 0)
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextLayoutFragment.EnumerationOptions"))) NSTextLayoutFragmentEnumerationOptions : NSUInteger;
typedef enum NSTextLayoutFragmentEnumerationOptions NSTextLayoutFragmentEnumerationOptions __attribute__((swift_name("NSTextLayoutFragment.EnumerationOptions")));
enum __attribute__((swift_name("NSTextLayoutFragment.EnumerationOptions"))) NSTextLayoutFragmentEnumerationOptions : NSUInteger {
 NSTextLayoutFragmentEnumerationOptionsNone = 0,
 NSTextLayoutFragmentEnumerationOptionsReverse = (1 << 0),
 NSTextLayoutFragmentEnumerationOptionsEstimatesSize = (1 << 1),
 NSTextLayoutFragmentEnumerationOptionsEnsuresLayout = (1 << 2),
 NSTextLayoutFragmentEnumerationOptionsEnsuresExtraLineFragment = (1 << 3)
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextLayoutFragment.State"))) NSTextLayoutFragmentState : NSUInteger;
typedef enum NSTextLayoutFragmentState NSTextLayoutFragmentState __attribute__((swift_name("NSTextLayoutFragment.State")));
enum __attribute__((swift_name("NSTextLayoutFragment.State"))) NSTextLayoutFragmentState : NSUInteger {
 NSTextLayoutFragmentStateNone = 0,
 NSTextLayoutFragmentStateEstimatedUsageBounds = 1,
 NSTextLayoutFragmentStateCalculatedUsageBounds = 2,
 NSTextLayoutFragmentStateLayoutAvailable = 3
};

enum __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextLayoutManager.SegmentType"))) NSTextLayoutManagerSegmentType : NSInteger;
typedef enum NSTextLayoutManagerSegmentType NSTextLayoutManagerSegmentType __attribute__((swift_name("NSTextLayoutManager.SegmentType")));
enum __attribute__((swift_name("NSTextLayoutManager.SegmentType"))) NSTextLayoutManagerSegmentType : NSInteger {
 NSTextLayoutManagerSegmentTypeStandard = 0,
 NSTextLayoutManagerSegmentTypeSelection = 1,
 NSTextLayoutManagerSegmentTypeHighlight = 2
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) __attribute__((swift_name("NSTextLayoutManager.SegmentOptions"))) NSTextLayoutManagerSegmentOptions : NSUInteger;
typedef enum NSTextLayoutManagerSegmentOptions NSTextLayoutManagerSegmentOptions __attribute__((swift_name("NSTextLayoutManager.SegmentOptions")));
enum __attribute__((swift_name("NSTextLayoutManager.SegmentOptions"))) NSTextLayoutManagerSegmentOptions : NSUInteger {
 NSTextLayoutManagerSegmentOptionsNone = 0,
 NSTextLayoutManagerSegmentOptionsRangeNotRequired = (1 << 0),
 NSTextLayoutManagerSegmentOptionsMiddleFragmentsExcluded = (1 << 1),
 NSTextLayoutManagerSegmentOptionsHeadSegmentExtended = (1 << 2),
 NSTextLayoutManagerSegmentOptionsTailSegmentExtended = (1 << 3),
 NSTextLayoutManagerSegmentOptionsUpstreamAffinity = (1 << 4)
};

enum __attribute__((enum_extensibility(open))) NSWritingToolsCoordinatorTextUpdateReason : NSInteger;

typedef enum NSWritingToolsCoordinatorTextUpdateReason NSWritingToolsCoordinatorTextUpdateReason;

enum __attribute__((swift_name("NSWritingToolsCoordinator.TextUpdateReason"))) NSWritingToolsCoordinatorTextUpdateReason : NSInteger {
 NSWritingToolsCoordinatorTextUpdateReasonTyping ,
 NSWritingToolsCoordinatorTextUpdateReasonUndoRedo
};

enum __attribute__((enum_extensibility(open))) NSWritingToolsCoordinatorState : NSInteger;

typedef enum NSWritingToolsCoordinatorState NSWritingToolsCoordinatorState;

enum __attribute__((swift_name("NSWritingToolsCoordinator.State"))) NSWritingToolsCoordinatorState : NSInteger {
 NSWritingToolsCoordinatorStateInactive ,
 NSWritingToolsCoordinatorStateNoninteractive ,
 NSWritingToolsCoordinatorStateInteractiveResting ,
 NSWritingToolsCoordinatorStateInteractiveStreaming
};

enum __attribute__((enum_extensibility(open))) NSWritingToolsCoordinatorTextReplacementReason : NSInteger;

typedef enum NSWritingToolsCoordinatorTextReplacementReason NSWritingToolsCoordinatorTextReplacementReason;

enum __attribute__((swift_name("NSWritingToolsCoordinator.TextReplacementReason"))) NSWritingToolsCoordinatorTextReplacementReason : NSInteger {
 NSWritingToolsCoordinatorTextReplacementReasonInteractive ,
 NSWritingToolsCoordinatorTextReplacementReasonNoninteractive ,
 NSWritingToolsCoordinatorTextReplacementReasonAccepted = 2,
 NSWritingToolsCoordinatorTextReplacementReasonRejected = 3,
 NSWritingToolsCoordinatorTextReplacementReasonTemporary = 4
};

enum __attribute__((enum_extensibility(open))) NSWritingToolsCoordinatorContextScope : NSInteger;

typedef enum NSWritingToolsCoordinatorContextScope NSWritingToolsCoordinatorContextScope;

enum __attribute__((swift_name("NSWritingToolsCoordinator.ContextScope"))) NSWritingToolsCoordinatorContextScope : NSInteger {
 NSWritingToolsCoordinatorContextScopeUserSelection ,
 NSWritingToolsCoordinatorContextScopeFullDocument ,
 NSWritingToolsCoordinatorContextScopeVisibleArea
};

enum __attribute__((enum_extensibility(open))) NSWritingToolsCoordinatorTextAnimation : NSInteger;

typedef enum NSWritingToolsCoordinatorTextAnimation NSWritingToolsCoordinatorTextAnimation;

enum __attribute__((swift_name("NSWritingToolsCoordinator.TextAnimation"))) NSWritingToolsCoordinatorTextAnimation : NSInteger {
 NSWritingToolsCoordinatorTextAnimationAnticipate ,
 NSWritingToolsCoordinatorTextAnimationRemove ,
 NSWritingToolsCoordinatorTextAnimationInsert ,
 NSWritingToolsCoordinatorTextAnimationAnticipateInactive = 8,
 NSWritingToolsCoordinatorTextAnimationTranslate = 9,
 NSWritingToolsCoordinatorTextAnimationIndicateGrammar = 10
};

enum __attribute__((enum_extensibility(open))) NSWritingToolsCoordinatorTextDecoration : NSInteger;

typedef enum NSWritingToolsCoordinatorTextDecoration NSWritingToolsCoordinatorTextDecoration;

enum __attribute__((swift_name("NSWritingToolsCoordinator.TextDecoration"))) NSWritingToolsCoordinatorTextDecoration : NSInteger {
 NSWritingToolsCoordinatorTextDecorationNone ,
 NSWritingToolsCoordinatorTextDecorationGrammarUnderline
};

NS_ASSUME_NONNULL_END

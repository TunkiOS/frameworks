#import <UIKit/UIKit.h>

// MARK: Colors

@implementation UIColorPickerViewController

// QUIRK: a new color picker is shown as a form sheet, picks opaque black in Display P3, allows transparency and
// the eyedropper, and has a maximum exposure of 1; setting a translucent color keeps its alpha even when
// transparency is not allowed. Observed by creating one on Mac Catalyst 27.0, pinned by testSystemPickers.
- (instancetype)init {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _selectedColor = [UIColor colorWithDisplayP3Red:0 green:0 blue:0 alpha:1];
        _supportsAlpha = YES;
        _supportsEyedropper = YES;
        _maximumLinearExposure = 1;
        self.modalPresentationStyle = UIModalPresentationFormSheet;
    }
    return self;
}

@end

@implementation UIColorWell

// QUIRK: a new color well shows no color, allows transparency and the eyedropper, and has a maximum exposure
// of 0; observed on Mac Catalyst 27.0, pinned by testSystemPickers.
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    [self setUpWell];
    for (NSNumber *axis in @[@(UILayoutConstraintAxisHorizontal), @(UILayoutConstraintAxisVertical)]) {
        [self setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:axis.integerValue];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super initWithCoder:coder];
    if (self) [self setUpWell];
    return self;
}

- (void)setUpWell {
    _supportsAlpha = YES;
    _supportsEyedropper = YES;
}

// QUIRK: 48 by 24 points for every size offered; observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
- (CGSize)intrinsicContentSize { return CGSizeMake(48, 24); }
- (CGSize)sizeThatFits:(CGSize)size { return self.intrinsicContentSize; }

- (void)setSelectedColor:(UIColor *)selectedColor {
    _selectedColor = selectedColor;
    [self setNeedsDisplay];
}

// The well draws its color as a filled circle.
- (void)drawRect:(CGRect)rect {
    if (!_selectedColor) return;
    CGRect bounds = self.bounds;
    CGFloat side = MIN(bounds.size.width, bounds.size.height);
    CGRect circle = CGRectMake(CGRectGetMidX(bounds) - side / 2, CGRectGetMidY(bounds) - side / 2, side, side);
    CGContextRef context = UIGraphicsGetCurrentContext();
    if (!context) return;
    CGContextSetFillColorWithColor(context, _selectedColor.CGColor);
    CGContextFillEllipseInRect(context, circle);
}

@end

// MARK: Fonts

// QUIRK: a configuration can be archived, though the SDK does not declare it, and the test for languages is not
// kept; observed on Mac Catalyst 27.0, pinned by runValueArchivingTests.
@interface UIFontPickerViewControllerConfiguration () <NSSecureCoding>
@end

@implementation UIFontPickerViewControllerConfiguration

+ (BOOL)supportsSecureCoding { return YES; }

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeBool:_includeFaces forKey:@"IncludesFaces"];
    [coder encodeBool:_displayUsingSystemFont forKey:@"DisplaySystemFont"];
    [coder encodeInteger:_filteredTraits forKey:@"FilteredTraits"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [super init];
    if (self) {
        _includeFaces = [coder decodeBoolForKey:@"IncludesFaces"];
        _displayUsingSystemFont = [coder decodeBoolForKey:@"DisplaySystemFont"];
        _filteredTraits = (UIFontDescriptorSymbolicTraits)[coder decodeIntegerForKey:@"FilteredTraits"];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    UIFontPickerViewControllerConfiguration *copy = [UIFontPickerViewControllerConfiguration new];
    copy.includeFaces = _includeFaces;
    copy.displayUsingSystemFont = _displayUsingSystemFont;
    copy.filteredTraits = _filteredTraits;
    copy.filteredLanguagesPredicate = _filteredLanguagesPredicate;
    return copy;
}

// QUIRK: the language test is "ANY <languages> IN SELF", and an empty list gives none; observed on Mac
// Catalyst 27.0, pinned by testSystemPickers.
+ (NSPredicate *)filterPredicateForFilteredLanguages:(NSArray<NSString *> *)filteredLanguages {
    if (filteredLanguages.count == 0) return nil;
    return [NSPredicate predicateWithFormat:@"ANY %@ IN SELF", filteredLanguages];
}

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; includeFaces: %@; displayUsingSystemFont: %@>", self.class, self,
            _includeFaces ? @"YES" : @"NO", _displayUsingSystemFont ? @"YES" : @"NO"];
}

@end

@implementation UIFontPickerViewController

- (instancetype)init { return [self initWithConfiguration:[UIFontPickerViewControllerConfiguration new]]; }

// QUIRK: a font picker keeps its own copy of the configuration and is shown as a popover of 480 by 640
// points; observed on Mac Catalyst 27.0, pinned by testSystemPickers and runSystemControllerDefaultTests.
- (instancetype)initWithConfiguration:(UIFontPickerViewControllerConfiguration *)configuration {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _configuration = [configuration copy];
        self.modalPresentationStyle = UIModalPresentationPopover;
        self.preferredContentSize = CGSizeMake(480, 640);
    }
    return self;
}

// QUIRK: the configuration's description is part of the picker's, in quotation marks; observed on Mac Catalyst 27.0,
// pinned by runSystemControllerDefaultTests.
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; configuration: \"%@\">", self.class, self, _configuration];
}

@end

// MARK: Sharing through iCloud

// The item source a sharing controller gives a share sheet. With no iCloud here it offers nothing to share.
@interface UIKitCloudSharingItemSource : NSObject <UIActivityItemSource>
@property (nonatomic, weak) UICloudSharingController *controller;
@end

@implementation UIKitCloudSharingItemSource

- (id)activityViewControllerPlaceholderItem:(UIActivityViewController *)activityViewController { return @""; }

- (id)activityViewController:(UIActivityViewController *)activityViewController itemForActivityType:(UIActivityType)activityType { return nil; }

@end

@implementation UICloudSharingController {
    id _preparationHandler;
    CKContainer *_container;
}

// QUIRK: a sharing controller is shown over the full screen, with no share and the standard permissions until told
// otherwise; observed on Mac Catalyst 27.0, pinned by testSystemPickers.
- (instancetype)initWithPreparationHandler:(void (^)(UICloudSharingController *, void (^)(CKShare *, CKContainer *, NSError *)))preparationHandler {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _preparationHandler = [preparationHandler copy];
        self.modalPresentationStyle = UIModalPresentationOverFullScreen;
    }
    return self;
}

- (instancetype)initWithShare:(CKShare *)share container:(CKContainer *)container {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _share = share;
        _container = container;
        self.modalPresentationStyle = UIModalPresentationOverFullScreen;
    }
    return self;
}

// QUIRK: made with neither a share nor a handler, it is shown over the full screen too; observed on Mac Catalyst 27.0,
// pinned by runSystemControllerDefaultTests.
- (instancetype)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil {
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) self.modalPresentationStyle = UIModalPresentationOverFullScreen;
    return self;
}

- (id<UIActivityItemSource>)activityItemSource {
    UIKitCloudSharingItemSource *source = [UIKitCloudSharingItemSource new];
    source.controller = self;
    return source;
}

@end

// MARK: The old search display controller

@implementation UISearchDisplayController

// QUIRK: making one raises NSGenericException for a program linked against a current SDK; observed on Mac
// Catalyst 27.0, pinned by testSystemPickers.
+ (void)refuse {
    [NSException raise:NSGenericException format:@"UISearchDisplayController is no longer supported when linking against this version of iOS. Please migrate your application to UISearchController."];
}

- (instancetype)init {
    [UISearchDisplayController refuse];
    return nil;
}

- (instancetype)initWithSearchBar:(UISearchBar *)searchBar contentsController:(UIViewController *)viewController {
    [UISearchDisplayController refuse];
    return nil;
}

- (void)setActive:(BOOL)visible animated:(BOOL)animated { self.active = visible; }

@end

// MARK: Collaboration

@implementation UIActivityCollaborationModeRestriction

- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode {
    self = [super init];
    if (self) _disabledMode = disabledMode;
    return self;
}

// QUIRK: a title and message without a button title get an "OK" button; observed on Mac Catalyst 27.0,
// pinned by testSystemPickers.
- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage {
    return [self initWithDisabledMode:disabledMode alertTitle:alertTitle alertMessage:alertMessage alertDismissButtonTitle:@"OK"];
}

- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle {
    self = [self initWithDisabledMode:disabledMode];
    if (self) {
        _alertTitle = [alertTitle copy];
        _alertMessage = [alertMessage copy];
        _alertDismissButtonTitle = [alertDismissButtonTitle copy];
    }
    return self;
}

- (instancetype)initWithDisabledMode:(UIActivityCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle alertRecoverySuggestionButtonTitle:(NSString *)alertRecoverySuggestionButtonTitle alertRecoverySuggestionButtonLaunchURL:(NSURL *)alertRecoverySuggestionButtonLaunchURL {
    self = [self initWithDisabledMode:disabledMode alertTitle:alertTitle alertMessage:alertMessage alertDismissButtonTitle:alertDismissButtonTitle];
    if (self) {
        _alertRecoverySuggestionButtonTitle = [alertRecoverySuggestionButtonTitle copy];
        _alertRecoverySuggestionButtonLaunchURL = [alertRecoverySuggestionButtonLaunchURL copy];
    }
    return self;
}

+ (BOOL)supportsSecureCoding { return YES; }

static NSString *const UIKitRestrictionModeKey = @"disabledMode";
static NSString *const UIKitRestrictionTitleKey = @"alertTitle";
static NSString *const UIKitRestrictionMessageKey = @"alertMessage";
static NSString *const UIKitRestrictionDismissKey = @"alertDismissButtonTitle";
static NSString *const UIKitRestrictionRecoveryKey = @"alertRecoverySuggestionButtonTitle";
static NSString *const UIKitRestrictionURLKey = @"alertRecoverySuggestionButtonLaunchURL";

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_disabledMode forKey:UIKitRestrictionModeKey];
    [coder encodeObject:_alertTitle forKey:UIKitRestrictionTitleKey];
    [coder encodeObject:_alertMessage forKey:UIKitRestrictionMessageKey];
    [coder encodeObject:_alertDismissButtonTitle forKey:UIKitRestrictionDismissKey];
    [coder encodeObject:_alertRecoverySuggestionButtonTitle forKey:UIKitRestrictionRecoveryKey];
    [coder encodeObject:_alertRecoverySuggestionButtonLaunchURL forKey:UIKitRestrictionURLKey];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    self = [self initWithDisabledMode:(UIActivityCollaborationMode)[coder decodeIntegerForKey:UIKitRestrictionModeKey]];
    if (self) {
        _alertTitle = [coder decodeObjectOfClass:NSString.class forKey:UIKitRestrictionTitleKey];
        _alertMessage = [coder decodeObjectOfClass:NSString.class forKey:UIKitRestrictionMessageKey];
        _alertDismissButtonTitle = [coder decodeObjectOfClass:NSString.class forKey:UIKitRestrictionDismissKey];
        _alertRecoverySuggestionButtonTitle = [coder decodeObjectOfClass:NSString.class forKey:UIKitRestrictionRecoveryKey];
        _alertRecoverySuggestionButtonLaunchURL = [coder decodeObjectOfClass:NSURL.class forKey:UIKitRestrictionURLKey];
    }
    return self;
}

// A copy is another restriction with the same values.
- (id)copyWithZone:(NSZone *)zone {
    UIActivityCollaborationModeRestriction *copy = [[UIActivityCollaborationModeRestriction alloc] initWithDisabledMode:_disabledMode];
    copy->_alertTitle = _alertTitle;
    copy->_alertMessage = _alertMessage;
    copy->_alertDismissButtonTitle = _alertDismissButtonTitle;
    copy->_alertRecoverySuggestionButtonTitle = _alertRecoverySuggestionButtonTitle;
    copy->_alertRecoverySuggestionButtonLaunchURL = _alertRecoverySuggestionButtonLaunchURL;
    return copy;
}

// QUIRK: the description names the mode and every alert value, ending "allowContinueToMode:no"; observed on Mac
// Catalyst 27.0, pinned by testSystemPickers.
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p>: disabledMode:%@ alertTitle:%@ alertMessage:%@ alertDismissButtonTitle:%@ alertRecoverySuggestionButtonTitle:%@ alertRecoverySuggestionButtonLaunchURL:%@ allowContinueToMode:no",
            self.class, self, _disabledMode == UIActivityCollaborationModeCollaborate ? @"collaborate" : @"sendCopy",
            _alertTitle, _alertMessage, _alertDismissButtonTitle, _alertRecoverySuggestionButtonTitle, _alertRecoverySuggestionButtonLaunchURL];
}

@end

// MARK: Zoom transitions

@implementation UIZoomTransitionOptions

- (id)copyWithZone:(NSZone *)zone {
    UIZoomTransitionOptions *copy = [UIZoomTransitionOptions new];
    copy.interactiveDismissShouldBegin = _interactiveDismissShouldBegin;
    copy.alignmentRectProvider = _alignmentRectProvider;
    copy.dimmingColor = _dimmingColor;
    copy.dimmingVisualEffect = _dimmingVisualEffect;
    return copy;
}

@end

@implementation UIZoomTransitionInteractionContext
@end

@implementation UIZoomTransitionAlignmentRectContext
@end

@implementation UIZoomTransitionSourceViewProviderContext
@end

// MARK: Split view layout environment

@implementation UITraitSplitViewControllerLayoutEnvironment

// QUIRK: the trait is named "SplitViewControllerLayoutEnvironment", its identifier is the class name, its
// default is none and it does not change colors; observed on Mac Catalyst 27.0, pinned by testSystemPickers.
+ (NSString *)identifier { return @"UITraitSplitViewControllerLayoutEnvironment"; }
+ (NSString *)name { return @"SplitViewControllerLayoutEnvironment"; }
+ (NSInteger)defaultValue { return UISplitViewControllerLayoutEnvironmentNone; }
+ (BOOL)affectsColorAppearance { return NO; }

@end

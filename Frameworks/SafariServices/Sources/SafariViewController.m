#include <TargetConditionals.h>
#if !TARGET_OS_OSX
#import <SafariServices/SafariServices.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

__asm__(".linker_option \"-framework\", \"UIKit\"");

/// Whether an address is one of a web page.
static BOOL IsWeb(NSURL *url) { return [@[@"http", @"https"] containsObject:url.scheme.lowercaseString ?: @""]; }

@interface SFSafariViewControllerPrewarmingToken ()
- (instancetype)initForNothing NS_DESIGNATED_INITIALIZER;
@end
@implementation SFSafariViewControllerPrewarmingToken
- (instancetype)initForNothing { return [super init]; }
- (void)invalidate {}
@end

@interface SFSafariViewControllerDataStore ()
- (instancetype)initForApp NS_DESIGNATED_INITIALIZER;
@end
@implementation SFSafariViewControllerDataStore
- (instancetype)initForApp { return [super init]; }
+ (SFSafariViewControllerDataStore *)defaultDataStore {
    static SFSafariViewControllerDataStore *store;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ store = [[self alloc] initForApp]; });
    return store;
}
- (void)clearWebsiteDataWithCompletionHandler:(void (^)(void))completion {
    if (completion) dispatch_async(dispatch_get_main_queue(), completion);
}
@end

@implementation SFSafariViewControllerActivityButton
- (instancetype)initWithTemplateImage:(UIImage *)templateImage extensionIdentifier:(NSString *)extensionIdentifier {
    if ((self = [super init])) {
        _templateImage = [templateImage copy];
        _extensionIdentifier = [extensionIdentifier copy];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return [[self.class allocWithZone:zone] initWithTemplateImage:_templateImage extensionIdentifier:_extensionIdentifier]; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_templateImage forKey:@"templateImage"];
    [coder encodeObject:_extensionIdentifier forKey:@"extensionIdentifier"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithTemplateImage:[coder decodeObjectOfClass:UIImage.class forKey:@"templateImage"]
                   extensionIdentifier:[coder decodeObjectOfClass:NSString.class forKey:@"extensionIdentifier"]];
}
@end

@implementation SFSafariViewControllerConfiguration
- (instancetype)init {
    if ((self = [super init])) _barCollapsingEnabled = YES;
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    SFSafariViewControllerConfiguration *copy = [[self.class allocWithZone:zone] init];
    copy->_entersReaderIfAvailable = _entersReaderIfAvailable;
    copy->_barCollapsingEnabled = _barCollapsingEnabled;
    copy->_activityButton = [_activityButton copy];
    copy->_eventAttribution = [_eventAttribution copy];
    return copy;
}
@end

@implementation SFSafariViewController {
    NSURL *_page;
    BOOL _isOpened;
    UIButton *_button;
}
@synthesize configuration = _configuration;

/// Both designated initializers in one.
static void SetUp(SFSafariViewController *self, NSURL *page, SFSafariViewControllerConfiguration *configuration) {
    self->_page = [page copy];
    self->_configuration = [configuration copy] ?: [SFSafariViewControllerConfiguration new];
    self->_dismissButtonStyle = SFSafariViewControllerDismissButtonStyleClose;
    self.modalPresentationStyle = UIModalPresentationFormSheet;
}
static void CheckAddress(NSURL *address) {
    if (!IsWeb(address)) [NSException raise:NSInvalidArgumentException format:@"SFSafariViewController shows web pages, and the address %@ is neither http nor https", address];
}

// QUIRK: the button that closes the page is Close at first, and the controller is presented as a form sheet. Observed on Mac Catalyst (macOS 27.0), and
// pinned by the public tests ("a controller").
- (instancetype)initWithURL:(NSURL *)URL configuration:(SFSafariViewControllerConfiguration *)configuration {
    CheckAddress(URL);
    if ((self = [super initWithNibName:nil bundle:nil])) SetUp(self, URL, configuration);
    return self;
}
- (instancetype)initWithURL:(NSURL *)URL entersReaderIfAvailable:(BOOL)entersReaderIfAvailable {
    CheckAddress(URL);
    SFSafariViewControllerConfiguration *configuration = [SFSafariViewControllerConfiguration new];
    configuration.entersReaderIfAvailable = entersReaderIfAvailable;
    if ((self = [super initWithNibName:nil bundle:nil])) SetUp(self, URL, configuration);
    return self;
}
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithURL:URL configuration:[SFSafariViewControllerConfiguration new]]; }

- (SFSafariViewControllerConfiguration *)configuration { return [_configuration copy]; }

- (void)setDismissButtonStyle:(SFSafariViewControllerDismissButtonStyle)style {
    _dismissButtonStyle = style;
    [self nameButton];
}
- (void)setPreferredControlTintColor:(UIColor *)color {
    _preferredControlTintColor = color;
    _button.tintColor = color;
}
- (void)nameButton {
    NSString *title = _dismissButtonStyle == SFSafariViewControllerDismissButtonStyleCancel ? @"Cancel" : _dismissButtonStyle == SFSafariViewControllerDismissButtonStyleDone ? @"Done" : @"Close";
    [_button setTitle:title forState:UIControlStateNormal];
}

- (void)loadView {
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 480)];
    view.backgroundColor = UIColor.systemBackgroundColor;
    UIView *bar = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 44)];
    bar.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    bar.backgroundColor = _preferredBarTintColor;
    [view addSubview:bar];
    _button = [UIButton buttonWithType:UIButtonTypeSystem];
    _button.frame = CGRectMake(8, 0, 80, 44);
    _button.tintColor = _preferredControlTintColor;
    [_button addTarget:self action:@selector(finish:) forControlEvents:UIControlEventTouchUpInside];
    [self nameButton];
    [bar addSubview:_button];
    UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(88, 0, 144, 44)];
    label.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    label.textAlignment = NSTextAlignmentCenter;
    label.text = _page.host;
    [bar addSubview:label];
    self.view = view;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (_isOpened) return;
    _isOpened = YES;
    [UIApplication.sharedApplication openURL:_page options:@{} completionHandler:^(BOOL success) { [self tellDelegateOfPage:success]; }];
    if (!UIApplication.sharedApplication) [self tellDelegateOfPage:NO];
}
- (void)tellDelegateOfPage:(BOOL)isOpen {
    id<SFSafariViewControllerDelegate> delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(safariViewController:didCompleteInitialLoad:)]) [delegate safariViewController:self didCompleteInitialLoad:isOpen];
}

- (void)finish:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
    id<SFSafariViewControllerDelegate> delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(safariViewControllerDidFinish:)]) [delegate safariViewControllerDidFinish:self];
}

+ (SFSafariViewControllerPrewarmingToken *)prewarmConnectionsToURLs:(NSArray<NSURL *> *)URLs { return [[SFSafariViewControllerPrewarmingToken alloc] initForNothing]; }

@end
#endif

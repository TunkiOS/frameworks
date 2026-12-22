#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

// MARK: CloudKit shares

/// The types a share is registered under: one made when asked for, and one already saved.
static NSString *const PreparedShareType = @"com.apple.cloudkitshare.pre";
static NSString *const SavedShareType = @"com.apple.cloudkitshare";

/// A keyed archive of the share; of nothing when there is none.
static NSData *ShareArchive(id _Nullable share) {
    NSKeyedArchiver *archiver = [[NSKeyedArchiver alloc] initRequiringSecureCoding:NO];
    [archiver encodeObject:share forKey:NSKeyedArchiveRootObjectKey];
    [archiver finishEncoding];
    return archiver.encodedData;
}

@implementation NSItemProvider (NSCloudKitSharing)

// QUIRK: a share made when asked for is registered under
// "com.apple.cloudkitshare.pre", and loading it runs the handler and gives
// a keyed archive of the share it passes on (macOS 27.0.1, a handler that
// passes no share). Pinned by SharingServicesTests.
- (void)registerCloudKitShareWithPreparationHandler:(void (^)(void (^preparationCompletionHandler)(CKShare *_Nullable, CKContainer *_Nullable, NSError *_Nullable)))preparationHandler {
    void (^handler)(void (^)(CKShare *, CKContainer *, NSError *)) = [preparationHandler copy];
    [self registerDataRepresentationForTypeIdentifier:PreparedShareType visibility:NSItemProviderRepresentationVisibilityAll loadHandler:^NSProgress *_Nullable(void (^completion)(NSData *_Nullable, NSError *_Nullable)) {
        handler(^(CKShare *share, CKContainer *container, NSError *error) {
            completion(error == nil ? ShareArchive(share) : nil, error);
        });
        return nil;
    }];
}

- (void)registerCloudKitShare:(CKShare *)share container:(CKContainer *)container {
    [self registerDataRepresentationForTypeIdentifier:SavedShareType visibility:NSItemProviderRepresentationVisibilityAll loadHandler:^NSProgress *_Nullable(void (^completion)(NSData *_Nullable, NSError *_Nullable)) {
        completion(ShareArchive(share), nil);
        return nil;
    }];
}

@end

// MARK: Source information

// QUIRK: a provider made in a program reports no source, clip or size
// (macOS 27.0.1, empty and string providers). Pinned by SharingServicesTests.
@implementation NSItemProvider (NSItemSourceInfo)

- (NSRect)sourceFrame {
    return NSZeroRect;
}

- (NSRect)containerFrame {
    return NSZeroRect;
}

- (NSSize)preferredPresentationSize {
    return NSZeroSize;
}

@end

// MARK: Collaboration restrictions

// The archive keeps disabledMode, allowContinueToMode (always NO) and each
// alert value that is set, under its property's name (macOS 27.0.1).
@implementation NSSharingCollaborationModeRestriction

- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode {
    if ((self = [super init])) _disabledMode = disabledMode;
    return self;
}

- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage {
    return [self initWithDisabledMode:disabledMode alertTitle:alertTitle alertMessage:alertMessage alertDismissButtonTitle:@"OK"];
}

- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle {
    if ((self = [self initWithDisabledMode:disabledMode])) {
        _alertTitle = [alertTitle copy];
        _alertMessage = [alertMessage copy];
        _alertDismissButtonTitle = [alertDismissButtonTitle copy];
    }
    return self;
}

- (instancetype)initWithDisabledMode:(NSSharingCollaborationMode)disabledMode alertTitle:(NSString *)alertTitle alertMessage:(NSString *)alertMessage alertDismissButtonTitle:(NSString *)alertDismissButtonTitle alertRecoverySuggestionButtonTitle:(NSString *)alertRecoverySuggestionButtonTitle alertRecoverySuggestionButtonLaunchURL:(NSURL *)alertRecoverySuggestionButtonLaunchURL {
    if ((self = [self initWithDisabledMode:disabledMode alertTitle:alertTitle alertMessage:alertMessage alertDismissButtonTitle:alertDismissButtonTitle])) {
        _alertRecoverySuggestionButtonTitle = [alertRecoverySuggestionButtonTitle copy];
        _alertRecoverySuggestionButtonLaunchURL = [alertRecoverySuggestionButtonLaunchURL copy];
    }
    return self;
}

+ (BOOL)supportsSecureCoding {
    return YES;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:self.disabledMode forKey:@"disabledMode"];
    [coder encodeBool:NO forKey:@"allowContinueToMode"];
    if (self.alertTitle != nil) [coder encodeObject:self.alertTitle forKey:@"alertTitle"];
    if (self.alertMessage != nil) [coder encodeObject:self.alertMessage forKey:@"alertMessage"];
    if (self.alertDismissButtonTitle != nil) [coder encodeObject:self.alertDismissButtonTitle forKey:@"alertDismissButtonTitle"];
    if (self.alertRecoverySuggestionButtonTitle != nil) [coder encodeObject:self.alertRecoverySuggestionButtonTitle forKey:@"alertRecoverySuggestionButtonTitle"];
    if (self.alertRecoverySuggestionButtonLaunchURL != nil) [coder encodeObject:self.alertRecoverySuggestionButtonLaunchURL forKey:@"alertRecoverySuggestionButtonLaunchURL"];
}

- (nullable instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self initWithDisabledMode:[coder decodeIntegerForKey:@"disabledMode"]])) {
        _alertTitle = [coder decodeObjectOfClass:[NSString class] forKey:@"alertTitle"];
        _alertMessage = [coder decodeObjectOfClass:[NSString class] forKey:@"alertMessage"];
        _alertDismissButtonTitle = [coder decodeObjectOfClass:[NSString class] forKey:@"alertDismissButtonTitle"];
        _alertRecoverySuggestionButtonTitle = [coder decodeObjectOfClass:[NSString class] forKey:@"alertRecoverySuggestionButtonTitle"];
        _alertRecoverySuggestionButtonLaunchURL = [coder decodeObjectOfClass:[NSURL class] forKey:@"alertRecoverySuggestionButtonLaunchURL"];
    }
    return self;
}

// A copy is another restriction of the same values; restrictions are equal only to themselves.
- (id)copyWithZone:(nullable NSZone *)zone {
    NSSharingCollaborationModeRestriction *copy = [[[self class] allocWithZone:zone] initWithDisabledMode:self.disabledMode];
    copy->_alertTitle = self.alertTitle;
    copy->_alertMessage = self.alertMessage;
    copy->_alertDismissButtonTitle = self.alertDismissButtonTitle;
    copy->_alertRecoverySuggestionButtonTitle = self.alertRecoverySuggestionButtonTitle;
    copy->_alertRecoverySuggestionButtonLaunchURL = self.alertRecoverySuggestionButtonLaunchURL;
    return copy;
}

@end

// MARK: Preview items

@implementation NSPreviewRepresentingActivityItem

// QUIRK: an image or icon not given still gets a provider, one with no
// types (macOS 27.0.1, nil icon). Pinned by SharingServicesTests.
- (instancetype)initWithItem:(id)item title:(nullable NSString *)title image:(nullable NSImage *)image icon:(nullable NSImage *)icon {
    NSItemProvider *imageProvider = image != nil ? [[NSItemProvider alloc] initWithObject:image] : [[NSItemProvider alloc] init];
    NSItemProvider *iconProvider = icon != nil ? [[NSItemProvider alloc] initWithObject:icon] : [[NSItemProvider alloc] init];
    return [self initWithItem:item title:title imageProvider:imageProvider iconProvider:iconProvider];
}

- (instancetype)initWithItem:(id)item title:(nullable NSString *)title imageProvider:(nullable NSItemProvider *)imageProvider iconProvider:(nullable NSItemProvider *)iconProvider {
    if ((self = [super init])) {
        _item = item;
        _title = [title copy];
        _imageProvider = imageProvider;
        _iconProvider = iconProvider;
    }
    return self;
}

@end

NS_ASSUME_NONNULL_END
#endif

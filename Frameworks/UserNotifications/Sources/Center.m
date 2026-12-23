#import "Bridge.h"

// Newer members are here on every system this builds for.
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

@implementation UNNotificationSettings

- (instancetype)initWithStatus:(UNAuthorizationStatus)status {
    if ((self = [super init])) _authorizationStatus = status;
    return self;
}

/// Everything that is shown is on if notifications are allowed.
- (UNNotificationSetting)setting { return _authorizationStatus == UNAuthorizationStatusAuthorized ? UNNotificationSettingEnabled : UNNotificationSettingDisabled; }
- (UNNotificationSetting)alertSetting { return self.setting; }
- (UNNotificationSetting)notificationCenterSetting { return self.setting; }
- (UNAlertStyle)alertStyle { return _authorizationStatus == UNAuthorizationStatusAuthorized ? UNAlertStyleBanner : UNAlertStyleNone; }
- (UNShowPreviewsSetting)showPreviewsSetting { return UNShowPreviewsSettingAlways; }

// What nothing here does.
- (UNNotificationSetting)soundSetting { return UNNotificationSettingNotSupported; }
- (UNNotificationSetting)badgeSetting { return UNNotificationSettingNotSupported; }
- (UNNotificationSetting)lockScreenSetting { return UNNotificationSettingNotSupported; }
- (UNNotificationSetting)criticalAlertSetting { return UNNotificationSettingNotSupported; }
- (BOOL)providesAppNotificationSettings { return NO; }
- (UNNotificationSetting)timeSensitiveSetting { return UNNotificationSettingNotSupported; }
- (UNNotificationSetting)scheduledDeliverySetting { return UNNotificationSettingNotSupported; }
- (UNNotificationSetting)directMessagesSetting { return UNNotificationSettingNotSupported; }

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object { return [object isKindOfClass:UNNotificationSettings.class] && [object authorizationStatus] == _authorizationStatus; }
- (NSUInteger)hash { return (NSUInteger)_authorizationStatus; }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeInteger:_authorizationStatus forKey:@"authorizationStatus"]; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithStatus:[coder decodeIntegerForKey:@"authorizationStatus"]]; }
@end

@implementation UNUserNotificationCenter {
    NSSet<UNNotificationCategory *> *_categories;
}

+ (UNUserNotificationCenter *)currentNotificationCenter {
    static UNUserNotificationCenter *center;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        UNUserNotificationCenter *made = [[self alloc] initForProgram];
        center = made;
        UNStartService(^(UNNotificationRequest *request) { [made present:[[UNNotification alloc] initWithRequest:request date:NSDate.date]]; },
                       ^(UNNotification *notification, NSString *action) { [made respondTo:notification with:action]; });
    });
    return center;
}

- (instancetype)initForProgram {
    if ((self = [super init])) _categories = [NSSet set];
    return self;
}

/// Handlers are called in the background, and may wait there for each other.
static void Answer(dispatch_block_t body) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), body); }
static NSError *Failure(NSInteger code) { return code ? [NSError errorWithDomain:UNErrorDomain code:code userInfo:nil] : nil; }

- (BOOL)supportsContentExtensions { return NO; }

// MARK: Permission and settings

- (void)requestAuthorizationWithOptions:(UNAuthorizationOptions)options completionHandler:(void (^)(BOOL, NSError *))completionHandler {
    UNRequestPermission(^(BOOL isAllowed) { Answer(^{ completionHandler(isAllowed, nil); }); });
}

- (void)getNotificationSettingsWithCompletionHandler:(void (^)(UNNotificationSettings *))completionHandler {
    UNGetPermission(^(NSInteger permission) {
        UNNotificationSettings *settings = [[UNNotificationSettings alloc] initWithStatus:permission];
        Answer(^{ completionHandler(settings); });
    });
}

/// The settings, once they are known. No header declares it, though macOS 27.0 has it. The service has a queue of its own, which never waits for the caller.
- (UNNotificationSettings *)notificationSettings {
    __block UNNotificationSettings *settings;
    dispatch_semaphore_t known = dispatch_semaphore_create(0);
    UNGetPermission(^(NSInteger permission) {
        settings = [[UNNotificationSettings alloc] initWithStatus:permission];
        dispatch_semaphore_signal(known);
    });
    dispatch_semaphore_wait(known, DISPATCH_TIME_FOREVER);
    return settings;
}

- (void)setNotificationCategories:(NSSet<UNNotificationCategory *> *)categories { @synchronized(self) { _categories = [categories copy]; } }

- (void)getNotificationCategoriesWithCompletionHandler:(void (^)(NSSet<UNNotificationCategory *> *))completionHandler {
    NSSet *categories;
    @synchronized(self) { categories = _categories; }
    Answer(^{ completionHandler(categories); });
}

/// Nothing shows a badge.
- (void)setBadgeCount:(NSInteger)newBadgeCount withCompletionHandler:(void (^)(NSError *))completionHandler {
    NSError *error = Failure(newBadgeCount < 0 ? UNErrorCodeBadgeInputInvalid : 0);
    if (completionHandler) Answer(^{ completionHandler(error); });
}

// MARK: Requests

- (void)addNotificationRequest:(UNNotificationRequest *)request withCompletionHandler:(void (^)(NSError *))completionHandler {
    UNNotificationTrigger *trigger = request.trigger;
    double interval = [trigger isKindOfClass:UNTimeIntervalNotificationTrigger.class] ? ((UNTimeIntervalNotificationTrigger *)trigger).timeInterval : 0;
    NSDateComponents *components = [trigger isKindOfClass:UNCalendarNotificationTrigger.class] ? ((UNCalendarNotificationTrigger *)trigger).dateComponents : nil;
    UNAddRequest(request, request.identifier, trigger ? trigger.kind : UNTriggerNone, interval, components, trigger.repeats, ^(NSInteger code) {
        if (completionHandler) Answer(^{ completionHandler(Failure(code)); });
    });
}

- (void)getPendingNotificationRequestsWithCompletionHandler:(void (^)(NSArray<UNNotificationRequest *> *))completionHandler {
    UNGetPending(^(NSArray *requests) { Answer(^{ completionHandler(requests); }); });
}
- (void)removePendingNotificationRequestsWithIdentifiers:(NSArray<NSString *> *)identifiers { UNRemovePending([identifiers copy] ?: @[]); }
- (void)removeAllPendingNotificationRequests { UNRemovePending(nil); }

- (void)getDeliveredNotificationsWithCompletionHandler:(void (^)(NSArray<UNNotification *> *))completionHandler {
    UNGetDelivered(^(NSArray *notifications) { Answer(^{ completionHandler(notifications); }); });
}
- (void)removeDeliveredNotificationsWithIdentifiers:(NSArray<NSString *> *)identifiers { UNRemoveDelivered([identifiers copy] ?: @[]); }
- (void)removeAllDeliveredNotifications { UNRemoveDelivered(nil); }

// MARK: Delivery

/// The category's actions with their titles in turn.
- (NSArray<NSString *> *)actionsOf:(NSString *)categoryIdentifier {
    NSMutableArray *actions = [NSMutableArray array];
    @synchronized(self) {
        for (UNNotificationCategory *category in _categories) {
            if (![category.identifier isEqualToString:categoryIdentifier]) continue;
            for (UNNotificationAction *action in category.actions) [actions addObjectsFromArray:@[action.identifier ?: @"", action.title ?: @""]];
        }
    }
    return actions;
}

- (void)deliver:(UNNotification *)notification {
    UNNotificationContent *content = notification.request.content;
    NSDictionary *info = NSBundle.mainBundle.infoDictionary;
    NSString *title = content.title.length ? content.title : info[@"CFBundleDisplayName"] ?: info[@"CFBundleName"] ?: NSProcessInfo.processInfo.processName;
    UNDeliver(notification, notification.request.identifier, title, @[content.subtitle ?: @"", content.body ?: @""], [self actionsOf:content.categoryIdentifier]);
}

/// Asks the delegate, on the main queue, whether to show a notification. This framework can't tell whether the program is in
/// front: without the delegate's method it is taken not to be, and the notification is shown.
- (void)present:(UNNotification *)notification {
    dispatch_async(dispatch_get_main_queue(), ^{
        id<UNUserNotificationCenterDelegate> delegate = self.delegate;
        if (![delegate respondsToSelector:@selector(userNotificationCenter:willPresentNotification:withCompletionHandler:)]) return [self deliver:notification];
        UNNotificationPresentationOptions visible = UNNotificationPresentationOptionAlert | UNNotificationPresentationOptionBanner | UNNotificationPresentationOptionList;
        [delegate userNotificationCenter:self willPresentNotification:notification withCompletionHandler:^(UNNotificationPresentationOptions options) {
            if (options & visible) [self deliver:notification];
        }];
    });
}

- (void)respondTo:(UNNotification *)notification with:(NSString *)action {
    Class responseClass = UNNotificationResponse.class;
    @synchronized(self) {
        for (UNNotificationCategory *category in _categories) {
            if (![category.identifier isEqualToString:notification.request.content.categoryIdentifier]) continue;
            for (UNNotificationAction *one in category.actions) {
                if ([one.identifier isEqualToString:action] && [one isKindOfClass:UNTextInputNotificationAction.class]) responseClass = UNTextInputNotificationResponse.class;
            }
        }
    }
    UNNotificationResponse *response = [[responseClass alloc] initWithNotification:notification actionIdentifier:action ?: UNNotificationDefaultActionIdentifier];
    dispatch_async(dispatch_get_main_queue(), ^{
        id<UNUserNotificationCenterDelegate> delegate = self.delegate;
        if (![delegate respondsToSelector:@selector(userNotificationCenter:didReceiveNotificationResponse:withCompletionHandler:)]) return;
        [delegate userNotificationCenter:self didReceiveNotificationResponse:response withCompletionHandler:^{}];
    });
}
@end

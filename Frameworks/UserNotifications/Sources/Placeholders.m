// Placeholder bodies for what UserNotifications declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <UserNotifications/UserNotifications.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "UserNotifications: %s is not implemented\n", name);
    abort();
}


@implementation UNCalendarNotificationTrigger
- (NSDateComponents *)dateComponents { Stop(__func__); }
+ (nonnull instancetype)triggerWithDateMatchingComponents:(nonnull NSDateComponents *)dateComponents repeats:(BOOL)repeats { Stop(__func__); }
- (nullable NSDate *)nextTriggerDate { Stop(__func__); }
@end

@implementation UNMutableNotificationContent
- (NSArray<UNNotificationAttachment *> *)attachments { Stop(__func__); }
- (void)setAttachments:(NSArray<UNNotificationAttachment *> *)value { Stop(__func__); }
- (NSNumber *)badge { Stop(__func__); }
- (void)setBadge:(NSNumber *)value { Stop(__func__); }
- (NSString *)body { Stop(__func__); }
- (void)setBody:(NSString *)value { Stop(__func__); }
- (NSString *)categoryIdentifier { Stop(__func__); }
- (void)setCategoryIdentifier:(NSString *)value { Stop(__func__); }
- (UNNotificationSound *)sound { Stop(__func__); }
- (void)setSound:(UNNotificationSound *)value { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (void)setSubtitle:(NSString *)value { Stop(__func__); }
- (NSString *)threadIdentifier { Stop(__func__); }
- (void)setThreadIdentifier:(NSString *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSDictionary *)userInfo { Stop(__func__); }
- (void)setUserInfo:(NSDictionary *)value { Stop(__func__); }
- (NSString *)summaryArgument { Stop(__func__); }
- (void)setSummaryArgument:(NSString *)value { Stop(__func__); }
- (NSUInteger)summaryArgumentCount { Stop(__func__); }
- (void)setSummaryArgumentCount:(NSUInteger)value { Stop(__func__); }
- (NSString *)targetContentIdentifier { Stop(__func__); }
- (void)setTargetContentIdentifier:(NSString *)value { Stop(__func__); }
- (UNNotificationInterruptionLevel)interruptionLevel { Stop(__func__); }
- (void)setInterruptionLevel:(UNNotificationInterruptionLevel)value { Stop(__func__); }
- (double)relevanceScore { Stop(__func__); }
- (void)setRelevanceScore:(double)value { Stop(__func__); }
- (NSString *)filterCriteria { Stop(__func__); }
- (void)setFilterCriteria:(NSString *)value { Stop(__func__); }
@end

@implementation UNNotification
- (NSDate *)date { Stop(__func__); }
- (UNNotificationRequest *)request { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationAction
- (NSString *)identifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (UNNotificationActionOptions)options { Stop(__func__); }
- (UNNotificationActionIcon *)icon { Stop(__func__); }
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options { Stop(__func__); }
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options icon:(nullable UNNotificationActionIcon *)icon { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationActionIcon
+ (nonnull instancetype)iconWithTemplateImageName:(nonnull NSString *)templateImageName { Stop(__func__); }
+ (nonnull instancetype)iconWithSystemImageName:(nonnull NSString *)systemImageName { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationAttachment
- (NSString *)identifier { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSString *)type { Stop(__func__); }
+ (nullable instancetype)attachmentWithIdentifier:(nonnull NSString *)identifier URL:(nonnull NSURL *)URL options:(nullable NSDictionary *)options error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationAttributedMessageContext
+ (nonnull instancetype)contextWithSendMessageIntent:(nonnull INSendMessageIntent *)sendMessageIntent attributedContent:(nonnull NSAttributedString *)attributedContent { Stop(__func__); }
@end

@implementation UNNotificationCategory
- (NSString *)identifier { Stop(__func__); }
- (NSArray<UNNotificationAction *> *)actions { Stop(__func__); }
- (NSArray<NSString *> *)intentIdentifiers { Stop(__func__); }
- (UNNotificationCategoryOptions)options { Stop(__func__); }
- (NSString *)hiddenPreviewsBodyPlaceholder { Stop(__func__); }
- (NSString *)categorySummaryFormat { Stop(__func__); }
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers options:(UNNotificationCategoryOptions)options { Stop(__func__); }
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers hiddenPreviewsBodyPlaceholder:(nonnull NSString *)hiddenPreviewsBodyPlaceholder options:(UNNotificationCategoryOptions)options { Stop(__func__); }
+ (nonnull instancetype)categoryWithIdentifier:(nonnull NSString *)identifier actions:(nonnull NSArray<UNNotificationAction *> *)actions intentIdentifiers:(nonnull NSArray<NSString *> *)intentIdentifiers hiddenPreviewsBodyPlaceholder:(nullable NSString *)hiddenPreviewsBodyPlaceholder categorySummaryFormat:(nullable NSString *)categorySummaryFormat options:(UNNotificationCategoryOptions)options { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationContent
- (NSArray<UNNotificationAttachment *> *)attachments { Stop(__func__); }
- (NSNumber *)badge { Stop(__func__); }
- (NSString *)body { Stop(__func__); }
- (NSString *)categoryIdentifier { Stop(__func__); }
- (UNNotificationSound *)sound { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (NSString *)threadIdentifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSDictionary *)userInfo { Stop(__func__); }
- (NSString *)summaryArgument { Stop(__func__); }
- (NSUInteger)summaryArgumentCount { Stop(__func__); }
- (NSString *)targetContentIdentifier { Stop(__func__); }
- (UNNotificationInterruptionLevel)interruptionLevel { Stop(__func__); }
- (double)relevanceScore { Stop(__func__); }
- (NSString *)filterCriteria { Stop(__func__); }
- (nullable UNNotificationContent *)contentByUpdatingWithProvider:(nonnull id<UNNotificationContentProviding>)provider error:(out NSError * _Nullable * _Nullable)outError { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (nonnull id)mutableCopyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationRequest
- (NSString *)identifier { Stop(__func__); }
- (UNNotificationContent *)content { Stop(__func__); }
- (UNNotificationTrigger *)trigger { Stop(__func__); }
+ (nonnull instancetype)requestWithIdentifier:(nonnull NSString *)identifier content:(nonnull UNNotificationContent *)content trigger:(nullable UNNotificationTrigger *)trigger { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationResponse
- (UNNotification *)notification { Stop(__func__); }
- (NSString *)actionIdentifier { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationServiceExtension
- (void)didReceiveNotificationRequest:(nonnull UNNotificationRequest *)request withContentHandler:(nonnull void (^)(UNNotificationContent * _Nonnull))contentHandler { Stop(__func__); }
- (void)serviceExtensionTimeWillExpire { Stop(__func__); }
@end

@implementation UNNotificationSettings
- (UNAuthorizationStatus)authorizationStatus { Stop(__func__); }
- (UNNotificationSetting)soundSetting { Stop(__func__); }
- (UNNotificationSetting)badgeSetting { Stop(__func__); }
- (UNNotificationSetting)alertSetting { Stop(__func__); }
- (UNNotificationSetting)notificationCenterSetting { Stop(__func__); }
- (UNNotificationSetting)lockScreenSetting { Stop(__func__); }
- (UNAlertStyle)alertStyle { Stop(__func__); }
- (UNShowPreviewsSetting)showPreviewsSetting { Stop(__func__); }
- (UNNotificationSetting)criticalAlertSetting { Stop(__func__); }
- (BOOL)providesAppNotificationSettings { Stop(__func__); }
- (UNNotificationSetting)timeSensitiveSetting { Stop(__func__); }
- (UNNotificationSetting)scheduledDeliverySetting { Stop(__func__); }
- (UNNotificationSetting)directMessagesSetting { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationSound
+ (UNNotificationSound *)defaultSound { Stop(__func__); }
+ (UNNotificationSound *)defaultCriticalSound { Stop(__func__); }
+ (nonnull instancetype)defaultCriticalSoundWithAudioVolume:(float)volume { Stop(__func__); }
+ (nonnull instancetype)soundNamed:(nonnull UNNotificationSoundName)name { Stop(__func__); }
+ (nonnull instancetype)criticalSoundNamed:(nonnull UNNotificationSoundName)name { Stop(__func__); }
+ (nonnull instancetype)criticalSoundNamed:(nonnull UNNotificationSoundName)name withAudioVolume:(float)volume { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNNotificationTrigger
- (BOOL)repeats { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation UNPushNotificationTrigger
@end

@implementation UNTextInputNotificationAction
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options textInputButtonTitle:(nonnull NSString *)textInputButtonTitle textInputPlaceholder:(nonnull NSString *)textInputPlaceholder { Stop(__func__); }
+ (nonnull instancetype)actionWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title options:(UNNotificationActionOptions)options icon:(nullable UNNotificationActionIcon *)icon textInputButtonTitle:(nonnull NSString *)textInputButtonTitle textInputPlaceholder:(nonnull NSString *)textInputPlaceholder { Stop(__func__); }
- (NSString *)textInputButtonTitle { Stop(__func__); }
- (NSString *)textInputPlaceholder { Stop(__func__); }
@end

@implementation UNTextInputNotificationResponse
- (NSString *)userText { Stop(__func__); }
@end

@implementation UNTimeIntervalNotificationTrigger
- (NSTimeInterval)timeInterval { Stop(__func__); }
+ (nonnull instancetype)triggerWithTimeInterval:(NSTimeInterval)timeInterval repeats:(BOOL)repeats { Stop(__func__); }
- (nullable NSDate *)nextTriggerDate { Stop(__func__); }
@end

@implementation UNUserNotificationCenter
- (id<UNUserNotificationCenterDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<UNUserNotificationCenterDelegate>)value { Stop(__func__); }
- (BOOL)supportsContentExtensions { Stop(__func__); }
+ (nonnull UNUserNotificationCenter *)currentNotificationCenter { Stop(__func__); }
- (void)requestAuthorizationWithOptions:(UNAuthorizationOptions)options completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)setNotificationCategories:(nonnull NSSet<UNNotificationCategory *> *)categories { Stop(__func__); }
- (void)getNotificationCategoriesWithCompletionHandler:(nonnull void (^)(NSSet<UNNotificationCategory *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)getNotificationSettingsWithCompletionHandler:(nonnull void (^)(UNNotificationSettings * _Nonnull))completionHandler { Stop(__func__); }
- (void)addNotificationRequest:(nonnull UNNotificationRequest *)request withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)getPendingNotificationRequestsWithCompletionHandler:(nonnull void (^)(NSArray<UNNotificationRequest *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)removePendingNotificationRequestsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers { Stop(__func__); }
- (void)removeAllPendingNotificationRequests { Stop(__func__); }
- (void)getDeliveredNotificationsWithCompletionHandler:(nonnull void (^)(NSArray<UNNotification *> * _Nonnull))completionHandler { Stop(__func__); }
- (void)removeDeliveredNotificationsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers { Stop(__func__); }
- (void)removeAllDeliveredNotifications { Stop(__func__); }
- (void)setBadgeCount:(NSInteger)newBadgeCount withCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation NSString (UserNotificationsPlaceholders)
+ (nonnull NSString *)localizedUserNotificationStringForKey:(nonnull NSString *)key arguments:(nullable NSArray *)arguments { Stop(__func__); }
@end

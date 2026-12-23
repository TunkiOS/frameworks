#import <UserNotifications/UserNotifications.h>

// The functions of Bridge.swift, and what the classes give each other. Answers and events come on a queue in the background.

#define HIDDEN __attribute__((visibility("hidden")))

/// The kinds of triggers.
typedef NS_ENUM(NSInteger, UNTriggerKind) { UNTriggerNone, UNTriggerInterval, UNTriggerCalendar, UNTriggerPush };

/// Says what is called when a request's time comes, and when the person chooses a delivered notification or one of its
/// actions, which is nil for the notification itself.
extern HIDDEN void UNStartService(void (^due)(UNNotificationRequest *request), void (^chosen)(UNNotification *notification, NSString *action));
/// 0 if the person wasn't asked, 1 if notifications are denied and 2 if they are allowed.
extern HIDDEN void UNGetPermission(void (^done)(NSInteger permission));
extern HIDDEN void UNRequestPermission(void (^done)(BOOL isAllowed));
/// Answers with a code of UNErrorDomain, or 0.
extern HIDDEN void UNAddRequest(UNNotificationRequest *request, NSString *identifier, UNTriggerKind kind, double interval, NSDateComponents *components,
                                BOOL repeats, void (^done)(NSInteger code));
extern HIDDEN void UNGetPending(void (^done)(NSArray<UNNotificationRequest *> *requests));
/// Removes all of them for nil.
extern HIDDEN void UNRemovePending(NSArray<NSString *> *identifiers);
/// Keeps and shows a notification with a title, the lines below it, and the identifiers and titles of its actions in turn.
extern HIDDEN void UNDeliver(UNNotification *notification, NSString *identifier, NSString *title, NSArray<NSString *> *lines, NSArray<NSString *> *actions);
extern HIDDEN void UNGetDelivered(void (^done)(NSArray<UNNotification *> *notifications));
/// Removes all of them for nil.
extern HIDDEN void UNRemoveDelivered(NSArray<NSString *> *identifiers);

/// The next time of a trigger from now, or nil.
extern HIDDEN NSDate *UNNextDate(UNTriggerKind kind, double interval, NSDateComponents *components) NS_RETURNS_RETAINED;
/// The type of a file to attach, from what the program says it is or its extension, or nil.
extern HIDDEN NSString *UNAttachmentType(NSString *hint, NSString *extension) NS_RETURNS_RETAINED;

/// Whether two objects, or none, are the same.
static inline BOOL UNSame(id one, id other) { return one == other || [one isEqual:other]; }

@interface UNNotificationTrigger (Internal)
@property (readonly) UNTriggerKind kind;
- (instancetype)initWithRepeats:(BOOL)repeats;
@end

@interface UNNotification (Internal)
- (instancetype)initWithRequest:(UNNotificationRequest *)request date:(NSDate *)date;
@end

@interface UNNotificationResponse (Internal)
- (instancetype)initWithNotification:(UNNotification *)notification actionIdentifier:(NSString *)actionIdentifier;
@end

@interface UNNotificationSettings (Internal)
- (instancetype)initWithStatus:(UNAuthorizationStatus)status;
@end

#import "Bridge.h"

// Triggers, requests, and what comes of them.

@implementation UNNotificationTrigger

- (instancetype)initWithRepeats:(BOOL)repeats {
    if ((self = [super init])) _repeats = repeats;
    return self;
}

- (UNTriggerKind)kind { return UNTriggerPush; }
- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object { return [object class] == self.class && [object repeats] == _repeats; }
- (NSUInteger)hash { return (NSUInteger)self.kind; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeBool:_repeats forKey:@"repeats"]; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithRepeats:[coder decodeBoolForKey:@"repeats"]]; }
@end

@implementation UNPushNotificationTrigger
@end

@implementation UNTimeIntervalNotificationTrigger

+ (instancetype)triggerWithTimeInterval:(NSTimeInterval)timeInterval repeats:(BOOL)repeats {
    if (!(timeInterval > 0)) [NSException raise:NSInternalInconsistencyException format:@"time interval must be greater than 0"];
    if (repeats && timeInterval < 60) [NSException raise:NSInternalInconsistencyException format:@"time interval must be at least 60 if repeating"];
    UNTimeIntervalNotificationTrigger *trigger = [[self alloc] initWithRepeats:repeats];
    trigger->_timeInterval = timeInterval;
    return trigger;
}

- (UNTriggerKind)kind { return UNTriggerInterval; }

/// QUIRK: the interval is counted from now each time, and not from when the trigger was made. Observed on macOS 27.0; the test
/// is "triggers" in Tests/main.swift.
- (NSDate *)nextTriggerDate { return UNNextDate(UNTriggerInterval, _timeInterval, nil); }

- (BOOL)isEqual:(id)object { return [super isEqual:object] && [object timeInterval] == _timeInterval; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; repeats: %@, timeInterval: %f>", self.class, self, self.repeats ? @"YES" : @"NO", _timeInterval];
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeDouble:_timeInterval forKey:@"timeInterval"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _timeInterval = [coder decodeDoubleForKey:@"timeInterval"];
    return self;
}
@end

@implementation UNCalendarNotificationTrigger

+ (instancetype)triggerWithDateMatchingComponents:(NSDateComponents *)dateComponents repeats:(BOOL)repeats {
    UNCalendarNotificationTrigger *trigger = [[self alloc] initWithRepeats:repeats];
    trigger->_dateComponents = [dateComponents copy];
    return trigger;
}

- (UNTriggerKind)kind { return UNTriggerCalendar; }
- (NSDate *)nextTriggerDate { return UNNextDate(UNTriggerCalendar, 0, _dateComponents); }

- (BOOL)isEqual:(id)object { return [super isEqual:object] && UNSame(_dateComponents, [object dateComponents]); }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; dateComponents: %@, repeats: %@>", self.class, self, _dateComponents, self.repeats ? @"YES" : @"NO"];
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_dateComponents forKey:@"dateComponents"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _dateComponents = [coder decodeObjectOfClass:NSDateComponents.class forKey:@"dateComponents"];
    return self;
}
@end

@implementation UNNotificationRequest

+ (instancetype)requestWithIdentifier:(NSString *)identifier content:(UNNotificationContent *)content trigger:(UNNotificationTrigger *)trigger {
    if (!identifier) [NSException raise:NSInternalInconsistencyException format:@"Invalid parameter not satisfying: identifier != nil"];
    UNNotificationRequest *request = [self new];
    request->_identifier = [identifier copy];
    request->_content = [content copy];
    request->_trigger = [trigger copy];
    return request;
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UNNotificationRequest.class]) return NO;
    UNNotificationRequest *other = object;
    return UNSame(_identifier, other.identifier) && UNSame(_content, other.content) && UNSame(_trigger, other.trigger);
}
- (NSUInteger)hash { return _identifier.hash; }
- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; identifier: %@, content: %@, trigger: %@>", self.class, self, _identifier, _content, _trigger];
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_identifier forKey:@"identifier"];
    [coder encodeObject:_content forKey:@"content"];
    [coder encodeObject:_trigger forKey:@"trigger"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _identifier = [coder decodeObjectOfClass:NSString.class forKey:@"identifier"];
        _content = [coder decodeObjectOfClass:UNNotificationContent.class forKey:@"content"];
        _trigger = [coder decodeObjectOfClass:UNNotificationTrigger.class forKey:@"trigger"];
    }
    return self;
}
@end

@implementation UNNotification

- (instancetype)initWithRequest:(UNNotificationRequest *)request date:(NSDate *)date {
    if ((self = [super init])) {
        _request = [request copy];
        _date = [date copy];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object { return [object isKindOfClass:UNNotification.class] && UNSame(_date, [object date]) && UNSame(_request, [object request]); }
- (NSUInteger)hash { return _date.hash ^ _request.hash; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_request forKey:@"request"];
    [coder encodeObject:_date forKey:@"date"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithRequest:[coder decodeObjectOfClass:UNNotificationRequest.class forKey:@"request"]
                            date:[coder decodeObjectOfClass:NSDate.class forKey:@"date"]];
}
@end

@implementation UNNotificationResponse

- (instancetype)initWithNotification:(UNNotification *)notification actionIdentifier:(NSString *)actionIdentifier {
    if ((self = [super init])) {
        _notification = [notification copy];
        _actionIdentifier = [actionIdentifier copy];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    return [object class] == self.class && UNSame(_actionIdentifier, [object actionIdentifier]) && UNSame(_notification, [object notification]);
}
- (NSUInteger)hash { return _actionIdentifier.hash ^ _notification.hash; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_notification forKey:@"notification"];
    [coder encodeObject:_actionIdentifier forKey:@"actionIdentifier"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithNotification:[coder decodeObjectOfClass:UNNotification.class forKey:@"notification"]
                     actionIdentifier:[coder decodeObjectOfClass:NSString.class forKey:@"actionIdentifier"]];
}
@end

@implementation UNTextInputNotificationResponse
/// Nothing lets a person write in a notification.
- (NSString *)userText { return @""; }
@end

@implementation UNNotificationServiceExtension
// Nothing runs these extensions. This is what one does that overrides nothing.
- (void)didReceiveNotificationRequest:(UNNotificationRequest *)request withContentHandler:(void (^)(UNNotificationContent *))contentHandler { contentHandler(request.content); }
- (void)serviceExtensionTimeWillExpire {}
@end

#import "Bridge.h"

// Newer members are here on every system this builds for.
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"

@interface UNNotificationContent (Values)
/// The properties that were set, by their names.
@property (readonly) NSMutableDictionary<NSString *, id> *values;
@end

@implementation UNNotificationContent {
    NSMutableDictionary<NSString *, id> *_values;
}

- (instancetype)init {
    if ((self = [super init])) {
        _values = [NSMutableDictionary dictionary];
        // The empty values that a new content has.
        [_values addEntriesFromDictionary:@{@"userInfo": @{}, @"attachments": @[]}];
    }
    return self;
}

- (NSMutableDictionary *)values { return _values; }

- (id)valueOf:(NSString *)name { @synchronized(self) { return _values[name]; } }

// The properties, some of which are texts that are never nil.
#define OBJECT(type, name) - (type *)name { return [self valueOf:@#name]; }
#define TEXT(name) - (NSString *)name { return [self valueOf:@#name] ?: @""; }

OBJECT(NSArray, attachments)
OBJECT(NSNumber, badge)
OBJECT(NSString, body)
TEXT(categoryIdentifier)
OBJECT(UNNotificationSound, sound)
OBJECT(NSString, subtitle)
TEXT(threadIdentifier)
OBJECT(NSString, title)
OBJECT(NSDictionary, userInfo)
TEXT(summaryArgument)
- (NSUInteger)summaryArgumentCount { return [[self valueOf:@"summaryArgumentCount"] unsignedIntegerValue]; }
OBJECT(NSString, targetContentIdentifier)
- (UNNotificationInterruptionLevel)interruptionLevel {
    NSNumber *level = [self valueOf:@"interruptionLevel"];
    return level ? (UNNotificationInterruptionLevel)level.unsignedIntegerValue : UNNotificationInterruptionLevelActive;
}
- (double)relevanceScore { return [[self valueOf:@"relevanceScore"] doubleValue]; }
OBJECT(NSString, filterCriteria)

#undef TEXT
#undef OBJECT

- (UNNotificationContent *)contentByUpdatingWithProvider:(id<UNNotificationContentProviding>)provider error:(NSError **)outError {
    if ([(id)provider isKindOfClass:UNNotificationAttributedMessageContext.class]) return [self copy];
    if (outError) *outError = [NSError errorWithDomain:UNErrorDomain code:UNErrorCodeContentProvidingObjectNotAllowed userInfo:nil];
    return nil;
}

- (id)contentOfClass:(Class)class {
    UNNotificationContent *content = [class new];
    @synchronized(self) { [content->_values setDictionary:_values]; }
    return content;
}

- (id)copyWithZone:(NSZone *)zone { return [self contentOfClass:UNNotificationContent.class]; }
- (id)mutableCopyWithZone:(NSZone *)zone { return [self contentOfClass:UNMutableNotificationContent.class]; }

/// QUIRK: a mutable content isn't equal to an immutable one with the same values. Observed on macOS 27.0; the test is
/// "contents" in Tests/main.swift.
- (BOOL)isEqual:(id)object {
    if (self == object) return YES;
    if ([object class] != self.class) return NO;
    UNNotificationContent *own = [self copy], *other = [object copy];
    return [own->_values isEqual:other->_values];
}

- (NSUInteger)hash { return self.title.hash ^ self.body.hash; }

- (NSString *)description {
    return [NSString stringWithFormat:@"<%@: %p; title: %@, subtitle: %@, body: %@, categoryIdentifier: %@, threadIdentifier: %@>", self.class, self,
                                      self.title ? @"<redacted>" : nil, self.subtitle ? @"<redacted>" : nil, self.body ? @"<redacted>" : nil,
                                      self.categoryIdentifier, self.threadIdentifier];
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { @synchronized(self) { [coder encodeObject:[_values copy] forKey:@"values"]; } }

- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSSet *classes = [NSSet setWithObjects:NSDictionary.class, NSArray.class, NSString.class, NSNumber.class, NSDate.class, NSData.class, NSURL.class,
                                           NSNull.class, UNNotificationSound.class, UNNotificationAttachment.class, nil];
    NSDictionary *values = [coder decodeObjectOfClasses:classes forKey:@"values"];
    if ([values isKindOfClass:NSDictionary.class]) [_values setDictionary:values];
    return self;
}
@end

@implementation UNMutableNotificationContent

- (void)set:(NSString *)name to:(id)value { @synchronized(self) { self.values[name] = [value copy]; } }

#define OBJECT(type, name, setter) - (type *)name { return super.name; } - (void)setter:(type *)value { [self set:@#name to:value]; }
#define NUMBER(type, name, setter, number) - (type)name { return super.name; } - (void)setter:(type)value { [self set:@#name to:@(number)]; }

OBJECT(NSArray, attachments, setAttachments)
OBJECT(NSNumber, badge, setBadge)
OBJECT(NSString, body, setBody)
OBJECT(NSString, categoryIdentifier, setCategoryIdentifier)
OBJECT(UNNotificationSound, sound, setSound)
OBJECT(NSString, subtitle, setSubtitle)
OBJECT(NSString, threadIdentifier, setThreadIdentifier)
OBJECT(NSString, title, setTitle)
OBJECT(NSDictionary, userInfo, setUserInfo)
OBJECT(NSString, summaryArgument, setSummaryArgument)
NUMBER(NSUInteger, summaryArgumentCount, setSummaryArgumentCount, value)
OBJECT(NSString, targetContentIdentifier, setTargetContentIdentifier)
NUMBER(UNNotificationInterruptionLevel, interruptionLevel, setInterruptionLevel, (NSUInteger)value)
/// QUIRK: a score is kept from 0 to 1. Observed for a greater one on macOS 27.0; the test is "contents" in Tests/main.swift.
NUMBER(double, relevanceScore, setRelevanceScore, fmin(fmax(value, 0), 1))
OBJECT(NSString, filterCriteria, setFilterCriteria)

#undef NUMBER
#undef OBJECT
@end

@implementation UNNotificationSound {
    /// nil for the default sound.
    NSString *_name;
    BOOL _isCritical;
    float _volume;
}

- (instancetype)initWithName:(NSString *)name critical:(BOOL)isCritical volume:(float)volume {
    if ((self = [super init])) {
        _name = [name copy];
        _isCritical = isCritical;
        _volume = volume;
    }
    return self;
}

+ (UNNotificationSound *)defaultSound { return [[self alloc] initWithName:nil critical:NO volume:1]; }
+ (UNNotificationSound *)defaultCriticalSound { return [self defaultCriticalSoundWithAudioVolume:1]; }
+ (instancetype)defaultCriticalSoundWithAudioVolume:(float)volume { return [[self alloc] initWithName:nil critical:YES volume:volume]; }
+ (instancetype)soundNamed:(UNNotificationSoundName)name { return [[self alloc] initWithName:name critical:NO volume:1]; }
+ (instancetype)criticalSoundNamed:(UNNotificationSoundName)name { return [self criticalSoundNamed:name withAudioVolume:1]; }
+ (instancetype)criticalSoundNamed:(UNNotificationSoundName)name withAudioVolume:(float)volume { return [[self alloc] initWithName:name critical:YES volume:volume]; }

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UNNotificationSound.class]) return NO;
    UNNotificationSound *other = object;
    return UNSame(_name, other->_name) && _isCritical == other->_isCritical && _volume == other->_volume;
}
- (NSUInteger)hash { return _name.hash ^ (NSUInteger)_isCritical; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_name forKey:@"name"];
    [coder encodeBool:_isCritical forKey:@"critical"];
    [coder encodeFloat:_volume forKey:@"volume"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithName:[coder decodeObjectOfClass:NSString.class forKey:@"name"]
                     critical:[coder decodeBoolForKey:@"critical"]
                       volume:[coder decodeFloatForKey:@"volume"]];
}
@end

@implementation UNNotificationAttachment

- (instancetype)initWithIdentifier:(NSString *)identifier URL:(NSURL *)URL type:(NSString *)type {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _URL = [URL copy];
        _type = [type copy];
    }
    return self;
}

/// QUIRK: only the file's type is looked at here, and not whether there is a file. Observed on macOS 27.0; the test is
/// "attachments" in Tests/main.swift.
+ (instancetype)attachmentWithIdentifier:(NSString *)identifier URL:(NSURL *)URL options:(NSDictionary *)options error:(NSError **)error {
    NSString *type = UNAttachmentType(options[UNNotificationAttachmentOptionsTypeHintKey], URL.pathExtension ?: @"");
    if (type) return [[self alloc] initWithIdentifier:identifier URL:URL type:type];
    if (error) {
        *error = [NSError errorWithDomain:UNErrorDomain
                                     code:UNErrorCodeAttachmentUnrecognizedType
                                 userInfo:@{NSLocalizedDescriptionKey: @"Unrecognized attachment file type"}];
    }
    return nil;
}

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:UNNotificationAttachment.class]) return NO;
    UNNotificationAttachment *other = object;
    return UNSame(_identifier, other.identifier) && UNSame(_URL, other.URL) && UNSame(_type, other.type);
}
- (NSUInteger)hash { return _identifier.hash; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_identifier forKey:@"identifier"];
    [coder encodeObject:_URL forKey:@"URL"];
    [coder encodeObject:_type forKey:@"type"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithIdentifier:[coder decodeObjectOfClass:NSString.class forKey:@"identifier"]
                                URL:[coder decodeObjectOfClass:NSURL.class forKey:@"URL"]
                               type:[coder decodeObjectOfClass:NSString.class forKey:@"type"]];
}
@end

@implementation UNNotificationAttributedMessageContext
/// Nothing shows who sent a message: a content that this updates stays as it is.
+ (instancetype)contextWithSendMessageIntent:(INSendMessageIntent *)sendMessageIntent attributedContent:(NSAttributedString *)attributedContent { return [self new]; }
@end

@implementation NSString (UNUserNotificationCenterSupport)
/// The text in the program's strings now, and not in the language of when the notification is delivered.
+ (NSString *)localizedUserNotificationStringForKey:(NSString *)key arguments:(NSArray *)arguments {
    NSMutableString *format = [[NSBundle.mainBundle localizedStringForKey:key value:nil table:nil] mutableCopy];
    // Only %@ and %1$@ are replaced, as the arguments are objects.
    NSRegularExpression *places = [NSRegularExpression regularExpressionWithPattern:@"%(?:(\\d+)\\$)?@|%%" options:0 error:NULL];
    NSMutableString *result = [NSMutableString string];
    __block NSUInteger end = 0, next = 0;
    [places enumerateMatchesInString:format options:0 range:NSMakeRange(0, format.length) usingBlock:^(NSTextCheckingResult *match, NSMatchingFlags flags, BOOL *stop) {
        [result appendString:[format substringWithRange:NSMakeRange(end, match.range.location - end)]];
        end = NSMaxRange(match.range);
        if ([[format substringWithRange:match.range] isEqualToString:@"%%"]) {
            [result appendString:@"%"];
            return;
        }
        NSRange number = [match rangeAtIndex:1];
        NSUInteger index = number.location == NSNotFound ? next++ : (NSUInteger)[format substringWithRange:number].integerValue - 1;
        [result appendString:index < arguments.count ? [arguments[index] description] : [format substringWithRange:match.range]];
    }];
    [result appendString:[format substringFromIndex:end]];
    return result;
}
@end

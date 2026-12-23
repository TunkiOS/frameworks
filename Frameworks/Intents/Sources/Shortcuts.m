#import "Values.h"
#import <objc/runtime.h>
#include <stdarg.h>

// Shortcuts and focus, neither of which anything here has, and what Intents adds to other frameworks' classes.

@implementation INShortcut

IN_VALUE

- (instancetype)initWithIntent:(INIntent *)intent {
    if ((self = [super init])) _intent = [intent copy];
    return self;
}
- (instancetype)initWithUserActivity:(NSUserActivity *)userActivity {
    if ((self = [super init])) _userActivity = userActivity;
    return self;
}
@end

@implementation INVoiceShortcut
IN_VALUE
@end

/// Handlers are called in the background.
static void Answer(dispatch_block_t body) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), body); }

@implementation INVoiceShortcutCenter

+ (INVoiceShortcutCenter *)sharedCenter {
    static INVoiceShortcutCenter *center;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ center = [[self alloc] init]; });
    return center;
}

// The person can't record any shortcuts.
- (void)getAllVoiceShortcutsWithCompletion:(void (^)(NSArray<INVoiceShortcut *> *, NSError *))completionHandler { Answer(^{ completionHandler(@[], nil); }); }
- (void)getVoiceShortcutWithIdentifier:(NSUUID *)identifier completion:(void (^)(INVoiceShortcut *, NSError *))completionHandler {
    Answer(^{ completionHandler(nil, nil); });
}
- (void)setShortcutSuggestions:(NSArray<INShortcut *> *)suggestions {}
@end

@implementation INFocusStatusCenter

+ (INFocusStatusCenter *)defaultCenter {
    static INFocusStatusCenter *center;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ center = [[self alloc] init]; });
    return center;
}

- (INFocusStatus *)focusStatus { return [[INFocusStatus alloc] initWithIsFocused:nil]; }

/// No program can learn whether the person is focused, and the person can't allow it.
- (INFocusStatusAuthorizationStatus)authorizationStatus { return INFocusStatusAuthorizationStatusRestricted; }
- (void)requestAuthorizationWithCompletionHandler:(void (^)(INFocusStatusAuthorizationStatus))completionHandler {
    if (completionHandler) Answer(^{ completionHandler(INFocusStatusAuthorizationStatusRestricted); });
}
@end

/// A placemark with the values that an app gives it.
HIDDEN @interface INPlacemark : CLPlacemark
@end

@implementation INPlacemark {
    CLLocation *_location;
    NSString *_name;
    /// A CNPostalAddress.
    id _postalAddress;
}

+ (INPlacemark *)placemarkAt:(CLLocation *)location name:(NSString *)name postalAddress:(id)postalAddress {
    // The headers hide init, which NSObject has.
    INPlacemark *placemark = [(id)[self alloc] init];
    placemark->_location = [location copy];
    placemark->_name = [name copy];
    placemark->_postalAddress = [postalAddress copy];
    return placemark;
}

- (CLLocation *)location { return _location; }
- (NSString *)name { return _name; }
- (id)postalAddress { return _postalAddress; }

/// A part of the address, or nil if it is empty.
- (NSString *)part:(NSString *)key {
    NSString *part = [_postalAddress valueForKey:key];
    return part.length ? part : nil;
}
- (NSString *)thoroughfare { return [self part:@"street"]; }
- (NSString *)locality { return [self part:@"city"]; }
- (NSString *)administrativeArea { return [self part:@"state"]; }
- (NSString *)postalCode { return [self part:@"postalCode"]; }
- (NSString *)country { return [self part:@"country"]; }
- (NSString *)ISOcountryCode { return [self part:@"ISOCountryCode"]; }

- (id)copyWithZone:(NSZone *)zone { return self; }
- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:INPlacemark.class]) return NO;
    INPlacemark *other = object;
    BOOL isSameAddress = _postalAddress == other->_postalAddress || [_postalAddress isEqual:other->_postalAddress];
    return isSameAddress && (_name == other->_name || [_name isEqual:other->_name]) && [_location distanceFromLocation:other->_location] == 0;
}
- (NSUInteger)hash { return _name.hash; }

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_location forKey:@"location"];
    [coder encodeObject:_name forKey:@"name"];
    [coder encodeObject:_postalAddress forKey:@"postalAddress"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    // Contacts is only there if the app has an address.
    Class address = NSClassFromString(@"CNPostalAddress");
    self = [INPlacemark placemarkAt:[coder decodeObjectOfClass:CLLocation.class forKey:@"location"]
                               name:[coder decodeObjectOfClass:NSString.class forKey:@"name"]
                      postalAddress:address ? [coder decodeObjectOfClass:address forKey:@"postalAddress"] : nil];
    return self;
}
@end

@implementation CLPlacemark (INIntentsAdditions)
+ (instancetype)placemarkWithLocation:(CLLocation *)location name:(NSString *)name postalAddress:(CNPostalAddress *)postalAddress {
    return (id)[INPlacemark placemarkAt:location name:name postalAddress:postalAddress];
}
@end

@implementation NSString (Intents)

/// The text in the app's strings now, and not in the language of when it is shown.
///
/// QUIRK: only the places of objects are filled in. Observed on macOS 27.0 with %d; the test is "additions" in Tests/main.swift.
+ (NSString *)deferredLocalizedIntentsStringWithFormat:(NSString *)format fromTable:(NSString *)table arguments:(va_list)arguments {
    NSMutableArray *objects = [NSMutableArray array];
    for (NSInteger index = INFormatCount(format); index > 0; index--) [objects addObject:va_arg(arguments, id) ?: @"(null)"];
    return INFormat([NSBundle.mainBundle localizedStringForKey:format value:nil table:table], objects);
}
+ (NSString *)deferredLocalizedIntentsStringWithFormat:(NSString *)format, ... {
    va_list arguments;
    va_start(arguments, format);
    NSString *text = [self deferredLocalizedIntentsStringWithFormat:format fromTable:nil arguments:arguments];
    va_end(arguments);
    return text;
}
+ (NSString *)deferredLocalizedIntentsStringWithFormat:(NSString *)format fromTable:(NSString *)table, ... {
    va_list arguments;
    va_start(arguments, table);
    NSString *text = [self deferredLocalizedIntentsStringWithFormat:format fromTable:table arguments:arguments];
    va_end(arguments);
    return text;
}
@end

@implementation NSUserActivity (IntentsAdditions)

/// Nothing hands an app an interaction.
- (INInteraction *)interaction { return nil; }

static char phraseKey;
- (NSString *)suggestedInvocationPhrase { return objc_getAssociatedObject(self, &phraseKey); }
- (void)setSuggestedInvocationPhrase:(NSString *)phrase { objc_setAssociatedObject(self, &phraseKey, phrase, OBJC_ASSOCIATION_COPY); }
@end

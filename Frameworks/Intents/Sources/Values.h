#import <Intents/Intents.h>

// What the classes share. Most of them only hold values, so that they are copied, compared and archived by their instance
// variables.

#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
// Which initializers of the headers are designated isn't how these classes are made.
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"

#define HIDDEN __attribute__((visibility("hidden")))

/// Another object of the same class with the same values.
extern HIDDEN id INCopyValues(id object) NS_RETURNS_RETAINED;
/// Whether two objects are of one class and have equal values.
extern HIDDEN BOOL INSameValues(id one, id other);
extern HIDDEN NSUInteger INHashValues(id object);
/// The class and the values, one on each line.
extern HIDDEN NSString *INDescribeValues(id object);
/// Archives the values, but for the objects that can't be archived securely.
extern HIDDEN void INEncodeValues(id object, NSCoder *coder);
extern HIDDEN void INDecodeValues(id object, NSCoder *coder);

/// What a class of values has, whose copies are of a class of their own (`copied`).
#define IN_VALUE_COPIED(copied) \
    - (id)copyWithZone:(NSZone *)zone { return copied; } \
    - (BOOL)isEqual:(id)object { return INSameValues(self, object); } \
    - (NSUInteger)hash { return INHashValues(self); } \
    - (NSString *)description { return INDescribeValues(self); } \
    + (BOOL)supportsSecureCoding { return YES; } \
    - (void)encodeWithCoder:(NSCoder *)coder { INEncodeValues(self, coder); } \
    - (instancetype)initWithCoder:(NSCoder *)coder { \
        if ((self = [super init])) INDecodeValues(self, coder); \
        return self; \
    }
/// Values that never change need no copies.
#define IN_VALUE IN_VALUE_COPIED(self)
#define IN_CHANGING_VALUE IN_VALUE_COPIED(INCopyValues(self))

/// A response of the system's, with the last of its codes.
#define IN_RESPONSE(type, last) \
    - (instancetype)initWithCode:(type)code userActivity:(NSUserActivity *)userActivity { \
        if ((self = [super init])) { \
            _code = code; \
            self.userActivity = userActivity; \
        } \
        return self; \
    } \
    - (NSInteger)lastCode { return last; }

/// Adds the methods of a property that a subclass of `base` declares dynamic. The values are kept by name with the methods
/// below. It is NO if the selector isn't one of theirs.
extern HIDDEN BOOL INResolveProperty(Class class, Class base, SEL selector);

/// What keeps the values of dynamic properties.
@protocol INKeepsValues
- (id)keptValueOf:(NSString *)name;
- (void)keepValue:(id)value of:(NSString *)name;
@end

@interface INIntent (Internal) <INKeepsValues>
@end

@interface INIntentResponse (Internal) <INKeepsValues>
/// The last code that is known, for a response of the system's, or 0 for an app's.
@property (readonly) NSInteger lastCode;
@end

typedef NS_ENUM(NSInteger, INOutcome) {
    INOutcomeSuccess, INOutcomeNeedsValue, INOutcomeNotRequired, INOutcomeUnsupported, INOutcomeDisambiguation, INOutcomeConfirmation
};

@interface INIntentResolutionResult (Internal)
- (instancetype)initWithOutcome:(INOutcome)outcome value:(id)value;
- (instancetype)initWithOutcome:(INOutcome)outcome value:(id)value reason:(NSInteger)reason;
/// The same outcome as another result's.
- (instancetype)initWithResult:(INIntentResolutionResult *)result;
@end

@interface INReservation (Internal)
- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
                          bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
                reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL;
@end

// The functions of Bridge.swift.

extern HIDDEN NSArray *INReadProperty(NSString *name, NSString *attributes) NS_RETURNS_RETAINED;
/// The kinds of INReadProperty.
typedef NS_ENUM(NSInteger, INPropertyKind) { INPropertyObject = 1, INPropertyInteger, INPropertyBoolean, INPropertyDouble, INPropertyFloat };
extern HIDDEN NSInteger INHandlingStatus(NSInteger code, BOOL continuesInApp, NSInteger last);
extern HIDDEN NSString *INShownName(NSString *name, NSString *components, NSString *handle) NS_RETURNS_RETAINED;
extern HIDDEN NSInteger INFormatCount(NSString *format);
extern HIDDEN NSString *INFormat(NSString *format, NSArray *arguments) NS_RETURNS_RETAINED;

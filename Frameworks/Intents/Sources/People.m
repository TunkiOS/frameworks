#import "Values.h"

// People, how they are reached, and the calls with them.

@implementation INPersonHandle

IN_VALUE

- (instancetype)initWithValue:(NSString *)value type:(INPersonHandleType)type label:(INPersonHandleLabel)label {
    if ((self = [super init])) {
        _value = [value copy];
        _type = type;
        _label = [label copy];
    }
    return self;
}
- (instancetype)initWithValue:(NSString *)value type:(INPersonHandleType)type { return [self initWithValue:value type:type label:nil]; }
@end

@implementation INPerson {
    NSString *_givenName;
    BOOL _isMe;
    NSArray<INPersonHandle *> *_aliases;
    INPersonSuggestionType _suggestionType;
}

IN_VALUE

/// Every other initializer comes to this one.
- (instancetype)initWithPersonHandle:(INPersonHandle *)personHandle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                               image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier customIdentifier:(NSString *)customIdentifier
                        relationship:(INPersonRelationship)relationship isMe:(BOOL)isMe isContactSuggestion:(BOOL)isContactSuggestion
                             aliases:(NSArray<INPersonHandle *> *)aliases suggestionType:(INPersonSuggestionType)suggestionType {
    if ((self = [super init])) {
        _personHandle = [personHandle copy];
        _nameComponents = [nameComponents copy];
        _givenName = [displayName copy];
        _image = [image copy];
        _contactIdentifier = [contactIdentifier copy];
        _customIdentifier = [customIdentifier copy];
        _relationship = [relationship copy];
        _isMe = isMe;
        _contactSuggestion = isContactSuggestion;
        _aliases = [aliases copy];
        _suggestionType = suggestionType;
    }
    return self;
}

- (instancetype)initWithPersonHandle:(INPersonHandle *)personHandle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                               image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier customIdentifier:(NSString *)customIdentifier {
    return [self initWithPersonHandle:personHandle nameComponents:nameComponents displayName:displayName image:image contactIdentifier:contactIdentifier
                     customIdentifier:customIdentifier relationship:nil];
}
- (instancetype)initWithPersonHandle:(INPersonHandle *)personHandle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                               image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier customIdentifier:(NSString *)customIdentifier
                        relationship:(INPersonRelationship)relationship {
    return [self initWithPersonHandle:personHandle nameComponents:nameComponents displayName:displayName image:image contactIdentifier:contactIdentifier
                     customIdentifier:customIdentifier relationship:relationship isMe:NO isContactSuggestion:NO aliases:nil suggestionType:INPersonSuggestionTypeNone];
}
- (instancetype)initWithPersonHandle:(INPersonHandle *)personHandle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                               image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier customIdentifier:(NSString *)customIdentifier isMe:(BOOL)isMe {
    return [self initWithPersonHandle:personHandle nameComponents:nameComponents displayName:displayName image:image contactIdentifier:contactIdentifier
                     customIdentifier:customIdentifier isMe:isMe suggestionType:INPersonSuggestionTypeNone];
}
- (instancetype)initWithPersonHandle:(INPersonHandle *)personHandle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                               image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier customIdentifier:(NSString *)customIdentifier isMe:(BOOL)isMe
                      suggestionType:(INPersonSuggestionType)suggestionType {
    return [self initWithPersonHandle:personHandle nameComponents:nameComponents displayName:displayName image:image contactIdentifier:contactIdentifier
                     customIdentifier:customIdentifier relationship:nil isMe:isMe isContactSuggestion:NO aliases:nil suggestionType:suggestionType];
}
- (instancetype)initWithPersonHandle:(INPersonHandle *)personHandle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                               image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier customIdentifier:(NSString *)customIdentifier
                 isContactSuggestion:(BOOL)isContactSuggestion suggestionType:(INPersonSuggestionType)suggestionType {
    return [self initWithPersonHandle:personHandle nameComponents:nameComponents displayName:displayName image:image contactIdentifier:contactIdentifier
                     customIdentifier:customIdentifier relationship:nil isMe:NO isContactSuggestion:isContactSuggestion aliases:nil suggestionType:suggestionType];
}
- (instancetype)initWithPersonHandle:(INPersonHandle *)personHandle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                               image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier customIdentifier:(NSString *)customIdentifier
                             aliases:(NSArray<INPersonHandle *> *)aliases suggestionType:(INPersonSuggestionType)suggestionType {
    return [self initWithPersonHandle:personHandle nameComponents:nameComponents displayName:displayName image:image contactIdentifier:contactIdentifier
                     customIdentifier:customIdentifier relationship:nil isMe:NO isContactSuggestion:NO aliases:aliases suggestionType:suggestionType];
}

// The first initializers, which had a text for a handle.
- (instancetype)initWithHandle:(NSString *)handle nameComponents:(NSPersonNameComponents *)nameComponents displayName:(NSString *)displayName
                         image:(INImage *)image contactIdentifier:(NSString *)contactIdentifier {
    INPersonHandle *personHandle = [[INPersonHandle alloc] initWithValue:handle type:INPersonHandleTypeUnknown];
    return [self initWithPersonHandle:personHandle nameComponents:nameComponents displayName:displayName image:image contactIdentifier:contactIdentifier
                     customIdentifier:nil];
}
- (instancetype)initWithHandle:(NSString *)handle nameComponents:(NSPersonNameComponents *)nameComponents contactIdentifier:(NSString *)contactIdentifier {
    return [self initWithHandle:handle nameComponents:nameComponents displayName:nil image:nil contactIdentifier:contactIdentifier];
}
- (instancetype)initWithHandle:(NSString *)handle displayName:(NSString *)displayName contactIdentifier:(NSString *)contactIdentifier {
    return [self initWithHandle:handle nameComponents:nil displayName:displayName image:nil contactIdentifier:contactIdentifier];
}

- (NSString *)displayName {
    NSString *components = _nameComponents ? [NSPersonNameComponentsFormatter localizedStringFromPersonNameComponents:_nameComponents
                                                                                                                style:NSPersonNameComponentsFormatterStyleDefault
                                                                                                              options:0] : nil;
    return INShownName(_givenName, components, _personHandle.value);
}
- (NSString *)handle { return _personHandle.value; }
- (BOOL)isMe { return _isMe; }
- (NSArray<INPersonHandle *> *)aliases { return _aliases; }
- (INPersonSuggestionType)suggestionType { return _suggestionType; }

// What is said for a person. QUIRK: the hint is the name too. Observed on macOS 27.0; the test is "people" in Tests/main.swift.
- (NSString *)spokenPhrase { return self.displayName; }
- (NSString *)pronunciationHint { return self.displayName; }
- (NSString *)vocabularyIdentifier { return _customIdentifier; }
- (NSArray<id<INSpeakable>> *)alternativeSpeakableMatches { return nil; }
@end

@implementation INCallRecord

IN_VALUE

- (instancetype)initWithIdentifier:(NSString *)identifier dateCreated:(NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType
                    callCapability:(INCallCapability)callCapability callDuration:(NSNumber *)callDuration unseen:(NSNumber *)unseen
                      participants:(NSArray<INPerson *> *)participants numberOfCalls:(NSNumber *)numberOfCalls isCallerIdBlocked:(NSNumber *)isCallerIdBlocked {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _dateCreated = [dateCreated copy];
        _callRecordType = callRecordType;
        _callCapability = callCapability;
        _callDuration = [callDuration copy];
        _unseen = [unseen copy];
        _participants = [participants copy];
        _numberOfCalls = [numberOfCalls copy];
        _isCallerIdBlocked = [isCallerIdBlocked copy];
    }
    return self;
}
- (instancetype)initWithIdentifier:(NSString *)identifier dateCreated:(NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType
                    callCapability:(INCallCapability)callCapability callDuration:(NSNumber *)callDuration unseen:(NSNumber *)unseen {
    return [self initWithIdentifier:identifier dateCreated:dateCreated callRecordType:callRecordType callCapability:callCapability callDuration:callDuration
                             unseen:unseen numberOfCalls:nil];
}
- (instancetype)initWithIdentifier:(NSString *)identifier dateCreated:(NSDate *)dateCreated callRecordType:(INCallRecordType)callRecordType
                    callCapability:(INCallCapability)callCapability callDuration:(NSNumber *)callDuration unseen:(NSNumber *)unseen
                     numberOfCalls:(NSNumber *)numberOfCalls {
    return [self initWithIdentifier:identifier dateCreated:dateCreated caller:nil callRecordType:callRecordType callCapability:callCapability
                       callDuration:callDuration unseen:unseen numberOfCalls:numberOfCalls];
}
- (instancetype)initWithIdentifier:(NSString *)identifier dateCreated:(NSDate *)dateCreated caller:(INPerson *)caller callRecordType:(INCallRecordType)callRecordType
                    callCapability:(INCallCapability)callCapability callDuration:(NSNumber *)callDuration unseen:(NSNumber *)unseen {
    return [self initWithIdentifier:identifier dateCreated:dateCreated caller:caller callRecordType:callRecordType callCapability:callCapability
                       callDuration:callDuration unseen:unseen numberOfCalls:nil];
}
- (instancetype)initWithIdentifier:(NSString *)identifier dateCreated:(NSDate *)dateCreated caller:(INPerson *)caller callRecordType:(INCallRecordType)callRecordType
                    callCapability:(INCallCapability)callCapability callDuration:(NSNumber *)callDuration unseen:(NSNumber *)unseen
                     numberOfCalls:(NSNumber *)numberOfCalls {
    return [self initWithIdentifier:identifier dateCreated:dateCreated callRecordType:callRecordType callCapability:callCapability callDuration:callDuration
                             unseen:unseen participants:caller ? @[caller] : nil numberOfCalls:numberOfCalls isCallerIdBlocked:nil];
}

- (INPerson *)caller { return _participants.firstObject; }
@end

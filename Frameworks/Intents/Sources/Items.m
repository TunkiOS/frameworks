#import "Values.h"

// Things that intents name, and what they are shown and said with.

@implementation INSpeakableString

IN_VALUE

- (instancetype)initWithVocabularyIdentifier:(NSString *)vocabularyIdentifier spokenPhrase:(NSString *)spokenPhrase pronunciationHint:(NSString *)pronunciationHint {
    if ((self = [super init])) {
        _vocabularyIdentifier = [vocabularyIdentifier copy];
        _spokenPhrase = [spokenPhrase copy];
        _pronunciationHint = [pronunciationHint copy];
    }
    return self;
}

/// QUIRK: the phrase is the identifier too. Observed on macOS 27.0; the test is "items" in Tests/main.swift.
- (instancetype)initWithSpokenPhrase:(NSString *)spokenPhrase {
    return [self initWithVocabularyIdentifier:spokenPhrase spokenPhrase:spokenPhrase pronunciationHint:nil];
}

@synthesize spokenPhrase = _spokenPhrase, vocabularyIdentifier = _vocabularyIdentifier, pronunciationHint = _pronunciationHint;
- (NSString *)identifier { return _vocabularyIdentifier; }
- (NSArray<id<INSpeakable>> *)alternativeSpeakableMatches { return nil; }
@end

@implementation INObject

IN_CHANGING_VALUE

@synthesize identifier = _identifier, pronunciationHint = _pronunciationHint, alternativeSpeakableMatches = _alternativeSpeakableMatches;

- (instancetype)initWithIdentifier:(NSString *)identifier displayString:(NSString *)displayString pronunciationHint:(NSString *)pronunciationHint
                    subtitleString:(NSString *)subtitleString displayImage:(INImage *)displayImage {
    if ((self = [super init])) {
        _identifier = [identifier copy];
        _displayString = [displayString copy];
        _pronunciationHint = [pronunciationHint copy];
        _subtitleString = [subtitleString copy];
        _displayImage = displayImage;
    }
    return self;
}
- (instancetype)initWithIdentifier:(NSString *)identifier displayString:(NSString *)displayString subtitleString:(NSString *)subtitleString displayImage:(INImage *)displayImage {
    return [self initWithIdentifier:identifier displayString:displayString pronunciationHint:nil subtitleString:subtitleString displayImage:displayImage];
}
- (instancetype)initWithIdentifier:(NSString *)identifier displayString:(NSString *)displayString pronunciationHint:(NSString *)pronunciationHint {
    return [self initWithIdentifier:identifier displayString:displayString pronunciationHint:pronunciationHint subtitleString:nil displayImage:nil];
}
- (instancetype)initWithIdentifier:(NSString *)identifier displayString:(NSString *)displayString {
    return [self initWithIdentifier:identifier displayString:displayString pronunciationHint:nil];
}

- (NSString *)spokenPhrase { return _displayString; }
- (NSString *)vocabularyIdentifier { return _identifier; }
@end

@implementation INObjectSection

IN_VALUE

- (instancetype)initWithTitle:(NSString *)title items:(NSArray *)items {
    if ((self = [super init])) {
        _title = [title copy];
        _items = [items copy];
    }
    return self;
}
@end

@implementation INObjectCollection

IN_CHANGING_VALUE

- (instancetype)initWithSections:(NSArray<INObjectSection *> *)sections {
    if ((self = [super init])) _sections = [sections copy];
    return self;
}
- (instancetype)initWithItems:(NSArray *)items { return [self initWithSections:@[[[INObjectSection alloc] initWithTitle:nil items:items]]]; }

- (NSArray *)allItems {
    NSMutableArray *items = [NSMutableArray array];
    for (INObjectSection *section in _sections) [items addObjectsFromArray:section.items];
    return items;
}
@end

@implementation INImage {
    // One of these.
    NSString *_name;
    NSData *_data;
    NSURL *_URL;
    /// The size of the image at the URL, or 0.
    double _width, _height;
}

IN_VALUE

- (instancetype)initWithName:(NSString *)name data:(NSData *)data URL:(NSURL *)URL width:(double)width height:(double)height {
    if ((self = [super init])) {
        _name = [name copy];
        _data = [data copy];
        _URL = [URL copy];
        _width = width;
        _height = height;
    }
    return self;
}

+ (instancetype)imageNamed:(NSString *)name { return [[self alloc] initWithName:name data:nil URL:nil width:0 height:0]; }
+ (instancetype)imageWithImageData:(NSData *)imageData { return [[self alloc] initWithName:nil data:imageData URL:nil width:0 height:0]; }
+ (instancetype)imageWithURL:(NSURL *)URL { return [self imageWithURL:URL width:0 height:0]; }
+ (instancetype)imageWithURL:(NSURL *)URL width:(double)width height:(double)height {
    return URL ? [[self alloc] initWithName:nil data:nil URL:URL width:width height:height] : nil;
}
@end

@implementation INFile {
    /// nil for a file that is read when its data is asked for.
    NSData *_ownData;
}

- (instancetype)initWithData:(NSData *)data fileURL:(NSURL *)fileURL filename:(NSString *)filename typeIdentifier:(NSString *)typeIdentifier {
    if ((self = [super init])) {
        _ownData = [data copy];
        _fileURL = [fileURL copy];
        _filename = [filename copy];
        _typeIdentifier = [typeIdentifier copy];
    }
    return self;
}

+ (INFile *)fileWithData:(NSData *)data filename:(NSString *)filename typeIdentifier:(NSString *)typeIdentifier {
    return [[self alloc] initWithData:data fileURL:nil filename:filename typeIdentifier:typeIdentifier];
}
+ (INFile *)fileWithFileURL:(NSURL *)fileURL filename:(NSString *)filename typeIdentifier:(NSString *)typeIdentifier {
    return [[self alloc] initWithData:nil fileURL:fileURL filename:filename ?: fileURL.lastPathComponent typeIdentifier:typeIdentifier];
}

- (NSData *)data { return _ownData ?: [NSData dataWithContentsOfURL:_fileURL] ?: NSData.data; }

- (BOOL)isEqual:(id)object { return INSameValues(self, object); }
- (NSUInteger)hash { return INHashValues(self); }
- (NSString *)description { return INDescribeValues(self); }
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder { INEncodeValues(self, coder); }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) INDecodeValues(self, coder);
    return self;
}
@end

@implementation INSendMessageAttachment
+ (INSendMessageAttachment *)attachmentWithAudioMessageFile:(INFile *)audioMessageFile {
    INSendMessageAttachment *attachment = [self new];
    attachment->_audioMessageFile = audioMessageFile;
    return attachment;
}
@end

@implementation INPaymentMethod

IN_VALUE

- (instancetype)initWithType:(INPaymentMethodType)type name:(NSString *)name identificationHint:(NSString *)identificationHint icon:(INImage *)icon {
    if ((self = [super init])) {
        _type = type;
        _name = [name copy];
        _identificationHint = [identificationHint copy];
        _icon = [icon copy];
    }
    return self;
}
+ (instancetype)applePayPaymentMethod { return [[self alloc] initWithType:INPaymentMethodTypeApplePay name:nil identificationHint:nil icon:nil]; }
@end

@implementation INDateComponentsRange {
    /// The rule of EventKit that a range was made with.
    id _eventRule;
}

IN_VALUE

- (instancetype)initWithStartDateComponents:(NSDateComponents *)startDateComponents endDateComponents:(NSDateComponents *)endDateComponents
                             recurrenceRule:(id)recurrenceRule {
    if ((self = [super init])) {
        _startDateComponents = [startDateComponents copy];
        _endDateComponents = [endDateComponents copy];
        _recurrenceRule = [recurrenceRule copy];
    }
    return self;
}
- (instancetype)initWithStartDateComponents:(NSDateComponents *)startDateComponents endDateComponents:(NSDateComponents *)endDateComponents {
    return [self initWithStartDateComponents:startDateComponents endDateComponents:endDateComponents recurrenceRule:nil];
}
/// The rule is only kept to be given back: INRecurrenceRule isn't there on macOS.
- (instancetype)initWithEKRecurrenceRule:(EKRecurrenceRule *)recurrenceRule {
    if ((self = [super init])) _eventRule = recurrenceRule;
    return self;
}
- (EKRecurrenceRule *)EKRecurrenceRule { return _eventRule; }
@end

@implementation INReservation

IN_VALUE

- (instancetype)initWithItemReference:(INSpeakableString *)itemReference reservationNumber:(NSString *)reservationNumber
                          bookingTime:(NSDate *)bookingTime reservationStatus:(INReservationStatus)reservationStatus
                reservationHolderName:(NSString *)reservationHolderName actions:(NSArray<INReservationAction *> *)actions URL:(NSURL *)URL {
    if ((self = [super init])) {
        _itemReference = [itemReference copy];
        _reservationNumber = [reservationNumber copy];
        _bookingTime = [bookingTime copy];
        _reservationStatus = reservationStatus;
        _reservationHolderName = [reservationHolderName copy];
        _actions = [actions copy];
        _URL = [URL copy];
    }
    return self;
}
@end

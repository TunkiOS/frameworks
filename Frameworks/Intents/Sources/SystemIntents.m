#import "Values.h"

// The intents that the system has, and their responses.

@implementation INAnswerCallIntent

- (instancetype)initWithAudioRoute:(INCallAudioRoute)audioRoute callIdentifier:(NSString *)callIdentifier {
    if ((self = [super init])) {
        _audioRoute = audioRoute;
        _callIdentifier = [callIdentifier copy];
    }
    return self;
}
@end

@implementation INEditMessageIntent

- (instancetype)initWithMessageIdentifier:(NSString *)messageIdentifier editedContent:(NSString *)editedContent {
    if ((self = [super init])) {
        _messageIdentifier = [messageIdentifier copy];
        _editedContent = [editedContent copy];
    }
    return self;
}
@end

@implementation INGetReservationDetailsIntent

- (instancetype)initWithReservationContainerReference:(INSpeakableString *)reservationContainerReference
            reservationItemReferences:(NSArray<INSpeakableString *> *)reservationItemReferences {
    if ((self = [super init])) {
        _reservationContainerReference = [reservationContainerReference copy];
        _reservationItemReferences = [reservationItemReferences copy];
    }
    return self;
}
@end

@implementation INHangUpCallIntent

- (instancetype)initWithCallIdentifier:(NSString *)callIdentifier {
    if ((self = [super init])) {
        _callIdentifier = [callIdentifier copy];
    }
    return self;
}
@end

@implementation INShareFocusStatusIntent

- (instancetype)initWithFocusStatus:(INFocusStatus *)focusStatus {
    if ((self = [super init])) {
        _focusStatus = [focusStatus copy];
    }
    return self;
}
@end

@implementation INStartCallIntent

- (instancetype)initWithCallRecordFilter:(INCallRecordFilter *)callRecordFilter callRecordToCallBack:(INCallRecord *)callRecordToCallBack
            audioRoute:(INCallAudioRoute)audioRoute destinationType:(INCallDestinationType)destinationType
            contacts:(NSArray<INPerson *> *)contacts callCapability:(INCallCapability)callCapability {
    if ((self = [super init])) {
        _callRecordFilter = [callRecordFilter copy];
        _callRecordToCallBack = [callRecordToCallBack copy];
        _audioRoute = audioRoute;
        _destinationType = destinationType;
        _contacts = [contacts copy];
        _callCapability = callCapability;
    }
    return self;
}
@end

@implementation INUnsendMessagesIntent

- (instancetype)initWithMessageIdentifiers:(NSArray<NSString *> *)messageIdentifiers {
    if ((self = [super init])) {
        _messageIdentifiers = [messageIdentifiers copy];
    }
    return self;
}
@end

@implementation INAnswerCallIntentResponse

IN_RESPONSE(INAnswerCallIntentResponseCode, 6)
@end

@implementation INEditMessageIntentResponse

IN_RESPONSE(INEditMessageIntentResponseCode, 11)
@end

@implementation INGetReservationDetailsIntentResponse

IN_RESPONSE(INGetReservationDetailsIntentResponseCode, 5)
@end

@implementation INHangUpCallIntentResponse

IN_RESPONSE(INHangUpCallIntentResponseCode, 6)
@end

@implementation INSendMessageIntentResponse

IN_RESPONSE(INSendMessageIntentResponseCode, 7)
@end

@implementation INShareFocusStatusIntentResponse

IN_RESPONSE(INShareFocusStatusIntentResponseCode, 5)
@end

@implementation INUnsendMessagesIntentResponse

IN_RESPONSE(INUnsendMessagesIntentResponseCode, 11)
@end

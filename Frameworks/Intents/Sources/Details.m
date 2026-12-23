#import "Values.h"

// Small values that intents have.

@implementation INCallGroup

IN_VALUE

- (instancetype)initWithGroupName:(NSString *)groupName groupId:(NSString *)groupId {
    if ((self = [super init])) {
        _groupName = [groupName copy];
        _groupId = [groupId copy];
    }
    return self;
}
@end

@implementation INCallRecordFilter

IN_VALUE

- (instancetype)initWithParticipants:(NSArray<INPerson *> *)participants callTypes:(INCallRecordTypeOptions)callTypes
            callCapability:(INCallCapability)callCapability {
    if ((self = [super init])) {
        _participants = [participants copy];
        _callTypes = callTypes;
        _callCapability = callCapability;
    }
    return self;
}
@end

@implementation INCurrencyAmount

IN_VALUE

- (instancetype)initWithAmount:(NSDecimalNumber *)amount currencyCode:(NSString *)currencyCode {
    if ((self = [super init])) {
        _amount = [amount copy];
        _currencyCode = [currencyCode copy];
    }
    return self;
}
@end

@implementation INFocusStatus

IN_VALUE

- (instancetype)initWithIsFocused:(NSNumber *)isFocused {
    if ((self = [super init])) {
        _isFocused = [isFocused copy];
    }
    return self;
}
@end

@implementation INMessageLinkMetadata

IN_CHANGING_VALUE

- (instancetype)initWithSiteName:(NSString *)siteName summary:(NSString *)summary title:(NSString *)title
            openGraphType:(NSString *)openGraphType linkURL:(NSURL *)linkURL {
    if ((self = [super init])) {
        _siteName = [siteName copy];
        _summary = [summary copy];
        _title = [title copy];
        _openGraphType = [openGraphType copy];
        _linkURL = [linkURL copy];
    }
    return self;
}
@end

@implementation INMessageReaction

IN_VALUE

- (instancetype)initWithReactionType:(INMessageReactionType)reactionType reactionDescription:(NSString *)reactionDescription emoji:(NSString *)emoji {
    if ((self = [super init])) {
        _reactionType = reactionType;
        _reactionDescription = [reactionDescription copy];
        _emoji = [emoji copy];
    }
    return self;
}
@end

@implementation INSticker

IN_VALUE

- (instancetype)initWithType:(INStickerType)type emoji:(NSString *)emoji {
    if ((self = [super init])) {
        _type = type;
        _emoji = [emoji copy];
    }
    return self;
}
@end

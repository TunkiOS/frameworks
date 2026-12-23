#import "Values.h"

// Intents, their responses, and the interactions of both.

@implementation INIntent {
    /// The values of dynamic properties, and the images of parameters. Both change by being replaced.
    NSDictionary<NSString *, id> *_values;
    NSDictionary<NSString *, INImage *> *_images;
}

- (instancetype)init {
    if ((self = [super init])) {
        _identifier = NSUUID.UUID.UUIDString;
        _values = @{};
        _images = @{};
    }
    return self;
}

IN_CHANGING_VALUE

+ (BOOL)resolveInstanceMethod:(SEL)selector { return INResolveProperty(self, INIntent.class, selector) || [super resolveInstanceMethod:selector]; }

/// Nothing here reads the descriptions of an app's intents.
- (NSString *)intentDescription { return nil; }

- (id)keptValueOf:(NSString *)name { @synchronized(self) { return _values[name]; } }
- (void)keepValue:(id)value of:(NSString *)name {
    @synchronized(self) {
        NSMutableDictionary *values = [_values mutableCopy];
        values[name] = [value conformsToProtocol:@protocol(NSCopying)] ? [value copy] : value;
        _values = [values copy];
    }
}

- (void)setImage:(INImage *)image forParameterNamed:(NSString *)parameterName {
    @synchronized(self) {
        NSMutableDictionary *images = [_images mutableCopy];
        images[parameterName] = image;
        _images = [images copy];
    }
}
- (INImage *)imageForParameterNamed:(NSString *)parameterName { @synchronized(self) { return _images[parameterName]; } }

/// Which parameter is the most important one is in the descriptions that nothing reads.
- (INImage *)keyImage { return nil; }
@end

@implementation INIntentResponse {
    NSDictionary<NSString *, id> *_values;
}

- (instancetype)init {
    if ((self = [super init])) _values = @{};
    return self;
}

IN_CHANGING_VALUE

+ (BOOL)resolveInstanceMethod:(SEL)selector { return INResolveProperty(self, INIntentResponse.class, selector) || [super resolveInstanceMethod:selector]; }

- (NSInteger)lastCode { return 0; }

- (id)keptValueOf:(NSString *)name { @synchronized(self) { return _values[name]; } }
- (void)keepValue:(id)value of:(NSString *)name {
    @synchronized(self) {
        NSMutableDictionary *values = [_values mutableCopy];
        values[name] = [value conformsToProtocol:@protocol(NSCopying)] ? [value copy] : value;
        _values = [values copy];
    }
}
@end

/// Handlers are called in the background.
static void Answer(dispatch_block_t body) { dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), body); }

@implementation INInteraction

- (instancetype)initWithIntent:(INIntent *)intent response:(INIntentResponse *)response {
    if ((self = [super init])) {
        _intent = [intent copy];
        _intentResponse = [response copy];
        _dateInterval = [[NSDateInterval alloc] initWithStartDate:NSDate.date duration:0];
        _identifier = NSUUID.UUID.UUIDString;
    }
    return self;
}

IN_CHANGING_VALUE

- (INIntentHandlingStatus)intentHandlingStatus {
    NSInteger last = _intentResponse.lastCode;
    // An app's responses have the codes that Xcode gives them, up to the failure that needs the app, and then the app's own.
    BOOL continuesInApp = !last || [_intentResponse isKindOfClass:INAnswerCallIntentResponse.class];
    if (![_intentResponse respondsToSelector:@selector(code)]) return INIntentHandlingStatusUnspecified;
    return INHandlingStatus([[_intentResponse valueForKey:@"code"] integerValue], continuesInApp, last ?: 6);
}

// Nothing learns from what people do: a donation succeeds and is forgotten.
- (void)donateInteractionWithCompletion:(void (^)(NSError *))completion { if (completion) Answer(^{ completion(nil); }); }
+ (void)deleteAllInteractionsWithCompletion:(void (^)(NSError *))completion { if (completion) Answer(^{ completion(nil); }); }
+ (void)deleteInteractionsWithIdentifiers:(NSArray<NSString *> *)identifiers completion:(void (^)(NSError *))completion {
    if (completion) Answer(^{ completion(nil); });
}
+ (void)deleteInteractionsWithGroupIdentifier:(NSString *)groupIdentifier completion:(void (^)(NSError *))completion {
    if (completion) Answer(^{ completion(nil); });
}
@end

@implementation INIntentDonationMetadata
IN_CHANGING_VALUE
@end

// NSObject's init is inherited, which the headers hide in the class above this one.
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wincomplete-implementation"
@implementation INSendMessageIntentDonationMetadata
@end
#pragma clang diagnostic pop

@implementation INSendMessageIntent

- (instancetype)initWithRecipients:(NSArray<INPerson *> *)recipients outgoingMessageType:(INOutgoingMessageType)outgoingMessageType content:(NSString *)content
                speakableGroupName:(INSpeakableString *)speakableGroupName conversationIdentifier:(NSString *)conversationIdentifier
                       serviceName:(NSString *)serviceName sender:(INPerson *)sender attachments:(NSArray<INSendMessageAttachment *> *)attachments {
    if ((self = [super init])) {
        _recipients = [recipients copy];
        _outgoingMessageType = outgoingMessageType;
        _content = [content copy];
        _speakableGroupName = [speakableGroupName copy];
        _conversationIdentifier = [conversationIdentifier copy];
        _serviceName = [serviceName copy];
        _sender = [sender copy];
        _attachments = [attachments copy];
    }
    return self;
}

- (instancetype)initWithRecipients:(NSArray<INPerson *> *)recipients outgoingMessageType:(INOutgoingMessageType)outgoingMessageType content:(NSString *)content
                speakableGroupName:(INSpeakableString *)speakableGroupName conversationIdentifier:(NSString *)conversationIdentifier
                       serviceName:(NSString *)serviceName sender:(INPerson *)sender {
    return [self initWithRecipients:recipients outgoingMessageType:outgoingMessageType content:content speakableGroupName:speakableGroupName
             conversationIdentifier:conversationIdentifier serviceName:serviceName sender:sender attachments:nil];
}

- (instancetype)initWithRecipients:(NSArray<INPerson *> *)recipients content:(NSString *)content speakableGroupName:(INSpeakableString *)speakableGroupName
            conversationIdentifier:(NSString *)conversationIdentifier serviceName:(NSString *)serviceName sender:(INPerson *)sender {
    return [self initWithRecipients:recipients outgoingMessageType:INOutgoingMessageTypeUnknown content:content speakableGroupName:speakableGroupName
             conversationIdentifier:conversationIdentifier serviceName:serviceName sender:sender attachments:nil];
}

- (instancetype)initWithRecipients:(NSArray<INPerson *> *)recipients content:(NSString *)content groupName:(NSString *)groupName
                       serviceName:(NSString *)serviceName sender:(INPerson *)sender {
    INSpeakableString *name = groupName ? [[INSpeakableString alloc] initWithSpokenPhrase:groupName] : nil;
    return [self initWithRecipients:recipients content:content speakableGroupName:name conversationIdentifier:nil serviceName:serviceName sender:sender];
}

- (NSString *)groupName { return _speakableGroupName.spokenPhrase; }
@end

@implementation INExtension
/// QUIRK: an extension that doesn't say what handles an intent has nothing that does. Observed on macOS 27.0; the test is
/// "shortcuts" in Tests/main.swift.
- (id)handlerForIntent:(INIntent *)intent { return nil; }
@end

@implementation INIntentResolutionResult {
    INOutcome _outcome;
    /// What was resolved, is to be confirmed, or is to be chosen from.
    id _value;
    NSInteger _reason;
}

- (instancetype)initWithOutcome:(INOutcome)outcome value:(id)value reason:(NSInteger)reason {
    if ((self = [super init])) {
        _outcome = outcome;
        _value = [value conformsToProtocol:@protocol(NSCopying)] ? [value copy] : value;
        _reason = reason;
    }
    return self;
}
- (instancetype)initWithOutcome:(INOutcome)outcome value:(id)value { return [self initWithOutcome:outcome value:value reason:0]; }
- (instancetype)initWithResult:(INIntentResolutionResult *)result { return [self initWithOutcome:result->_outcome value:result->_value reason:result->_reason]; }

+ (instancetype)needsValue { return [[self alloc] initWithOutcome:INOutcomeNeedsValue value:nil]; }
+ (instancetype)notRequired { return [[self alloc] initWithOutcome:INOutcomeNotRequired value:nil]; }
+ (instancetype)unsupported { return [[self alloc] initWithOutcome:INOutcomeUnsupported value:nil]; }
+ (instancetype)unsupportedWithReason:(NSInteger)reason { return [[self alloc] initWithOutcome:INOutcomeUnsupported value:nil reason:reason]; }
+ (instancetype)confirmationRequiredWithItemToConfirm:(id)itemToConfirm forReason:(NSInteger)reason {
    return [[self alloc] initWithOutcome:INOutcomeConfirmation value:itemToConfirm reason:reason];
}

- (NSString *)description { return INDescribeValues(self); }
@end

@implementation INSendMessageRecipientResolutionResult
+ (instancetype)unsupportedForReason:(INSendMessageRecipientUnsupportedReason)reason { return [self unsupportedWithReason:reason]; }
- (instancetype)initWithPersonResolutionResult:(INPersonResolutionResult *)personResolutionResult { return [self initWithResult:personResolutionResult]; }
@end

@implementation INStartCallCallRecordToCallBackResolutionResult
+ (instancetype)unsupportedForReason:(INStartCallCallRecordToCallBackUnsupportedReason)reason { return [self unsupportedWithReason:reason]; }
- (instancetype)initWithCallRecordResolutionResult:(INCallRecordResolutionResult *)callRecordResolutionResult { return [self initWithResult:callRecordResolutionResult]; }
@end

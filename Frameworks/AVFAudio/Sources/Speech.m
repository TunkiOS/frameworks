#import "Internal.h"

#pragma mark Voices

typedef struct { __unsafe_unretained NSString *language, *name, *identifier; NSInteger gender; } Voice;
static const Voice Voices[] = {
    {@"de-DE", @"Anna", @"com.apple.voice.compact.de-DE.Anna", 2},
    {@"en-US", @"Samantha", @"com.apple.voice.compact.en-US.Samantha", 2},
    {@"en-GB", @"Daniel", @"com.apple.voice.super-compact.en-GB.Daniel", 1},
    {@"en-AU", @"Karen", @"com.apple.voice.super-compact.en-AU.Karen", 2},
    {@"es-ES", @"Mónica", @"com.apple.voice.super-compact.es-ES.Monica", 2},
    {@"es-MX", @"Paulina", @"com.apple.voice.super-compact.es-MX.Paulina", 2},
    {@"fr-CA", @"Amélie", @"com.apple.voice.super-compact.fr-CA.Amelie", 2},
    {@"fr-FR", @"Thomas", @"com.apple.voice.super-compact.fr-FR.Thomas", 1},
    {@"it-IT", @"Alice", @"com.apple.voice.super-compact.it-IT.Alice", 2},
    {@"ja-JP", @"Kyoko", @"com.apple.voice.super-compact.ja-JP.Kyoko", 2},
    {@"ko-KR", @"Yuna", @"com.apple.voice.super-compact.ko-KR.Yuna", 2},
    {@"nl-NL", @"Xander", @"com.apple.voice.super-compact.nl-NL.Xander", 1},
    {@"pt-BR", @"Luciana", @"com.apple.voice.super-compact.pt-BR.Luciana", 2},
    {@"pt-PT", @"Joana", @"com.apple.voice.super-compact.pt-PT.Joana", 2},
    {@"ru-RU", @"Milena", @"com.apple.voice.super-compact.ru-RU.Milena", 2},
    {@"zh-CN", @"Tingting", @"com.apple.voice.super-compact.zh-CN.Tingting", 2},
};
enum { VoiceCount = sizeof Voices / sizeof *Voices };
/// The rate of what a synthesizer writes.
static const double SpeechRate = 22050;

@implementation AVSpeechSynthesisVoice {
    const Voice *_voice;
}
- (instancetype)init { return [self initWithVoice:&Voices[1]]; }
- (instancetype)initWithVoice:(const Voice *)voice {
    if ((self = [super init])) _voice = voice;
    return self;
}
+ (NSArray<AVSpeechSynthesisVoice *> *)speechVoices {
    NSMutableArray *voices = [NSMutableArray array];
    for (int index = 0; index < VoiceCount; index++) [voices addObject:[[AVSpeechSynthesisVoice alloc] initWithVoice:&Voices[index]]];
    return voices;
}
+ (NSString *)currentLanguageCode { return [NSLocale.preferredLanguages.firstObject stringByReplacingOccurrencesOfString:@"_" withString:@"-"] ?: @"en-US"; }
+ (AVSpeechSynthesisVoice *)voiceWithLanguage:(NSString *)code {
    NSMutableArray *languages = [NSMutableArray array];
    for (int index = 0; index < VoiceCount; index++) [languages addObject:Voices[index].language];
    NSInteger found = AVFXSpeechLanguage(code ?: self.currentLanguageCode, languages);
    // Everybody has a voice for the language they use the system in.
    if (found < 0 && !code) found = 1;
    return found < 0 ? nil : [[self alloc] initWithVoice:&Voices[found]];
}
+ (AVSpeechSynthesisVoice *)voiceWithIdentifier:(NSString *)identifier {
    for (int index = 0; index < VoiceCount; index++) if ([Voices[index].identifier isEqualToString:identifier]) return [[self alloc] initWithVoice:&Voices[index]];
    return nil;
}
- (NSString *)language { return _voice->language; }
- (NSString *)identifier { return _voice->identifier; }
- (NSString *)name { return _voice->name; }
- (AVSpeechSynthesisVoiceQuality)quality { return AVSpeechSynthesisVoiceQualityDefault; }
- (AVSpeechSynthesisVoiceGender)gender { return _voice->gender; }
- (NSDictionary<NSString *, id> *)audioFileSettings { return [[AVAudioFormat alloc] initStandardFormatWithSampleRate:SpeechRate channels:1].settings; }
- (AVSpeechSynthesisVoiceTraits)voiceTraits { return AVSpeechSynthesisVoiceTraitNone; }
- (BOOL)isEqual:(id)object { return [object isKindOfClass:[AVSpeechSynthesisVoice class]] && [((AVSpeechSynthesisVoice *)object).identifier isEqualToString:self.identifier]; }
- (NSUInteger)hash { return self.identifier.hash; }
- (NSString *)description {
    return [NSString stringWithFormat:@"[%@ %p] Language: %@, Name: %@, Quality: Default [%@]", self.class, self, self.language, self.name, self.identifier];
}
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:self.identifier forKey:@"identifier"]; }
- (instancetype)initWithCoder:(NSCoder *)coder { return (id)[self.class voiceWithIdentifier:[coder decodeObjectOfClass:[NSString class] forKey:@"identifier"] ?: @""]; }
+ (BOOL)supportsSecureCoding { return YES; }
@end

#pragma mark Utterances

@implementation AVSpeechUtterance {
    NSString *_string;
    NSAttributedString *_attributed;
}
- (instancetype)init { return [self initWithString:@""]; }
- (instancetype)initWithString:(NSString *)string {
    if ((self = [super init])) {
        _string = [string copy] ?: @"";
        _rate = AVSpeechUtteranceDefaultSpeechRate;
        _pitchMultiplier = _volume = 1;
    }
    return self;
}
- (instancetype)initWithAttributedString:(NSAttributedString *)string {
    if ((self = [self initWithString:string.string])) _attributed = [string copy];
    return self;
}
- (instancetype)initWithSSMLRepresentation:(NSString *)markup {
    NSString *text = AVFXSpeechMarkupText(markup ?: @"");
    return text ? [self initWithString:text] : nil;
}
+ (instancetype)speechUtteranceWithString:(NSString *)string { return [[self alloc] initWithString:string]; }
+ (instancetype)speechUtteranceWithAttributedString:(NSAttributedString *)string { return [[self alloc] initWithAttributedString:string]; }
+ (instancetype)speechUtteranceWithSSMLRepresentation:(NSString *)markup { return [[self alloc] initWithSSMLRepresentation:markup]; }
- (NSString *)speechString { return _string; }
- (NSAttributedString *)attributedSpeechString { return _attributed; }
// QUIRK: numbers that are too high are kept as they are, only those that are too low are raised. Observed on macOS 27.
// Test: "an utterance's numbers".
- (void)setRate:(float)rate { _rate = MAX(rate, AVSpeechUtteranceMinimumSpeechRate); }
- (void)setPitchMultiplier:(float)pitch { _pitchMultiplier = MAX(pitch, 0.5f); }
- (void)setVolume:(float)volume { _volume = MAX(volume, 0); }
- (NSString *)description {
    return [NSString stringWithFormat:@"[%@ %p] String: %@\nVoice: %@\nRate: %.2f\nVolume: %.2f\nPitch Multiplier: %.2f\nDelays: Pre: %.2f(s) Post: %.2f(s)",
            self.class, self, _string, _voice, _rate, _volume, _pitchMultiplier, _preUtteranceDelay, _postUtteranceDelay];
}
- (id)copyWithZone:(NSZone *)zone {
    AVSpeechUtterance *copy = [[self.class allocWithZone:zone] initWithString:_string];
    copy->_attributed = _attributed;
    copy->_voice = _voice;
    copy->_rate = _rate;
    copy->_pitchMultiplier = _pitchMultiplier;
    copy->_volume = _volume;
    copy->_prefersAssistiveTechnologySettings = _prefersAssistiveTechnologySettings;
    copy->_preUtteranceDelay = _preUtteranceDelay;
    copy->_postUtteranceDelay = _postUtteranceDelay;
    return copy;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_string forKey:@"speechString"];
    [coder encodeObject:_attributed forKey:@"attributedSpeechString"];
    [coder encodeObject:_voice forKey:@"voice"];
    [coder encodeFloat:_rate forKey:@"rate"];
    [coder encodeFloat:_pitchMultiplier forKey:@"pitchMultiplier"];
    [coder encodeFloat:_volume forKey:@"volume"];
    [coder encodeBool:_prefersAssistiveTechnologySettings forKey:@"prefersAssistiveTechnologySettings"];
    [coder encodeDouble:_preUtteranceDelay forKey:@"preUtteranceDelay"];
    [coder encodeDouble:_postUtteranceDelay forKey:@"postUtteranceDelay"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self initWithString:[coder decodeObjectOfClass:[NSString class] forKey:@"speechString"]])) return nil;
    _attributed = [coder decodeObjectOfClass:[NSAttributedString class] forKey:@"attributedSpeechString"];
    _voice = [coder decodeObjectOfClass:[AVSpeechSynthesisVoice class] forKey:@"voice"];
    _rate = [coder decodeFloatForKey:@"rate"];
    _pitchMultiplier = [coder decodeFloatForKey:@"pitchMultiplier"];
    _volume = [coder decodeFloatForKey:@"volume"];
    _prefersAssistiveTechnologySettings = [coder decodeBoolForKey:@"prefersAssistiveTechnologySettings"];
    _preUtteranceDelay = [coder decodeDoubleForKey:@"preUtteranceDelay"];
    _postUtteranceDelay = [coder decodeDoubleForKey:@"postUtteranceDelay"];
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
@end

/// How long a word of an utterance takes, in seconds: about 180 words in a minute at the default rate.
static NSTimeInterval WordTime(AVSpeechUtterance *utterance) { return 1 / (3 * exp2((MIN(utterance.rate, AVSpeechUtteranceMaximumSpeechRate) - AVSpeechUtteranceDefaultSpeechRate) * 4)); }

#pragma mark Synthesizers

/// There is no engine that could speak. A synthesizer takes the time that speaking would, and says to its delegate where it is.
@implementation AVSpeechSynthesizer {
    NSMutableArray<AVSpeechUtterance *> *_queue;
    NSArray<NSValue *> *_words;
    NSUInteger _word, _turn;
    BOOL _hasBegun, _pausesAtWord, _stopsAtWord;
}
- (instancetype)init {
    if ((self = [super init])) {
        _queue = [NSMutableArray array];
        _usesApplicationAudioSession = YES;
    }
    return self;
}
- (BOOL)isSpeaking { return _queue.count > 0; }

/// Goes on after a while, unless something else came first.
- (void)continueAfter:(NSTimeInterval)seconds {
    NSUInteger turn = ++_turn;
    __weak AVSpeechSynthesizer *weak = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        AVSpeechSynthesizer *synthesizer = weak;
        if (synthesizer && synthesizer->_turn == turn && !synthesizer->_paused) [synthesizer step];
    });
}
- (void)step {
    AVSpeechUtterance *utterance = _queue.firstObject;
    if (!utterance) return;
    id<AVSpeechSynthesizerDelegate> delegate = self.delegate;
    if (!_hasBegun) {
        _hasBegun = YES;
        _word = 0;
        _words = AVFXSpeechWords(utterance.speechString);
        if ([delegate respondsToSelector:@selector(speechSynthesizer:didStartSpeechUtterance:)]) [delegate speechSynthesizer:self didStartSpeechUtterance:utterance];
        if (_queue.firstObject != utterance || _paused) return;
    }
    if (_stopsAtWord) {
        [self cancel];
        return;
    }
    if (_pausesAtWord) {
        [self rest];
        return;
    }
    if (_word < _words.count) {
        NSRange range = _words[_word++].rangeValue;
        [self continueAfter:WordTime(utterance) + (_word == _words.count ? utterance.postUtteranceDelay : 0)];
        if ([delegate respondsToSelector:@selector(speechSynthesizer:willSpeakRangeOfSpeechString:utterance:)]) [delegate speechSynthesizer:self willSpeakRangeOfSpeechString:range utterance:utterance];
        if ([delegate respondsToSelector:@selector(speechSynthesizer:willSpeakMarker:utterance:)]) {
            AVSpeechSynthesisMarker *marker = [[AVSpeechSynthesisMarker alloc] initWithWordRange:range atByteSampleOffset:(NSInteger)((_word - 1) * WordTime(utterance) * SpeechRate) * 4];
            [delegate speechSynthesizer:self willSpeakMarker:marker utterance:utterance];
        }
        return;
    }
    [_queue removeObjectAtIndex:0];
    _hasBegun = NO;
    if (_queue.count) [self continueAfter:_queue[0].preUtteranceDelay];
    if ([delegate respondsToSelector:@selector(speechSynthesizer:didFinishSpeechUtterance:)]) [delegate speechSynthesizer:self didFinishSpeechUtterance:utterance];
}
- (void)speakUtterance:(AVSpeechUtterance *)utterance {
    if (!utterance) return;
    [_queue addObject:utterance];
    if (_queue.count == 1 && !_paused) [self continueAfter:utterance.preUtteranceDelay];
}

- (void)cancel {
    NSArray<AVSpeechUtterance *> *utterances = [_queue copy];
    [_queue removeAllObjects];
    _turn++;
    _hasBegun = _pausesAtWord = _stopsAtWord = _paused = NO;
    id<AVSpeechSynthesizerDelegate> delegate = self.delegate;
    if (![delegate respondsToSelector:@selector(speechSynthesizer:didCancelSpeechUtterance:)]) return;
    for (AVSpeechUtterance *utterance in utterances) [delegate speechSynthesizer:self didCancelSpeechUtterance:utterance];
}
- (void)rest {
    _paused = YES;
    _pausesAtWord = NO;
    _turn++;
    id<AVSpeechSynthesizerDelegate> delegate = self.delegate;
    if (_queue.count && [delegate respondsToSelector:@selector(speechSynthesizer:didPauseSpeechUtterance:)]) [delegate speechSynthesizer:self didPauseSpeechUtterance:_queue[0]];
}
- (BOOL)stopSpeakingAtBoundary:(AVSpeechBoundary)boundary {
    if (!_queue.count) return NO;
    if (boundary == AVSpeechBoundaryWord && _hasBegun && !_paused) _stopsAtWord = YES; else [self cancel];
    return YES;
}
- (BOOL)pauseSpeakingAtBoundary:(AVSpeechBoundary)boundary {
    if (!_queue.count || _paused) return NO;
    if (boundary == AVSpeechBoundaryWord && _hasBegun) _pausesAtWord = YES; else [self rest];
    return YES;
}
- (BOOL)continueSpeaking {
    if (!_paused) return NO;
    _paused = NO;
    if (!_queue.count) return YES;
    [self continueAfter:0];
    id<AVSpeechSynthesizerDelegate> delegate = self.delegate;
    if ([delegate respondsToSelector:@selector(speechSynthesizer:didContinueSpeechUtterance:)]) [delegate speechSynthesizer:self didContinueSpeechUtterance:_queue[0]];
    return YES;
}

- (void)writeUtterance:(AVSpeechUtterance *)utterance toBufferCallback:(AVSpeechSynthesizerBufferCallback)callback {
    [self writeUtterance:utterance toBufferCallback:callback toMarkerCallback:^(NSArray<AVSpeechSynthesisMarker *> *markers) {}];
}
/// Writes the silence that an utterance takes, and at last a buffer with nothing in it, which means the end.
- (void)writeUtterance:(AVSpeechUtterance *)utterance toBufferCallback:(AVSpeechSynthesizerBufferCallback)callback toMarkerCallback:(AVSpeechSynthesizerMarkerCallback)markerCallback {
    NSArray<NSValue *> *words = AVFXSpeechWords(utterance.speechString);
    AVAudioFrameCount perWord = (AVAudioFrameCount)(WordTime(utterance) * SpeechRate);
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{
        AVAudioFormat *format = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:SpeechRate channels:1];
        NSMutableArray *markers = [NSMutableArray array];
        for (NSUInteger index = 0; index < words.count; index++) {
            [markers addObject:[[AVSpeechSynthesisMarker alloc] initWithWordRange:words[index].rangeValue atByteSampleOffset:index * perWord * sizeof(float)]];
        }
        if (markers.count) markerCallback(markers);
        for (NSUInteger index = 0; index <= words.count; index++) {
            AVAudioPCMBuffer *buffer = [[AVAudioPCMBuffer alloc] initWithPCMFormat:format frameCapacity:perWord];
            if (index < words.count) buffer.frameLength = perWord;
            callback(buffer);
        }
    });
}
+ (AVSpeechSynthesisPersonalVoiceAuthorizationStatus)personalVoiceAuthorizationStatus { return AVSpeechSynthesisPersonalVoiceAuthorizationStatusUnsupported; }
+ (void)requestPersonalVoiceAuthorizationWithCompletionHandler:(void (^)(AVSpeechSynthesisPersonalVoiceAuthorizationStatus))handler {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(AVSpeechSynthesisPersonalVoiceAuthorizationStatusUnsupported); });
}
@end

#pragma mark Markers

@implementation AVSpeechSynthesisMarker
- (instancetype)initWithMarkerType:(AVSpeechSynthesisMarkerMark)type forTextRange:(NSRange)range atByteSampleOffset:(NSUInteger)offset {
    if ((self = [super init])) {
        _mark = type;
        _textRange = range;
        _byteSampleOffset = offset;
    }
    return self;
}
- (instancetype)initWithWordRange:(NSRange)range atByteSampleOffset:(NSInteger)offset { return [self initWithMarkerType:AVSpeechSynthesisMarkerMarkWord forTextRange:range atByteSampleOffset:offset]; }
- (instancetype)initWithSentenceRange:(NSRange)range atByteSampleOffset:(NSInteger)offset { return [self initWithMarkerType:AVSpeechSynthesisMarkerMarkSentence forTextRange:range atByteSampleOffset:offset]; }
- (instancetype)initWithParagraphRange:(NSRange)range atByteSampleOffset:(NSInteger)offset { return [self initWithMarkerType:AVSpeechSynthesisMarkerMarkParagraph forTextRange:range atByteSampleOffset:offset]; }
- (instancetype)initWithPhonemeString:(NSString *)phoneme atByteSampleOffset:(NSInteger)offset {
    if ((self = [self initWithMarkerType:AVSpeechSynthesisMarkerMarkPhoneme forTextRange:NSMakeRange(0, 0) atByteSampleOffset:offset])) _phoneme = [phoneme copy];
    return self;
}
- (instancetype)initWithBookmarkName:(NSString *)name atByteSampleOffset:(NSInteger)offset {
    if ((self = [self initWithMarkerType:AVSpeechSynthesisMarkerMarkBookmark forTextRange:NSMakeRange(0, 0) atByteSampleOffset:offset])) _bookmarkName = [name copy];
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    AVSpeechSynthesisMarker *copy = [[self.class allocWithZone:zone] initWithMarkerType:_mark forTextRange:_textRange atByteSampleOffset:_byteSampleOffset];
    copy->_bookmarkName = _bookmarkName;
    copy->_phoneme = _phoneme;
    return copy;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_mark forKey:@"mark"];
    [coder encodeInteger:_byteSampleOffset forKey:@"byteSampleOffset"];
    [coder encodeInteger:_textRange.location forKey:@"location"];
    [coder encodeInteger:_textRange.length forKey:@"length"];
    [coder encodeObject:_bookmarkName forKey:@"bookmarkName"];
    [coder encodeObject:_phoneme forKey:@"phoneme"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSRange range = NSMakeRange([coder decodeIntegerForKey:@"location"], [coder decodeIntegerForKey:@"length"]);
    if ((self = [self initWithMarkerType:[coder decodeIntegerForKey:@"mark"] forTextRange:range atByteSampleOffset:[coder decodeIntegerForKey:@"byteSampleOffset"]])) {
        _bookmarkName = [coder decodeObjectOfClass:[NSString class] forKey:@"bookmarkName"];
        _phoneme = [coder decodeObjectOfClass:[NSString class] forKey:@"phoneme"];
    }
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
@end

#pragma mark Speech of other programs

@implementation AVSpeechSynthesisProviderVoice
- (instancetype)initWithName:(NSString *)name identifier:(NSString *)identifier primaryLanguages:(NSArray<NSString *> *)primary supportedLanguages:(NSArray<NSString *> *)supported {
    if ((self = [super init])) {
        _name = [name copy];
        _identifier = [identifier copy];
        _primaryLanguages = [primary copy];
        _supportedLanguages = [supported copy];
    }
    return self;
}
/// Nobody else keeps a list of a program's voices here.
+ (void)updateSpeechVoices {}
- (NSString *)description {
    return [NSString stringWithFormat:@"[%@ %p] Name: %@, Identifier: %@, Supported Languages %@, Age: %ld, Gender: %ld, Size: %lld, Version: %@",
            self.class, self, _name, _identifier, _supportedLanguages, (long)_age, (long)_gender, _voiceSize, _version];
}
- (id)copyWithZone:(NSZone *)zone {
    AVSpeechSynthesisProviderVoice *copy = [[self.class allocWithZone:zone] initWithName:_name identifier:_identifier primaryLanguages:_primaryLanguages supportedLanguages:_supportedLanguages];
    copy->_version = _version;
    copy->_voiceSize = _voiceSize;
    copy->_gender = _gender;
    copy->_age = _age;
    return copy;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_name forKey:@"name"];
    [coder encodeObject:_identifier forKey:@"identifier"];
    [coder encodeObject:_primaryLanguages forKey:@"primaryLanguages"];
    [coder encodeObject:_supportedLanguages forKey:@"supportedLanguages"];
    [coder encodeObject:_version forKey:@"version"];
    [coder encodeInt64:_voiceSize forKey:@"voiceSize"];
    [coder encodeInteger:_gender forKey:@"gender"];
    [coder encodeInteger:_age forKey:@"age"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSSet *list = [NSSet setWithObjects:[NSArray class], [NSString class], nil];
    self = [self initWithName:[coder decodeObjectOfClass:[NSString class] forKey:@"name"] identifier:[coder decodeObjectOfClass:[NSString class] forKey:@"identifier"]
             primaryLanguages:[coder decodeObjectOfClasses:list forKey:@"primaryLanguages"] supportedLanguages:[coder decodeObjectOfClasses:list forKey:@"supportedLanguages"]];
    if (self) {
        _version = [coder decodeObjectOfClass:[NSString class] forKey:@"version"];
        _voiceSize = [coder decodeInt64ForKey:@"voiceSize"];
        _gender = [coder decodeIntegerForKey:@"gender"];
        _age = [coder decodeIntegerForKey:@"age"];
    }
    return self;
}
+ (BOOL)supportsSecureCoding { return YES; }
@end

@implementation AVSpeechSynthesisProviderRequest
- (instancetype)initWithSSMLRepresentation:(NSString *)markup voice:(AVSpeechSynthesisProviderVoice *)voice {
    if ((self = [super init])) {
        _ssmlRepresentation = [markup copy];
        _voice = voice;
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone { return [[self.class allocWithZone:zone] initWithSSMLRepresentation:_ssmlRepresentation voice:[_voice copy]]; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_ssmlRepresentation forKey:@"ssmlRepresentation"];
    [coder encodeObject:_voice forKey:@"voice"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithSSMLRepresentation:[coder decodeObjectOfClass:[NSString class] forKey:@"ssmlRepresentation"]
                                      voice:[coder decodeObjectOfClass:[AVSpeechSynthesisProviderVoice class] forKey:@"voice"]];
}
+ (BOOL)supportsSecureCoding { return YES; }
@end

@implementation AVSpeechSynthesisProviderAudioUnit
- (NSArray<AVSpeechSynthesisProviderVoice *> *)speechVoices { return _speechVoices ?: @[]; }
/// What a unit does with a request is up to the class that inherits from this one.
- (void)synthesizeSpeechRequest:(AVSpeechSynthesisProviderRequest *)request {}
- (void)cancelSpeechRequest {}
@end

// Sounds that nodes play, through one audio engine for the process.
#import "Internal.h"

static AVAudioEngine *SharedEngine(AVAudioEnvironmentNode **environment) {
    static AVAudioEngine *engine;
    static AVAudioEnvironmentNode *room;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        engine = [AVAudioEngine new];
        room = [AVAudioEnvironmentNode new];
        [engine attachNode:room];
        [engine connect:room to:engine.mainMixerNode format:nil];
    });
    if (environment) *environment = room;
    return engine;
}
AVAudioEngine *SCNXAudioEngine(void) { return SharedEngine(NULL); }
AVAudioEnvironmentNode *SCNXAudioEnvironment(void) { AVAudioEnvironmentNode *room; SharedEngine(&room); return room; }

@implementation SCNAudioSource {
    AVAudioPCMBuffer *_buffer;
    NSURL *_scnx_url;
}
- (instancetype)initWithURL:(NSURL *)url {
    if ((self = [super init])) {
        _scnx_url = [url copy];
        _positional = YES;
        _volume = 1;
        _rate = 1;
    }
    return self;
}
- (instancetype)initWithFileNamed:(NSString *)name {
    NSURL *url = [NSBundle.mainBundle URLForResource:name withExtension:nil] ?: (name.isAbsolutePath ? [NSURL fileURLWithPath:name] : nil);
    return [self initWithURL:(id _Nonnull)url];
}
/// The same source each time a name is asked for.
+ (instancetype)audioSourceNamed:(NSString *)name {
    static NSMutableDictionary *known;
    @synchronized (self) {
        if (!known) known = [NSMutableDictionary new];
        SCNAudioSource *source = known[name] ?: [[self alloc] initWithFileNamed:name];
        known[name] = source;
        return source;
    }
}
- (NSURL *)scnx_url { return _scnx_url; }
- (AVAudioPCMBuffer *)scnx_buffer { [self load]; return _buffer; }
- (void)load {
    if (_buffer || !_scnx_url) return;
    AVAudioFile *file = [[AVAudioFile alloc] initForReading:_scnx_url error:NULL];
    if (!file || file.length > UINT32_MAX) return;
    AVAudioFormat *format = file.processingFormat;
    // Only sound of one channel can come from a place.
    AVAudioPCMBuffer *buffer = [[AVAudioPCMBuffer alloc] initWithPCMFormat:format frameCapacity:(AVAudioFrameCount)file.length];
    if (![file readIntoBuffer:buffer error:NULL]) return;
    if (_positional && format.channelCount > 1) {
        AVAudioFormat *mono = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:format.sampleRate channels:1];
        AVAudioPCMBuffer *mixed = [[AVAudioPCMBuffer alloc] initWithPCMFormat:mono frameCapacity:buffer.frameLength];
        mixed.frameLength = buffer.frameLength;
        for (AVAudioFrameCount i = 0; i < buffer.frameLength; i++) {
            float sum = 0;
            for (AVAudioChannelCount c = 0; c < format.channelCount; c++) sum += buffer.floatChannelData[c][i * buffer.stride];
            mixed.floatChannelData[0][i] = sum / format.channelCount;
        }
        buffer = mixed;
    }
    _buffer = buffer;
}
- (id)copyWithZone:(NSZone *)zone {
    SCNAudioSource *copy = [[[self class] alloc] initWithURL:(id _Nonnull)_scnx_url];
    SCNXCopyState(self, copy);
    copy->_buffer = _buffer;
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    SCNXEncodeState(self, coder);
    [coder encodeObject:_scnx_url forKey:@"url"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self initWithURL:(id _Nonnull)[coder decodeObjectOfClass:[NSURL class] forKey:@"url"]])) SCNXDecodeState(self, coder);
    return self;
}
@end

@implementation SCNAudioPlayer {
    __weak SCNNode *_node;
    BOOL _attached;
}
- (instancetype)initWithSource:(SCNAudioSource *)source {
    if ((self = [super init])) {
        _audioSource = source;
        _audioNode = [AVAudioPlayerNode new];
    }
    return self;
}
- (instancetype)initWithAVAudioNode:(AVAudioNode *)node {
    if ((self = [super init])) _audioNode = node;
    return self;
}
+ (instancetype)audioPlayerWithSource:(SCNAudioSource *)source { return [[self alloc] initWithSource:source]; }
+ (instancetype)audioPlayerWithAVAudioNode:(AVAudioNode *)node { return [[self alloc] initWithAVAudioNode:node]; }
- (void)scnx_playOn:(SCNNode *)node engine:(AVAudioEngine *)given {
    _node = node;
    AVAudioEngine *engine = given ?: SCNXAudioEngine();
    AVAudioPCMBuffer *buffer = _audioSource.scnx_buffer;
    if (_willStartPlayback) _willStartPlayback();
    if (_audioSource && !buffer) {
        [self scnx_finish];
        return;
    }
    // A machine without sound can't start the engine, and may refuse connections.
    @try {
        if (!_audioNode.engine) [engine attachNode:(id _Nonnull)_audioNode];
        _attached = YES;
        BOOL positional = !_audioSource || _audioSource.positional;
        [engine connect:(id _Nonnull)_audioNode to:positional ? SCNXAudioEnvironment() : engine.mainMixerNode format:buffer.format];
        if (![engine startAndReturnError:NULL]) {
            [self scnx_finish];
            return;
        }
        if (!_audioSource) return;
        AVAudioPlayerNode *player = (id)_audioNode;
        player.volume = _audioSource.volume;
        player.rate = _audioSource.rate;
        player.reverbBlend = _audioSource.reverbBlend;
        [self scnx_place];
        __weak SCNAudioPlayer *weakSelf = self;
        [player scheduleBuffer:buffer atTime:nil options:_audioSource.loops ? AVAudioPlayerNodeBufferLoops : 0 completionCallbackType:AVAudioPlayerNodeCompletionDataPlayedBack
             completionHandler:^(AVAudioPlayerNodeCompletionCallbackType type) { dispatch_async(dispatch_get_main_queue(), ^{ [weakSelf scnx_finish]; }); }];
        [player play];
    } @catch (NSException *) {
        [self scnx_finish];
    }
}
- (void)scnx_finish {
    if (_didFinishPlayback) _didFinishPlayback();
}
- (void)scnx_stop {
    AVAudioEngine *engine = _audioNode.engine;
    if ([_audioNode isKindOfClass:[AVAudioPlayerNode class]]) [(AVAudioPlayerNode *)_audioNode stop];
    if (_attached && engine) [engine detachNode:(id _Nonnull)_audioNode];
    _attached = NO;
}
/// Puts the sound where the node is.
- (void)scnx_place {
    if (![_audioNode conformsToProtocol:@protocol(AVAudio3DMixing)] || (_audioSource && !_audioSource.positional)) return;
    SCNVector3 place = _node.worldPosition;
    ((id<AVAudio3DMixing>)_audioNode).position = AVAudioMake3DPoint((float)place.x, (float)place.y, (float)place.z);
}
@end

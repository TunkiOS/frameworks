// Placeholder bodies for what ShazamKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ShazamKit/ShazamKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFAudio\"");
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ShazamKit: %s is not implemented\n", name);
    abort();
}


@implementation SHCatalog
- (NSTimeInterval)minimumQuerySignatureDuration { Stop(__func__); }
- (NSTimeInterval)maximumQuerySignatureDuration { Stop(__func__); }
@end

@implementation SHCustomCatalog
- (NSData *)dataRepresentation { Stop(__func__); }
- (BOOL)addReferenceSignature:(nonnull SHSignature *)signature representingMediaItems:(nonnull NSArray<SHMediaItem *> *)mediaItems error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)addCustomCatalogFromURL:(nonnull NSURL *)customCatalogURL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)writeToURL:(nonnull NSURL *)destinationURL error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nonnull instancetype)new { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation SHMatch
- (NSArray<SHMatchedMediaItem *> *)mediaItems { Stop(__func__); }
- (SHSignature *)querySignature { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation SHMatchedMediaItem
- (float)frequencySkew { Stop(__func__); }
- (NSTimeInterval)matchOffset { Stop(__func__); }
- (NSTimeInterval)predictedCurrentMatchOffset { Stop(__func__); }
- (float)confidence { Stop(__func__); }
@end

@implementation SHMediaItem
- (NSString *)shazamID { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (NSString *)artist { Stop(__func__); }
- (NSArray<NSString *> *)genres { Stop(__func__); }
- (NSString *)appleMusicID { Stop(__func__); }
- (NSURL *)appleMusicURL { Stop(__func__); }
- (NSURL *)webURL { Stop(__func__); }
- (NSURL *)artworkURL { Stop(__func__); }
- (NSURL *)videoURL { Stop(__func__); }
- (BOOL)explicitContent { Stop(__func__); }
- (NSString *)isrc { Stop(__func__); }
- (NSArray<SHRange *> *)timeRanges { Stop(__func__); }
- (NSArray<SHRange *> *)frequencySkewRanges { Stop(__func__); }
- (NSDate *)creationDate { Stop(__func__); }
+ (nonnull instancetype)mediaItemWithProperties:(nonnull NSDictionary<SHMediaItemProperty,id> *)properties { Stop(__func__); }
+ (void)fetchMediaItemWithShazamID:(nonnull NSString *)shazamID completionHandler:(nonnull void (^)(SHMediaItem * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (nonnull id)valueForProperty:(nonnull SHMediaItemProperty)property { Stop(__func__); }
- (nonnull id)objectForKeyedSubscript:(nonnull SHMediaItemProperty)key { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SHMediaLibrary
+ (SHMediaLibrary *)defaultLibrary { Stop(__func__); }
- (void)addMediaItems:(nonnull NSArray<SHMediaItem *> *)mediaItems completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation SHRange
- (double)lowerBound { Stop(__func__); }
- (double)upperBound { Stop(__func__); }
+ (nonnull instancetype)rangeWithLowerBound:(double)lowerBound upperBound:(double)upperBound { Stop(__func__); }
- (nonnull instancetype)initWithLowerBound:(double)lowerBound upperBound:(double)upperBound { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SHSession
- (SHCatalog *)catalog { Stop(__func__); }
- (id<SHSessionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SHSessionDelegate>)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithCatalog:(nonnull SHCatalog *)catalog { Stop(__func__); }
- (void)matchStreamingBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)time { Stop(__func__); }
- (void)matchSignature:(nonnull SHSignature *)signature { Stop(__func__); }
@end

@implementation SHSignature
- (NSTimeInterval)duration { Stop(__func__); }
- (NSData *)dataRepresentation { Stop(__func__); }
+ (nullable SHSignature *)signatureWithDataRepresentation:(nonnull NSData *)dataRepresentation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable instancetype)initWithDataRepresentation:(nonnull NSData *)dataRepresentation error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SHSignatureGenerator
+ (void)generateSignatureFromAsset:(nonnull AVAsset *)asset completionHandler:(nonnull void (^)(SHSignature * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (BOOL)appendBuffer:(nonnull AVAudioPCMBuffer *)buffer atTime:(nullable AVAudioTime *)time error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull SHSignature *)signature { Stop(__func__); }
@end

@implementation UTType (ShazamKitPlaceholders)
+ (UTType *)SHSignatureContentType { Stop(__func__); }
+ (UTType *)SHCustomCatalogContentType { Stop(__func__); }
@end

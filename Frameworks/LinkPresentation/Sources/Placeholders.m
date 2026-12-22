// Placeholder bodies for what LinkPresentation declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <LinkPresentation/LinkPresentation.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "LinkPresentation: %s is not implemented\n", name);
    abort();
}


@implementation LPLinkMetadata
- (NSURL *)originalURL { Stop(__func__); }
- (void)setOriginalURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (void)setURL:(NSURL *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSItemProvider *)iconProvider { Stop(__func__); }
- (void)setIconProvider:(NSItemProvider *)value { Stop(__func__); }
- (NSItemProvider *)imageProvider { Stop(__func__); }
- (void)setImageProvider:(NSItemProvider *)value { Stop(__func__); }
- (NSItemProvider *)videoProvider { Stop(__func__); }
- (void)setVideoProvider:(NSItemProvider *)value { Stop(__func__); }
- (NSURL *)remoteVideoURL { Stop(__func__); }
- (void)setRemoteVideoURL:(NSURL *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation LPLinkView
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL { Stop(__func__); }
- (nonnull instancetype)initWithMetadata:(nonnull LPLinkMetadata *)metadata { Stop(__func__); }
- (LPLinkMetadata *)metadata { Stop(__func__); }
- (void)setMetadata:(LPLinkMetadata *)value { Stop(__func__); }
@end

@implementation LPMetadataProvider
- (void)startFetchingMetadataForURL:(nonnull NSURL *)URL completionHandler:(nonnull void (^)(LPLinkMetadata * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)startFetchingMetadataForRequest:(nonnull NSURLRequest *)request completionHandler:(nonnull void (^)(LPLinkMetadata * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (BOOL)shouldFetchSubresources { Stop(__func__); }
- (void)setShouldFetchSubresources:(BOOL)value { Stop(__func__); }
- (NSTimeInterval)timeout { Stop(__func__); }
- (void)setTimeout:(NSTimeInterval)value { Stop(__func__); }
@end

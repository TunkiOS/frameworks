#pragma once
#import <SpriteKit/SpriteKit.h>
@class SKReferenceNode;
NS_ASSUME_NONNULL_BEGIN
/// A node that loads and shows the contents of an archived node tree from a file.
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKReferenceNode : SKNode
/// Creates a reference node that loads its contents from the archive at the URL.
- (instancetype)initWithURL:(nullable NSURL *)url NS_DESIGNATED_INITIALIZER;
/// Creates a reference node that loads its contents from a named archive in the app bundle.
- (instancetype)initWithFileNamed:(nullable NSString *)fileName NS_DESIGNATED_INITIALIZER;
/// Creates a reference node from an archive; returns nil if decoding fails.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Creates a reference node that loads a named archive from the app bundle.
+ (instancetype)referenceNodeWithFileNamed:(NSString *)fileName;
/// Creates a reference node that loads the archive at the URL.
+ (instancetype)referenceNodeWithURL:(NSURL *)referenceURL;
/// Called after the referenced contents have been loaded; override to customize them.
- (void)didLoadReferenceNode:(nullable SKNode *)node;
/// Loads the referenced archive now and adds its contents as children.
- (void)resolveReferenceNode;
@end
NS_ASSUME_NONNULL_END

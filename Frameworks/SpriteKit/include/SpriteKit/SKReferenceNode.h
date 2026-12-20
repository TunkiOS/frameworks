#pragma once
#import <SpriteKit/SpriteKit.h>
@class SKReferenceNode;
NS_ASSUME_NONNULL_BEGIN
/// The reference node class.
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKReferenceNode : SKNode
/// Instance method: init with url.
- (instancetype)initWithURL:(nullable NSURL *)url NS_DESIGNATED_INITIALIZER;
/// Instance method: init with file named.
- (instancetype)initWithFileNamed:(nullable NSString *)fileName NS_DESIGNATED_INITIALIZER;
/// Instance method: init with coder.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Class method: reference node with file named.
+ (instancetype)referenceNodeWithFileNamed:(NSString *)fileName;
/// Class method: reference node with url.
+ (instancetype)referenceNodeWithURL:(NSURL *)referenceURL;
/// Instance method: did load reference node.
- (void)didLoadReferenceNode:(nullable SKNode *)node;
/// Instance method: resolve reference node.
- (void)resolveReferenceNode;
@end
NS_ASSUME_NONNULL_END

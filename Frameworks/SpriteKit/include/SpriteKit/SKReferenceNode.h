#pragma once
#import <SpriteKit/SpriteKit.h>
@class SKReferenceNode;
NS_ASSUME_NONNULL_BEGIN
/// A node whose children come from a separate scene file, so one piece of content can be reused in several places.
/// The file's root becomes a single child; when the root is a scene, its children are moved under a plain node first.
/// See https://developer.apple.com/documentation/spritekit/skreferencenode
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKReferenceNode : SKNode
/// Makes a node for the scene file at the URL and loads it at once. A nil URL, or a file that cannot be read, leaves the node empty.
- (instancetype)initWithURL:(nullable NSURL *)url NS_DESIGNATED_INITIALIZER;
/// Makes a node for the `.sks` file of this name in the app's resources, or at this absolute path, and loads it at once.
- (instancetype)initWithFileNamed:(nullable NSString *)fileName NS_DESIGNATED_INITIALIZER;
/// Restores a reference node from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Class form of `initWithFileNamed:`.
+ (instancetype)referenceNodeWithFileNamed:(NSString *)fileName;
/// Class form of `initWithURL:`.
+ (instancetype)referenceNodeWithURL:(NSURL *)referenceURL;
/// Called once the file's content has been added as a child, with that content. Does nothing by default; subclasses override it to adjust what was loaded.
- (void)didLoadReferenceNode:(nullable SKNode *)node;
/// Loads the referenced file and adds its content as a child. Only the first call loads anything.
- (void)resolveReferenceNode;
@end
NS_ASSUME_NONNULL_END

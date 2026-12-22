#pragma once
#import <SpriteKit/SKNode.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that, once set as a scene's camera, decides what the view shows: the view centers on the camera, turns with it, and zooms out as its scale grows.
/// See https://developer.apple.com/documentation/spritekit/skcameranode
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKCameraNode : SKNode
/// Whether the node's frame overlaps the area the camera shows.
- (BOOL)containsNode:(SKNode *)node;
/// The nodes of the scene whose frames overlap the area the camera shows.
- (NSSet<SKNode*> *)containedNodeSet;
@end
NS_ASSUME_NONNULL_END

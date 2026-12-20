#pragma once
#import <SpriteKit/SKNode.h>
NS_ASSUME_NONNULL_BEGIN
/// A node whose position, rotation and scale define which part of the scene is displayed.
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKCameraNode : SKNode
/// Returns whether any part of the node is inside the camera's visible area.
- (BOOL)containsNode:(SKNode *)node;
/// Returns the set of nodes that are at least partly inside the camera's visible area.
- (NSSet<SKNode*> *)containedNodeSet;
@end
NS_ASSUME_NONNULL_END

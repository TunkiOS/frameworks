#pragma once
#import <SpriteKit/SKNode.h>
NS_ASSUME_NONNULL_BEGIN
/// The camera node class.
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKCameraNode : SKNode
/// Instance method: contains node.
- (BOOL)containsNode:(SKNode *)node;
/// Instance method: contained node set.
- (NSSet<SKNode*> *)containedNodeSet;
@end
NS_ASSUME_NONNULL_END

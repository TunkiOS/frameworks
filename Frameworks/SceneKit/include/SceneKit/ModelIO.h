#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIO.h>
#import <SceneKit/SCNNode.h>
#import <SceneKit/SCNScene.h>
#import <SceneKit/SCNLight.h>
#import <SceneKit/SCNCamera.h>
#import <SceneKit/SCNGeometry.h>
#import <SceneKit/SCNMaterial.h>

/// To and from Model I/O.
@interface SCNScene(SCNModelIO)
/// Makes a scene of a Model I/O asset.
+ (nonnull instancetype)sceneWithMDLAsset:(nonnull MDLAsset *)mdlAsset API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface MDLAsset(SCNModelIO)
/// Makes an asset of a scene.
+ (nonnull instancetype)assetWithSCNScene:(nonnull SCNScene *)scnScene API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes an asset of a scene, its buffers made by an allocator.
+ (nonnull instancetype)assetWithSCNScene:(nonnull SCNScene *)scnScene bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

/// To and from Model I/O.
@interface SCNNode(SCNModelIO)
/// Makes a node, with those below it, of a Model I/O object.
+ (nonnull instancetype)nodeWithMDLObject:(nonnull MDLObject *)mdlObject API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface MDLObject(SCNModelIO)
/// Makes an object of a node and those below it.
+ (nonnull instancetype)objectWithSCNNode:(nonnull SCNNode *)scnNode API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes an object of a node, its buffers made by an allocator.
+ (nonnull instancetype)objectWithSCNNode:(nonnull SCNNode *)scnNode bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

/// To and from Model I/O.
@interface SCNGeometry(SCNModelIO)
/// Makes a geometry of a Model I/O mesh.
+ (nonnull instancetype)geometryWithMDLMesh:(nonnull MDLMesh *)mdlMesh API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface MDLMesh(SCNModelIO)
/// Makes a mesh of a geometry.
+ (nonnull instancetype)meshWithSCNGeometry:(nonnull SCNGeometry *)scnGeometry API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes a mesh of a geometry, its buffers made by an allocator.
+ (nonnull instancetype)meshWithSCNGeometry:(nonnull SCNGeometry *)scnGeometry bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

/// To and from Model I/O.
@interface SCNGeometryElement(SCNModelIO)
/// Makes an element of a Model I/O submesh.
+ (nonnull instancetype)geometryElementWithMDLSubmesh:(nonnull MDLSubmesh *)mdlSubMesh API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface MDLSubmesh(SCNModelIO)
/// Makes a submesh of an element.
+ (nonnull instancetype)submeshWithSCNGeometryElement:(nonnull SCNGeometryElement *)scnGeometryElement API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes a submesh of an element, its buffer made by an allocator.
+ (nonnull instancetype)submeshWithSCNGeometryElement:(nonnull SCNGeometryElement *)scnGeometryElement bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

/// To and from Model I/O.
@interface SCNMaterial(SCNModelIO)
/// Makes a material of a Model I/O one.
+ (nonnull instancetype)materialWithMDLMaterial:(nonnull MDLMaterial *)mdlMaterial API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface MDLMaterial(SCNModelIO)
/// Makes a Model I/O material of a scene's.
+ (nonnull instancetype)materialWithSCNMaterial:(nonnull SCNMaterial *)scnMaterial API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface SCNLight(SCNModelIO)
/// Makes a light of a Model I/O one.
+ (nonnull instancetype)lightWithMDLLight:(nonnull MDLLight *)mdlLight API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface MDLLight(SCNModelIO)
/// Makes a Model I/O light of a scene's.
+ (nonnull instancetype)lightWithSCNLight:(nonnull SCNLight *)scnLight API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface SCNCamera(SCNModelIO)
/// Makes a camera of a Model I/O one.
+ (nonnull instancetype)cameraWithMDLCamera:(nonnull MDLCamera *)mdlCamera API_AVAILABLE(macos(10.11), ios(9.0));
@end

/// To and from Model I/O.
@interface MDLCamera(SCNModelIO)
/// Makes a Model I/O camera of a scene's.
+ (nonnull instancetype)cameraWithSCNCamera:(nonnull SCNCamera *)scnCamera API_AVAILABLE(macos(10.11), ios(9.0));
@end

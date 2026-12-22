#pragma once
#include <os/availability.h>
#import <ModelIO/ModelIO.h>
#import <SceneKit/SCNNode.h>
#import <SceneKit/SCNScene.h>
#import <SceneKit/SCNLight.h>
#import <SceneKit/SCNCamera.h>
#import <SceneKit/SCNGeometry.h>
#import <SceneKit/SCNMaterial.h>

@interface SCNScene(SCNModelIO)
+ (nonnull instancetype)sceneWithMDLAsset:(nonnull MDLAsset *)mdlAsset API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface MDLAsset(SCNModelIO)
+ (nonnull instancetype)assetWithSCNScene:(nonnull SCNScene *)scnScene API_AVAILABLE(macos(10.11), ios(9.0));
+ (nonnull instancetype)assetWithSCNScene:(nonnull SCNScene *)scnScene bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

@interface SCNNode(SCNModelIO)
+ (nonnull instancetype)nodeWithMDLObject:(nonnull MDLObject *)mdlObject API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface MDLObject(SCNModelIO)
+ (nonnull instancetype)objectWithSCNNode:(nonnull SCNNode *)scnNode API_AVAILABLE(macos(10.11), ios(9.0));
+ (nonnull instancetype)objectWithSCNNode:(nonnull SCNNode *)scnNode bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

@interface SCNGeometry(SCNModelIO)
+ (nonnull instancetype)geometryWithMDLMesh:(nonnull MDLMesh *)mdlMesh API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface MDLMesh(SCNModelIO)
+ (nonnull instancetype)meshWithSCNGeometry:(nonnull SCNGeometry *)scnGeometry API_AVAILABLE(macos(10.11), ios(9.0));
+ (nonnull instancetype)meshWithSCNGeometry:(nonnull SCNGeometry *)scnGeometry bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

@interface SCNGeometryElement(SCNModelIO)
+ (nonnull instancetype)geometryElementWithMDLSubmesh:(nonnull MDLSubmesh *)mdlSubMesh API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface MDLSubmesh(SCNModelIO)
+ (nonnull instancetype)submeshWithSCNGeometryElement:(nonnull SCNGeometryElement *)scnGeometryElement API_AVAILABLE(macos(10.11), ios(9.0));
+ (nonnull instancetype)submeshWithSCNGeometryElement:(nonnull SCNGeometryElement *)scnGeometryElement bufferAllocator:(nullable id<MDLMeshBufferAllocator>)bufferAllocator API_AVAILABLE(macos(10.12), ios(10.0), tvos(10.0));
@end

@interface SCNMaterial(SCNModelIO)
+ (nonnull instancetype)materialWithMDLMaterial:(nonnull MDLMaterial *)mdlMaterial API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface MDLMaterial(SCNModelIO)
+ (nonnull instancetype)materialWithSCNMaterial:(nonnull SCNMaterial *)scnMaterial API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface SCNLight(SCNModelIO)
+ (nonnull instancetype)lightWithMDLLight:(nonnull MDLLight *)mdlLight API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface MDLLight(SCNModelIO)
+ (nonnull instancetype)lightWithSCNLight:(nonnull SCNLight *)scnLight API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface SCNCamera(SCNModelIO)
+ (nonnull instancetype)cameraWithMDLCamera:(nonnull MDLCamera *)mdlCamera API_AVAILABLE(macos(10.11), ios(9.0));
@end

@interface MDLCamera(SCNModelIO)
+ (nonnull instancetype)cameraWithSCNCamera:(nonnull SCNCamera *)scnCamera API_AVAILABLE(macos(10.11), ios(9.0));
@end

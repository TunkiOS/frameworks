// The constants SceneKit exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SceneKit/SceneKit.h>
#import <SceneKit/ModelIO.h>
#import <SceneKit/SCNAction.h>
#import <SceneKit/SCNAnimation.h>
#import <SceneKit/SCNAudioSource.h>
#import <SceneKit/SCNBoundingVolume.h>
#import <SceneKit/SCNCAAnimationExtensions.h>
#import <SceneKit/SCNCamera.h>
#import <SceneKit/SCNCameraController.h>
#import <SceneKit/SCNConstraint.h>
#import <SceneKit/SCNGeometry.h>
#import <SceneKit/SCNHitTest.h>
#import <SceneKit/SCNJavascript.h>
#import <SceneKit/SCNLayer.h>
#import <SceneKit/SCNLevelOfDetail.h>
#import <SceneKit/SCNLight.h>
#import <SceneKit/SCNMaterial.h>
#import <SceneKit/SCNMaterialProperty.h>
#import <SceneKit/SCNMorpher.h>
#import <SceneKit/SCNNode.h>
#import <SceneKit/SCNParametricGeometry.h>
#import <SceneKit/SCNParticleSystem.h>
#import <SceneKit/SCNPhysicsBehavior.h>
#import <SceneKit/SCNPhysicsBody.h>
#import <SceneKit/SCNPhysicsContact.h>
#import <SceneKit/SCNPhysicsField.h>
#import <SceneKit/SCNPhysicsShape.h>
#import <SceneKit/SCNPhysicsWorld.h>
#import <SceneKit/SCNReferenceNode.h>
#import <SceneKit/SCNRenderer.h>
#import <SceneKit/SCNScene.h>
#import <SceneKit/SCNSceneRenderer.h>
#import <SceneKit/SCNSceneSource.h>
#import <SceneKit/SCNShadable.h>
#import <SceneKit/SCNSkinner.h>
#import <SceneKit/SCNTechnique.h>
#import <SceneKit/SCNTransaction.h>
#import <SceneKit/SCNView.h>
#import <SceneKit/SceneKitAvailability.h>
#import <SceneKit/SceneKitDeprecated.h>
#import <SceneKit/SceneKitTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"GLKit\"");
__asm__(".linker_option \"-framework\", \"Metal\"");
__asm__(".linker_option \"-framework\", \"ModelIO\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

NSString *const _Nonnull SCNConsistencyElementIDErrorKey = @"SCNConsistencyElementIDErrorKey";
NSString *const _Nonnull SCNConsistencyElementTypeErrorKey = @"SCNConsistencyElementTypeErrorKey";
NSString *const _Nonnull SCNConsistencyLineNumberErrorKey = @"SCNConsistencyLineNumberErrorKey";
NSString *const _Nonnull SCNDetailedErrorsKey = @"SCNDetailedErrorsKey";
NSString *const _Nonnull SCNErrorDomain = @"SCNErrorDomain";
const SCNGeometrySourceSemantic SCNGeometrySourceSemanticBoneIndices = @"kGeometrySourceSemanticBoneIndices";
const SCNGeometrySourceSemantic SCNGeometrySourceSemanticBoneWeights = @"kGeometrySourceSemanticBoneWeights";
const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticColor = @"kGeometrySourceSemanticColor";
const SCNGeometrySourceSemantic SCNGeometrySourceSemanticEdgeCrease = @"kGeometrySourceSemanticEdgeCrease";
const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticNormal = @"kGeometrySourceSemanticNormal";
const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticTangent = @"kGeometrySourceSemanticTangent";
const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticTexcoord = @"kGeometrySourceSemanticTexcoord";
const SCNGeometrySourceSemantic _Nonnull SCNGeometrySourceSemanticVertex = @"kGeometrySourceSemanticVertex";
const SCNGeometrySourceSemantic SCNGeometrySourceSemanticVertexCrease = @"kGeometrySourceSemanticVertexCrease";
const SCNHitTestOption _Nonnull SCNHitTestBackFaceCullingKey = @"kHitTestBackFaceCulling";
const SCNHitTestOption _Nonnull SCNHitTestBoundingBoxOnlyKey = @"kHitTestBoundingBoxOnly";
const SCNHitTestOption _Nonnull SCNHitTestClipToZRangeKey = @"kHitTestClipToZRange";
const SCNHitTestOption _Nonnull SCNHitTestFirstFoundOnlyKey = @"kHitTestFirstFoundOnly";
const SCNHitTestOption _Nonnull SCNHitTestIgnoreChildNodesKey = @"kHitTestIgnoreChildNodes";
const SCNHitTestOption SCNHitTestIgnoreHiddenNodesKey = @"kHitTestSkipHiddenNode";
const SCNHitTestOption _Nonnull SCNHitTestOptionCategoryBitMask = @"kHitTestCategoryBitMask";
const SCNHitTestOption _Nonnull SCNHitTestOptionIgnoreLightArea = @"kHitTestResultIgnoreLightArea";
const SCNHitTestOption _Nonnull SCNHitTestOptionSearchMode = @"kHitTestSearchMode";
const SCNHitTestOption _Nonnull SCNHitTestRootNodeKey = @"kHitTestRootNode";
const SCNHitTestOption _Nonnull SCNHitTestSortResultsKey = @"kHitTestSortResults";
NSString *const SCNLightAttenuationEndKey = @"SCNLightAttenuationEndKey";
NSString *const SCNLightAttenuationFalloffExponentKey = @"SCNLightAttenuationFalloffExponentKey";
NSString *const SCNLightAttenuationStartKey = @"SCNLightAttenuationStartKey";
NSString *const SCNLightShadowFarClippingKey = @"SCNLightShadowFarClippingKey";
NSString *const SCNLightShadowNearClippingKey = @"SCNLightShadowNearClippingKey";
NSString *const SCNLightSpotInnerAngleKey = @"SCNLightSpotInnerAngleKey";
NSString *const SCNLightSpotOuterAngleKey = @"SCNLightSpotOuterAngleKey";
const SCNLightType _Nonnull SCNLightTypeAmbient = @"ambient";
const SCNLightType _Nonnull SCNLightTypeArea = @"area";
const SCNLightType _Nonnull SCNLightTypeDirectional = @"directional";
const SCNLightType _Nonnull SCNLightTypeIES = @"ies";
const SCNLightType _Nonnull SCNLightTypeOmni = @"omni";
const SCNLightType _Nonnull SCNLightTypeProbe = @"probe";
const SCNLightType _Nonnull SCNLightTypeSpot = @"spot";
const SCNLightingModel _Nonnull SCNLightingModelBlinn = @"SCNLightingModelBlinn";
const SCNLightingModel _Nonnull SCNLightingModelConstant = @"SCNLightingModelConstant";
const SCNLightingModel _Nonnull SCNLightingModelLambert = @"SCNLightingModelLambert";
const SCNLightingModel _Nonnull SCNLightingModelPhong = @"SCNLightingModelPhong";
const SCNLightingModel _Nonnull SCNLightingModelPhysicallyBased = @"SCNLightingModelPhysicallyBased";
const SCNLightingModel _Nonnull SCNLightingModelShadowOnly = @"SCNLightingModelShadowOnly";
const SCNMatrix4 SCNMatrix4Identity = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1};
NSString *const _Nonnull SCNModelTransform = @"kModelTransform";
NSString *const _Nonnull SCNModelViewProjectionTransform = @"kModelViewProjectionTransform";
NSString *const _Nonnull SCNModelViewTransform = @"kModelViewTransform";
NSString *const _Nonnull SCNNormalTransform = @"kNormalTransform";
const SCNParticleProperty SCNParticlePropertyAngle = @"Angle";
const SCNParticleProperty SCNParticlePropertyAngularVelocity = @"AngularVelocity";
const SCNParticleProperty SCNParticlePropertyBounce = @"Bounce";
const SCNParticleProperty SCNParticlePropertyCharge = @"Charge";
const SCNParticleProperty SCNParticlePropertyColor = @"Color";
const SCNParticleProperty SCNParticlePropertyContactNormal = @"ContactNormal";
const SCNParticleProperty SCNParticlePropertyContactPoint = @"ContactPoint";
const SCNParticleProperty SCNParticlePropertyFrame = @"Frame";
const SCNParticleProperty SCNParticlePropertyFrameRate = @"FrameRate";
const SCNParticleProperty SCNParticlePropertyFriction = @"Friction";
const SCNParticleProperty SCNParticlePropertyLife = @"Life";
const SCNParticleProperty SCNParticlePropertyOpacity = @"Opacity";
const SCNParticleProperty SCNParticlePropertyPosition = @"Position";
const SCNParticleProperty SCNParticlePropertyRotationAxis = @"RotationAxis";
const SCNParticleProperty SCNParticlePropertySize = @"Size";
const SCNParticleProperty SCNParticlePropertyVelocity = @"Velocity";
const SCNPhysicsShapeOption SCNPhysicsShapeKeepAsCompoundKey = @"SCNPhysicsShapeKeepAsCompoundKey";
const SCNPhysicsShapeOption _Nonnull SCNPhysicsShapeOptionCollisionMargin = @"SCNPhysicsShapeCollisionMarginKey";
const SCNPhysicsShapeOption SCNPhysicsShapeScaleKey = @"SCNPhysicsShapeScaleKey";
const SCNPhysicsShapeType SCNPhysicsShapeTypeBoundingBox = @"boundingBox";
const SCNPhysicsShapeType SCNPhysicsShapeTypeConcavePolyhedron = @"concaveMesh";
const SCNPhysicsShapeType SCNPhysicsShapeTypeConvexHull = @"convexHull";
const SCNPhysicsShapeOption SCNPhysicsShapeTypeKey = @"SCNPhysicsShapeTypeKey";
const SCNPhysicsTestOption SCNPhysicsTestBackfaceCullingKey = @"backfaceCulling";
const SCNPhysicsTestOption SCNPhysicsTestCollisionBitMaskKey = @"collisionBitMask";
const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeAll = @"all";
const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeAny = @"any";
const SCNPhysicsTestSearchMode SCNPhysicsTestSearchModeClosest = @"closest";
const SCNPhysicsTestOption SCNPhysicsTestSearchModeKey = @"results";
const SCNViewOption _Nonnull SCNPreferLowPowerDeviceKey = @"SCNPreferLowPowerDeviceKey";
const SCNViewOption _Nonnull SCNPreferredDeviceKey = @"SCNPreferredDeviceKey";
const SCNViewOption _Nonnull SCNPreferredRenderingAPIKey = @"SCNPreferredRenderingAPIKey";
NSString *const SCNProgramMappingChannelKey = @"mappingChannel";
NSString *const _Nonnull SCNProjectionTransform = @"kProjectionTransform";
const SCNSceneAttribute _Nonnull SCNSceneEndTimeAttributeKey = @"kSceneEndTimeAttributeKey";
NSString *const SCNSceneExportDestinationURL = @"SCNSceneExportDestinationURL";
const SCNSceneAttribute _Nonnull SCNSceneFrameRateAttributeKey = @"kSceneFrameRateAttributeKey";
const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyDoNotPlay = @"keepSeparate";
const SCNSceneSourceLoadingOption SCNSceneSourceAnimationImportPolicyKey = @"kSceneSourceAnimationLoadingMode";
const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlay = @"playOnce";
const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlayRepeatedly = @"playRepeatedly";
const SCNSceneSourceAnimationImportPolicy SCNSceneSourceAnimationImportPolicyPlayUsingSceneTimeBase = @"playUsingSceneTime";
NSString *const _Nonnull SCNSceneSourceAssetAuthorKey = @"author";
NSString *const _Nonnull SCNSceneSourceAssetAuthoringToolKey = @"authoring_tool";
NSString *const _Nonnull SCNSceneSourceAssetContributorsKey = @"contributors";
NSString *const _Nonnull SCNSceneSourceAssetCreatedDateKey = @"created";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceAssetDirectoryURLsKey = @"kSceneSourceAssetDirectoryURLs";
NSString *const _Nonnull SCNSceneSourceAssetModifiedDateKey = @"modified";
NSString *const _Nonnull SCNSceneSourceAssetUnitKey = @"unit";
NSString *const _Nonnull SCNSceneSourceAssetUnitMeterKey = @"unitMeter";
NSString *const _Nonnull SCNSceneSourceAssetUnitNameKey = @"unitName";
NSString *const _Nonnull SCNSceneSourceAssetUpAxisKey = @"up_axis";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceCheckConsistencyKey = @"kSceneSourceCheckConsistency";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceConvertToYUpKey = @"kSceneSourceConvertToYUpIfNeeded";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceConvertUnitsToMetersKey = @"kSceneSourceConvertToUnit";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceCreateNormalsIfAbsentKey = @"kSceneSourceCreateNormalsIfAbsent";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceFlattenSceneKey = @"kSceneSourceFlattenScene";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceLoadingOptionPreserveOriginalTopology = @"kSceneSourcePreserveOriginalTopology";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceOverrideAssetURLsKey = @"kSceneSourceOverrideAssetURLs";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceStrictConformanceKey = @"kSceneSourceStrictConformanceKey";
const SCNSceneSourceLoadingOption _Nonnull SCNSceneSourceUseSafeModeKey = @"kSceneSourceUseSafeMode";
const SCNSceneAttribute _Nonnull SCNSceneStartTimeAttributeKey = @"kSceneStartTimeAttributeKey";
const SCNSceneAttribute SCNSceneUpAxisAttributeKey = @"kSceneUpAxisAttributeKey";
const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointFragment = @"SCNShaderModifierEntryPointFragment";
const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointGeometry = @"SCNShaderModifierEntryPointGeometry";
const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointLightingModel = @"SCNShaderModifierEntryPointLightingModel";
const SCNShaderModifierEntryPoint SCNShaderModifierEntryPointSurface = @"SCNShaderModifierEntryPointSurface";
const SCNVector3 SCNVector3Zero = {0, 0, 0};
const SCNVector4 SCNVector4Zero = {0, 0, 0, 0};
NSString *const _Nonnull SCNViewTransform = @"kViewTransform";

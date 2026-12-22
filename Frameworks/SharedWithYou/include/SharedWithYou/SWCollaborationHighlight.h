#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYouCore/SWDefines.h>
#import <SharedWithYou/SWHighlight.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@class SWPersonIdentity;
@class SWPersonIdentityProof;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWCollaborationHighlight : SWHighlight <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull collaborationIdentifier;
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, copy, nonatomic) NSDate * _Nonnull creationDate;
@property (readonly, copy, nonatomic) UTType * _Nonnull contentType;
@end

#ifdef __cplusplus
}
#endif

//
//  RBDecodable.h
//  RenderBox
//
//  Audited for 6.5.4
//  Status: Complete

#pragma once

#include <RenderBox/RBBase.h>

#if RB_OBJC_FOUNDATION

#include <RenderBox/RBDecoderDelegate.h>
#include <Foundation/Foundation.h>

RB_ASSUME_NONNULL_BEGIN

@protocol RBDecodable <NSObject>

@required

+ (nullable id)decodedObjectWithData:(NSData *)data delegate:(nullable id<RBDecoderDelegate>)delegate error:(NSError *_Nullable *_Nullable)error;

@optional

@end

RB_ASSUME_NONNULL_END

#endif /* RB_OBJC_FOUNDATION */

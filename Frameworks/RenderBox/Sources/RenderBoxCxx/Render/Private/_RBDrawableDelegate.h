//
//  _RBDrawableDelegate.h
//  RenderBox
//
//  Audited for 6.5.4
//  Status: Complete

#pragma once

#include <RenderBox/RBBase.h>

#if RB_OBJC_FOUNDATION

#include <Foundation/Foundation.h>

RB_ASSUME_NONNULL_BEGIN

@protocol _RBDrawableDelegate <NSObject>

@required

- (void)_RBDrawableStatisticsDidChange;

@optional

@end

RB_ASSUME_NONNULL_END

#endif /* RB_OBJC_FOUNDATION */

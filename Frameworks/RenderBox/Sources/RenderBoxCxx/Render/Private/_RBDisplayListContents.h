//
//  _RBDisplayListContents.h
//  RenderBox
//
//  Audited for 6.5.4
//  Status: Complete

#pragma once

#include <RenderBox/RBBase.h>

#if RB_OBJC_FOUNDATION

#include <RenderBox/RBDisplayListContents.h>
#include <Foundation/Foundation.h>

RB_ASSUME_NONNULL_BEGIN

@protocol _RBDisplayListContents <RBDisplayListContents>

@required

@property (readonly, nonatomic) const void *_rb_contents;
@property (readonly, nonatomic) const void *_rb_xml_document;

- (void)_drawInState:(void *)state alpha:(float)alpha;

@optional

@end

RB_ASSUME_NONNULL_END

#endif /* RB_OBJC_FOUNDATION */

/* One thing an app passes to an extension, or gets back. See
 * NSExtensionItem in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_EXTENSIONITEM_H
#define _SYSROOT_NS_EXTENSIONITEM_H

#include <Foundation/NSItemProvider.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSAttributedString, NSDictionary, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSExtensionItem : NSObject <NSCopying, NSSecureCoding>
@property (nullable, copy) NSAttributedString *attributedTitle;
@property (nullable, copy) NSAttributedString *attributedContentText;
/* Pictures, links and files. */
@property (nullable, copy) NSArray<NSItemProvider *> *attachments;
@property (nullable, copy) NSDictionary *userInfo;
@end

/* Where the user info has the three properties above it. */
FOUNDATION_EXPORT NSString *_Null_unspecified const NSExtensionItemAttributedTitleKey;
FOUNDATION_EXPORT NSString *_Null_unspecified const NSExtensionItemAttributedContentTextKey;
FOUNDATION_EXPORT NSString *_Null_unspecified const NSExtensionItemAttachmentsKey;

NS_ASSUME_NONNULL_END

#endif

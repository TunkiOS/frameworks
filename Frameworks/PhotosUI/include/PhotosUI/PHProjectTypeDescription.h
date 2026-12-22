#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <PhotosUI/PhotosUITypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13))
@interface PHProjectTypeDescription : NSObject <NSSecureCoding>
@property (readonly, copy, nonatomic) PHProjectType _Nonnull projectType;
@property (readonly, copy, nonatomic) NSString * _Nonnull localizedTitle;
@property (readonly, copy, nonatomic, nullable) NSString *localizedDescription;
@property (readonly, copy, nonatomic, nullable) NSAttributedString *localizedAttributedDescription API_AVAILABLE(macos(10.14));
@property (readonly, copy, nonatomic, nullable) NSImage *image;
@property (readonly, copy, nonatomic) NSArray<PHProjectTypeDescription *> * _Nonnull subtypeDescriptions;
@property (readonly, nonatomic) BOOL canProvideSubtypes API_AVAILABLE(macos(10.14));
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle description:(nullable NSString *)localizedDescription image:(nullable NSImage *)image subtypeDescriptions:(nonnull NSArray<PHProjectTypeDescription *> *)subtypeDescriptions __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13));
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle attributedDescription:(nullable NSAttributedString *)localizedAttributedDescription image:(nullable NSImage *)image subtypeDescriptions:(nonnull NSArray<PHProjectTypeDescription *> *)subtypeDescriptions __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14));
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle description:(nullable NSString *)localizedDescription image:(nullable NSImage *)image API_AVAILABLE(macos(10.13));
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle description:(nullable NSString *)localizedDescription image:(nullable NSImage *)image canProvideSubtypes:(BOOL)canProvideSubtypes __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14));
- (nonnull instancetype)initWithProjectType:(nonnull PHProjectType)projectType title:(nonnull NSString *)localizedTitle attributedDescription:(nullable NSAttributedString *)localizedAttributedDescription image:(nullable NSImage *)image canProvideSubtypes:(BOOL)canProvideSubtypes __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14));
- (nonnull instancetype)init __attribute__((unavailable)) API_AVAILABLE(macos(10.13));
+ (nonnull instancetype)new __attribute__((unavailable)) API_AVAILABLE(macos(10.13));
@end

#ifdef __cplusplus
}
#endif

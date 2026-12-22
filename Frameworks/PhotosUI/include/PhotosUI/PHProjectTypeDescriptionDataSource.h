#pragma once
#include <os/availability.h>
#import <PhotosUI/PHProjectTypeDescription.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14))
@protocol PHProjectTypeDescriptionDataSource <NSObject>
- (nonnull NSArray<PHProjectTypeDescription *> *)subtypesForProjectType:(nonnull PHProjectType)projectType API_AVAILABLE(macos(10.14));
- (nullable PHProjectTypeDescription *)typeDescriptionForProjectType:(nonnull PHProjectType)projectType API_AVAILABLE(macos(10.14));
- (nullable NSAttributedString *)footerTextForSubtypesOfProjectType:(nonnull PHProjectType)projectType API_AVAILABLE(macos(10.14));
@optional
- (void)extensionWillDiscardDataSource API_AVAILABLE(macos(10.14));
@end

API_AVAILABLE(macos(10.14))
@protocol PHProjectTypeDescriptionInvalidator <NSObject>
- (void)invalidateTypeDescriptionForProjectType:(nonnull PHProjectType)projectType API_AVAILABLE(macos(10.14));
- (void)invalidateFooterTextForSubtypesOfProjectType:(nonnull PHProjectType)projectType API_AVAILABLE(macos(10.14));
@end

#ifdef __cplusplus
}
#endif

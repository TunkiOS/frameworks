#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The name of a piece of metadata about shared items.
typedef NSString *UIActivityItemsConfigurationMetadataKey NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);

/// What a preview of a shared item is for.
typedef NSString *UIActivityItemsConfigurationPreviewIntent NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);

/// A way shared items can be used.
typedef NSString *UIActivityItemsConfigurationInteraction NS_TYPED_EXTENSIBLE_ENUM API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos) API_UNAVAILABLE(tvos);

NS_ASSUME_NONNULL_END

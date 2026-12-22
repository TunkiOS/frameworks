#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// Handles making selections with the mouse in a view, for a data source
/// that lays the text out and a delegate that keeps the selection.
API_UNAVAILABLE(macCatalyst) @interface NSTextSelectionManager : NSObject
/// Whether text can be selected and edited, only selected, or neither; editable to begin with.
@property NSTextSelectionMode textSelectionMode API_UNAVAILABLE(macCatalyst);
/// The delegate, not retained.
@property(weak, nullable) id<NSTextSelectionManagerDelegate> delegate API_UNAVAILABLE(macCatalyst);
/// The source of the text and its layout, not retained.
@property(weak, nullable) id<NSTextSelectionDataSource> textSelectionDataSource API_UNAVAILABLE(macCatalyst);
/// The gesture recognizers others should wait for; none here, as selecting is not done with recognizers.
@property(readonly) NSArray<NSGestureRecognizer *> * _Nonnull gesturesForFailureRequirements API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END

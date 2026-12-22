#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

// The collection view item's weak references, declared in its
// UnretainedReferences category. The Swift class keeps them weakly under the
// private selectors declared here; these accessors read and set them.

@interface NSCollectionViewItem (UnretainedStorage)
@property (nullable, readonly, weak) NSCollectionView *_compatItemCollectionView;
@property (nullable, weak, setter=set_compatItemImageView:) NSImageView *_compatItemImageView;
@property (nullable, weak, setter=set_compatItemTextField:) NSTextField *_compatItemTextField;
@end

@implementation NSCollectionViewItem (UnretainedReferences)
- (NSCollectionView *)collectionView { return self._compatItemCollectionView; }
- (NSImageView *)imageView { return self._compatItemImageView; }
- (void)setImageView:(NSImageView *)imageView { self._compatItemImageView = imageView; }
- (NSTextField *)textField { return self._compatItemTextField; }
- (void)setTextField:(NSTextField *)textField { self._compatItemTextField = textField; }
@end
#endif

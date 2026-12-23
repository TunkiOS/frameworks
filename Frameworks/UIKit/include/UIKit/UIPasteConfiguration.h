#import <Foundation/Foundation.h>
#import <UIKit/UIResponder.h>

NS_ASSUME_NONNULL_BEGIN

/// The kinds of data, named by uniform type identifiers, that a responder
/// takes when pasted or dropped into.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIPasteConfiguration : NSObject <NSSecureCoding, NSCopying>
/// The type identifiers, in order and without repeats; empty at first.
@property (nonatomic, copy) NSArray<NSString *> *acceptableTypeIdentifiers;
/// A configuration that takes nothing.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A configuration that takes the types.
- (instancetype)initWithAcceptableTypeIdentifiers:(NSArray<NSString *> *)acceptableTypeIdentifiers;
/// Adds the types not yet taken, at the end.
- (void)addAcceptableTypeIdentifiers:(NSArray<NSString *> *)acceptableTypeIdentifiers;
/// A configuration that takes the types the class can be read from.
- (instancetype)initWithTypeIdentifiersForAcceptingClass:(Class<NSItemProviderReading>)aClass;
/// Adds the types the class can be read from.
- (void)addTypeIdentifiersForAcceptingClass:(Class<NSItemProviderReading>)aClass;
@end

/// An object that says what can be pasted into it and takes pasted data.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIPasteConfigurationSupporting <NSObject>
/// What the object takes; nil for nothing.
@property (nonatomic, copy, nullable) UIPasteConfiguration *pasteConfiguration;
@optional
/// Takes the pasted items.
- (void)pasteItemProviders:(NSArray<NSItemProvider *> *)itemProviders NS_SWIFT_NAME(paste(itemProviders:));
/// Whether the object takes the items.
- (BOOL)canPasteItemProviders:(NSArray<NSItemProvider *> *)itemProviders;
@end

/// What a responder takes when pasted into.
@interface UIResponder (UIPasteConfigurationSupporting) <UIPasteConfigurationSupporting>
/// A copy of the configuration set; nil at first.
@property (nonatomic, copy, nullable) UIPasteConfiguration *pasteConfiguration API_AVAILABLE(ios(11.0));
@end

NS_ASSUME_NONNULL_END

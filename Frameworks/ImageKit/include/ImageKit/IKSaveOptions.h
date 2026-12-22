#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ImageKit/ImageKitBase.h>

@class IKSaveOptions;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.6))
@interface NSObject(IKSaveOptionsDelegate)
- (BOOL)saveOptions:(IKSaveOptions *)saveOptions shouldShowUTType:(NSString *)utType;
@end

@class NSSavePanel;
@class NSView;

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.5))
@interface IKSaveOptions : NSObject {
@private
    void *_privateData;
    id _saveOptionsView;
}
@property (assign, nonatomic) id delegate;
@property (readonly, nonatomic) NSDictionary *imageProperties;
@property (readonly, nonatomic) NSString *imageUTType;
@property (readonly, nonatomic) NSDictionary *userSelection;
- (instancetype)initWithImageProperties:(NSDictionary *)imageProperties imageUTType:(NSString *)imageUTType;
- (void)addSaveOptionsAccessoryViewToSavePanel:(NSSavePanel *)savePanel;
- (void)addSaveOptionsToView:(NSView *)view;
@property (assign, nonatomic) BOOL rememberLastSetting;
@end

#ifdef __cplusplus
}
#endif

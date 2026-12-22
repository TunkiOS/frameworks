#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class WebResourcePrivate;

@interface WebResource : NSObject <NSCoding, NSCopying> {
@private
    WebResourcePrivate *_private;
}
- (instancetype)initWithData:(NSData *)data URL:(NSURL *)URL MIMEType:(NSString *)MIMEType textEncodingName:(NSString *)textEncodingName frameName:(NSString *)frameName;
@property (readonly, copy, nonatomic) NSData *data;
@property (readonly, nonatomic, strong) NSURL *URL;
@property (readonly, copy, nonatomic) NSString *MIMEType;
@property (readonly, copy, nonatomic) NSString *textEncodingName;
@property (readonly, copy, nonatomic) NSString *frameName;
@end

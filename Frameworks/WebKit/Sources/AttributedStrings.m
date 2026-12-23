#import "Internal.h"

/// Reads HTML as text with AppKit, which has a reader of its own.
static void Read(NSData *data, NSDictionary *options, NSError *failure, NSAttributedStringCompletionHandler completionHandler) {
    WKLater(^{
        NSDictionary *attributes = nil;
        NSMutableDictionary *all = [options mutableCopy] ?: [NSMutableDictionary new];
        all[NSDocumentTypeDocumentOption] = NSHTMLTextDocumentType;
        NSAttributedString *text = data ? [[NSAttributedString alloc] initWithData:data options:all documentAttributes:&attributes error:NULL] : nil;
        if (text) return completionHandler(text, attributes, nil);
        NSMutableDictionary *info = [@{NSLocalizedDescriptionKey: @"The text can't be read."} mutableCopy];
        info[NSUnderlyingErrorKey] = failure;
        completionHandler(nil, nil, [NSError errorWithDomain:WKErrorDomain code:WKErrorAttributedStringContentFailedToLoad userInfo:info]);
    });
}

@implementation NSAttributedString (WebKitLoading)

+ (void)loadFromHTMLWithRequest:(NSURLRequest *)request options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options
              completionHandler:(NSAttributedStringCompletionHandler)completionHandler {
    [[NSURLSession.sharedSession dataTaskWithRequest:request completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
        NSMutableDictionary *all = [options mutableCopy];
        if (response.URL && !all[NSBaseURLDocumentOption]) all[NSBaseURLDocumentOption] = response.URL;
        Read(error ? nil : data, all, error, completionHandler);
    }] resume];
}
+ (void)loadFromHTMLWithFileURL:(NSURL *)url options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options
              completionHandler:(NSAttributedStringCompletionHandler)completionHandler {
    NSError *error = nil;
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:&error];
    NSMutableDictionary *all = [options mutableCopy];
    if (!all[NSBaseURLDocumentOption]) all[NSBaseURLDocumentOption] = url;
    Read(data, all, error, completionHandler);
}
+ (void)loadFromHTMLWithString:(NSString *)string options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options
             completionHandler:(NSAttributedStringCompletionHandler)completionHandler {
    NSMutableDictionary *all = [options mutableCopy];
    all[NSCharacterEncodingDocumentOption] = @(NSUTF8StringEncoding);
    Read([string dataUsingEncoding:NSUTF8StringEncoding], all, nil, completionHandler);
}
+ (void)loadFromHTMLWithData:(NSData *)data options:(NSDictionary<NSAttributedStringDocumentReadingOptionKey, id> *)options
           completionHandler:(NSAttributedStringCompletionHandler)completionHandler {
    Read(data, options, nil, completionHandler);
}

@end

/// Scripts see nothing of a class that doesn't say otherwise.
@implementation NSObject (WebKitScripting)
+ (BOOL)isSelectorExcludedFromWebScript:(SEL)selector { return YES; }
+ (BOOL)isKeyExcludedFromWebScript:(const char *)name { return YES; }
@end

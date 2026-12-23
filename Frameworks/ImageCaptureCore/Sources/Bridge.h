#import <Foundation/Foundation.h>
#import <ImageCaptureCore/ImageCaptureCore.h>

// The functions of Bridge.swift, and what the classes give each other. All of them call back on the main queue, and an
// error is a number of ICErrorDomain, or 0.

#define HIDDEN __attribute__((visibility("hidden")))

/// Watches the cameras attached. Those that came are dictionaries: their key and connection, and what is known of them.
/// Those that went are keys. The first call has the cameras that were there, even if there were none.
extern HIDDEN void ICWatchCameras(void (^changed)(NSArray<NSDictionary *> *added, NSArray<NSString *> *removed));
extern HIDDEN void ICStopWatchingCameras(void);

extern HIDDEN BOOL ICConnectionIsOpen(id connection);
/// The items are dictionaries, each after its folder's, whose place is "parent".
extern HIDDEN void ICConnectionOpen(id connection, void (^done)(NSInteger error), void (^cataloged)(NSArray<NSDictionary *> *items));
extern HIDDEN void ICConnectionClose(id connection, void (^done)(NSInteger error));
extern HIDDEN void ICConnectionEject(id connection, void (^closed)(void), void (^done)(NSInteger error));
extern HIDDEN void ICConnectionDetach(id connection);
extern HIDDEN void ICConnectionDownload(id connection, id entry, NSString *folder, NSString *name, BOOL overwrites,
                                        void (^done)(NSString *name, NSInteger error));
extern HIDDEN void ICConnectionRead(id connection, id entry, int64_t offset, int64_t length, void (^done)(NSData *data, NSInteger error));
extern HIDDEN void ICConnectionDelete(id connection, NSArray *entries, void (^done)(NSArray<NSNumber *> *results, NSInteger error));

/// An error of ICErrorDomain, or nil for 0.
extern HIDDEN NSError *ICErrorWithCode(NSInteger code);

@interface ICDevice (Model)
- (instancetype)initWithCamera:(NSDictionary *)camera;
/// Ends what a camera that was taken away was doing, and tells its delegate.
- (void)wasRemoved;
@end

@interface ICCameraDevice (Files)
- (NSProgress *)downloadFile:(ICCameraFile *)file options:(NSDictionary *)options completion:(void (^)(NSString *name, NSError *error))completion;
- (void)readFile:(ICCameraFile *)file offset:(off_t)offset length:(off_t)length completion:(void (^)(NSData *data, NSError *error))completion;
@end

@interface ICCameraItem (Model)
- (instancetype)initWithItem:(NSDictionary *)item device:(ICCameraDevice *)device parent:(ICCameraFolder *)parent;
/// What the model knows the item by.
- (id)entry;
- (BOOL)isMedia;
@end

@interface ICCameraFolder (Model)
- (void)addItem:(ICCameraItem *)item;
- (void)removeItem:(ICCameraItem *)item;
@end

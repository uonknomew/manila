#import "Apple.h"
#import <AppKit/AppKit.h>
@interface CUINamedImage : NSObject
- (CGImageRef)image;
@end
@interface CUICatalog : NSObject
- (id)initWithURL:(NSURL *)url error:(NSError **)error;
- (id)imageWithName:(NSString *)name scaleFactor:(double)scale;
@end
CGImageRef copyAppleFolderLayer(NSString *name) {
  static CUICatalog *catalog; static dispatch_once_t once;
  dispatch_once(&once, ^{ catalog = [[NSClassFromString(@"CUICatalog") alloc] initWithURL:[NSURL fileURLWithPath:@"/System/Library/CoreServices/CoreTypes.bundle/Contents/Resources/Assets.car"] error:nil]; });
  if (![catalog respondsToSelector:@selector(imageWithName:scaleFactor:)]) return NULL;
  CUINamedImage *i = [catalog imageWithName:[NSString stringWithFormat:@"FolderComponent_%@/image_512", name] scaleFactor:2];
  CGImageRef c = [i respondsToSelector:@selector(image)] ? [i image] : NULL;
  return c ? CGImageRetain(c) : NULL;
}

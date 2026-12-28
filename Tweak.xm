#import <AVFoundation/AVFoundation.h>
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

// Experimental tweak: force virtual multi-camera device availability
// and log format capabilities for diagnosis.

%hook AVCaptureDevice

// Report virtual device support regardless of format restrictions
- (BOOL)isVirtualDevice {
    BOOL orig = %orig;
    NSLog(@"[SZ4K60] isVirtualDevice %@ -> %d", self.deviceType, orig);
    return orig;
}

%end

%hook AVCaptureDeviceFormat

- (float)videoMaxZoomFactor {
    float orig = %orig;
    NSLog(@"[SZ4K60] videoMaxZoomFactor=%f", orig);
    return orig;
}

%end

static NSMutableString *gLog;
static void SZLog(NSString *msg) {
    if (!gLog) gLog = [NSMutableString string];
    [gLog appendFormat:@"%@\n", msg];
    NSArray *paths = @[@"/var/mobile/Media/SZ4K60.log",
                       [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/SZ4K60.log"],
                       @"/var/mobile/Documents/SZ4K60.log"];
    for (NSString *path in paths) {
    NSFileHandle *fh = [NSFileHandle fileHandleForWritingAtPath:path];
    if (!fh) {
        [[NSFileManager defaultManager] createFileAtPath:path contents:nil attributes:nil];
        fh = [NSFileHandle fileHandleForWritingAtPath:path];
    }
    [fh seekToEndOfFile];
    [fh writeData:[[msg stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding]];
    [fh closeFile];
    }
    NSLog(@"%@", msg);
}

@interface SZRunner : NSObject
+ (void)run;
@end
@implementation SZRunner
+ (void)run {
    NSMutableString *log = [NSMutableString stringWithString:@"[SZ4K60] loaded\n"];
    AVCaptureDeviceDiscoverySession *session =
        [AVCaptureDeviceDiscoverySession discoverySessionWithDeviceTypes:@[
            AVCaptureDeviceTypeBuiltInWideAngleCamera,
            AVCaptureDeviceTypeBuiltInUltraWideCamera,
            AVCaptureDeviceTypeBuiltInTelephotoCamera,
            AVCaptureDeviceTypeBuiltInTripleCamera,
            AVCaptureDeviceTypeBuiltInDualWideCamera,
        ] mediaType:AVMediaTypeVideo position:AVCaptureDevicePositionBack];
    for (AVCaptureDevice *dev in session.devices) {
        [log appendFormat:@"device %@ virtual=%d constituents=%lu switchOver=%@\n",
              dev.deviceType, dev.isVirtualDevice,
              (unsigned long)dev.constituentDevices.count,
              dev.virtualDeviceSwitchOverVideoZoomFactors];
        for (AVCaptureDeviceFormat *fmt in dev.formats) {
            CMVideoDimensions dim = CMVideoFormatDescriptionGetDimensions(fmt.formatDescription);
            if (dim.width >= 3840) {
                for (AVFrameRateRange *r in fmt.videoSupportedFrameRateRanges) {
                    [log appendFormat:@"  fmt %dx%d fps %.0f-%.0f maxZoom=%.1f\n",
                          dim.width, dim.height, r.minFrameRate, r.maxFrameRate,
                          fmt.videoMaxZoomFactor];
                }
            }
        }
    }
    [UIPasteboard generalPasteboard].string = log;
    UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"SZ4K60"
        message:log preferredStyle:UIAlertControllerStyleAlert];
    [ac addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    UIWindow *w = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]]) {
            for (UIWindow *win in ((UIWindowScene *)scene).windows) {
                if (win.isKeyWindow) { w = win; break; }
            }
        }
        if (w) break;
    }
    UIViewController *top = w.rootViewController;
    while (top.presentedViewController) top = top.presentedViewController;
    [top presentViewController:ac animated:YES completion:nil];
}
@end

__attribute__((constructor)) static void SZInit(void) {
    [UIPasteboard generalPasteboard].string = @"[SZ4K60] ctor ran";
    [SZRunner performSelector:@selector(run) withObject:nil afterDelay:3.0];
}

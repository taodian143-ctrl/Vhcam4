#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

static NSString * const kPrefsPath = @"/var/mobile/Library/Preferences/com.vcampro.tweak.plist";

static NSDictionary *VCamPrefs(void) {
    NSDictionary *d = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    return d ?: @{};
}

static BOOL VCamEnabled(void) {
    return [VCamPrefs()[@"Enabled"] boolValue];
}

static NSString *VCamMediaPath(void) {
    return VCamPrefs()[@"MediaPath"];
}

static BOOL VCamIsVideo(void) {
    return [VCamPrefs()[@"MediaType"] isEqualToString:@"video"];
}

/*
 * Experimental PREVIEW overlay only.
 * It does not replace AVCaptureOutput sample buffers and therefore does not
 * change photos/videos saved by the camera or frames delivered to other apps.
 */
%hook AVCaptureVideoPreviewLayer

- (void)setSession:(AVCaptureSession *)session {
    %orig;

    static const void *kOverlayKey = &kOverlayKey;
    UIView *host = nil;

    // AVCaptureVideoPreviewLayer is a CALayer; attach a sibling overlay to
    // the owning view's layer when one is available.
    CALayer *parent = self.superlayer;
    if (!parent) return;

    CALayer *old = objc_getAssociatedObject(self, kOverlayKey);
    if (old) {
        [old removeFromSuperlayer];
        objc_setAssociatedObject(self, kOverlayKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    if (!VCamEnabled()) return;

    NSString *path = VCamMediaPath();
    if (path.length == 0 || ![[NSFileManager defaultManager] fileExistsAtPath:path]) return;

    CALayer *overlay = [CALayer layer];
    overlay.frame = self.frame;
    overlay.bounds = self.bounds;
    overlay.position = self.position;
    overlay.anchorPoint = self.anchorPoint;
    overlay.masksToBounds = YES;
    overlay.zPosition = self.zPosition + 1.0;

    if (VCamIsVideo()) {
        NSURL *url = [NSURL fileURLWithPath:path];
        AVPlayer *player = [AVPlayer playerWithURL:url];
        player.actionAtItemEnd = AVPlayerActionAtItemEndNone;
        AVPlayerLayer *videoLayer = [AVPlayerLayer playerLayerWithPlayer:player];
        videoLayer.frame = overlay.bounds;
        videoLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        [overlay addSublayer:videoLayer];

        [[NSNotificationCenter defaultCenter] addObserverForName:AVPlayerItemDidPlayToEndTimeNotification
                                                          object:player.currentItem
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(__unused NSNotification *note) {
            [player seekToTime:kCMTimeZero];
            [player play];
        }];
        [player play];
    } else {
        UIImage *image = [UIImage imageWithContentsOfFile:path];
        if (!image) return;
        overlay.contents = (__bridge id)image.CGImage;
        overlay.contentsGravity = kCAGravityResizeAspectFill;
        overlay.contentsScale = UIScreen.mainScreen.scale;
    }

    [parent addSublayer:overlay];
    objc_setAssociatedObject(self, kOverlayKey, overlay, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

%end

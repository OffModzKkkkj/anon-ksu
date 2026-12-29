// FlexLoader.m — load FLEX into a UIKit process and give it a trigger. [MAHI68]
// shared by the Theos tweak (tweak/) and the injected standalone dylib (inject/).
// ARC required. Triggers: shake · three-finger triple-tap · Darwin notify
// "net.anon.flex.toggle" (notifyutil -p net.anon.flex.toggle) · env
// ANON_FLEX_AUTOSHOW=1 opens the explorer at launch.
#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>
#import <objc/runtime.h>
#import <dispatch/dispatch.h>
#import <stdlib.h>
#import <string.h>
#import "FLEXManager.h"

static const void *kAnonFlexTapKey = &kAnonFlexTapKey;
static void AnonShowFlex(BOOL toggle);
static void AnonInstallGesture(UIWindow *window);

@interface AnonFlexTapTarget : NSObject
+ (instancetype)shared;
- (void)handleTap:(UITapGestureRecognizer *)tap;
@end

@implementation AnonFlexTapTarget
+ (instancetype)shared {
    static AnonFlexTapTarget *target;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ target = [AnonFlexTapTarget new]; });
    return target;
}
- (void)handleTap:(UITapGestureRecognizer *)tap {
    if (tap.state == UIGestureRecognizerStateEnded) AnonShowFlex(YES);
}
@end

static UIWindowScene *AnonActiveScene(void) {
    if (@available(iOS 13.0, *)) {
        UIWindowScene *fallback = nil;
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class]) continue;
            UIWindowScene *ws = (UIWindowScene *)scene;
            if (ws.activationState == UISceneActivationStateForegroundActive) return ws;
            if (!fallback) fallback = ws;
        }
        return fallback;
    }
    return nil;
}

static UIWindow *AnonKeyWindow(void) {
    if (@available(iOS 13.0, *)) {
        UIWindowScene *ws = AnonActiveScene();
        for (UIWindow *w in ws.windows) if (w.isKeyWindow) return w;
        return ws.windows.firstObject;
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    return UIApplication.sharedApplication.keyWindow;
#pragma clang diagnostic pop
}

static void AnonInstallGesture(UIWindow *window) {
    if (!window) return;
    if (objc_getAssociatedObject(window, kAnonFlexTapKey)) return;
    objc_setAssociatedObject(window, kAnonFlexTapKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
        initWithTarget:[AnonFlexTapTarget shared] action:@selector(handleTap:)];
    tap.numberOfTouchesRequired = 3;
    tap.numberOfTapsRequired = 3;
    tap.cancelsTouchesInView = NO;
    tap.delaysTouchesEnded = NO;
    [window addGestureRecognizer:tap];
}

static void AnonShowFlex(BOOL toggle) {
    dispatch_async(dispatch_get_main_queue(), ^{
        FLEXManager *manager = [FLEXManager sharedManager];
        if (toggle && !manager.isHidden) {
            [manager hideExplorer];
            return;
        }
        if (@available(iOS 13.0, *)) {
            UIWindowScene *scene = AnonActiveScene();
            if (scene) {
                [manager showExplorerFromScene:scene];
                return;
            }
        }
        [manager showExplorer];
    });
}

// ---- UIWindow swizzles: shake + arm the gesture on every new key window ----
static IMP AnonOrigMotionEnded;
static void AnonMotionEnded(id self, SEL _cmd, UIEventSubtype motion, UIEvent *event) {
    if (motion == UIEventSubtypeMotionShake) {
        AnonShowFlex(YES);
        return;
    }
    if (AnonOrigMotionEnded) {
        ((void (*)(id, SEL, UIEventSubtype, UIEvent *))AnonOrigMotionEnded)(self, _cmd, motion, event);
    }
}

static IMP AnonOrigMakeKeyAndVisible;
static void AnonMakeKeyAndVisible(id self, SEL _cmd) {
    if (AnonOrigMakeKeyAndVisible) {
        ((void (*)(id, SEL))AnonOrigMakeKeyAndVisible)(self, _cmd);
    }
    if ([self isKindOfClass:UIWindow.class]) {
        if ([NSThread isMainThread]) AnonInstallGesture((UIWindow *)self);
        else dispatch_async(dispatch_get_main_queue(), ^{ AnonInstallGesture((UIWindow *)self); });
    }
}

static void AnonHook(Class cls, SEL sel, IMP replacement, IMP *out_orig) {
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) return;
    if (out_orig) *out_orig = method_getImplementation(m);
    method_setImplementation(m, replacement);
}

static void AnonDarwinToggle(CFNotificationCenterRef center, void *observer,
                             CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    (void)center; (void)observer; (void)name; (void)object; (void)userInfo;
    AnonShowFlex(YES);
}

__attribute__((constructor))
static void AnonFlexInit(void) {
    @autoreleasepool {
        AnonHook([UIWindow class], @selector(motionEnded:withEvent:),
                 (IMP)AnonMotionEnded, &AnonOrigMotionEnded);
        AnonHook([UIWindow class], @selector(makeKeyAndVisible),
                 (IMP)AnonMakeKeyAndVisible, &AnonOrigMakeKeyAndVisible);

        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
            NULL, AnonDarwinToggle, CFSTR("net.anon.flex.toggle"), NULL,
            CFNotificationSuspensionBehaviorDeliverImmediately);

        NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
        [nc addObserverForName:UIApplicationDidFinishLaunchingNotification
                        object:nil queue:[NSOperationQueue mainQueue]
                    usingBlock:^(NSNotification *note) {
            AnonInstallGesture(AnonKeyWindow());
            const char *autoShow = getenv("ANON_FLEX_AUTOSHOW");
            if (autoShow && strcmp(autoShow, "0") != 0) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)),
                               dispatch_get_main_queue(), ^{ AnonShowFlex(NO); });
            }
        }];
        [nc addObserverForName:UIApplicationDidBecomeActiveNotification
                        object:nil queue:[NSOperationQueue mainQueue]
                    usingBlock:^(NSNotification *note) {
            AnonInstallGesture(AnonKeyWindow());
        }];
        [nc addObserverForName:UIWindowDidBecomeKeyNotification
                        object:nil queue:[NSOperationQueue mainQueue]
                    usingBlock:^(NSNotification *note) {
            if ([note.object isKindOfClass:UIWindow.class]) AnonInstallGesture((UIWindow *)note.object);
        }];
    }
}

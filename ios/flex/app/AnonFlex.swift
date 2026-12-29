// AnonFlex.swift — drop-in FLEX trigger for an Xcode app. [MAHI68]
// Integration: add FLEX via CocoaPods or SPM (see README.txt), then in your
// SceneDelegate.scene(_:willConnectTo:options:) call:
//     AnonFlex.install(window: window)
// Trigger: shake, or three-finger triple-tap. Remote: NotificationCenter
// post name AnonFlex.toggleNotification.
import UIKit

#if canImport(FLEX)
import FLEX

public enum AnonFlex {
    public static let toggleNotification = Notification.Name("net.anon.flex.toggle")
    private static var installed = false
    private static weak var hostWindow: UIWindow?

    public static func install(window: UIWindow) {
        hostWindow = window
        guard !installed else { return }
        installed = true
        let tap = UITapGestureRecognizer(target: TapTarget.shared, action: #selector(TapTarget.tapped(_:)))
        tap.numberOfTouchesRequired = 3
        tap.numberOfTapsRequired = 3
        tap.cancelsTouchesInView = false
        tap.delaysTouchesEnded = false
        window.addGestureRecognizer(tap)
        swizzleMotion()
        NotificationCenter.default.addObserver(forName: toggleNotification, object: nil, queue: .main) { _ in
            toggle()
        }
    }

    public static func show() {
        DispatchQueue.main.async {
            let manager = FLEXManager.shared
            if #available(iOS 13.0, *), let scene = hostWindow?.windowScene {
                manager.showExplorer(from: scene)
            } else {
                manager.showExplorer()
            }
        }
    }

    public static func toggle() {
        DispatchQueue.main.async {
            let manager = FLEXManager.shared
            if manager.isHidden { show() } else { manager.hideExplorer() }
        }
    }

    private static func swizzleMotion() {
        let sel = NSSelectorFromString("motionEnded:withEvent:")
        let repl = NSSelectorFromString("anon_motionEnded:withEvent:")
        guard let orig = class_getInstanceMethod(UIWindow.self, sel),
              let mine = class_getInstanceMethod(UIWindow.self, repl) else { return }
        method_exchangeImplementations(orig, mine)
    }

    private final class TapTarget: NSObject {
        static let shared = TapTarget()
        @objc func tapped(_ g: UITapGestureRecognizer) {
            if g.state == .ended { toggle() }
        }
    }
}

private extension UIWindow {
    @objc func anon_motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake { AnonFlex.toggle(); return }
        anon_motionEnded(motion, with: event)
    }
}

#else
public enum AnonFlex {
    public static let toggleNotification = Notification.Name("net.anon.flex.toggle")
    public static func install(window: UIWindow) {}
    public static func show() {}
    public static func toggle() {}
}
#endif

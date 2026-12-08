import UIKit

private var loaderViewControllerKey: UInt8 = 0

extension UIViewController {
    private var currentLoader: LoaderViewController? {
        get {
            return objc_getAssociatedObject(self, &loaderViewControllerKey) as? LoaderViewController
        }
        set {
            objc_setAssociatedObject(self, &loaderViewControllerKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
    
    func showLoader() {
        guard currentLoader == nil else { return }
        let loaderVC = LoaderViewController()
        loaderVC.modalPresentationStyle = .overFullScreen
        loaderVC.modalTransitionStyle = .crossDissolve
        
        addChild(loaderVC)
        loaderVC.view.frame = view.bounds
        loaderVC.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(loaderVC.view)
        loaderVC.didMove(toParent: self)
        
        currentLoader = loaderVC
    }
    
    func hideLoader() {
        guard let loaderVC = currentLoader else { return }
        loaderVC.willMove(toParent: nil)
        loaderVC.view.removeFromSuperview()
        loaderVC.removeFromParent()
        currentLoader = nil
    }
}

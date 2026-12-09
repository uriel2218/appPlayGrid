import UIKit

private let loaderTag = 987_654

extension UIViewController {
    
    #if DEBUG
    var hasStuckLoader: Bool {
        return findLoaderView() != nil
    }
    #endif

    private func findLoaderView() -> UIView? {
        if let v = view.viewWithTag(loaderTag) {
            return v
        }
        if let navView = navigationController?.view.viewWithTag(loaderTag) {
            return navView
        }
        if let tabView = tabBarController?.view.viewWithTag(loaderTag) {
            return tabView
        }
        return nil
    }

    private func targetHostViewController() -> UIViewController {
        return tabBarController ?? navigationController ?? self
    }

    func showLoader() {
        guard findLoaderView() == nil else { return }
        
        let host = targetHostViewController()
        let container = host.view!
        let loaderVC = LoaderViewController()
        
        host.addChild(loaderVC)
        loaderVC.view.frame = container.bounds
        loaderVC.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        loaderVC.view.tag = loaderTag
        loaderVC.view.alpha = 0
        
        container.addSubview(loaderVC.view)
        loaderVC.didMove(toParent: host)
        
        UIView.animate(withDuration: 0.2) {
            loaderVC.view.alpha = 1
        }
    }
    
    func hideLoader() {
        let hosts: [UIViewController] = [self, navigationController, tabBarController].compactMap { $0 }
        var loaderViews: [UIView] = []
        for host in hosts {
            if let v = host.view.viewWithTag(loaderTag), !loaderViews.contains(v) {
                loaderViews.append(v)
            }
        }
        
        let loaderChildren = hosts.flatMap { host in
            host.children.filter { $0 is LoaderViewController }
        }
        
        guard !loaderViews.isEmpty || !loaderChildren.isEmpty else { return }
        
        UIView.animate(withDuration: 0.2, animations: {
            loaderViews.forEach { $0.alpha = 0 }
        }, completion: { _ in
            loaderChildren.forEach { child in
                child.willMove(toParent: nil)
                child.view.removeFromSuperview()
                child.removeFromParent()
            }
            loaderViews.forEach { v in
                v.removeFromSuperview()
            }
        })
    }
    
    func showErrorAlert(title: String = "Error",
                        message: String,
                        buttonTitle: String = "Aceptar",
                        onDismiss: (() -> Void)? = nil) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.showErrorAlert(title: title, message: message, buttonTitle: buttonTitle, onDismiss: onDismiss)
            }
            return
        }
        
        let presenter = topMostViewController()
        guard !(presenter is UIAlertController) else { return }
        
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: buttonTitle, style: .default, handler: { _ in
            onDismiss?()
        }))
        presenter.present(alert, animated: true)
    }
    
    func showErrorAlert(_ error: Error,
                        title: String = "Error",
                        buttonTitle: String = "Aceptar",
                        onDismiss: (() -> Void)? = nil) {
        showErrorAlert(title: title, message: error.localizedDescription, buttonTitle: buttonTitle, onDismiss: onDismiss)
    }
    
    func topMostViewController() -> UIViewController {
        if let presented = presentedViewController {
            return presented.topMostViewController()
        }
        if let navigation = self as? UINavigationController,
           let visible = navigation.visibleViewController {
            return visible.topMostViewController()
        }
        if let tabBar = self as? UITabBarController,
           let selected = tabBar.selectedViewController {
            return selected.topMostViewController()
        }
        return self
    }
}

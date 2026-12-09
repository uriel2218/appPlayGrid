//
//  UIViewController+Extension.swift
//  PlayGrid
//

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

    private func targetContainerView() -> UIView {
        return tabBarController?.view ?? navigationController?.view ?? view
    }

    func showLoader() {
        guard findLoaderView() == nil else { return }
        
        let container = targetContainerView()
        let loaderVC = LoaderViewController(nibName: "LoaderViewController", bundle: nil)
        
        addChild(loaderVC)
        loaderVC.view.frame = container.bounds
        loaderVC.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        loaderVC.view.tag = loaderTag
        loaderVC.view.alpha = 0
        
        container.addSubview(loaderVC.view)
        loaderVC.didMove(toParent: self)
        
        UIView.animate(withDuration: 0.2) {
            loaderVC.view.alpha = 1
        }
    }
    
    func hideLoader() {
        let container = targetContainerView()
        var loaderViews: [UIView] = []
        if let v = container.viewWithTag(loaderTag) { loaderViews.append(v) }
        if let v = view.viewWithTag(loaderTag), !loaderViews.contains(v) { loaderViews.append(v) }
        if let v = navigationController?.view.viewWithTag(loaderTag), !loaderViews.contains(v) { loaderViews.append(v) }
        if let v = tabBarController?.view.viewWithTag(loaderTag), !loaderViews.contains(v) { loaderViews.append(v) }
        
        guard !loaderViews.isEmpty else { return }
        
        UIView.animate(withDuration: 0.2, animations: {
            loaderViews.forEach { $0.alpha = 0 }
        }, completion: { _ in
            loaderViews.forEach { v in
                v.removeFromSuperview()
            }
            self.children.filter { $0 is LoaderViewController }.forEach { child in
                child.willMove(toParent: nil)
                child.removeFromParent()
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

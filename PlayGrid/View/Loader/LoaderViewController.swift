import UIKit
#if canImport(Lottie)
import Lottie
#endif

final class LoaderViewController: UIViewController {
    @IBOutlet weak var animationContainer: UIView!
    
    #if canImport(Lottie)
    private var animationView: LottieAnimationView?
    #endif
    private var activityIndicator: UIActivityIndicatorView?
    
    init() {
        super.init(nibName: "LoaderViewController", bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }
    
    private func setupView() {
        guard let container = animationContainer ?? view else { return }
        
        #if canImport(Lottie)
        let animation = LottieAnimation.named("loader")
        let lottieView = LottieAnimationView(animation: animation)
        lottieView.translatesAutoresizingMaskIntoConstraints = false
        lottieView.contentMode = .scaleAspectFit
        lottieView.loopMode = .loop
        
        container.addSubview(lottieView)
        NSLayoutConstraint.activate([
            lottieView.topAnchor.constraint(equalTo: container.topAnchor),
            lottieView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            lottieView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            lottieView.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        
        lottieView.play()
        self.animationView = lottieView
        #else
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(indicator)
        NSLayoutConstraint.activate([
            indicator.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: container.centerYAnchor)
        ])
        indicator.startAnimating()
        self.activityIndicator = indicator
        #endif
    }
}

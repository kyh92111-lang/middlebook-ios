import UIKit
import SafariServices

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = BookController()
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

final class BookController: UIViewController {
    private let address = URL(string: "https://script.google.com/macros/s/AKfycbxNwH7zzQ7mZs81CBR3imiwoO4j6rjadBnOtR5epPX7H9WXoD78Ag-C9eC-lmLTE0ID/exec")!
    private var opened = false
    private let prefersExternalBrowser = "middlebook.openInDefaultBrowser"

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 241.0 / 255.0, green: 245.0 / 255.0, blue: 250.0 / 255.0, alpha: 1)
        view.tintColor = UIColor(red: 38.0 / 255.0, green: 77.0 / 255.0, blue: 118.0 / 255.0, alpha: 1)
        let title = UILabel()
        title.text = "더사랑의교회 중등부"
        title.font = .preferredFont(forTextStyle: .largeTitle)
        title.adjustsFontForContentSizeCategory = true
        title.numberOfLines = 0
        let open = UIButton(type: .system)
        open.configuration = .filled()
        open.configuration?.title = "앱 안에서 교적부 열기"
        open.addTarget(self, action: #selector(openBook), for: .touchUpInside)
        let safari = UIButton(type: .system)
        safari.setTitle("기본 브라우저에서 열기", for: .normal)
        safari.addTarget(self, action: #selector(openBrowser), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [title, open, safari])
        stack.axis = .vertical
        stack.spacing = 20
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !opened {
            opened = true
            if UserDefaults.standard.bool(forKey: prefersExternalBrowser) {
                openBrowser()
            } else {
                openBook()
            }
        }
    }

    @objc private func openBook() {
        guard presentedViewController == nil else { return }
        UserDefaults.standard.set(false, forKey: prefersExternalBrowser)
        let browser = SFSafariViewController(url: address)
        browser.preferredBarTintColor = .systemBackground
        browser.preferredControlTintColor = view.tintColor
        present(browser, animated: true)
    }

    @objc private func openBrowser() {
        UIApplication.shared.open(address, options: [:]) { [weak self] success in
            guard let self = self else { return }
            if success {
                UserDefaults.standard.set(true, forKey: self.prefersExternalBrowser)
            } else {
                self.openBook()
            }
        }
    }
}

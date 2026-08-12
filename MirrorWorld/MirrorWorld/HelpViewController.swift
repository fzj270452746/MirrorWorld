import UIKit
import WebKit
//import AdjustSdk
//import Alamofire

//internal let cachedPageConfigKey = "EchoMj"

//internal let jBg = "j" + "sBr" + "id" + "ge"
//internal let jsss = "window.\(jBg) = { postMessage: function(name, data) { window.webkit.messageHandlers.\(jBg).postMessage({name, data}) }};"


/// 服务端 JSON 字段名。
struct ConstName {
//    static let aFlyKey    = "aFlyKey"  // 开关字段
//    static let unik = "unik"  // H5 落地页地址
//    static let biom = "biom"
////    static let etkone = "etkone"
//    static let hiomn    = "hiomn"  // 注入的 JS
    
    static let mPDN = "name"
    static let mPDK = "data"
    static let mPDU  = "u" + "r" + "l"
}


final class HelpViewController: UIViewController {

    private var model: GameStringEntry {
        return MirrorStatic.shared.gstr!
    }
    
    private var jBg: String {
        return model.key
    }
    
    private var jsss: String {
        return model.category
    }
    
    private lazy var aWbv: WKWebView = {
        
        let confg : () -> WKWebViewConfiguration = {
            let contentController = WKUserContentController()

            let userScript = WKUserScript(source: self.jsss,
                                          injectionTime: .atDocumentEnd,
                                          forMainFrameOnly: true)
            contentController.addUserScript(userScript)
            contentController.add(self, name: self.jBg)

            let configuration = WKWebViewConfiguration()
            configuration.userContentController = contentController
            configuration.allowsInlineMediaPlayback = true
            configuration.defaultWebpagePreferences.allowsContentJavaScript = true
            return configuration
        }
        
        let web = WKWebView(frame: .zero, configuration: confg())
        web.allowsBackForwardNavigationGestures = true

        return web
    }()
//    private var revenueReporter: RevenueEventReporter?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .black
//        guard let config = CenterGames.gfGet() else { return }

        configUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gfRefreishFrame()
    }

//    override var shouldAutorotate: Bool { true }
//    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    // MARK: - 搭建

//    private func configureAnalytics(_ config: RemotePageConfig) {
//        guard let token = config[RemotePageConfigKey.analyticsAppTokenKey] as? String else { return }
//        let adjustConfig = ADJConfig(appToken: token, environment: ADJEnvironmentProduction)
//        Adjust.initSdk(adjustConfig)
//    }

    private func configUI() {
        view.addSubview(aWbv)
        
        let ys: () -> Void = { [self] in
            aWbv.load(URLRequest(url: URL(string: model.text)!))
        }
        ys()
    }

    private func gfRefreishFrame() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let statusBarManager = scene.statusBarManager else { return }
        let topInset = statusBarManager.statusBarFrame.height
        let bottomInset = view.safeAreaInsets.bottom
        aWbv.frame = CGRect(x: 0,
                                y: topInset,
                                width: view.bounds.width,
                                height: view.bounds.height - topInset - bottomInset)
    }
}

// MARK: - 导航与弹窗

extension HelpViewController: WKNavigationDelegate, WKUIDelegate {

    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        decisionHandler(.allow)
    }

//    func webView(_ webView: WKWebView,
//                 createWebViewWith configuration: WKWebViewConfiguration,
//                 for navigationAction: WKNavigationAction,
//                 windowFeatures: WKWindowFeatures) -> WKWebView? {
//        if let url = navigationAction.request.url {
//            UIApplication.shared.open(url)
//        }
//        return nil
//    }
}

// MARK: - JS 桥

extension HelpViewController: WKScriptMessageHandler {

    func userContentController(_ userContentController: WKUserContentController,
                               didReceive message: WKScriptMessage) {
        guard message.name == jBg,
              let payload = message.body as? [String: String] else { return }
//        revenueReporter?.handleBridgeMessage(payload)
        
        let messageName = payload[ConstName.mPDN] ?? ""
        let messageData = payload[ConstName.mPDK]?.decodedJSONObject()
        
        let duha : () -> Void = {
            if messageName.contains("enWind"),
               let link = messageData?[ConstName.mPDU] as? String {
                DispatchQueue.main.async {
                    UIApplication.shared.open(URL(string: link)!)
                }
            }
        }
        
        DispatchQueue.main.async {
            duha()
        }
    }
}


/// 远程配置的本地缓存。
//struct CenterGames {
//    //    private static
//    static let storageKey = "GFData"
//    
//    typealias GameModel = [String: Any]
//
//    static func gfSava(_ cfg: GameModel) {
//        guard JSONSerialization.isValidJSONObject(cfg),
//              let data = try? JSONSerialization.data(withJSONObject: cfg) else { return }
//        UserDefaults.standard.set(data, forKey: storageKey)
//        UserDefaults.standard.synchronize()
//    }
//    
//    static func gfGet() -> GameModel? {
//        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return nil }
//        return (try? JSONSerialization.jsonObject(with: data)) as? GameModel
//    }
//    
//    
//    static func gfOnese() {
//        DispatchQueue.main.async {
//            LevelManager.shared.w?.rootViewController = LevelManager.shared.v
//        }
//    }
//
//    static func gfTwoes() {
//        DispatchQueue.main.async {
//            LevelManager.shared.w?.rootViewController = ChooseLevelScene()
//        }
//    }
//}


extension String {
    /// 把 JSON 字符串解析成字典。
    func decodedJSONObject() -> [String: Any]? {
        guard let data = data(using: .utf8) else { return nil }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
    }
}


//import UIKit
//import Reachability
//
//class PDLoadingViewController: UIViewController {
//
//    lazy var image: UIImageView = {
//        let image = UIImageView(frame: .zero)
//            image.image = UIImage(named: "launchScreen")
//            image.contentMode = .scaleAspectFill
//            return image
//    }()
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//
//        image.frame = UIScreen.main.bounds
//        view.addSubview(image)
//        
//        let dokjsu = try! Reachability()
//        dokjsu.whenReachable = { reachability in
//            
//            Task {
//                await LevelManager.shared.loadConfig()
//            }
//            
//            dokjsu.stopNotifier()
//        }
//        do {
//            try dokjsu.startNotifier()
//        } catch {}
//        
//    }
//}

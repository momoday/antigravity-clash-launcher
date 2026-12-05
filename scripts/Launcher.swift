import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

func message(_ title: String, _ detail: String) {
    let alert = NSAlert()
    alert.messageText = title
    alert.informativeText = detail
    alert.addButton(withTitle: "好")
    app.activate(ignoringOtherApps: true)
    alert.runModal()
}

guard let port = Bundle.main.object(forInfoDictionaryKey: "ClashPort") as? Int,
      (1...65535).contains(port),
      let path = Bundle.main.object(forInfoDictionaryKey: "TargetApp") as? String else {
    message("启动器配置不完整", "请重新安装这个启动器。")
    exit(1)
}
let target = URL(fileURLWithPath: path)
let id = "com.google.antigravity"
guard Bundle(url: target)?.bundleIdentifier == id else {
    message("找不到 Antigravity 桌面版", path)
    exit(1)
}
func identity(_ process: NSRunningApplication) -> String {
    "\(process.processIdentifier)/\(process.launchDate?.timeIntervalSince1970 ?? 0)"
}
if let process = NSRunningApplication.runningApplications(withBundleIdentifier: id).first {
    if UserDefaults.standard.string(forKey: "session") == identity(process) {
        process.activate(options: [])
    } else {
        message("请先退出正在运行的 Antigravity", "保存工作，按 ⌘Q 退出 Antigravity，再双击代理版。")
    }
    exit(0)
}
let proxy = "http://127.0.0.1:\(port)"
let config = NSWorkspace.OpenConfiguration()
var env = ProcessInfo.processInfo.environment
for key in ["HTTP_PROXY", "HTTPS_PROXY", "http_proxy", "https_proxy"] { env[key] = proxy }
for key in ["NO_PROXY", "no_proxy"] { env[key] = "localhost,127.0.0.1,::1" }
config.environment = env
config.arguments = ["--proxy-server=" + proxy]
NSWorkspace.shared.openApplication(at: target, configuration: config) { process, error in
    guard let process = process else {
        message("启动失败", error?.localizedDescription ?? path)
        exit(1)
    }
    UserDefaults.standard.set(identity(process), forKey: "session")
    UserDefaults.standard.synchronize()
    exit(0)
}
app.run()

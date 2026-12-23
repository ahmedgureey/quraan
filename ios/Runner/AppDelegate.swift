import Flutter
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let backup = BackupFiles()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Counterpart of lib/data/services/share_service.dart.
    let channel = FlutterMethodChannel(
      name: "hanuunkaquraanka/share",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "shareText" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
        let text = args["text"] as? String, !text.isEmpty,
        let presenter = AppDelegate.topViewController()
      else {
        result(FlutterError(code: "share_failed", message: nil, details: nil))
        return
      }
      let sheet = UIActivityViewController(activityItems: [text], applicationActivities: nil)
      // iPad shows the sheet as a popover, which needs a source.
      if let popover = sheet.popoverPresentationController {
        popover.sourceView = presenter.view
        popover.sourceRect = CGRect(
          x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 0, height: 0)
        popover.permittedArrowDirections = []
      }
      presenter.present(sheet, animated: true) { result(nil) }
    }
    // Counterpart of lib/data/services/screen_service.dart.
    let screen = FlutterMethodChannel(
      name: "hanuunkaquraanka/screen",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    screen.setMethodCallHandler { call, result in
      guard call.method == "keepAwake", let on = call.arguments as? Bool else {
        result(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.isIdleTimerDisabled = on
      result(nil)
    }
    // Counterpart of lib/data/services/backup_file_service.dart.
    let files = FlutterMethodChannel(
      name: "hanuunkaquraanka/backup",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    files.setMethodCallHandler { [backup] call, result in
      backup.handle(call, result)
    }
  }

  fileprivate static func topViewController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}

/// Saves and opens the reader's backup with the system's document picker. It
/// gives access to the one file the reader picks, so nothing is declared in
/// Info.plist.
private final class BackupFiles: NSObject, UIDocumentPickerDelegate {
  private var result: FlutterResult?
  private var temporary: URL?
  private var limit = 0

  func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    guard self.result == nil, let presenter = AppDelegate.topViewController() else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    let picker: UIDocumentPickerViewController
    switch call.method {
    case "save":
      guard let args = call.arguments as? [String: Any],
        let bytes = args["bytes"] as? FlutterStandardTypedData,
        let name = args["name"] as? String
      else {
        result(FlutterError(code: "file_failed", message: nil, details: nil))
        return
      }
      let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
      do {
        try bytes.data.write(to: url, options: .atomic)
      } catch {
        result(FlutterError(code: "file_failed", message: nil, details: nil))
        return
      }
      temporary = url
      picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
    case "open":
      limit = call.arguments as? Int ?? 0
      picker = UIDocumentPickerViewController(forOpeningContentTypes: [.json, .plainText], asCopy: true)
    default:
      result(FlutterMethodNotImplemented)
      return
    }
    self.result = result
    picker.delegate = self
    presenter.present(picker, animated: true)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    if temporary != nil {
      finish(true)
      return
    }
    guard let url = urls.first,
      let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize
    else {
      finish(FlutterError(code: "file_failed", message: nil, details: nil))
      return
    }
    if size > limit {
      finish(FlutterError(code: "too_large", message: nil, details: nil))
    } else if let data = try? Data(contentsOf: url) {
      finish(FlutterStandardTypedData(bytes: data))
    } else {
      finish(FlutterError(code: "file_failed", message: nil, details: nil))
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finish(temporary == nil ? nil : false)
  }

  private func finish(_ value: Any?) {
    if let temporary { try? FileManager.default.removeItem(at: temporary) }
    temporary = nil
    result?(value)
    result = nil
  }
}

import Flutter
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UIDocumentPickerDelegate {
  private var pendingResult: FlutterResult?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "crimevision/native_media",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else { return }
      switch call.method {
      case "pickMediaFile":
        if self.pendingResult != nil {
          result(FlutterError(code: "BUSY", message: "Picker already open", details: nil))
          return
        }
        self.pendingResult = result
        DispatchQueue.main.async {
          let types: [UTType] = [.image, .movie, .audio]
          let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
          picker.delegate = self
          picker.allowsMultipleSelection = false
          self.topViewController()?.present(picker, animated: true)
        }
      case "savePdf":
        guard let args = call.arguments as? [String: Any],
              let filename = args["filename"] as? String,
              let typed = args["bytes"] as? FlutterStandardTypedData else {
          result(FlutterError(code: "INVALID_ARGS", message: "PDF bytes required", details: nil))
          return
        }
        let tempUrl = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
          try typed.data.write(to: tempUrl)
          DispatchQueue.main.async {
            let activity = UIActivityViewController(activityItems: [tempUrl], applicationActivities: nil)
            self.topViewController()?.present(activity, animated: true)
          }
          result(tempUrl.path)
        } catch {
          result(FlutterError(code: "SAVE_FAILED", message: error.localizedDescription, details: nil))
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    pendingResult?(nil)
    pendingResult = nil
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    defer { pendingResult = nil }
    guard let url = urls.first else {
      pendingResult?(nil)
      return
    }
    do {
      let data = try Data(contentsOf: url)
      pendingResult?([
        "name": url.lastPathComponent,
        "bytes": FlutterStandardTypedData(bytes: data)
      ])
    } catch {
      pendingResult?(FlutterError(code: "READ_FAILED", message: error.localizedDescription, details: nil))
    }
  }

  private func topViewController() -> UIViewController? {
    guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
      return nil
    }
    var current = root
    while let presented = current.presentedViewController {
      current = presented
    }
    return current
  }
}

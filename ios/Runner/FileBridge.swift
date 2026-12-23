import Flutter
import UIKit
import UniformTypeIdentifiers

/// System pickers and hand-offs, mirroring the Android bridge.
final class FileBridge: NSObject, UIDocumentPickerDelegate {
  static let shared = FileBridge()

  private enum Request { case pick, save, folder }

  private let queue = DispatchQueue(label: "rubrium.files", qos: .userInitiated)
  private var channel: FlutterMethodChannel?
  private var pending: (request: Request, result: FlutterResult)?
  private var launchURLs: [URL] = []
  private var ready = false

  func attach(to messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "rubrium/files", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in self?.handle(call, result) }
    self.channel = channel
  }

  /// Files opened from another app, before or after Flutter is running.
  func open(_ urls: [URL]) {
    let files = urls.filter { $0.isFileURL }
    if files.isEmpty { return }
    if ready {
      copyIn(files) { [weak self] in self?.channel?.invokeMethod("opened", arguments: $0) }
    } else {
      launchURLs += files
    }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: String] ?? [:]
    switch call.method {
    case "takeLaunchFiles":
      ready = true
      let urls = launchURLs
      launchURLs = []
      copyIn(urls, then: result)
    case "pick":
      let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
      picker.allowsMultipleSelection = true
      present(picker, .pick, result)
    case "saveAs":
      guard let path = arguments["path"], let name = arguments["name"] else { return result(FlutterMethodNotImplemented) }
      do {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let named = folder.appendingPathComponent(name)
        try FileManager.default.copyItem(at: URL(fileURLWithPath: path), to: named)
        present(UIDocumentPickerViewController(forExporting: [named], asCopy: true), .save, result)
      } catch {
        result(FlutterError(code: "io", message: error.localizedDescription, details: nil))
      }
    case "pickFolder":
      present(UIDocumentPickerViewController(forOpeningContentTypes: [.folder]), .folder, result)
    case "saveToFolder":
      guard let path = arguments["path"], let name = arguments["name"], let folder = arguments["folder"] else { return result(FlutterMethodNotImplemented) }
      save(URL(fileURLWithPath: path), as: name, in: folder, result)
    case "define":
      guard let text = arguments["text"], let host = topController() else { return result(false) }
      host.present(UIReferenceLibraryViewController(term: text), animated: true)
      result(true)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let (request, result) = pending else { return }
    pending = nil
    switch request {
    case .pick:
      copyIn(urls, then: result)
    case .save:
      result(!urls.isEmpty)
    case .folder:
      guard let url = urls.first else { return result(nil) }
      let scoped = url.startAccessingSecurityScopedResource()
      defer { if scoped { url.stopAccessingSecurityScopedResource() } }
      do {
        let bookmark = try url.bookmarkData()
        result(["uri": bookmark.base64EncodedString(), "name": url.lastPathComponent])
      } catch {
        result(FlutterError(code: "io", message: error.localizedDescription, details: nil))
      }
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    guard let (request, result) = pending else { return }
    pending = nil
    switch request {
    case .pick: result([])
    case .save: result(false)
    case .folder: result(nil)
    }
  }

  private func present(_ picker: UIDocumentPickerViewController, _ request: Request, _ result: @escaping FlutterResult) {
    guard pending == nil, let host = topController() else {
      return result(FlutterError(code: "busy", message: "Another picker is already open.", details: nil))
    }
    pending = (request, result)
    picker.delegate = self
    host.present(picker, animated: true)
  }

  private func topController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    var top = scenes.flatMap { $0.windows }.first { $0.isKeyWindow }?.rootViewController
    while let next = top?.presentedViewController { top = next }
    return top
  }

  /// Copies documents into the cache; unreadable ones are reported with an empty path.
  private func copyIn(_ urls: [URL], then done: @escaping ([[String: String]]) -> Void) {
    queue.async {
      let folder = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("incoming")
      try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      let copies = urls.map { url -> [String: String] in
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        let target = folder.appendingPathComponent(UUID().uuidString)
        var copied = false
        var coordination: NSError?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &coordination) { readable in
          copied = (try? FileManager.default.copyItem(at: readable, to: target)) != nil
        }
        return ["path": copied ? target.path : "", "name": url.lastPathComponent]
      }
      DispatchQueue.main.async { done(copies) }
    }
  }

  private func save(_ source: URL, as name: String, in bookmark: String, _ result: @escaping FlutterResult) {
    queue.async {
      do {
        guard let data = Data(base64Encoded: bookmark) else { throw CocoaError(.fileNoSuchFile) }
        var stale = false
        let folder = try URL(resolvingBookmarkData: data, bookmarkDataIsStale: &stale)
        let scoped = folder.startAccessingSecurityScopedResource()
        defer { if scoped { folder.stopAccessingSecurityScopedResource() } }
        var coordination: NSError?
        var failure: Error?
        NSFileCoordinator().coordinate(writingItemAt: Self.freeName(name, in: folder), options: [], error: &coordination) { target in
          do { try FileManager.default.copyItem(at: source, to: target) } catch { failure = error }
        }
        if let error = coordination ?? failure { throw error }
        DispatchQueue.main.async { result(nil) }
      } catch {
        DispatchQueue.main.async { result(FlutterError(code: "io", message: error.localizedDescription, details: nil)) }
      }
    }
  }

  private static func freeName(_ name: String, in folder: URL) -> URL {
    let base = (name as NSString).deletingPathExtension, ext = (name as NSString).pathExtension
    var candidate = folder.appendingPathComponent(name)
    var n = 1
    while FileManager.default.fileExists(atPath: candidate.path) {
      candidate = folder.appendingPathComponent("\(base) (\(n)).\(ext)")
      n += 1
    }
    return candidate
  }
}

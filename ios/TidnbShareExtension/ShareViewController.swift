import UIKit
import UniformTypeIdentifiers

@objc(ShareViewController)
final class ShareViewController: UIViewController {
  private let appGroupId = "group.com.tidnb.tidnb"
  private let pendingSharedKey = "pendingSharedUrgeUrl"
  private var didStartExtraction = false

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    guard !didStartExtraction else { return }
    didStartExtraction = true
    extractSharedPayloadAndRedirect()
  }

  private func extractSharedPayloadAndRedirect() {
    guard let items = extensionContext?.inputItems as? [NSExtensionItem] else {
      completeExtension()
      return
    }

    let providers = items.compactMap(\.attachments).flatMap { $0 }

    if let urlProvider = providers.first(where: {
      $0.hasItemConformingToTypeIdentifier(UTType.url.identifier)
    }) {
      urlProvider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { [weak self] item, _ in
        let sharedString = self?.extractString(from: item)
        DispatchQueue.main.async {
          self?.saveAndOpenHostApp(sharedString)
        }
      }
      return
    }

    if let textProvider = providers.first(where: {
      $0.hasItemConformingToTypeIdentifier(UTType.plainText.identifier)
    }) {
      textProvider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { [weak self] item, _ in
        let sharedString = self?.extractString(from: item)
        DispatchQueue.main.async {
          self?.saveAndOpenHostApp(sharedString)
        }
      }
      return
    }

    completeExtension()
  }

  private func extractString(from item: NSSecureCoding?) -> String? {
    if let url = item as? URL {
      return url.absoluteString
    }
    if let text = item as? String {
      return text
    }
    if let attributed = item as? NSAttributedString {
      return attributed.string
    }
    if let data = item as? Data {
      return String(data: data, encoding: .utf8)
    }
    return nil
  }

  private func saveAndOpenHostApp(_ sharedText: String?) {
    if let text = sharedText?.trimmingCharacters(in: .whitespacesAndNewlines),
       !text.isEmpty,
       let defaults = UserDefaults(suiteName: appGroupId) {
      defaults.set(text, forKey: pendingSharedKey)
    }

    guard let customUrl = URL(string: "tidnb://share") else {
      completeExtension()
      return
    }

    openHostApp(customUrl) { [weak self] in
      self?.completeExtension()
    }
  }

  private func openHostApp(_ url: URL, completion: @escaping () -> Void) {
    let modernSelector = NSSelectorFromString("openURL:options:completionHandler:")
    let legacySelector = NSSelectorFromString("openURL:")
    var responder: UIResponder? = self

    while let current = responder {
      if current.responds(to: modernSelector),
         let imp = (current as AnyObject).method(for: modernSelector) {
        typealias OpenFn = @convention(c) (
          AnyObject,
          Selector,
          NSURL,
          NSDictionary,
          (@convention(block) (Bool) -> Void)?
        ) -> Void
        let fn = unsafeBitCast(imp, to: OpenFn.self)
        fn(current, modernSelector, url as NSURL, NSDictionary()) { _ in
          DispatchQueue.main.async {
            completion()
          }
        }
        return
      }
      if current.responds(to: legacySelector) {
        _ = current.perform(legacySelector, with: url)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
          completion()
        }
        return
      }
      responder = current.next
    }

    completion()
  }

  private func completeExtension() {
    extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
  }
}

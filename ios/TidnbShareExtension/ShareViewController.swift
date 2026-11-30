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
        let sharedString: String?
        if let url = item as? URL {
          sharedString = url.absoluteString
        } else if let text = item as? String {
          sharedString = text
        } else {
          sharedString = nil
        }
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
        let sharedString = item as? String
        DispatchQueue.main.async {
          self?.saveAndOpenHostApp(sharedString)
        }
      }
      return
    }

    completeExtension()
  }

  private func saveAndOpenHostApp(_ sharedText: String?) {
    if let text = sharedText?.trimmingCharacters(in: .whitespacesAndNewlines),
       !text.isEmpty,
       let defaults = UserDefaults(suiteName: appGroupId) {
      defaults.set(text, forKey: pendingSharedKey)
      defaults.synchronize()
    }

    if let customUrl = URL(string: "tidnb://share") {
      let openSelector = NSSelectorFromString("openURL:")
      var responder: UIResponder? = self
      while let current = responder {
        if current.responds(to: openSelector) {
          current.perform(openSelector, with: customUrl)
          break
        }
        responder = current.next
      }
    }

    completeExtension()
  }

  private func completeExtension() {
    extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
  }
}

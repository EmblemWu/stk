import AppKit
import Foundation

private enum STKError: LocalizedError {
    case noArguments
    case missingFile(String)
    case serviceUnavailable

    var errorDescription: String? {
        switch self {
        case .noArguments:
            return "Usage: stk <file> [more files]"
        case .missingFile(let path):
            return "File not found: \(path)"
        case .serviceUnavailable:
            return "Send to Kindle extension not found. Please install/enable Kindle for Mac and its “Send to Kindle” share extension."
        }
    }
}

private final class SharingDelegate: NSObject, NSSharingServiceDelegate {
    func sharingService(_ sharingService: NSSharingService, didShareItems items: [Any]) {
        NSApp.terminate(nil)
    }

    func sharingService(_ sharingService: NSSharingService, didFailToShareItems items: [Any], error: Error) {
        fputs("Send failed: \(error.localizedDescription)\n", stderr)
        NSApp.terminate(nil)
    }
}

@main
struct stk {
    static func main() {
        do {
            try launchSendToKindle()
        } catch {
            fputs((error as? LocalizedError)?.errorDescription ?? error.localizedDescription, stderr)
            fputs("\n", stderr)
            exit(1)
        }
    }

    @MainActor
    private static func launchSendToKindle() throws {
        let inputPaths = Array(CommandLine.arguments.dropFirst())
        guard !inputPaths.isEmpty else { throw STKError.noArguments }

        let urls: [URL] = try inputPaths.map { path in
            let url = URL(fileURLWithPath: path).standardizedFileURL
            guard FileManager.default.fileExists(atPath: url.path) else {
                throw STKError.missingFile(path)
            }
            return url
        }

        // Boot minimal AppKit stack so the share UI can appear.
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.regular)

        guard let service = findKindleService(for: urls) else {
            throw STKError.serviceUnavailable
        }

        let delegate = SharingDelegate()
        service.delegate = delegate

        NSApp.activate(ignoringOtherApps: true)
        service.perform(withItems: urls)

        // Start full AppKit event loop so the share UI responds correctly.
        NSApp.run()
    }

    @MainActor
    private static func findKindleService(for items: [Any]) -> NSSharingService? {
        let services = NSSharingService.sharingServices(forItems: items)
        return services.first { service in
            let title = service.title.lowercased()
            let menuTitle = service.menuItemTitle.lowercased()
            return title.contains("kindle") || menuTitle.contains("kindle")
        }
    }
}

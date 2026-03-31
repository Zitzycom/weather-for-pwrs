import Foundation

enum NetworkLogger {
    static func log(_ message: String) {
        #if DEBUG
        print("[Network] \(message)")
        #endif
    }
}

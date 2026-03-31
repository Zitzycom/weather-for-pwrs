import Foundation

enum AppConfig {
    static var apiKey: String { NetworkConstants.apiKey }

    static var languageCode: String? {
        if #available(iOS 16.0, *) {
            return Locale.current.language.languageCode?.identifier
        } else {
            if let code = Locale.current.languageCode {
                return code
            }
            return Locale.preferredLanguages.first?
                .split(separator: "-")
                .first
                .map(String.init)
        }
    }

    static var seedCities: [String] {
        L10n.seedCities
    }
}

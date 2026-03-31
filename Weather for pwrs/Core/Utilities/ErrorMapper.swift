import Foundation

enum ErrorMapper {
    static func message(from error: Error) -> String {
        switch error {
        case APIClientError.missingAPIKey:
            return NSLocalizedString("missing_api_key", comment: "")
        case APIClientError.invalidURL:
            return NSLocalizedString("invalid_request", comment: "")
        case APIClientError.httpStatus(let code):
            switch code {
            case 400:
                return NSLocalizedString("city_not_found", comment: "")
            case 401, 403:
                return NSLocalizedString("forbidden_api", comment: "")
            case 404:
                return NSLocalizedString("data_not_found", comment: "")
            case 429:
                return NSLocalizedString("rate_limit", comment: "")
            case 500..<600:
                return NSLocalizedString("server_unavailable", comment: "")
            default:
                return String(format: NSLocalizedString("api_error_code", comment: ""), code)
            }
        case APIClientError.decoding:
            return NSLocalizedString("decoding_failed", comment: "")
        case APIClientError.underlying(let err):
            if let urlErr = err as? URLError {
                switch urlErr.code {
                case .notConnectedToInternet:
                    return NSLocalizedString("no_internet", comment: "")
                case .timedOut:
                    return NSLocalizedString("timeout", comment: "")
                case .cannotFindHost, .cannotConnectToHost:
                    return NSLocalizedString("cannot_connect_host", comment: "")
                default:
                    return urlErr.localizedDescription
                }
            }
            return err.localizedDescription
        default:
            return NSLocalizedString("generic_error", comment: "")
        }
    }
}

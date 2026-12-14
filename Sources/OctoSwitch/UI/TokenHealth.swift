import SwiftUI
import OctoSwitchCore

/// How healthy an account's token is, for badges and colours.
enum TokenHealth {
    case healthy(expires: Date?)
    case expiringSoon(Date)
    case expired(Date)
    case rejected(String)

    init(_ account: Account, now: Date = Date()) {
        if let error = account.lastError { self = .rejected(error) }
        else if let date = account.expiresAt, account.isExpired(now: now) { self = .expired(date) }
        else if let date = account.expiresAt, account.expiresSoon(now: now) { self = .expiringSoon(date) }
        else { self = .healthy(expires: account.expiresAt) }
    }

    var color: Color {
        switch self {
        case .healthy: .green
        case .expiringSoon: .orange
        case .expired, .rejected: .red
        }
    }

    var icon: String {
        switch self {
        case .healthy: "checkmark.seal.fill"
        case .expiringSoon: "clock.badge.exclamationmark.fill"
        case .expired: "xmark.seal.fill"
        case .rejected: "exclamationmark.triangle.fill"
        }
    }

    var label: String {
        switch self {
        case .healthy(let date):
            date.map { "Valid until \($0.formatted(.dateTime.month(.abbreviated).day().year()))" } ?? "Valid · no expiry"
        case .expiringSoon(let date):
            "Expires \(date.formatted(.relative(presentation: .named)))"
        case .expired(let date):
            "Expired \(date.formatted(.relative(presentation: .named)))"
        case .rejected:
            "Rejected by GitHub"
        }
    }

    var isProblem: Bool {
        if case .healthy = self { return false }
        return true
    }
}

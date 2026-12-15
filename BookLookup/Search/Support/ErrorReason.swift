//
//  ErrorReason.swift
//  BookLookup
//
//  Created by Victor Hudson on 12/14/26.
//

import Foundation

enum ErrorReason {
    case offline
    case server
    case unknown
}

// MARK: - Messages
extension ErrorReason {
    var displayConfig: ErrorReasonDisplayConfig {
        switch self {
        case .offline:
            ErrorReasonDisplayConfig(
                title: "You're Offline",
                symbol: .offline,
                message: "Check your connection and try again.")
        case .server:
            ErrorReasonDisplayConfig(
                title: "Open Library Isn't Responding",
                symbol: .server,
                message: "The book service didn't send back results. Try again in a few minutes.")
        case .unknown:
            ErrorReasonDisplayConfig(
                title: "Something Went Wrong",
                symbol: .error,
                message: "Your search didn't finish. Try again in a moment.")
        }
    }
}

// MARK: - Init From Error
extension ErrorReason {
    init(error: Error) {
        switch error {
        case let urlError as URLError:
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
                .internationalRoamingOff:
                self = .offline
            case .badServerResponse, .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed,
                .timedOut:
                self = .server
            default:
                self = .unknown
            }
        case is DecodingError:
            self = .server
        default:
            self = .unknown
        }
    }
}

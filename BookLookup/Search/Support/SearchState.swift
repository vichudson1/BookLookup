//
//  SearchState.swift
//  BookLookup
//
//  Created by Victor Hudson on 11/24/26.
//

import Foundation

enum SearchState: Equatable {
    case idle
    case loading
    case noResults(term: String)
    case failed(reason: ErrorReason)
    case results(term: String)
}

// MARK: - Init from Results
extension SearchState {
    init(books: [BookResult], term: String) {
        if books.isEmpty {
            self = .noResults(term: term)
        } else {
            self = .results(term: term)
        }
    }
}

// MARK: - Overlay
extension SearchState {
    var overlayConfiguration: OverlayViewConfiguration? {
        switch self {
        case .idle:
            OverlayViewConfiguration(
                title: "Search For Books",
                systemImage: .idle,
                description: "Search for books by title or author.",
                actionLabel: nil)
        case .loading:
            OverlayViewConfiguration(
                title: "Searching For Books",
                systemImage: .loading,
                description: "Searching for books.",
                actionLabel: nil)
        case .noResults(let term):
            OverlayViewConfiguration(
                title: "No Matches Found",
                systemImage: .emptySearch,
                description: "No books match \"\(term)\"",
                actionLabel: nil)
        case .failed(let reason):
            OverlayViewConfiguration(
                title: reason.displayConfig.title,
                systemImage: reason.displayConfig.symbol,
                description: reason.displayConfig.message,
                actionLabel: "Try Again")
        case .results:
            nil
        }
    }
}

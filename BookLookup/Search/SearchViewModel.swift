//
//  SearchViewModel.swift
//  BookLookup
//
//  Created by Victor Hudson on 11/20/26.
//

import Foundation
import Observation

@Observable
final class SearchViewModel {
    // MARK: - Properties
    var query = SearchQuery()
    var books: [BookResult] = []
    var searchState: SearchState = .idle
    var isShowingRefreshError = false

    var searchTrigger: SearchTrigger {
        SearchTrigger(query: query, attempt: searchAttempt)
    }

    var resultsHeader: String? {
        guard case .results(let term) = searchState else {
            return nil
        }
        return "Results for \"\(term.trimmed)\""
    }

    // MARK: - Private Properties
    private let client = OpenLibraryClient()
    private let delay: Duration
    private var searchAttempt = 0

    // MARK: - Init
    init(delay: Duration = .milliseconds(400)) {
        self.delay = delay
    }

    // MARK: - Methods
    func search() async {
        books = []
        guard !query.searchTerm.isBlank else {
            searchState = .idle
            return
        }
        do {
            searchState = .loading
            try await Task.sleep(for: delay)
            books = try await client.searchBooks(
                matching: query.searchTerm,
                limit: query.limit
            )
            if books.isEmpty {
                searchState = .noResults(term: query.searchTerm)
            } else {
                searchState = .results(term: query.searchTerm)
            }
        } catch is CancellationError {
            // Query was changed
        } catch let error as URLError where error.code == .cancelled {
            // Request cancelled by new query
        } catch {
            searchState = .failed(error: error)
        }
    }

    func retry() {
        searchAttempt += 1
    }

    func refresh() async {
        guard !query.searchTerm.isBlank else { return }

        let startingTrigger = searchTrigger

        do {
            let newBooks = try await client.searchBooks(
                matching: query.searchTerm,
                limit: query.limit
            )
            guard searchTrigger == startingTrigger else { return }

            books = newBooks

            if books.isEmpty {
                searchState = .noResults(term: query.searchTerm)
            } else {
                searchState = .results(term: query.searchTerm)
            }
        } catch is CancellationError {
            // Refresh was cancelled (the view went away).
        } catch let error as URLError where error.code == .cancelled {
            // Refresh was cancelled (the view went away).
        } catch {
            if searchTrigger == startingTrigger { isShowingRefreshError = true }
        }
    }
}

//
//  SearchView.swift
//  BookLookup
//
//  Created by Victor Hudson on 11/18/26.
//

import SwiftUI

struct SearchView: View {
    // MARK: - @State properties
    @State private var model = SearchViewModel()
    @State private var isSearchActive = false

    // MARK: - View Body
    var body: some View {
        NavigationStack {
            List {
                Section("Number of Results") {
                    Picker("Result Limit", selection: $model.query.limit) {
                        ForEach(SearchQuery.limitOptions, id: \.self) { limit in
                            Text(limit, format: .number)
                                .tag(limit)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if let header = model.resultsHeader {
                    Section(header) {
                        ForEach(model.books) { book in
                            VStack(alignment: .leading) {
                                Text(book.title)
                                Text(book.authorNames?.joined(separator: ", ") ?? "")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Book Lookup")
            .searchable(
                text: $model.query.searchTerm,
                isPresented: $isSearchActive,
                prompt: "Title or author"
            )
            .onSubmit(of: .search) { isSearchActive = false }
            .refreshable { await model.refresh() }
            .alert(
                "Couldn't Refresh",
                isPresented: $model.isShowingRefreshError
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Showing your last results. Check your connection and try again.")
            }
            .overlay {
                if let configuration = model.searchState.overlayConfiguration {
                    PulsingUnavailableView(
                        configuration: configuration,
                        onAction: model.retry)
                }
            }
            .task(id: model.searchTrigger) {
                await model.search()
            }
        }
    }
}

#Preview {
    SearchView()
}

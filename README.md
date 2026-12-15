# BookLookup

A SwiftUI book search app. Type a title or author and get real results from the [Open Library](https://openlibrary.org) API.

Built for Weekend 3 of my iOS Catch-Up Plan: getting back into iOS development with modern SwiftUI. The goal this weekend was **networking and Swift concurrency**, done the current way.

> **Status:** Weekend 3 done. Live search, loading and error states, pull to refresh, and friendly offline handling all work.

## Why Open Library?

- **Free,** with no API key or sign-up
- **Real book data:** titles, authors, years, and covers
- **Useful later:** BookLookup and [Shelf](https://github.com/vichudson1/Shelf) are planned to merge into one bigger app

## What it does

- **Live search** as you type, debounced so it doesn't hammer the API
- **Result limit** picker: 5, 10, 15, 20, or 25 books
- **One screen state at a time:** idle, loading, no results, failed, or results
- **Friendly errors:** offline, server trouble, or unknown, each with its own title, symbol, and message, plus a **Try Again** button
- **Pull to refresh** keeps your current results if the refresh fails, and shows a short alert instead
- **Results header** shows the term the books came from

## Swift pieces used

| Swift piece | Used for |
| --- | --- |
| `async`/`await` + `URLSession.shared.data(for:)` | Fetching search results |
| `Decodable` + `CodingKeys` | Decoding the JSON into Swift types, and building the `fields=` list |
| `@Observable` view model | Holding the query, books, and search state |
| `.task(id:)` | Running a search when the query (or a retry) changes, and cancelling the old one |
| `Task.sleep(for:)` | Debouncing typing (400 ms) |
| `.searchable(text:isPresented:)` + `.onSubmit(of: .search)` | The search field; closing search on submit so the refresh spinner can show |
| `.refreshable` + `.alert` | Pull to refresh, with an alert when it fails |
| `ContentUnavailableView` + `.symbolEffect` | Pulsing empty, loading, and error overlays |
| Enums with associated values | `SearchState` and `ErrorReason`, so the state decides what the screen shows |
| Swift 6 language mode, `MainActor` default isolation | Keeping UI updates safe under strict concurrency |

No completion handlers. No `DispatchQueue.main.async`.

## Being a good API citizen

- Every request sends a `User-Agent` with the app name and a contact email, which raises Open Library's rate limit from 1 to 3 requests per second.
- Requests ask only for the fields the app uses (`fields=`).
- The HTTP status is checked before decoding, so an error page never gets decoded as books.

## Requirements

- Xcode with the iOS 27 SDK
- iOS 27 or later (iPhone or iPad)
- An internet connection

## Run it

1. Clone the repo.
2. Open `BookLookup.xcodeproj` in Xcode.
3. Pick a simulator or your iPhone.
4. Press **Cmd + R**.

**Testing offline:** use the simulator and turn off your Mac's Wi-Fi. Turning on Airplane Mode on a phone also disconnects the Xcode debugger.

## Roadmap

- [x] Project setup
- [x] Decode Open Library search results with `Decodable`
- [x] Search screen with a live results list
- [x] Loading, error, and empty states
- [x] Pull to refresh, and clean handling when offline
- [ ] View model tests with an injected client (Swift Testing)
- [ ] Book covers from `coverID`
- [ ] Merge with Shelf into one app

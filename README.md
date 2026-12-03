# MovieAppProject

A UIKit + VIPER iOS app for browsing movies from [TMDB](https://www.themoviedb.org/): pick a genre, scroll an endless poster grid, open a movie's details, watch its trailer, and read every user review.

| Genres | Movies | Detail | Reviews |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/light-genres.png" width="200"> | <img src="docs/screenshots/light-movie-list.png" width="200"> | <img src="docs/screenshots/light-movie-detail.png" width="200"> | <img src="docs/screenshots/light-reviews.png" width="200"> |

<!-- Dark mode row: add the dark screenshots to docs/screenshots/, then uncomment.
| <img src="docs/screenshots/dark-genres.png" width="200"> | <img src="docs/screenshots/dark-movie-list.png" width="200"> | <img src="docs/screenshots/dark-movie-detail.png" width="200"> | <img src="docs/screenshots/dark-reviews.png" width="200"> |
-->

## Requirements

- Xcode 27
- iOS 17+

## Setup

1. **Get a TMDB token.** Sign in at themoviedb.org, open *Settings → API*, and copy the **API Read Access Token** (the long JWT, not the short API key).
2. **Add it to the project.**
   ```sh
   cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig
   ```
   Open `Config/Secrets.xcconfig` and replace `paste_your_token_here` with your token. The file is git-ignored.
3. **Run.** Open `MovieAppProject.xcodeproj` and press **⌘R**.

The app also builds and runs without a token. `App.xcconfig` includes the secrets file with `#include?`, so a missing file is not a build error. Every screen then shows *"TMDB token missing. See README → Setup."* instead of crashing.

## Architecture

### Flow

```mermaid
flowchart LR
    subgraph Module["One VIPER module"]
        direction LR
        V[View<br/>UIViewController] -- user events --> P[Presenter]
        P -- ViewState --> V
        P -- async request --> I[Interactor]
        I -- domain models --> P
        P -- navigation --> R[Router]
    end

    I --> Repo[MovieRepository]
    Repo --> API[APIClient<br/>Alamofire]
    API --> TMDB[(TMDB API)]

    R -. builds next module .-> B[Builder]

    G[GenreList] --> L[MovieList] --> D[MovieDetail]
    D --> RL[ReviewList]
    D -- sheet --> T[TrailerPlayer]
```

### Module anatomy

Every feature in `Modules/` has the same files:

| File | Role |
|---|---|
| `…Contract.swift` | Protocols between the layers (`ViewInput`, `ViewOutput`, `InteractorInput`, `RouterInput`) plus the view models and `ViewState`. Read this first. |
| `…ViewController.swift` | Draws a `ViewState` and forwards user events. No logic. |
| `…Presenter.swift` | `@MainActor`. Owns screen state (pagination, errors, expanded rows), calls the interactor, and turns domain models into view models. |
| `…Interactor.swift` | Stateless business logic on top of the repository, such as sorting genres, picking the best trailer, or normalizing review text. |
| `…Router.swift` | Navigation only. Holds a `weak` reference to its view controller. |
| `…Builder.swift` | Creates the module and connects the parts. The only place a module's concrete types meet. |

### Folder tree

```
MovieAppProject/
├── App/             AppDelegate, SceneDelegate, AppConfig, AppDependencies (composition root)
├── Core/
│   ├── Networking/  APIClient (Alamofire), Endpoint, TMDBEndpoint, AppError
│   ├── ImageLoading/UIImageView+Remote (Kingfisher), ImageURLBuilder
│   ├── Pagination/  Paginator
│   ├── UI/          Theme, ListPhase, ListFooterView, StateConfiguration, UILabel+Make
│   └── Utilities/   DisplayFormatter
├── Domain/
│   └── Entities/    Genre, Movie, MovieDetail, Video, Review, Page
├── Data/
│   ├── DTOs/        Decodable TMDB responses
│   ├── Mappers/     DTO → domain
│   └── Repository/  MovieRepository protocol + TMDBMovieRepository
├── Modules/
│   ├── GenreList/
│   ├── MovieList/
│   ├── MovieDetail/
│   ├── ReviewList/
│   └── TrailerPlayer/
└── Resources/
Config/              App.xcconfig, Secrets.example.xcconfig (Secrets.xcconfig is git-ignored)
docs/screenshots/
```

## Decisions & trade-offs

### UIKit for VIPER
VIPER needs a clear line between a passive view and a presenter that owns the state. A `UIViewController` with a single `render(_ state:)` entry point fits that well. SwiftUI's views own their state through `@State`/`@Observable`, which overlaps with the presenter's job. UIKit also gives full control over diffable data sources, `reconfigureItems` for the smooth "Read more" expansion, and `contentUnavailableConfiguration` for loading, empty, and error states. **Trade-off:** more code per screen than SwiftUI.

### Stateless interactor, `Paginator` in the presenter
Interactors are plain `Sendable` classes with only a `let repository`, so it's safe to call them from any task and easy to test with a fake repository. Pagination state (next page, total pages, de-duplicating IDs, `isLoading`) lives in a small `Paginator` value type owned by the `@MainActor` presenter. That makes it the only mutable state, and it sits on one actor. Presenters also keep a `generation` counter so that a slow response from before a pull-to-refresh is dropped instead of mixing old and new pages. **Trade-off:** MovieList and ReviewList presenters repeat a similar loading skeleton. `Paginator` and `ListPhase` are shared, the rest is copied on purpose to keep each presenter easy to read.

### Typed throws
Every async layer uses `throws(AppError)`. Errors from Alamofire, decoding, and HTTP status codes are mapped to `AppError` once, in `APIClient`. Presenters can then switch on a closed set of cases (`notFound`, `missingToken`, `cancelled`, …) and read `userMessage` and `isRetryable` without `as?` casts. **Trade-off:** each layer boundary needs a mapping step, and `Task` closures still catch `any Error`, so presenters wrap the error with `AppError(error)`.

### `append_to_response`
The detail screen needs the movie, its videos, and its reviews. `GET /movie/{id}?append_to_response=videos,reviews` returns all three in one request instead of three. The screen loads in one round-trip and can only fully succeed or fully fail, never half-render. **Trade-off:** the response only includes the first page of reviews, which is fine for a two-review preview. The full list on `ReviewList` uses `/movie/{id}/reviews` with pagination.

### Hard-coded image base URL
`AppConfig` uses `https://image.tmdb.org/t/p` directly instead of reading it from `/configuration`. That URL has been stable for years, and fetching it at launch would add a blocking request plus a failure state before any poster can load. Size names (`w342`, `w500`, `w780`, `w185`) live in the `ImageSize` enum. **Trade-off:** if TMDB ever moves its image CDN, the app needs an update.

### Four libraries, each kept in one place

| Library | Why | Where it's imported |
|---|---|---|
| **Alamofire** | Request building, parameter encoding, status validation, and cancellation, without writing that plumbing again. | `Core/Networking` only (`APIClient`, `Endpoint`, `TMDBEndpoint`). |
| **Kingfisher** | Image downloading with memory and disk cache, cell-reuse cancellation, and downsampling. | `Core/ImageLoading/UIImageView+Remote.swift` only. The app calls `setRemoteImage` and `cancelRemoteImage`. |
| **SnapKit** | Short, readable Auto Layout for code-only UI. | View layer only (view controllers, cells, and views in `Modules/` and `Core/UI`). Never in presenters, interactors, or data. |
| **YouTubePlayerKit** | Plays YouTube trailers in the app through the official IFrame API. AVPlayer can't stream YouTube. | `Modules/TrailerPlayer/TrailerPlayerViewController.swift` only. |

**The rule:** a library may only be imported inside the one layer, and wherever possible the one file, that wraps it. Replacing Kingfisher or YouTubePlayerKit means changing a single file. Replacing Alamofire stays inside `Core/Networking`. SnapKit is the exception that spans every view file, because layout code is spread across views by nature.

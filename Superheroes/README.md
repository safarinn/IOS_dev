# Superheroes

**Student:** Nurali Muratov
**Course:** iOS Mobile Development, Lab after Module 11 (Networking with URLSession)

A two-screen UIKit app. It loads all 563 heroes from the
[Superhero API](https://akabab.github.io/superhero-api/) in one request, lists them in a table view and
opens a designed detail page on tap.

- UI: Storyboard (`Main.storyboard`). Networking and models are in Swift files.
- Networking: `URLSession.shared.dataTask` with a completion handler, `Codable` models.
- Libraries: none.

## Screenshots

| List | Detail: Black Canary | Detail: Bird-Brain (messy data) |
|---|---|---|
| ![List](screenshots/list.png) | ![Black Canary](screenshots/detail-black-canary.png) | ![Bird-Brain](screenshots/detail-bird-brain.png) |

## How it works

```
HeroesViewController ──► HeroService ──► URLSession.shared.dataTask ──► all.json
        ▲                                         │ (background thread)
        │                                         ▼
  reloadData()  ◄── DispatchQueue.main.async ◄── JSONDecoder → [Hero]
```

1. `HeroesViewController.viewDidLoad` starts the spinner and calls `service.fetchHeroes`.
2. `HeroService` runs a data task. Its completion runs on a **background thread**. It checks the error,
   the status code (200–299) and the data, then decodes `[Hero]` with `JSONDecoder`.
3. The result comes back as `Result<[Hero], Error>`. The view controller switches to the **main thread**
   with `DispatchQueue.main.async`, because UIKit is not thread-safe and may only be used from main.
4. On success the table reloads. On failure an alert with **Retry** appears.
5. Tapping a row runs the `showDetail` segue. `prepare(for:sender:)` passes the selected `Hero`
   to the detail page, so nothing is downloaded a second time.
6. The detail page downloads only the image (`images.lg`) with URLSession and shows it with
   `UIImage(data:)`. A placeholder symbol is shown until it arrives.

## Files

| File | What it does |
|---|---|
| `Hero.swift` | Codable models, the `clean()` helper for messy values, `Gender` and `Alignment` enums |
| `HeroService.swift` | `HeroServicing` protocol, real `HeroService`, `MockHeroService` for offline work |
| `HeroesViewController.swift` | List screen: loading, error alert with Retry, data source, segue |
| `HeroCell.swift` | Cell with the name and a gender badge, press-down animation |
| `HeroDetailViewController.swift` | Detail page: header, image loading, three tabs |
| `DetailComponents.swift` | Reusable rows and tiles placed into the detail page's stack view |
| `Main.storyboard` | Navigation controller, list screen, cell prototype, detail screen layout |

## List and cell

- `UITableView` inside a `UINavigationController` with the large title **Heroes**.
- `UIActivityIndicatorView` while `all.json` loads. A refresh button reloads it.
- The cell shows **only the name and the gender**. Gender is an SF Symbol in a coloured circle:
  blue `figure.stand` for Male, pink `figure.stand.dress` for Female, grey `questionmark` for `"-"`.
- **Interactive:** when touched, the card shrinks to 96 % with a spring and its colour darkens
  (`setHighlighted(_:animated:)`).
- `configure(with:)` sets every value on every call, so fast scrolling never shows a wrong name or icon.

## Detail page: properties and how each one is shown

Required: the hero's **image** (`lg`, rounded, with a dark gradient) and the **name** (large rounded font on the image).
The page has 19 properties from 5 groups. A segmented control switches between three tabs with a fade animation.

| # | Property | Group | How it is shown |
|---|---|---|---|
| 1 | Intelligence | powerstats | Blue animated bar with value; tap to expand a description |
| 2 | Strength | powerstats | Red animated bar; tap to expand |
| 3 | Speed | powerstats | Orange animated bar; tap to expand |
| 4 | Durability | powerstats | Green animated bar; tap to expand |
| 5 | Power | powerstats | Purple animated bar; tap to expand |
| 6 | Combat | powerstats | Indigo animated bar; tap to expand |
| 7 | Gender | appearance | Tile with the gender symbol in its colour |
| 8 | Race | appearance | Tile |
| 9 | Height | appearance | Tile, metric value (`203 cm`) |
| 10 | Weight | appearance | Tile, metric value (`441 kg`) |
| 11 | Eye colour | appearance | Tile with a coloured dot |
| 12 | Hair colour | appearance | Tile with a coloured dot |
| 13 | Full name | biography | Subtitle on the image and a row in Biography |
| 14 | Alignment | biography | Coloured chip: Hero (green), Villain (red), Neutral (orange) |
| 15 | Publisher | biography | Grey chip under the image and a row in Biography |
| 16 | Place of birth | biography | Row with a map-pin icon |
| 17 | First appearance | biography | Row with a book icon |
| 18 | Occupation | work | Row with a briefcase icon |
| 19 | Base | work | Row with a house icon |

Also: an **Overall power** card shows the average of the six powerstats.
Bars grow with a spring animation each time the Powerstats tab opens; changing tabs gives haptic feedback.
All colours are system colours, so the page works in light and dark mode. The layout uses Auto Layout and
stack views, so it adapts to every iPhone width.

## Messy data

Real data contains `"-"`, `null`, `""`, `"0 cm"` and `"0 kg"`.

- Every field that can be `null` is an Optional in the model, so decoding never fails.
- `clean(_:)` turns all empty values into `nil`; the UI then shows **Unknown** in a lighter colour.
- Unknown gender and alignment have their own grey style.
- Powerstat bars are clamped to 0–100, because some heroes have values above 100.

## Running

Open `Superheroes.xcodeproj` in Xcode 26 and run on any iPhone simulator.
To work without the internet, change `HeroService()` to `MockHeroService()` in `HeroesViewController`.

//
//  HeroService.swift
//  Superheroes
//
//  All networking lives here, not in the view controllers.
//

import Foundation

/// The contract the list screen depends on. Real and mock services both follow it.
protocol HeroServicing {
    func fetchHeroes(completion: @escaping (Result<[Hero], Error>) -> Void)
}

final class HeroService: HeroServicing {

    private let allHeroesURL = URL(string: "https://cdn.jsdelivr.net/gh/akabab/superhero-api@0.3.0/api/all.json")!

    func fetchHeroes(completion: @escaping (Result<[Hero], Error>) -> Void) {
        let task = URLSession.shared.dataTask(with: allHeroesURL) { data, response, error in
            // This closure runs later, on a background thread.

            // 1. Did the request reach the server at all?
            if let error {
                completion(.failure(error))
                return
            }

            // 2. Did the server answer with 2xx? A 404 is NOT an error for URLSession.
            guard let http = response as? HTTPURLResponse,
                  (200..<300).contains(http.statusCode) else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }

            // 3. Is there a body to decode?
            guard let data else {
                completion(.failure(URLError(.zeroByteResource)))
                return
            }

            // The root of all.json is an array, so we decode [Hero].
            do {
                let heroes = try JSONDecoder().decode([Hero].self, from: data)
                completion(.success(heroes))
            } catch {
                print(error) // the full error says which key and which hero failed
                completion(.failure(error))
            }
        }
        task.resume() // every task starts suspended
    }
}

/// Fake service for working without the network:
/// in HeroesViewController change `HeroService()` to `MockHeroService()`.
final class MockHeroService: HeroServicing {

    func fetchHeroes(completion: @escaping (Result<[Hero], Error>) -> Void) {
        let base = "https://cdn.jsdelivr.net/gh/akabab/superhero-api@0.3.0/api/images"
        let heroes = [
            Hero(id: 1, name: "A-Bomb",
                 powerstats: PowerStats(intelligence: 38, strength: 100, speed: 17, durability: 80, power: 24, combat: 64),
                 appearance: Appearance(gender: "Male", race: "Human", height: ["6'8", "203 cm"],
                                        weight: ["980 lb", "441 kg"], eyeColor: "Yellow", hairColor: "No Hair"),
                 biography: Biography(fullName: "Richard Milhouse Jones", placeOfBirth: "Scarsdale, Arizona",
                                      firstAppearance: "Hulk Vol 2 #2 (April, 2008)", publisher: "Marvel Comics",
                                      alignment: "good"),
                 work: Work(occupation: "Musician, adventurer, author", base: "-"),
                 images: HeroImages(md: "\(base)/md/1-a-bomb.jpg", lg: "\(base)/lg/1-a-bomb.jpg")),
            // A deliberately messy hero: "-", null and "0 cm" must show as "Unknown".
            Hero(id: 88, name: "Bird-Brain",
                 powerstats: PowerStats(intelligence: 50, strength: 10, speed: 23, durability: 28, power: 25, combat: 50),
                 appearance: Appearance(gender: "-", race: nil, height: ["-", "0 cm"],
                                        weight: ["- lb", "0 kg"], eyeColor: "-", hairColor: "-"),
                 biography: Biography(fullName: "", placeOfBirth: "-", firstAppearance: "-",
                                      publisher: nil, alignment: "-"),
                 work: Work(occupation: "-", base: "-"),
                 images: HeroImages(md: "\(base)/md/88-bird-brain.jpg", lg: "\(base)/lg/88-bird-brain.jpg"))
        ]
        completion(.success(heroes))
    }
}

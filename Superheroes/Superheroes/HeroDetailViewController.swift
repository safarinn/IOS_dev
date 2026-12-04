//
//  HeroDetailViewController.swift
//  Superheroes
//
//  Detail page. Receives the hero from the list (no second download),
//  loads the large image with URLSession, and shows three tabs:
//  Powerstats, Appearance and Biography.
//

import UIKit

final class HeroDetailViewController: UIViewController {

    /// Set by HeroesViewController in prepare(for:sender:).
    var hero: Hero!

    @IBOutlet private weak var heroImageView: UIImageView!
    @IBOutlet private weak var gradientView: UIView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var fullNameLabel: UILabel!
    @IBOutlet private weak var alignmentLabel: PaddedLabel!
    @IBOutlet private weak var publisherLabel: PaddedLabel!
    @IBOutlet private weak var segmentedControl: UISegmentedControl!
    @IBOutlet private weak var sectionStack: UIStackView!

    private let gradientLayer = CAGradientLayer()
    private var imageTask: URLSessionDataTask?
    private var statRows: [StatRowView] = []
    private var didAnimateStats = false

    override func viewDidLoad() {
        super.viewDidLoad()
        setUpHeader()
        showSection(segmentedControl.selectedSegmentIndex, animated: false)
        loadImage()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = gradientView.bounds
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Bars grow once the page is on screen, so the user sees the animation.
        if !didAnimateStats {
            didAnimateStats = true
            animateStats()
        }
    }

    deinit {
        imageTask?.cancel()
    }

    // MARK: - Header

    private func setUpHeader() {
        heroImageView.layer.cornerRadius = 24
        heroImageView.layer.cornerCurve = .continuous

        // Dark fade at the bottom of the image so white text is readable on any picture.
        gradientLayer.colors = [UIColor.black.withAlphaComponent(0).cgColor,
                                UIColor.black.withAlphaComponent(0.75).cgColor]
        gradientView.layer.insertSublayer(gradientLayer, at: 0)
        gradientView.layer.cornerRadius = 24
        gradientView.layer.cornerCurve = .continuous
        gradientView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        gradientView.clipsToBounds = true

        nameLabel.text = hero.name
        nameLabel.font = UIFont.systemFont(ofSize: 34, weight: .heavy).rounded

        if let fullName = clean(hero.biography.fullName), fullName != hero.name {
            fullNameLabel.text = fullName
        } else {
            fullNameLabel.isHidden = true
        }

        let alignment = hero.alignment
        alignmentLabel.text = alignment.title
        alignmentLabel.textColor = alignment.color
        alignmentLabel.backgroundColor = alignment.color.withAlphaComponent(0.15)

        publisherLabel.text = clean(hero.biography.publisher) ?? "Unknown publisher"
        publisherLabel.textColor = .secondaryLabel
        publisherLabel.backgroundColor = .tertiarySystemFill

        showPlaceholder()
    }

    // MARK: - Image

    private func showPlaceholder() {
        heroImageView.contentMode = .center
        heroImageView.tintColor = .tertiaryLabel
        heroImageView.image = UIImage(systemName: "person.crop.rectangle",
                                      withConfiguration: UIImage.SymbolConfiguration(pointSize: 64, weight: .light))
    }

    private func loadImage() {
        guard let url = hero.imageURL else { return } // keep the placeholder

        imageTask = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            // Background thread: turning bytes into an image is fine here.
            guard let data, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                guard let self else { return }
                UIView.transition(with: self.heroImageView, duration: 0.35, options: .transitionCrossDissolve) {
                    self.heroImageView.contentMode = .scaleAspectFill
                    self.heroImageView.image = image
                }
            }
        }
        imageTask?.resume()
    }

    // MARK: - Sections

    @IBAction private func segmentChanged(_ sender: UISegmentedControl) {
        UISelectionFeedbackGenerator().selectionChanged()
        showSection(sender.selectedSegmentIndex, animated: true)
    }

    private func showSection(_ index: Int, animated: Bool) {
        sectionStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        statRows = []

        switch index {
        case 0: buildPowerstats()
        case 1: buildAppearance()
        default: buildBiography()
        }

        guard animated else { return }
        sectionStack.alpha = 0
        sectionStack.transform = CGAffineTransform(translationX: 0, y: 12)
        UIView.animate(withDuration: 0.3) {
            self.sectionStack.alpha = 1
            self.sectionStack.transform = .identity
        }
        if index == 0 { animateStats() }
    }

    private func animateStats() {
        view.layoutIfNeeded() // give the new rows their real width before the bars grow
        for (i, row) in statRows.enumerated() {
            row.animateFill(delay: 0.05 * Double(i))
        }
    }

    // 6 properties from "powerstats"
    private func buildPowerstats() {
        let s = hero.powerstats
        sectionStack.addArrangedSubview(OverallScoreView(stats: s))

        let rows = [
            StatRowView(title: "Intelligence", symbol: "brain.head.profile", value: s.intelligence, color: .systemBlue,
                        detail: "How well the hero thinks, plans and learns."),
            StatRowView(title: "Strength", symbol: "dumbbell.fill", value: s.strength, color: .systemRed,
                        detail: "Raw physical power: lifting, hitting, breaking."),
            StatRowView(title: "Speed", symbol: "bolt.fill", value: s.speed, color: .systemOrange,
                        detail: "How fast the hero moves and reacts."),
            StatRowView(title: "Durability", symbol: "shield.fill", value: s.durability, color: .systemGreen,
                        detail: "How much damage the hero can take."),
            StatRowView(title: "Power", symbol: "sparkles", value: s.power, color: .systemPurple,
                        detail: "Strength of special abilities and superpowers."),
            StatRowView(title: "Combat", symbol: "scope", value: s.combat, color: .systemIndigo,
                        detail: "Fighting skill and battle experience.")
        ]
        rows.forEach { sectionStack.addArrangedSubview($0) }
        statRows = rows
    }

    // 6 properties from "appearance", shown as a two-column grid
    private func buildAppearance() {
        let a = hero.appearance
        let gender = hero.gender
        let tiles = [
            InfoTileView(title: "Gender", symbol: gender.symbolName,
                         value: gender == .unknown ? nil : gender.title, color: gender.color),
            InfoTileView(title: "Race", symbol: "person.2.fill", value: clean(a.race), color: .systemTeal),
            InfoTileView(title: "Height", symbol: "ruler.fill", value: hero.height, color: .systemOrange),
            InfoTileView(title: "Weight", symbol: "scalemass.fill", value: hero.weight, color: .systemBrown),
            InfoTileView(title: "Eyes", symbol: "eye.fill", value: clean(a.eyeColor), color: .systemBlue,
                         dotColor: UIColor.named(a.eyeColor)),
            InfoTileView(title: "Hair", symbol: "comb.fill", value: clean(a.hairColor), color: .systemPink,
                         dotColor: UIColor.named(a.hairColor))
        ]

        // Pairs of tiles in horizontal stacks = a grid that adapts to any iPhone width.
        stride(from: 0, to: tiles.count, by: 2).forEach { i in
            let pair = UIStackView(arrangedSubviews: Array(tiles[i..<min(i + 2, tiles.count)]))
            pair.distribution = .fillEqually
            pair.alignment = .fill
            pair.spacing = 12
            sectionStack.addArrangedSubview(pair)
        }
    }

    // 6 properties from "biography" and "work"
    private func buildBiography() {
        let b = hero.biography
        let rows = [
            InfoRowView(title: "Full name", symbol: "person.text.rectangle.fill",
                        value: clean(b.fullName), color: .systemBlue),
            InfoRowView(title: "Publisher", symbol: "books.vertical.fill",
                        value: clean(b.publisher), color: .systemPurple),
            InfoRowView(title: "Place of birth", symbol: "mappin.and.ellipse",
                        value: clean(b.placeOfBirth), color: .systemRed),
            InfoRowView(title: "First appearance", symbol: "book.fill",
                        value: clean(b.firstAppearance), color: .systemOrange),
            InfoRowView(title: "Occupation", symbol: "briefcase.fill",
                        value: clean(hero.work.occupation), color: .systemBrown),
            InfoRowView(title: "Base", symbol: "house.fill",
                        value: clean(hero.work.base), color: .systemGreen)
        ]
        rows.forEach { sectionStack.addArrangedSubview($0) }
    }
}

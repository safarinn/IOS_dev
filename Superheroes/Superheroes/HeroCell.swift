//
//  HeroCell.swift
//  Superheroes
//
//  Shows only the name and the gender (as a coloured SF Symbol, not text).
//  Reacts to touch with a press-down scale and a colour change.
//

import UIKit

final class HeroCell: UITableViewCell {

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var genderBadge: UIView!
    @IBOutlet private weak var genderImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        cardView.layer.cornerRadius = 16
        cardView.layer.cornerCurve = .continuous
        genderBadge.layer.cornerRadius = 20
    }

    /// Sets EVERY visible value each time, so a reused cell never keeps
    /// the name or gender of the row it showed before.
    func configure(with hero: Hero) {
        let gender = hero.gender
        nameLabel.text = hero.name
        genderImageView.image = UIImage(systemName: gender.symbolName)
        genderImageView.tintColor = gender.color
        genderBadge.backgroundColor = gender.color.withAlphaComponent(0.15)

        // VoiceOver still hears the gender, even though it is shown as an icon.
        accessibilityLabel = "\(hero.name), \(gender.title)"
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        cardView.transform = .identity
        cardView.backgroundColor = .secondarySystemGroupedBackground
    }

    // MARK: - Touch feedback

    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        super.setHighlighted(highlighted, animated: animated)
        UIView.animate(withDuration: highlighted ? 0.15 : 0.35,
                       delay: 0,
                       usingSpringWithDamping: 0.6,
                       initialSpringVelocity: 0,
                       options: [.allowUserInteraction, .beginFromCurrentState]) {
            self.cardView.transform = highlighted ? CGAffineTransform(scaleX: 0.96, y: 0.96) : .identity
            self.cardView.backgroundColor = highlighted ? .systemGray5 : .secondarySystemGroupedBackground
        }
    }
}

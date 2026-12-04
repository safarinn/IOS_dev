//
//  DetailComponents.swift
//  Superheroes
//
//  Small reusable views for the detail page. The screen layout itself is in
//  Main.storyboard; these views are the repeated rows placed into its stack view.
//

import UIKit

// MARK: - PaddedLabel (chips under the image)

/// A label with inner padding and rounded corners. Used in the storyboard.
final class PaddedLabel: UILabel {
    var insets = UIEdgeInsets(top: 6, left: 12, bottom: 6, right: 12)

    override func awakeFromNib() {
        super.awakeFromNib()
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        layer.masksToBounds = true
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right,
                      height: size.height + insets.top + insets.bottom)
    }
}

// MARK: - Card base

/// Rounded card with the grouped background colour. Works in light and dark mode.
class CardView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
    }

    required init?(coder: NSCoder) { fatalError("Created in code only") }

    /// Rounded square with a tinted SF Symbol inside.
    static func iconView(symbol: String, color: UIColor, size: CGFloat = 34) -> UIView {
        let box = UIView()
        box.backgroundColor = color.withAlphaComponent(0.15)
        box.layer.cornerRadius = size * 0.3
        box.layer.cornerCurve = .continuous
        box.translatesAutoresizingMaskIntoConstraints = false

        let image = UIImageView(image: UIImage(systemName: symbol))
        image.tintColor = color
        image.contentMode = .scaleAspectFit
        image.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: size * 0.45, weight: .semibold)
        image.translatesAutoresizingMaskIntoConstraints = false
        box.addSubview(image)

        NSLayoutConstraint.activate([
            box.widthAnchor.constraint(equalToConstant: size),
            box.heightAnchor.constraint(equalToConstant: size),
            image.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            image.centerYAnchor.constraint(equalTo: box.centerYAnchor)
        ])
        return box
    }
}

// MARK: - Overall score card

final class OverallScoreView: CardView {

    init(stats: PowerStats) {
        super.init(frame: .zero)
        let values = [stats.intelligence, stats.strength, stats.speed, stats.durability, stats.power, stats.combat]
        let average = values.reduce(0, +) / values.count

        let title = UILabel()
        title.text = "OVERALL POWER"
        title.font = .systemFont(ofSize: 13, weight: .semibold)
        title.textColor = .secondaryLabel

        let subtitle = UILabel()
        subtitle.text = "Average of six powerstats"
        subtitle.font = .preferredFont(forTextStyle: .footnote)
        subtitle.textColor = .tertiaryLabel

        let score = UILabel()
        score.text = "\(average)"
        score.font = .systemFont(ofSize: 44, weight: .heavy).rounded
        score.textColor = .tintColor

        let outOf = UILabel()
        outOf.text = "/ 100"
        outOf.font = .systemFont(ofSize: 17, weight: .semibold)
        outOf.textColor = .tertiaryLabel

        let textStack = UIStackView(arrangedSubviews: [title, subtitle])
        textStack.axis = .vertical
        textStack.spacing = 4

        let scoreStack = UIStackView(arrangedSubviews: [score, outOf])
        scoreStack.alignment = .lastBaseline
        scoreStack.spacing = 4

        let row = UIStackView(arrangedSubviews: [textStack, UIView(), scoreStack])
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        ])
    }

    required init?(coder: NSCoder) { fatalError("Created in code only") }
}

// MARK: - Stat row (animated bar, tap to expand)

final class StatRowView: CardView {

    private let value: Int
    private let track = UIView()
    private let fill = UIView()
    private let detailLabel = UILabel()
    private let chevron = UIImageView(image: UIImage(systemName: "chevron.down"))
    private var fillWidth: NSLayoutConstraint!

    init(title: String, symbol: String, value: Int, color: UIColor, detail: String) {
        self.value = value
        super.init(frame: .zero)

        let icon = CardView.iconView(symbol: symbol, color: color)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .headline)

        let valueLabel = UILabel()
        valueLabel.text = "\(value)"
        valueLabel.font = .monospacedDigitSystemFont(ofSize: 17, weight: .bold)
        valueLabel.textColor = color

        chevron.tintColor = .tertiaryLabel
        chevron.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)

        let header = UIStackView(arrangedSubviews: [titleLabel, UIView(), valueLabel, chevron])
        header.spacing = 8
        header.alignment = .center

        track.backgroundColor = .tertiarySystemFill
        track.layer.cornerRadius = 4
        fill.backgroundColor = color
        fill.layer.cornerRadius = 4
        fill.translatesAutoresizingMaskIntoConstraints = false
        track.addSubview(fill)

        detailLabel.text = detail
        detailLabel.font = .preferredFont(forTextStyle: .subheadline)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0
        detailLabel.isHidden = true
        detailLabel.alpha = 0

        let textColumn = UIStackView(arrangedSubviews: [header, track, detailLabel])
        textColumn.axis = .vertical
        textColumn.spacing = 8

        let row = UIStackView(arrangedSubviews: [icon, textColumn])
        row.spacing = 12
        row.alignment = .top
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)

        // Bar starts empty; animateFill() grows it to value / 100.
        fillWidth = fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: 0)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14),
            track.heightAnchor.constraint(equalToConstant: 8),
            fill.leadingAnchor.constraint(equalTo: track.leadingAnchor),
            fill.topAnchor.constraint(equalTo: track.topAnchor),
            fill.bottomAnchor.constraint(equalTo: track.bottomAnchor),
            fillWidth
        ])

        isAccessibilityElement = true
        accessibilityLabel = "\(title), \(value) out of 100"
        accessibilityTraits = .button
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggleDetail)))
    }

    required init?(coder: NSCoder) { fatalError("Created in code only") }

    func animateFill(delay: TimeInterval) {
        layoutIfNeeded()
        fillWidth.isActive = false
        // Some heroes have values above 100, so clamp to the track.
        let fraction = CGFloat(min(max(value, 0), 100)) / 100
        fillWidth = fill.widthAnchor.constraint(equalTo: track.widthAnchor, multiplier: fraction)
        fillWidth.isActive = true
        UIView.animate(withDuration: 0.9, delay: delay,
                       usingSpringWithDamping: 0.8, initialSpringVelocity: 0,
                       options: [.allowUserInteraction]) {
            self.layoutIfNeeded()
        }
    }

    @objc private func toggleDetail() {
        UISelectionFeedbackGenerator().selectionChanged()
        let opening = detailLabel.isHidden
        UIView.animate(withDuration: 0.3, delay: 0,
                       usingSpringWithDamping: 0.85, initialSpringVelocity: 0) {
            self.detailLabel.isHidden = !opening
            self.detailLabel.alpha = opening ? 1 : 0
            self.chevron.transform = opening ? CGAffineTransform(rotationAngle: .pi) : .identity
            self.window?.layoutIfNeeded() // let the scroll view grow smoothly too
        }
    }
}

// MARK: - Info tile (appearance grid)

final class InfoTileView: CardView {

    init(title: String, symbol: String, value: String?, color: UIColor, dotColor: UIColor? = nil) {
        super.init(frame: .zero)

        let icon = CardView.iconView(symbol: symbol, color: color, size: 30)

        let titleLabel = UILabel()
        titleLabel.text = title.uppercased()
        titleLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = .secondaryLabel

        let valueLabel = UILabel()
        valueLabel.text = value ?? "Unknown"
        valueLabel.font = .preferredFont(forTextStyle: .headline)
        valueLabel.textColor = value == nil ? .tertiaryLabel : .label
        valueLabel.numberOfLines = 2
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.8

        // Optional colour dot, e.g. next to the eye colour.
        let valueRow = UIStackView(arrangedSubviews: [valueLabel])
        valueRow.spacing = 6
        valueRow.alignment = .center
        if let dotColor, value != nil {
            let dot = UIView()
            dot.backgroundColor = dotColor
            dot.layer.cornerRadius = 6
            dot.layer.borderWidth = 1
            dot.layer.borderColor = UIColor.separator.cgColor
            dot.translatesAutoresizingMaskIntoConstraints = false
            dot.widthAnchor.constraint(equalToConstant: 12).isActive = true
            dot.heightAnchor.constraint(equalToConstant: 12).isActive = true
            valueRow.insertArrangedSubview(dot, at: 0)
        }

        let column = UIStackView(arrangedSubviews: [icon, titleLabel, valueRow])
        column.axis = .vertical
        column.spacing = 6
        column.alignment = .leading
        column.setCustomSpacing(12, after: icon)
        column.translatesAutoresizingMaskIntoConstraints = false
        addSubview(column)

        NSLayoutConstraint.activate([
            column.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            column.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -14),
            column.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            column.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14)
        ])

        isAccessibilityElement = true
        accessibilityLabel = "\(title), \(value ?? "Unknown")"
    }

    required init?(coder: NSCoder) { fatalError("Created in code only") }
}

// MARK: - Info row (biography list)

final class InfoRowView: CardView {

    init(title: String, symbol: String, value: String?, color: UIColor) {
        super.init(frame: .zero)

        let icon = CardView.iconView(symbol: symbol, color: color)

        let titleLabel = UILabel()
        titleLabel.text = title.uppercased()
        titleLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = .secondaryLabel

        let valueLabel = UILabel()
        valueLabel.text = value ?? "Unknown"
        valueLabel.font = .preferredFont(forTextStyle: .body)
        valueLabel.textColor = value == nil ? .tertiaryLabel : .label
        valueLabel.numberOfLines = 0

        let column = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        column.axis = .vertical
        column.spacing = 3

        let row = UIStackView(arrangedSubviews: [icon, column])
        row.spacing = 12
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        addSubview(row)

        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            row.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14),
            row.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            row.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -14)
        ])

        isAccessibilityElement = true
        accessibilityLabel = "\(title), \(value ?? "Unknown")"
    }

    required init?(coder: NSCoder) { fatalError("Created in code only") }
}

// MARK: - Helpers

extension UIFont {
    /// The same font with the rounded design (falls back to the original).
    var rounded: UIFont {
        guard let descriptor = fontDescriptor.withDesign(.rounded) else { return self }
        return UIFont(descriptor: descriptor, size: pointSize)
    }
}

extension UIColor {
    /// Best-effort colour for names like "Blue", "brown", "Yellow / Red".
    static func named(_ name: String?) -> UIColor? {
        guard let first = name?.lowercased().components(separatedBy: CharacterSet(charactersIn: " /(")).first else {
            return nil
        }
        switch first {
        case "blue": return .systemBlue
        case "brown", "bown", "hazel": return .brown
        case "green": return .systemGreen
        case "red": return .systemRed
        case "yellow", "gold", "amber": return .systemYellow
        case "black": return .black
        case "white", "silver": return .white
        case "grey", "gray": return .systemGray
        case "purple", "violet", "indigo": return .systemPurple
        case "blond", "blonde", "strawberry": return UIColor(red: 0.93, green: 0.80, blue: 0.50, alpha: 1)
        case "auburn": return UIColor(red: 0.65, green: 0.16, blue: 0.16, alpha: 1)
        case "orange": return .systemOrange
        case "pink": return .systemPink
        default: return nil
        }
    }
}

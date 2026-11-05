//
//  HotelCell.swift
//  Hotels
//
//  Created by Нурали Муратов on 05.11.2026.
//4

import UIKit

class HotelCell: UITableViewCell {
    @IBOutlet weak var cardView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
        cardView.layer.cornerRadius = 16
        cardView.clipsToBounds = true
    }

    @IBOutlet weak var hotelImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    
    @IBOutlet weak var detailsLabel: UILabel!

    @IBOutlet weak var star1: UIImageView!
    @IBOutlet weak var star2: UIImageView!
    @IBOutlet weak var star3: UIImageView!
    @IBOutlet weak var star4: UIImageView!
    @IBOutlet weak var star5: UIImageView!
    
    func configure(with hotel: Hotel) {
            hotelImageView.image = UIImage(named: hotel.imageName)
            nameLabel.text = hotel.name

            detailsLabel.text =
                "\(hotel.country) • \(hotel.pricePerNight) $ / ночь"

            let stars = [star1, star2, star3, star4, star5]

            for (index, star) in stars.enumerated() {
                star?.image = UIImage(
                    systemName: index < hotel.rating
                        ? "star.fill"
                        : "star"
                )
            }
        }
}

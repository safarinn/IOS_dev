//
//  ViewController.swift
//  Hotels
//
//  Created by Нурали Муратов on 05.11.2026.
//

import UIKit

class ViewController: UIViewController, UITableViewDataSource {
    @IBOutlet weak var tableView: UITableView!

    // Демонстрационные цены и оценки для учебного проекта.
    private let hotels: [Hotel] = [
        Hotel(name: "Rixos Aktau", country: "Казахстан", pricePerNight: 190, imageName: "hotel_b7r0", rating: 4),
        Hotel(name: "Rixos Almaty", country: "Казахстан", pricePerNight: 160, imageName: "hotel_b1n9", rating: 5),
        Hotel(name: "Rixos Montaza Alexandria", country: "Египет", pricePerNight: 280, imageName: "hotel_c321", rating: 5),
        Hotel(name: "Rixos Premium Alamein", country: "Египет", pricePerNight: 310, imageName: "hotel_c320", rating: 4),
        Hotel(name: "Rixos Premium Magawish", country: "Египет", pricePerNight: 240, imageName: "hotel_b6f4", rating: 5),
        Hotel(name: "Rixos Premium Magawish Bay View", country: "Египет", pricePerNight: 330, imageName: "hotel_c592", rating: 5),
        Hotel(name: "Rixos Premium Seagate", country: "Египет", pricePerNight: 220, imageName: "hotel_b1j8", rating: 4),
        Hotel(name: "Rixos Radamis Sharm", country: "Египет", pricePerNight: 290, imageName: "hotel_c158", rating: 5),
        Hotel(name: "Rixos Sharm El Sheikh", country: "Египет", pricePerNight: 260, imageName: "hotel_b1j0", rating: 5),
        Hotel(name: "Rixos Gulf Doha", country: "Катар", pricePerNight: 210, imageName: "hotel_b9l0", rating: 4),
        Hotel(name: "Rixos Premium Qetaifan Island", country: "Катар", pricePerNight: 380, imageName: "hotel_b752", rating: 5),
        Hotel(name: "Rixos Abu Dhabi Marina", country: "ОАЭ", pricePerNight: 320, imageName: "hotel_b801", rating: 5),
        Hotel(name: "Rixos Al Mairid Resort", country: "ОАЭ", pricePerNight: 350, imageName: "hotel_c337", rating: 4),
        Hotel(name: "Rixos Bab Al Bahr", country: "ОАЭ", pricePerNight: 270, imageName: "hotel_b1j1", rating: 5),
        Hotel(name: "Rixos Premium Dubai Jbr", country: "ОАЭ", pricePerNight: 230, imageName: "hotel_b0k0", rating: 5),
        Hotel(name: "Rixos Premium Saadiyat Island Abu Dhabi", country: "ОАЭ", pricePerNight: 300, imageName: "hotel_b399", rating: 4),
        Hotel(name: "Rixos The Palm Dubai Hotel", country: "ОАЭ", pricePerNight: 340, imageName: "hotel_b1i2", rating: 5),
        Hotel(name: "Rixos Murjana", country: "Саудовская Аравия", pricePerNight: 250, imageName: "hotel_c0t2", rating: 5),
        Hotel(name: "Rixos Obhur Resort", country: "Саудовская Аравия", pricePerNight: 400, imageName: "hotel_b9s8", rating: 4),
        Hotel(name: "Rixos Premium Dubrovnik", country: "Хорватия", pricePerNight: 280, imageName: "hotel_b1h9", rating: 5)
    ]

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "Rixos · 20 отелей"
    }

    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        "Цены за ночь в USD и оценки — учебные примеры, не предложение бронирования. Фото: Accor / Rixos."
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
    }

    func tableView(
        _ tableView: UITableView,
        numberOfRowsInSection section: Int
    ) -> Int {
        hotels.count
    }

    func tableView(
        _ tableView: UITableView,
        cellForRowAt indexPath: IndexPath
    ) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: "HotelCell",
            for: indexPath
        ) as! HotelCell

        cell.configure(with: hotels[indexPath.row])
        return cell
    }
}

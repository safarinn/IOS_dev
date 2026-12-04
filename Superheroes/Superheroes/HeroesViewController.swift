//
//  HeroesViewController.swift
//  Superheroes
//
//  List screen: loads all.json once, shows a spinner while loading,
//  an alert with Retry on failure, and pushes the detail page on tap.
//

import UIKit

final class HeroesViewController: UIViewController {

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var spinner: UIActivityIndicatorView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var reloadButton: UIBarButtonItem!

    /// The screen depends on the protocol, not on a concrete class.
    private let service: HeroServicing = HeroService()
    private var heroes: [Hero] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        loadHeroes()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Coming back from the detail page: remove the selection.
        if let selected = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selected, animated: animated)
        }
    }

    @IBAction private func reloadTapped(_ sender: UIBarButtonItem) {
        loadHeroes()
    }

    // MARK: - Loading

    private func loadHeroes() {
        // State: loading
        statusLabel.isHidden = true
        reloadButton.isEnabled = false
        spinner.startAnimating()

        service.fetchHeroes { [weak self] result in
            // We are on a background thread here. UIKit only on main:
            DispatchQueue.main.async {
                guard let self else { return } // the screen may be gone already

                self.spinner.stopAnimating()
                self.reloadButton.isEnabled = true

                switch result {
                case .success(let heroes):
                    // State: loaded (or empty)
                    self.heroes = heroes
                    self.tableView.reloadData()
                    self.showStatus(heroes.isEmpty ? "No heroes yet" : nil)
                case .failure(let error):
                    // State: error
                    self.showStatus(self.heroes.isEmpty ? "Couldn't load heroes.\nTap ↻ to try again." : nil)
                    self.showError(error)
                }
            }
        }
    }

    private func showStatus(_ text: String?) {
        statusLabel.text = text
        statusLabel.isHidden = (text == nil)
    }

    private func showError(_ error: Error) {
        let alert = UIAlertController(title: "Couldn't load heroes",
                                      message: error.localizedDescription,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.loadHeroes()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showDetail",
              let detail = segue.destination as? HeroDetailViewController,
              let indexPath = tableView.indexPathForSelectedRow else { return }
        // Pass the hero we already have. No second download.
        detail.hero = heroes[indexPath.row]
    }
}

// MARK: - UITableViewDataSource

extension HeroesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        heroes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HeroCell", for: indexPath) as! HeroCell
        cell.configure(with: heroes[indexPath.row])
        return cell
    }
}

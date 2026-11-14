import UIKit

class DetailViewController: UIViewController {
    var item: FavoriteItem!
    
    @IBOutlet weak var playerImage: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet var ratingImageViews: [UIImageView]!
    
    override func viewDidLoad(){
        super.viewDidLoad()
        
        guard let item = item
        else{
            return
        }
        
        navigationItem.title = item.title
        
        playerImage.image = UIImage(named: item.imageName)
        titleLabel.text = item.title
        subtitleLabel.text = item.subtitle
        descriptionLabel.text = item.description
        
        for imageView in ratingImageViews {
            let symbolName = imageView.tag < item.rating ? "star.fill" : "star"
        
            imageView.image = UIImage(systemName: symbolName)
        }
    }
}

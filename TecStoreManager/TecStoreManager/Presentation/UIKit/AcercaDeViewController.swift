import UIKit

public final class AcercaDeViewController: UIViewController {
    
    @IBOutlet public weak var appTitleLabel: UILabel!
    @IBOutlet public weak var courseLabel: UILabel!
    @IBOutlet public weak var teacherLabel: UILabel!
    @IBOutlet public weak var studentLabel: UILabel!
    @IBOutlet public weak var containerView: UIView!
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    private func setupUI() {
        self.title = "Acerca De"
        view.backgroundColor = AppTheme.background
        
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 16
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.05
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 6
        
        appTitleLabel.textColor = AppTheme.primary
        appTitleLabel.font = UIFont.boldSystemFont(ofSize: 22)
        
        courseLabel.textColor = AppTheme.text
        teacherLabel.textColor = .secondaryLabel
        studentLabel.textColor = .secondaryLabel
    }
}

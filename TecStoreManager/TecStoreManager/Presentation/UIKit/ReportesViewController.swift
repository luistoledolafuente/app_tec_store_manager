import UIKit
import SwiftUI

public final class ReportesViewController: UIViewController {
    
    @IBOutlet public weak var containerView: UIView!
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Reportes y Estadísticas"
        embedReportes()
    }
    
    private func embedReportes() {
        let viewModel = ReportesViewModel()
        let reportesView = ReportesView(viewModel: viewModel)
        self.embedSwiftUIView(reportesView, in: containerView)
    }
}

//
//  DetailVC.swift
//  Based on Book
//
//  Created by Boo Boong on 3/12/2569 BE.
//

import UIKit

class DetailVC: UIViewController {

    @IBOutlet weak var bgImageView: UIImageView!
    @IBOutlet weak var coverImageView: UIImageView!
    
    @IBOutlet weak var bookmarkButtonOutlet: UIButton!
    @IBAction func bookmarkButton(_ sender: Any) {
    }
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var creatorButtonOutlet: UIButton!
    @IBAction func creatorButton(_ sender: Any) {
    }
    
    @IBOutlet weak var yearShow: UIButton!
    @IBOutlet weak var ratingShow: UIButton!
    @IBOutlet weak var durationShow: UIButton!
    
    @IBOutlet weak var ageGenraLabel: UILabel!
    
    @IBOutlet weak var synopsisLabel: UILabel!
    @IBAction func playButton(_ sender: Any) {
    }
    
    @IBOutlet weak var streamingStackView: UIStackView!
    @IBOutlet weak var streamingImage1: UIImageView!
    @IBOutlet weak var streamingImage2: UIImageView!
    @IBOutlet weak var streamingImage3: UIImageView!
    @IBOutlet weak var streamingImage4: UIImageView!
    
    
    @IBOutlet weak var publisherStackView: UIStackView!
    @IBOutlet weak var publisherLabel: UILabel!
    
    
    @IBOutlet weak var directorStackView: UIStackView!
    @IBOutlet weak var directorLabel: UILabel!
    
    @IBOutlet weak var authorLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}

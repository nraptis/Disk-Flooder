//
//  ViewController.swift
//  DiskFlooder
//
//  Created by Nick on 9/19/25.
//

import Cocoa

class ViewController: NSViewController {
    
    @IBOutlet weak var textFieldFilePath: NSTextField!
    @IBOutlet weak var labelOutput: NSTextField!
    @IBOutlet weak var activityIndicator: NSProgressIndicator!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        activityIndicator.isHidden = true
        activityIndicator.controlSize = .large
        activityIndicator.isDisplayedWhenStopped = false
        
        textFieldFilePath.stringValue = "/Volumes/YourDrive/Flood"
    }
    
    @IBAction func execute(_ sender: Any) {
        let rootDirectory = textFieldFilePath.stringValue
        activityIndicator.isHidden = false
        activityIndicator.startAnimation(nil)
        Task {
            let flooder = Flooder()
            await flooder.go(rootDirectory: rootDirectory, depth: 3) { megabytes in
                self.labelOutput.stringValue = "\(megabytes) MB"
            } completionBlock: { success in
                self.activityIndicator.stopAnimation(nil)
            }
        }
    }
}


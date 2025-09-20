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
        
        textFieldFilePath.stringValue = ""
    }
    
    @IBAction func execute(_ sender: Any) {
        let rootDirectory = textFieldFilePath.stringValue
        activityIndicator.isHidden = false
        activityIndicator.startAnimation(nil)
        Task {
            let flooder = Flooder()
            await flooder.go(rootDirectory: rootDirectory, depth: 3) { megabytes in
                
                let megabytes = Double(megabytes)
                if megabytes > 880 {
                    let gigabytes = megabytes / 1000.0
                    self.labelOutput.stringValue = String(format: "Wrote %.2f GB", gigabytes)
                } else {
                    self.labelOutput.stringValue = String(format: "Wrote %.2f MB", megabytes)
                }
            } completionBlock: { success in
                self.activityIndicator.stopAnimation(nil)
            }
        }
    }
}


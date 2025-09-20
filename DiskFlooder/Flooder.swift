//
//  Flooder.swift
//  DiskFlooder
//
//  Created by Nick on 9/19/25.
//

import Foundation

struct Flooder {
    
    let fileSizes = [67108864,
                     33554432,
                     16777216,
                     8388608,
                     4194304,
                     2097152,
                     1048576,
                     524288,
                     262144,
                     131072,
                     65536,
                     32768,
                     16384,
                     8192,
                     4096,
                     2048,
                     1024] // 1 KB
    
    let directoryNames = ["dog", "cat", "cow", "horse",
         "sheep", "goat", "pig", "chicken",
         "duck", "goose", "deer", "moose", "elk", "bear", "fox", "wolf",
         "rabbit", "squirrel", "raccoon", "skunk", "monkey", "gorilla", "lemur",
         "elephant", "zebra", "giraffe", "camel", "bison", "otter", "beaver",
         "snake", "lizard", "frog", "toad", "shark", "dolphin", "whale", "seal",
         "eagle", "hawk", "owl", "crow", "pigeon", "swan", "peacock", "penguin",
         "ant", "bee", "spider", "crab"]
    
    let fileNames = ["apple", "banana", "orange", "plum",
        "pear", "peach", "grape", "mango",
        "melon", "kiwi", "papaya", "guava",
        "lychee", "fig", "date", "apricot",
        "nectarine", "kumquat", "olive", "tomato",
        "blueberry", "raspberry", "blackberry", "cranberry",
        "strawberry", "boysenberry", "mulberry", "currant",
        "persimmon", "pomegranate", "cantaloupe", "honeydew",
        "jackfruit", "durian", "longan", "tamarind",
        "passionfruit", "starfruit", "plantain",
        "lemon", "lime", "grapefruit", "tangerine",
        "mandarin", "clementine", "satsuma", "pomelo",
        "cherry", "avocado", "pumpkin", "squash",
        "zucchini", "cucumber", "carrot", "radish",
        "turnip", "beetroot", "onion", "garlic",
        "ginger", "spinach", "lettuce", "celery"
    ]
    
    func generateFileContent(bytes: Int) -> Data {
        let alphabet = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
        var buffer = [UInt8]()
        buffer.reserveCapacity(bytes)
        for _ in 0..<bytes {
            let index = Int.random(in: 0..<alphabet.count)
            let letter = alphabet[index].asciiValue!
            buffer.append(letter)
        }
        return Data(buffer)
    }
    
    func go(rootDirectory: String,
            depth: Int,
            updateBlock: @escaping (Int) -> Void,
            completionBlock: @escaping (Bool) -> Void) async {
        
        let rootDirectory = rootDirectory.removingTrailingSlashesAndBackslashes()
        
        let megabytes_1 = 1000000
        let megabytes_16 = 16000000
        
        let files_per_folder = 8
        
        var written_files = 0
        var written_bytes = 0
        var written_megabytes = 0
        
        var stack: [[String]] = []
        for directoryName in directoryNames {
            stack.append(([directoryName]))
        }
        
        var fileSizeIndex = 0
        var fileNameIndex = 0
        
        await MainActor.run {
            updateBlock(0)
        }
        
        var directoryList = [String]()
        while let pathComponents = stack.popLast() {
            if pathComponents.count < depth {
                for directoryName in directoryNames {
                    var exists = false
                    for existing in pathComponents {
                        if existing == directoryName {
                            exists = true
                        }
                    }
                    if exists == false {
                        stack.append(pathComponents + [directoryName])
                    }
                }
            } else {
                var filePath = rootDirectory
                for pathComponent in pathComponents {
                    filePath += "/" + pathComponent
                }
                directoryList.append(filePath)
            }
        }
        
        directoryList.shuffle()
        
        for directoryIndex in directoryList.indices {
            
            let directory = directoryList[directoryIndex]
            var written_bytes_current_pass = 0
            
            var incrementFileIndex = true
            for _ in 0..<files_per_folder {
                var filePath = directory
                filePath += "/" + fileNames[fileNameIndex] + ".txt"
                
                if incrementFileIndex {
                    fileNameIndex += 1
                    if fileNameIndex >= fileNames.count { fileNameIndex = 0 }
                }
                
                while fileSizeIndex < fileSizes.count {
                    let fileSize = fileSizes[fileSizeIndex]
                    let fileData = generateFileContent(bytes: fileSize)
                    if FileUtils.shared.saveFaster(data: fileData, filePath: filePath) {
                        written_bytes_current_pass += fileSize
                        written_files += 1
                        incrementFileIndex = true
                        break
                    } else {
                        print("Fail, Could not write \(fileData.count) at \(filePath)")
                        fileSizeIndex += 1
                        incrementFileIndex = false
                    }
                }
                
                if fileSizeIndex >= fileSizes.count {
                    print("Exiting, file size index cannot increase!")
                    break
                }
            }
            
            written_bytes += written_bytes_current_pass
            while written_bytes >= megabytes_16 {
                written_bytes -= megabytes_16
                written_megabytes += 16
            }
            while written_bytes >= megabytes_1 {
                written_bytes -= megabytes_1
                written_megabytes += 1
            }
            
            let _written_megabytes = written_megabytes
            await MainActor.run {
                updateBlock(_written_megabytes)
            }
            
            print("\(written_files) files written, \(_written_megabytes) megabytes.")
            
            if fileSizeIndex >= fileSizes.count {
                print("Exiting, file size index cannot increase!")
                break
            }
        }
        
        let _written_megabytes = written_megabytes
        await MainActor.run {
            updateBlock(_written_megabytes)
        }
        
        let response = !stack.isEmpty
        await MainActor.run {
            completionBlock(response)
        }
    }
    
}

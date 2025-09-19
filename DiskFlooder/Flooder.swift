//
//  Flooder.swift
//  DiskFlooder
//
//  Created by Nick on 9/19/25.
//

import Foundation

struct Flooder {
    
    let fileSizes = [33554432,
                     16777216,
                     8388608,
                     4194304,
                     2097152,
                     1048576,
                     524288,
                     262144,
                     131072,
                     65536]
    
    let directoryNames = [
        "Dog", "Cat", "Cow", "Horse",
     "Sheep", "Goat", "Pig", "Chicken",
     "Duck", "Goose", "Deer", "Moose", "Elk", "Bear", "Fox", "Wolf",
     "Rabbit", "Squirrel", "Raccoon", "Skunk", "Monkey", "Gorilla", "Lemur",
     "Elephant", "Zebra", "Giraffe", "Camel", "Bison", "Otter", "Beaver",
     "Snake", "Lizard", "Frog", "Toad", "Shark", "Dolphin", "Whale", "Seal",
     "Eagle", "Hawk", "Owl", "Crow", "Pigeon", "Swan", "Peacock", "Penguin",
     "Ant", "Bee", "Spider", "Crab"
     ]
    
    let fileNames = [
        "apple", "banana", "orange", "plum",
        "pear", "peach", "grape", "mango",
        "melon", "kiwi", "papaya", "guava",
        "lychee", "fig", "date", "apricot",
        "nectarine", "kumquat", "olive", "tomato",
        "blueberry", "raspberry", "blackberry", "cranberry",
        "strawberry", "boysenberry", "mulberry", "currant",
        "persimmon", "pomegranate", "cantaloupe", "honeydew",
        "jackfruit", "durian", "longan", "tamarind",
        "passionfruit", "starfruit", "breadfruit", "plantain",
        "lemon", "lime", "grapefruit", "tangerine",
        "mandarin", "clementine", "satsuma", "pomelo",
        "cherry", "avocado", "pumpkin", "squash",
        "zucchini", "cucumber", "carrot", "radish",
        "turnip", "beetroot", "onion", "garlic",
        "ginger", "spinach", "lettuce", "celery"
    ]
    
    func generateFileContent(bytes: Int) -> Data {
        var buffer = [UInt8]()
        buffer.reserveCapacity(bytes)
        for _ in 0..<bytes {
            buffer.append(UInt8.random(in: 0...255))
        }
        return Data(buffer)
    }
    
    func go(rootDirectory: String,
            depth: Int,
            updateBlock: @escaping (Int) -> Void,
            completionBlock: @escaping (Bool) -> Void) async {
        
        let rootDirectory = rootDirectory.removingTrailingSlashesAndBackslashes()
        
        let megabytes_1 = 1048576
        let megabytes_32 = 33554432
        
        let files_per_folder = 4
        
        var written_bytes = 0
        var written_megabytes = 0
        
        var stack: [[String]] = []
        for directoryName in directoryNames {
            stack.append(([directoryName]))
        }
        
        var fileSizeIndex = 0
        var fileNameIndex = 0
        while let pathComponents = stack.popLast() {
            if pathComponents.count < depth {
                for directoryName in directoryNames {
                    stack.append(pathComponents + [directoryName])
                }
            } else {
                
                
                var bytesWritten = 0
                
                for _ in 0..<files_per_folder {
                    var filePath = rootDirectory
                    for pathComponent in pathComponents {
                        filePath += "/" + pathComponent
                    }
                    filePath += "/" + fileNames[fileNameIndex] + ".txt"
                    
                    fileNameIndex += 1
                    if fileNameIndex >= fileNames.count { fileNameIndex = 0 }
                    
                    while fileSizeIndex < fileSizes.count {
                        
                        let fileSize = fileSizes[fileSizeIndex]
                        let fileData = generateFileContent(bytes: fileSize)
                        
                        if FileUtils.shared.save(data: fileData, filePath: filePath) {
                            print("Success, Written \(fileData.count) at \(filePath)")
                            bytesWritten = fileSize
                            break
                        } else {
                            print("Fail, Could not write \(fileData.count) at \(filePath)")
                            fileSizeIndex += 1
                        }
                    }
                }
                
                written_bytes += bytesWritten
                while written_bytes >= megabytes_32 {
                    written_bytes -= megabytes_32
                    written_megabytes += 32
                }
                while written_bytes >= megabytes_1 {
                    written_bytes -= megabytes_1
                    written_megabytes += 1
                }
                
                let _written_megabytes = written_megabytes
                await MainActor.run {
                    updateBlock(_written_megabytes)
                }
            }
            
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
    
    //
    //
    //
    //
    //
    //
    //
    //
    //
    //
    //
    //
    //
    
    
    
}

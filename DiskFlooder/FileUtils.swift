//
//  FileUtils+Mac.swift
//  HeavenThree
//
//  Created by Nicky Taylor on 11/23/23.
//

import AppKit

final class FileUtils {
    
    static let shared = FileUtils()
    
    private init() {
        
    }
    
    lazy var mainBundleDirectory: String = {
        "\(FileManager.default.currentDirectoryPath)/mac_bundle/"
    }()
    
    lazy var documentDirectory: String = {
        "\(FileManager.default.currentDirectoryPath)/mac_documents/"
    }()
    
    func getDocumentPath(fileName: String?) -> String {
        var result = documentDirectory
        if let fileName = fileName {
            result = result + fileName
        }
        return result
    }
    
    func getMainBundleFilePath(fileName: String?) -> String {
        var result = mainBundleDirectory
        if let fileName = fileName {
            result = result + fileName
        }
        return result
    }
    
    func doesFileExists(filePath: String?) -> Bool {
        if let path = filePath, path.count > 0 {
            return FileManager.default.fileExists(atPath: path)
        }
        return false
    }
    
    @discardableResult
    func save(data: Data?, filePath: String?) -> Bool {
        if let path = filePath, let data = data {
            do {
                try data.write(to: URL(fileURLWithPath: path), options: .atomicWrite)
                return true
            } catch {
                do {
                    let url = URL(fileURLWithPath: path).deletingLastPathComponent()
                    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true, attributes: [:])
                } catch let directoryError {
                    print("Saving Data To Path, Create Directory Error: {\(path)}")
                    print("ERROR!")
                    print(directoryError.localizedDescription)
                }
                do {
                    let url = URL(fileURLWithPath: path)
                    try data.write(to: url)
                    return true
                } catch let secondaryFileError {
                    print("Secondary Saving Data To Path Error: {\(path)}")
                    print("ERROR!")
                    print(secondaryFileError.localizedDescription)
                }
            }
        }
        return false
    }
    
    @discardableResult
    func saveFaster(data: Data?, filePath: String?) -> Bool {
        if let path = filePath, let data = data {
            let url = URL(fileURLWithPath: path).deletingLastPathComponent()
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true, attributes: [:])
            FileManager.default.createFile(atPath: path, contents: nil)
            if let handle = FileHandle(forWritingAtPath: path) {
                do {
                    try handle.write(contentsOf: data)
                    try handle.close()
                    return true
                } catch let secondaryFileError {
                    print("Secondary Saving Data To Path Error: {\(path)}")
                    print("ERROR!")
                    print(secondaryFileError.localizedDescription)
                    return false
                }
            } else {
                print("File handle not created...")
                return false
            }
        } else {
            print("Data or filepath are null.")
            return false
        }
    }
    
    func load(_ filePath: String?) -> Data? {
        if let path = filePath {
            do {
                let fileURL = URL(fileURLWithPath: path)
                let result = try Data(contentsOf: fileURL)
                return result
            } catch {
                print("Unable to load data [\(path)]")
                print(error.localizedDescription)
            }
        }
        return nil
    }
    
    @discardableResult
    func savePNG(image: NSImage?, filePath: String?) -> Bool {
        if let filePath = filePath {
            if let image = image {
                if let tiffData = image.tiffRepresentation {
                    if let bitmapRepresentation = NSBitmapImageRep(data: tiffData) {
                        if let pngData = bitmapRepresentation.representation(using: .png, properties: [NSBitmapImageRep.PropertyKey : Any]()) {
                            return save(data: pngData, filePath: filePath)
                        }
                    }
                }
            }
        }
        return false
    }
    
    func loadImage(_ filePath: String?) -> NSImage? {
        if let data = load(filePath) {
            return NSImage(data: data)
        }
        return nil
    }
    
    func delete(_ filePath: String?) -> Void {
        if let filePath = filePath {
            do {
                try FileManager.default.removeItem(atPath: filePath)
            } catch {
                
            }
        }
    }
    
    func getAllFiles(directory: String) -> [String] {
        let directoryURL = URL(fileURLWithPath: directory)
        do {
            if directoryURL.startAccessingSecurityScopedResource() {
                let fileURLs = try FileManager.default.contentsOfDirectory(at: directoryURL,
                                                                           includingPropertiesForKeys: nil,
                                                                           options: [.skipsHiddenFiles])
                directoryURL.stopAccessingSecurityScopedResource()
                return fileURLs.compactMap { url in
                    if var string = url.absoluteString.removingPercentEncoding {
                        if string.starts(with: "file://") {
                            string.removeFirst(7)
                        }
                        return string
                    }
                    return nil
                }
                .sorted()
            }
        } catch {
            directoryURL.stopAccessingSecurityScopedResource()
            print("Could not load directory \"\(directory)\"")
        }
        return [String]()
    }

    func getAllFilesRecursive(directory: String) -> [String] {
        let list = getAllFiles(directory: directory)
        var result = [String]()
        for path in list {
            let characters = Array(path)
            if characters.count > 0 {
                var isDirectory = false
                if characters[characters.count - 1] == "/" || characters[characters.count - 1] == "\\" {
                    isDirectory = true
                }
                if isDirectory {
                    let subpaths = getAllFilesRecursive(directory: path)
                    result.append(contentsOf: subpaths)
                } else {
                    result.append(path)
                }
            }
        }
        return result
    }
}

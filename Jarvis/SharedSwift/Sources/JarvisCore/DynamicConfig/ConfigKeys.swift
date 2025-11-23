import Foundation

public enum JarvisConfigKeys {
    // CloudKit
    public static let recordType = "JarvisConfigBundle"
    public static let fieldVersion = "version"
    public static let fieldJSONData = "jsonData"
    public static let fieldUpdatedAt = "updatedAt"

    // Local storage
    public static let localDirectoryName = "Jarvis"
    public static let localFileName = "config.json"
    public static let backupFileName = "config-backup.json"
}



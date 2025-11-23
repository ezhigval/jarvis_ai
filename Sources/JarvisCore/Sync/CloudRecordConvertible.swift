import Foundation

#if canImport(CloudKit)
import CloudKit

public protocol CloudRecordConvertible {
    static var recordType: String { get }
    init?(from record: CKRecord)
    func toRecord(_ record: CKRecord)
}

#else

public protocol CloudRecordConvertible {}

#endif



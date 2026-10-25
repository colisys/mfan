import XCTest
@testable import MFan

final class LoginItemTests: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("loginitem-\(UUID().uuidString)")
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    func testPlistRunsExecutableAtLoadWithoutKeepAlive() throws {
        let data = try LoginItem.plist(executable: "/Apps/MFan.app/Contents/MacOS/MFan")
        let dictionary = try XCTUnwrap(
            PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any])
        XCTAssertEqual(dictionary["Label"] as? String, LoginItem.label)
        XCTAssertEqual(dictionary["ProgramArguments"] as? [String], ["/Apps/MFan.app/Contents/MacOS/MFan"])
        XCTAssertEqual(dictionary["RunAtLoad"] as? Bool, true)
        XCTAssertNil(dictionary["KeepAlive"])
    }

    func testEnableDisableRoundTrip() throws {
        let exe = "/Apps/MFan.app/Contents/MacOS/MFan"
        XCTAssertFalse(LoginItem.isEnabled(executable: exe, directory: directory))
        try LoginItem.setEnabled(true, executable: exe, directory: directory)
        XCTAssertTrue(LoginItem.isEnabled(executable: exe, directory: directory))
        try LoginItem.setEnabled(false, executable: exe, directory: directory)
        XCTAssertFalse(LoginItem.isEnabled(executable: exe, directory: directory))
        XCTAssertNoThrow(try LoginItem.setEnabled(false, executable: exe, directory: directory))
    }

    func testStalePathReadsAsDisabled() throws {
        try LoginItem.setEnabled(true, executable: "/old/MFan", directory: directory)
        XCTAssertFalse(LoginItem.isEnabled(executable: "/new/MFan", directory: directory))
    }

    func testRelativeExecutableIsRejected() {
        XCTAssertThrowsError(try LoginItem.setEnabled(true, executable: "MFan", directory: directory))
        XCTAssertThrowsError(try LoginItem.setEnabled(true, executable: nil, directory: directory))
    }
}

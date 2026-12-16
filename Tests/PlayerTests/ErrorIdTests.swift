@testable import Player
import Testing

struct ErrorIdTests {
	@Test(arguments: ["CONTENT_NOT_FOUND", "NOT_FOUND"])
	func notFoundCodesAreNotAllowed(code: String) {
		#expect(ErrorId.playbackErrorId(from: code) == .PENotAllowed)
	}
}

import Testing
@testable import OctoSwitchCore

@Suite struct CredentialRequestTests {
    @Test func parsesKeyValueLines() {
        let req = CredentialRequest.parse("protocol=https\nhost=github.com\npath=acme/app.git\n\n")
        #expect(req.protocolName == "https")
        #expect(req.host == "github.com")
        #expect(req.path == "acme/app.git")
    }

    @Test func valueMayContainEquals() {
        let req = CredentialRequest.parse("password=a=b=c\n")
        #expect(req.fields["password"] == "a=b=c")
    }

    @Test func stopsAtBlankLineAndIgnoresGarbage() {
        let req = CredentialRequest.parse("host=github.com\nnot-a-pair\n\nhost=evil.com\n")
        #expect(req.host == "github.com")
    }

    @Test func ownerIsFirstPathSegment() {
        #expect(CredentialRequest.parse("path=Acme/app.git\n").owner == "Acme")
        #expect(CredentialRequest.parse("path=/acme/app.git\n").owner == "acme")
        #expect(CredentialRequest.parse("host=github.com\n").owner == nil)
    }

    @Test func serializesCredentialResponse() {
        let out = CredentialRequest.response(username: "octo", password: "tok")
        #expect(out == "username=octo\npassword=tok\n\n")
    }
}

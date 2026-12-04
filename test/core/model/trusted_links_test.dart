import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/model/trusted_links.dart';

void main() {
  // Seed under test: github.com/weeeeili, t.me/cxjiasuqi

  group("TrustedLinks.isTrusted - trusted (exact match, normalized)", () {
    test("exact telegram handle", () {
      expect(TrustedLinks.isTrusted("https://t.me/cxjiasuqi"), isTrue);
    });

    test("trailing slash is ignored", () {
      expect(TrustedLinks.isTrusted("https://t.me/cxjiasuqi/"), isTrue);
    });

    test("scheme is ignored (http)", () {
      expect(TrustedLinks.isTrusted("http://t.me/cxjiasuqi"), isTrue);
    });

    test("no scheme", () {
      expect(TrustedLinks.isTrusted("t.me/cxjiasuqi"), isTrue);
    });

    test("www prefix is stripped", () {
      expect(TrustedLinks.isTrusted("https://www.t.me/cxjiasuqi"), isTrue);
    });

    test("host is case-insensitive", () {
      expect(TrustedLinks.isTrusted("https://T.ME/cxjiasuqi"), isTrue);
    });

    test("fragment is ignored", () {
      expect(TrustedLinks.isTrusted("https://t.me/cxjiasuqi#cxjiasuqi"), isTrue);
    });

    test("org path with and without trailing slash", () {
      expect(TrustedLinks.isTrusted("https://github.com/weeeeili"), isTrue);
      expect(TrustedLinks.isTrusted("https://github.com/weeeeili/"), isTrue);
    });

    test("github org", () {
      expect(TrustedLinks.isTrusted("https://github.com/weeeeili"), isTrue);
    });
  });

  group("TrustedLinks.isTrusted - untrusted (must warn)", () {
    test("look-alike handle (extra letter)", () {
      expect(TrustedLinks.isTrusted("https://t.me/Hiddiify"), isFalse);
    });

    test("missing letter", () {
      expect(TrustedLinks.isTrusted("https://t.me/hiddïfy"), isFalse);
    });

    test("sub-path is not covered by an exact handle entry", () {
      expect(TrustedLinks.isTrusted("https://t.me/hiddify/123"), isFalse);
    });

    test("extra query means not exact", () {
      expect(TrustedLinks.isTrusted("https://t.me/hiddify?x=1"), isFalse);
    });

    test("path is case-sensitive (exact match)", () {
      expect(TrustedLinks.isTrusted("https://t.me/Hiddify"), isFalse);
    });

    test("sub-path on a domain entry", () {
      expect(TrustedLinks.isTrusted("https://hiddify.com/donate"), isFalse);
    });

    test("telegram.me alias is not the same host", () {
      expect(TrustedLinks.isTrusted("https://telegram.me/hiddify"), isFalse);
    });

    test("look-alike domain", () {
      expect(TrustedLinks.isTrusted("https://evil-hiddify.com"), isFalse);
    });

    test("suffix-attack domain", () {
      expect(TrustedLinks.isTrusted("https://hiddify.com.evil.com"), isFalse);
    });

    test("different github org", () {
      expect(TrustedLinks.isTrusted("https://github.com/hiddiify"), isFalse);
    });

    test("empty and garbage input", () {
      expect(TrustedLinks.isTrusted(""), isFalse);
      expect(TrustedLinks.isTrusted("   "), isFalse);
      expect(TrustedLinks.isTrusted("not a url"), isFalse);
    });
  });
}

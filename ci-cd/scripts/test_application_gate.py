import contextlib
import io
import unittest
from datetime import datetime, timezone
from application_gate import evaluate

NOW = datetime(2026, 12, 18, tzinfo=timezone.utc)
EXPIRES = datetime(2027, 1, 17, tzinfo=timezone.utc)
FINDING = dict(VulnerabilityID="CVE-2026-146838", PkgName="libc6",
               InstalledVersion="2.41-12+deb13u6", Severity="HIGH", Status="affected")


def report(*findings):
    return dict(SchemaVersion=2, ArtifactName="devops-demo-api:1.0.0",
                ArtifactType="container_image", Results=[
                    dict(Class="os-pkgs", Type="debian", Target="demo (debian 13.8)",
                         Vulnerabilities=list(findings))])


class ApplicationGateTests(unittest.TestCase):
    def check(self, data, now=NOW):
        with contextlib.redirect_stdout(io.StringIO()):
            return evaluate(data, now)

    def test_clean_after_expiry(self):
        self.assertEqual(self.check(report(), EXPIRES), 0)

    def test_approved(self):
        self.assertEqual(self.check(report(FINDING)), 0)

    def test_expiry(self):
        self.assertEqual(self.check(report(FINDING), EXPIRES), 1)

    def test_other_findings_block_even_with_exception(self):
        for change in [dict(Severity="CRITICAL"), dict(PkgName="other"),
                       dict(InstalledVersion="other"), dict(Status="fixed"),
                       dict(FixedVersion="patched"), dict(VulnerabilityID="CVE-OTHER")]:
            with self.subTest(change=change):
                self.assertEqual(self.check(report(FINDING, FINDING | change)), 1)

    def test_non_os_finding(self):
        data = report()
        data["Results"].append(dict(Target="app/package.json", Class="lang-pkgs",
                                    Type="node-pkg", Vulnerabilities=[FINDING]))
        self.assertEqual(self.check(data), 1)

    def test_invalid_or_wrong_image(self):
        for data in [report() | dict(Results=[]), report() | dict(ArtifactName="nginx"),
                     report({}), report() | dict(SchemaVersion=0)]:
            with self.assertRaises(ValueError):
                self.check(data)


if __name__ == "__main__":
    unittest.main()

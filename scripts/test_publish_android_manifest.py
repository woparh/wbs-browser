import copy
import unittest
from publish_android_manifest import validate, decode, PACKAGE, ENDINGS, REPO

BASE = {'schema': 1, 'editions': {edition: {
    'packageId': package, 'versionCode': 5,
    'versionName': '0.1.0-alpha.5' + ('-lite' if edition == 'lite' else ''),
    'apkUrl': f'https://github.com/{REPO}/releases/download/v0.1.0-alpha.5/WBS-Browser-Android-0.1.0-alpha.5-{ENDINGS[edition]}',
    'sizeBytes': 1234 + n, 'sha256': ('a' if edition == 'lite' else 'b') * 64,
    'changes': ['Тестовое изменение.'],
} for n, (edition, package) in enumerate(PACKAGE.items())}}


def fixture():
    m = copy.deepcopy(BASE)
    assets = []
    for k, v in m['editions'].items():
        v['versionCode'] = 6
        v['versionName'] = v['versionName'].replace('alpha.5', 'alpha.6')
        v['apkUrl'] = v['apkUrl'].replace('alpha.5', 'alpha.6')
        assets.append({'name': v['apkUrl'].rsplit('/', 1)[-1], 'state': 'uploaded', 'browser_download_url': v['apkUrl'], 'size': v['sizeBytes'], 'digest': 'sha256:'+v['sha256']})
    return m, {'tag_name': 'v0.1.0-alpha.6', 'draft': False, 'assets': assets}


class ManifestTest(unittest.TestCase):
    def test_valid(self):
        m, r = fixture(); self.assertEqual(validate(m, r, BASE), m)
    def test_bad_repo_url(self):
        m, r = fixture(); m['editions']['lite']['apkUrl'] = 'https://other.invalid/app.apk'; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_digest(self):
        m, r = fixture(); r['assets'][0]['digest'] = 'sha256:' + '0'*64; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_size(self):
        m, r = fixture(); r['assets'][0]['size'] += 1; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_package(self):
        m, r = fixture(); m['editions']['lite']['packageId'] = 'wrong'; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_draft(self):
        m, r = fixture(); r['draft'] = True; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_missing_asset(self):
        m, r = fixture(); r['assets'].pop(); self.assertRaises(ValueError, validate, m, r, BASE)
    def test_rollback(self):
        m, r = fixture(); m['editions']['lite']['versionCode'] = 4; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_same_code_change(self):
        m, r = fixture(); m['editions']['lite']['versionCode'] = 5; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_duplicate_keys(self):
        self.assertRaises(ValueError, decode, b'{"schema":1,"schema":1}')
    def test_duplicate_assets(self):
        m, r = fixture(); r['assets'].append(r['assets'][0]); self.assertRaises(ValueError, validate, m, r, BASE)
    def test_malformed_tag(self):
        m, r = fixture(); r['tag_name'] = 'v0.1.0-alpha.6/other'; self.assertRaises(ValueError, validate, m, r, BASE)

    def test_asset_too_large(self):
        m, r = fixture(); m['editions']['lite']['sizeBytes'] = 256*1024**2+1; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_asset_too_small(self):
        m, r = fixture(); m['editions']['lite']['sizeBytes'] = 1023; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_long_version(self):
        m, r = fixture(); r['tag_name'] = 'v123456.1.0-alpha.6'; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_utf16_note_bound(self):
        m, r = fixture(); m['editions']['lite']['changes'] = ['😀'*141]; self.assertRaises(ValueError, validate, m, r, BASE)
    def test_del_and_bidi_notes(self):
        for c in ('\x7f','\u202e','\u2066'):
            m, r = fixture(); m['editions']['lite']['changes'] = ['a'+c+'b']; self.assertRaises(ValueError, validate, m, r, BASE)


if __name__ == '__main__':
    unittest.main()

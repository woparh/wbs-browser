import copy
import hashlib
import json
import unittest
from publish_android_manifest import validate, validate_delta, validate_chunks, CHUNK_BYTES, decode, PACKAGE, ENDINGS, REPO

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


class DeltaManifestTest(unittest.TestCase):
    def delta_fixture(self):
        target, release = fixture()
        base = BASE['editions']['gecko']; new = target['editions']['gecko']; tag = release['tag_name']
        name = f"WBS-Browser-Android-{tag[1:]}-GeckoView-from-{base['versionCode']}.wbsdlt"
        url = f'https://github.com/{REPO}/releases/download/{tag}/{name}'
        d = {'packageId': PACKAGE['gecko'], 'fromVersionCode': base['versionCode'], 'fromSizeBytes': base['sizeBytes'], 'fromSha256': base['sha256'], 'toVersionCode':new['versionCode'], 'toSizeBytes':new['sizeBytes'], 'toSha256': new['sha256'], 'patchUrl':url,'patchSizeBytes':200, 'patchSha256':'c'*64}
        release['assets'].append({'name':name, 'state':'uploaded','browser_download_url':url,'size':200,'digest':'sha256:'+'c'*64})
        return {'schema':1,'deltas':[d]},target,release

    def seal(self, sidecar, release):
        raw = json.dumps(sidecar).encode()
        release['assets'].append({'name':'android-deltas.json','state':'uploaded','browser_download_url':f"https://github.com/{REPO}/releases/download/{release['tag_name']}/android-deltas.json",'size':len(raw),'digest':'sha256:'+hashlib.sha256(raw).hexdigest()})
        return raw

    def test_delta(self):
        s,m,r=self.delta_fixture(); self.assertEqual(validate_delta(self.seal(s,r),m,r,BASE),s['deltas'][0])
    def test_mismatch_fields(self):
        for k,v in [('fromVersionCode',4),('toVersionCode',5),('fromSizeBytes',123),('toSizeBytes',321),('packageId','bad'),('fromSha256','a'*64),('toSha256','a'*64),('patchUrl','https://other.invalid/file'),('patchSha256','x'*64),('patchSizeBytes',1234),('patchSizeBytes',100)]:
            with self.subTest(field=k):
                s,m,r=self.delta_fixture(); s['deltas'][0][k]=v; self.assertRaises(ValueError,validate_delta,self.seal(s,r),m,r,BASE)
    def test_meta_digest(self):
        s,m,r=self.delta_fixture(); raw=self.seal(s,r); r['assets'][-1]['digest']='sha256:'+'0'*64; self.assertRaises(ValueError,validate_delta,raw,m,r,BASE)
    def test_patch_digest(self):
        s,m,r=self.delta_fixture(); r['assets'][-1]['digest']='sha256:'+'0'*64; self.assertRaises(ValueError,validate_delta,self.seal(s,r),m,r,BASE)
    def test_extra_patch(self):
        s,m,r=self.delta_fixture(); r['assets'].append({'name':'extra.wbsdlt'}); self.assertRaises(ValueError,validate_delta,self.seal(s,r),m,r,BASE)
    def test_duplicate_delta(self):
        s,m,r=self.delta_fixture(); s['deltas']*=2; self.assertRaises(ValueError,validate_delta,self.seal(s,r),m,r,BASE)
    def test_stable_release(self):
        m,r=fixture();r['tag_name']='v0.1.1'
        for e,v in m['editions'].items():
            v['versionName']=v['versionName'].replace('0.1.0-alpha.6','0.1.1'); v['apkUrl']=v['apkUrl'].replace('0.1.0-alpha.6','0.1.1')
        for a in r['assets']:
            a['name']=a['name'].replace('0.1.0-alpha.6','0.1.1'); a['browser_download_url']=a['browser_download_url'].replace('0.1.0-alpha.6','0.1.1')
        self.assertEqual(validate(m,r,BASE),m)


class ChunkManifestTest(unittest.TestCase):
    def data(self, with_delta=False):
        if with_delta:
            ds,m,r=DeltaManifestTest().delta_fixture();d=ds['deltas'][0]
        else:
            m,r=fixture();d=None
        s={'schema':1,'blockSize':CHUNK_BYTES,'assets':[{'url':v['apkUrl'],'sizeBytes':v['sizeBytes'],'sha256':v['sha256'],'blocks':'a'*64} for v in m['editions'].values()]}
        if d:s['assets'].append({'url':d['patchUrl'],'sizeBytes':d['patchSizeBytes'],'sha256':d['patchSha256'],'blocks':'c'*64})
        return s,m,r,d
    def seal(self,s,r):
        raw=json.dumps(s).encode();r['assets'].append({'name':'android-chunks.json','state':'uploaded','browser_download_url':f"https://github.com/{REPO}/releases/download/{r['tag_name']}/android-chunks.json",'size':len(raw),'digest':'sha256:'+hashlib.sha256(raw).hexdigest()});return raw
    def test_valid_whole(self):
        s,m,r,d=self.data();self.assertEqual(validate_chunks(self.seal(s,r),m,r,d),s)
    def test_valid_patch(self):
        s,m,r,d=self.data(True);self.assertEqual(validate_chunks(self.seal(s,r),m,r,d),s)
    def test_short_final_block(self):
        s,m,r,d=self.data();n=CHUNK_BYTES+1;m['editions']['lite']['sizeBytes']=n;r['assets'][0]['size']=n;s['assets'][0]['sizeBytes']=n;s['assets'][0]['blocks']='a'*128;self.assertEqual(validate_chunks(self.seal(s,r),m,r),s)
    def test_bad_block_encoding(self):
        for b in ('a'*63,'a'*65,'a'*128,'A'*64,'z'*64):
            with self.subTest(b=b):
                s,m,r,d=self.data();s['assets'][0]['blocks']=b;self.assertRaises(ValueError,validate_chunks,self.seal(s,r),m,r,d)
    def test_bad_identity(self):
        for k,v in [('url','https://other.invalid/file'),('sha256','0'*64),('sizeBytes',False),('sizeBytes',12)]:
            with self.subTest(k=k):
                s,m,r,d=self.data();s['assets'][0][k]=v;self.assertRaises(ValueError,validate_chunks,self.seal(s,r),m,r,d)
    def test_duplicate_asset(self):
        s,m,r,d=self.data();s['assets'][1]=copy.deepcopy(s['assets'][0]);self.assertRaises(ValueError,validate_chunks,self.seal(s,r),m,r,d)
    def test_missing_patch_map(self):
        s,m,r,d=self.data(True);s['assets'].pop();self.assertRaises(ValueError,validate_chunks,self.seal(s,r),m,r,d)
    def test_injected_asset(self):
        s,m,r,d=self.data();s['assets'].append(copy.deepcopy(s['assets'][0]));self.assertRaises(ValueError,validate_chunks,self.seal(s,r),m,r,d)
    def test_metadata_digest(self):
        s,m,r,d=self.data();raw=self.seal(s,r);r['assets'][-1]['digest']='sha256:'+'0'*64;self.assertRaises(ValueError,validate_chunks,raw,m,r,d)
    def test_wrong_blocksize(self):
        s,m,r,d=self.data();s['blockSize']=2*CHUNK_BYTES;self.assertRaises(ValueError,validate_chunks,self.seal(s,r),m,r,d)
    def test_asset_digest_disagree(self):
        s,m,r,d=self.data();r['assets'][0]['digest']='sha256:'+'0'*64;self.assertRaises(ValueError,validate_chunks,self.seal(s,r),m,r,d)


if __name__ == '__main__':
    unittest.main()

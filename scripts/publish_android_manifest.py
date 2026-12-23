#!/usr/bin/env python3
"""Validate GitHub release assets before updating the single public Android feed."""
import argparse
import base64
import json
import re
from pathlib import Path

REPO = "woparh/wbs-browser"
PACKAGE = {"lite": "ru.wopblockstudio.nextandroid.lite", "gecko": "ru.wopblockstudio.nextandroid"}
ENDINGS = {"lite": "Lite.apk", "gecko": "GeckoView-arm64.apk"}
FIELDS = {"packageId", "versionCode", "versionName", "apkUrl", "sizeBytes", "sha256", "changes"}
TAG = re.compile(r"v[0-9]{1,5}\.[0-9]{1,5}\.[0-9]{1,5}(?:-(?:alpha|beta|rc)\.[0-9]{1,5})?\Z")
DIGEST = re.compile(r"[0-9a-f]{64}\Z")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def unique_object(items):
    result = {}
    for key, value in items:
        require(key not in result, "duplicate JSON key")
        result[key] = value
    return result


def decode(payload, max_bytes=65536):
    require(len(payload) <= max_bytes, "metadata too large")
    return json.loads(payload, object_pairs_hook=unique_object)


def validate(candidate, release, current):
    tag = release.get("tag_name", "")
    require(isinstance(tag, str) and TAG.fullmatch(tag), "unsupported tag")
    require(release.get("draft") is False, "release must be published")
    require(isinstance(candidate, dict) and set(candidate) == {"schema", "editions"} and type(candidate["schema"]) is int and candidate["schema"] == 1, "schema")
    editions = candidate["editions"]
    require(isinstance(editions, dict) and set(editions) == set(PACKAGE), "editions")
    require(isinstance(release.get("assets"), list), "release assets")
    by_name = {}
    for asset in release["assets"]:
        name = asset.get("name")
        require(isinstance(name, str) and name not in by_name, "duplicate or invalid asset")
        by_name[name] = asset
    for edition, package in PACKAGE.items():
        item = editions[edition]
        require(isinstance(item, dict) and set(item) == FIELDS, "edition schema")
        require(item["packageId"] == package, "wrong package")
        require(type(item["versionCode"]) is int and 0 < item["versionCode"] <= 2100000000, "version code")
        require(item["versionName"] == tag[1:] + ("-lite" if edition == "lite" else ""), "version name")
        require(type(item["sizeBytes"]) is int and 1024 <= item["sizeBytes"] <= 256 * 1024**2, "asset size")
        require(isinstance(item["sha256"], str) and DIGEST.fullmatch(item["sha256"]), "checksum")
        require(isinstance(item["changes"], list) and 1 <= len(item["changes"]) <= 12, "changelog")
        for change in item["changes"]:
            require(isinstance(change, str) and change == change.strip() and bool(change), "changelog entry")
            try:
                units = len(change.encode("utf-16-le")) // 2
            except UnicodeEncodeError as exc:
                raise ValueError("invalid changelog unicode") from exc
            require(units <= 280 and not any(ord(c) < 32 or ord(c) == 127 or 0x202A <= ord(c) <= 0x202E or 0x2066 <= ord(c) <= 0x2069 for c in change), "changelog entry")
        name = f"WBS-Browser-Android-{tag[1:]}-{ENDINGS[edition]}"
        url = f"https://github.com/{REPO}/releases/download/{tag}/{name}"
        require(item["apkUrl"] == url, "unexpected asset URL")
        asset = by_name.get(name, {})
        require(asset.get("state") == "uploaded", "asset missing or not uploaded")
        require(asset.get("browser_download_url") == url and asset.get("size") == item["sizeBytes"], "asset path or size mismatch")
        require(asset.get("digest") == "sha256:" + item["sha256"], "asset digest mismatch")
        if current:
            old = current["editions"][edition]
            require(item["versionCode"] >= old["versionCode"], "rollback rejected")
            if item["versionCode"] == old["versionCode"]:
                require(item == old, "same version code changed contents")
    require(editions["lite"]["versionCode"] == editions["gecko"]["versionCode"], "edition version codes differ")
    return candidate


DELTA_FIELDS = {"packageId", "fromVersionCode", "fromSizeBytes", "fromSha256", "toVersionCode", "toSizeBytes", "toSha256", "patchUrl", "patchSizeBytes", "patchSha256"}


def validate_delta(sidecar_bytes, candidate, release, current):
    """Require the current public base; permit the verified 0.1.15 private canary only for this release."""
    import hashlib
    tag = release["tag_name"]
    assets = {asset["name"]: asset for asset in release["assets"]}
    metadata = assets.get("android-deltas.json", {})
    require(metadata.get("state") == "uploaded" and metadata.get("browser_download_url") == f"https://github.com/{REPO}/releases/download/{tag}/android-deltas.json", "delta metadata absent")
    require(metadata.get("size") == len(sidecar_bytes), "delta metadata size mismatch")
    require(metadata.get("digest") == "sha256:" + hashlib.sha256(sidecar_bytes).hexdigest(), "delta metadata digest mismatch")
    sidecar = decode(sidecar_bytes)
    require(isinstance(sidecar, dict) and set(sidecar) == {"schema", "deltas"} and type(sidecar["schema"]) is int and sidecar["schema"] == 1, "delta schema")
    old, new = current["editions"]["gecko"], candidate["editions"]["gecko"]
    bases = {old["versionCode"]: (old["sizeBytes"], old["sha256"])}
    # Exact signed APK installed on the owner's Realme during the pre-release test.
    # This additional base cannot be supplied by arbitrary future release metadata.
    if tag == "v0.1.15" and old["versionCode"] == 21 and new["versionCode"] == 23 and new["sha256"] == "78ec0ea14da36969b9cfc68530e07cf525de774dce014667123f2d9a98b12418":
        bases[22] = (105414345, "e7b791748e165c7e6d6addac2d036d2dd151a0c2415a5ab32984795bd25bd41c")
    require(isinstance(sidecar["deltas"], list) and 1 <= len(sidecar["deltas"]) <= len(bases), "unexpected number of direct deltas")
    seen, patch_names = set(), set()
    for d in sidecar["deltas"]:
        require(isinstance(d, dict) and set(d) == DELTA_FIELDS, "delta fields")
        require(d["packageId"] == PACKAGE["gecko"], "delta package")
        fv = d["fromVersionCode"]
        require(type(fv) is int and fv in bases and fv not in seen, "unverified or duplicate delta base")
        seen.add(fv)
        size, digest = bases[fv]
        for key, expected in (("fromVersionCode", fv), ("fromSizeBytes", size), ("toVersionCode", new["versionCode"]), ("toSizeBytes", new["sizeBytes"])):
            require(type(d[key]) is int and d[key] == expected, "delta version or size mismatch")
        require(fv < d["toVersionCode"], "delta rollback")
        require(d["fromSha256"] == digest and d["toSha256"] == new["sha256"], "delta base or target digest mismatch")
        require(type(d["patchSizeBytes"]) is int and 101 <= d["patchSizeBytes"] and d["patchSizeBytes"] * 5 <= new["sizeBytes"] * 4, "delta savings")
        require(isinstance(d["patchSha256"], str) and DIGEST.fullmatch(d["patchSha256"]), "delta digest")
        name = f"WBS-Browser-Android-{tag[1:]}-GeckoView-from-{fv}.wbsdlt"
        patch_names.add(name)
        url = f"https://github.com/{REPO}/releases/download/{tag}/{name}"
        a = assets.get(name, {})
        require(d["patchUrl"] == url and a.get("browser_download_url") == url and a.get("state") == "uploaded", "delta asset URL missing")
        require(a.get("size") == d["patchSizeBytes"] and a.get("digest") == "sha256:" + d["patchSha256"], "delta asset digest or size mismatch")
    require(old["versionCode"] in seen, "current public base missing")
    require({n for n in assets if n.endswith(".wbsdlt")} == patch_names, "unexpected patch asset")
    return sidecar["deltas"][0] if len(sidecar["deltas"]) == 1 else sidecar["deltas"]

CHUNK_BYTES = 1024 * 1024
CHUNK_FIELDS = {"url", "sizeBytes", "sha256", "blocks"}


def validate_chunks(raw, candidate, release, delta=None):
    """The HTTP chunk map must cover exactly the release's verified APKs and optional patch."""
    import hashlib
    tag = release["tag_name"]
    by_name = {asset["name"]: asset for asset in release["assets"]}
    metadata = by_name.get("android-chunks.json", {})
    require(metadata.get("state") == "uploaded" and
            metadata.get("browser_download_url") == f"https://github.com/{REPO}/releases/download/{tag}/android-chunks.json", "chunk metadata absent")
    require(metadata.get("size") == len(raw) and metadata.get("digest") == "sha256:" + hashlib.sha256(raw).hexdigest(), "chunk metadata digest or size mismatch")
    chunks = decode(raw)
    require(isinstance(chunks, dict) and set(chunks) == {"schema", "blockSize", "assets"} and
            type(chunks["schema"]) is int and chunks["schema"] == 1 and
            type(chunks["blockSize"]) is int and chunks["blockSize"] == CHUNK_BYTES, "chunk schema")
    expected = {item["apkUrl"]: (item["sizeBytes"], item["sha256"]) for item in candidate["editions"].values()}
    for patch in ([delta] if isinstance(delta, dict) else (delta or [])):
        require(patch["patchUrl"] not in expected, "duplicate expected chunk asset")
        expected[patch["patchUrl"]] = (patch["patchSizeBytes"], patch["patchSha256"])
    require(isinstance(chunks["assets"], list) and len(chunks["assets"]) == len(expected), "chunk assets count")
    seen = set()
    for item in chunks["assets"]:
        require(isinstance(item, dict) and set(item) == CHUNK_FIELDS, "chunk asset fields")
        url = item["url"]
        require(isinstance(url, str) and url in expected and url not in seen, "unexpected or duplicate chunk asset")
        seen.add(url)
        size, digest = expected[url]
        require(type(item["sizeBytes"]) is int and item["sizeBytes"] == size and item["sha256"] == digest, "chunk asset identity")
        count = (size + CHUNK_BYTES - 1) // CHUNK_BYTES
        block_hashes = item["blocks"]
        require(isinstance(block_hashes, str) and len(block_hashes) == 64 * count and re.fullmatch(r"[0-9a-f]+", block_hashes), "chunk hash count or encoding")
        a = by_name.get(url.rsplit("/",1)[-1], {})
        require(a.get("state") == "uploaded" and a.get("browser_download_url") == url and a.get("size") == size and a.get("digest") == "sha256:" + digest, "chunk asset not verified")
    require(seen == set(expected), "missing chunk asset")
    return chunks


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--manifest", required=True, type=Path)
    p.add_argument("--release", required=True, type=Path)
    p.add_argument("--current-meta", required=True, type=Path)
    p.add_argument("--output", required=True, type=Path)
    p.add_argument("--delta", type=Path)
    p.add_argument("--chunks", type=Path)
    a = p.parse_args()
    candidate = decode(a.manifest.read_bytes())
    release = decode(a.release.read_bytes(), 2_000_000)
    meta = decode(a.current_meta.read_bytes(), 200_000)
    old = decode(base64.b64decode(meta["content"]))
    manifest = validate(candidate, release, old)
    has_delta = any(a["name"] == "android-deltas.json" for a in release["assets"])
    has_patch = any(a["name"].endswith(".wbsdlt") for a in release["assets"])
    require(has_delta == has_patch == bool(a.delta), "delta sidecar and patch must be supplied together")
    has_chunks = any(a["name"] == "android-chunks.json" for a in release["assets"])
    require(has_chunks == bool(a.chunks), "chunk sidecar must be supplied")
    require(manifest["editions"]["gecko"]["versionCode"] < 8 or has_chunks, "verified chunk map required for 0.1.1 and later")
    # Idempotent publication: no writes or historical-base revalidation after the feed advances.
    if old == manifest:
        print("Version already in the feed; no change.")
        return
    delta = None
    if has_delta:
        delta = validate_delta(a.delta.read_bytes(), manifest, release, old)
        print("Delta validated against previous feed and release asset digests.")
    if has_chunks:
        validate_chunks(a.chunks.read_bytes(), manifest, release, delta)
        print("Chunk map validated against release asset identity and expected block counts.")
    content = json.dumps(manifest, ensure_ascii=False, indent=2) + "\n"
    payload = {"message": "release: update Android manifest for " + release["tag_name"],
               "branch": "main", "sha": meta["sha"], "content": base64.b64encode(content.encode()).decode()}
    a.output.write_text(json.dumps(payload), encoding="utf-8")
    print("Manifest validated against GitHub release asset digests.")


if __name__ == "__main__":
    main()

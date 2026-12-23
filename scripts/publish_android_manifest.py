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


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--manifest", required=True, type=Path)
    p.add_argument("--release", required=True, type=Path)
    p.add_argument("--current-meta", required=True, type=Path)
    p.add_argument("--output", required=True, type=Path)
    a = p.parse_args()
    candidate = decode(a.manifest.read_bytes())
    release = decode(a.release.read_bytes(), 2_000_000)
    meta = decode(a.current_meta.read_bytes(), 200_000)
    old = decode(base64.b64decode(meta["content"]))
    manifest = validate(candidate, release, old)
    # Idempotent publication: do not mutate a version already published.
    if old == manifest:
        print("Version already in the feed; no change.")
        return
    content = json.dumps(manifest, ensure_ascii=False, indent=2) + "\n"
    payload = {"message": "release: update Android manifest for " + release["tag_name"],
               "branch": "main", "sha": meta["sha"], "content": base64.b64encode(content.encode()).decode()}
    a.output.write_text(json.dumps(payload), encoding="utf-8")
    print("Manifest validated against GitHub release asset digests.")


if __name__ == "__main__":
    main()

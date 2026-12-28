#!/usr/bin/env python3
"""Build SideStore/AltStore source.json for LSCAN."""
import argparse
import datetime
import json
import os


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--ipa", required=True)
    parser.add_argument("--base-url", required=True, help="e.g. https://ani.example.com/scan")
    parser.add_argument("--version", default="1.0")
    parser.add_argument("--date", default=datetime.date.today().isoformat())
    parser.add_argument("--out", default="source.json")
    args = parser.parse_args()

    base = args.base_url.rstrip("/")
    size = os.path.getsize(args.ipa)
    source = {
        "name": "LSCAN",
        "identifier": "com.lscan.source",
        "apps": [
            {
                "name": "LSCAN",
                "bundleIdentifier": "com.lscan.app",
                "developerName": "LSCAN",
                "version": args.version,
                "versionDate": args.date,
                "downloadURL": f"{base}/LSCAN.ipa",
                "localizedDescription": "Quét tài liệu nhanh: Gửi Zalo, Lưu vào Ảnh, Xoá.",
                "iconURL": f"{base}/icon-1024.png",
                "tintColor": "#1FA855",
                "size": size,
            }
        ],
    }
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump(source, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"wrote {args.out} ({size} bytes)")


if __name__ == "__main__":
    main()

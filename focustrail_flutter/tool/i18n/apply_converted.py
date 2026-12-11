#!/usr/bin/env python3
"""把一个「path → 译文」映射回填到内容覆盖层（P6-4 繁体转换的落地步骤）。

用法（在 focustrail_flutter/ 下）：
    node build/i18n/oc/convert.mjs build/i18n/extract/zh_Hant.json build/i18n/converted_zh_Hant.json
    python tool/i18n/apply_converted.py build/i18n/converted_zh_Hant.json zh_Hant

输入结构：{"locale": "zh_Hant", "files": [{"file": "routes.json",
           "entries": [{"path": "[0].name", "zh_Hant": "武功山經典穿越"}]}]}
路径语法与 `tool/i18n.dart extract` 一致：`[0].milestones[1].note`。

只改值、不动键与结构；未列出的路径保持原样（空串仍回退中文基线）。
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SEGMENT = re.compile(r"\[(\d+)\]|\.?([^.[\]]+)")


def set_path(root: object, path: str, value: str) -> bool:
    """按 extract 的路径语法写值；结构不匹配时返回 False。"""
    parts: list[object] = []
    for match in SEGMENT.finditer(path):
        if match.group(1) is not None:
            parts.append(int(match.group(1)))
        else:
            parts.append(match.group(2))

    node = root
    for i, part in enumerate(parts):
        last = i == len(parts) - 1
        if isinstance(part, int):
            if not isinstance(node, list) or part >= len(node):
                return False
            if last:
                node[part] = value
                return True
            node = node[part]
        else:
            if not isinstance(node, dict) or part not in node:
                return False
            if last:
                node[part] = value
                return True
            node = node[part]
    return False


def main() -> None:
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    source = Path(sys.argv[1])
    locale = sys.argv[2]
    payload = json.loads(source.read_text(encoding="utf-8"))

    total = 0
    for doc in payload["files"]:
        target = ROOT / "assets" / "data" / "l10n" / locale / doc["file"]
        if not target.exists():
            sys.exit(f"覆盖层文件不存在：{target}（先跑 dart run tool/i18n.dart scaffold）")
        data = json.loads(target.read_text(encoding="utf-8"))
        written = 0
        for entry in doc["entries"]:
            key = next(k for k in entry if k != "path")
            if set_path(data, entry["path"], entry[key]):
                written += 1
        target.write_text(
            json.dumps(data, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        total += written
        print(f"[apply] {locale}/{doc['file']}: {written} 条")

    print(f"[apply] {locale} 共写入 {total} 条")


if __name__ == "__main__":
    main()

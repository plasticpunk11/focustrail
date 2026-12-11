#!/usr/bin/env python3
"""P5-1 / P5-2：字符集提取 + 字体子集化（docs/i18n-localization-execution-plan.md D9）。

用法（在 focustrail_flutter/ 下）：
    python tool/fonts/subset_fonts.py            # 生成字符集并子集化 6 个字体
    python tool/fonts/subset_fonts.py --charset  # 只生成字符集

源字体放在 build/i18n/fonts-src/（不入库，约 91 MB）：
    NotoSansSC[wght].ttf  NotoSansTC[wght].ttf  NotoSansJP[wght].ttf
    NotoSerifSC[wght].ttf NotoSerifTC[wght].ttf NotoSerifJP[wght].ttf
来源：https://github.com/google/fonts/tree/main/ofl/noto{serif,}sans{jp,tc} 的可变字体
（保留 wght 轴，中间字重不靠合成）。仓库只保留子集产物，避免 41 MB 全量字体入库。

字符集按语言分集（体积约束 ≤ 10 MB）：
    sc = app_zh + app_zh_XA + 内容基线 + GB2312 一级常用字 + 符号
    ja = app_ja + 内容基线 + 假名 + 符号
    tc = app_zh_Hant + 内容基线 + 符号
超出子集的字（用户自定义昵称/标签/日记）由 fontFamilyFallback 链尾的系统字体兜底（D9 第 3 条）。
内容覆盖层（P6）补齐后重跑本脚本即可机械更新字符集。
"""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build" / "i18n"
OUT_DIR = ROOT / "assets" / "fonts"

# UI 常见符号与标点 + 拉丁字母数字（数据里出现过的自然也会被扫到，这里只补必然项）。
EXTRA_CHARS = (
    "·—–…→←↑↓•°×÷±≈≤≥「」『』《》〈〉【】〔〕、。，！？：；“”‘’（）"
    "￥$€£¥%‰©®™✓✔✕✖★☆△▲▽▼○●□■◇◆♪⚠々〆"
    "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
    " !\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~"
)

KANA = "".join(chr(c) for c in range(0x3040, 0x3100)) + "".join(
    chr(c) for c in range(0xFF66, 0xFFA0)
)

CONTENT_FILES = (
    "routes.json",
    "narrative_segments.json",
    "encounters.json",
    "achievements.json",
    "trail_landmarks.json",
    "narrative_generic.json",
    "dayparts.json",
)


def gb2312_level1() -> set[str]:
    """GB2312 一级常用字（3,755 字），程序生成，避免手误与乱码。"""
    chars: set[str] = set()
    for hi in range(0xB0, 0xD8):
        for lo in range(0xA1, 0xFF):
            try:
                chars.add(bytes((hi, lo)).decode("gb2312"))
            except UnicodeDecodeError:
                continue
    return chars


def arb_chars(locale: str) -> set[str]:
    data = json.loads((ROOT / "lib" / "l10n" / "arb" / f"app_{locale}.arb").read_text(encoding="utf-8"))
    chars: set[str] = set()
    for key, value in data.items():
        if key.startswith("@") or not isinstance(value, str):
            continue
        chars.update(value)  # 含 ICU 占位符与拉丁文本
    return chars


def content_chars() -> set[str]:
    chars: set[str] = set()
    for name in CONTENT_FILES:
        path = ROOT / "assets" / "data" / name
        if not path.exists():
            continue
        stack: list[object] = [json.loads(path.read_text(encoding="utf-8"))]
        while stack:
            node = stack.pop()
            if isinstance(node, str):
                chars.update(node)
            elif isinstance(node, dict):
                stack.extend(node.values())
            elif isinstance(node, list):
                stack.extend(node)
    return chars


def native_chars() -> set[str]:
    chars: set[str] = set()
    for pattern, folder in (
        ("*.strings", ROOT / "ios" / "Runner"),
        ("strings.xml", ROOT / "android" / "app" / "src" / "main" / "res"),
    ):
        for path in folder.rglob(pattern):
            chars.update(path.read_text(encoding="utf-8", errors="ignore"))
    return chars


def build_charsets() -> dict[str, set[str]]:
    common = set(EXTRA_CHARS) | native_chars()
    content = content_chars()
    return {
        "sc": common | content | arb_chars("zh") | arb_chars("zh_XA") | gb2312_level1(),
        "ja": common | content | arb_chars("ja") | set(KANA),
        "tc": common | content | arb_chars("zh_Hant"),
    }


def write_charset(charsets: dict[str, set[str]]) -> dict[str, Path]:
    BUILD.mkdir(parents=True, exist_ok=True)
    paths: dict[str, Path] = {}
    for name, chars in charsets.items():
        codepoints = sorted({ord(c) for c in chars})
        out = BUILD / f"charset_{name}.txt"
        out.write_text(
            f"# 由 tool/fonts/subset_fonts.py 生成：{len(codepoints)} 个字符（{name}）\n"
            + ",".join(f"U+{cp:04X}" for cp in codepoints)
            + "\n",
            encoding="utf-8",
        )
        paths[name] = out
    # 中文集的 CJK 部分单独留一份，便于人工核对缺字。
    cjk = sorted({ord(c) for c in charsets["sc"] if 0x3000 <= ord(c) <= 0x9FFF})
    (BUILD / "charset_cjk.txt").write_text(
        "# CJK 部分（子集体积主因）\n" + "".join(chr(cp) for cp in cjk) + "\n",
        encoding="utf-8",
    )
    return paths


SOURCES = [
    ("NotoSansSC", "sc", BUILD / "fonts-src" / "NotoSansSC[wght].ttf"),
    ("NotoSerifSC", "sc", BUILD / "fonts-src" / "NotoSerifSC[wght].ttf"),
    ("NotoSansTC", "tc", BUILD / "fonts-src" / "NotoSansTC[wght].ttf"),
    ("NotoSerifTC", "tc", BUILD / "fonts-src" / "NotoSerifTC[wght].ttf"),
    ("NotoSansJP", "ja", BUILD / "fonts-src" / "NotoSansJP[wght].ttf"),
    ("NotoSerifJP", "ja", BUILD / "fonts-src" / "NotoSerifJP[wght].ttf"),
]


def subset(paths: dict[str, Path]) -> None:
    missing = [p.name for _, _, p in SOURCES if not p.exists()]
    if missing:
        sys.exit(f"缺少源字体：{', '.join(missing)}（见脚本头部来源说明）")

    total = 0
    for family, charset, src in SOURCES:
        out = OUT_DIR / f"{family}-Subset.ttf"
        print(f"[subset] {family} <- {src.name} ({charset})")
        subprocess.run(
            [
                sys.executable,
                "-m",
                "fontTools.subset",
                str(src),
                f"--unicodes-file={paths[charset]}",
                # CJK 不需要 vert/vrt2（本应用无竖排）；保留基本拉丁排版特性。
                "--layout-features=ccmp,locl,mark,mkmk,kern,liga,calt",
                "--name-IDs=1,2,3,4,6",
                "--name-legacy",
                "--no-hinting",
                f"--output-file={out}",
            ],
            check=True,
        )
        size = out.stat().st_size
        total += size
        print(f"[subset]   {out.name}: {size / 1024 / 1024:.2f} MB")
    print(f"[subset] 6 个子集合计 {total / 1024 / 1024:.2f} MB")


def main() -> None:
    charsets = build_charsets()
    paths = write_charset(charsets)
    for name, chars in charsets.items():
        print(f"[charset] {name}: {len(chars)} 个字符 -> {paths[name].relative_to(ROOT)}")
    if "--charset" in sys.argv:
        return
    subset(paths)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Sincroniza as variáveis do OpenPencil (.fig ou editor aberto) para Dart/Flutter.

Uso:
  # Lê direto do arquivo .fig salvo no projeto (padrão):
  python3 scripts/sync_tokens.py

  # Lê direto da aba aberta no OpenPencil (sem precisar salvar antes):
  python3 scripts/sync_tokens.py --live

  # Lê de um arquivo W3C JSON exportado pelo menu "Export as design tokens":
  python3 scripts/sync_tokens.py --from-json caminho/tokens.json
"""

from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_FIG = ROOT / "docs" / "design" / "magic_king_home.fig"
DEFAULT_OUT = ROOT / "lib" / "core" / "theme" / "app_tokens.dart"


def to_camel_case(raw: str) -> str:
    parts = re.split(r"[^A-Za-z0-9]+", raw.strip())
    parts = [p for p in parts if p]
    if not parts:
        return "token"
    first = parts[0]
    first = first[0].lower() + first[1:] if len(first) > 1 else first.lower()
    rest = [p[0].upper() + p[1:] if len(p) > 1 else p.upper() for p in parts[1:]]
    ident = first + "".join(rest)
    if ident[0].isdigit():
        ident = "t" + ident
    return ident


def rgba_to_dart_color(val: dict[str, Any]) -> str:
    r = max(0, min(255, round(float(val.get("r", 0)) * 255)))
    g = max(0, min(255, round(float(val.get("g", 0)) * 255)))
    b = max(0, min(255, round(float(val.get("b", 0)) * 255)))
    a = max(0, min(255, round(float(val.get("a", 1)) * 255)))
    return f"Color(0x{a:02X}{r:02X}{g:02X}{b:02X})"


def hex_to_dart_color(hex_str: str) -> str:
    s = hex_str.strip().lstrip("#")
    if len(s) == 6:
        return f"Color(0xFF{s.upper()})"
    if len(s) == 8:
        # CSS #RRGGBBAA -> Flutter 0xAARRGGBB
        return f"Color(0x{s[6:8].upper()}{s[0:6].upper()})"
    raise ValueError(f"Cor hex inválida: {hex_str}")


def read_from_openpencil(fig_path: Path | None, live: bool) -> dict[str, Any]:
    cmd = ["openpencil", "variables", "--json"]
    if not live and fig_path is not None:
        cmd.insert(2, str(fig_path))
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(
            f"Falha ao executar `{' '.join(cmd)}`:\n{res.stderr.strip() or res.stdout.strip()}"
        )
    return json.loads(res.stdout)


def extract_from_openpencil_json(
    data: dict[str, Any],
) -> tuple[list[tuple[str, str, str]], list[tuple[str, float, str]]]:
    colors: list[tuple[str, str, str]] = []
    numbers: list[tuple[str, float, str]] = []

    for var in data.get("variables", []):
        raw_name = var.get("name", "")
        ident = to_camel_case(raw_name)
        vtype = var.get("type")
        values_by_mode = var.get("valuesByMode") or {}
        first_mode_val = next(iter(values_by_mode.values()), None)

        if vtype == "COLOR":
            if isinstance(first_mode_val, dict) and "r" in first_mode_val:
                dart_color = rgba_to_dart_color(first_mode_val)
            elif isinstance(var.get("value"), str):
                dart_color = hex_to_dart_color(var["value"])
            else:
                continue
            colors.append((ident, dart_color, raw_name))
        elif vtype == "FLOAT":
            val = first_mode_val if isinstance(first_mode_val, (int, float)) else var.get("value")
            if isinstance(val, (int, float)):
                numbers.append((ident, float(val), raw_name))

    return colors, numbers


def extract_from_w3c_json(
    data: dict[str, Any],
) -> tuple[list[tuple[str, str, str]], list[tuple[str, float, str]]]:
    colors: list[tuple[str, str, str]] = []
    numbers: list[tuple[str, float, str]] = []

    def walk(node: dict[str, Any], prefix: list[str]) -> None:
        if "$value" in node:
            raw_name = "/".join(prefix)
            ident = to_camel_case(raw_name)
            vtype = node.get("$type", "")
            val = node["$value"]
            if vtype == "color" and isinstance(val, str) and val.startswith("#"):
                colors.append((ident, hex_to_dart_color(val), raw_name))
            elif vtype == "color" and isinstance(val, dict) and "hex" in val:
                colors.append((ident, hex_to_dart_color(val["hex"]), raw_name))
            elif isinstance(val, (int, float)):
                numbers.append((ident, float(val), raw_name))
            elif isinstance(val, dict) and isinstance(val.get("value"), (int, float)):
                numbers.append((ident, float(val["value"]), raw_name))
            return
        for k, v in node.items():
            if not k.startswith("$") and isinstance(v, dict):
                walk(v, prefix + [k])

    walk(data, [])
    return colors, numbers


def generate_dart(
    colors: list[tuple[str, str, str]],
    numbers: list[tuple[str, float, str]],
    source_label: str,
) -> str:
    lines = [
        "// GENERATED CODE - DO NOT MODIFY BY HAND.",
        f"// Fonte: {source_label}",
        "// Para atualizar: python3 scripts/sync_tokens.py (ou --live com o OpenPencil aberto)",
        "",
        "import 'package:flutter/material.dart';",
        "",
        "/// Cores sincronizadas automaticamente das variáveis do OpenPencil.",
        "abstract final class AppTokenColors {",
    ]
    for ident, dart_color, raw_name in colors:
        lines.append(f"  /// Token OpenPencil: `{raw_name}`")
        lines.append(f"  static const Color {ident} = {dart_color};")
    lines += [
        "}",
        "",
        "/// Medidas (raios, bordas e espaçamentos) sincronizadas do OpenPencil.",
        "abstract final class AppTokenNumbers {",
    ]
    for ident, val, raw_name in numbers:
        val_str = f"{val:.1f}" if val.is_integer() else f"{val:g}"
        lines.append(f"  /// Token OpenPencil: `{raw_name}`")
        lines.append(f"  static const double {ident} = {val_str};")
    lines += ["}", ""]
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Sync OpenPencil variables to Flutter Dart tokens.")
    parser.add_argument("--fig", type=Path, default=DEFAULT_FIG, help="Caminho do arquivo .fig")
    parser.add_argument("--live", action="store_true", help="Lê da aba ativa do OpenPencil aberto")
    parser.add_argument("--from-json", type=Path, help="Lê de um arquivo W3C Design Tokens JSON")
    parser.add_argument("-o", "--out", type=Path, default=DEFAULT_OUT, help="Arquivo Dart de saída")
    args = parser.parse_args()

    if args.from_json:
        raw = json.loads(args.from_json.read_text(encoding="utf-8"))
        colors, numbers = extract_from_w3c_json(raw)
        source_label = str(args.from_json)
    else:
        raw = read_from_openpencil(args.fig, args.live)
        colors, numbers = extract_from_openpencil_json(raw)
        source_label = "OpenPencil (live tab)" if args.live else str(args.fig.relative_to(ROOT))

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(generate_dart(colors, numbers, source_label), encoding="utf-8")
    print(f"✓ Gerado {args.out.relative_to(ROOT)} ({len(colors)} cores, {len(numbers)} medidas)")
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Bundles FluentRemake/*.lua into a single self-contained FluentRemake.lua file."""

import os
import re

ROOT = os.path.dirname(os.path.abspath(__file__))
OUT_PATH = os.path.join(os.path.dirname(ROOT), "FluentRemake.lua")

# Collect all .lua files relative to ROOT
modules = {}
for dirpath, _, filenames in os.walk(ROOT):
    for fname in sorted(filenames):
        if not fname.endswith(".lua"):
            continue
        full = os.path.join(dirpath, fname)
        rel = os.path.relpath(full, ROOT).replace("\\", "/")
        mod_id = rel[:-4]  # strip .lua
        with open(full, "r", encoding="utf-8") as f:
            modules[mod_id] = f.read()


def resolve_require(current_mod_id, expr):
    parts = [p for p in expr.split(".") if p]
    if not parts or parts[0] != "script":
        return None
    if current_mod_id == "init":
        cur_parts = []
    else:
        cur_parts = current_mod_id.split("/")[:-1]
    for token in parts[1:]:
        if token == "Parent":
            if cur_parts:
                cur_parts.pop()
        else:
            cur_parts.append(token)
    target = "/".join(cur_parts)
    if target in modules:
        return target
    return None


REQ_RE = re.compile(r"require\((script(?:\.[A-Za-z0-9_]+)+)\)")


def rewrite_source(mod_id, src):
    def repl(match):
        resolved = resolve_require(mod_id, match.group(1))
        if resolved:
            return f'__require("{resolved}")'
        return match.group(0)

    return REQ_RE.sub(repl, src)


lines = [
    "--[[",
    "    FluentRemake v2.0.0 (Bundled Single-File Build)",
    "    Modular Roblox Luau UI Framework",
    "]]",
    "",
    "local __modules = {}",
    "local __cache = {}",
    "",
    "local function __require(id)",
    "\tif __cache[id] ~= nil then",
    "\t\treturn __cache[id]",
    "\tend",
    "\tlocal loader = __modules[id]",
    "\tif not loader then",
    '\t\terror("[FluentRemake] Missing bundled module: " .. tostring(id))',
    "\tend",
    "\tlocal res = loader()",
    "\t__cache[id] = res",
    "\treturn res",
    "end",
    "",
]

for mod_id in sorted(modules.keys()):
    if mod_id == "init":
        continue
    rewritten = rewrite_source(mod_id, modules[mod_id])
    lines.append(f'__modules["{mod_id}"] = function()')
    for line in rewritten.splitlines():
        lines.append("\t" + line if line else "")
    lines.append("end")
    lines.append("")

lines.append("-- Entry point (init)")
lines.append(rewrite_source("init", modules["init"]))

with open(OUT_PATH, "w", encoding="utf-8") as out:
    out.write("\n".join(lines) + "\n")

print(f"Bundled {len(modules)} modules -> {OUT_PATH}")

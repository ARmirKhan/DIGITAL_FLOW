#!/usr/bin/env python3
# -*- coding: utf-8 -*-

#python3 compare_ports.py old.v new.v


import re
import sys
import argparse
from dataclasses import dataclass
from typing import Dict, List, Optional, Tuple


@dataclass
class PortInfo:
    name: str
    direction: str          # input / output
    width_text: str         # e.g. [31:0], [DATA_W-1:0], or ""
    width_value: Optional[int]  # numeric width, None if parameterized
    parameterized: bool


def strip_comments(text: str) -> str:
    """Remove // and /* */ comments."""
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//.*?$", "", text, flags=re.M)
    return text


def strip_attributes(text: str) -> str:
    """Remove Verilog attributes: (* ... *)."""
    return re.sub(r"\(\*.*?\*\)", "", text, flags=re.S)


def split_top_level_commas(s: str) -> List[str]:
    """
    Split by commas not inside (), [], {}.
    Useful for port lists and multi-port declarations.
    """
    parts = []
    buf = []

    paren = 0
    bracket = 0
    brace = 0
    in_string = False
    escape = False

    for ch in s:
        if in_string:
            buf.append(ch)
            if escape:
                escape = False
            elif ch == "\\":
                escape = True
            elif ch == '"':
                in_string = False
            continue

        if ch == '"':
            in_string = True
            buf.append(ch)
            continue

        if ch == "(":
            paren += 1
        elif ch == ")":
            paren -= 1
        elif ch == "[":
            bracket += 1
        elif ch == "]":
            bracket -= 1
        elif ch == "{":
            brace += 1
        elif ch == "}":
            brace -= 1

        if ch == "," and paren == 0 and bracket == 0 and brace == 0:
            item = "".join(buf).strip()
            if item:
                parts.append(item)
            buf = []
        else:
            buf.append(ch)

    item = "".join(buf).strip()
    if item:
        parts.append(item)

    return parts


def strip_assignment(s: str) -> str:
    """
    Remove assignment after top-level '='.
    Example:
        output logic [3:0] a = 4'b0
    becomes:
        output logic [3:0] a
    """
    buf = []
    paren = 0
    bracket = 0
    brace = 0

    for ch in s:
        if ch == "(":
            paren += 1
        elif ch == ")":
            paren -= 1
        elif ch == "[":
            bracket += 1
        elif ch == "]":
            bracket -= 1
        elif ch == "{":
            brace += 1
        elif ch == "}":
            brace -= 1

        if ch == "=" and paren == 0 and bracket == 0 and brace == 0:
            break

        buf.append(ch)

    return "".join(buf).strip()


def is_parameterized_width(width_text: str) -> bool:
    """
    Treat width as parameterized if it contains alphabetic chars,
    macro backtick, '$', or quote-based Verilog literals.
    """
    if not width_text:
        return False

    if "`" in width_text or "$" in width_text or "'" in width_text:
        return True

    # Any identifier-like letter means parameter/type expression.
    if re.search(r"[A-Za-z_]", width_text):
        return True

    return False


def safe_eval_int_expr(expr: str) -> Optional[int]:
    """
    Evaluate simple numeric expressions such as:
        31
        32-1
        2*8-1
        (64/2)-1

    Only digits and arithmetic operators are allowed.
    """
    expr = expr.strip()

    if not re.fullmatch(r"[0-9\s\+\-\*/\(\)]+", expr):
        return None

    try:
        value = eval(expr, {"__builtins__": None}, {})
        return int(value)
    except Exception:
        return None


def calc_width(width_text: str) -> Tuple[Optional[int], bool]:
    """
    Convert packed dimensions to numeric width when possible.

    Examples:
        ""              -> 1, False
        "[31:0]"        -> 32, False
        "[0:31]"        -> 32, False
        "[2*8-1:0]"     -> 16, False
        "[DATA_W-1:0]"  -> None, True
    """
    width_text = width_text.strip()

    if not width_text:
        return 1, False

    if is_parameterized_width(width_text):
        return None, True

    dims = re.findall(r"\[([^\]]+)\]", width_text)
    if not dims:
        return 1, False

    total_width = 1

    for dim in dims:
        dim = dim.strip()

        if ":" not in dim:
            # Rare case: [N], cannot reliably treat as packed width.
            return None, True

        msb_expr, lsb_expr = dim.split(":", 1)

        msb = safe_eval_int_expr(msb_expr)
        lsb = safe_eval_int_expr(lsb_expr)

        if msb is None or lsb is None:
            return None, True

        total_width *= abs(msb - lsb) + 1

    return total_width, False


def extract_last_identifier(s: str) -> Optional[Tuple[str, int, int]]:
    """
    Extract last Verilog-like identifier.

    Supports normal identifiers:
        data_o
        axi_valid

    Escaped identifiers are only lightly supported.
    """
    # Normal identifier or escaped identifier.
    pattern = r"(\\[^\s,;\)\]]+|[A-Za-z_][A-Za-z0-9_$]*)"
    matches = list(re.finditer(pattern, s))

    if not matches:
        return None

    m = matches[-1]
    name = m.group(1).strip()

    return name, m.start(), m.end()


def parse_port_item(
    item: str,
    direction: str,
    inherit_width_text: Optional[str] = None
) -> Optional[PortInfo]:
    """
    Parse one port item.

    Examples:
        wire [31:0] data_i
        logic valid_o
        ready_o
    """
    item = strip_assignment(item)
    item = item.strip().rstrip(",;").strip()

    # Remove leading direction if present.
    item = re.sub(r"^(input|output|inout)\b", "", item).strip()

    if not item:
        return None

    ident = extract_last_identifier(item)
    if ident is None:
        return None

    name, start, _ = ident
    prefix = item[:start]

    # Width is the packed dimension before the port name.
    dims = re.findall(r"\[[^\]]+\]", prefix)
    width_text = "".join(dims).strip()

    if not width_text and inherit_width_text is not None:
        width_text = inherit_width_text

    width_value, parameterized = calc_width(width_text)

    return PortInfo(
        name=name,
        direction=direction,
        width_text=width_text,
        width_value=width_value,
        parameterized=parameterized,
    )


def add_port(
    ports: Dict[str, PortInfo],
    port: PortInfo,
    duplicate_warnings: List[str]
) -> None:
    if port.name in ports:
        old = ports[port.name]
        duplicate_warnings.append(
            f"Duplicate port declaration: {port.name}, "
            f"old={old.direction} {old.width_text}, "
            f"new={port.direction} {port.width_text}"
        )

    ports[port.name] = port


def match_paren(text: str, open_idx: int) -> Optional[int]:
    """
    Given index of '(', find matching ')'.
    """
    depth = 0
    in_string = False
    escape = False

    for i in range(open_idx, len(text)):
        ch = text[i]

        if in_string:
            if escape:
                escape = False
            elif ch == "\\":
                escape = True
            elif ch == '"':
                in_string = False
            continue

        if ch == '"':
            in_string = True
            continue

        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return i

    return None


def find_module_blocks(text: str) -> List[Tuple[str, str]]:
    """
    Return list of (module_name, module_text).
    """
    blocks = []

    module_iter = list(re.finditer(r"\bmodule\s+([A-Za-z_][A-Za-z0-9_$]*)", text))

    for idx, m in enumerate(module_iter):
        name = m.group(1)
        start = m.start()

        end_m = re.search(r"\bendmodule\b", text[start:], flags=re.S)
        if not end_m:
            continue

        end = start + end_m.end()
        blocks.append((name, text[start:end]))

    return blocks


def extract_ansi_port_list(module_text: str) -> Tuple[str, int]:
    """
    Extract ANSI-style module port list.

    Returns:
        port_list_text, body_start_index
    """
    m = re.search(r"\bmodule\s+([A-Za-z_][A-Za-z0-9_$]*)", module_text)
    if not m:
        return "", 0

    idx = m.end()

    # Skip whitespace.
    while idx < len(module_text) and module_text[idx].isspace():
        idx += 1

    # Optional parameter list: #(...)
    if idx < len(module_text) and module_text[idx] == "#":
        idx += 1
        while idx < len(module_text) and module_text[idx].isspace():
            idx += 1

        if idx < len(module_text) and module_text[idx] == "(":
            close_idx = match_paren(module_text, idx)
            if close_idx is None:
                return "", 0
            idx = close_idx + 1

    while idx < len(module_text) and module_text[idx].isspace():
        idx += 1

    if idx >= len(module_text) or module_text[idx] != "(":
        return "", idx

    close_idx = match_paren(module_text, idx)
    if close_idx is None:
        return "", idx

    port_list = module_text[idx + 1:close_idx]

    semicolon_idx = module_text.find(";", close_idx)
    if semicolon_idx == -1:
        body_start = close_idx + 1
    else:
        body_start = semicolon_idx + 1

    return port_list, body_start


def parse_ansi_ports(port_list: str, ports: Dict[str, PortInfo], duplicate_warnings: List[str]) -> None:
    items = split_top_level_commas(port_list)

    current_direction = None
    current_width_text = None

    for item in items:
        item = item.strip()
        if not item:
            continue

        m = re.match(r"^(input|output|inout)\b\s*(.*)$", item, flags=re.S)
        if m:
            direction = m.group(1)
            rest = m.group(2).strip()

            if direction not in ("input", "output"):
                current_direction = None
                current_width_text = None
                continue

            port = parse_port_item(rest, direction)

            if port is not None:
                add_port(ports, port, duplicate_warnings)
                current_direction = direction
                current_width_text = port.width_text
            else:
                current_direction = direction
                current_width_text = None

        else:
            # Same declaration continued:
            # input wire [31:0] a,
            #                   b,
            if current_direction in ("input", "output"):
                port = parse_port_item(item, current_direction, current_width_text)
                if port is not None:
                    add_port(ports, port, duplicate_warnings)


def parse_body_ports(body_text: str, ports: Dict[str, PortInfo], duplicate_warnings: List[str]) -> None:
    """
    Parse non-ANSI declarations inside module body.

    Examples:
        input clk;
        input [31:0] data_i;
        output reg valid_o;
        output [7:0] a, b, c;
    """
    pattern = re.compile(r"^\s*(input|output)\b(.*?);", flags=re.M | re.S)

    for m in pattern.finditer(body_text):
        direction = m.group(1)
        rest = m.group(2).strip()

        items = split_top_level_commas(rest)

        inherit_width_text = None

        for idx, item in enumerate(items):
            port = parse_port_item(item, direction, inherit_width_text)

            if port is None:
                continue

            if idx == 0:
                inherit_width_text = port.width_text

            add_port(ports, port, duplicate_warnings)


def parse_ports_from_file(path: str, module_name: Optional[str] = None) -> Tuple[Dict[str, PortInfo], List[str], str]:
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        text = f.read()

    text = strip_comments(text)
    text = strip_attributes(text)

    modules = find_module_blocks(text)
    if not modules:
        raise RuntimeError(f"No module found in {path}")

    selected_module_name = None
    selected_module_text = None

    if module_name:
        for name, mtext in modules:
            if name == module_name:
                selected_module_name = name
                selected_module_text = mtext
                break

        if selected_module_text is None:
            found = ", ".join(name for name, _ in modules)
            raise RuntimeError(
                f"Module '{module_name}' not found in {path}. Found modules: {found}"
            )
    else:
        selected_module_name, selected_module_text = modules[0]

    ports: Dict[str, PortInfo] = {}
    duplicate_warnings: List[str] = []

    ansi_port_list, body_start = extract_ansi_port_list(selected_module_text)

    if ansi_port_list:
        parse_ansi_ports(ansi_port_list, ports, duplicate_warnings)

    body_text = selected_module_text[body_start:]
    parse_body_ports(body_text, ports, duplicate_warnings)

    return ports, duplicate_warnings, selected_module_name


def width_display(p: PortInfo) -> str:
    if not p.width_text:
        return "scalar(1)"

    if p.parameterized:
        return f"{p.width_text}(PARAM_SKIP)"

    return f"{p.width_text}({p.width_value})"


def print_port(p: PortInfo, prefix: str = "  ") -> None:
    print(f"{prefix}{p.direction:6s} {width_display(p):24s} {p.name}")


def compare_ports(file1: str, file2: str, module_name: Optional[str] = None) -> None:
    ports1, warnings1, mod1 = parse_ports_from_file(file1, module_name)
    ports2, warnings2, mod2 = parse_ports_from_file(file2, module_name)

    names1 = set(ports1.keys())
    names2 = set(ports2.keys())

    added = sorted(names2 - names1)
    deleted = sorted(names1 - names2)

    common = sorted(names1 & names2)

    direction_changed = []
    width_changed = []
    width_skipped = []

    for name in common:
        p1 = ports1[name]
        p2 = ports2[name]

        if p1.direction != p2.direction:
            direction_changed.append(name)

        if p1.parameterized or p2.parameterized:
            width_skipped.append(name)
            continue

        if p1.width_value != p2.width_value:
            width_changed.append(name)

    print("=" * 80)
    print("Compare Verilog input/output ports")
    print("=" * 80)
    print(f"OLD file : {file1}")
    print(f"NEW file : {file2}")
    print(f"OLD module: {mod1}")
    print(f"NEW module: {mod2}")
    print(f"OLD port count: {len(ports1)}")
    print(f"NEW port count: {len(ports2)}")
    print()

    if warnings1 or warnings2:
        print("[WARN] Duplicate declarations found")
        for w in warnings1:
            print(f"  {file1}: {w}")
        for w in warnings2:
            print(f"  {file2}: {w}")
        print()

    print("=" * 80)
    print(f"[ADDED] Ports added in {file2}")
    print("=" * 80)
    if added:
        for name in added:
            print_port(ports2[name])
    else:
        print("  None")
    print()

    print("=" * 80)
    print(f"[DELETED] Ports removed from {file2}")
    print("=" * 80)
    if deleted:
        for name in deleted:
            print_port(ports1[name])
    else:
        print("  None")
    print()

    print("=" * 80)
    print("[DIRECTION_CHANGED] Ports with input/output direction changed")
    print("=" * 80)
    if direction_changed:
        for name in direction_changed:
            p1 = ports1[name]
            p2 = ports2[name]
            print(f"  {name}: {p1.direction} -> {p2.direction}")
    else:
        print("  None")
    print()

    print("=" * 80)
    print("[WIDTH_CHANGED] Ports with numeric width changed")
    print("=" * 80)
    if width_changed:
        for name in width_changed:
            p1 = ports1[name]
            p2 = ports2[name]
            print(
                f"  {name}: "
                f"{p1.direction} {width_display(p1)} "
                f"-> "
                f"{p2.direction} {width_display(p2)}"
            )
    else:
        print("  None")
    print()

    print("=" * 80)
    print("[WIDTH_SKIPPED] Ports skipped because width is parameterized")
    print("=" * 80)
    if width_skipped:
        for name in width_skipped:
            p1 = ports1[name]
            p2 = ports2[name]
            print(
                f"  {name}: "
                f"{width_display(p1)} -> {width_display(p2)}"
            )
    else:
        print("  None")
    print()


def main():
    parser = argparse.ArgumentParser(
        description="Compare input/output port differences between two Verilog files."
    )

    parser.add_argument("old_file", help="Old Verilog file, e.g. top_1.v")
    parser.add_argument("new_file", help="New Verilog file, e.g. top_2.v")
    parser.add_argument(
        "-m",
        "--module",
        default=None,
        help="Optional module name. If not set, the first module in each file is used."
    )

    args = parser.parse_args()

    compare_ports(args.old_file, args.new_file, args.module)


if __name__ == "__main__":
    main()

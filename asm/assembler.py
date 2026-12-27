#!/usr/bin/env python3
"""Trinh hop ngu nho cho tap lenh cua CPU.
Cach dung: python assembler.py program.s program.dat
Tao program.dat (64 dong hex, nap vao IMEM) va program.lst (doi chieu ma may).
"""
import re
import sys

DEPTH = 64
CMD = {"AND": 0, "SUB": 2, "ADD": 4, "ORR": 12}
COND = {c: i for i, c in enumerate(
    "EQ NE CS CC MI PL VS VC HI LS GE LT GT LE AL".split())}
COND.update(HS=2, LO=3)
COND[""] = 14


def reg(t):
    t = {"PC": "R15", "LR": "R14", "SP": "R13"}.get(t, t)
    if not re.fullmatch(r"R(\d|1[0-5])", t):
        raise ValueError(f"thanh ghi khong hop le: {t}")
    return int(t[1:])


def imm(t, limit):
    v = int(t.lstrip("#"), 0)
    if not 0 <= v < limit:
        raise ValueError(f"hang so {v} ngoai khoang 0..{limit - 1}")
    return v


def encode(text, addr, labels):
    op, _, rest = text.partition(" ")
    rest = rest.replace(" ", "")
    m = re.fullmatch(r"(ADD|SUB|AND|ORR)(S?)([A-Z]{2})?(S?)", op)
    if m and (m[3] or "") in COND:
        rd, rn, src2 = rest.split(",")
        s = 1 if m[2] or m[4] else 0
        w = COND[m[3] or ""] << 28 | CMD[m[1]] << 21 | s << 20
        w |= reg(rn) << 16 | reg(rd) << 12
        return w | (1 << 25 | imm(src2, 256) if src2[0] == "#" else reg(src2))
    m = re.fullmatch(r"(LDR|STR)([A-Z]{2})?", op)
    if m and (m[2] or "") in COND:
        a = re.fullmatch(r"(\w+),\[(\w+)(?:,(#\w+))?\]", rest)
        if not a:
            raise ValueError("chi ho tro dang [Rn, #offset duong]")
        w = COND[m[2] or ""] << 28 | 0x05800000 | (m[1] == "LDR") << 20
        return w | reg(a[2]) << 16 | reg(a[1]) << 12 | imm(a[3] or "#0", 4096)
    m = re.fullmatch(r"B([A-Z]{2})?", op)
    if m and (m[1] or "") in COND:
        if rest not in labels:
            raise ValueError(f"khong tim thay nhan {rest}")
        off = (labels[rest] - addr - 8) >> 2
        return COND[m[1] or ""] << 28 | 0x0A000000 | off & 0xFFFFFF
    raise ValueError(f"lenh khong ho tro: {text}")


def assemble(source):
    labels, code = {}, []
    for no, raw in enumerate(source.splitlines(), 1):
        line = re.sub(r"\s+", " ", raw.split("@")[0]).strip().upper()
        m = re.match(r"(\w+): ?", line)
        if m:
            labels[m[1]] = 4 * len(code)
            line = line[m.end():]
        if line:
            code.append((no, line))
    if len(code) > DEPTH:
        sys.exit(f"Chuong trinh dai {len(code)} lenh, IMEM chi co {DEPTH}")
    out = []
    for i, (no, line) in enumerate(code):
        try:
            out.append((4 * i, encode(line, 4 * i, labels), line))
        except ValueError as e:
            sys.exit(f"Dong {no}: {e}")
    return out


if __name__ == "__main__":
    src, dat = sys.argv[1:3]
    prog = assemble(open(src, encoding="utf-8").read())
    words = [w for _, w, _ in prog] + [0] * (DEPTH - len(prog))
    with open(dat, "w", newline="\n") as f:
        f.writelines(f"{w:08X}\n" for w in words)
    with open(re.sub(r"\.\w+$", "", dat) + ".lst", "w", newline="\n") as f:
        f.writelines(f"{a:02X}  {w:08X}  {t}\n" for a, w, t in prog)
    print(f"OK: {len(prog)} lenh -> {dat}")

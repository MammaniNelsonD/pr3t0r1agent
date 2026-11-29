#!/usr/bin/env python3
"""
============================================================
PR3T0R1AGENT - Surgical ASCII Banner & Branding Patcher  v2
by P4IM0N - Security Research Lab Platform
============================================================
Parchea el binario de OpenCode in-place con el branding de PR3T0R1Agent:

  1. CLI Logo (var O)
  2. TUI Home Screen Banner (chunk var _)
  3. Session Resume Splash (var vn)
  4. Quick Suggestions (WD normal & shell)

NOVEDAD v2 (por que el banner volvio al de OpenCode):
  Cuando OpenCode se actualiza, los patrones de bytes exactos cambian
  (nombres de variables, logo nuevo, otro minificado) y el parche viejo
  hacia "pattern not found" -> se quedaba el banner original.
  Ahora, si el patron exacto no aparece, hay un FALLBACK ESTRUCTURAL que
  busca cualquier objeto {left:[...],right:[...]} con arte ASCII dentro del
  binario y reemplaza SOLO el contenido de los arrays por el banner completo
  (sin partirlo: la columna derecha queda vacia y los offsets se recalculan).

Uso:
  sudo python3 scripts/patch-banner.py                # parchear
  sudo python3 scripts/patch-banner.py --diagnose     # solo diagnostico
  sudo python3 scripts/patch-banner.py banner.txt     # ASCII propio

Seguridad:
  - Nunca toca el binario si el resultado no pasa `opencode --version`.
  - Guarda <binario>.original.bak la primera vez.
  - Es idempotente: si ya esta parcheado, lo detecta y no hace nada.
"""

import json
import os
import shutil
import subprocess
import sys

DEFAULT_LEFT = [
    "████  ████  ████  █████  ███  ████ ",
    "█   █ █   █     █   █   █   █ █   █",
    "████  ████   ███    █   █   █ ████ ",
    "█     █  █      █   █   █   █ █  █ ",
    "█     █   █ ████    █    ███  █   █",
]

DEFAULT_RIGHT = [
    "  █    ███   ███  █████ █   █ █████ ",
    " ██   █   █ █     █     ██  █   █   ",
    "  █   █████ █  ██ ████  █ █ █   █   ",
    "  █   █   █ █   █ █     █  ██   █   ",
    " ███  █   █  ███  █████ █   █   █   ",
]

# --- patrones exactos (builds viejos de OpenCode) -------------------------
T1_PATTERN = b"var O=[\"\\u2800                                \\u2584     \",\"\\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2584 \\u2588\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588\",\"\\u2588  \\u2588 \\u2588  \\u2588 \\u2588\\u2580\\u2580\\u2580 \\u2588  \\u2588 \\u2588    \\u2588  \\u2588 \\u2588  \\u2588 \\u2588\\u2580\\u2580\\u2580\",\"\\u2580\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580  \\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580\"]"
T2_PATTERN = b"var _={left:[\"                   \",\"\\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2584\",\"\\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^ \\u2588__\\u2588\",\"\\u2580\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580~~\\u2580\"],right:[\"             \\u2584     \",\"\\u2588\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588\",\"\\u2588___ \\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^\",\"\\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580\"]}"
T3_PATTERN = b"var vn={left:[\"                   \",\"\\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2584\",\"\\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^ \\u2588__\\u2588\",\"\\u2580\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580~~\\u2580\"],right:[\"             \\u2584     \",\"\\u2588\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588\",\"\\u2588___ \\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^\",\"\\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580\"]}"
T4_PATTERN = b"WD={normal:[\"Fix a TODO in the codebase\",\"What is the tech stack of this project?\",\"Fix broken tests\"],shell:[\"ls -la\",\"git status\",\"pwd\"]}"

PATCHED_MARK = b'.map(s=>s.replace(/X/g,"\\u2588")'

# Debajo de esto el array no es el banner grande sino un logo/widget compacto
MIN_ART_BYTES = 100


def find_binaries():
    paths = [
        os.path.expanduser("~/.opencode/bin/opencode"),
        "/root/.opencode/bin/opencode",
        "/home/kali/.opencode/bin/opencode",
        "/usr/local/bin/opencode",
        "/usr/bin/opencode",
        "/opt/opencode/bin/opencode",
    ]
    which_bin = shutil.which("opencode")
    if which_bin:
        paths.append(which_bin)

    unique = []
    for p in paths:
        if os.path.isfile(p) and os.path.realpath(p) not in [os.path.realpath(u) for u in unique]:
            unique.append(p)
    return unique


# ---------------------------------------------------------------- utilidades
def _skip_string(buf, i):
    """i apunta a la comilla de apertura. Devuelve el indice siguiente al cierre."""
    n = len(buf)
    i += 1
    while i < n:
        c = buf[i:i + 1]
        if c == b"\\":
            i += 2
            continue
        if c == b'"':
            return i + 1
        i += 1
    return -1


def find_array_end(buf, start):
    """start apunta a '['. Devuelve el indice siguiente al ']' que lo cierra."""
    depth = 0
    i = start
    n = len(buf)
    while i < n:
        c = buf[i:i + 1]
        if c == b'"':
            i = _skip_string(buf, i)
            if i < 0:
                return -1
            continue
        if c == b"[":
            depth += 1
        elif c == b"]":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    return -1


def build_array(lines, target_len):
    """Serializa `lines` como array JS y lo rellena a exactamente target_len.

    El tamaño NO puede cambiar: el binario es un ejecutable standalone de Bun y
    si el blob embebido cambia de largo, Bun pierde la app y muestra su propio
    help (eso fue lo que paso al aplicar el banner sin rellenar).
    """
    base = json.dumps(lines, ensure_ascii=False).encode("utf-8")
    if len(base) > target_len:
        return None
    extra = target_len - len(base)
    if extra:
        n = len(lines)
        per, rem = divmod(extra, n)
        lines = [l + " " * (per + (1 if i < rem else 0)) for i, l in enumerate(lines)]
        base = json.dumps(lines, ensure_ascii=False).encode("utf-8")
    return base if len(base) == target_len else None


def patch_structural(data, left_lines, right_lines, report):
    """Fallback: busca {left:[...],right:[...]} y reemplaza el contenido.

    Se reemplaza el contenido manteniendo el largo exacto de cada array: el
    binario es un standalone de Bun y cambiar su tamaño lo deja sin app (Bun
    imprime su help). Si el banner no entra entero, se parte en dos columnas.
    Antes ademas se escribian las "X" literales, que era lo que se veia.
    """
    patched = 0
    cursor = 0
    marker = b'left:['
    while True:
        pos = data.find(marker, cursor)
        if pos < 0:
            break
        cursor = pos + len(marker)
        open_br = pos + len(b"left:")
        end_left = find_array_end(data, open_br)
        if end_left < 0:
            continue

        rpos = data.find(b"right:[", end_left)
        if rpos < 0 or rpos - end_left > 200:
            continue
        open_right = rpos + len(b"right:")
        end_right = find_array_end(data, open_right)
        if end_right < 0:
            continue

        old_left = end_left - open_br
        old_right = end_right - open_right

        # Los arrays chicos son otros widgets (logo compacto, placeholders):
        # meterles un banner de 5 lineas romperia su layout.
        if old_left < MIN_ART_BYTES:
            report.append(
                "    [i] objeto en offset %d ignorado (array de %d bytes, no es el banner)"
                % (pos, old_left)
            )
            continue

        new_left = build_array(left_lines, old_left)
        # Columna derecha vacia, misma cantidad de lineas para no tocar la altura
        new_right = build_array([""] * len(left_lines), old_right)
        modo = "completo"
        if new_left is None or new_right is None:
            # No entra entero: partir el arte en dos columnas
            halves_l = [l[:(len(l) + 1) // 2] for l in left_lines]
            halves_r = [l[(len(l) + 1) // 2:] for l in left_lines]
            new_left = build_array(halves_l, old_left)
            new_right = build_array(halves_r, old_right)
            modo = "partido"
        if new_left is None or new_right is None:
            report.append(
                "    [!] objeto en offset %d: no entra el banner (%d bytes libres)"
                % (pos, old_left)
            )
            continue

        data[open_br:end_left] = new_left
        data[open_right:end_right] = new_right

        patched += 1
        cursor = open_right + len(new_right)
        report.append(
            "    [✓] banner %s en offset %d (izq %d→%d, der %d→%d)"
            % (modo, pos, old_left, len(new_left), old_right, len(new_right))
        )

    return patched


def patch_binary(binary_path, left_lines, right_lines, diagnose=False):
    print("[*] Binario: %s" % binary_path)
    st = os.stat(binary_path)
    print("    tamaño: %d bytes · modificado: %s" % (st.st_size, __import__("datetime").datetime.fromtimestamp(st.st_mtime).isoformat(timespec="seconds")))

    bak_path = binary_path + ".original.bak"
    if os.path.exists(bak_path):
        print("    backup: %s" % bak_path)
        source = bak_path
    else:
        print("    backup: (todavía no existe)")
        source = binary_path if diagnose else None
        if not diagnose:
            shutil.copyfile(binary_path, bak_path)
            print("    [✓] backup creado")
            source = bak_path

    with open(source, "rb") as f:
        data = bytearray(f.read())
    src_len = len(data)

    found = {
        "T1 (logo CLI)": data.find(T1_PATTERN) != -1,
        "T2 (banner home TUI)": data.find(T2_PATTERN) != -1,
        "T3 (resume)": data.find(T3_PATTERN) != -1,
        "T4 (sugerencias)": data.find(T4_PATTERN) != -1,
        "ya parcheado (marca X)": data.find(PATCHED_MARK) != -1,
        "estructura left/right": data.find(b"left:[") != -1,
    }
    for k, v in found.items():
        print("    %-24s %s" % (k, "OK" if v else "AUSENTE"))

    if diagnose:
        return 0

    # ---- 1) camino exacto (mismo que v1) --------------------------------
    left_x = [l.replace("█", "X") for l in left_lines]
    right_x = [r.replace("█", "X") for r in right_lines]
    full_x = ["%s %s" % (l, r) for l, r in zip(left_x, right_x)]

    def exact(pattern, code, name):
        if code is None:
            print("    [!] %s: no entra el banner (patrón más corto que el reemplazo)" % name)
            return False
        pos = data.find(pattern)
        if pos < 0:
            return False
        pad = len(pattern) - len(code)
        if pad < 4:
            print("    [!] %s: patrón demasiado corto" % name)
            return False
        data[pos:pos + len(pattern)] = code + b"/*" + b" " * (pad - 4) + b"*/"
        print("    [✓] %s parcheado (patrón exacto)" % name)
        return True

    t1 = ("var O=%s.map(s=>s.replace(/X/g,\"\\u2588\"))" % json.dumps(full_x)).encode()
    t2 = ("var _={left:%s.map(s=>s.replace(/X/g,\"\\u2588\")),right:%s.map(s=>s.replace(/X/g,\"\\u2588\"))}"
          % (json.dumps(left_x), json.dumps(right_x))).encode()
    t3 = ("var vn={left:%s.map(s=>s.replace(/X/g,\"\\u2588\")),right:%s.map(s=>s.replace(/X/g,\"\\u2588\"))}"
          % (json.dumps(left_x), json.dumps(right_x))).encode()
    t4 = b'WD={normal:["@pentester scan target","@forense memory dump","@hunt IOCs check"],shell:["./scripts/status-bar.sh","nmap target","ip a"]}'

    ok1 = exact(T1_PATTERN, t1, "T1 logo CLI")
    ok2 = exact(T2_PATTERN, t2, "T2 banner home")
    ok3 = exact(T3_PATTERN, t3, "T3 resume")
    ok4 = exact(T4_PATTERN, t4, "T4 sugerencias")

    # ---- 2) fallback estructural para T2/T3 ----------------------------
    report = []
    if not ok2 or not ok3:
        n = patch_structural(data, left_lines, right_lines, report)
        for line in report:
            print(line)
        if n == 0:
            print("    [!] no encontré la estructura {left,right} para parchear el banner")

    if not (ok1 or ok2 or ok3 or ok4 or report):
        print("    [i] nada que parchear (¿ya está aplicado?)")

    # ---- 3) validar antes de instalar ----------------------------------
    if len(data) != src_len:
        print("    [ERROR] el parche cambió el tamaño del binario (%d -> %d)"
              % (src_len, len(data)))
        print("    [i] es un standalone de Bun: si cambia de largo pierde la app")
        print("    [i] no se escribió nada, el binario quedó como estaba")
        return 1

    temp = binary_path + ".tmp_patched"
    with open(temp, "wb") as f:
        f.write(data)
    os.chmod(temp, 0o755)
    res = subprocess.run([temp, "--version"], capture_output=True, text=True)
    salida = (res.stdout or "").strip()
    # Un binario roto sigue saliendo con 0 y responde como Bun: eso no es OpenCode
    if res.returncode != 0 or not salida or "bun" in salida.lower():
        os.remove(temp)
        print("    [ERROR] el binario parcheado no arranca OpenCode (código %d, salida: %s)"
              % (res.returncode, (salida or (res.stderr or "").strip())[:120]))
        print("    [i] el binario original quedó intacto")
        return 1

    shutil.move(temp, binary_path)
    os.chmod(binary_path, 0o755)
    print("    [✓] parche validado (opencode --version OK) y aplicado")
    return 0


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    diagnose = "--diagnose" in sys.argv

    print("============================================================")
    print(" PR3T0R1AGENT - Banner Patcher v3")
    print("============================================================")

    left, right = DEFAULT_LEFT, DEFAULT_RIGHT
    if args and os.path.isfile(args[0]):
        with open(args[0], "r", encoding="utf-8") as f:
            custom = [l.rstrip("\r\n") for l in f.readlines() if l.strip()]
        if custom:
            left = [l.rstrip() for l in custom]
            right = [""] * len(left)
            print("[*] Banner propio: %s (%d líneas, %d columnas)"
                  % (args[0], len(left), max(len(l) for l in left)))

    binaries = find_binaries()
    if not binaries:
        print("[ERROR] No encontré el binario de OpenCode. Corré primero ./scripts/install.sh")
        return 1

    rc = 0
    for b in binaries:
        try:
            rc |= patch_binary(b, left, right, diagnose=diagnose)
        except Exception as e:
            print("    [ERROR] %s: %s" % (b, e))
            rc = 1

    if diagnose:
        print("\n[i] Diagnóstico terminado (no se escribió nada).")
    else:
        print("\n[✓] Listo. Abrí el agente de nuevo para ver el banner.")
    return rc


if __name__ == "__main__":
    sys.exit(main())

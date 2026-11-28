#!/usr/bin/env python3
"""
============================================================
PR3T0R1AGENT - Surgical ASCII Banner & Branding Patcher
by P4IM0N - Security Research Lab Platform
============================================================
Patches OpenCode binary in-place with PR3T0R1Agent branding:
  1. CLI Logo (var O)
  2. TUI Home Screen Banner (chunk-ce63d6y3 var _)
  3. Session Resume Splash (var vn)
  4. Quick Suggestions (WD normal & shell)
"""

import os
import sys
import json
import shutil
import subprocess

# Default PR3T0R1AGENT Banner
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

# Patterns in OpenCode binary to patch
T1_PATTERN = b"var O=[\"\\u2800                                \\u2584     \",\"\\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2584 \\u2588\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588\",\"\\u2588  \\u2588 \\u2588  \\u2588 \\u2588\\u2580\\u2580\\u2580 \\u2588  \\u2588 \\u2588    \\u2588  \\u2588 \\u2588  \\u2588 \\u2588\\u2580\\u2580\\u2580\",\"\\u2580\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580  \\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580\"]"
T2_PATTERN = b"var _={left:[\"                   \",\"\\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2584\",\"\\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^ \\u2588__\\u2588\",\"\\u2580\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580~~\\u2580\"],right:[\"             \\u2584     \",\"\\u2588\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588\",\"\\u2588___ \\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^\",\"\\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580\"]}"
T3_PATTERN = b"var vn={left:[\"                   \",\"\\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2584\",\"\\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^ \\u2588__\\u2588\",\"\\u2580\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580~~\\u2580\"],right:[\"             \\u2584     \",\"\\u2588\\u2580\\u2580\\u2580 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588 \\u2588\\u2580\\u2580\\u2588\",\"\\u2588___ \\u2588__\\u2588 \\u2588__\\u2588 \\u2588^^^\",\"\\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580 \\u2580\\u2580\\u2580\\u2580\"]}"
T4_PATTERN = b"WD={normal:[\"Fix a TODO in the codebase\",\"What is the tech stack of this project?\",\"Fix broken tests\"],shell:[\"ls -la\",\"git status\",\"pwd\"]}"

def find_binaries():
    paths = [
        os.path.expanduser("~/.opencode/bin/opencode"),
        "/root/.opencode/bin/opencode",
        "/home/kali/.opencode/bin/opencode",
        "/usr/local/bin/opencode",
        "/usr/bin/opencode",
    ]
    which_bin = shutil.which("opencode")
    if which_bin:
        paths.append(which_bin)
    
    unique_existing = []
    for p in paths:
        if os.path.isfile(p) and p not in unique_existing:
            unique_existing.append(p)
    return unique_existing

def patch_binary(binary_path, left_lines, right_lines):
    print(f"[*] Patching binary: {binary_path}")
    
    # Backup
    bak_path = binary_path + ".original.bak"
    if not os.path.exists(bak_path):
        shutil.copyfile(binary_path, bak_path)
        print(f"    [✓] Backup created at: {bak_path}")

    # Read binary from backup to allow clean re-patching
    with open(bak_path, "rb") as f:
        data = f.read()

    # Prepare replacements
    # Encode '█' with 'X' placeholder to compress JS size below original target size
    left_x = [l.replace("█", "X") for l in left_lines]
    right_x = [r.replace("█", "X") for r in right_lines]
    full_x = [f"{l} {r}" for l, r in zip(left_x, right_x)]

    # 1. T1: CLI Base Logo (var O)
    t1_code = f"var O={json.dumps(full_x)}.map(s=>s.replace(/X/g,\"\u2588\"))".encode("utf-8")
    pad1 = len(T1_PATTERN) - len(t1_code)
    if pad1 < 4:
        raise ValueError(f"T1 replacement too long ({len(t1_code)} vs {len(T1_PATTERN)})")
    t1_padded = t1_code + b"/*" + b" " * (pad1 - 4) + b"*/"

    # 2. T2: TUI Home Screen Banner (var _)
    t2_code = f"var _={{left:{json.dumps(left_x)}.map(s=>s.replace(/X/g,\"\u2588\")),right:{json.dumps(right_x)}.map(s=>s.replace(/X/g,\"\u2588\"))}}".encode("utf-8")
    pad2 = len(T2_PATTERN) - len(t2_code)
    if pad2 < 4:
        raise ValueError(f"T2 replacement too long ({len(t2_code)} vs {len(T2_PATTERN)})")
    t2_padded = t2_code + b"/*" + b" " * (pad2 - 4) + b"*/"

    # 3. T3: Session Resume Banner (var vn)
    t3_code = f"var vn={{left:{json.dumps(left_x)}.map(s=>s.replace(/X/g,\"\u2588\")),right:{json.dumps(right_x)}.map(s=>s.replace(/X/g,\"\u2588\"))}}".encode("utf-8")
    pad3 = len(T3_PATTERN) - len(t3_code)
    if pad3 < 4:
        raise ValueError(f"T3 replacement too long ({len(t3_code)} vs {len(T3_PATTERN)})")
    t3_padded = t3_code + b"/*" + b" " * (pad3 - 4) + b"*/"

    # 4. T4: Pentesting Quick Suggestions
    t4_code = b"WD={normal:[\"@pentester scan target\",\"@forense memory dump\",\"@hunt IOCs check\"],shell:[\"./scripts/status-bar.sh\",\"nmap target\",\"ip a\"]}"
    pad4 = len(T4_PATTERN) - len(t4_code)
    if pad4 < 4:
        raise ValueError(f"T4 replacement too long ({len(t4_code)} vs {len(T4_PATTERN)})")
    t4_padded = t4_code + b"/*" + b" " * (pad4 - 4) + b"*/"

    # Apply patches in memory
    modified = bytearray(data)
    
    pos1 = data.find(T1_PATTERN)
    if pos1 != -1:
        modified[pos1:pos1+len(T1_PATTERN)] = t1_padded
        print("    [✓] Patched T1: CLI Base Logo")
    else:
        print("    [!] T1 pattern not found (already patched?)")

    pos2 = data.find(T2_PATTERN)
    if pos2 != -1:
        modified[pos2:pos2+len(T2_PATTERN)] = t2_padded
        print("    [✓] Patched T2: TUI Home Screen Banner")
    else:
        print("    [!] T2 pattern not found (already patched?)")

    pos3 = data.find(T3_PATTERN)
    if pos3 != -1:
        modified[pos3:pos3+len(T3_PATTERN)] = t3_padded
        print("    [✓] Patched T3: Session Resume Banner")
    else:
        print("    [!] T3 pattern not found (already patched?)")

    pos4 = data.find(T4_PATTERN)
    if pos4 != -1:
        modified[pos4:pos4+len(T4_PATTERN)] = t4_padded
        print("    [✓] Patched T4: Pentesting Suggestions")
    else:
        print("    [!] T4 pattern not found (already patched?)")

    # Write patched temp file and test execution before overwriting target
    temp_target = binary_path + ".tmp_patched"
    with open(temp_target, "wb") as f:
        f.write(modified)
    os.chmod(temp_target, 0o755)

    test_res = subprocess.run([temp_target, "--version"], capture_output=True, text=True)
    if test_res.returncode != 0:
        if os.path.exists(temp_target):
            os.remove(temp_target)
        raise RuntimeError(f"Patched binary validation failed (code {test_res.returncode}): {test_res.stderr}")

    shutil.move(temp_target, binary_path)
    os.chmod(binary_path, 0o755)
    print(f"    [✓] Successfully verified and applied patch to: {binary_path}")

def main():
    print("============================================================")
    print(" PR3T0R1AGENT - Surgical ASCII Banner Patcher v1.0")
    print("============================================================")

    left = DEFAULT_LEFT
    right = DEFAULT_RIGHT

    # If custom ASCII file passed as argument
    if len(sys.argv) > 1 and os.path.isfile(sys.argv[1]):
        with open(sys.argv[1], "r", encoding="utf-8") as f:
            custom_lines = [l.rstrip("\r\n") for l in f.readlines() if l.strip()]
        if custom_lines:
            left = []
            right = []
            for l in custom_lines:
                mid = len(l) // 2
                left.append(l[:mid])
                right.append(l[mid:])
            print(f"[*] Loaded custom banner from {sys.argv[1]} ({len(custom_lines)} lines)")

    binaries = find_binaries()
    if not binaries:
        print("[!] No OpenCode binary found in standard paths.")
        if os.path.isfile("/tmp/opencode_check/opencode"):
            os.makedirs(os.path.expanduser("~/.opencode/bin"), exist_ok=True)
            shutil.copyfile("/tmp/opencode_check/opencode", os.path.expanduser("~/.opencode/bin/opencode"))
            os.chmod(os.path.expanduser("~/.opencode/bin/opencode"), 0o755)
            binaries = [os.path.expanduser("~/.opencode/bin/opencode")]

    if not binaries:
        print("[ERROR] OpenCode binary not found. Run ./scripts/install.sh first.")
        sys.exit(1)

    for b in binaries:
        try:
            patch_binary(b, left, right)
        except Exception as e:
            print(f"[ERROR] Failed to patch {b}: {e}")

    print("\n[✓] All patches completed successfully!")

if __name__ == "__main__":
    main()

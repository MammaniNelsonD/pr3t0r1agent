#!/usr/bin/env python3
"""Registra modelos de Ollama en la config de OpenCode (provider "ollama-local").

Uso:
    ollama-local.py <config.json|config.jsonc> <host> <modelo[,otro,...]> [ctx]

Por que existe este archivo:
    pr3t0r1agent reescribe <proyecto>/opencode.json en CADA arranque
    (scripts/resolve-config.sh), asi que cualquier provider que se agregue
    ahi desaparece ni bien arranca. La config GLOBAL
    (~/.config/opencode/opencode.jsonc) no la toca nadie: ahi se registra el
    modelo local y sobrevive para siempre.

Garantias:
    - Acepta JSONC (comentarios // y /* */, y comas finales).
    - Preserva TODO lo que ya haya: theme, otros providers, model, etc.
    - Idempotente: re-ejecutarlo solo actualiza host / modelos / limites.
    - NO cambia el modelo por defecto global (se elige con --model o /models).
"""
import json
import os
import re
import sys

PROVIDER_ID = "ollama-local"
PROVIDER_NAME = "Ollama local (Windows)"


def strip_jsonc(text):
    """Quita comentarios y comas finales sin romper strings."""
    out = []
    i, n = 0, len(text)
    in_str = False
    esc = False
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if esc:
                esc = False
            elif c == "\\":
                esc = True
            elif c == '"':
                in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
            continue
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            i += 2
            while i + 1 < n and not (text[i] == "*" and text[i + 1] == "/"):
                i += 1
            i += 2
            continue
        out.append(c)
        i += 1
    return re.sub(r",(\s*[}\]])", r"\1", "".join(out))


def pretty_name(model):
    low = model.lower()
    if "heretic" in low or "abliterated" in low or "uncensored" in low:
        return "%s (sin filtros, local)" % model
    if "gemma" in low:
        return "Gemma (local, sin coste)"
    if "mimo" in low:
        return "mimo (local, sin coste)"
    if "qwen3" in low:
        return "Qwen3 (local, sin coste)"
    if "qwen2.5" in low:
        return "Qwen 2.5 (local, sin coste)"
    if "llama" in low:
        return "Llama (local, sin coste)"
    if "deepseek" in low:
        return "DeepSeek (local, sin coste)"
    return "%s (local, sin coste)" % model


def main():
    if len(sys.argv) < 4:
        print("uso: ollama-local.py <config> <host> <modelo[,otro,...]> [ctx]")
        return 2

    cfg = sys.argv[1]
    host = sys.argv[2]
    models = [m.strip() for m in sys.argv[3].split(",") if m.strip()]
    ctx = int(sys.argv[4]) if len(sys.argv) > 4 and sys.argv[4].isdigit() else 65536
    if not models:
        print("ERROR: no se indico ningun modelo")
        return 2

    data = {}
    if os.path.exists(cfg) and os.path.getsize(cfg) > 0:
        raw = open(cfg, encoding="utf-8").read()
        clean = strip_jsonc(raw)
        if clean.strip():
            try:
                data = json.loads(clean)
            except Exception as exc:
                print("ERROR: la config actual no se puede parsear (%s): %s" % (cfg, exc))
                return 1

    data.setdefault("$schema", "https://opencode.ai/config.json")
    provider = data.setdefault("provider", {})

    entry = provider.setdefault(PROVIDER_ID, {})
    entry["npm"] = "@ai-sdk/openai-compatible"
    entry["name"] = PROVIDER_NAME
    entry["options"] = {"baseURL": "http://%s:11434/v1" % host, "apiKey": "ollama"}

    registered = entry.setdefault("models", {})
    for model in models:
        registered[model] = {
            "name": pretty_name(model),
            # Contexto REAL que sirve Ollama. Declarar mas del que hay hace
            # que el agente se crea con presupuesto que no existe y se corte
            # a mitad de turno ("output-token limit").
            "limit": {"context": ctx, "output": 8192 if ctx >= 8192 else ctx},
        }

    tmp = cfg + ".tmp"
    with open(tmp, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    os.replace(tmp, cfg)

    try:
        os.chmod(cfg, 0o644)
    except OSError:
        pass

    print("Config actualizada: %s" % cfg)
    print("Provider: %s -> http://%s:11434/v1" % (PROVIDER_ID, host))
    for model in models:
        print("Modelo:   %s/%s  (ctx %d)" % (PROVIDER_ID, model, ctx))
    return 0


if __name__ == "__main__":
    sys.exit(main())

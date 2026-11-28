# 🎨 Sistema de Temas - OpenCode Kali Cyberpunk

## Tema Activo: `kali-cyberpunk`

### Paleta de Colores Cyberpunk/Kali
| Elemento | Color | Código |
|----------|-------|--------|
| Fondo | Negro puro | `#0a0a0a` |
| Texto principal | Verde neon | `#00ff41` |
| Texto secundario | Verde oscuro | `#008f11` |
| Acento/Acción | Magenta neon | `#ff00ff` |
| Info/Links | Cyan neon | `#00ffff` |
| Advertencia | Amarillo neon | `#ffff00` |
| Error/Eliminado | Rojo neon | `#ff0040` |
| Éxito | Verde neon | `#00ff41` |
| Syntax: Keywords | Magenta | `#ff00ff` |
| Syntax: Strings | Cyan | `#00ffff` |
| Syntax: Numbers | Amarillo | `#ffff00` |
| Syntax: Functions | Verde | `#00ff41` |

### Cambiar Tema
```bash
# Usar el script
./scripts/theme-switch.sh

# O manualmente en opencode.json:
# Cambia "theme": "kali-cyberpunk" por otro tema
```

### Temas Disponibles (built-in)
| Tema | Estilo |
|------|--------|
| `kali-cyberpunk` | 🟢 Green on Black (Kali) - NUESTRO |
| `opencode` | 🟣 Purple/Pink (default) |
| `dracula` | 🟣 Purple/Cyan |
| `nord` | 🔵 Blue/Frost |
| `catppuccin` | 🩷 Pastel |
| `ayu` | 🟠 Warm |
| `tokyo-night` | 🔵 Blue/Purple |
| `gruvbox` | 🟤 Retro warm |

### Crear Tema Personalizado
1. Crea un archivo JSON en `.opencode/themes/`
2. Usa el esquema de `opencode.ai/theme.json`
3. El nombre del archivo = ID del tema
4. Reinicia OpenCode

### Atajos de Tema
- `<leader>t` - Lista de temas
- `Ctrl+T` - Ciclar variante del modelo
- `Ctrl+L` - Ver logs (con colores del tema)

### Archivos del Tema
```
.opencode/themes/
├── kali-cyberpunk.json           # Tema principal (formato desktop)
└── kali-cyberpunk-extended.json  # Tema extendido (formato TUI)
```

### Efecto Visual
El cursor parpadeante en estilo "block" crea un efecto sutil de terminal retro/cyberpunk que se siente vivo sin ser molesto.

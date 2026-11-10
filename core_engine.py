# -*- coding: utf-8 -*-
"""Racc - Windows Automation & Hotkey Engine"""
def parse_hotkeys_config(config_text):
    hotkeys = []
    for line in config_text.splitlines():
        line = line.strip()
        if not line or line.startswith(";"):
            continue
        if "::" in line:
            parts = line.split("::", 1)
            trigger = parts[0].strip()
            action = parts[1].strip() if len(parts) > 1 else ""
            hotkeys.append({"trigger": trigger, "action": action})
    return {"total_hotkeys": len(hotkeys), "hotkeys": hotkeys}

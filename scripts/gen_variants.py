import pathlib
import re

root = pathlib.Path(__file__).resolve().parent.parent / "src/main/resources/themes"


def blend(fg, bg, alpha):
    f = [int(fg[i : i + 2], 16) for i in (0, 2, 4)]
    b = [int(bg[i : i + 2], 16) for i in (0, 2, 4)]
    return "".join(f"{int(b[i] + alpha * (f[i] - b[i]) + 0.5):02x}" for i in range(3))


storm = {
    "101014": "171a28",
    "1a1b26": "24283b",
    "16161e": "1f2335",
    "14141b": "1b1e2d",
    "15161e": "1d202f",
    "1e202e": "292e42",
    "283457": "2e3c64",
    "232433": "2b3047",
    "363b54": "3b4261",
}

moon = {
    "101014": "161726",
    "1a1b26": "222436",
    "16161e": "1e2030",
    "14141b": "191b29",
    "15161e": "1b1d2b",
    "1e202e": "2f334d",
    "292e42": "2f334d",
    "283457": "2d3f76",
    "232433": "2a2c45",
    "363b54": "3b4261",
    "787c99": "828bb8",
    "c0caf5": "c8d3f5",
    "a9b1d6": "828bb8",
    "565f89": "636da6",
    "414868": "444a73",
    "bb9af7": "c099ff",
    "7aa2f7": "82aaff",
    "9ece6a": "c3e88d",
    "e0af68": "ffc777",
    "ff9e64": "ff966c",
    "f7768e": "ff757f",
    "db4b4b": "c53b53",
    "7dcfff": "86e1fc",
    "2ac3de": "65bcff",
    "73daca": "4fd6be",
    "3d59a1": "3e68d7",
    "ff899d": "ff8d94",
    "9fe044": "c7fb6d",
    "faba4a": "ffd8ab",
    "8db0ff": "9ab8ff",
    "c7a9ff": "caabff",
    "a4daff": "b2ebff",
    "449dab": "b8db87",
    "6183bb": "7ca1f2",
    "914c54": "e26a75",
    "42465d": "444a73",
}

day = {
    "101014": "d0d5e3",
    "1a1b26": "e1e2e7",
    "16161e": "d0d5e3",
    "14141b": "ffffff",
    "15161e": "b4b5b9",
    "1e202e": "d5d9e4",
    "292e42": "c4c8da",
    "283457": "b7c1e3",
    "232433": "d2d5e1",
    "363b54": "a8aecb",
    "787c99": "68709a",
    "42465d": "b7c1e3",
    "c0caf5": "3760bf",
    "a9b1d6": "6172b0",
    "565f89": "848cb5",
    "545c7e": "8990b3",
    "737aa2": "68709a",
    "3b4261": "a8aecb",
    "414868": "a1a6c5",
    "3d59a1": "7890dd",
    "394b70": "92a6d5",
    "7aa2f7": "2e7de9",
    "2ac3de": "188092",
    "0db9d7": "07879d",
    "89ddff": "006a83",
    "7dcfff": "007197",
    "bb9af7": "9854f1",
    "9ece6a": "587539",
    "73daca": "387068",
    "e0af68": "8c6c3e",
    "ff9e64": "b15c00",
    "f7768e": "f52a65",
    "db4b4b": "c64343",
    "ff899d": "ff4774",
    "9fe044": "5c8524",
    "faba4a": "a27629",
    "8db0ff": "358aff",
    "c7a9ff": "a463ff",
    "a4daff": "007ea8",
    "449dab": "4197a4",
    "6183bb": "506d9c",
    "914c54": "c47981",
}

light = {
    "101014": "d6d8df",
    "1a1b26": "e6e7ed",
    "16161e": "d6d8df",
    "14141b": "ffffff",
    "15161e": "343b58",
    "1e202e": "dcdee3",
    "292e42": "cdced1",
    "283457": blend("2959aa", "e6e7ed", 0.25),
    "232433": "d0d4e3",
    "363b54": "9da0ab",
    "787c99": "363c4d",
    "42465d": "cdced1",
    "c0caf5": "343b59",
    "a9b1d6": "343b59",
    "565f89": "888b94",
    "545c7e": "9da0ab",
    "737aa2": "707280",
    "3b4261": blend("707280", "e6e7ed", 0.35),
    "414868": "707280",
    "3d59a1": blend("2959aa", "e6e7ed", 0.55),
    "394b70": blend("2959aa", "e6e7ed", 0.35),
    "7aa2f7": "2959aa",
    "2ac3de": "006c86",
    "0db9d7": "0f4b6e",
    "89ddff": "006c86",
    "7dcfff": "0f4b6e",
    "bb9af7": "65359d",
    "9ece6a": "385f0d",
    "73daca": "33635c",
    "e0af68": "8f5e15",
    "ff9e64": "965027",
    "f7768e": "8c4351",
    "db4b4b": "bd4040",
    "ff899d": "8c4351",
    "9fe044": "33635c",
    "faba4a": "8f5e15",
    "8db0ff": "2959aa",
    "c7a9ff": "7b43ba",
    "a4daff": "006c86",
    "449dab": "166775",
    "6183bb": "2959aa",
    "914c54": "8c4351",
}

file_tints = [
    ("e0af68", 0.2),
    ("9ece6a", 0.2),
    ("ff9e64", 0.2),
    ("f7768e", 0.2),
    ("bb9af7", 0.2),
    ("7aa2f7", 0.2),
    ("565f89", 0.3),
]

diff_tints = [
    ("41a6b5", 0.25),
    ("394b70", 0.15),
    ("db4b4b", 0.25),
    ("bb9af7", 0.15),
]

diff_overlays = {
    id(storm): {},
    id(moon): {"db4b4b": "c53b53"},
    id(day): {"41a6b5": "38919f", "394b70": "92a6d5", "db4b4b": "c64343"},
    id(light): {"41a6b5": "2d9c91", "394b70": "2959aa", "db4b4b": "e86868"},
}

for mapping in (storm, moon, day, light):
    for accent, alpha in file_tints:
        night = blend(accent, "1a1b26", alpha)
        mapping[night] = blend(mapping.get(accent, accent), mapping["1a1b26"], alpha)
    overlays = diff_overlays[id(mapping)]
    for overlay, alpha in diff_tints:
        night = blend(overlay, "1a1b26", alpha)
        variant_overlay = overlays.get(overlay, mapping.get(overlay, overlay))
        mapping[night] = blend(variant_overlay, mapping["1a1b26"], alpha)


def substitute(text, mapping):
    if not mapping:
        return text
    lower_map = {k.lower(): v for k, v in mapping.items()}
    keys = "|".join(re.escape(k) for k in lower_map)
    pattern = re.compile(rf'(?:(?<=#)|(?<=value="))(?:{keys})', re.IGNORECASE)
    return pattern.sub(lambda m: lower_map[m.group(0).lower()], text)


def promote_primary_fg(xml_out, old_fg, new_fg):
    xml_out = xml_out.replace(
        f'<option name="BLOCK_TERMINAL_DEFAULT_FOREGROUND" value="{old_fg}"/>',
        f'<option name="BLOCK_TERMINAL_DEFAULT_FOREGROUND" value="{new_fg}"/>',
    )
    for attr in ("TEXT", "CONSOLE_NORMAL_OUTPUT", "CONSOLE_SYSTEM_OUTPUT"):
        xml_out = xml_out.replace(
            f'<option name="{attr}">\n      <value>\n        <option name="FOREGROUND" value="{old_fg}"/>',
            f'<option name="{attr}">\n      <value>\n        <option name="FOREGROUND" value="{new_fg}"/>',
        )
    return xml_out


def moon_fixups(json_out, xml_out):
    xml_out = promote_primary_fg(xml_out, "828bb8", "c8d3f5")
    return json_out, xml_out


def light_ui_fixups(json_out, xml_out, blue0, fg, search_bg, active_search_bg):
    json_out = json_out.replace('"dark": true', '"dark": false')
    json_out = json_out.replace(
        '"parentTheme": "Islands Dark"', '"parentTheme": "Islands Light"'
    )
    json_out = json_out.replace(
        '"Button.default.startBackground": "blue0"',
        '"Button.default.startBackground": "blue"',
    )
    json_out = json_out.replace(
        '"Button.default.endBackground": "blue0"',
        '"Button.default.endBackground": "blue"',
    )
    json_out = json_out.replace(
        '"Button.default.foreground": "fg"', '"Button.default.foreground": "#ffffff"'
    )
    json_out = json_out.replace(
        '"Counter.background": "blue0"', '"Counter.background": "blue"'
    )
    json_out = json_out.replace(
        '"Counter.foreground": "fg"', '"Counter.foreground": "#ffffff"'
    )
    json_out = json_out.replace(
        '"SearchMatch.startBackground": "blue0"',
        '"SearchMatch.startBackground": "bgSelection"',
    )
    json_out = json_out.replace(
        '"SearchMatch.endBackground": "blue0"',
        '"SearchMatch.endBackground": "bgSelection"',
    )
    xml_out = xml_out.replace('parent_scheme="Darcula"', 'parent_scheme="Default"')
    for attr in ("SEARCH_RESULT_ATTRIBUTES", "WRITE_SEARCH_RESULT_ATTRIBUTES"):
        xml_out = xml_out.replace(
            f'<option name="{attr}">\n      <value>\n        <option name="BACKGROUND" value="{blue0}"/>',
            f'<option name="{attr}">\n      <value>\n        <option name="BACKGROUND" value="{search_bg}"/>',
        )
    xml_out = xml_out.replace(
        f'<option name="TEXT_SEARCH_RESULT_ATTRIBUTES">\n      <value>\n        <option name="FOREGROUND" value="{fg}"/>\n        <option name="BACKGROUND" value="{blue0}"/>',
        f'<option name="TEXT_SEARCH_RESULT_ATTRIBUTES">\n      <value>\n        <option name="FOREGROUND" value="ffffff"/>\n        <option name="BACKGROUND" value="{active_search_bg}"/>',
    )
    return json_out, xml_out


def day_fixups(json_out, xml_out):
    json_out, xml_out = light_ui_fixups(
        json_out,
        xml_out,
        blue0=day["3d59a1"],
        fg=day["c0caf5"],
        search_bg=blend("2e7de9", "e1e2e7", 0.25),
        active_search_bg=day["7aa2f7"],
    )
    xml_out = promote_primary_fg(xml_out, "6172b0", "3760bf")
    return json_out, xml_out


def light_palette_fixups(json_out, xml_out):
    json_out, xml_out = light_ui_fixups(
        json_out,
        xml_out,
        blue0=light["3d59a1"],
        fg=light["c0caf5"],
        search_bg=blend("2959aa", "e6e7ed", 0.35),
        active_search_bg=light["7aa2f7"],
    )
    for attr in ("BRACES", "BRACKETS", "PARENTHS", "DOT", "COMMA", "SEMICOLON"):
        xml_out = xml_out.replace(
            f'<option name="DEFAULT_{attr}">\n      <value>\n        <option name="FOREGROUND" value="343b59"/>',
            f'<option name="DEFAULT_{attr}">\n      <value>\n        <option name="FOREGROUND" value="484c61"/>',
        )
    for console_attr, block_attr, color in (
        ("CONSOLE_GRAY_OUTPUT", "BLOCK_TERMINAL_WHITE", "484c61"),
        ("CONSOLE_WHITE_OUTPUT", "BLOCK_TERMINAL_WHITE_BRIGHT", "888b94"),
    ):
        xml_out = xml_out.replace(
            f'<option name="{console_attr}">\n      <value>\n        <option name="FOREGROUND" value="343b59"/>\n        <option name="BACKGROUND" value="343b59"/>',
            f'<option name="{console_attr}">\n      <value>\n        <option name="FOREGROUND" value="{color}"/>\n        <option name="BACKGROUND" value="{color}"/>',
        )
        xml_out = xml_out.replace(
            f'<option name="{block_attr}">\n      <value>\n        <option name="FOREGROUND" value="343b59"/>',
            f'<option name="{block_attr}">\n      <value>\n        <option name="FOREGROUND" value="{color}"/>',
        )
    return json_out, xml_out


variants = [
    ("storm", "Storm", storm, None),
    ("moon", "Moon", moon, moon_fixups),
    ("day", "Day", day, day_fixups),
    ("light", "Light", light, light_palette_fixups),
]

for suffix, name, mapping, fixups in variants:
    json_out = substitute((root / "tokyo-night.theme.json").read_text(), mapping)
    json_out = json_out.replace('"name": "Tokyo Night"', f'"name": "Tokyo Night {name}"')
    json_out = json_out.replace(
        '"editorScheme": "/themes/tokyo-night.xml"',
        f'"editorScheme": "/themes/tokyo-night-{suffix}.xml"',
    )
    xml_out = substitute((root / "tokyo-night.xml").read_text(), mapping)
    xml_out = xml_out.replace(
        '<scheme name="Tokyo Night"', f'<scheme name="Tokyo Night {name}"'
    )
    if fixups:
        json_out, xml_out = fixups(json_out, xml_out)
    (root / f"tokyo-night-{suffix}.theme.json").write_text(json_out)
    (root / f"tokyo-night-{suffix}.xml").write_text(xml_out)

print("generated")

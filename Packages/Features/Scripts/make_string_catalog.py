"""Builds Sources/Features/Resources/Localizable.xcstrings from strings.json.
strings.json maps each key to its English text. Run: python3 Scripts/make_string_catalog.py"""
import json
import os

here = os.path.dirname(os.path.abspath(__file__))
texts = json.load(open(os.path.join(here, "strings.json")))
catalog = {
    "sourceLanguage": "en",
    "version": "1.0",
    "strings": {
        key: {
            "extractionState": "manual",
            "localizations": {"en": {"stringUnit": {"state": "translated", "value": value}}},
        }
        for key, value in sorted(texts.items())
    },
}
target = os.path.join(here, "..", "Sources", "Features", "Resources", "Localizable.xcstrings")
with open(target, "w") as file:
    json.dump(catalog, file, indent=2, ensure_ascii=False)
    file.write("\n")
print(f"{len(texts)} strings written")

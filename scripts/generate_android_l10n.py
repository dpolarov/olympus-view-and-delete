"""Generate Android notification resources from the same nine ARB catalogs."""
import argparse
import json
from pathlib import Path
import re
import xml.etree.ElementTree as ET


def resource_text(catalog):
    resources = ET.Element('resources')
    for key, value in catalog.items():
        if not key.startswith('native'):
            continue
        name = re.sub(r'([A-Z])', r'_\1', key).lower()
        placeholders = list(dict.fromkeys(re.findall(r'\{(\w+)\}', value)))
        for index, placeholder in enumerate(placeholders, 1):
            value = value.replace('{' + placeholder + '}', f'%{index}$s')
        ET.SubElement(resources, 'string', {'name': name}).text = value.replace("'", "\\'")
    # Reuse the app's existing cancel-queue label in the native notification.
    ET.SubElement(resources, 'string', {'name': 'native_cancel_downloads'}).text = catalog['cancelDownloads'].replace("'", "\\'")
    ET.indent(resources, space='    ')
    return ET.tostring(resources, encoding='unicode', xml_declaration=True) + '\n'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    arguments = parser.parse_args()
    root = Path(__file__).resolve().parent.parent
    stale = []
    for source in sorted((root / 'lib/l10n').glob('app_*.arb')):
        code = source.stem.removeprefix('app_')
        folder = 'values' if code == 'en' else f'values-{code}'
        target = root / 'android/app/src/main/res' / folder / 'download_strings.xml'
        expected = resource_text(json.loads(source.read_text(encoding='utf-8')))
        if arguments.check:
            if not target.exists() or target.read_text(encoding='utf-8') != expected:
                stale.append(str(target.relative_to(root)))
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(expected, encoding='utf-8')
    if stale:
        raise SystemExit('Regenerate Android localization resources: ' + ', '.join(stale))


if __name__ == '__main__':
    main()

"""Run an already installed, permanently signed physical_camera_probe APK via ADB.

Never installs, uninstalls, clears data, generates keys or deletes completed media.
Only use against the explicit integration_test/physical_camera_probe.dart target.
The probe defaults to read-only; download actions create QA_ copies.
"""
import argparse
import datetime
import json
from pathlib import Path
import subprocess
import time


def adb(*arguments):
    return subprocess.run(['adb', *arguments], capture_output=True, text=True,
                          encoding='utf-8', errors='replace', check=True)


def wait_for_result(action, started):
    for _ in range(200):
        try:
            raw = adb('shell', 'cat', '/sdcard/Android/data/com.flynew.photomanager/files/qa-camera-probe.json').stdout
            result = json.loads(raw)
            stamp = datetime.datetime.fromisoformat(result['time'].replace('Z', '+00:00'))
            if stamp >= started - datetime.timedelta(seconds=3) and result.get('action') == action:
                return result, stamp
        except (ValueError, KeyError, subprocess.CalledProcessError):
            pass
        time.sleep(2)
    raise SystemExit('Probe timed out. Inspect device without clearing data.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('model', choices=['OM-1', 'TG-6'])
    parser.add_argument('action', choices=['read', 'download', 'reference', 'force_stop', 'force_stop_after_one',
                                          'resume', 'wrong_camera', 'cancel', 'cancel_reenqueue',
                                          'credentials', 'queue_status', 'resume_offline',
                                          'burst', 'network_loss'])
    parser.add_argument('--filenames', nargs='*', default=[])
    parser.add_argument('--output', type=Path, default=Path('build/physical_qa'))
    arguments = parser.parse_args()
    arguments.output.mkdir(parents=True, exist_ok=True)
    request = arguments.output / 'qa-request.json'
    request.write_text(json.dumps({'model': arguments.model, 'action': arguments.action,
                                   'filenames': arguments.filenames}), encoding='utf-8')
    adb('push', str(request), '/sdcard/Android/data/com.flynew.photomanager/files/qa-request.json')
    adb('shell', 'am', 'force-stop', 'com.flynew.photomanager')
    started = datetime.datetime.now(datetime.timezone.utc)
    adb('shell', 'am', 'start', '-n', 'com.flynew.photomanager/.MainActivity')
    result, stamp = wait_for_result(arguments.action, started)
    if arguments.action in ['force_stop', 'force_stop_after_one'] and result.get('queueActive', {}).get('running'):
        result['forceStopExitCode'] = adb('shell', 'am', 'force-stop', 'com.flynew.photomanager').returncode
    if arguments.action == 'network_loss' and result.get('queueActive', {}).get('running'):
        try:
            result['wifiDisabledExitCode'] = adb('shell', 'svc', 'wifi', 'disable').returncode
            time.sleep(10)
        finally:
            result['wifiRestoredExitCode'] = adb('shell', 'svc', 'wifi', 'enable').returncode
    name = f'{arguments.model}-{arguments.action}-{stamp.strftime("%Y%m%dT%H%M%SZ")}.json'
    target = arguments.output / name
    target.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding='utf-8')
    print(target)
    if arguments.action not in ['credentials', 'queue_status', 'resume_offline'] and not result.get('connected'):
        raise SystemExit('Camera not connected; this is not a passed hardware test.')


if __name__ == '__main__':
    main()

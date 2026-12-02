"""Capture each QuadFit view on an existing Android device."""
import argparse
import os
import re
import shutil
import subprocess
import struct
import time
from pathlib import Path

PAGES = (
    'splash', 'introOne', 'introTwo', 'introThree', 'login', 'account',
    'personal', 'goal', 'otp', 'forgot', 'email', 'password', 'home',
    'workout', 'schedule', 'training', 'start', 'profile', 'birth', 'gender',
    'weight', 'height', 'membership', 'error', 'success', 'settings',
    'discover', 'notifications', 'notice', 'play',
)
PACKAGE = 'app.quadfit.quadfit_fitness'
ROOT = Path(__file__).resolve().parents[1]


def kebab(name):
    return re.sub(r'([A-Z])', r'-\1', name).lower()


def find_adb():
    installed = shutil.which('adb')
    if installed:
        return installed
    sdk = os.environ.get('ANDROID_HOME') or os.environ.get('ANDROID_SDK_ROOT')
    sdk = Path(sdk) if sdk else Path(os.environ.get('LOCALAPPDATA', '.')) / 'Android' / 'Sdk'
    return sdk / 'platform-tools' / ('adb.exe' if os.name == 'nt' else 'adb')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--device', default='127.0.0.1:5555')
    parser.add_argument('--apk', type=Path, default=ROOT / 'build/app/outputs/flutter-apk/app-debug.apk')
    parser.add_argument('--page', choices=PAGES, action='append')
    args = parser.parse_args()
    adb = [str(find_adb()), '-s', args.device]

    def run(*command):
        return subprocess.check_output([*adb, *map(str, command)], stderr=subprocess.STDOUT, timeout=90)

    def current_override(key):
        return next((line.split(':', 1)[1].strip() for line in run('shell', 'wm', key).decode().splitlines()
                     if line.startswith('Override')), 'reset')

    def wait_for_frame(page):
        marker = f'QuadFit preview ready: {page}'.encode()
        deadline = time.monotonic() + 35
        while time.monotonic() < deadline:
            try:
                pid = run('shell', 'pidof', PACKAGE).decode().strip()
            except subprocess.CalledProcessError:
                pid = ''
            if pid.isdigit() and marker in run('logcat', '-d', f'--pid={pid}', '-s', 'flutter:I'):
                time.sleep(.85)
                return
            time.sleep(.45)
        raise RuntimeError(f'No rendered preview for {page}. Check the capture build and device.')

    previous_size = current_override('size')
    previous_density = current_override('density')
    print(run('install', '-r', args.apk).decode().strip(), flush=True)
    output = ROOT / 'docs/screenshots'
    output.mkdir(parents=True, exist_ok=True)

    try:
        run('shell', 'wm', 'size', '822x1462')
        run('shell', 'wm', 'density', '320')
        for index, page in enumerate(PAGES, 1):
            if args.page and page not in args.page:
                continue
            launch = run(
                'shell', 'am', 'start', '-S', '-n', PACKAGE + '/.MainActivity',
                '--es', 'route', '/preview/' + page,
            ).decode()
            if 'Error' in launch or 'Starting: Intent' not in launch:
                raise RuntimeError(launch)
            wait_for_frame(page)
            png = run('exec-out', 'screencap', '-p')
            if not png.startswith(b'\x89PNG\r\n\x1a\n') or struct.unpack('>II', png[16:24]) != (822, 1462):
                raise RuntimeError(f'Invalid screenshot for {page}')
            filename = f'{index:02d}-{kebab(page)}.png'
            (output / filename).write_bytes(png)
            print(filename, flush=True)
    finally:
        try:
            run('shell', 'wm', 'size', previous_size)
        finally:
            run('shell', 'wm', 'density', previous_density)


if __name__ == '__main__':
    main()

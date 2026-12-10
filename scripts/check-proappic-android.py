"""Real emulator SDK -> live Proappic transport check; never print installation secrets."""
import json, subprocess, time, uuid
from pathlib import Path
PACKAGE = 'com.gamedevplayable.ttte'
out = Path('proappic-qa'); out.mkdir(exist_ok=True)

def adb(*args):
    return subprocess.check_output(['adb', *args], stderr=subprocess.DEVNULL)

def state():
    names = adb('shell', 'run-as', PACKAGE, 'ls', 'no_backup').decode().split()
    name = next(n for n in names if n.startswith('attribution-') and n.endswith('.json'))
    return json.loads(adb('exec-out', 'run-as', PACKAGE, 'cat', 'no_backup/' + name))

def delivered():
    end = time.monotonic() + 150
    while time.monotonic() < end:
        try:
            value = state()
            if value.get('registered') and not value.get('queue'):
                uuid.UUID(value['installation_id'])
                return value['installation_id']
        except (subprocess.CalledProcessError, ValueError, StopIteration):
            pass
        time.sleep(3)
    # Only SDK status codes, no raw JSON, identifiers, headers or key output.
    logs = adb('logcat', '-d', '-s', 'Proappic:I', 'AndroidRuntime:E').decode()
    print(logs[-3000:])
    raise SystemExit('SDK install/event delivery did not reach server acknowledgement')

adb('shell', 'am', 'start', '-n', PACKAGE + '/.MainActivity')
first = delivered()
adb('shell', 'am', 'force-stop', PACKAGE)
adb('shell', 'am', 'start', '-n', PACKAGE + '/.MainActivity')
time.sleep(3)
second = delivered()
assert first == second, 'Installation identity changed on restart'
receipt = {'package': PACKAGE, 'installation_id': first, 'installAcknowledged': True,
           'eventQueueAcknowledged': True, 'identityStableAcrossRestart': True,
           'transport': 'real emulator HTTPS to https://api.proappic.com',
           'playInstallReferrerVerified': False,
           'limitation': 'Sideloaded emulator is not a Play-distributed install; no non-organic/store claim.'}
(out / 'receipt.json').write_text(json.dumps(receipt, indent=2))
print(json.dumps(receipt))

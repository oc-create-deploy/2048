"""Capture real simulator pixels at stable integration-test markers."""
import os,re,subprocess
from pathlib import Path
out=Path('app-store-screenshots');out.mkdir(exist_ok=True)
expected={'01-main-menu','02-campaign-branches','03-ice-and-arrows','04-endless','05-playable-help'}
seen=set()
cmd=['flutter','test','integration_test/store_capture_test.dart','-d',os.environ['DEVICE_UDID'],'--dart-define=MERGE_TEST_ADS=true','--reporter','expanded']
with (out/'capture.log').open('w') as log:
 p=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
 for line in p.stdout:
  print(line,end='',flush=True);log.write(line);log.flush()
  match=re.search(r'STORE_SCREENSHOT_READY:([a-z0-9-]+):([^\r\n]+)',line)
  if match and match[1] in expected and match[1] not in seen:
   name=match[1]
   subprocess.run(['xcrun','simctl','io',os.environ['DEVICE_UDID'],'screenshot',str(out/(name+'.png'))],check=True)
   # Simulator and host share this sandbox path. Acknowledge only after
   # simctl has written the pixels; stdout delivery is not a timing guarantee.
   acknowledgement=Path(match[2].strip())
   if not acknowledgement.is_absolute() or not acknowledgement.parent.is_dir():
    raise SystemExit('Invalid simulator acknowledgement path')
   acknowledgement.touch()
   seen.add(name)
 code=p.wait()
if code:raise SystemExit(code)
if seen!=expected:raise SystemExit(f'Missing real screens: {expected-seen}')
print('All five real iPhone captures completed.')

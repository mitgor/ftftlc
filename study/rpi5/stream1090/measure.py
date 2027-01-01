import subprocess as sp, glob, time, json, hashlib, sys
def health():
 g=json.load(open('/run/adsb-coherent-rust/guard.json'))
 if time.time()-g['updated_unix']>=55 or g['fault'] or g['alert'] or g['inhibit'] or g['fr24_log_only']!=['connected','1']:raise RuntimeError('DSP or FR24')
 s=json.load(open('/run/adsb-far-capture/status.json'))
 r=json.load(open('/run/adsb-relay-local-guard.json'))
 if time.time()-s['updated_unix']>=60 or s.get('error') or r['fault'] or time.time()-r['updated_unix']>=35:raise RuntimeError('collector/relay')
 if int(open('/sys/class/thermal/thermal_zone0/temp').read())>=78000:raise RuntimeError('temperature')
 return g['pid']
pid=health()
for key in sys.argv[2].split(','):
 modes=sys.argv[3:]
 for i,file in enumerate(sorted(glob.glob('fresh*.uc8'))[:int(sys.argv[1])]):
  ref=None
  for mode in modes[i%len(modes):]+modes[:i%len(modes)]:
   if health()!=pid:raise RuntimeError('PID change')
   exe='./'+mode+'.'+key
   with open(file,'rb') as f:
    p=sp.run([exe],stdin=f,capture_output=True,timeout=14,check=True)
   if ref is None:ref=p.stdout
   times=[float(l.split()[1])*1000 for l in p.stderr.decode().splitlines() if l.startswith('stream ')]
   assert len(times)==4 and min(times)>0 and len(ref)%22==0
   print(json.dumps(dict(key=key,mode=mode,file=file,times=times,sha=hashlib.sha256(p.stdout).hexdigest(),frames=len(p.stdout)//22,match=p.stdout==ref)),flush=True)
   if p.stdout!=ref:raise RuntimeError('output mismatch')
if health()!=pid:raise RuntimeError('PID change')

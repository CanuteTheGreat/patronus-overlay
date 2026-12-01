#!/bin/sh
# Regression test: every IUSE flag of every ebuild must be described in its package's metadata.xml
# (or be one of the common global flags). pkgcheck reports undocumented flags as "unknown USE flags".
exec python3 -I - "$@" <<'PY'
import re,glob,os,sys
GLOBAL={'systemd','test'}
bad=0
for md in glob.glob('*/*/metadata.xml'):
    d=os.path.dirname(md); have=set(re.findall(r'<flag name="([^"]+)"',open(md).read()))
    for f in glob.glob(d+'/*.ebuild'):
        m=re.search(r'^IUSE="(.*?)"',open(f).read(),re.S|re.M)
        if not m: continue
        miss={x.lstrip('+-') for x in m.group(1).split()}-have-GLOBAL
        if miss: bad=1; print(f,'undocumented USE flags:',sorted(miss))
sys.exit(bad)
PY

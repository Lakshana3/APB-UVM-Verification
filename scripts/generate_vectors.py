"""Generate deterministic APB request/response vectors from a byte-array model."""
from pathlib import Path
from random import Random
import csv

ROOT=Path(__file__).resolve().parents[1]
rng=Random(20261218)
mem=bytearray(32)
bitword=[0]*8
rows=[]
def add(w,a,d=0,s=0):
    s=s if w else 0
    valid=a<32 and a%4==0
    waits=(a//4)%4 if valid else 0
    err=int(not valid)
    if valid and w:
        for lane in range(4):
            if (s>>lane)&1:
                mem[a+lane]=(d>>(8*lane))&255
        mask=sum(255<<(8*k) for k in range(4) if s&(1<<k))
        bitword[a//4]=(bitword[a//4]&~mask)|(d&mask)
        assert int.from_bytes(mem[a:a+4],"little")==bitword[a//4]
    result=int.from_bytes(mem[a:a+4],"little") if valid and not w else 0
    if valid and not w:
        assert result==bitword[a//4]
    assert all(int.from_bytes(mem[i:i+4],"little")==bitword[i//4] for i in range(0,32,4))
    rows.append((w,a,d,s,waits,err,result))

for i in range(8): add(0,4*i)
for i in range(8):
    add(1,4*i,0x12340000+i,15); add(0,4*i)
for m in range(16):
    add(1,12,0xA5B6C7D8^m,m); add(0,12)
add(1,1,0xdeadbeef,15); add(0,0); add(0,32); add(1,255,0xffffffff,15)
for i in range(1040):
    w=rng.randrange(2)
    a=4*rng.randrange(8) if rng.random()<0.7 else rng.randrange(256)
    add(w,a,rng.getrandbits(32),rng.randrange(16))
for i in range(8): add(0,4*i)
assert len(rows)==1108
assert {r[3] for r in rows if r[0] and not r[5]}==set(range(16))
assert {r[4] for r in rows}=={0,1,2,3}
assert {(r[0],r[5]) for r in rows}=={(0,0),(0,1),(1,0),(1,1)}
(ROOT/'tests'/'vectors.txt').write_text(''.join(f'{w:x} {a:02x} {d:08x} {s:x} {n:d} {e:d} {r:08x}\n' for w,a,d,s,n,e,r in rows))
with (ROOT/'results'/'reference_summary.csv').open('w',newline='') as f:
    out=csv.writer(f);out.writerow(['category','count'])
    for name,count in [('transactions',len(rows)),('reads',sum(not r[0] for r in rows)),('writes',sum(r[0] for r in rows)),('invalid',sum(r[5] for r in rows))]:
        out.writerow([name,count])
    for n in range(4):out.writerow([f'wait_{n}',sum(r[4]==n for r in rows)])
print(f'PASS: {len(rows)} reference vectors; byte-array and bit-mask models agree.')
print('All 16 write strobes, 4 wait lengths, and read/write x legal/illegal covered in vector set.')
print('This is reference-model testing, not RTL or UVM simulation.')

import re,sys,json
t=open(sys.argv[1]).read(); t=t[t.index('linemodels='):]
starts=[m.start() for m in re.finditer(r'\{Num -> \{\d+, \d+, \d+\}', t)]
def grab(blk,key):
    i=blk.find(key+' -> ')
    if i<0: return None
    j=i+len(key)+4; depth=0; k=j
    while k<len(blk):
        c=blk[k]
        if c in '{(': depth+=1
        elif c in '})':
            if depth==0: break
            depth-=1
        elif c==',' and depth==0: break
        k+=1
    return blk[j:k].strip()
rows=[]
for a,b in zip(starts,starts[1:]+[len(t)]):
    blk=t[a:b]
    r={'num':grab(blk,'Num'),'model':grab(blk,'ModelNumber'),'IsSM':grab(blk,'IsSM'),'HPairs':grab(blk,'HPairs'),
       'MasslessU1':grab(blk,'MasslessU1'),'YuRank':grab(blk,'YuRank'),'YdRank':grab(blk,'YdRank'),
       'Dim4ProtonQ':grab(blk,'Dim4ProtonQ'),'Dim5ProtonQ':grab(blk,'Dim5ProtonQ'),'MuTerm':grab(blk,'MuTerm'),
       'RParVio':(grab(blk,'RParVio') or '')[:40],'WLine':grab(blk,'WLine'),'FITerms':grab(blk,'FITerms')}
    rows.append(r)
json.dump(rows,open(sys.argv[2],'w'))
print(len(rows)); print(rows[0])

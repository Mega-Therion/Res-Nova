import re, json, os
_D=os.environ.get('TRIT_DATA', os.path.dirname(os.path.abspath(__file__)))
t=open(os.path.join(_D,'cicylist.m')).read(); g=open(os.path.join(_D,'GUTall.m')).read()
def balanced(s,i):
    d=0
    for j in range(i,len(s)):
        if s[j]=='{': d+=1
        elif s[j]=='}':
            d-=1
            if d==0: return s[i:j+1]
def split_top(s):
    s=s[1:-1]; out=[]; d=0; st=0
    for i,c in enumerate(s):
        if c=='{': d+=1
        elif c=='}': d-=1
        elif c==',' and d==0: out.append(s[st:i].strip()); st=i+1
    out.append(s[st:].strip()); return out
def cicy(n):
    b=re.search(r'\{Num -> %d, NumPs.*?(?=\{Num -> \d+, NumPs|\Z)'%n,t,re.S).group(0)
    conf=json.loads(' '.join(re.search(r'Conf -> (\{\{.*?\}\})',b,re.S).group(1).split()).replace('{','[').replace('}',']'))
    i=b.index('Symmetries -> ')+len('Symmetries -> '); syms=split_top(balanced(b,i))
    while len(syms)==1 and syms[0].startswith('{{'): syms=split_top(syms[0])
    out=[]
    for s in syms:
        parts=split_top(s)            # {flag, {gens..., order info}, {flag,...}, polyact, monos}
        genblock=split_top(parts[1])  # {{M1, M2...}, {orders}}
        mats=split_top(genblock[0])
        G=[]
        for M in mats:
            rows=[split_top(r) for r in split_top(M)]
            G.append(rows)
        out.append({'blockdiag':parts[0]=='True','gens':G,'orders':genblock[1],'polyact':parts[3] if len(parts)>3 else None})
    return conf,out
def models(n,o):
    m=re.search(r'\{%d,\s*%d\}\s*->\s*'%(n,o),g)
    if not m: return []
    return json.loads(' '.join(balanced(g,m.end()).split()).replace('{','[').replace('}',']'))

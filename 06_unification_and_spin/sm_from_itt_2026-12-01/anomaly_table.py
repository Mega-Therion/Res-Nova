import itertools
def ok(N,r,t,f,u,d):
    a=lambda k:k%N==r%N
    return a(2*t+u) and a(t+f+d) and a(2*f+2*u) and not a(u+d) and not a(f+u) and not a(t+2*f) and not a(3*t+f)
def anomR(N,t,f,u,d): return (u+d)%N==4%N and 24%N==0
def anomO(N,t,f,u,d): return (u+d)%N==0
for N in range(2,25):
    O=[c for c in itertools.product(range(N),repeat=4) if ok(N,0,*c)]
    R=[c for c in itertools.product(range(N),repeat=4) if ok(N,2,*c)]
    Oa=[c for c in O if anomO(N,*c)]; Ra=[c for c in R if anomR(N,*c)]
    print(N,len(O),len(R),'| anomaly-free:',len(Oa),len(Ra), Ra[:6])

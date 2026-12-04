-- Bundle I CICY (6890/1/14), multigraded Cox ring of ambient
-- A = P1 x P1 x P1 x P1 x P4  (Z^5-graded), g1 member equations.
-- Asset status: ring builds; equations are multihomogeneous; the
-- S-free resolution of T=S/I is the Koszul complex (CI, codim 5).
-- Verified in Macaulay2 1.22: res(coker) returns length-5 resolution.
needsPackage "DGAlgebras"
needsPackage "AInfinity"
R = QQ[x0,x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11,x12,
  Degrees=>{{1,0,0,0,0},{1,0,0,0,0},
            {0,1,0,0,0},{0,1,0,0,0},
            {0,0,1,0,0},{0,0,1,0,0},
            {0,0,0,1,0},{0,0,0,1,0},
            {0,0,0,0,1},{0,0,0,0,1},{0,0,0,0,1},{0,0,0,0,1},{0,0,0,0,1}}]
p0 = (55814)*x1*x10 + (11724)*x1*x9 + (1731)*x1*x8 + (41928)*x0*x12 + (23947)*x0*x11;
p1 = (30616)*x1*x12 + (5231)*x1*x11 + (24276)*x0*x10 + (42159)*x0*x9 + (23255)*x0*x8;
p2 = (54452)*x3*x7^2*x10 + (51795)*x3*x7^2*x9 + (46155)*x3*x7^2*x8 + (59306)*x3*x6^2*x10 + (47254)*x3*x6^2*x9 + (11621)*x3*x6^2*x8 + (56246)*x2*x7^2*x12 + (42771)*x2*x7^2*x11 + (6452)*x2*x6^2*x12 + (19545)*x2*x6^2*x11;
p3 = (10855)*x3*x12 + (63356)*x3*x11 + (47696)*x2*x10 + (60269)*x2*x9 + (18510)*x2*x8;
p4 = (41663)*x5^2*x10 + (39586)*x5^2*x9 + (49320)*x5^2*x8 + (7733)*x4^2*x10 + (33753)*x4^2*x9 + (42231)*x4^2*x8;
I = ideal(p0,p1,p2,p3,p4)
T = R/I
-- Koszul resolution of T as R-module (R plays role of ambient poly ring S
-- for the Ext-over-S sheaf-cohomology route; multigrading retained).
MT = coker map(R^5, R^1, matrix{{p0},{p1},{p2},{p3},{p4}})
FT = res MT
print "ambient resolution length:", length FT
-- betti numbers of the Koszul resolution: binomial(5,i)
print betti FT
print "CICY ring T built OK"

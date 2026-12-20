(* Reduced algebra only. See exploration/SEAM_BALANCE.md and DOME_PORTAL.md.
   b = beta, k = K_B, j = spatial response, e = epsilon. Divide by B>0. *)
From Coq Require Import Reals Lra.
Open Scope R_scope.

Theorem aligned_nec : forall k j b e : R,
  0 < k < 2 -> 0 <= j <= 1 -> 0 < e ->
  (b-k)*(1+j) = 2-k ->
  - (4*e+b) + (1+2*e) < 0.
Proof.
  intros k j b e hk hj he hb.
  assert (0 < b-k) by nra.
  assert (2-k <= 2*(b-k)) by nra.
  lra.
Qed.

Theorem no_traceless_shell : forall b e : R,
  0 <= b -> 0 < e -> 0 < (4*e+b)+2*(1+2*e).
Proof. intros; lra. Qed.

(* m and l are squared masses. *)
Theorem portal_det : forall c s m l : R,
  c^2+s^2 = 1 ->
  (c^2*m+s^2*l)*(s^2*m+c^2*l)-(c*s*(m-l))^2 = m*l.
Proof.
  intros c s m l h.
  transitivity ((c^2+s^2)^2*m*l); [ring | rewrite h; ring].
Qed.

Print Assumptions aligned_nec.
Print Assumptions no_traceless_shell.
Print Assumptions portal_det.

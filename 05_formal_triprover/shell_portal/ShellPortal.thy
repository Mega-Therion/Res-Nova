theory ShellPortal
  imports Complex_Main
begin

lemma aligned_nec:
  fixes k j b e :: real
  assumes "0 < k" "k < 2" "0 \<le> j" "j \<le> 1" "0 < e"
          "(b-k)*(1+j) = 2-k"
  shows "- (4*e+b) + (1+2*e) < 0"
proof -
  have pos: "0 \<le> b-k"
  proof (rule ccontr)
    assume h: "\<not> 0 \<le> b-k"
    have "(b-k)*(1+j) \<le> 0"
      by (rule mult_nonpos_nonneg; use assms h in linarith)
    thus False using assms by linarith
  qed
  have "(b-k)*(1+j) \<le> (b-k)*2"
    by (rule mult_left_mono; use assms pos in linarith)
  then have "2-k \<le> b+b-(k+k)" using assms(6)
    by (simp only: mult_2_right assms(6); linarith)
  then show ?thesis using assms(1,5) by (simp only: mult_2; linarith)
qed

lemma no_traceless_shell:
  fixes b e :: real
  assumes "0 \<le> b" "0 < e"
  shows "0 < (4*e+b)+2*(1+2*e)"
  using assms by (simp only: distrib_left; linarith)

lemma portal_det:
  fixes c s m l :: real
  assumes "c^2+s^2 = 1"
  shows "(c^2*m+s^2*l)*(s^2*m+c^2*l)-(c*s*(m-l))^2 = m*l"
proof -
  have "(c^2*m+s^2*l)*(s^2*m+c^2*l)-(c*s*(m-l))^2 = (c^2+s^2)^2*m*l"
    by (simp add: power2_eq_square algebra_simps)
  then show ?thesis by (simp add: assms)
qed

end

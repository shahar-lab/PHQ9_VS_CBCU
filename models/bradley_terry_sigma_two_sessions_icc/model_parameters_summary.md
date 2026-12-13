Contents

1. [[#Housekeeping|Housekeeping]]
2. [[#σ choice consistency|σ: choice consistency]]
3. [[#u utilities (items + None)|u: utilities (items + None)]]
4. [[#Priors (.stan)|Priors]]

`bradley_terry_sigma_joint_icc` with one change: the utilities are written without σ, and σ enters only inside the softmax, as an inverse temperature (researcher's decision, 2026-12-13); names, priors and likelihood are otherwise unchanged, so the posterior is the same.

`u_std_subject_per_session` = the old model's `u_subject_per_session / sigma_subject_per_session`, so downstream jobs never divide by σ. The old `u_subject_per_session` (after σ) is still output in generated quantities, for comparison with the old fit and for the clinical read-outs in `models/bradley_terry_sigma_joint_icc/bradley_terry_sigma_joint_icc.R`.

# Housekeeping

The sizes, indices, session coding and trial data the model is built on.

<table style="width:50%;">
<caption style="text-align:left;">Counts</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>n_subjects</code></td><td>subjects</td><td>—</td></tr>
<tr><td><code>n_sessions</code></td><td>sessions</td><td>2</td></tr>
<tr><td><code>n_items</code></td><td>items, without None</td><td>—</td></tr>
<tr><td><code>n_utilities</code></td><td>items + None</td><td><code>n_items</code> + 1</td></tr>
<tr><td><code>n_trials</code></td><td>trials per subject per session</td><td>—</td></tr>
<tr><td><code>n_trials_total</code></td><td>all trials</td><td>—</td></tr>
</table>

<table style="width:50%;">
<caption style="text-align:left;">Indices</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Range</th></tr>
<tr><td><code>i</code></td><td>subject</td><td>1 … <code>n_subjects</code></td></tr>
<tr><td><code>j</code></td><td>session</td><td>1, 2</td></tr>
<tr><td><code>k</code></td><td>utility (None last)</td><td>1 … <code>n_utilities</code></td></tr>
<tr><td><code>none_index</code></td><td>utility index of None</td><td><code>n_utilities</code></td></tr>
<tr><td><code>t</code></td><td>trial</td><td>1 … <code>n_trials_total</code></td></tr>
</table>

<table style="width:50%;">
<caption style="text-align:left;">Trial data (what the model reads)</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Values</th></tr>
<tr><td><code>subject[t]</code></td><td>subject</td><td>1 … <code>n_subjects</code></td></tr>
<tr><td><code>session[t]</code></td><td>session</td><td>1, 2</td></tr>
<tr><td><code>offer_A[t]</code>, <code>offer_B[t]</code></td><td>the two items offered</td><td>1 … <code>n_items</code></td></tr>
<tr><td><code>choice[t]</code></td><td>what was chosen</td><td>1 = A, 2 = B, 3 = None</td></tr>
</table>

<table style="width:50%;">
<caption style="text-align:left;">Coding and constants</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>session_effect_coding</code></td><td>effect coding, scaled by ½</td><td>−½, +½</td></tr>
<tr><td><code>sum_to_zero_rescale</code></td><td>rescales the centred z's back to SD 1</td><td>√(<code>n_utilities</code> / (<code>n_utilities</code> − 1))</td></tr>
</table>

Effect coding scaled by ½: location = session midpoint, session effect = session 2 − session 1.

# σ: choice consistency

How consistently a subject chooses: σ is the inverse temperature of the softmax, so a higher σ means more predictable choices.

<table style="width:90%;">
<colgroup><col style="width:9%;"><col style="width:24%;"><col style="width:35%;"><col style="width:14%;"><col style="width:18%;"></colgroup>
<tr><th>Level</th><th>Name</th><th>What it is</th><th>Varies by</th><th>Role</th></tr>
<tr><td>Population</td><td><code>sigma_location_logscale</code></td><td>mean log σ</td><td>—</td><td>estimated</td></tr>
<tr><td>Population</td><td><code>sigma_scale_logscale</code></td><td>SD of the subject + subject × session random effects, combined</td><td>—</td><td>estimated</td></tr>
<tr><td>Population</td><td><code>sigma_session_effect_logscale</code></td><td>fixed effect of (session 2 − session 1), in log σ</td><td>—</td><td>estimated</td></tr>
<tr><td>Population</td><td><code>sigma_icc_consistency</code></td><td>correlation of log σ between sessions</td><td>—</td><td>estimated</td></tr>
<tr><td>Population</td><td><code>sigma_icc_agreement</code></td><td>as consistency, with the session effect counted as disagreement</td><td>—</td><td>derived; for reporting only</td></tr>
<tr><td>Individual</td><td><code>sigma_subject</code><br><code>sigma_subject_z</code></td><td>subject's stable σ (session midpoint)<br>its z-score: the same in both sessions</td><td>subject</td><td>derived; for reporting only<br>estimated, N(0, 1)</td></tr>
<tr><td>Individual</td><td><code>sigma_error_z</code></td><td>session-only z-score</td><td>subject, session</td><td>estimated, N(0, 1)</td></tr>
<tr><td>Individual</td><td><code>sigma_subject_per_session</code></td><td>subject's σ in session j</td><td>subject, session</td><td>derived; generates the choices (inside the softmax)</td></tr>
</table>

<pre style="width:90%; box-sizing:border-box; background:var(--code-background); padding:1em; border-radius:4px; overflow-x:auto;"><code>sigma_subject_per_session[i, j] = exp(
                                      sigma_location_logscale                                                        # fixed: intercept
                                    + sigma_session_effect_logscale * session_effect_coding[j]                       # fixed: session
                                    + sigma_scale_logscale * sqrt(sigma_icc_consistency)     * sigma_subject_z[i]    # random: subject
                                    + sigma_scale_logscale * sqrt(1 - sigma_icc_consistency) * sigma_error_z[i, j] ) # random: subject × session
sigma_subject[i]                = exp(
                                      sigma_location_logscale                                                        # fixed: intercept
                                    + sigma_scale_logscale * sqrt(sigma_icc_consistency)     * sigma_subject_z[i] )  # random: subject

sigma_icc_agreement             = sigma_icc_consistency * sigma_scale_logscale^2 / (sigma_scale_logscale^2 + sigma_session_effect_logscale^2 / 2)
</code></pre>

# u: utilities (items + None)

How much each subject prefers each symptom (sym) and None (tau) in each session; the population parameters describe `u_std`, the utility before σ.

<table style="width:90%;">
<colgroup><col style="width:9%;"><col style="width:24%;"><col style="width:35%;"><col style="width:14%;"><col style="width:18%;"></colgroup>
<tr><th>Level</th><th>Name</th><th>What it is</th><th>Varies by</th><th>Role</th></tr>
<tr><td>Population</td><td><code>u_location</code></td><td>mean <code>u_std</code>, at the session midpoint</td><td>utility</td><td>estimated; sums to 0</td></tr>
<tr><td>Population</td><td><code>u_scale</code></td><td>SD of the subject + subject × session random effects, combined (<code>u_std</code>)</td><td>—</td><td>fixed at 1, for identification</td></tr>
<tr><td>Population</td><td><code>u_session_effect</code></td><td>session 2 − session 1, in <code>u_std</code></td><td>utility</td><td>estimated; sums to 0</td></tr>
<tr><td>Population</td><td><code>u_sym_icc_consistency</code><br><code>u_tau_icc_consistency</code></td><td>correlation between sessions, shared by all items (Hypothesis 1)<br>the same for None</td><td>—<br>—</td><td>estimated<br>estimated</td></tr>
<tr><td>Population</td><td><code>u_icc_consistency_per_utility</code></td><td>the two consistency ICCs above as one vector: items, then None</td><td>utility</td><td>derived; generates the choices</td></tr>
<tr><td>Population</td><td><code>u_sym_icc_agreement</code><br><code>u_tau_icc_agreement</code></td><td>as consistency, with the session effects counted as disagreement (eq. [2])<br>the same for None</td><td>—<br>—</td><td>derived; for reporting only<br>derived; for reporting only</td></tr>
<tr><td>Individual</td><td><code>u_subject_z</code></td><td>subject's stable utility z-score: the same in both sessions</td><td>subject, utility</td><td>estimated, N(0, 1)</td></tr>
<tr><td>Individual</td><td><code>u_error_z</code></td><td>session-only z-score</td><td>subject, session, utility</td><td>estimated, N(0, 1)</td></tr>
<tr><td>Individual</td><td><code>u_std_subject_per_session</code><br><code>u_std_subject_per_session_z</code></td><td>subject's utility before σ in session j; = old <code>u_subject_per_session / sigma_subject_per_session</code><br>its z-score: ICC-weighted sum of the two z's, before centring</td><td>subject, session, utility</td><td>derived; generates the choices (× σ inside the softmax)<br>derived; generates the choices</td></tr>
<tr><td>Individual</td><td><code>u_std_sym_subject</code><br><code>u_std_tau_subject</code></td><td>subject's stable symptom utilities before σ (session midpoint)<br>subject's stable None utility before σ (session midpoint)</td><td>subject, symptom<br>subject</td><td>derived; for reporting only<br>derived; for reporting only</td></tr>
<tr><td>Individual</td><td><code>u_subject_per_session</code></td><td>σ × <code>u_std</code>: the old model's utility after σ, on the logit scale of the choice rule</td><td>subject, session, utility</td><td>derived (generated quantities); for comparison only</td></tr>
</table>

<pre style="width:90%; box-sizing:border-box; background:var(--code-background); padding:1em; border-radius:4px; overflow-x:auto;"><code>u_icc_consistency_per_utility    = c(rep(u_sym_icc_consistency, n_items), u_tau_icc_consistency)                     # ICC per utility: items share one, None has its own
u_std_subject_per_session_z      =     sqrt(u_icc_consistency_per_utility)     * u_subject_z[i, ]                    # random: subject
                                     + sqrt(1 - u_icc_consistency_per_utility) * u_error_z[i, j, ]                   # random: subject × session
u_std_subject_per_session[i, j, k] =   u_location[k]                                                                 # fixed: intercept
                                     + u_session_effect[k] * session_effect_coding[j]                                # fixed: session
                                     + u_scale * sum_to_zero_rescale
                                       * (u_std_subject_per_session_z[k] - mean(u_std_subject_per_session_z))        # random: both, centred

P(choice[t])                     = softmax( sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, offer_A[t]],
                                            sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, offer_B[t]],
                                            sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, none_index] )

u_subject_per_session[i, j, k]   = sigma_subject_per_session[i, j] * u_std_subject_per_session[i, j, k]               # generated quantities

u_sym_icc_agreement              = u_sym_icc_consistency / (1 + mean(u_session_effect[1:n_items]^2) / 2)
u_tau_icc_agreement              = u_tau_icc_consistency / (1 + u_session_effect[none_index]^2 / 2)
</code></pre>

# Priors (.stan)

The prior distributions of the estimated parameters in the .stan; unchanged from `bradley_terry_sigma_joint_icc`.

<table style="width:90%;">
<colgroup><col style="width:33%;"><col style="width:67%;"></colgroup>
<tr><th>Name</th><th>Prior</th></tr>
<tr><td><code>sigma_location_logscale</code></td><td>Normal(1.6, 0.75)</td></tr>
<tr><td><code>sigma_scale_logscale</code></td><td>Half-Normal(0, 1)</td></tr>
<tr><td><code>sigma_session_effect_logscale</code></td><td>Normal(0, 0.5)</td></tr>
<tr><td>all three consistency ICCs</td><td>Beta(1, 1)</td></tr>
<tr><td><code>u_location</code></td><td>Normal(0, 1) per utility, sum-to-zero</td></tr>
<tr><td><code>u_session_effect</code></td><td>Normal(0, 0.5) per utility, sum-to-zero</td></tr>
<tr><td>every <code>_z</code></td><td>Normal(0, 1)</td></tr>
</table>

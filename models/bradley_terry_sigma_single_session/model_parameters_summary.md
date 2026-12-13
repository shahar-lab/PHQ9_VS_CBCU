Contents

1. [[#Housekeeping|Housekeeping]]
2. [[#σ choice consistency|σ: choice consistency]]
3. [[#u utilities (items + None)|u: utilities (items + None)]]
4. [[#Priors (.stan)|Priors]]

One session per fit: `bradley_terry_sigma_joint_icc` with the second session removed (no session index, session effects, ICCs or error z-scores); every remaining name and prior is unchanged.

The utilities are written without σ (`u_std_subject`), and σ enters only inside the softmax, as an inverse temperature (researcher's decision, 2026-12-13). `u_std_subject` equals the joint fit's `u_subject_per_session / sigma_subject_per_session` as a quantity (the utility before σ, in that session), so the profiles are directly comparable; the estimates differ, because the joint model pulls a subject's two sessions towards each other and this one does not.

# Housekeeping

The sizes, indices and trial data the model is built on.

<table style="width:50%;">
<caption style="text-align:left;">Counts</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>n_subjects</code></td><td>subjects</td><td>—</td></tr>
<tr><td><code>n_items</code></td><td>items, without None</td><td>—</td></tr>
<tr><td><code>n_utilities</code></td><td>items + None</td><td><code>n_items</code> + 1</td></tr>
<tr><td><code>n_trials</code></td><td>trials per subject</td><td>—</td></tr>
<tr><td><code>n_trials_total</code></td><td>all trials</td><td>—</td></tr>
</table>

<table style="width:50%;">
<caption style="text-align:left;">Indices</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Range</th></tr>
<tr><td><code>i</code></td><td>subject</td><td>1 … <code>n_subjects</code></td></tr>
<tr><td><code>k</code></td><td>utility (None last)</td><td>1 … <code>n_utilities</code></td></tr>
<tr><td><code>none_index</code></td><td>utility index of None</td><td><code>n_utilities</code></td></tr>
<tr><td><code>t</code></td><td>trial</td><td>1 … <code>n_trials_total</code></td></tr>
</table>

<table style="width:50%;">
<caption style="text-align:left;">Trial data (what the model reads)</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Values</th></tr>
<tr><td><code>subject[t]</code></td><td>subject</td><td>1 … <code>n_subjects</code></td></tr>
<tr><td><code>offer_A[t]</code>, <code>offer_B[t]</code></td><td>the two items offered</td><td>1 … <code>n_items</code></td></tr>
<tr><td><code>choice[t]</code></td><td>what was chosen</td><td>1 = A, 2 = B, 3 = None</td></tr>
</table>

<table style="width:50%;">
<caption style="text-align:left;">Constants</caption>
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>sum_to_zero_rescale</code></td><td>rescales the centred z's back to SD 1</td><td>√(<code>n_utilities</code> / (<code>n_utilities</code> − 1))</td></tr>
</table>

# σ: choice consistency

How consistently a subject chooses: σ is the inverse temperature of the softmax, so a higher σ means more predictable choices.

<table style="width:90%;">
<colgroup><col style="width:9%;"><col style="width:24%;"><col style="width:35%;"><col style="width:14%;"><col style="width:18%;"></colgroup>
<tr><th>Level</th><th>Name</th><th>What it is</th><th>Varies by</th><th>Role</th></tr>
<tr><td>Population</td><td><code>sigma_location_logscale</code></td><td>mean log σ</td><td>—</td><td>estimated</td></tr>
<tr><td>Population</td><td><code>sigma_scale_logscale</code></td><td>SD of log σ between subjects</td><td>—</td><td>estimated</td></tr>
<tr><td>Individual</td><td><code>sigma_subject</code><br><code>sigma_subject_z</code></td><td>subject's σ<br>its z-score</td><td>subject</td><td>derived; generates the choices<br>estimated, N(0, 1)</td></tr>
</table>

<pre style="width:90%; box-sizing:border-box; background:var(--code-background); padding:1em; border-radius:4px; overflow-x:auto;"><code>sigma_subject[i] = exp(
                       sigma_location_logscale                                  # fixed: intercept
                     + sigma_scale_logscale * sigma_subject_z[i] )              # random: subject
</code></pre>

# u: utilities (items + None)

How much each subject prefers each symptom (sym) and None (tau); the population parameters describe `u_std_subject`, the utility before σ.

<table style="width:90%;">
<colgroup><col style="width:9%;"><col style="width:24%;"><col style="width:35%;"><col style="width:14%;"><col style="width:18%;"></colgroup>
<tr><th>Level</th><th>Name</th><th>What it is</th><th>Varies by</th><th>Role</th></tr>
<tr><td>Population</td><td><code>u_location</code></td><td>mean standardised utility</td><td>utility</td><td>estimated; sums to 0</td></tr>
<tr><td>Population</td><td><code>u_scale</code></td><td>SD of the subject random effects (standardised utility)</td><td>—</td><td>fixed at 1, for identification</td></tr>
<tr><td>Individual</td><td><code>u_std_subject</code><br><code>u_subject_z</code></td><td>subject's utility before σ<br>its z-score</td><td>subject, utility</td><td>derived; generates the choices (× σ in the softmax)<br>estimated, N(0, 1)</td></tr>
<tr><td>Individual</td><td><code>u_std_sym_subject</code><br><code>u_std_tau_subject</code></td><td>symptoms: <code>u_std_subject[, 1:n_items]</code><br>None: <code>u_std_subject[, none_index]</code></td><td>subject, symptom<br>subject</td><td>derived in R; for reporting only<br>derived in R; for reporting only</td></tr>
<tr><td>Individual</td><td><code>u_subject</code></td><td>subject's utility after σ (σ × <code>u_std_subject</code>)</td><td>subject, utility</td><td>derived (generated quantities); for comparison only</td></tr>
</table>

<pre style="width:90%; box-sizing:border-box; background:var(--code-background); padding:1em; border-radius:4px; overflow-x:auto;"><code>u_std_subject[i, k] =     u_location[k]                                         # fixed: intercept
                        + u_scale * sum_to_zero_rescale
                          * (u_subject_z[i, k] - mean(u_subject_z[i, ]))        # random: subject, centred

P(choice[t])        = softmax( sigma_subject[i] * u_std_subject[i, offer_A[t]],
                               sigma_subject[i] * u_std_subject[i, offer_B[t]],
                               sigma_subject[i] * u_std_subject[i, none_index] )

u_subject[i, k]     = sigma_subject[i] * u_std_subject[i, k]                    # generated quantities
</code></pre>

# Priors (.stan)

The prior distributions of the estimated parameters in the .stan.

<table style="width:90%;">
<colgroup><col style="width:33%;"><col style="width:67%;"></colgroup>
<tr><th>Name</th><th>Prior</th></tr>
<tr><td><code>sigma_location_logscale</code></td><td>Normal(1.6, 0.75)</td></tr>
<tr><td><code>sigma_scale_logscale</code></td><td>Half-Normal(0, 1)</td></tr>
<tr><td><code>u_location</code></td><td>Normal(0, 1) per utility, sum-to-zero</td></tr>
<tr><td>every <code>_z</code></td><td>Normal(0, 1)</td></tr>
</table>

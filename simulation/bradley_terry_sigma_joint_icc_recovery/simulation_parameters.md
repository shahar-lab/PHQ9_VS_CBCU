Contents

1. [[#Design|Design]]
2. [[#True values, all runs|True values, all runs]]
3. [[#True values, per run|True values, per run]]
4. [[#Simulation settings|Simulation settings]]

# Design

The size of the simulated study: how many subjects, sessions, items and trials.

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>n_subjects</code></td><td>subjects (the real sample)</td><td>185</td></tr>
<tr><td><code>n_sessions</code></td><td>sessions</td><td>2</td></tr>
<tr><td><code>n_items</code></td><td>items, without None</td><td>15</td></tr>
<tr><td><code>n_utilities</code></td><td>items + None</td><td>16</td></tr>
<tr><td><code>n_trials</code></td><td>trials per subject per session: every pair once</td><td>105</td></tr>
<tr><td><code>n_trials_total</code></td><td>all trials</td><td>38,850</td></tr>
<tr><td><code>run_names</code></td><td>runs</td><td>3</td></tr>
</table>

# True values, all runs

The population values that are the same in all three runs, matched to the real data.

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>sigma_location_logscale</code></td><td>mean log σ</td><td>1.65</td></tr>
<tr><td><code>sigma_scale_logscale</code></td><td>SD of the random effects, combined</td><td>0.45</td></tr>
<tr><td><code>sigma_session_effect_logscale</code></td><td>session 2 − session 1, in log σ</td><td>0.20</td></tr>
<tr><td><code>sigma_session</code></td><td>median σ per session (derived)</td><td>4.7 / 5.8</td></tr>
<tr><td><code>u_scale</code></td><td>fixed in the model</td><td>1</td></tr>
</table>

# True values, per run

The consistency ICCs set in each run, crossed so that the three are not tied to each other, and the agreement ICCs they imply.

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:21.67%;"><col style="width:21.67%;"><col style="width:21.66%;"></colgroup>
<tr><th>Name</th><th>Run 1</th><th>Run 2</th><th>Run 3</th></tr>
<tr><td><code>sigma_icc_consistency</code></td><td>0.5</td><td>0.7</td><td>0.9</td></tr>
<tr><td><code>u_sym_icc_consistency</code></td><td>0.8</td><td>0.6</td><td>0.4</td></tr>
<tr><td><code>u_tau_icc_consistency</code></td><td>0.7</td><td>0.9</td><td>0.5</td></tr>
<tr><td><code>sigma_icc_agreement</code> (derived)</td><td>0.46</td><td>0.64</td><td>0.82</td></tr>
<tr><td><code>u_sym_icc_agreement</code> (derived)</td><td>≈ 0.77</td><td>≈ 0.58</td><td>≈ 0.38</td></tr>
<tr><td><code>u_tau_icc_agreement</code> (derived)</td><td>after the draw</td><td>after the draw</td><td>after the draw</td></tr>
</table>

# Simulation settings

How the utility locations and session effects are drawn in each run.

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>u_sym_location_spread</code></td><td>SD the 15 item locations are drawn from</td><td>0.7</td></tr>
<tr><td><code>u_tau_location</code></td><td>None location, fixed (~27% None, as in the real data)</td><td>−0.25</td></tr>
<tr><td><code>u_session_effect_spread</code></td><td>SD the 16 session effects are drawn from</td><td>0.3</td></tr>
</table>

<pre style="width:90%; box-sizing:border-box; background:var(--code-background); padding:1em; border-radius:4px; overflow-x:auto;"><code>u_location[1:15]  = draw - mean(draw) - u_tau_location / 15                      # draw ~ Normal(0, u_sym_location_spread), 15 values
u_location[16]    = u_tau_location                                               # all 16 sum to 0
u_session_effect  = draw - mean(draw)                                          # draw ~ Normal(0, u_session_effect_spread), 16 values
every _z          ~ Normal(0, 1)
</code></pre>

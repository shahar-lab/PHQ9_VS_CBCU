Contents

1. [[#Design|Design]]
2. [[#True values, all runs|True values, all runs]]
3. [[#True values, per run|True values, per run]]
4. [[#Simulation settings|Simulation settings]]

# Design

Sample-size recovery: excellent consistency ICC in every run; number of subjects varies.

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>n_subjects_runs</code></td><td>subjects per run</td><td>200 / 400 / 600</td></tr>
<tr><td><code>n_sessions</code></td><td>sessions</td><td>2</td></tr>
<tr><td><code>n_items</code></td><td>items, without None</td><td>15</td></tr>
<tr><td><code>n_utilities</code></td><td>items + None</td><td>16</td></tr>
<tr><td><code>n_trials</code></td><td>trials per subject per session: every pair once</td><td>105</td></tr>
<tr><td><code>run_names</code></td><td>runs</td><td>3</td></tr>
</table>

# True values, all runs

Population values shared by all three runs (excellent ICC).

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>consistency_icc</code></td><td>sigma, item, and tau consistency ICC</td><td>0.90</td></tr>
<tr><td><code>sigma_location_logscale</code></td><td>mean log σ</td><td>1.65</td></tr>
<tr><td><code>sigma_scale_logscale</code></td><td>SD of the random effects, combined</td><td>0.45</td></tr>
<tr><td><code>sigma_session_effect_logscale</code></td><td>session 2 − session 1, in log σ</td><td>0.05</td></tr>
<tr><td><code>u_scale</code></td><td>fixed in the model</td><td>1</td></tr>
</table>

# True values, per run

Only sample size changes across runs.

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:21.67%;"><col style="width:21.67%;"><col style="width:21.66%;"></colgroup>
<tr><th>Name</th><th>Run 1</th><th>Run 2</th><th>Run 3</th></tr>
<tr><td><code>n_subjects</code></td><td>200</td><td>400</td><td>600</td></tr>
<tr><td><code>sigma_icc_consistency</code></td><td>0.90</td><td>0.90</td><td>0.90</td></tr>
<tr><td><code>u_sym_icc_consistency</code></td><td>0.90</td><td>0.90</td><td>0.90</td></tr>
<tr><td><code>u_tau_icc_consistency</code></td><td>0.90</td><td>0.90</td><td>0.90</td></tr>
</table>

# Simulation settings

<table style="width:90%;">
<colgroup><col style="width:35%;"><col style="width:40%;"><col style="width:25%;"></colgroup>
<tr><th>Name</th><th>What it is</th><th>Value</th></tr>
<tr><td><code>u_sym_location_spread</code></td><td>SD the 15 item locations are drawn from</td><td>0.7</td></tr>
<tr><td><code>u_tau_location</code></td><td>None location, fixed (~27% None)</td><td>−0.25</td></tr>
<tr><td><code>u_session_effect_spread</code></td><td>SD the 16 session effects</td><td>0.05</td></tr>
<tr><td><code>n_chains</code> / warmup / sampling</td><td>cmdstanr</td><td>4 / 500 / 500</td></tr>
</table>

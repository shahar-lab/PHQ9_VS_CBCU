---
theme: default
title: Measuring depression by choice
info: CBCU vs PHQ-9 — test-retest study. Shahar-Lab, Tel Aviv University.
colorSchema: light
aspectRatio: 16/9
canvasWidth: 980
fonts:
  sans: Inter
  weights: '300,400,500,600,700'
transition: fade
layout: cover
class: cover
---

<div class="eyebrow">Shahar-Lab · Tel Aviv University</div>

# Measuring depression<br>by choice

<p class="lead">Test-retest reliability of a pairwise-choice task (CBCU)<br>compared with the PHQ-9 questionnaire</p>

<div class="authors">Lihi Nagar · Ido Ben-Artzi · Michal Kahn · Yair Bar-Haim · Nitzan Shahar</div>

<!--
Opening: the PHQ-9 is the standard, but a Likert rating carries less information than we treat it as carrying.
-->

---
layout: default
---

<div class="eyebrow">The problem</div>

# What a questionnaire rating can't tell us

<div class="grid grid-cols-2 gap-14 mt-10">

<div>
  <div class="card-label">Attention</div>

  <div class="likert">
    <span>0</span><span>1</span><span>2</span><span class="on">3</span>
  </div>
  <div class="likert-caption">"Feeling tired or having little energy"</div>

  <div class="fork">
    <div>A severe symptom?</div>
    <div class="or">or</div>
    <div>An inattentive respondent?</div>
  </div>

  <p class="small">A single rating has no built-in way to detect a lack of attention. A high score looks the same either way.</p>
</div>

<div>
  <div class="card-label">Uncertainty</div>

  <div class="items">
    <div><span>Item 1</span><b>2</b><i class="sure">certain</i></div>
    <div><span>Item 2</span><b>2</b><i class="unsure">guessing</i></div>
    <div><span>Item 3</span><b>2</b><i class="unsure">unsure</i></div>
  </div>
  <div class="sum">Sum score: every item counts the same</div>

  <p class="small">The respondent's confidence in each rating is never recorded, so every item is treated as equally indicative.</p>
</div>

</div>

<!--
Attention: infrequency items can flag pervasive inattention, but they say nothing about any specific rating.
Uncertainty: a "2" given confidently and a "2" given as a guess enter the sum identically.
-->

---

<div class="eyebrow">The problem</div>

# Response styles shape Likert ratings

<div class="grid grid-cols-2 gap-14 mt-10">

<div>
  <div class="card-label">Acquiescence</div>
  <p class="small">A tendency to agree with or endorse items whatever their content.</p>
</div>

<div>
  <div class="card-label">Extreme response style (ERS)</div>
  <p class="small">A tendency to use the ends of the scale instead of the middle.</p>
</div>

</div>

<div class="styles mt-10">
  <div class="styles-head"><span></span><span>0</span><span>1</span><span>2</span><span>3</span></div>
  <div class="styles-row"><span>Moderate responder</span><i></i><i class="on"></i><i></i><i></i></div>
  <div class="styles-row"><span>Acquiescent responder</span><i></i><i></i><i class="on"></i><i></i></div>
  <div class="styles-row"><span>Extreme responder</span><i></i><i></i><i></i><i class="on"></i></div>
  <div class="styles-note">Same experience of a symptom, three different ratings</div>
</div>

<p class="takeaway">The score mixes the symptom with the way the person uses the scale.</p>

<!--
Illustration only, not data: three people with the same experience produce different ratings because of how they use the scale.
-->

---

<div class="eyebrow">The CBCU task</div>

# Choose between two symptoms

<div class="grid grid-cols-[1.1fr_1fr] gap-12 mt-6 items-start">

<div class="trial">
  <div class="trial-q">Which problem bothered you more over the past two weeks?</div>
  <div class="trial-pair">
    <div>Feeling tired or having little energy</div>
    <div>Trouble falling or staying asleep</div>
  </div>
  <div class="trial-none">Neither bothered me</div>
</div>

<div class="facts">
  <div><b>15</b><span>symptoms: the PHQ-9 with compound items split</span></div>
  <div><b>105</b><span>trials: every pair once, in 4 blocks</span></div>
  <div><b>2</b><span>sessions, same procedure, PHQ-9 then CBCU</span></div>
</div>

</div>

<div class="model mt-8">
  <div class="model-title">Bradley–Terry model, per participant and session</div>
  <div class="grid grid-cols-3 gap-8">
    <div><b>Utilities</b><span>The burden of each of the 15 symptoms</span></div>
    <div><b>τ</b><span>The utility of "Neither": an individual burden threshold</span></div>
    <div><b>σ</b><span>Choice consistency: separates signal from noisy responding</span></div>
  </div>
</div>

<!--
Ties back to the limitations:
- sigma is a per-person measure of how consistent choices are, so inattentive responding shows up as low sigma rather than as high symptom scores
- every estimate has a posterior, so we know how certain we are about each person's utilities
- there is no rating scale, so acquiescence and extreme response style have nothing to act on
-->

---

<div class="eyebrow">Sample</div>

# Participants

<div class="grid grid-cols-[1fr_1.15fr] gap-14 mt-8">

<div class="flow">
  <div class="flow-step"><b>240</b><span>began the study on Prolific</span></div>
  <div class="flow-cut">− 33 did not complete both sessions</div>
  <div class="flow-cut">− 9 left the study window (&gt; 2 times or &gt; 30 s)</div>
  <div class="flow-cut">− 13 made &gt; 4 errors on the task quiz</div>
  <div class="flow-step final"><b>185</b><span>in the final sample</span></div>
</div>

<div class="stats">
  <div><b>38,850</b><span>CBCU trials</span></div>
  <div><b>38.7</b><span>mean age (SD 11.5, range 19–66)</span></div>
  <div><b>108 / 76</b><span>women / men (1 not disclosed)</span></div>
  <div><b>23.8%</b><span>prior diagnosis of depression</span></div>
  <div><b>13.5%</b><span>currently on medication for depression</span></div>
  <div class="placeholder-stat"><b>[ M (SD) ]</b><span>PHQ-9 sum, time 1 — to add</span></div>
</div>

</div>

<!--
Source: preprocessing/output/processed/15_participants_excerpt.md and exclusion.md.
No exclusions based on RT. PHQ-9 sum descriptives still to be filled in.
-->

---
layout: center
class: section
---

<div class="eyebrow">Results</div>

# Clinical report

<p class="lead">What the task tells us about one person</p>

---

<div class="eyebrow">Clinical report · example 1</div>

# Symptom priorities for one participant

<p class="caption">Session 1 · PHQ-9 = 16 · 10 of 15 symptoms chosen over "Neither" · choice consistency at the 36th percentile</p>

<div class="crop-top"><img class="figure-wide" src="/figures/14_clinical_report_v3_recommended.png" /></div>

<!--
A: win rate of each symptom against the person's other 14, coloured by their PHQ-9 answer for that item.
B: distance from the typical participant, in SDs.
Point to where the CBCU separates items the PHQ-9 rated identically (several items all rated 3).
Posterior medians only for now; intervals come after the refit with saved individual draws.
-->

---

<div class="eyebrow">Clinical report · more examples</div>

# Further examples

<div class="grid grid-cols-2 gap-8 mt-8">
  <div class="placeholder">
    <b>Example 2</b>
    <span>Clinical report for a second participant</span>
  </div>
  <div class="placeholder">
    <b>Example 3</b>
    <span>Clinical report for a third participant</span>
  </div>
</div>

<!--
Placeholder: add reports for further participants once generated (e.g. a low and a high PHQ-9 example).
-->

---

<div class="eyebrow">Results · population</div>

<div class="grid grid-cols-[1fr_1.25fr] gap-10 h-full">

<div class="pt-2">

# Symptom utilities across the sample

<ul class="points">
  <li>Fatigue, sleep trouble and loss of interest carry the most burden</li>
  <li>Thoughts of death or self-harm and slowed movement carry the least</li>
  <li>"Neither" sits in the middle of the hierarchy</li>
  <li>Individuals spread widely around each population value</li>
</ul>

<div class="legend">
  <span><i class="dot t1"></i>time 1</span>
  <span><i class="dot t2"></i>time 2</span>
  <span><i class="dot pop"></i>population (90% CI)</span>
</div>

</div>

<img class="figure-tall" src="/figures/10_population_and_individual_u.png" />

</div>

<!--
Each dot is one participant at one session (utility before sigma). The black eye is the posterior of the population utility with its 90% CI.
Items are ordered by the population median.
-->

---

<div class="eyebrow">Results · reliability</div>

<div class="grid grid-cols-[1fr_1.05fr] gap-10 h-full">

<div class="pt-2">

# Test-retest reliability

<table class="icc">
  <thead><tr><th></th><th>Consistency</th><th>Agreement</th></tr></thead>
  <tbody>
    <tr><td>Symptom utilities</td><td class="hi">0.94</td><td>0.93</td></tr>
    <tr><td>"Neither" (τ)</td><td class="hi">0.94</td><td>0.94</td></tr>
    <tr><td>Choice consistency (σ)</td><td class="hi">0.82</td><td>0.76</td></tr>
    <tr class="ref"><td>PHQ-9 sum score</td><td colspan="2">0.92</td></tr>
    <tr class="ref"><td>PHQ-9 items</td><td colspan="2">0.65</td></tr>
  </tbody>
</table>

<p class="note">ICC posterior medians, N = 185. CBCU: joint two-session model. PHQ-9: separate ICC fit (analysis/beta_tau_halfnormal_stz).</p>

</div>

<img class="figure-square" src="/figures/04_icc_posteriors.png" />

</div>

<!--
Preregistered threshold was ICC > 0.80 for utilities, beta/sigma and tau.
Item level is where the contrast with the PHQ-9 is: 0.94 for the CBCU symptom utilities against 0.65 for the PHQ-9 items.
-->

---

<div class="eyebrow">Results · validity</div>

# Relation to the PHQ-9

<div class="placeholder tall mt-8">
  <b>Figure to come</b>
  <span>CBCU symptom utilities vs PHQ-9 item ratings · τ and σ vs PHQ-9 sum score</span>
</div>

<!--
Placeholder: no PHQ-9 correlation figure exists yet for the joint sigma model.
-->

---
layout: center
class: end
---

# Thank you

<div class="authors">Shahar-Lab · Tel Aviv University</div>

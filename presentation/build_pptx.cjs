// Builds cbcu_presentation.pptx from the figures in analysis/sigma_joint_icc/output/.
// Rerun after the model is refitted:  node build_pptx.cjs
const fs = require("fs");
const path = require("path");
const pptxgen = require("pptxgenjs");

const project_root = path.join(__dirname, "..");
const fig_dir      = path.join(project_root, "analysis", "sigma_joint_icc", "output");
const out_file     = path.join(__dirname, "cbcu_presentation.pptx");
const { applyTheme } = require("./apply_theme.cjs"); // writes THEME colours into the deck

const THEME = {
  name: "CBCU clean",
  headFontFace: "Calibri",
  bodyFontFace: "Calibri",
  colors: {
    dk1: "1A1D23", lt1: "FFFFFF", dk2: "5F6672", lt2: "F4F5F7",
    accent1: "0072B2", accent2: "E69F00", accent3: "E3E5E9", accent4: "C9CED6",
    accent5: "009E73", accent6: "D55E00", hlink: "0072B2", folHlink: "5F6672",
  },
};
const HEX = THEME.colors;

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.33 x 7.5 in
pres.title  = "Choosing between symptoms instead of rating them";
pres.author = "Shahar-Lab";
pres.theme  = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;

const W = 13.333, M = 0.6, CW = W - 2 * M;

//### LAYOUTS ####

pres.defineSlideMaster({
  title: "Cover",
  background: { color: HEX.lt1 },
  objects: [
    { placeholder: { options: { name: "eyebrow", type: "body", align: "center", x: M, y: 2.2, w: CW, h: 0.4, fontSize: 13, bold: true, color: C.accent1, charSpacing: 2, margin: 0 }, text: "" } },
    { placeholder: { options: { name: "title", type: "title", align: "center", x: M, y: 2.65, w: CW, h: 1.75, fontSize: 54, bold: true, color: C.text1, valign: "top", margin: 0 }, text: "" } },
    { placeholder: { options: { name: "subtitle", type: "body", align: "center", x: M, y: 4.85, w: CW, h: 0.9, fontSize: 20, color: C.text2, valign: "top", margin: 0 }, text: "" } },
  ],
});

pres.defineSlideMaster({
  title: "Section",
  background: { color: HEX.lt1 },
  objects: [
    { placeholder: { options: { name: "eyebrow", type: "body", align: "left", x: 3.2, y: 2.75, w: 7, h: 0.4, fontSize: 13, bold: true, color: C.accent1, charSpacing: 2, margin: 0 }, text: "" } },
    { placeholder: { options: { name: "title", type: "title", align: "left", x: 3.2, y: 3.15, w: 8, h: 1.0, fontSize: 48, bold: true, color: C.text1, margin: 0 }, text: "" } },
    { placeholder: { options: { name: "subtitle", type: "body", align: "left", x: 3.2, y: 4.2, w: 9.5, h: 0.6, fontSize: 20, color: C.text2, margin: 0 }, text: "" } },
  ],
});

pres.defineSlideMaster({
  title: "Content",
  background: { color: HEX.lt1 },
  objects: [
    { placeholder: { options: { name: "eyebrow", type: "body", align: "left", x: M, y: 0.45, w: 8, h: 0.35, fontSize: 12, bold: true, color: C.accent1, charSpacing: 2, margin: 0 }, text: "" } },
    { placeholder: { options: { name: "title", type: "title", align: "left", x: M, y: 0.8, w: CW, h: 0.8, fontSize: 36, bold: true, color: C.text1, valign: "top", margin: 0 }, text: "" } },
  ],
  slideNumber: { x: W - M - 0.6, y: 7.0, w: 0.6, h: 0.3, fontSize: 10, color: HEX.dk2, align: "right" },
});

//### HELPERS ####

// Pixel size of a PNG, read from its header, so a figure keeps its aspect ratio after a rerun.
function pngSize(file) {
  const buf = fs.readFileSync(file);
  return { w: buf.readUInt32BE(16), h: buf.readUInt32BE(20) };
}

// Pixel size of a JPEG, read from its SOF marker.
function jpegSize(file) {
  const buf = fs.readFileSync(file);
  let i = 2;
  while (i < buf.length) {
    const marker = buf[i + 1], len = buf.readUInt16BE(i + 2);
    if (marker >= 0xC0 && marker <= 0xCF && ![0xC4, 0xC8, 0xCC].includes(marker))
      return { w: buf.readUInt16BE(i + 7), h: buf.readUInt16BE(i + 5) };
    i += 2 + len;
  }
  throw new Error("No SOF marker in " + file);
}

// Place an image of height h at (x, y), keeping its aspect ratio; returns its width.
// tag_px: [w, h] in source pixels of a panel tag ("A", "C") in the top-left corner,
// hidden under a white box because the slide shows the panel on its own.
const asset_dir = path.join(__dirname, "assets");
function assetImage(s, file, x, y, h, alt, tag_px) {
  const img = path.join(asset_dir, file);
  const px  = /\.png$/i.test(file) ? pngSize(img) : jpegSize(img);
  const w   = h * px.w / px.h;
  s.addImage({ path: img, x, y, w, h, altText: alt });
  if (tag_px) {
    const k = h / px.h;
    s.addShape(pres.shapes.RECTANGLE, { x, y, w: tag_px[0] * k, h: tag_px[1] * k, fill: { color: "FFFFFF" }, line: { type: "none" }, objectName: "Panel tag mask" });
  }
  return w;
}

function content(section, eyebrow, title) {
  const s = pres.addSlide({ masterName: "Content", sectionTitle: section });
  s.addText(eyebrow.toUpperCase(), { placeholder: "eyebrow" });
  s.addText(title, { placeholder: "title" });
  return s;
}

function text(s, str, opt) {
  s.addText(str, Object.assign({ isTextBox: true, margin: 0, fontSize: 16, color: C.text1, valign: "top" }, opt));
}

function card(s, x, y, w, h, name) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.12, fill: { color: C.background2 }, line: { type: "none" }, objectName: name });
}

function rule(s, x, y, w, name) {
  s.addShape(pres.shapes.LINE, { x, y, w, h: 0, line: { color: C.accent3, width: 1 }, objectName: name });
}

function placeholderBox(s, x, y, w, h, head, sub, name) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h, rectRadius: 0.12, fill: { color: C.background2 }, line: { color: C.accent4, width: 1.25, dashType: "dash" }, objectName: name });
  text(s, [
    { text: head, options: { bold: true, fontSize: 18, color: C.text2, breakLine: true } },
    { text: sub, options: { fontSize: 14, color: C.text2 } },
  ], { x, y, w, h, align: "center", valign: "middle", paraSpaceAfter: 4 });
}

//### 1. COVER ####

pres.addSection({ title: "Background" });
let s = pres.addSlide({ masterName: "Cover", sectionTitle: "Background" });
s.addText("SHAHAR-LAB · TEL AVIV UNIVERSITY", { placeholder: "eyebrow" });
s.addText([{ text: "Choosing between symptoms", options: { breakLine: true } }, { text: "instead of rating them" }], { placeholder: "title" });
s.addText("A pairwise-choice task (CBCU) compared with the PHQ-9 questionnaire on test-retest reliability", { placeholder: "subtitle" });
s.addNotes("Opening: the PHQ-9 is the standard, but a Likert rating carries less information than we treat it as carrying.");

//### 2. ATTENTION AND UNCERTAINTY ####

s = content("Background", "The problem", "What a questionnaire rating can't tell us");
const cw = (CW - 0.4) / 2, cy = 1.95, ch = 4.85, x2 = M + cw + 0.4;

card(s, M, cy, cw, ch, "Attention card");
text(s, "Attention", { x: M + 0.4, y: cy + 0.35, w: cw - 0.8, h: 0.45, fontSize: 22, bold: true });
["0", "1", "2", "3"].forEach((v, i) => {
  const on = v === "3";
  s.addShape(pres.shapes.OVAL, { x: M + 0.4 + i * 0.75, y: cy + 1.05, w: 0.6, h: 0.6, fill: { color: on ? C.text1 : C.background1 }, line: { color: on ? C.text1 : C.accent4, width: 1.25 }, objectName: `Likert option ${v}` });
  text(s, v, { x: M + 0.4 + i * 0.75, y: cy + 1.05, w: 0.6, h: 0.6, align: "center", valign: "middle", fontSize: 16, bold: on, color: on ? C.background1 : C.text2 });
});
text(s, "“Feeling tired or having little energy”", { x: M + 0.4, y: cy + 1.8, w: cw - 0.8, h: 0.35, fontSize: 13, italic: true, color: C.text2 });
text(s, [
  { text: "A severe symptom?", options: { bold: true, breakLine: true } },
  { text: "or ", options: { color: C.text2 } },
  { text: "an inattentive respondent?", options: { bold: true } },
], { x: M + 0.4, y: cy + 2.3, w: cw - 0.8, h: 0.8, fontSize: 18 });
text(s, "A single rating has no built-in way to detect a lack of attention. A high score looks the same either way.", { x: M + 0.4, y: cy + 3.25, w: cw - 0.8, h: 1.2, color: C.text2 });

card(s, x2, cy, cw, ch, "Uncertainty card");
text(s, "Uncertainty", { x: x2 + 0.4, y: cy + 0.35, w: cw - 0.8, h: 0.45, fontSize: 22, bold: true });
[["Item 1", "certain"], ["Item 2", "guessing"], ["Item 3", "unsure"]].forEach(([item, conf], i) => {
  const ry = cy + 1.0 + i * 0.5;
  text(s, item, { x: x2 + 0.4, y: ry, w: 2.0, h: 0.4, valign: "middle" });
  text(s, "2", { x: x2 + 2.6, y: ry, w: 0.6, h: 0.4, valign: "middle", align: "center", bold: true });
  text(s, conf, { x: x2 + cw - 2.4, y: ry, w: 2.0, h: 0.4, valign: "middle", align: "right", fontSize: 14, italic: true, color: i === 0 ? C.text1 : C.text2 });
  rule(s, x2 + 0.4, ry + 0.45, cw - 0.8, `Item row line ${i + 1}`);
});
text(s, "Sum score: every item counts the same", { x: x2 + 0.4, y: cy + 2.55, w: cw - 0.8, h: 0.35, fontSize: 13, italic: true, color: C.text2 });
text(s, "The respondent's confidence in each rating is never recorded, so every item is treated as equally indicative.", { x: x2 + 0.4, y: cy + 3.25, w: cw - 0.8, h: 1.2, color: C.text2 });
s.addNotes("Attention: infrequency items can flag pervasive inattention, but they say nothing about any specific rating.\nUncertainty: a 2 given confidently and a 2 given as a guess enter the sum identically.");

//### 3. RESPONSE STYLES ####

s = content("Background", "The problem", "Response styles shape Likert ratings");
text(s, "Acquiescence", { x: M, y: 2.05, w: 5.4, h: 0.45, fontSize: 22, bold: true });
text(s, "A tendency to agree with or endorse items whatever their content.", { x: M, y: 2.55, w: 5.4, h: 0.8, color: C.text2 });
text(s, "Extreme response style (ERS)", { x: M, y: 3.6, w: 5.4, h: 0.45, fontSize: 22, bold: true });
text(s, "A tendency to use the ends of the scale instead of the middle.", { x: M, y: 4.1, w: 5.4, h: 0.8, color: C.text2 });

card(s, x2, 1.95, cw, 3.55, "Response style illustration");
const dot_x = [x2 + 3.15, x2 + 3.75, x2 + 4.35, x2 + 4.95];
dot_x.forEach((dx, i) => text(s, String(i), { x: dx - 0.2, y: 2.25, w: 0.4, h: 0.3, align: "center", fontSize: 13, color: C.text2 }));
[["Moderate responder", 1], ["Acquiescent responder", 2], ["Extreme responder", 3]].forEach(([lab, on], r) => {
  const ry = 2.75 + r * 0.6;
  text(s, lab, { x: x2 + 0.4, y: ry, w: 2.6, h: 0.4, valign: "middle" });
  dot_x.forEach((dx, i) => s.addShape(pres.shapes.OVAL, {
    x: dx - 0.12, y: ry + 0.08, w: 0.24, h: 0.24,
    fill: { color: i === on ? C.accent1 : C.background1 }, line: { color: i === on ? C.accent1 : C.accent4, width: 1 },
    objectName: `${lab} option ${i}`,
  }));
});
text(s, "Same experience of a symptom, three different ratings", { x: x2 + 0.4, y: 4.75, w: cw - 0.8, h: 0.35, fontSize: 13, italic: true, color: C.text2 });
text(s, "The score mixes the symptom with the way the person uses the scale.", { x: M, y: 6.05, w: CW, h: 0.5, fontSize: 20, bold: true });
s.addNotes("Illustration only, not data: three people with the same experience produce different ratings because of how they use the scale.");

//### 4. TASK ####

pres.addSection({ title: "Method" });
s = content("Method", "The CBCU task", "Choose between two symptoms");
// Trial mock-up, drawn large: card at (tx, ty), size tw x th.
const tx = M, ty = 1.9, tw = 7.4, th = 4.7;
card(s, tx, ty, tw, th, "Trial mock-up");
text(s, "Which problem bothered you more over the past two weeks?", { x: tx + 0.4, y: ty + 0.35, w: tw - 0.8, h: 0.75, align: "center", valign: "middle", bold: true, fontSize: 20 });
["Feeling tired or having little energy", "Trouble falling or staying asleep"].forEach((lab, i) => {
  const bw = (tw - 0.8 - 0.3) / 2, bx = tx + 0.4 + i * (bw + 0.3);
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: bx, y: ty + 1.4, w: bw, h: 1.75, rectRadius: 0.1, fill: { color: C.background1 }, line: { color: C.accent3, width: 1 }, objectName: `Option ${i === 0 ? "A" : "B"}` });
  text(s, lab, { x: bx + 0.25, y: ty + 1.4, w: bw - 0.5, h: 1.75, align: "center", valign: "middle", fontSize: 20 });
});
const nw = 3.3;
s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: tx + (tw - nw) / 2, y: ty + 3.5, w: nw, h: 0.72, rectRadius: 0.36, fill: { color: C.background1 }, line: { color: C.accent3, width: 1 }, objectName: "Neither option" });
text(s, "Neither bothered me", { x: tx + (tw - nw) / 2, y: ty + 3.5, w: nw, h: 0.72, align: "center", valign: "middle", fontSize: 18, color: C.text2 });

const fx = tx + tw + 0.5, fw = W - M - fx;
[["15", "symptoms: the PHQ-9 with compound items split"], ["105", "trials: every pair once, in 4 blocks"], ["2", "sessions, same procedure: PHQ-9, then CBCU"]].forEach(([n, lab], i) => {
  const fy = ty + (th - 2.75) / 2 + i * 1.0;
  text(s, n, { x: fx, y: fy, w: 1.3, h: 0.75, fontSize: 40, bold: true, valign: "middle" });
  text(s, lab, { x: fx + 1.35, y: fy, w: fw - 1.35, h: 0.75, valign: "middle", color: C.text2 });
  if (i < 2) rule(s, fx, fy + 0.88, fw, `Fact line ${i + 1}`);
});

s.addNotes("Each trial: two symptoms side by side and a third option, Neither bothered me. 105 trials cover every pair of the 15 symptoms once.");

//### 5. SAMPLE ####

s = content("Method", "Sample", "Participants");
text(s, [
  { text: "240  ", options: { fontSize: 40, bold: true } },
  { text: "began the study on Prolific", options: { fontSize: 16, color: C.text2 } },
], { x: M, y: 1.95, w: 5.4, h: 0.7, valign: "middle" });
s.addShape(pres.shapes.LINE, { x: M + 0.3, y: 2.72, w: 0, h: 1.22, line: { color: C.accent4, width: 1.5 }, objectName: "Flow connector" });
["− 33 did not complete both sessions", "− 9 left the study window (> 2 times or > 30 s)", "− 13 made > 4 errors on the task quiz"].forEach((t, i) =>
  text(s, t, { x: M + 0.6, y: 2.75 + i * 0.45, w: 4.9, h: 0.45, valign: "middle", fontSize: 15, color: C.text2 }));
text(s, [
  { text: "185  ", options: { fontSize: 40, bold: true, color: C.accent1 } },
  { text: "in the final sample", options: { fontSize: 16, color: C.text2 } },
], { x: M, y: 3.98, w: 5.4, h: 0.7, valign: "middle" });
text(s, "No exclusions based on response times.", { x: M, y: 4.82, w: 5.4, h: 0.4, fontSize: 13, italic: true, color: C.text2 });

const stats = [
  ["38.7", "mean age (SD 11.5; 19–66)"], ["108 / 76", "women / men (1 not disclosed)"],
  ["23.8%", "ever diagnosed with depression (now or in the past)"], ["13.5%", "currently on medication for depression"],
];
stats.forEach(([n, lab], i) => {
  const sx = 6.4 + (i % 2) * 3.25, sy = 1.95 + Math.floor(i / 2) * 1.5;
  card(s, sx, sy, 3.05, 1.35, `Stat ${i + 1}`);
  text(s, n, { x: sx + 0.3, y: sy + 0.2, w: 2.5, h: 0.55, fontSize: 28, bold: true });
  text(s, lab, { x: sx + 0.3, y: sy + 0.78, w: 2.6, h: 0.45, fontSize: 14, color: C.text2 });
});
card(s, M, 5.45, CW, 1.45, "Model summary");
text(s, "BRADLEY–TERRY MODEL, PER PARTICIPANT AND SESSION", { x: M + 0.4, y: 5.6, w: CW - 0.8, h: 0.3, fontSize: 11, bold: true, color: C.text2, charSpacing: 1 });
[["Utilities", "The burden of each of the 15 symptoms"], ["τ (tau)", "The utility of “Neither”: an individual burden threshold"], ["σ (sigma)", "Choice consistency: separates signal from noisy responding"]].forEach(([h, d], i) => {
  const mx = M + 0.4 + i * 3.95;
  text(s, [
    { text: h, options: { bold: true, fontSize: 16, breakLine: true } },
    { text: d, options: { fontSize: 14, color: C.text2 } },
  ], { x: mx, y: 5.95, w: 3.65, h: 0.85, paraSpaceAfter: 2 });
});
s.addNotes("Source: preprocessing/output/processed/15_participants_excerpt.md and exclusion.md.\n\nModel strip. Ties back to the limitations:\n- sigma is a per-person measure of how consistent choices are, so inattentive responding shows up as low sigma rather than as high symptom scores\n- every estimate has a posterior, so we know how certain we are about each person's utilities\n- there is no rating scale, so acquiescence and extreme response style have nothing to act on");

//### 6. MODEL ####

s = content("Method", "The model", "A softmax over three options");
// Equation card: P(A) = exp(σ·u_A) / (exp(σ·u_A) + exp(σ·u_B) + exp(σ·τ))
card(s, M, 1.75, 6.4, 1.75, "Equation card");
const eq = { fontSize: 22 };
const sub = (t) => ({ text: t, options: Object.assign({ subscript: true }, eq) });
const run = (t) => ({ text: t, options: Object.assign({}, eq) });
text(s, [run("P(A)  =")], { x: M + 0.3, y: 1.75, w: 1.3, h: 1.75, valign: "middle", fontSize: 22 });
text(s, [run("exp(σ · u"), sub("A"), run(")")], { x: M + 1.6, y: 1.95, w: 4.6, h: 0.6, align: "center", valign: "middle", fontSize: 22 });
s.addShape(pres.shapes.LINE, { x: M + 1.65, y: 2.62, w: 4.5, h: 0, line: { color: C.text1, width: 1.25 }, objectName: "Fraction line" });
text(s, [run("exp(σ · u"), sub("A"), run(") + exp(σ · u"), sub("B"), run(") + exp(σ · τ)")], { x: M + 1.6, y: 2.7, w: 4.6, h: 0.6, align: "center", valign: "middle", fontSize: 22 });

[[[run("u"), sub("A"), run(", u"), sub("B")], "Utility of each offered symptom: how much it bothers this person"],
 [[run("τ")], "Utility of “Neither”: the person’s burden threshold"],
 [[run("σ")], "Choice consistency: multiplies every utility. Low σ: near-random choices. High σ: the larger utility wins"]].forEach(([sym, def], i) => {
  const ry = 3.75 + i * 0.75;
  text(s, sym.map((r) => ({ text: r.text, options: Object.assign({}, r.options, { fontSize: 20, bold: false }) })), { x: M, y: ry, w: 1.3, h: 0.7, valign: "top" });
  text(s, def, { x: M + 1.35, y: ry + 0.02, w: 5.05, h: 0.7, fontSize: 15, color: C.text2 });
});
text(s, "u, τ and σ are estimated per participant and session, in one hierarchical model of both sessions; the test-retest ICCs are parameters of that model.", { x: M, y: 6.25, w: 6.4, h: 0.6, fontSize: 12, italic: true, color: C.text2 });

// Illustration: population utilities (before σ) of one pair, at three values of σ
const u_ex = [0.67, 0.31, -0.18];   // u_location: trouble concentrating, feeling hopeless, None (tau)
const sig_ex = [[0.5, "σ = 0.5"], [2, "σ = 2"], [6, "σ = 6 (median)"]];
const bar_col = [C.accent1, C.accent2, C.accent4];
const gx0 = 7.55, gw = 1.75, base_y = 5.95, max_h = 3.1, bw = 0.42;
text(s, "Example: the same two symptoms at three levels of σ", { x: gx0, y: 1.75, w: W - M - gx0, h: 0.35, fontSize: 14, bold: true });
[["A  Trouble concentrating", 0], ["B  Feeling hopeless", 1], ["Neither", 2]].forEach(([lab, k]) => {
  const ly = 2.15 + k * 0.3;
  s.addShape(pres.shapes.RECTANGLE, { x: gx0, y: ly + 0.07, w: 0.16, h: 0.16, fill: { color: bar_col[k] }, line: { type: "none" }, objectName: `Legend ${lab}` });
  text(s, lab, { x: gx0 + 0.25, y: ly, w: 3.5, h: 0.3, fontSize: 12, color: C.text2, valign: "middle" });
});
sig_ex.forEach(([sg, lab], g) => {
  const ex = u_ex.map((u) => Math.exp(sg * u)), tot = ex.reduce((a, b) => a + b, 0);
  ex.forEach((e, k) => {
    const p = e / tot, bh = Math.max(p * max_h, 0.02), bx = gx0 + g * gw + k * (bw + 0.06);
    s.addShape(pres.shapes.RECTANGLE, { x: bx, y: base_y - bh, w: bw, h: bh, fill: { color: bar_col[k] }, line: { type: "none" }, objectName: `Bar ${lab} ${k}` });
    text(s, `${Math.round(p * 100)}%`, { x: bx - 0.1, y: base_y - bh - 0.3, w: bw + 0.2, h: 0.28, fontSize: 11, align: "center", color: C.text2 });
  });
  text(s, lab, { x: gx0 + g * gw - 0.1, y: base_y + 0.08, w: 3 * bw + 0.32, h: 0.35, fontSize: 13, align: "center" });
});
rule(s, gx0 - 0.05, base_y, 3 * gw - 0.2, "Baseline");
text(s, "Utilities: population medians before σ (A 0.67, B 0.31, Neither −0.18). σ = 6 is the population median.", { x: gx0, y: 6.45, w: W - M - gx0, h: 0.45, fontSize: 11, color: C.text2 });
s.addNotes("Likelihood of models/bradley_terry_sigma_joint_icc: on each trial, softmax over u[A], u[B], u[None], where u = sigma x (utility before sigma). tau is the utility of None.\nIllustration: u_location medians from analysis/sigma_joint_icc (trouble concentrating 0.67, feeling hopeless 0.31, None -0.18). exp(sigma_location_logscale) = exp(1.82), about 6.2, is the population median sigma at the session midpoint.\nSame preferences, different sigma: at low sigma the three options are close to equally likely; at the median sigma, A wins about 9 times in 10.");

//### 7-14. RESULTS ####

pres.addSection({ title: "Results" });
// Posterior predictive checks: analysis/sigma_joint_icc_ppc (1000 draws, observed trials replayed).
const ppc_dir = path.join(project_root, "analysis", "sigma_joint_icc_ppc", "output");
[["skip rate", "Posterior predictive check: skip rate", "05_ppc_skip_rate.png",
  "Skip rate: the share of the 105 trials answered “Neither”, per participant and session",
  "Checks τ, the utility of “Neither”",
  "Observed skip rate against the simulated median and 90% interval per participant-session; points on the equality line, Pearson r = 1.00, none outside the 90% interval"],
 ["symptom choice share", "Posterior predictive check: symptom choices", "04_ppc_item_share.png",
  "Choice share: how often each symptom was chosen in its 14 offers, per participant and session",
  "Checks the 15 symptom utilities",
  "Observed against simulated choice share for each of the 15 symptoms; Pearson r 0.99 to 1.00 in every panel, none outside the 90% interval"]].forEach(([stat, title, file, what, checks, alt]) => {
  const sl = content("Results", "Results · model check", title);
  text(sl, [
    { text: what, options: { bullet: true, breakLine: true } },
    { text: checks, options: { bullet: true, breakLine: true } },
    { text: "1000 datasets simulated from the fitted model, replaying each participant’s own trials", options: { bullet: true, breakLine: true } },
    { text: "Observed values fall on the equality line; none fall outside the 90% interval (about 10% expected)", options: { bullet: true } },
  ], { x: M, y: 1.8, w: 4.6, h: 4.2, fontSize: 16, paraSpaceAfter: 10 });
  text(sl, "Optimistic check: the same trials fitted the model and are checked.", { x: M, y: 6.25, w: 4.6, h: 0.5, fontSize: 11, italic: true, color: C.text2 });
  const f = path.join(ppc_dir, file), px = pngSize(f);
  const ih = 5.75, iw = ih * px.w / px.h;
  sl.addImage({ path: f, x: W - M - iw + 0.2, y: 1.45, w: iw, h: ih, altText: alt });
  sl.addNotes(`Source: analysis/sigma_joint_icc_ppc/output/${file}.\nPer participant-session: x = observed ${stat}, y = median and 90% interval of the same statistic over 1000 simulated datasets (draws of u per participant and session; observed trial order replayed; one response drawn per trial).\nShare outside the 90% interval: 0% for every symptom and session, and for the skip rate (output/03_ppc_outside_interval.csv). About 10% would be expected for a perfect model, somewhat less because the statistics are discrete; 0% reflects that each participant-session's own utilities were fitted to these same trials.`);
});

s = content("Results", "Results · reliability", "Test-retest reliability");
const hdr = (t, al) => ({ text: t, options: { bold: true, fontSize: 13, color: C.text2, align: al, border: [{ type: "none" }, { type: "none" }, { type: "solid", pt: 1.5, color: HEX.dk1 }, { type: "none" }] } });
const cell = (t, o = {}) => ({ text: t, options: Object.assign({ fontSize: 16, border: [{ type: "none" }, { type: "none" }, { type: "solid", pt: 0.75, color: HEX.accent3 }, { type: "none" }] }, o) });
const num = (t, hi, muted) => cell(t, { align: "right", bold: hi, color: hi ? C.accent1 : (muted ? C.text2 : C.text1) });
// Rows grouped so each CBCU measure sits next to its PHQ-9 counterpart.
const grp = (t) => [{ text: t.toUpperCase(), options: { colspan: 3, bold: true, fontSize: 10, color: C.text2, charSpacing: 1, valign: "bottom", border: [{ type: "none" }, { type: "none" }, { type: "none" }, { type: "none" }] } }];
s.addTable([
  [hdr("", "left"), hdr("Consistency", "right"), hdr("Agreement", "right")],
  grp("Overall burden"),
  [cell("“Neither” (τ)"), num("0.94", true), num("0.94")],
  [cell("PHQ-9 sum score", { color: C.text2 }), num("0.93", false, true), num("0.92", false, true)],
  grp("Symptom profile"),
  [cell("Symptom utilities"), num("0.94", true), num("0.93")],
  [cell("PHQ-9 items", { color: C.text2 }), num("0.66", false, true), num("0.65", false, true)],
  grp("Choice consistency (CBCU only)"),
  [cell("Choice consistency (σ)"), num("0.82", true), num("0.76")],
], { x: M, y: 1.85, w: 5.6, colW: [2.8, 1.4, 1.4], rowH: [0.45, 0.4, 0.45, 0.45, 0.4, 0.45, 0.45, 0.4, 0.45], margin: [0, 0.05, 0.02, 0.05], valign: "middle", objectName: "ICC table" });
text(s, "ICC posterior medians, N = 185. CBCU: joint two-session model. PHQ-9: separate fits (analysis/phq9_sum_icc, analysis/phq9_items_icc).", { x: M, y: 5.95, w: 5.6, h: 0.65, fontSize: 11, color: C.text2 });
const icc_h = 6.2;
s.addImage({
  path: path.join(fig_dir, "04_icc_posteriors.png"),
  x: W - M - icc_h + 0.15, y: 0.6, w: icc_h, h: icc_h,
  altText: "Posterior distributions of the test-retest ICC, consistency and agreement, for None (tau), the symptom utilities and sigma",
});
s.addNotes("Preregistered threshold was ICC > 0.80 for utilities, beta/sigma and tau.\nItem level is where the contrast with the PHQ-9 is: 0.94 for the CBCU symptom utilities against 0.66 for the PHQ-9 items (consistency; agreement 0.93 vs 0.65).");

s = content("Results", "Results · reliability", "Consistency category across sessions");
text(s, "Choice consistency (mean choice prediction), time 1 against time 2", { x: M, y: 1.6, w: 6.2, h: 0.35, fontSize: 14, color: C.text2 });
[["61%", "in the same category at both sessions (112 of 185)"], ["95%", "in the same or a neighbouring category"], ["9", "participants moved two or more categories"]].forEach(([n, lab], i) => {
  const fy = 2.45 + i * 1.15;
  text(s, n, { x: M, y: fy, w: 1.7, h: 0.8, fontSize: 40, bold: true, valign: "middle", color: i === 0 ? C.accent1 : C.text1 });
  text(s, lab, { x: M + 1.8, y: fy, w: 4.2, h: 0.8, valign: "middle", color: C.text2 });
  if (i < 2) rule(s, M, fy + 0.98, 6.0, `Fact line ${i + 1}`);
});
const heat_h = 5.4, heat_w = heat_h * 341 / 354;
assetImage(s, "cbcu_consistency_category_test_retest_heatmap.jpeg", W - M - heat_w, 1.65, heat_h,
  "Heatmap of consistency category at time 1 (columns) against time 2 (rows); the diagonal holds 61% of participants", [45, 42]);
s.addNotes("Source: presentation/assets/cbcu_consistency_category_test_retest_heatmap.jpeg.\nDiagonal: 3 + 1 + 6 + 58 + 44 = 112 of 185 (61%). Neighbouring categories add 64, so 176 of 185 (95%) are within one category. Most movement is between High and Very high.");

s = content("Results", "Results · population", "Symptom utilities");
text(s, "Across the sample, both sessions", { x: M, y: 1.6, w: 5.6, h: 0.35, fontSize: 14, color: C.text2 });
text(s, [
  { text: "Fatigue, sleep trouble and loss of interest carry the most burden", options: { bullet: true, breakLine: true } },
  { text: "Thoughts of death or self-harm and slowed movement carry the least", options: { bullet: true, breakLine: true } },
  { text: "“Neither” sits near the middle of the hierarchy", options: { bullet: true, breakLine: true } },
  { text: "Individuals spread widely around each population value", options: { bullet: true } },
], { x: M, y: 2.3, w: 5.6, h: 3.0, fontSize: 18, paraSpaceAfter: 12 });
[["time 1", C.accent1], ["time 2", C.accent2], ["population (90% CI)", C.text1]].forEach(([lab, col], i) => {
  const lx = M + [0, 1.25, 2.5][i];
  s.addShape(pres.shapes.OVAL, { x: lx, y: 5.62, w: 0.16, h: 0.16, fill: { color: col }, line: { type: "none" }, objectName: `Legend ${lab}` });
  text(s, lab, { x: lx + 0.25, y: 5.52, w: 2.2, h: 0.35, fontSize: 13, color: C.text2, valign: "middle" });
});
const pop_h = 6.85, pop_w = pop_h * 3000 / 3600;
s.addImage({
  path: path.join(fig_dir, "10_population_and_individual_u.png"),
  x: W - M - pop_w + 0.25, y: 0.35, w: pop_w, h: pop_h,
  altText: "Utility of each symptom and of None: individual participants at time 1 and time 2 as dots, population posterior with 90% CI in black",
});
s.addNotes("Each dot is one participant at one session (utility before sigma). The black eye shape is the posterior of the population utility with its 90% CI.\nItems are ordered by the population median.");

s = content("Results", "Results · validity", "Symptoms above τ and the PHQ-9 sum");
text(s, [
  { text: "For each PHQ-9 question: is any of its CBCU symptoms preferred over “Neither”?", options: { bullet: true, breakLine: true } },
  { text: "The count of such questions (0–9) correlates r = 0.61 with the PHQ-9 sum at time 1", options: { bullet: true, breakLine: true } },
  { text: "Colour: choice consistency at time 1", options: { bullet: true } },
], { x: M, y: 1.75, w: 3.9, h: 4.2, fontSize: 17, paraSpaceAfter: 12 });
assetImage(s, "phq9_sum_vs_cbcu_questions_above_tau_time1_scatter.jpeg", 4.75, 1.6, 5.3,
  "Scatter of the PHQ-9 sum score against the number of PHQ-9 questions with a CBCU symptom above tau, time 1, coloured by consistency category; r = 0.61", [50, 55]);
s.addNotes("Source: presentation/assets/phq9_sum_vs_cbcu_questions_above_tau_time1_scatter.jpeg.\nA question counts when any of its CBCU items (compound PHQ-9 items are split in two) has a utility above tau.\nConsistency groups: high or very high (>= 85% mean choice prediction, n = 149), moderate (75-85%, n = 22), low or very low (< 75%, n = 14).");

s = content("Results", "Results · relation to the PHQ-9", "Item-level reliability: CBCU against PHQ-9");
[["0.94 / 0.93", "CBCU symptom profile ICC (consistency / agreement)", C.accent1],
 ["0.66 / 0.65", "PHQ-9 item profile ICC (consistency / agreement)", C.text1],
 ["+0.28", "difference, 95% CrI 0.25–0.31 · P(> 0) = 1", C.accent1]].forEach(([n, lab, col], i) => {
  const cw = (CW - 0.6) / 3, cx = M + i * (cw + 0.3);
  card(s, cx, 1.75, cw, 1.3, `Stat ${i + 1}`);
  text(s, n, { x: cx + 0.3, y: 1.9, w: cw - 0.6, h: 0.55, fontSize: 28, bold: true, color: col });
  text(s, lab, { x: cx + 0.3, y: 2.47, w: cw - 0.5, h: 0.5, fontSize: 13, color: C.text2 });
});
const dif_file = path.join(fig_dir, "15_icc_difference_phq9.png");
const dif_px   = pngSize(dif_file);
const dif_h = 3.85, dif_w = dif_h * dif_px.w / dif_px.h;
s.addImage({
  path: dif_file, x: (W - dif_w) / 2, y: 3.3, w: dif_w, h: dif_h,
  altText: "Posterior of the ICC difference, CBCU symptom utilities minus PHQ-9 items, for consistency and agreement; both centred at 0.28, well above zero",
});
s.addNotes("Source: analysis/sigma_joint_icc/output/15_icc_difference_phq9 (PHQ-9 item ICC from analysis/phq9_items_icc).\nDraw k of the CBCU ICC is paired with draw k of the PHQ-9 ICC (8000 each). The two models are fitted separately, so the correlation between the two ICCs (same participants) is not modelled.\nThe CBCU ICC is on the before-sigma symptom profile.");

s = content("Results", "Results · relation to the PHQ-9", "Counting symptoms present across sessions");
text(s, "Per participant, how many of the 9 PHQ-9 questions count as present, time 1 against time 2", { x: M, y: 1.6, w: CW, h: 0.35, fontSize: 14, color: C.text2 });
[["CBCU", "a symptom of the question above τ", "r = 0.96", "cbcu_questions_above_tau_test_retest_scatter.jpeg", [35, 35], C.accent1],
 ["PHQ-9", "a response above 0 (“Not at all”)", "r = 0.87", "phq9_items_above_0_test_retest_scatter.jpeg", null, C.text1]].forEach(([head, def, r, file, tag, col], i) => {
  const cx = M + i * (CW / 2);
  text(s, [
    { text: head + "  ", options: { bold: true, fontSize: 20 } },
    { text: r, options: { bold: true, fontSize: 20, color: col } },
  ], { x: cx, y: 2.15, w: CW / 2 - 0.3, h: 0.45, align: "center" });
  text(s, "present = " + def, { x: cx, y: 2.6, w: CW / 2 - 0.3, h: 0.35, fontSize: 13, color: C.text2, align: "center" });
  const ih = 4.0, iw = ih * (i === 0 ? 302 / 328 : 278 / 292);
  assetImage(s, file, cx + (CW / 2 - 0.3 - iw) / 2, 3.1, ih,
    `${head}: number of PHQ-9 questions present at time 1 against time 2, ${r}`, tag);
});
s.addNotes("Sources: presentation/assets/cbcu_questions_above_tau_test_retest_scatter.jpeg and phq9_items_above_0_test_retest_scatter.jpeg.\nPearson r between the two sessions, N = 185.");

//### 15-21. CLINICAL REPORT ####

pres.addSection({ title: "Clinical report" });
s = pres.addSlide({ masterName: "Section", sectionTitle: "Clinical report" });
s.addText("RESULTS", { placeholder: "eyebrow" });
s.addText("Clinical report", { placeholder: "title" });
s.addText("Three participants: two with severe burden and very different choice consistency, one with minimal burden", { placeholder: "subtitle" });

// Report pages are PNGs (250 dpi) of the PDFs in assets/20_clinical_report_*.pdf.
function reportSlide(eyebrow, title, file, alt, notes) {
  const sl   = content("Clinical report", eyebrow, title);
  const img  = path.join(__dirname, "assets", file);
  const px   = pngSize(img);
  const h    = 5.45, w = h * px.w / px.h, x = (W - w) / 2, y = 1.75;
  sl.addImage({ path: img, x, y, w, h, altText: alt });
  sl.addShape(pres.shapes.RECTANGLE, { x, y, w, h, fill: { type: "none" }, line: { color: C.accent3, width: 1 }, objectName: "Report frame" });
  sl.addNotes(notes);
  return sl;
}

reportSlide("Clinical report · participant A", "Participant A: severe burden, very high consistency", "report_13_p1.png",
  "Symptom profile of participant A, man, 44, session 1: severe burden, 9 of 9 symptoms noticeable, very high choice consistency (96%), suicidal ideation yes, credibility high",
  "Man, 44, session 1. Burden severe (91st percentile), all 9 PHQ-9 symptoms noticeable.\nChoice consistency very high: 96% mean choice predictability, 3% inconsistent choices, 1% transitivity violations.\nSuicidal ideation: both items noticeable, credibility high.");

reportSlide("Clinical report · participant A", "Participant A on the PHQ-9: 6 of 27, mild", "report_13_p4.png",
  "PHQ-9 answers of participant A next to his CBCU personal burden for each item: PHQ-9 total 6 of 27, mild",
  "Same person, same session. The PHQ-9 puts him in the mild band (6 of 27), while every CBCU item sits above no burden.\nLeft: his PHQ-9 answer per question. Right: the matching CBCU items and their personal burden.");

reportSlide("Clinical report · participant A", "Participant A: the model predicts almost every choice", "report_13_p2.png",
  "Trial-by-trial view for participant A: the model predicts the chosen option on nearly all 105 trials; response times shown as exploratory",
  "Top: model prediction per trial; red = the model predicted another option. Only 3 of 105 trials.\nBottom: response times, exploratory only, not used in any score.");

reportSlide("Clinical report · participant A", "Participant A: the choices behind the profile", "report_13_p3.png",
  "Profile details for participant A: percent of offers in which each symptom was picked, and choice consistency details against the typical range",
  "Raw counts: how often each symptom was picked when offered (picking None counts as picking neither).\nRight: consistency details against the typical range in the sample.");

reportSlide("Clinical report · participant B", "Participant B: severe burden, very low consistency", "report_15_p1.png",
  "Symptom profile of participant B, man, 29, session 1: severe burden, 9 of 9 symptoms noticeable, very low choice consistency (46%), suicidal ideation yes, credibility low",
  "Man, 29, session 1. Same headline as A: severe, 9 of 9, suicidal ideation yes.\nBut choice consistency is very low (46%): 41% of choices inconsistent with his burden structure, 30% violate transitivity. Credibility of the suicidal-ideation signal: low.");

reportSlide("Clinical report · participant C", "Participant C: minimal burden, very high consistency", "report_01_p1.png",
  "Symptom profile of participant C, woman, 35, session 1: minimal burden, 4 of 9 symptoms noticeable, very high choice consistency (96%), no suicidal ideation, credibility high",
  "Woman, 35, session 1. Burden minimal (24th percentile), 4 of 9 PHQ-9 symptoms noticeable, burden indicated on 53 of 105 trials.\nChoice consistency very high, as for A: 96% mean choice predictability, 3% inconsistent choices, 3% transitivity violations.\nSuicidal ideation: no (0 of 2), death or self-harm picked on 0 of 28 trials; credibility high.");

//### 22. END ####

pres.addSection({ title: "Close" });
s = pres.addSlide({ masterName: "Section", sectionTitle: "Close" });
s.addText("SHAHAR-LAB · TEL AVIV UNIVERSITY", { placeholder: "eyebrow" });
s.addText("Thank you", { placeholder: "title" });

//### WRITE ####

(async () => {
  await pres.writeFile({ fileName: out_file });
  await applyTheme(out_file, THEME);
  console.log(`written: ${out_file}`);
})();

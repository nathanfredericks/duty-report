// Acadia University Resident Assistant Duty Report — reusable Typst template.
//
// Usage:
//   #import "duty_report_template.typ": duty-report
//   #show: duty-report.with(
//     year: 2026, month: 4, day: 19,
//     residence: "CHI",                                     // building CODE
//     staff: (
//       (firstName: "Nathan", lastName: "Fredericks", studentId: "400300722"),
//     ),
//     duty-question: [ ... ],
//     incident-reports: ("10000",),                         // numeric strings, any count
//     rounds: (
//       (start: "22:00", end: "22:30",
//        sections: ((label: [1#super[st] Floor], comments: [Clear and quiet.]),
//                   (label: "2A", comments: [...])),
//        comments: [The building atmosphere was ...]),
//       // If there are no sections, pass sections: () and put the whole
//       // narrative in comments.
//     ),
//   )
//
// Layout constants are tuned for a polished default rendering at 200 DPI.

// Colours (Acadia red variants)
#let color-title = rgb("#C41425")   // title + round-summary headings
#let color-h2    = rgb("#C00000")   // Duty Question / Incident Reports headings
#let color-rule  = rgb("#B92F2F")   // horizontal red rules + DEPARTMENT OF text
#let color-shade = rgb("#F2F2F2")   // shaded table cells

// Typography
#let font-family   = "Arial"
#let size-body     = 10pt
#let size-small    = 8pt            // DEPARTMENT OF box, footer
#let size-heading  = 14pt           // section headings
#let size-title    = 22pt           // document title
#let leading-body  = 0.44em
#let leading-tight = 0.45em         // DEPARTMENT OF box, footer
#let par-spacing   = 14pt

// Page geometry (US Letter, portrait)
#let page-width     = 8.5in
#let margin-x       = 0.5in
#let margin-top     = 1.245in
// bottom margin must exceed `lower-rule-y` (1.045in) so body content breaks to
// the next page before it reaches the lower red rule.
#let margin-bottom  = 1.2in
#let body-width     = page-width - 2 * margin-x

// Red horizontal rules (upper header, lower footer, post-staff)
#let rule-thickness = 0.5pt
#let rule-stroke    = rule-thickness + color-rule
#let rule-length    = 8.435417in
// Rules hang 0.510417in left of the left margin.
#let rule-overhang  = 0.510417in
#let rule-x         = margin-x - rule-overhang
#let upper-rule-y   = 1.105in   // absolute y from page top
#let lower-rule-y   = 1.045in   // from page bottom
// The post-staff rule is placed relative to the block wrapping the RA Staff
// line (block-relative, not page-relative).
#let staff-rule-dx  = -0.458333in
#let staff-rule-dy  = 0.14in

// Header artwork — absolute page coordinates.
// The `0.5in ± …` decompositions make the margin-relative intent explicit
// even though several offsets no longer exactly equal the current page margin.
#let tower-x = margin-x - 0.478333in
#let tower-y = 0.5in    - 0.260417in
#let tower-w = 8.440972in
#let tower-h = 0.866667in

#let logo-x  = margin-x
#let logo-y  = 0.5in    + 0.047917in
#let logo-w  = 1.506667in
#let logo-h  = 0.308782in

#let dept-x     = margin-x + 1.666667in
#let dept-y     = 0.5in    + 0.052083in
#let dept-w     = 2.854167in
#let dept-h     = 0.495139in
#let dept-inset = 0.04in

#let divider-x      = margin-x + 1.59375in
#let divider-y      = 0.5in    + 0.050694in
#let divider-len    = 0.304861in
#let divider-stroke = 0.5pt + black

// Footer — top-pad positions the footer text relative to the body-end line
// (pinned by `footer-descent: 0in`) so it sits just below the lower red rule.
#let footer-top-pad = 2pt + 0.2625in

// Section spacings (empirical).
// Each heading's `above`/`below` is tuned to its adjacent element, so they
// are parameterized rather than sharing a single value.
#let title-below           = 17pt   // title block → Date line
#let dq-above              = 53pt   // RA staff rule → Duty Question heading
#let dq-below              = 13pt   // DQ heading → DQ box
#let ir-above              = 28pt   // DQ box → Incident Reports heading
#let ir-below              = 13pt   // IR heading → IR table
#let round-above-first     = 29pt   // IR table → first Round heading
#let round-above-rest      = 24pt   // Round table → next Round heading
#let round-below           = 8pt    // Round heading → Round table
#let round-heading-indent  = 0.09in // aligns heading with table cell content

// Table geometry
#let table-stroke = 0.5pt + black

// Duty Question box
#let dq-inset-x = 0.09in
#let dq-inset-y = 0.06in
#let dq-min-h   = 1.12in            // default one-line height

// Incident Reports + Round Summary shared cell inset
#let cell-inset = 5pt

// Round summary columns (two equal-ish halves of body width)
#let round-cols = (3.76944in, 3.76806in)

// Building codes → full residence names. The duty report filename uses the
// code; the rendered `Residence:` line uses the full name.
#let _buildings = (
  "CHA": "Chase Court",
  "CHI": "Chipman Learning Community",
  "CRF": "Christofor Hall",
  "CRO": "Crowell Tower",
  "CUT": "55 University Ave",
  "DEN": "Dennis House",
  "EAT": "Eaton House",
  "RJH": "Roy Jodrey Hall",
  "SEM": "Seminary House",
  "WHI": "Whitman House",
  "WMH": "War Memorial House",
)

// Helpers
#let _body-text(it, weight: "regular") = text(
  font: font-family, size: size-body, weight: weight,
)[#it]

// Single-line height for a body-text cell with `cell-inset` padding on
// top + bottom. Must be called inside a `layout`/`context` block.
#let _default-row-h() = measure(block(_body-text[Mg])).height + 2 * cell-inset

// Page background — tower banner, Acadia logo, DEPARTMENT OF textbox,
// vertical divider, and the upper/lower red rules. Repeats on every page.
#let _page_bg = {
  place(top + left, dx: tower-x, dy: tower-y,
    image("acadia_tower.jpeg", width: tower-w, height: tower-h))

  place(top + left, dx: logo-x, dy: logo-y,
    image("acadia_logo.jpeg", width: logo-w, height: logo-h))

  place(top + left, dx: dept-x, dy: dept-y,
    box(width: dept-w, height: dept-h, inset: dept-inset, {
      set text(font: font-family, size: size-small, fill: color-rule)
      set par(leading: leading-tight, spacing: 0em)
      [DEPARTMENT OF]
      linebreak()
      [*RESIDENCE LIFE*]
    }))

  place(top + left, dx: divider-x, dy: divider-y,
    line(length: divider-len, angle: 90deg, stroke: divider-stroke))

  // Upper red rule — separates header artwork from body.
  place(top + left, dx: rule-x, dy: upper-rule-y,
    line(length: rule-length, stroke: rule-stroke))

  // Lower red rule — above the footer.
  place(bottom + left, dx: rule-x, dy: -lower-rule-y,
    line(length: rule-length, stroke: rule-stroke))
}

// Footer text shared by every page. `footer-top-pad` positions the first
// line just below the lower red rule.
#let _footer_text = {
  set text(font: font-family, size: size-small)
  set par(leading: leading-tight, spacing: 0em, justify: false)
  pad(top: footer-top-pad)[Files should be saved in the “#text(weight: "bold")[YYYY-MM-DD-residence-stafflastname]” format to facilitate filing (e.g. The Cutten duty report for January 31#super[st], 2019 should be saved as #text(weight: "bold")[2019-01-31-Cutten-ChristieBodnar.docx]). Please post your report to SharePoint after your final round and update as necessary.]
}

// Section heading — shared by Duty Question / Incident Reports (color-h2)
// and Round X Summary (color-title). `above`/`below` and `indent` are
// parameterized because every adjacent-element gap is different.
#let _section-heading(
  body,
  above: ir-above,
  below: ir-below,
  fill:  color-h2,
  indent: 0pt,
) = {
  block(above: above, below: below,
    pad(left: indent,
      text(
        font: font-family, size: size-heading, weight: "bold", fill: fill,
      )[#body]))
}

// Compose the Residence Atmosphere cell from structured sections + an
// optional trailing comments paragraph. Section `label` is content so callers
// can embed `#super[st]` or any other markup. Matches the visual layout:
//   *1st Floor:* Clear and quiet. \
//   *2nd Floor:* ...
//   The building atmosphere was ...
#let _render-round-comments(sections, comments) = {
  for (i, s) in sections.enumerate() {
    strong(_body-text[#s.label])
    _body-text[: ]
    _body-text[#s.comments]
    linebreak()
  }
  if comments != [] {
    _body-text[#comments]
  }
}

// Round summary table — 4 rows (Start, End, Res Atmo header, content).
// The "Round X Summary" title is rendered as a separate _section-heading
// with `round-heading-indent` left-indent to align with the table's cell
// content.
#let _round_summary(start: "", end: "", sections: (), comments: []) = {
  layout(size => {
    let comments-body = _render-round-comments(sections, comments)
    let inner = round-cols.sum() - 2 * cell-inset
    let measured = measure(block(width: inner, comments-body)).height
    let comments-h = calc.max(measured + 2 * cell-inset, _default-row-h())

    let shaded-cell(body) = table.cell(fill: color-shade, body)

    table(
      columns: round-cols,
      rows: (auto, auto, auto, comments-h),
      stroke: table-stroke,
      align: left + top,
      shaded-cell(_body-text(weight: "bold")[Start Time]),
      shaded-cell(_body-text[#start]),
      shaded-cell(_body-text(weight: "bold")[End Time]),
      shaded-cell(_body-text[#end]),
      table.cell(colspan: 2, fill: color-shade,
        _body-text[Residence Atmosphere, Observations, RA Comments]),
      table.cell(colspan: 2, fill: white, comments-body),
    )
  })
}

// Input validation
#let _pad(n, width) = {
  let s = str(n)
  if s.len() < width { "0" * (width - s.len()) + s } else { s }
}

#let _validate-date(year, month, day) = {
  assert(type(year)  == int, message: "duty-report: year must be an integer")
  assert(type(month) == int, message: "duty-report: month must be an integer")
  assert(type(day)   == int, message: "duty-report: day must be an integer")
  assert(year  >= 1 and year  <= 9999,
    message: "duty-report: year must be between 1 and 9999 (got " + str(year) + ")")
  assert(month >= 1 and month <= 12,
    message: "duty-report: month must be between 1 and 12 (got " + str(month) + ")")
  assert(day   >= 1 and day   <= 31,
    message: "duty-report: day must be between 1 and 31 (got " + str(day) + ")")
}

// Look up a building code → full residence name. Errors list all accepted
// codes so misuse is self-diagnosing.
#let _resolve-residence(code) = {
  assert(type(code) == str,
    message: "duty-report: residence must be a string building code")
  assert(code in _buildings,
    message: "duty-report: residence " + repr(code) + " is not a valid building code (accepted: " + _buildings.keys().join(", ") + ")")
  _buildings.at(code)
}

// Validate + sort the staff roster. Callers pass dicts rather than formatted
// strings so the template owns the display format and sort order.
#let _validate-and-sort-staff(staff) = {
  assert(type(staff) == array,
    message: "duty-report: staff must be an array of dictionaries")
  assert(staff.len() >= 1,
    message: "duty-report: staff must contain at least one entry")
  let id-re = regex("^(\d{9}|\d{7}[a-z]?|\d{6}[a-z])$")
  for (i, s) in staff.enumerate() {
    let idx = "staff[" + str(i) + "]"
    assert(type(s) == dictionary,
      message: idx + " must be a dictionary with keys firstName, lastName, studentId (got " + repr(s) + ")")
    for key in ("firstName", "lastName", "studentId") {
      assert(key in s,
        message: idx + " is missing required key " + repr(key))
      assert(type(s.at(key)) == str,
        message: idx + "." + key + " must be a string (got " + repr(s.at(key)) + ")")
      assert(s.at(key) != "",
        message: idx + "." + key + " must be non-empty")
    }
    assert(s.studentId.match(id-re) != none,
      message: idx + ".studentId " + repr(s.studentId) + " must match one of: 9 digits, 7 digits, 7 digits + lowercase letter, or 6 digits + lowercase letter")
  }
  staff.sorted(key: s => (lower(s.lastName), lower(s.firstName)))
}

// Incident-report numbers. Any count is allowed (including zero); each entry
// must be a string of digits. Non-numeric values like "IR-1234" fail fast.
#let _validate-incident-reports(incident-reports) = {
  assert(type(incident-reports) == array,
    message: "duty-report: incident-reports must be an array of numeric strings")
  let num-re = regex("^\d+$")
  for (i, v) in incident-reports.enumerate() {
    assert(type(v) == str,
      message: "duty-report: incident-reports[" + str(i) + "] must be a string (got " + repr(v) + ")")
    assert(v.match(num-re) != none,
      message: "duty-report: incident-reports[" + str(i) + "] must be numeric (digits only, got " + repr(v) + ")")
  }
}

#let _validate-rounds(rounds) = {
  assert(type(rounds) == array,
    message: "duty-report: rounds must be an array")
  assert(rounds.len() >= 1 and rounds.len() <= 3,
    message: "duty-report: rounds must contain between 1 and 3 entries")
  let time-re = regex("^([01][0-9]|2[0-3]):[0-5][0-9]$")
  for (i, r) in rounds.enumerate() {
    let idx = "rounds[" + str(i) + "]"
    assert(type(r) == dictionary, message: idx + " must be a dictionary")
    assert("start"    in r, message: idx + ": missing 'start'")
    assert("end"      in r, message: idx + ": missing 'end'")
    assert("sections" in r, message: idx + ": missing 'sections'")
    assert(type(r.start) == str, message: idx + ".start must be a string")
    assert(type(r.end)   == str, message: idx + ".end must be a string")
    // Empty string is allowed (blank form); filled values must be 24-hour HH:MM.
    if r.start != "" {
      assert(r.start.match(time-re) != none,
        message: idx + ".start must be 24-hour HH:MM (got " + repr(r.start) + ")")
    }
    if r.end != "" {
      assert(r.end.match(time-re) != none,
        message: idx + ".end must be 24-hour HH:MM (got " + repr(r.end) + ")")
    }
    assert(type(r.sections) == array,
      message: idx + ".sections must be an array of (label, comments) dicts")
    for (j, s) in r.sections.enumerate() {
      let sidx = idx + ".sections[" + str(j) + "]"
      assert(type(s) == dictionary, message: sidx + " must be a dictionary")
      assert("label" in s, message: sidx + ": missing 'label'")
      assert("comments" in s, message: sidx + ": missing 'comments'")
      // label may be either a string or content — callers can pass
      // `[1#super[st] Floor]` to embed markup. Plain strings still work.
    }
  }
}

#let duty-report(
  year: 1970,
  month: 1,
  day: 1,
  residence: "",           // building CODE (CHA, CHI, CRF, ...)
  staff: (),               // array of (firstName, lastName, studentId) dicts
  duty-question: [],
  incident-reports: (),    // array of numeric strings; any count
  rounds: (
    (start: "", end: "", sections: (), comments: []),
  ),
  body,
) = {
  _validate-date(year, month, day)
  let residence-name = _resolve-residence(residence)
  let sorted-staff   = _validate-and-sort-staff(staff)
  _validate-incident-reports(incident-reports)
  _validate-rounds(rounds)
  let date = _pad(year, 4) + "-" + _pad(month, 2) + "-" + _pad(day, 2)

  set page(
    paper: "us-letter",
    margin: (top: margin-top, bottom: margin-bottom, left: margin-x, right: margin-x),
    header-ascent: 0in,
    footer-descent: 0in,
    background: _page_bg,
    footer: _footer_text,
  )
  set text(font: font-family, size: size-body)
  set par(leading: leading-body, spacing: par-spacing)

  // Title (22pt bold, Acadia red)
  block(above: 0pt, below: title-below,
    text(size: size-title, weight: "bold", fill: color-title)[Resident Assistant Duty Report])

  // Field lines
  let staff-joined = sorted-staff
    .map(s => s.firstName + " " + s.lastName + " (" + s.studentId + ")")
    .join(", ")
  text(size: size-body)[*Date:* #date]
  parbreak()
  text(size: size-body)[*Residence:* #residence-name]
  parbreak()
  // Red rule anchored to the bottom of the RA Staff block so it tracks the
  // text when staff names wrap to multiple lines.
  block[
    #text(size: size-body)[*RA Staff Member(s):* #staff-joined]
    #place(bottom + left,
      dx: staff-rule-dx,
      dy: staff-rule-dy,
      line(length: rule-length, stroke: rule-stroke))
  ]

  // ---- Duty Question ----
  _section-heading(above: dq-above, below: dq-below)[Duty Question]
  // Row height is max(content height, dq-min-h) so the box grows when the
  // question text would otherwise overflow the default minimum.
  layout(size => {
    let content  = text(size: size-body)[#duty-question]
    let measured = measure(block(width: size.width - 2 * dq-inset-x, content))
    let row-h    = calc.max(measured.height + 2 * dq-inset-y, dq-min-h)
    table(
      columns: (1fr,),
      rows: (row-h,),
      stroke: table-stroke,
      inset: (left: dq-inset-x, right: dq-inset-x, top: dq-inset-y, bottom: dq-inset-y),
      content,
    )
  })

  // ---- Incident Reports Numbers ----
  _section-heading(above: ir-above, below: ir-below)[Incident Reports Numbers]
  let ir-rows = if incident-reports.len() > 0 { incident-reports } else { ([],) }
  // Each row grows with its content, with `_default-row-h` as the empty-row
  // fallback.
  layout(size => {
    let row-heights = ir-rows.map(v => {
      let m = measure(block(width: size.width - 2 * cell-inset, text(size: size-body)[#v])).height
      calc.max(m + 2 * cell-inset, _default-row-h())
    })
    table(
      columns: (1fr,),
      rows: row-heights,
      stroke: table-stroke,
      ..ir-rows.map(v => text(size: size-body)[#v]),
    )
  })

  // ---- Round One / Two / Three Summary ----
  let round-names = ("Round One Summary", "Round Two Summary", "Round Three Summary")
  for (i, r) in rounds.enumerate() {
    let above = if i == 0 { round-above-first } else { round-above-rest }
    _section-heading(
      above: above, below: round-below,
      fill: color-title, indent: round-heading-indent,
    )[#round-names.at(i)]
    _round_summary(
      start: r.start,
      end: r.end,
      sections: r.sections,
      comments: r.at("comments", default: []),
    )
  }
  body
}

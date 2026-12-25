// Look of the course.
#import "@preview/fontawesome:0.6.2": fa-icon

#let lang = sys.inputs.at("lang", default: "en")
#let t(en, fr) = if lang == "fr" { fr } else { en }

#let ink = rgb("#161b2e")
#let muted = rgb("#555e75")
#let rule = rgb("#d9dee8")
#let paper2 = rgb("#f5f7fb")
#let accent = rgb("#0b5cad")
#let warn = rgb("#b4541a")
#let sans = "Inter"
#let mono = "JetBrains Mono"

#let label-text(body, fill: muted) = text(size: 7.5pt, weight: 700, fill: fill,
  tracking: 0.07em, upper(body))

// The frame shared by code and tables
#let panel(body) = block(width: 100%, breakable: false, above: 1.3em,
  below: 1.5em, radius: 4pt, clip: true, stroke: 0.6pt + rule, body)

#let code-line(line, lang: "asm") = {
  show raw: set text(size: 8.7pt)
  raw(line, lang: lang)
}

// The lines of a raw block, without the indentation they all share
#let lines-of(it) = {
  let lines = it.text.split("\n")
  let indents = lines.filter(l => l.trim() != "").map(l =>
    l.len() - l.trim(at: start).len())
  let shared = calc.min(..indents)
  lines.map(l => l.slice(calc.min(shared, l.len())))
}

#let code-lines(it, prompt: false) = stack(spacing: 6.2pt,
  ..lines-of(it).map(l => {
    if prompt { text(font: mono, size: 8.7pt, fill: accent, weight: 700, "$ ") }
    if l == "" { block(height: 3pt) } else { code-line(l, lang: it.lang) }
  }))

#let course(title: none, subtitle: none, author: none, body) = {
  set document(title: title, author: author)
  set text(font: sans, size: 10pt, fill: ink, lang: lang, hyphenate: false)
  set par(leading: 0.72em, spacing: 1.15em)
  set page(paper: "a4", margin: (x: 2.2cm, top: 2.4cm, bottom: 2.1cm))
  set heading(numbering: "1.1")
  // French puts a space before these, and it must not break the line
  show regex(" [:;?!]"): it => if lang == "fr" {
    "\u{a0}" + it.text.slice(1)
  } else { it }

  set raw(lang: "asm", syntaxes: "asm.sublime-syntax", theme: "course.tmTheme")
  show raw: set text(font: mono, ligatures: false, features: (calt: 0))
  show raw.where(block: false): set text(size: 1.12em)  // Typst sets it to 0.8em
  show raw.where(block: false): box  // never cut code at the end of a line
  show raw.where(block: true): it => if it.lang == "sh" {
    panel({
      block(width: 100%, fill: ink, inset: (x: 12pt, y: 4.5pt), spacing: 0pt,
        text(size: 6.8pt, fill: white, weight: 600, tracking: 0.1em, {
          fa-icon("terminal", solid: true)
          h(6pt)
          "TERMINAL"
        }))
      block(width: 100%, fill: paper2, inset: (x: 12pt, y: 10pt), spacing: 0pt,
        code-lines(it, prompt: true))
    })
  } else {
    panel(block(width: 100%, fill: paper2, inset: (x: 12pt, y: 10pt),
      code-lines(it)))
  }

  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    block(below: 24pt, {
      text(font: mono, size: 11pt, weight: 600, fill: accent,
        counter(heading).display())
      v(10pt, weak: true)
      text(size: 26pt, weight: 700, tracking: -0.02em, it.body)
      v(14pt, weak: true)
      line(length: 2.4cm, stroke: 2pt + accent)
    })
  }
  show heading.where(level: 2): it => block(above: 23pt, below: 11pt,
    sticky: true, text(size: 13.5pt, weight: 700, {
      text(fill: accent, counter(heading).display())
      h(9pt)
      it.body
    }))

  set figure(gap: 9pt)
  show figure: set block(above: 1.4em, below: 1.6em, breakable: false)
  show figure.caption: it => text(size: 9pt, fill: muted, {
    text(weight: 650, fill: ink)[#it.supplement #context it.counter.display().]
    [ ]
    it.body
  })
  set enum(indent: 2pt, body-indent: 8pt, spacing: 0.95em,
    numbering: n => text(fill: accent, weight: 700, str(n)))

  // Cover: the smallest program, as the CPU sees it and as you write it
  page({
    v(1fr)
    text(size: 44pt, weight: 750, tracking: -0.03em, title)
    v(18pt, weak: true)
    line(length: 3.2cm, stroke: 2.5pt + accent)
    v(18pt, weak: true)
    text(size: 13pt, fill: muted, subtitle)
    v(1fr)
    block(width: 100%, fill: paper2, stroke: 0.6pt + rule, radius: 6pt,
      inset: 20pt, {
        grid(columns: (1.2fr, 1fr), row-gutter: 13pt,
          label-text(t[what the CPU reads][ce que lit le processeur]),
          label-text(t[what you write][ce que vous écrivez]),
          ..(
            (`48 c7 c0 3c 00 00 00`, `movq $60, %rax`),
            (`48 c7 c7 00 00 00 00`, `movq $0, %rdi`),
            (`0f 05`, `syscall`),
          ).map(((bytes, code)) => (text(fill: muted, bytes), code)).flatten())
      })
    v(1.2fr)
    text(size: 9pt, fill: muted, author)
  })

  // Contents
  page({
    text(size: 26pt, weight: 700, tracking: -0.02em, t[Contents][Sommaire])
    v(14pt, weak: true)
    line(length: 2.4cm, stroke: 2pt + accent)
    v(26pt, weak: true)
    context {
      let chapters = query(heading.where(level: 1))
      grid(columns: (30pt, 1fr, auto), inset: (y: 9.5pt),
        stroke: (_, y) => (bottom: 0.5pt + rule),
        ..chapters.map(h => (
          text(font: mono, size: 10pt, weight: 700, fill: accent,
            numbering(h.numbering, ..counter(heading).at(h.location()))),
          {
            link(h.location(), text(weight: 650, h.body))
            let next = query(heading.where(level: 1).after(h.location(),
              inclusive: false))
            let parts = query(heading.where(level: 2).after(h.location()))
            if next.len() > 0 {
              parts = parts.filter(p =>
                p.location().page() < next.first().location().page())
            }
            if parts.len() > 0 {
              linebreak()
              text(size: 8.8pt, fill: muted,
                parts.map(p => link(p.location(), p.body)).join([, ]))
            }
          },
          text(font: mono, size: 10pt, fill: muted, str(h.location().page())),
        )).flatten())
    }
  })

  set page(
    header: context {
      let starts = query(heading.where(level: 1)).filter(h =>
        h.location().page() == here().page())
      let before = query(heading.where(level: 1).before(here()))
      if starts.len() == 0 and before.len() > 0 {
        set text(size: 8pt, fill: muted)
        grid(columns: (1fr, auto), title, before.last().body)
        v(-5pt)
        line(length: 100%, stroke: 0.5pt + rule)
      }
    },
    footer: context {
      set text(size: 8pt, fill: muted)
      grid(columns: (1fr, auto), author,
        [#counter(page).display() / #counter(page).final().first()])
    },
  )
  body
}

// A sentence that must stay with the block it introduces
#let lead(body) = block(sticky: true, body)

// A drawing from figures/, with its own description as alternative text
#let fig(name, caption) = {
  let path = "figures/" + name + "-" + lang + ".svg"
  let desc = read(path).match(regex("(?s)<desc[^>]*>(.*?)</desc>"))
  figure(image(path, width: 100%, alt: desc.captures.first()), caption: caption,
    supplement: "Figure")
}

// Code with a comment after some of its lines: (line number: comment)
// `c` is the same thing in C, shown above.
#let annotated(code, notes, c: none) = panel({
  if c != none {
    block(width: 100%, inset: (x: 12pt, y: 10pt), below: 0pt,
      stroke: (bottom: 0.6pt + rule), code-lines(c))
  }
  block(width: 100%, fill: paper2, above: 0pt,
  inset: (x: 12pt, y: 10pt), grid(
    columns: (auto, 1fr),
    column-gutter: 22pt,
    row-gutter: 6.2pt,
    ..lines-of(code).enumerate().map(((i, l)) => (
      if l == "" { block(height: 3pt) } else { code-line(l, lang: code.lang) },
      if str(i + 1) in notes {
        show raw: set text(size: 8.3pt)
        text(font: mono, size: 8.3pt, fill: muted, style: "italic", {
          "# "
          notes.at(str(i + 1))
        })
      },
    )).flatten()))
})

// The same calculation on several processors, the first one being ours:
// icon, name, makers, uses, instruction, bytes
#let processors(..items) = block(above: 1.3em, below: 1.5em, grid(
  columns: (1fr,) * items.pos().len(), gutter: 12pt,
  ..items.pos().enumerate().map(((i, (icon, name, makers, uses, code, bytes))) => {
    let (line, tint) = if i == 0 { (accent, accent.lighten(88%)) } else { (rule, paper2) }
    block(width: 100%, radius: 4pt, clip: true, stroke: 0.6pt + line, {
      block(width: 100%, inset: (x: 12pt, y: 14pt), below: 0pt,
        stack(spacing: 8pt,
          grid(columns: (20pt, 1fr), column-gutter: 8pt, align: horizon,
            fa-icon(icon, size: 15pt, solid: true,
              fill: if i == 0 { accent } else { muted }),
            text(size: 11pt, weight: 650, name)),
          text(size: 9pt, makers),
          text(size: 9pt, fill: muted, uses)))
      block(width: 100%, above: 0pt, fill: tint, inset: (x: 12pt, y: 10pt),
        stack(spacing: 7pt, code-line(code),
          text(font: mono, size: 8.3pt, fill: muted, bytes)))
    })
  })))

// A table. With two columns, the first one has one of two widths, so that
// tables line up from one to the next. Otherwise give the proportions.
#let rows(..items, head: none, cols: none) = context {
  let cells = items.pos()
  let n = cells.first().len()
  let wide = cells.any(r => measure(text(size: 9.5pt, r.first())).width > 86pt)
  let columns = if cols != none { cols.map(c => c * 1fr) }
    else if n == 2 { (if wide { 37% } else { 24% }, 1fr) }
    else { (1fr,) * n }
  panel({
    set text(size: 9.5pt)
    show raw: set text(weight: 500)
    table(
      columns: columns,
      stroke: (_, y) => if y > 0 { (top: 0.5pt + rule) },
      fill: (x, y) => if (head != none and y == 0) or x == 0 { paper2 },
      inset: (x: 12pt, y: 6.6pt),
      align: left + horizon,
      ..if head != none {
        (table.header(..head.map(h =>
          text(size: 8.5pt, weight: 650, fill: muted, h))),)
      },
      ..cells.map(r => (text(weight: 600, r.first()), ..r.slice(1))).flatten(),
    )
  })
}

#let callout(name, glyph, color, body) = block(width: 100%, breakable: false,
  above: 1.4em, below: 1.5em, fill: color.lighten(93%), radius: (right: 4pt),
  stroke: (left: 2.5pt + color), inset: (left: 14pt, right: 14pt, y: 12pt), {
    text(size: 9pt, fill: color, fa-icon(glyph, solid: true))
    h(6pt)
    label-text(name, fill: color)
    v(9pt, weak: true)
    body
  })
#let warning(body) = callout(t[warning][attention], "triangle-exclamation", warn, body)
#let note(body) = callout(t[note][note], "lightbulb", accent, body)

// The same thing written twice: (title, code), (title, code)
#let side-by-side(..parts) = panel(grid(
  columns: (1fr,) * parts.pos().len(),
  stroke: (x, y) => (
    left: if x > 0 { 0.6pt + rule }, top: if y > 0 { 0.6pt + rule }),
  fill: (_, y) => if y == 1 { paper2 },
  inset: (x: 12pt, y: 10pt),
  ..parts.pos().map(p => grid.cell(inset: (x: 12pt, y: 7pt), {
    show raw: set text(size: 8.7pt, weight: 600)
    text(size: 8.5pt, weight: 650, fill: muted, p.at(0))
  })),
  ..parts.pos().map(p => code-lines(p.at(1))),
))

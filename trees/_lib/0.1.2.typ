#import "@preview/scribe:0.2.0": *
#import "@preview/fletcher:0.5.8": diagram, node, edge
#import "@preview/ctheorems:1.1.3": *
#import "kodama.typ"

#let frames = state("frames", ((level: 0),))

#let is-html() = target() == "html"

/* Theorem environments */
#let theorem = thmplain("theorem", "Theorem", fill: rgb("#eef6ff"))
#let lemma = thmbox("lemma", "Lemma", fill: rgb("#eef6ff"))
#let remark = thmplain("remark", "Remark", fill: rgb("#f7f7f7"))

#let theorem-env(taxon) = {
  if taxon in ([Theorem], [theorem], "Theorem", "theorem") { theorem }
  else if taxon in ([Lemma], [lemma], "Lemma", "lemma") { lemma }
  else if taxon in ([Remark], [remark], "Remark", "remark") { remark }
  else { none }
}

#let resolve-path(slug) = {
  assert(type(slug) == str, message: "embed: slug must be a string")
  assert(slug.len() > 0, message: "embed: slug must not be empty")
  let with-ext = if slug.ends-with(".typst") { slug } else { slug + ".typst" }
  if with-ext.starts-with("/") { with-ext } else { "/" + with-ext }
}

#let print-slug(slug) = context {
  place(left, dx: -30pt, dy: 0pt, raw(slug))
}

#let embed(slug, text: [], numbering: true, open: true) = context {
  if is-html() {
    kodama.embed(slug, text, numbering: numbering, open: open)
  } else if open {
    let parent = frames.get().last()
    frames.update(s => s + ((level: parent.level + 1),))
    print-slug(slug)
    include resolve-path(slug)
    frames.update(s => s.slice(0, -1))
  }
}

#let local(slug, text) = context {
  if is-html() { kodama.local(slug, text) } else { underline(text) }
}
#let external(dest, content) = link(dest, underline(content))

#let proof(body) = context block(width: 100%, {
  if text.lang == "de" { [*Beweis.*] } else { [*_Proof._*] }
  body
  box(width: 0pt)
  h(1fr)
  sym.wj
  sym.space.nobreak
  $qed$
})


#let legendre(a, b) = $(#a/#b)$
#let jacobi(a, b) = legendre(a, b)
#let gcd(..args) = ($"gcd"(#args.pos().join(","))$)

#let template(taxon: none, title: none, doc) = {
  // show: it => if is-html() { it } else { thmrules(it) }
  show: thmrules
  set heading(numbering: "1.")
  set math.equation(numbering: none)
  set par(justify: true)
  show heading.where(level: 1): set align(center)

  show: scribe
  show math.equation.where(block: false): it => {
    if is-html() { html.elem("span",   attrs: (role: "math"), html.frame(it)) } else { it }
  }
  show math.equation.where(block: true): it => {
    if is-html() { html.elem("figure", attrs: (role: "math"), html.frame(it)) } else { it }
  }
  show figure: it => {
    if is-html() { html.elem("figure", attrs: (class: "typst"), html.frame(it)) } else { it }
  }

  context {
    let html = is-html()
    let my-lvl = frames.get().last().level
    if html {
      if title != none { kodama.meta("title", title) }
      if taxon != none { kodama.meta("taxon", taxon) }
    } else if my-lvl == 0 {
      heading(title, numbering: none)
    } else if taxon == [Index] {
      heading(depth: my-lvl, title)
    } else if theorem-env(taxon) == none {
      [*#taxon* *#title*]
    }

    let env = if is-html() { none } else { theorem-env(taxon) }
    if env != none {
      env(if title != none { [#title #h(0.5em) #doc] } else { doc })
    } else {
      doc
    }
  }

}

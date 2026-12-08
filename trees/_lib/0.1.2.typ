#import "@preview/scribe:0.2.0": *
#import "@preview/fletcher:0.5.8": diagram, node, edge
#import "kodama.typ"

#let note-depth = state("note-depth", 0)
#let note-stack = state("note-stack", ())
// #let thm-stack = state("thm-stack", ())

// One counter for all theorem-like environments.
#let thm-counter = counter("theorem")

// "‹heading number›.‹theorem number›", e.g. 2.3
#let thm-number = context {
  let h = counter(heading).get()
  let t = thm-counter.get().first()
  if h.len() == 0 or h.all(x => x == 0) {
    str(t)
  } else {
    h.map(str).join(".") + "." + str(t)
  }
}

#let is-html() = target() == "html"

#let bump-at(arr, level) = {
  let base = arr.slice(0, level)
  let cur = if arr.len() > level { arr.at(level) } else { 0 }
  base + (cur + 1,)
}
#let reset-at(arr, level) = arr.slice(0, level) + (0,)

#let run-in(head, body, italic: true) = {
  let style(x) = if italic { emph(x) } else { x }
  let elems = if body.func() == par {
    (body,)
  } else {
    body.fields().at("children", default: (body,))
  }
  let is-blank(e) = e.func() in (parbreak,)
  let start = elems.position(e => not is-blank(e))
  let elems = if start == none { () } else { elems.slice(start) }
  let idx = elems.position(e => e.func() == par)
  if idx != none {
    let before = elems.slice(0, idx)
    let first = elems.at(idx)
    let after = elems.slice(idx + 1)
    [#head #style(before.join()) #style(first.body) #style(after.join())]
  } else {
    [#head #style(elems.join())]
  }
}

#let theorem-block(label, title, body, depth, italic: true) = block(
  width: 100%,
  breakable: true,
  above: 1em,
  below: 1em,
  {
    thm-counter.step()
    let head = [
      #strong([#label #thm-number])
      #if title != none { [ (#emph(title)).] }
    ]
    run-in(head, body, italic: italic)
  },
)

#let theorem-env(taxon) = {
  if taxon in ([Theorem], [theorem], "Theorem", "theorem") {
    (title, body, depth) => theorem-block("Theorem", title, body, depth, italic: true)
  } else if taxon in ([Lemma], [lemma], "Lemma", "lemma") {
    (title, body, depth) => theorem-block("Lemma", title, body, depth, italic: true)
  } else if taxon in ([Remark], [remark], "Remark", "remark") {
    (title, body, depth) => theorem-block("Remark", title, body, depth, italic: false)
  } else if taxon in ([Definition], [definition], "Definition", "definition") {
    (title, body, depth) => theorem-block("Definition", title, body, depth, italic: false)
  } else if taxon in ([Example], [example], "Example", "example") {
    (title, body, depth) => theorem-block("Example", title, body, depth, italic: false)
  } else {
    none
  }
}

#let resolve-path(slug) = {
  assert(type(slug) == str, message: "embed: slug must be a string")
  assert(slug.len() > 0, message: "embed: slug must not be empty")
  let with-ext = if slug.ends-with(".typst") { slug } else { slug + ".typst" }
  if with-ext.starts-with("/") { with-ext } else { "/" + with-ext }
}

#let print-slug(slug) = place(left, dx: -30pt, dy: 0pt, raw(slug))

#let embed(slug, content, text: [], numbering: true, open: true) = context {
  if is-html() {
    kodama.embed(slug, text, numbering: numbering, open: open)
  } else if open {
    note-depth.update(d => d + 1)
    print-slug(slug)
    include resolve-path(slug)
    note-depth.update(d => d - 1)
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


#let legendre(a, b) = $(#a/b)$
#let jacobi(a, b) = legendre(a, b)
#let gcd(..args) = ($"gcd"(#args.pos().join(","))$)

// HoTT
#let Set = math.sans("Set")
#let Fin = math.sans("Fin")
#let FinSet = math.sans("FinSet")
#let isFinSet = math.sans("isFinSet")
#let Species = math.sans("Species")
#let Grp = math.sans("Grp")
#let Hom = math.sans("Hom")
#let tr = math.op("tr")
#let ap = math.op("ap")

#let template(taxon: none, title: none, doc) = {
  
  set text(
    font: "New Computer Modern",
    size: 11pt,
  )
  
  // set par(justify: true, first-line-indent: (amount: 1em, all: false))
  set par(
    justify: true,
    first-line-indent: (amount: 1.5em, all: false),
    leading: 0.55em,
  )

  set heading(numbering: "1.")
  set math.equation(numbering: none)
  show heading.where(level: 1): set align(center)
  show math.op: set text(font: "New Computer Modern Math")

  show heading: it => {
    thm-counter.update(0)
    it
  }

  show: scribe
  show math.equation.where(block: false): it => {
    if is-html() { html.elem("span", attrs: (role: "math"), html.frame(it)) } else { it }
  }
  show math.equation.where(block: true): it => {
    if is-html() { html.elem("figure", attrs: (role: "math"), html.frame(it)) } else { it }
  }
  show figure: it => {
    if is-html() { html.elem("figure", attrs: (class: "typst"), html.frame(it)) } else { it }
  }

  let env = theorem-env(taxon)

  context {
    let html = is-html()
    let my-lvl = note-depth.get()

    note-stack.update(arr => bump-at(arr, my-lvl))
    // thm-stack.update(arr => reset-at(arr, my-lvl))

    if html {
      if title != none { kodama.meta("title", title) }
      if taxon != none { kodama.meta("taxon", taxon) }
    } else if my-lvl == 0 {
      // heading(title, numbering: none)
    } else if taxon == [Index] {
      heading(depth: my-lvl, title)
    } else if env == none {
      [*#taxon* *#title*]
    }

    if html {
      doc
    } else if env != none {
      env(title, doc, my-lvl)
    } else {
      doc
    }
  }
}

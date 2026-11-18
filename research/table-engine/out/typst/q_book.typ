// Chapter-based numbering for books with appendix support
#let equation-numbering = it => {
  let pattern = if state("appendix-state", none).get() != none { "(A.1)" } else { "(1.1)" }
  numbering(pattern, counter(heading).get().first(), it)
}
#let callout-numbering = it => {
  let pattern = if state("appendix-state", none).get() != none { "A.1" } else { "1.1" }
  numbering(pattern, counter(heading).get().first(), it)
}
#let subfloat-numbering(n-super, subfloat-idx) = {
  let chapter = counter(heading).get().first()
  let pattern = if state("appendix-state", none).get() != none { "A.1a" } else { "1.1a" }
  numbering(pattern, chapter, n-super, subfloat-idx)
}
// Theorem configuration for theorion
// Chapter-based numbering (H1 = chapters)
#let theorem-inherited-levels = 1

// Appendix-aware theorem numbering
#let theorem-numbering(loc) = {
  if state("appendix-state", none).at(loc) != none { "A.1" } else { "1.1" }
}

// Theorem render function
// Note: brand-color is not available at this point in template processing
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  block(
    width: 100%,
    inset: (left: 1em),
    stroke: (left: 2pt + black),
  )[
    #if full-title != "" and full-title != auto and full-title != none {
      strong[#full-title]
      linebreak()
    }
    #body
  ]
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^\\s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// 2023-10-09: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false, 
    fill: background_color, 
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), 
    width: 100%, 
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%, 
      below: 0pt, 
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt, 
          width: 100%, 
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}




#let article(
  title: none,
  subtitle: none,
  authors: none,
  keywords: (),
  date: none,
  abstract-title: none,
  abstract: none,
  thanks: none,
  cols: 1,
  lang: "en",
  region: "US",
  font: none,
  fontsize: 11pt,
  title-size: 1.5em,
  subtitle-size: 1.25em,
  heading-family: none,
  heading-weight: "bold",
  heading-style: "normal",
  heading-color: black,
  heading-line-height: 0.65em,
  mathfont: none,
  codefont: none,
  linestretch: 1,
  sectionnumbering: none,
  linkcolor: none,
  citecolor: none,
  filecolor: none,
  toc: false,
  toc_title: none,
  toc_depth: none,
  toc_indent: 1.5em,
  doc,
) = {
  // Set document metadata for PDF accessibility
  set document(title: title, keywords: keywords)
  set document(
    author: authors.map(author => content-to-string(author.name)).join(", ", last: " & "),
  ) if authors != none and authors != ()
  set par(
    justify: true,
    leading: linestretch * 0.65em
  )
  set text(lang: lang,
           region: region,
           size: fontsize)
  set text(font: font) if font != none
  show math.equation: set text(font: mathfont) if mathfont != none
  show raw: set text(font: codefont) if codefont != none

  set heading(numbering: sectionnumbering)

  show link: set text(fill: rgb(content-to-string(linkcolor))) if linkcolor != none
  show ref: set text(fill: rgb(content-to-string(citecolor))) if citecolor != none
  show link: this => {
    if filecolor != none and type(this.dest) == label {
      text(this, fill: rgb(content-to-string(filecolor)))
    } else {
      text(this)
    }
   }

  let has-title-block = title != none or (authors != none and authors != ()) or date != none or abstract != none
  if has-title-block {
    place(
      top,
      float: true,
      scope: "parent",
      clearance: 4mm,
      block(below: 1em, width: 100%)[

        #if title != none {
          align(center, block(inset: 2em)[
            #set par(leading: heading-line-height) if heading-line-height != none
            #set text(font: heading-family) if heading-family != none
            #set text(weight: heading-weight)
            #set text(style: heading-style) if heading-style != "normal"
            #set text(fill: heading-color) if heading-color != black

            #text(size: title-size)[#title #if thanks != none {
              footnote(thanks, numbering: "*")
              counter(footnote).update(n => n - 1)
            }]
            #(if subtitle != none {
              parbreak()
              text(size: subtitle-size)[#subtitle]
            })
          ])
        }

        #if authors != none and authors != () {
          let count = authors.len()
          let ncols = calc.min(count, 3)
          grid(
            columns: (1fr,) * ncols,
            row-gutter: 1.5em,
            ..authors.map(author =>
                align(center)[
                  #author.name \
                  #author.affiliation \
                  #author.email
                ]
            )
          )
        }

        #if date != none {
          align(center)[#block(inset: 1em)[
            #date
          ]]
        }

        #if abstract != none {
          block(inset: 2em)[
          #text(weight: "semibold")[#abstract-title] #h(1em) #abstract
          ]
        }
      ]
    )
  }

  if toc {
    let title = if toc_title == none {
      auto
    } else {
      toc_title
    }
    block(above: 0em, below: 2em)[
    #outline(
      title: toc_title,
      depth: toc_depth,
      indent: toc_indent
    );
    ]
  }

  doc
}

#set table(
  inset: 6pt,
  stroke: none
)
#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 30mm,y: 30mm,),
  numbering: "1",
  columns: 1,
)
// Logo is handled by orange-book's cover page, not as a page background
// NOTE: marginalia.setup is called in typst-show.typ AFTER book.with()
// to ensure marginalia's margins override the book format's default margins
#import "@preview/orange-book:0.7.1": book, part, chapter, appendices

#show: book.with(
  title: [Table engine test book],
  author: "chef",
  main-color: brand-color.at("primary", default: blue),
  logo: {
    let logo-info = brand-logo.at("medium", default: none)
    if logo-info != none { image(logo-info.path, alt: logo-info.at("alt", default: none)) }
  },
  outline-depth: 3,
  supplement-chapter: "Chapter",
)


// Reset Quarto's custom figure counters at each chapter (level-1 heading).
// Orange-book only resets kind:image and kind:table, but Quarto uses custom kinds.
// This list is generated dynamically from crossref.categories.
#show heading.where(level: 1): it => {
  counter(figure.where(kind: "quarto-float-fig")).update(0)
  counter(figure.where(kind: "quarto-float-tbl")).update(0)
  counter(figure.where(kind: "quarto-float-lst")).update(0)
  counter(figure.where(kind: "quarto-callout-Note")).update(0)
  counter(figure.where(kind: "quarto-callout-Warning")).update(0)
  counter(figure.where(kind: "quarto-callout-Caution")).update(0)
  counter(figure.where(kind: "quarto-callout-Tip")).update(0)
  counter(figure.where(kind: "quarto-callout-Important")).update(0)
  counter(math.equation).update(0)
  it
}

#heading(level: 1, numbering: none)[Preface]
<preface>
#outline(title: [List of Tables], target: figure.where(kind: "quarto-float-tbl"))
One source, two outputs: the web book and the Typst PDF.

= Results
<results>
#show figure.where(kind: "quarto-float-tbl"): set block(breakable: true)
#show figure.where(kind: "quarto-float-tbl"): set text(size: 9pt)
#set table.cell(breakable: false)
#ref(<tbl-engine>, supplement: [Table]) lists 120 crossing assessments, rendered with #strong[kable\_html]. The prose before and after it checks that the cross-reference resolves to a number.

#figure([
#table(
  columns: 9,
  align: (right,left,left,left,left,right,right,right,left,),
  table.header(table.cell(align: right)[stream crossing id], table.cell(align: left)[stream name], table.cell(align: left)[road name], table.cell(align: left)[assessment date], table.cell(align: left)[crossing type desc], table.cell(align: right)[diameter or span], table.cell(align: right)[length or width], table.cell(align: right)[outlet drop], table.cell(align: left)[assessment comment],),
  table.hline(),
  table.cell(align: right)[197380], table.cell(align: left)[Daves Creek], table.cell(align: left)[Adams FSR], table.cell(align: left)[2019-07-09], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[13.5], table.cell(align: right)[1.20], table.cell(align: left)[21 % gradient to outlet, culvert angled. Not recommended for fix],
  table.cell(align: right)[197381], table.cell(align: left)[South Stratton Creek], table.cell(align: left)[Adams FSR], table.cell(align: left)[2019-07-09], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.60], table.cell(align: right)[18.8], table.cell(align: right)[0.44], table.cell(align: left)[low probability of fish useage.],
  table.cell(align: right)[197382], table.cell(align: left)[North Stratton Creek], table.cell(align: left)[Adams FSR], table.cell(align: left)[2019-07-09], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[2.10], table.cell(align: right)[18.8], table.cell(align: right)[NA], table.cell(align: left)[Recent install. Known fish upstream],
  table.cell(align: right)[197383], table.cell(align: left)[Gollen Creek], table.cell(align: left)[Adams FSR], table.cell(align: left)[2019-07-09], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.20], table.cell(align: right)[6.0], table.cell(align: right)[NA], table.cell(align: left)[Lower bridge crossing on Gollen Creek],
  table.cell(align: right)[197384], table.cell(align: left)[Faulkner Creek], table.cell(align: left)[Sunset Mammoth FSR], table.cell(align: left)[2019-07-10], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[9.20], table.cell(align: right)[4.1], table.cell(align: right)[NA], table.cell(align: left)[recent flood event. New bridge install.],
  table.cell(align: right)[197385], table.cell(align: left)[Dennery Creek], table.cell(align: left)[Sunset Mammoth FSR], table.cell(align: left)[2019-07-10], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[8.40], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[New bridge. Recent logging in area.],
  table.cell(align: right)[197386], table.cell(align: left)[Dudgeon Creek], table.cell(align: left)[Tum Dudgeon FSR], table.cell(align: left)[2019-07-10], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.40], table.cell(align: right)[4.7], table.cell(align: right)[NA], table.cell(align: left)[Bridge in good condition. Bull trout stream],
  table.cell(align: right)[197387], table.cell(align: left)[Unnamed], table.cell(align: left)[FinnTum Tum], table.cell(align: left)[2019-07-10], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[2.00], table.cell(align: right)[10.5], table.cell(align: right)[0.56], table.cell(align: left)[estimated 1 km upstream habitat. Thickly shrouded stream channel],
  table.cell(align: right)[197388], table.cell(align: left)[Unnamed], table.cell(align: left)[FinnTum Tum], table.cell(align: left)[2019-07-10], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[7.5], table.cell(align: right)[0.00], table.cell(align: left)[potential rearing habitat upstream],
  table.cell(align: right)[197389], table.cell(align: left)[Unnamed], table.cell(align: left)[FinnTum Tum], table.cell(align: left)[2019-07-10], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[14.10], table.cell(align: right)[4.8], table.cell(align: right)[NA], table.cell(align: left)[Railings rotting, bridge deck in good condition],
  table.cell(align: right)[197390], table.cell(align: left)[Unnamed], table.cell(align: left)[FinnTum Tum], table.cell(align: left)[2019-07-10], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.10], table.cell(align: right)[11.8], table.cell(align: right)[0.00], table.cell(align: left)[stream channel thick with willow. Potential passage],
  table.cell(align: right)[197392], table.cell(align: left)[Burton Creek], table.cell(align: left)[Adams FSR], table.cell(align: left)[2019-07-10], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[15.40], table.cell(align: right)[5.1], table.cell(align: right)[NA], table.cell(align: left)[High quality habitat. Lower crossing],
  table.cell(align: right)[197393], table.cell(align: left)[Unnamed], table.cell(align: left)[Finn Tum Tum], table.cell(align: left)[2019-07-10], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.50], table.cell(align: right)[11.5], table.cell(align: right)[0.00], table.cell(align: left)[High quality habitat. Recommend for replacement],
  table.cell(align: right)[197394], table.cell(align: left)[Cayene tributary], table.cell(align: left)[Bates FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.10], table.cell(align: right)[5.0], table.cell(align: right)[NA], table.cell(align: left)[Good condition bridge and fish habitat],
  table.cell(align: right)[197395], table.cell(align: left)[Momich River], table.cell(align: left)[Cayenne FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.50], table.cell(align: right)[4.1], table.cell(align: right)[NA], table.cell(align: left)[Coho fry identified below bridge.],
  table.cell(align: right)[197396], table.cell(align: left)[Tsikwustum Creek], table.cell(align: left)[Adams East FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.50], table.cell(align: right)[5.0], table.cell(align: right)[NA], table.cell(align: left)[Concrete Deck.],
  table.cell(align: right)[197397], table.cell(align: left)[Bear Creek], table.cell(align: left)[Bear Creek FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[9.70], table.cell(align: right)[4.2], table.cell(align: right)[NA], table.cell(align: left)[Collapsed old bridge requiring removal on deactivated spur road.],
  table.cell(align: right)[197398], table.cell(align: left)[Unnamed Creek], table.cell(align: left)[Harbour FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.30], table.cell(align: right)[13.5], table.cell(align: right)[1.08], table.cell(align: left)[recent flood signs. 32% slope to outlet. Low fish probability.],
  table.cell(align: right)[197399], table.cell(align: left)[Gannett Creek], table.cell(align: left)[Adams East FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.40], table.cell(align: right)[5.2], table.cell(align: right)[NA], table.cell(align: left)[Recent newer bridge and concrete deck],
  table.cell(align: right)[197400], table.cell(align: left)[Dudgeon Creek], table.cell(align: left)[Tum Harbour FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[13.20], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[NA],
  table.cell(align: right)[197401], table.cell(align: left)[Unnamed], table.cell(align: left)[Tum Harbour FSR], table.cell(align: left)[2019-07-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[1.60], table.cell(align: right)[14.5], table.cell(align: right)[NA], table.cell(align: left)[Past flood event and newly installed structure.],
  table.cell(align: right)[197402], table.cell(align: left)[Troy Creek], table.cell(align: left)[Sunset Mammoth FSR], table.cell(align: left)[2019-07-10], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[7.30], table.cell(align: right)[4.0], table.cell(align: right)[NA], table.cell(align: left)[Creek appears to be mapped incorrectly. End of assessment],
  table.cell(align: right)[197403], table.cell(align: left)[Roberts Creek], table.cell(align: left)[Adams Vavenby FSR], table.cell(align: left)[2019-07-12], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.30], table.cell(align: right)[5.4], table.cell(align: right)[NA], table.cell(align: left)[Tributary to Burton Creek],
  table.cell(align: right)[197404], table.cell(align: left)[Trib to Gollen Creek], table.cell(align: left)[Gollen FSR], table.cell(align: left)[2019-07-12], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.10], table.cell(align: right)[4.9], table.cell(align: right)[NA], table.cell(align: left)[Tributary to Gollen Creek. Concrete deck],
  table.cell(align: right)[197405], table.cell(align: left)[Gollen Creek], table.cell(align: left)[Gollen FSR], table.cell(align: left)[2019-07-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.90], table.cell(align: right)[10.0], table.cell(align: right)[0.39], table.cell(align: left)[Upper crossing Gollen. Good candidate for replacement],
  table.cell(align: right)[197406], table.cell(align: left)[Harper Creek], table.cell(align: left)[Harper FSR], table.cell(align: left)[2019-08-20], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[14.00], table.cell(align: right)[4.7], table.cell(align: right)[NA], table.cell(align: left)[upper bridge crossing. Concrete deck. Railing rough shape],
  table.cell(align: right)[197407], table.cell(align: left)[Trib to Harper Creek], table.cell(align: left)[Harper FSR], table.cell(align: left)[2019-08-20], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[13.00], table.cell(align: right)[4.8], table.cell(align: right)[NA], table.cell(align: left)[Tailings Creek old Yellowhead Mine. Concrete deck],
  table.cell(align: right)[197408], table.cell(align: left)[Trib to Harper Creek], table.cell(align: left)[Barriere Lake-Dunn FSR], table.cell(align: left)[2019-08-20], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[10.40], table.cell(align: right)[4.6], table.cell(align: right)[NA], table.cell(align: left)[older bridge with wood deck],
  table.cell(align: right)[197409], table.cell(align: left)[Trib to Harper Creek], table.cell(align: left)[Barriere Lake-Dunn FSR], table.cell(align: left)[2019-08-20], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[10.50], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[large trib to Harper Creek. Wood deck],
  table.cell(align: right)[197410], table.cell(align: left)[Harper Creek], table.cell(align: left)[Barriere Lake-Dunn FSR], table.cell(align: left)[2019-08-20], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[14.50], table.cell(align: right)[4.4], table.cell(align: right)[NA], table.cell(align: left)[older bridge with wood deck may need replacing soon.],
  table.cell(align: right)[197411], table.cell(align: left)[Trib to Harper Creek], table.cell(align: left)[Harper FSR], table.cell(align: left)[2019-08-20], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[10.20], table.cell(align: right)[5.0], table.cell(align: right)[NA], table.cell(align: left)[water staff guage noted upstream side. Wood deck],
  table.cell(align: right)[197414], table.cell(align: left)[Fennell Creek], table.cell(align: left)[Kozy Lake], table.cell(align: left)[2019-08-21], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[18.50], table.cell(align: right)[4.4], table.cell(align: right)[NA], table.cell(align: left)[Concrete deck high fish habitat value],
  table.cell(align: right)[197415], table.cell(align: left)[Trib to Barriere River], table.cell(align: left)[Kozy Lake], table.cell(align: left)[2019-08-21], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.80], table.cell(align: right)[13.4], table.cell(align: right)[1.17], table.cell(align: left)[Drains Baird Lake and small wetland],
  table.cell(align: right)[197416], table.cell(align: left)[Barriere River], table.cell(align: left)[Doe FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[15.70], table.cell(align: right)[3.8], table.cell(align: right)[NA], table.cell(align: left)[Boulder section of Barriere River.],
  table.cell(align: right)[197417], table.cell(align: left)[Fennell Creek], table.cell(align: left)[Swale FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[15.30], table.cell(align: right)[4.6], table.cell(align: right)[NA], table.cell(align: left)[hole in road approach. Concrete deck],
  table.cell(align: right)[197418], table.cell(align: left)[Trib to Fennell Creek], table.cell(align: left)[Swale FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[9.9], table.cell(align: right)[0.25], table.cell(align: left)[flowing stream marginal habitat potential.],
  table.cell(align: right)[197419], table.cell(align: left)[Trib to Fennell Creek], table.cell(align: left)[North Barriere FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[9.2], table.cell(align: right)[0.00], table.cell(align: left)[outlet from Summitt Lake. Suspected passable],
  table.cell(align: right)[197420], table.cell(align: left)[Trib to Fennell Creek], table.cell(align: left)[Summitt Lake FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.20], table.cell(align: right)[16.0], table.cell(align: right)[0.00], table.cell(align: left)[Newer culvert. Summitt Lake outlet stream. Active logging],
  table.cell(align: right)[197421], table.cell(align: left)[Trib to Fennell Creek], table.cell(align: left)[Summitt Lake FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.20], table.cell(align: right)[14.3], table.cell(align: right)[0.08], table.cell(align: left)[unmapped spur road access.],
  table.cell(align: right)[197422], table.cell(align: left)[Trib to Fennell Creek], table.cell(align: left)[Summitt Lake FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Other e.g. Ford, Deactivated], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: left)[upper crossing below Summitt Lake. Inactive road.],
  table.cell(align: right)[197423], table.cell(align: left)[Trib to Bendelin Creek], table.cell(align: left)[Bendelin FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[8.00], table.cell(align: right)[4.9], table.cell(align: right)[NA], table.cell(align: left)[wood deck bridge. Good condition],
  table.cell(align: right)[197424], table.cell(align: left)[Bendelin Creek], table.cell(align: left)[Bendelin FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[8.60], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[bridge in good condition],
  table.cell(align: right)[197425], table.cell(align: left)[Trib to Bendelin Creek], table.cell(align: left)[spur off Bendelin], table.cell(align: left)[2019-08-21], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.10], table.cell(align: right)[9.8], table.cell(align: right)[0.26], table.cell(align: left)[old inactive road. Potential rehab site.],
  table.cell(align: right)[197426], table.cell(align: left)[Bendelin Creek], table.cell(align: left)[Bendelin FSR], table.cell(align: left)[2019-08-21], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[8.00], table.cell(align: right)[4.4], table.cell(align: right)[NA], table.cell(align: left)[filter fabric over log stringer],
  table.cell(align: right)[197427], table.cell(align: left)[Trib to Haggard Creek], table.cell(align: left)[Spur off South Lake], table.cell(align: left)[2019-08-22], table.cell(align: left)[Other e.g. Ford, Deactivated], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: left)[ATV crossing old deactivated road],
  table.cell(align: right)[197428], table.cell(align: left)[Blomley Creek], table.cell(align: left)[Blomley Creek FSR], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[9.40], table.cell(align: right)[4.6], table.cell(align: right)[NA], table.cell(align: left)[Concrete deck bridge. Sediment source],
  table.cell(align: right)[197429], table.cell(align: left)[Trib to Blomley Creek], table.cell(align: left)[Grouse Road], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[7.10], table.cell(align: right)[3.1], table.cell(align: right)[NA], table.cell(align: left)[Sanders Pipe Arch culvert],
  table.cell(align: right)[197430], table.cell(align: left)[Blomley Creek], table.cell(align: left)[South Barriere Lake FSR], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[11.40], table.cell(align: right)[4.2], table.cell(align: right)[NA], table.cell(align: left)[Concrete deck. High fish habitat],
  table.cell(align: right)[197431], table.cell(align: left)[Haggard Creek], table.cell(align: left)[South Barriere Lake FSR], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.70], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[Concrete deck. High fish habitat],
  table.cell(align: right)[197432], table.cell(align: left)[Trib to Haggard Creek], table.cell(align: left)[Upper South Barriere Lake], table.cell(align: left)[2019-08-22], table.cell(align: left)[Other e.g. Ford, Deactivated], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: left)[Dry channel road crosses],
  table.cell(align: right)[197433], table.cell(align: left)[East Barriere River], table.cell(align: left)[East Barriere Lake Br 12], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.40], table.cell(align: right)[4.9], table.cell(align: right)[NA], table.cell(align: left)[Brand new bridge install. New road],
  table.cell(align: right)[197434], table.cell(align: left)[East Barriere River], table.cell(align: left)[East Barriere Lake], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.40], table.cell(align: right)[4.8], table.cell(align: right)[NA], table.cell(align: left)[Concrete deck. High fish habitat],
  table.cell(align: right)[197435], table.cell(align: left)[Trib to East Barriere], table.cell(align: left)[spur off East Barriere], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[6.50], table.cell(align: right)[4.4], table.cell(align: right)[NA], table.cell(align: left)[log stringer bridge],
  table.cell(align: right)[197436], table.cell(align: left)[Trib to East Barriere], table.cell(align: left)[spur off East Barriere], table.cell(align: left)[2019-08-22], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.60], table.cell(align: right)[14.0], table.cell(align: right)[0.45], table.cell(align: left)[little habitat upstream, unconfined channel downstream],
  table.cell(align: right)[197437], table.cell(align: left)[John Creek], table.cell(align: left)[East Barriere Lake], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[6.50], table.cell(align: right)[4.3], table.cell(align: right)[NA], table.cell(align: left)[lower crossing near East Barriere Lake],
  table.cell(align: right)[197438], table.cell(align: left)[East Barriere River], table.cell(align: left)[spur off East Barriere], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.60], table.cell(align: right)[4.9], table.cell(align: right)[NA], table.cell(align: left)[NA],
  table.cell(align: right)[197439], table.cell(align: left)[Deadfall Creek], table.cell(align: left)[East Barriere Lake], table.cell(align: left)[2019-08-22], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[12.1], table.cell(align: right)[0.67], table.cell(align: left)[Not mapped correctly. Potential for rehab.],
  table.cell(align: right)[197440], table.cell(align: left)[John Creek], table.cell(align: left)[Upper John Creek], table.cell(align: left)[2019-08-22], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[3.10], table.cell(align: right)[7.2], table.cell(align: right)[NA], table.cell(align: left)[Sanders Pipe Arch culvert],
  table.cell(align: right)[197441], table.cell(align: left)[Rushton Creek], table.cell(align: left)[Wentworth FSR], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.70], table.cell(align: right)[21.7], table.cell(align: right)[0.69], table.cell(align: left)[Older culvert. Candidate for restoration],
  table.cell(align: right)[197442], table.cell(align: left)[Trib to Rushton Creek], table.cell(align: left)[spur off Wentworth], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.50], table.cell(align: right)[10.6], table.cell(align: right)[0.20], table.cell(align: left)[Marginal habitat potential. Channel goes subsurface],
  table.cell(align: right)[197443], table.cell(align: left)[Inskip Creek], table.cell(align: left)[spur off Wentworth], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.10], table.cell(align: right)[8.0], table.cell(align: right)[0.00], table.cell(align: left)[Porcupine snow mobile trail. Deactivated road.],
  table.cell(align: right)[197444], table.cell(align: left)[Trib to Bob Lake], table.cell(align: left)[Meighan Lake FSR], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.25], table.cell(align: right)[11.8], table.cell(align: right)[0.22], table.cell(align: left)[two recently installed plastic pipes],
  table.cell(align: right)[197445], table.cell(align: left)[Trib to Jamieson], table.cell(align: left)[Jamieson Beaverhut FSR], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.80], table.cell(align: right)[17.9], table.cell(align: right)[0.58], table.cell(align: left)[culvert crushed in center in bent. Potential rehab.],
  table.cell(align: right)[197446], table.cell(align: left)[Trib to Jamieson], table.cell(align: left)[spur Jamieson Beaverhut], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.60], table.cell(align: right)[12.2], table.cell(align: right)[0.00], table.cell(align: left)[Poison Hill area. Possible Weyrhauser road],
  table.cell(align: right)[197448], table.cell(align: left)[Trib to Jamieson], table.cell(align: left)[Rea Lake], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.90], table.cell(align: right)[11.4], table.cell(align: right)[0.26], table.cell(align: left)[channel goes subsurface downstream under rootwad.],
  table.cell(align: right)[197449], table.cell(align: left)[Trib to Jamieson], table.cell(align: left)[Rea Lake], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[11.5], table.cell(align: right)[0.28], table.cell(align: left)[pond upstream],
  table.cell(align: right)[197451], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[spur off Rea Lake], table.cell(align: left)[2019-09-12], table.cell(align: left)[Other e.g. Ford, Deactivated], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: left)[Crossing recently removed],
  table.cell(align: right)[197452], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[spur off Rea Lake], table.cell(align: left)[2019-09-12], table.cell(align: left)[Other e.g. Ford, Deactivated], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: left)[ford crossing],
  table.cell(align: right)[197453], table.cell(align: left)[Trib to Jamieson], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[19.1], table.cell(align: right)[0.41], table.cell(align: left)[minimal habitat upstream.],
  table.cell(align: right)[197454], table.cell(align: left)[Trib to Jamieson], table.cell(align: left)[spur off Jamieson], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[14.5], table.cell(align: right)[0.35], table.cell(align: left)[low probability of fish useage.],
  table.cell(align: right)[197455], table.cell(align: left)[Trib to Jamieson], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[2.00], table.cell(align: right)[19.0], table.cell(align: right)[0.00], table.cell(align: left)[Previously rehab culvert for fish passage.],
  table.cell(align: right)[197456], table.cell(align: left)[Stuart Creek], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.90], table.cell(align: right)[13.0], table.cell(align: right)[0.00], table.cell(align: left)[mapped incorrect. Fish useage seasonal. Dry channel],
  table.cell(align: right)[197457], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[Jamieson Wenworth], table.cell(align: left)[2019-09-12], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[15.30], table.cell(align: right)[5.2], table.cell(align: right)[NA], table.cell(align: left)[older bridge. Deck covered in sediment],
  table.cell(align: right)[197458], table.cell(align: left)[Stuart Creek], table.cell(align: left)[Stuart Lake Road], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[6.7], table.cell(align: right)[0.00], table.cell(align: left)[Dry channel. Undefined upstream. Low probability of fish],
  table.cell(align: right)[197459], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-15], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[31.50], table.cell(align: right)[4.9], table.cell(align: right)[NA], table.cell(align: left)[Lower crossing , adult Pink Salmon observed],
  table.cell(align: right)[197460], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-15], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[24.60], table.cell(align: right)[9.5], table.cell(align: right)[NA], table.cell(align: left)[New bridge, adult pink salmon observed spawning],
  table.cell(align: right)[197461], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-15], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[9.00], table.cell(align: right)[4.6], table.cell(align: right)[NA], table.cell(align: left)[adult pink salmon spotted below bridge],
  table.cell(align: right)[197462], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-15], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[10.00], table.cell(align: right)[5.2], table.cell(align: right)[NA], table.cell(align: left)[older bridge, adult pink salmon observed.],
  table.cell(align: right)[197463], table.cell(align: left)[Jamieson Creek], table.cell(align: left)[Jamieson FSR], table.cell(align: left)[2019-09-15], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[10.60], table.cell(align: right)[6.8], table.cell(align: right)[NA], table.cell(align: left)[Older bridge],
  table.cell(align: right)[197464], table.cell(align: left)[Gollen Creek], table.cell(align: left)[Gollen Branch 3], table.cell(align: left)[2019-07-12], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[19.00], table.cell(align: right)[4.8], table.cell(align: right)[NA], table.cell(align: left)[NA],
  table.cell(align: right)[197465], table.cell(align: left)[Trib to Rushton Creek], table.cell(align: left)[spur off Wentworth], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.50], table.cell(align: right)[10.5], table.cell(align: right)[0.28], table.cell(align: left)[Marginal habitat potential. Channel goes subsurface],
  table.cell(align: right)[197466], table.cell(align: left)[Wentworth Creek], table.cell(align: left)[Wentworth FSR], table.cell(align: left)[2019-09-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[15.20], table.cell(align: right)[5.5], table.cell(align: right)[NA], table.cell(align: left)[Concrete deck, new bridge.],
  table.cell(align: right)[197467], table.cell(align: left)[Wentworth Creek], table.cell(align: left)[Brown RR12], table.cell(align: left)[2019-09-11], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.30], table.cell(align: right)[4.3], table.cell(align: right)[NA], table.cell(align: left)[wood deck bridge. Good condition],
  table.cell(align: right)[6432], table.cell(align: left)[George Creek], table.cell(align: left)[Adams Vavenby FSR], table.cell(align: left)[2019-07-12], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[11.60], table.cell(align: right)[4.2], table.cell(align: right)[NA], table.cell(align: left)[Tributary to Burton Creek. Previously assessed 6432.],
  table.cell(align: right)[7870], table.cell(align: left)[Trib to Wentworth], table.cell(align: left)[Brown RR12], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.00], table.cell(align: right)[10.9], table.cell(align: right)[0.24], table.cell(align: left)[Potential candidate for rehab],
  table.cell(align: right)[7924], table.cell(align: left)[Trib to Bob Creek], table.cell(align: left)[Bob Lake], table.cell(align: left)[2019-09-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.50], table.cell(align: right)[10.3], table.cell(align: right)[0.00], table.cell(align: left)[Previously assessed 7924. Road damage and recent flood signs downstream.],
  table.cell(align: right)[358], table.cell(align: left)[Fisher Creek], table.cell(align: left)[Adams FSR], table.cell(align: left)[2019-07-12], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[2.10], table.cell(align: right)[22.5], table.cell(align: right)[0.42], table.cell(align: left)[Fish observed and indicated upstream. Potential replacement.],
  table.cell(align: right)[7867], table.cell(align: left)[Rushton Creek], table.cell(align: left)[spur off Wentworth], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.80], table.cell(align: right)[9.6], table.cell(align: right)[0.21], table.cell(align: left)[High Candidate for rehab. Damaged culvert],
  table.cell(align: right)[7871], table.cell(align: left)[Wentworth Creek], table.cell(align: left)[Brown RR12], table.cell(align: left)[2019-09-11], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[2.00], table.cell(align: right)[25.0], table.cell(align: right)[0.68], table.cell(align: left)[Potential candidate for rehab],
  table.cell(align: right)[197480], table.cell(align: left)[Hodda Creek], table.cell(align: left)[Hodda FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.50], table.cell(align: right)[12.0], table.cell(align: right)[0.00], table.cell(align: left)[Nice stream. Culvert passable. Some debris at inlet.],
  table.cell(align: right)[197481], table.cell(align: left)[Unnamed tributary to Parsnip River], table.cell(align: left)[Hodda FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.00], table.cell(align: right)[4.0], table.cell(align: right)[NA], table.cell(align: left)[Bridge],
  table.cell(align: right)[197482], table.cell(align: left)[Unnamed tributary to Parsnip River], table.cell(align: left)[CN Railway], table.cell(align: left)[2019-09-04], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[3.00], table.cell(align: right)[92.0], table.cell(align: right)[0.00], table.cell(align: left)[Good habitat. Surveyed downstream for 250 m to beaver dammed area on floodplain of Parsnip River.],
  table.cell(align: right)[197483], table.cell(align: left)[Unnamed tributary to Table River], table.cell(align: left)[NA], table.cell(align: left)[2019-09-04], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.00], table.cell(align: right)[4.8], table.cell(align: right)[NA], table.cell(align: left)[new structure. Upstream from BR2],
  table.cell(align: right)[197484], table.cell(align: left)[Unnamed tributary to Table River], table.cell(align: left)[Chuchinka-Table FSR], table.cell(align: left)[2019-09-04], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[9.00], table.cell(align: right)[4.8], table.cell(align: right)[NA], table.cell(align: left)[new structure. Downstream from BR1],
  table.cell(align: right)[197486], table.cell(align: left)[Tributary to Parsnip River], table.cell(align: left)[Hodda FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.50], table.cell(align: right)[12.0], table.cell(align: right)[0.00], table.cell(align: left)[Small stream. A few gravels present. Abundant small woody debris and overhanging vegetation for cover. Frog in outlet pool.],
  table.cell(align: right)[197487], table.cell(align: left)[Tributary to Parsnip River], table.cell(align: left)[Hodda FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.50], table.cell(align: right)[12.0], table.cell(align: right)[0.40], table.cell(align: left)[Small stream. Some gravels present. Very low flows. Vole (shrew?) in outlet pool.],
  table.cell(align: right)[197488], table.cell(align: left)[Tributary to Parsnip River], table.cell(align: left)[Hodda FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[40.00], table.cell(align: right)[4.8], table.cell(align: right)[NA], table.cell(align: left)[Bridge],
  table.cell(align: right)[197489], table.cell(align: left)[Tributary to Parsnip River], table.cell(align: left)[Hodda FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[19.00], table.cell(align: right)[5.0], table.cell(align: right)[NA], table.cell(align: left)[Bridge],
  table.cell(align: right)[197490], table.cell(align: left)[Tributary to Parsnip River], table.cell(align: left)[Hodda FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.80], table.cell(align: right)[13.0], table.cell(align: right)[0.60], table.cell(align: left)[Steeper small stream. Some gravels present.],
  table.cell(align: right)[197491], table.cell(align: left)[Isadore Ck], table.cell(align: left)[Parsnip River Rd], table.cell(align: left)[2019-08-30], table.cell(align: left)[Other e.g. Ford, Deactivated], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: right)[NA], table.cell(align: left)[Ford. Crossing removed. No issues.],
  table.cell(align: right)[197494], table.cell(align: left)[Tributary to Table River], table.cell(align: left)[R09333 UR5\_1 0], table.cell(align: left)[2019-09-04], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[16.00], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[Newly installed bridge upstream of crossing 125243],
  table.cell(align: right)[197495], table.cell(align: left)[Tributary to Table River], table.cell(align: left)[R09333 UR5\_1 0], table.cell(align: left)[2019-09-04], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[15.00], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[NA],
  table.cell(align: right)[197496], table.cell(align: left)[Tributary to Parsnip River], table.cell(align: left)[CN Railway], table.cell(align: left)[2019-09-04], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[2.30], table.cell(align: right)[47.0], table.cell(align: right)[0.00], table.cell(align: left)[Fully backwatered due to beaver dam located downstream of the FSR. Wetland located upstream.],
  table.cell(align: right)[197497], table.cell(align: left)[Trib to Tacheeda Lk], table.cell(align: left)[CN Railway], table.cell(align: left)[2019-09-05], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.90], table.cell(align: right)[40.0], table.cell(align: right)[0.70], table.cell(align: left)[Dry stream with no visible channel.],
  table.cell(align: right)[197498], table.cell(align: left)[Tacheeda Lk], table.cell(align: left)[CN Railway], table.cell(align: left)[2019-09-05], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[35.00], table.cell(align: right)[4.3], table.cell(align: right)[NA], table.cell(align: left)[NA],
  table.cell(align: right)[197499], table.cell(align: left)[Tributary to Table River], table.cell(align: left)[R09333 UN5\_4 0], table.cell(align: left)[2019-09-05], table.cell(align: left)[Open Bottom Structure], table.cell(align: right)[12.00], table.cell(align: right)[4.5], table.cell(align: right)[NA], table.cell(align: left)[NA],
  table.cell(align: right)[197500], table.cell(align: left)[Tributary to Parsnip River], table.cell(align: left)[R01821 49A 0], table.cell(align: left)[2019-09-08], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.60], table.cell(align: right)[10.0], table.cell(align: right)[0.20], table.cell(align: left)[Shallow stagnant water. Fine substrate. Length of culvert estimated.],
  table.cell(align: right)[57696], table.cell(align: left)[Unnamed tributary to Wichcika Creek], table.cell(align: left)[Chuchinka-Wichcika FSR], table.cell(align: left)[2019-08-28], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.65], table.cell(align: right)[20.0], table.cell(align: right)[0.60], table.cell(align: left)[Moderate priority for rehabilitation. Some occasional pools. Frequent steps 30 - 50 cm due to large woody debris jams. Mature spreuce forest. Cascade at top end of site not passable by any species or life stage. Good sized stream with som intermittent small paches of gravel suitable forspawning. Overall nice stream but unlikely overly important to adfluvial bull trout populations due to limited spawning habitat. Too steep for rainbow access due to rock drop below the crossing.],
  table.cell(align: right)[125175], table.cell(align: left)[Unnamed tributary to Missinka River], table.cell(align: left)[Chuchinka-Missinka FSR], table.cell(align: left)[2019-08-29], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.20], table.cell(align: right)[15.0], table.cell(align: right)[0.10], table.cell(align: left)[Moderate priority for rehabilitation. Surveyed upstream for 565 m. At approximately 300m upstream of culvert stream spilts into three tributaries. Western most tributary has the most flow. Abundant gravels. Very overwintering habitat available if fish passage was restored at the crossing due to lack of large woody debris and deep pools.],
  table.cell(align: right)[125179], table.cell(align: left)[Unnamed tributary to Missinka River], table.cell(align: left)[Chuchinka-Missinka FSR], table.cell(align: left)[2019-08-29], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.20], table.cell(align: right)[10.0], table.cell(align: right)[0.30], table.cell(align: left)[High priority candidate for restoration with habitat for rearing and overwintering upstream. Surveyed upstream for 520 m with no barriers to fish passage present. Bull trout and rainbow recorded upstream. Some deep pools for overwintering and rearing. Large woody debris and undercut banks throughout. Sections of gravel suitable for spawning. Good flow. Surveyed downstream for 360 m. No barriers observed and none likely downstream of surveyed section due to gradients. Abundant large woody debris and gravels suitable for spawning.],
  table.cell(align: right)[125403], table.cell(align: left)[tributary to Parsnip River], table.cell(align: left)[Hodda Lake FSR], table.cell(align: left)[2019-08-30], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.80], table.cell(align: right)[20.0], table.cell(align: right)[0.48], table.cell(align: left)[Low priority for rehabilitation. Surveyed upstream for approximately 350 m. Beaver influenced wetland for first 50 m then small stream with deep polls and undercut banks, overhanging vegetation. Large wetland upstream of beaver dam located at approx. 200m from crossing. Fixing culvert provides access to plateau wetland areas and not a priority.],
  table.cell(align: right)[57695], table.cell(align: left)[tributary to Wichcika Creek], table.cell(align: left)[Chuchinka-Wichcika FSR], table.cell(align: left)[2019-09-01], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.50], table.cell(align: right)[20.0], table.cell(align: right)[0.95], table.cell(align: left)[Moderate priority for rehabilitation. Surveyed upstream for 920 m. Larger stream wth pockets of gravels, some shallow pools and some widely spaced large woody devris. No bariers observed besides debris jams of 50 - 100cm. These obstructions are non-permanent and likley navigateable at different flows and by large fish. Surveyed downstream for 520 m to beyond historic observation of bull trout.],
  table.cell(align: right)[57690], table.cell(align: left)[tributary to Wichcika Creek], table.cell(align: left)[Chuchinka FSR], table.cell(align: left)[2019-09-01], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.80], table.cell(align: right)[38.0], table.cell(align: right)[0.80], table.cell(align: left)[Moderate priority for rehabilitation. Surveyed upstream for 650 m. Large stream with many deep pools suitable for overwintering and rearing. Multiple rock chutes up to 1 m high in surveyed area with 1.4 m falls at top end of site. Rainbow trout (120 mm) observed approximately 60 m upstream of culvert. Some gravels present suitable for spawning . Falls only potentially passable for adfluvial bull trout and migration to this area seems unlikely given plateau topography and wetland character present upstream (based on google earth review). Downstream surveyed to Wichcika Creek.],
  table.cell(align: right)[125247], table.cell(align: left)[tributary to Parsnip River], table.cell(align: left)[Chuchinka-Table FSR and CN Railway], table.cell(align: left)[2019-09-06], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.90], table.cell(align: right)[12.0], table.cell(align: right)[0.00], table.cell(align: left)[High priority candidate for restoration. Surveyed to 700 m upstream. Good habitat to where beaver dammed area begins at 700m. Abundant undercut banks, overhanging vegetation, large woody debris and gravels. Gradients decreasing at top end of the site due to historic beaver dam. Railway culvert (modelled crossing 16603287) is located approximately 200 m upstream and is barrier (very long, unembedded and 3%).],
  table.cell(align: right)[125253], table.cell(align: left)[tributary to Parsnip River], table.cell(align: left)[Chuchinka-Table FSR], table.cell(align: left)[2019-06-04], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[0.80], table.cell(align: right)[16.0], table.cell(align: right)[0.00], table.cell(align: left)[High priority for restoration. Surveyed upstream for 800 m. Stable channel with large woody debris throughout. Railway crossing culvert (modelled ID 16603267) is located 60 m downstream of the crossing and is a barrier. Overhanging vegetation and undercut banks present for cover. Historic beaver impounded area at top of site.],
  table.cell(align: right)[197485], table.cell(align: left)[tributary to Table River], table.cell(align: left)[CN Railway], table.cell(align: left)[2019-06-05], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[3.00], table.cell(align: right)[28.0], table.cell(align: right)[0.20], table.cell(align: left)[Good habitat. Surveyed upstream for 440 m. Culvert is under railway and there are recently installed bridges downsteam and upstream. 20 cm long bull trout observed approximately 340 m upstream of the culvert at (10 U 547058 6064136). Redd (40 - 50 cm diameter) observed as well as young of year salmonids. Abundant gravels, large woody debris, undercut banks, overhanging vegetation and small woody debris. Stable stream with good flow.],
  table.cell(align: right)[57681], table.cell(align: left)[tributary to Parsnip River], table.cell(align: left)[Chuchinka-Colbourne FSR and CN Railway], table.cell(align: left)[2019-06-04], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.50], table.cell(align: right)[50.0], table.cell(align: right)[0.50], table.cell(align: left)[Drains Goose Lake. Surveyed upstream for 550 m. Culvert is continous under the CN railway (PSCIS crossing 57681) and Anzac FSR (PSCIS crossing 125353) and empties into margins of Parsnip River. No downstream site recorded. Numerous unidentified salmonids present upstream. Small woody debris and undercut banks abundant. Overhanging vegetation. Minnowtrapping conducted upsteam and downstream. Rainbow trout captured upstream and burbot and rainbow trout captured downstream.],
  table.cell(align: right)[198692], table.cell(align: left)[Tributary To Kerry Lake], table.cell(align: left)[Kerry Lake FSR], table.cell(align: left)[2024-09-05], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.20], table.cell(align: right)[19.0], table.cell(align: right)[0.34], table.cell(align: left)[Rainbow trout juveniles and adults (40-120mm in fork length) were captured with electrofishing within sites located 50m upstream and downstream of the Kerry Lake FSR. Fish were also observed in the outlet pool and upstream of the FSR crossing. There was beaver activity near the inlet and a large outlet drop. Upstream gravels provide suitable spawning habitat for resident fish, with good riparian vegetation supporting overall habitat quality. If there are no plans for further logging in the area, removing the crossing and deactivating the road could be considered as a fish passage remediation option.],
  table.cell(align: right)[199278], table.cell(align: left)[Teepee Creek], table.cell(align: left)[Highway 5], table.cell(align: left)[2024-10-09], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[1.40], table.cell(align: right)[22.0], table.cell(align: right)[0.40], table.cell(align: left)[A moderate outlet drop was present and would be substantial at lower flows. Flow was steady at the time of assessment. The culvert was in good condition. A large, deep outlet pool indicated the culvert was likely undersized for the stream. Additionally, minimal road fill made this crossing a significant flood hazard, which could wash out Highway 5. Downstream, the stream had frequent pools 0.3-0.5m deep, providing good overwintering habitat for fish, and abundant gravels suitable for spawning. Roughly 150m downstream of the culvert, several cattle pens crossed the stream and appeared to be set up to provide cattle access for drinking. These areas were visibly trampled, with significant loss of riparian vegetation. Upstream, the stream was relatively confined, with only rare pockets of unembedded gravels. Deep pools were present, formed by boulder and large woody debris scour. Numerous small steps, ranging from 30-60cm, were present due to the steep, boulder-dominated nature of the stream. A salmon point was noted near the pipeline location in FISS. Bull trout have previously been captured both upstream and downstream of the highway crossing by Triton Environmental Consultants Ltd. Electrofishing would be beneficial for further assessment. The site was a highway crossing, making replacement difficult. Upstream of the Mount Tinsley Pit Road crossing, a hiking trail follows Teepee Creek and provides access to Mount Terry Fox Provincial Park. MoTi chris\_culvert\_id: 1467202],
  table.cell(align: right)[204365], table.cell(align: left)[Craig Creek], table.cell(align: left)[E&N Railway], table.cell(align: left)[2025-04-01], table.cell(align: left)[Closed Bottom Structure], table.cell(align: right)[2.45], table.cell(align: right)[60.0], table.cell(align: right)[0.38], table.cell(align: left)[The crossing consists of a concrete arch culvert with concrete bottom and aprons. The culvert had a outlet drop of 38cm at the time of the survey. The culvert is also very long, has a large stream width ration and lacks embeddedness. Due to these factors the culvert scored as a barrier and in all aspects appears to be a complete barrier to fish passage. This being said coho are known to pass through this culvert and spawn upstream of it. Coho juveniles were observed below the culvert but none we seen above during the survey. There is a large amount of fill on top of this crossing making removal or replacement difficult and very costly. Baffles could be installed in this culvert to alleviate some of the fish passage issues.],
)
], caption: figure.caption(
position: top, 
[
PSCIS stream crossing assessments since 2019, rendered through the engine under test.
]), 
kind: "quarto-float-tbl", 
supplement: "Table", 
)
<tbl-engine>


After the table: #ref(<tbl-engine>, supplement: [Table]) again, so a cross-reference that only resolves backwards shows up.

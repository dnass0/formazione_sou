// Stile del manuale dei comandi: come stile.typ (solo grigi e grassetto), più ciò che
// serve per cercare una voce sfogliando: testatina con le voci della pagina e numeri di pagina.
#set text(lang: "it", fill: black)
#show link: set text(fill: black)

// Numero di pagina di una voce: lo usa comandi.lua nei rimandi e nell'indice.
#let pag(id) = context counter(page).at(label(id)).first()

#show heading: set text(fill: black)
#show heading.where(level: 1): it => {
  text(size: 20pt, weight: "bold", it.body)
  v(0.8em)
}
// Sezione: filetto scuro. Voce: filetto chiaro. Non restano mai soli in fondo alla pagina.
#show heading.where(level: 2): it => block(above: 2em, below: 1em, sticky: true, width: 100%)[
  #line(length: 100%, stroke: 1.2pt + luma(60))
  #text(size: 16pt, weight: "bold", it.body)
]
#show heading.where(level: 3): it => block(above: 1.7em, below: 0.8em, sticky: true, width: 100%)[
  #line(length: 100%, stroke: 0.4pt + luma(170))
  #text(size: 12.5pt, weight: "bold", it.body)
]

// Codice: sfondo grigio chiaro. In linea va a capo solo dove c'è uno spazio, mai dentro
// un'opzione: così un comando lungo sta in una tabella e resta leggibile.
#show raw: set text(font: ("DejaVu Sans Mono", "Menlo"), size: 8.5pt)
#show raw.where(block: true): it => block(
  fill: luma(240), inset: 8pt, width: 100%, stroke: 0.5pt + luma(190), breakable: true, it)
#show raw.where(block: false): it => {
  show regex("\\S+"): parola => box(parola)
  highlight(fill: luma(235), top-edge: 0.95em, bottom-edge: -0.25em, it)
}

// Tabelle: bordi grigi, celle a sinistra e non giustificate; possono continuare a pagina nuova.
#show figure: set block(breakable: true)
#show figure: set align(left)
#show table.cell: set par(justify: false)
#set table(stroke: 0.5pt + luma(170), inset: 5pt, fill: (_, y) => if y == 0 { luma(225) })
#show table.cell.where(y: 0): set text(weight: "bold")

// Testatina: a sinistra la sezione con cui si apre la pagina; a destra la prima e l'ultima
// voce, come in un dizionario. Una voce iniziata prima conta, se continua in questa pagina.
#let in-pagina(titoli, p) = {
  let qui = titoli.filter(h => h.location().page() == p)
  let prima = titoli.filter(h => h.location().page() < p)
  let in-cima = qui.len() > 0 and qui.first().location().position().y < 4cm
  if prima.len() > 0 and not in-cima { (prima.last(),) + qui } else { qui }
}
#let viene-dopo(a, b) = {
  let (x, y) = (a.location().position(), b.location().position())
  x.page > y.page or (x.page == y.page and x.y > y.y)
}
#let testatina() = context {
  let p = here().page()
  let sezioni = in-pagina(query(heading.where(level: 2)), p)
  if p > 1 and sezioni.len() > 0 {
    let sezione = sezioni.first()
    let voci = in-pagina(query(heading.where(level: 3)), p).filter(
      h => h.location().page() == p or viene-dopo(h, sezione))
    set text(size: 9pt, fill: luma(90))
    [#sezione.body #h(1fr) #if voci.len() > 0 {
      voci.first().body
      if voci.len() > 1 [ – #voci.last().body]
    }]
  }
}
#set page(numbering: "1", header: testatina(), footer: context [
  #set text(size: 9pt, fill: luma(90))
  Manuale dei comandi – DevOps Academy #h(1fr) #counter(page).display()
])

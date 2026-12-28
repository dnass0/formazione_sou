-- Filtro del manuale dei comandi (comandi.md), per typst e per LaTeX.
-- Un PDF si può anche stampare: dove il Markdown ha un link, qui serve un numero di pagina.
--   1. rimandi interni (#voce): restano cliccabili e mostrano la pagina;
--   2. link ai capitoli: solo testo, con il numero del capitolo;
--   3. il titolo di primo livello sparisce: c'è già il frontespizio;
--   4. un titoletto in grassetto resta sulla stessa pagina di ciò che introduce;
--   5. solo typst: le colonne delle tabelle prendono la larghezza del contenuto, tabelle ed
--      esempi corti non si dividono fra due pagine.
-- Avvisa se una voce (titolo di terzo livello) manca dall'indice alfabetico.
local typst = FORMAT:match('typst')
local nell_indice = false
local in_indice = {}   -- le voci a cui l'indice alfabetico rimanda

local function pagina(id)
  if typst then
    return pandoc.RawInline('typst', '#pag("' .. id .. '")')
  end
  return pandoc.RawInline('latex', '\\pageref{' .. id .. '}')
end

local function link(el)
  local id = el.target:match('^#(.+)')
  if id then
    local testo = pandoc.Inlines{el}
    if not typst then   -- link-come-testo.lua toglierebbe il collegamento
      testo = pandoc.Inlines{pandoc.RawInline('latex', '\\hyperref[' .. id .. ']{')}
      testo:extend(el.content)
      testo:insert(pandoc.RawInline('latex', '}'))
    end
    if nell_indice then
      in_indice[id] = true
      testo:extend{pandoc.Space(), pagina(id)}
    else
      testo:extend{pandoc.Space(), pandoc.Str('(p.\u{a0}'), pagina(id), pandoc.Str(')')}
    end
    return testo
  end
  local testo = pandoc.utils.stringify(el.content)
  local capitolo = el.target:match('^(%d%d)%-[%w-]+%.md')
  if capitolo and not testo:match('capitolo') then
    local c = el.content
    c:extend{pandoc.Space(), pandoc.Str('(cap.\u{a0}' .. tonumber(capitolo) .. ')')}
    return c
  end
  if el.target:match('%.md') then return el.content end
end

-- Nella guida «Cosa voglio fare» la colonna larga è quella del comando.
local GUIDA = {0.36, 0.42, 0.22}

local function tabella(t)
  if not typst then return nil end
  local guida = pandoc.utils.stringify(t.head):match('^Voglio')
  for i, c in ipairs(t.colspecs) do
    t.colspecs[i] = {pandoc.AlignLeft, guida and GUIDA[i] or nil}
  end
  return t
end

local function titoletto(b)
  return b.t == 'Para' and #b.content == 1 and b.content[1].t == 'Strong'
end

local function introduce(b)   -- «…, per esempio:» non resta da solo in fondo alla pagina
  local u = b.t == 'Para' and b.content[#b.content]
  return u and u.t == 'Str' and u.text:match(':$')
end

local function corto(b)
  if b.t == 'CodeBlock' then return select(2, b.text:gsub('\n', '')) < 16 end
  return b.t == 'Table' and #b.bodies[1].body <= 9
end

local function rimando(b)   -- «Manuale: …» o «Teoria: …»
  local s = b and b.t == 'Para' and b.content[1].t == 'Strong'
            and pandoc.utils.stringify(b.content[1])
  return (s == 'Manuale:' or s == 'Teoria:') and s
end

-- Che cosa mettere prima e dopo un blocco: il codice typst o LaTeX che lo tiene insieme.
local function cornice(b, precedente, prossimo)
  -- LaTeX: il posto si chiede prima del titolo, non fra il titolo e il suo primo paragrafo.
  local dopo_titolo = precedente and precedente.t == 'Header'
  if not typst and b.t == 'Header' and b.level == 3 then
    return '\\Needspace{8\\baselineskip}'
  end
  if titoletto(b) then
    if typst then return '#block(above: 1.5em, sticky: true)[', ']' end
    return not dopo_titolo and '\\Needspace{6\\baselineskip}' or nil
  elseif rimando(b) then   -- pochi spazi e molto codice: giustificati avrebbero buchi larghi
    local insieme = rimando(prossimo) and 'true' or 'false'
    if typst then return '#block(sticky: ' .. insieme .. ')[#set par(justify: false)', ']' end
    return '{\\raggedright', '\\par}'
  elseif introduce(b) then
    if typst then return '#block(sticky: true)[', ']' end
    return not dopo_titolo and '\\Needspace{6\\baselineskip}' or nil
  elseif typst and corto(b) then
    return '#block(breakable: false)[', ']'
  end
end

-- Il codice corto con uno spazio, come `[[ ]]`, non si divide fra due righe.
local function codice(c)
  if #c.text > 14 or not c.text:match(' ') then return nil end
  if typst then
    return {pandoc.RawInline('typst', '#box['), c, pandoc.RawInline('typst', ']')}
  end
  return {pandoc.RawInline('latex', '\\mbox{'), c, pandoc.RawInline('latex', '}')}
end

function Pandoc(doc)
  local formato = typst and 'typst' or 'latex'
  local fuori = pandoc.Blocks{}
  for i, b in ipairs(doc.blocks) do
    if b.t == 'Header' and b.level == 2 then
      nell_indice = b.identifier == 'indice-alfabetico'
    end
    if not (b.t == 'Header' and b.level == 1) then
      local prima, dopo = cornice(b, doc.blocks[i - 1], doc.blocks[i + 1])
      b = b:walk{Link = link, Table = tabella, Code = codice}
      if b.t == 'Table' then b = tabella(b) or b end
      if prima then fuori:insert(pandoc.RawBlock(formato, prima)) end
      fuori:insert(b)
      if dopo then fuori:insert(pandoc.RawBlock(formato, dopo)) end
    end
  end
  for _, b in ipairs(doc.blocks) do
    if b.t == 'Header' and b.level == 3 and not in_indice[b.identifier] then
      io.stderr:write('Manca dall\'indice alfabetico: ' .. pandoc.utils.stringify(b) .. '\n')
    end
  end
  doc.blocks = fuori
  return doc
end

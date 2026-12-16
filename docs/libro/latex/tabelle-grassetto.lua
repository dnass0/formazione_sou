-- Tabelle classiche, con filetti sottili orizzontali e verticali (stile.tex, bordi-verticali.py).
-- Regole:
--   1. l'intestazione (prima riga) è in grassetto e non va MAI a capo;
--   2. una colonna che sta nella pagina ha la sua larghezza naturale: non va a capo;
--   3. se la tabella non sta nella pagina, si stringono solo le colonne più lunghe,
--      mai sotto la larghezza dell'intestazione o della parola più lunga;
--   4. in una cella che va a capo l'ultima riga non resta mai con poche lettere
--      (\parfillskip: l'ultima riga deve riempire almeno il 35% della colonna).
-- Le misure sono in «caratteri» di Times New Roman 11pt (circa 4,7 pt l'uno; il codice
-- in Menlo è circa 1,2 volte più largo).
--   5. nelle celle le parole non si spezzano mai con il trattino;
--   6. il codice corto (fino a 30 caratteri) non va a capo, se la tabella ci sta;
--   7. una colonna che andrebbe a capo per poco prende spazio dalla più larga.

local PT_CARATTERE = 4.3   -- le tabelle sono in \small (10pt)
local LARGHEZZA_PT = 470.0     -- A4 meno i margini di 2,2 cm
local TABCOLSEP_PT = 6.0

local function misura(inlines, fattore)
  fattore = fattore or 1
  local n = 0
  for _, el in ipairs(inlines) do
    local t = el.t
    if t == 'Str' then n = n + utf8.len(el.text) * fattore
    elseif t == 'Space' or t == 'SoftBreak' then n = n + 1
    elseif t == 'Code' then n = n + utf8.len(el.text) * 1.2 * fattore
    elseif t == 'Strong' then n = n + misura(el.content, fattore * 1.08)
    elseif el.content and type(el.content) == 'table' then n = n + misura(el.content, fattore)
    end
  end
  return n
end

local CODICE_INTERO = 30   -- il codice più corto di così, nelle celle, non va a capo
local intero = false       -- vero durante la misura «codice tutto su una riga»

local function parole(inlines, fattore, max)
  fattore = fattore or 1
  max = max or 0
  for _, el in ipairs(inlines) do
    if el.t == 'Str' then max = math.max(max, utf8.len(el.text) * fattore)
    elseif el.t == 'Code' and intero and utf8.len(el.text) <= CODICE_INTERO then
      max = math.max(max, utf8.len(el.text) * 1.2 * fattore)
    elseif el.t == 'Code' then
      -- nel codice si va a capo agli spazi e dopo le / (vedi codice-spezzabile.lua)
      for pezzo in el.text:gmatch('[^ /]+/?') do
        max = math.max(max, utf8.len(pezzo) * 1.2 * fattore)
      end
    elseif el.t == 'Strong' then max = parole(el.content, fattore * 1.08, max)
    elseif el.content and type(el.content) == 'table' then max = parole(el.content, fattore, max)
    end
  end
  return max
end

local function testo_cella(cell)
  local tot, par = 0, 0
  for _, b in ipairs(cell.contents) do
    if b.content then
      tot = tot + misura(b.content)
      par = math.max(par, parole(b.content))
    end
  end
  return tot, par
end

function Table(t)
  local n = #t.colspecs
  local nat, minw = {}, {}
  for i = 1, n do nat[i], minw[i] = 2, 2 end

  -- intestazione: grassetto, in una scatola che non va a capo
  for _, row in ipairs(t.head.rows) do
    for i, cell in ipairs(row.cells) do
      local l = 0
      cell.contents = cell.contents:walk{
        Plain = function(p)
          l = l + misura(p.content, 1.08)
          -- \rule invisibili: un po' d'aria fra il testo e i filetti sopra e sotto
          return pandoc.Plain{pandoc.RawInline('latex', '\\rule{0pt}{2.9ex}\\mbox{'),
            pandoc.Strong(p.content), pandoc.RawInline('latex', '}\\rule[-1.1ex]{0pt}{0pt}')}
        end
      }
      if i <= n then
        nat[i] = math.max(nat[i], l + 1)
        minw[i] = math.max(minw[i], l + 1)
      end
    end
  end

  -- corpo: larghezza naturale e parola più lunga
  local minw_rotto = {}
  for i = 1, n do minw_rotto[i] = minw[i] end
  for _, body in ipairs(t.bodies) do
    for _, row in ipairs(body.body) do
      for i, cell in ipairs(row.cells) do
        if i <= n then
          local tot, par = testo_cella(cell)
          nat[i] = math.max(nat[i], tot + 1)
          minw_rotto[i] = math.max(minw_rotto[i], par + 1)
          intero = true
          local _, par_intero = testo_cella(cell)
          intero = false
          minw[i] = math.max(minw[i], par_intero + 1)
        end
      end
    end
  end
  local disponibile = (LARGHEZZA_PT - 2 * n * TABCOLSEP_PT) / PT_CARATTERE

  -- regola 6: il codice corto resta su una riga, se la tabella ci sta;
  -- altrimenti può andare a capo agli spazi e dopo le /.
  local somma_min = 0
  for i = 1, n do somma_min = somma_min + minw[i] end
  local codice_intero = somma_min <= disponibile
  if not codice_intero then minw = minw_rotto end

  for _, body in ipairs(t.bodies) do
    for _, row in ipairs(body.body) do
      for _, cell in ipairs(row.cells) do
        if codice_intero then
          cell.contents = cell.contents:walk{
            Code = function(c)
              if utf8.len(c.text) > CODICE_INTERO then return nil end
              local tex = pandoc.write(pandoc.Pandoc{pandoc.Plain{c}}, 'latex'):gsub('%s+$', '')
              return pandoc.RawInline('latex', '\\mbox{' .. tex .. '}')
            end
          }
        end
        -- regola 4: niente ultima riga con poche lettere; regola 5: niente trattini
        if cell.contents[1] and cell.contents[1].content then
          table.insert(cell.contents[1].content, 1,
            pandoc.RawInline('latex', '\\hyphenpenalty=10000 \\exhyphenpenalty=10000 \\rightskip=0pt plus 3em\\parfillskip=0pt plus 0.6\\linewidth\\relax '))
        end
      end
    end
  end
  local function somma(livello)
    local s = 0
    for i = 1, n do s = s + math.min(nat[i], math.max(livello, minw[i])) end
    return s
  end

  local w = {}
  if somma(math.huge) <= disponibile then
    for i = 1, n do w[i] = nat[i] end
  else
    -- livello d'acqua: le colonne più lunghe si fermano tutte alla stessa larghezza
    local basso, alto = 0, 0
    for i = 1, n do alto = math.max(alto, nat[i]) end
    for _ = 1, 60 do
      local m = (basso + alto) / 2
      if somma(m) > disponibile then alto = m else basso = m end
    end
    for i = 1, n do w[i] = math.min(nat[i], math.max(basso, minw[i])) end
  end

  -- regola 7: una colonna che andrebbe a capo per poco (meno di 14 caratteri)
  -- prende lo spazio che le manca dalla colonna più larga, se questa può cederlo.
  for i = 1, n do
    local manca = nat[i] - w[i]
    if manca > 0 and manca < 14 then
      local j, max = nil, 0
      for k = 1, n do
        if k ~= i and w[k] - manca >= minw[k] and w[k] < nat[k] and w[k] > max then
          j, max = k, w[k]
        end
      end
      if j then w[i] = w[i] + manca; w[j] = w[j] - manca end
    end
  end

  -- i filetti verticali e i margini interni alle estremità occupano circa 14 pt
  local riduzione = 1 - 14 / (LARGHEZZA_PT - 2 * n * TABCOLSEP_PT)
  for i = 1, n do
    t.colspecs[i] = {t.colspecs[i][1], riduzione * w[i] / disponibile}
  end
  return t
end

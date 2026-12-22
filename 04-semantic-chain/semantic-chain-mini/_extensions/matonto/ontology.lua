-- filters/ontology.lua —— 教学最小版（对应教材第 10 章）
-- 四步：读锚点 → 查索引 → 映射 → 输出 JSON-LD；保留 unmatched 一道闸门。
-- 完整 matonto 另有 CSV 解析、sameAs、三重闸门，本包不复制，详见正文。

local ROLE_BASE_TYPE = {
  theory = "DefinedTerm", person = "Person", tool = "SoftwareApplication",
  metric = "QuantitativeValue", dataset = "Dataset", article = "ScholarlyArticle",
}

local function esc(s)
  s = tostring(s or "")
  return s:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n')
end

local function get_index_name()
  local mv = quarto.metadata.get("mat-index")
  if mv then
    local s = pandoc.utils.stringify(mv)
    if s and s ~= "" then return s end
  end
  return "ontology-index.json"
end

local function load_index()
  local name = get_index_name()
  local dir = pandoc.path.directory(quarto.doc.input_file)
  local paths = {}
  if dir and dir ~= "" then paths[#paths + 1] = pandoc.path.join({ dir, name }) end
  paths[#paths + 1] = name
  for _, p in ipairs(paths) do
    local f = io.open(p, "r")
    if f then
      local txt = f:read("*a"); f:close()
      local ok, idx = pcall(quarto.json.decode, txt)
      if ok and idx and idx.entities then return idx end
    end
  end
  io.stderr:write("[ontology] 索引未找到或解析失败: " .. name .. "\n")
  return { baseURI = "https://example.org/thesis/", entities = {} }
end

local found, cites, seen, unmatched = {}, {}, {}, {}

local function collect(el)
  local dm = el.attributes["data-mat"]
  if dm and not seen[dm] then
    seen[dm] = true
    found[#found + 1] = { name = dm, role = el.attributes["data-mat-role"] or "theory" }
  end
  return el
end

local function collect_cites(el)
  local dc = el.attributes["data-cite"]
  if dc then cites[#cites + 1] = { name = dc, ctype = el.attributes["data-cite-type"] or "cites" } end
  return el
end

function Pandoc(doc)
  local idx = load_index()
  local baseURI = idx.baseURI or "https://example.org/thesis/"
  for i, b in ipairs(doc.blocks) do
    doc.blocks[i] = pandoc.walk_block(b, {
      Span = function(el) collect(el); collect_cites(el); return el end,
    })
  end

  local graph, uri_of = {}, {}
  for _, item in ipairs(found) do
    local e = idx.entities[item.name]
    if not e then
      unmatched[#unmatched + 1] = item.name
    else
      local uri = (e.uri and e.uri ~= "") and e.uri or (baseURI .. (e.id or item.name))
      local typ = ROLE_BASE_TYPE[item.role] or "DefinedTerm"
      uri_of[item.name] = uri
      graph[#graph + 1] = string.format(
        '    {"@type":["%s"],"@id":"%s","name":"%s","description":"%s","additionalType":"%s","x-matonto-role":"%s"}',
        typ, esc(uri), esc(e.label or item.name), esc(e.formula or ""),
        esc(e.category or ""), esc(item.role))
    end
  end

  for _, c in ipairs(cites) do
    local target = uri_of[c.name]
    if not target then
      local e = idx.entities[c.name]
      if e then target = (e.uri and e.uri ~= "") and e.uri or (baseURI .. (e.id or c.name)) end
    end
    if target then
      graph[#graph + 1] = string.format(
        '    {"@type":["cito:Citation"],"cito:hasCitationCharacterization":"cito:%s","cito:hasCitedEntity":{"@id":"%s"}}',
        esc(c.ctype), esc(target))
    else
      unmatched[#unmatched + 1] = c.name
    end
  end

  for _, n in ipairs(unmatched) do io.stderr:write("[ontology] unmatched: " .. n .. "\n") end

  local jsonld = '{\n  "@context": {"schema": "https://schema.org/", "cito": "http://purl.org/spar/cito/"},\n'
    .. '  "@graph": [\n' .. table.concat(graph, ",\n") .. '\n  ]\n}'
  doc.blocks[#doc.blocks + 1] = pandoc.RawBlock("html", '<script type="application/ld+json">\n' .. jsonld .. '\n</script>')
  return doc
end

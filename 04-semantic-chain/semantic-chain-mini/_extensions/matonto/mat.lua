-- shortcodes/mat.lua
-- 实体标注 shortcode：{{< mat "实体名" [role="类别"] >}}
-- 三层架构之「文档层」：提供作者友好的轻量语义标注语法
-- 职责仅限「标注」：生成带 data-mat / data-mat-role 属性的实体锚点 Span
-- 映射（查本体索引）与 JSON-LD 输出由 ontology.lua 在渲染时完成

local DEFAULT_ROLE = "theory"

return {
  ["mat"] = function(args, kwargs, meta)
    local name = pandoc.utils.stringify(args[1] or "")
    local role = pandoc.utils.stringify(kwargs["role"] or DEFAULT_ROLE)
    if role == "" then role = DEFAULT_ROLE end
    return pandoc.Span(
      { pandoc.Str(name) },
      pandoc.Attr("", { "mat-entity" }, {
        ["data-mat"] = name,
        ["data-mat-role"] = role,
      })
    )
  end
}

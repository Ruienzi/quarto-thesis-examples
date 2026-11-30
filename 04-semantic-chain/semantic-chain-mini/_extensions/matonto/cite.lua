-- shortcodes/cite.lua
-- 引文类型标注 shortcode：{{< cite "被引实体名" [type="supports"] >}}
-- 文档层 · 关系层：作者在写作当下声明引用动机（CiTO 引文类型）

return {
  ["cite"] = function(args, kwargs, meta)
    local name = pandoc.utils.stringify(args[1] or "")
    local ctype = pandoc.utils.stringify(kwargs["type"] or "cites")
    if ctype == "" then ctype = "cites" end
    return pandoc.Span(
      { pandoc.Str(name) },
      pandoc.Attr("", { "mat-cite" }, {
        ["data-cite"] = name,
        ["data-cite-type"] = ctype,
      })
    )
  end
}

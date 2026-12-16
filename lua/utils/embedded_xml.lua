local M = {}

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, {
    title = "FetchXML Formatter",
  })
end

-- Find the JavaScript/TypeScript template literal under the cursor.
local function find_template_string()
  local node = vim.treesitter.get_node({
    ignore_injections = true,
  })

  while node do
    if node:type() == "template_string" then
      return node
    end

    node = node:parent()
  end

  return nil
end

-- Extract the contents of the template literal.
local function get_template_content(bufnr, node)
  local start_row, start_col, end_row, end_col = node:range()

  local lines = vim.api.nvim_buf_get_text(bufnr, start_row, start_col, end_row, end_col, {})

  local text = table.concat(lines, "\n")

  -- Remove the opening and closing backticks.
  if not text:match("^`") or not text:match("`$") then
    return nil
  end

  return text:sub(2, -2),
    {
      start_row = start_row,
      start_col = start_col + 1,
      end_row = end_row,
      end_col = end_col - 1,
    }
end

-- Confirm that the string contains FetchXML.
local function is_fetchxml(content)
  return content:match("<fetch[%s>]") ~= nil and content:match("</fetch%s*>") ~= nil
end

-- Temporarily replace JavaScript interpolations with XML-safe placeholders.
local function protect_interpolations(_, _, content)
  local substitutions = {}
  local index = 0

  local protected = content:gsub("%${(.-)}", function(expression)
    index = index + 1

    local placeholder = string.format("__FETCHXML_EXPR_%d__", index)

    table.insert(substitutions, {
      placeholder = placeholder,
      original = "${" .. expression .. "}",
    })

    return placeholder
  end)

  return protected, substitutions
end

local function restore_interpolations(content, substitutions)
  for _, substitution in ipairs(substitutions) do
    content = content:gsub(substitution.placeholder, function()
      return substitution.original
    end)
  end

  return content
end

local function indent_xml(content, bufnr, range)
  local lines = vim.split(content, "\n", {
    plain = true,
  })

  if #lines <= 1 then
    return content
  end

  -- Get the TypeScript line containing the opening backtick.
  local source_line = vim.api.nvim_buf_get_lines(bufnr, range.start_row, range.start_row + 1, false)[1]

  -- Determine the indentation of the TypeScript statement.
  local base_indent = source_line:match("^(%s*)") or ""

  -- Add one indentation level for the XML block.
  local shiftwidth = vim.bo[bufnr].shiftwidth

  if shiftwidth == 0 then
    shiftwidth = vim.bo[bufnr].tabstop
  end

  local indent_unit = string.rep(" ", shiftwidth)
  local xml_indent = base_indent .. indent_unit

  -- Preserve the opening <fetch> on the assignment line.
  -- Indent subsequent XML lines relative to the statement.
  for i = 2, #lines do
    if lines[i]:match("%S") then
      lines[i] = xml_indent .. lines[i]
    end
  end

  return table.concat(lines, "\n")
end

local function format_xml(content)
  local result = vim
    .system({ "xmlformat", "-" }, {
      stdin = content,
      text = true,
    })
    :wait()

  if result.code ~= 0 then
    return nil, result.stderr or "XML formatting failed"
  end

  local output = vim.trim(result.stdout or "")

  if output == "" then
    return nil, "XML formatter returned empty output"
  end

  return output
end

function M.format()
  local bufnr = vim.api.nvim_get_current_buf()
  local filetype = vim.bo[bufnr].filetype

  if
    not vim.tbl_contains({
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
    }, filetype)
  then
    notify("FetchXML formatting is only supported in JavaScript/TypeScript files", vim.log.levels.WARN)
    return
  end

  local node = find_template_string()

  if not node then
    notify("Cursor is not inside a template literal", vim.log.levels.WARN)
    return
  end

  local content, range = get_template_content(bufnr, node)

  if not content then
    notify("Unable to extract template literal", vim.log.levels.ERROR)
    return
  end

  if not is_fetchxml(content) then
    notify("Template literal does not contain FetchXML", vim.log.levels.WARN)
    return
  end

  if vim.fn.executable("xmlformat") ~= 1 then
    notify("xmlformat executable was not found", vim.log.levels.ERROR)
    return
  end

  local protected, substitutions = protect_interpolations(bufnr, node, content)

  -- Verify that every interpolation was replaced.
  for _, substitution in ipairs(substitutions) do
    if protected:find(substitution.original, 1, true) then
      notify("Failed to protect interpolation: " .. substitution.original, vim.log.levels.ERROR)
      return
    end

    if not protected:find(substitution.placeholder, 1, true) then
      notify("Missing interpolation placeholder: " .. substitution.placeholder, vim.log.levels.ERROR)
      return
    end
  end

  local formatted, err = format_xml(protected)

  if formatted then
    formatted = restore_interpolations(formatted, substitutions)
    formatted = indent_xml(formatted, bufnr, range)
  end

  if not formatted then
    notify("XML formatting failed: " .. tostring(err), vim.log.levels.ERROR)
    return
  end

  local replacement = vim.split(formatted, "\n", {
    plain = true,
  })

  vim.api.nvim_buf_set_text(bufnr, range.start_row, range.start_col, range.end_row, range.end_col, replacement)

  if not formatted or vim.trim(formatted) == "" or not is_fetchxml(formatted) then
    notify("Formatter returned invalid FetchXML. Original content preserved.", vim.log.levels.ERROR)
    return
  end

  notify("FetchXML formatted successfully")
end

return M

local IDENTIFY_FORMAT = table.concat({
  "format=%m",
  "geometry=%wx%h",
  "depth=%z-bit",
  "colorspace=%[colorspace]",
  "resolution=%xx%y %U",
  "filesize=%b",
  "%[*]",
}, "\n")

---@param path string
---@return string
local function identify_target_for_path(path)
  if path:lower():match("%.pdf$") then
    return path .. "[0]"
  end
  return path
end

---@param path string
---@param lines string[]
local function open_metadata_float(path, lines)
  Snacks.win({
    title = " " .. vim.fn.fnamemodify(path, ":t") .. " ",
    text = lines,
    ft = "dosini",
    width = 0.7,
    height = 0.8,
    border = "rounded",
    fixbuf = true,
    wo = { wrap = false },
    bo = { modifiable = false },
    keys = { q = "close" },
  })
end

---@param buf integer
local function show_image_metadata(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  local command
  if vim.fn.executable("exiftool") == 1 then
    command = { "exiftool", "-G1", "-a", "-s", path }
  elseif vim.fn.executable("magick") == 1 then
    command =
      { "magick", "identify", "-format", IDENTIFY_FORMAT, identify_target_for_path(path) }
  else
    Snacks.notify.error("Image metadata requires ExifTool or ImageMagick")
    return
  end
  vim.system(command, { text = true }, function(result)
    vim.schedule(function()
      if result.code ~= 0 then
        Snacks.notify.error(command[1] .. " failed: " .. vim.trim(result.stderr or ""))
        return
      end
      open_metadata_float(
        path,
        vim.split(result.stdout or "", "\n", { trimempty = true })
      )
    end)
  end)
end

local M = {}

-- Only full-buffer previews own the entire Snacks image namespace.
-- Clear the loading text on first render and show hidden pages on return.
local previews_configured = false
local function configure_previews()
  if previews_configured then
    return
  end
  previews_configured = true
  local placement = Snacks.image.placement
  local new = placement.new
  placement.new = function(buf, src, opts)
    if opts and opts.auto_resize and vim.bo[buf].filetype == "image" then
      local before_update = opts.on_update_pre
      local max_height = opts.max_height
      local is_pdf = vim.api.nvim_buf_get_name(buf):lower():match("%.pdf$")
      local bottom_gap = is_pdf and 0 or 1
      local first_render = true
      opts.on_update_pre = function(preview)
        if first_render then
          vim.api.nvim_buf_clear_namespace(buf, placement.ns, 0, -1)
          first_render = false
        end
        -- getwininfo excludes the winbar. PDFs already have a white gutter.
        local wins = preview:wins()
        local height = max_height or math.huge
        for _, win in ipairs(wins) do
          height = math.min(height, vim.fn.getwininfo(win)[1].height - bottom_gap)
        end
        preview.opts.max_height = math.max(1, height)
        if preview.hidden and #wins > 0 then
          preview:show()
        end
        if before_update then
          before_update(preview)
        end
      end
    end
    return new(buf, src, opts)
  end
end

function M.register_autocmd()
  local group = vim.api.nvim_create_augroup("util.image_buffer", { clear = true })
  vim.api.nvim_create_autocmd("OptionSet", {
    pattern = "modified",
    group = group,
    callback = function(event)
      local bo = vim.bo[event.buf]
      if bo.filetype == "image" and bo.modified then
        bo.modified = false
      end
    end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "image",
    group = group,
    callback = function(event)
      configure_previews()
      vim.bo[event.buf].modified = false
      vim.keymap.set("n", "K", function()
        show_image_metadata(event.buf)
      end, { buf = event.buf, silent = true, desc = "Image metadata" })
    end,
  })
end

return M

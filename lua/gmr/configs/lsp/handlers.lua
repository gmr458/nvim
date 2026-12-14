local M = {}

--- @return number?, number?
local function active_window_size()
    local running_niri = vim.env.NIRI_SOCKET ~= nil
        or vim.env.XDG_CURRENT_DESKTOP == 'niri'
        or vim.env.DESKTOP_SESSION == 'niri'

    if running_niri then
        local result = vim.system(
            { 'niri', 'msg', '--json', 'focused-window' },
            { text = true }
        ):wait()

        if result.code == 0 and result.stdout ~= '' then
            local ok, window = pcall(vim.json.decode, result.stdout)
            if ok and window ~= nil and window ~= vim.NIL then
                local size = window.window_size
                if type(size) ~= 'table' then
                    local layout = window.layout
                    if type(layout) == 'table' then
                        size = layout.tile_size
                    end
                end
                if type(size) == 'table' then
                    return size[1], size[2]
                end
            end
        end
    end

    local desktop_session = vim.env.DESKTOP_SESSION
    local running_hyprland = desktop_session == 'hyprland'
        or desktop_session == 'hyprland-uwsm'

    if running_hyprland then
        local result = vim.system(
            { 'hyprctl', '-j', 'activewindow' },
            { text = true }
        )
            :wait()

        if result.code == 0 and result.stdout ~= '' then
            local ok, window = pcall(vim.json.decode, result.stdout)
            if
                ok
                and type(window) == 'table'
                and type(window.size) == 'table'
            then
                return window.size[1], window.size[2]
            end
        end
    end
end

--- @param err? lsp.ResponseError
--- @param result any|lsp.Location[]|lsp.LocationLink[]
--- @param context lsp.HandlerContext
function M.go_to_definition(err, result, context)
    local split_cmd = 'vsplit'
    local width, height = active_window_size()

    if width and height and height > width then
        split_cmd = 'split'
    end

    if result == nil or vim.tbl_isempty(result) then
        vim.lsp.log.info(context.method, 'No location found')
        return nil
    end

    local first_visible_line = vim.fn.line 'w0'
    local last_visible_line = vim.fn.line 'w$'

    local definition = result[1] or result

    local buf = vim.api.nvim_get_current_buf()
    local filename = vim.api.nvim_buf_get_name(buf)

    local uri = definition.uri or definition.targetUri

    if 'file://' .. filename ~= uri then
        vim.cmd(split_cmd)
    else
        local range = definition.range or definition.targetSelectionRange
        local line_definition = range.start.line

        if line_definition == 0 then
            line_definition = 1
        end

        if
            line_definition < first_visible_line
            or line_definition > last_visible_line
        then
            vim.cmd(split_cmd)
        end
    end

    if vim.islist(result) then
        vim.lsp.util.show_document(
            result[1],
            'utf-8',
            { focus = true, reuse_win = false }
        )

        if #result > 1 then
            vim.fn.setqflist(vim.lsp.util.locations_to_items(result, 'utf-8'))
            vim.api.nvim_command 'copen'
            vim.api.nvim_command 'wincmd p'
        end
    else
        vim.lsp.util.show_document(
            result,
            'utf-8',
            { focus = true, reuse_win = false }
        )
    end
end

return M

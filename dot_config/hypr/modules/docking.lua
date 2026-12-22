-- Docking for a laptop, independent of which monitors are plugged in.
--
-- Left external monitor: workspaces 1-5. Next screen: 6-10, a third one 11-15.
-- Undocked, 1-10 are on the laptop panel. The panel is off while docked with the
-- lid closed.
--
-- Hyprland cannot know which monitor stands on the left. If it guesses wrong,
-- SUPER + CTRL + S swaps them, and the order is remembered per set of monitors.
--
-- Usage, from a host file: require("modules/docking")("eDP-1", "1.25")

return function(panel, panel_scale)
    local state_dir = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")) .. "/hypr"
    local state_file = state_dir .. "/monitor-order" -- one setup per line, tab-separated, left to right
    local applied -- last layout set, so repeated events do not reconfigure monitors
    local rule_owner = {} -- port name -> description of the monitor its rule was made for

    local function read_lid()
        for _, name in ipairs({ "LID", "LID0" }) do
            local file = io.open("/proc/acpi/button/lid/" .. name .. "/state", "r")
            if file then
                local text = file:read("a")
                file:close()
                return text:find("closed") ~= nil
            end
        end
        return nil
    end
    local lid_closed = read_lid() or false

    local function setup_key(ids)
        local sorted = { table.unpack(ids) }
        table.sort(sorted)
        return table.concat(sorted, "\t")
    end

    local function read_orders()
        local orders = {}
        local file = io.open(state_file, "r")
        if not file then return orders end
        for line in file:lines() do
            local ids = {}
            for id in line:gmatch("[^\t]+") do ids[#ids + 1] = id end
            if #ids > 0 then orders[setup_key(ids)] = ids end
        end
        file:close()
        return orders
    end

    -- Highest refresh rate at the preferred (native) resolution. Hyprland falls
    -- back by itself if the cable or hub cannot carry it.
    local function fastest_mode(m)
        local modes = type(m.available_modes) == "table" and m.available_modes or {}
        local native
        for _, mode in ipairs(modes) do
            if mode.preferred then native = mode; break end
        end
        if not native then return "preferred" end
        local best = native
        for _, mode in ipairs(modes) do
            if mode.width == native.width and mode.height == native.height and mode.refresh_rate > best.refresh_rate then
                best = mode
            end
        end
        return string.format("%dx%d@%.3f", best.width, best.height, best.refresh_rate)
    end

    -- External monitors, left to right.
    local function externals()
        local list, count = {}, {}
        for _, m in ipairs(hl.get_monitors()) do
            if m.name ~= panel and m.name ~= "FALLBACK" and not m.is_mirror then
                local w, h = m.width / m.scale, m.height / m.scale
                if m.transform % 2 == 1 then w, h = h, w end
                count[m.description] = (count[m.description] or 0) + 1
                list[#list + 1] = {
                    id = m.description, description = m.description, name = m.name, x = m.x, scale = m.scale, mode = fastest_mode(m),
                    w = math.floor(w + 0.5), h = math.floor(h + 0.5),
                }
            end
        end
        -- Identical monitors without serials: tell them apart by port.
        for _, m in ipairs(list) do
            if m.id == "" or count[m.description] > 1 then m.id = m.id .. " " .. m.name end
        end
        table.sort(list, function(a, b)
            if a.x ~= b.x then return a.x < b.x end
            return a.name < b.name
        end)

        local ids = {}
        for i, m in ipairs(list) do ids[i] = m.id end
        local saved = read_orders()[setup_key(ids)]
        if saved then
            local rank = {}
            for i, id in ipairs(saved) do rank[id] = i end
            table.sort(list, function(a, b) return rank[a.id] < rank[b.id] end)
        end
        return list
    end

    -- Screens in workspace order: externals left to right, then the panel.
    local function screens()
        local names = {}
        for _, m in ipairs(externals()) do names[#names + 1] = m.name end
        if #names == 0 or not lid_closed then names[#names + 1] = panel end
        return names
    end

    -- Rules stay with the port. When another monitor takes over a port, drop the
    -- old scale and mode so its own can be measured. Returns true if any were.
    local function reset_stale_rules()
        local reset = false
        for _, m in ipairs(externals()) do
            local owner = rule_owner[m.name]
            if owner and owner ~= m.description then
                rule_owner[m.name] = nil
                hl.monitor({ output = m.name, mode = "preferred", position = "auto", scale = "auto" })
                applied = nil
                reset = true
            end
        end
        return reset
    end

    local function set_monitors()
        local list = externals()
        local specs, x = {}, 0
        local panel_position = "0x0"
        for _, m in ipairs(list) do
            specs[#specs + 1] = { output = m.name, mode = m.mode, position = x .. "x0", scale = tostring(m.scale) }
            -- Open on the desk, the panel sits below the rightmost monitor. The bar
            -- numbers screens by x, so the panel has to start right of that one's
            -- left edge.
            panel_position = (x + 1) .. "x" .. m.h
            x = x + m.w
        end
        if #list > 0 and lid_closed then
            specs[#specs + 1] = { output = panel, disabled = true }
        else
            specs[#specs + 1] = {
                output = panel, mode = "preferred", position = panel_position, scale = panel_scale, disabled = false,
            }
        end

        local key = ""
        for _, s in ipairs(specs) do
            key = key .. table.concat({ s.output, s.mode or "", s.position or "off", s.scale or "" }, " ") .. "\n"
        end
        if key == applied then return end
        for _, s in ipairs(specs) do hl.monitor(s) end
        for _, m in ipairs(list) do rule_owner[m.name] = m.description end

        local names = screens()
        for i = 1, 10 do
            hl.workspace_rule({ workspace = tostring(i), monitor = i <= 5 and names[1] or names[2] or names[1] })
        end
        for i = 11, 15 do
            hl.workspace_rule({ workspace = tostring(i), monitor = names[3] or names[2] or names[1] })
        end
        applied = key
    end

    -- Move workspaces that are already open, then make sure each screen shows
    -- one of its own.
    local function set_workspaces()
        local names = screens()
        local second = names[2] or names[1]
        local focused = hl.get_active_workspace()

        for _, ws in ipairs(hl.get_workspaces()) do
            if not ws.special and ws.id and ws.id >= 1 and ws.id <= 15 then
                local target = names[math.ceil(ws.id / 5)] or second
                if ws.monitor and ws.monitor.name ~= target and hl.get_monitor(target) then
                    hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(ws.id), monitor = target }))
                end
            end
        end

        if not names[2] then return end
        local changed = false
        for i = 1, math.min(#names, 3) do
            local first = (i - 1) * 5 + 1
            local last = i == #names and 15 or first + 4 -- the last screen also holds the rest
            local active = hl.get_active_workspace(names[i])
            if active and active.id and (active.id < first or active.id > last) then
                local show = first
                for id = first + 4, first, -1 do
                    local ws = hl.get_workspace(tostring(id))
                    if ws and ws.windows > 0 then show = id end
                end
                hl.dispatch(hl.dsp.focus({ workspace = show }))
                changed = true
            end
        end
        if changed and focused and focused.id and focused.id >= 1 and focused.id <= 15 then
            hl.dispatch(hl.dsp.focus({ workspace = focused.id }))
        end
    end

    -- Monitors arrive one at a time and settle after a moment, so wait for quiet.
    -- Timers crash Hyprland before its event loop exists, which is the case while
    -- the config first loads. Known monitors mean this is a reload instead.
    local running = #hl.get_monitors() > 0
    local generation = 0
    local update
    function update()
        if not running then return end
        generation = generation + 1
        local mine = generation
        hl.timer(function()
            if mine ~= generation then return end
            local lid = read_lid()
            if lid ~= nil then lid_closed = lid end
            if reset_stale_rules() then return update() end
            set_monitors()
            hl.timer(function()
                if mine == generation then set_workspaces() end
            end, { timeout = 700, type = "oneshot" })
        end, { timeout = 500, type = "oneshot" })
    end

    local function swap()
        local list = externals()
        if #list < 2 then return end
        local ids = {}
        for i = 2, #list do ids[#ids + 1] = list[i].id end
        ids[#ids + 1] = list[1].id

        local orders = read_orders()
        orders[setup_key(ids)] = ids
        os.execute("mkdir -p '" .. state_dir .. "'")
        local file = io.open(state_file, "w")
        if not file then return end
        for _, order in pairs(orders) do file:write(table.concat(order, "\t"), "\n") end
        file:close()
        update()
    end

    set_monitors()
    update()

    hl.on("hyprland.start", function() running = true; update() end)
    hl.on("monitor.added", update)
    hl.on("monitor.removed", update)
    hl.bind("switch:on:Lid Switch", function() lid_closed = true; update() end, { locked = true })
    hl.bind("switch:off:Lid Switch", function() lid_closed = false; update() end, { locked = true })
    hl.bind("SUPER + CTRL + S", swap)
    -- 11-15, the panel's own workspaces when it is open beside two monitors.
    for i = 1, 5 do
        hl.bind("SUPER + CTRL + " .. i, hl.dsp.focus({ workspace = 10 + i }))
        hl.bind("SUPER + CTRL + SHIFT + " .. i, hl.dsp.window.move({ workspace = 10 + i }))
    end
end

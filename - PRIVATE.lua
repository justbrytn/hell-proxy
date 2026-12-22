-- ============================================================================
-- PROXY TEAM HELL | STRUCTURE INDEX (TOC)
-- ============================================================================
-- 01. CONSTANTS, KEYCODES & MODFLY SYNC
-- 02. UI STATE & INPUT DETECTOR
-- 03. CUSTOM HOTKEY LIBRARY
-- 04. GLOBAL STATE (RUNTIME SETTINGS)
-- 05. DEVELOPER GATE & GITHUB CLOUD SYNC
-- 06. UTILITY & ENCRYPTION HELPERS
-- 07. DIALOG THEME ENGINE & CUSTOM DIALOGS
-- 08. CONFIG MANAGER (Serialization, Save & Load)
-- 09. FEATURE MODULES (Fast Drop, Shadow Farm, Activity Hub)
-- 10. CHAT COMMANDS & CONTROLLERS
-- 11. IMGUI GRAPHICAL USER INTERFACE
-- 12. HOOK: ONSENDPACKET
-- 13. HOOK: ONVARIANT (Packet & Dialog Interceptor)
-- 14. AUTHENTICATION & SECURITY (Whitelist & Telemetry)
-- 15. INITIALIZATION & BACKGROUND THREADS
-- ============================================================================

math.randomseed(os.time())

--#region 01. CONSTANTS, KEYCODES & MODFLY SYNC (TeamHELL)
-- ============================================================================
-- 01. CONSTANTS, KEYCODES & MODFLY SYNC =======================================
-- ============================================================================
-- Two-Way Modfly Sync Helpers (Bothax & SecProxy)
UI = UI or {}
UI.GetBothaxModfly = function()
    if type(GetValue) == "function" then
        local ok, val = pcall(GetValue, "[C] Modfly")
        if ok and val ~= nil then
            return (val == true or val == 1)
        end
    end
    if UI and UI.Modfly ~= nil then
        return (UI.Modfly == true)
    end
    if state and state.modfly ~= nil then
        return (state.modfly == true)
    end
    return false
end

UI.SetBothaxModfly = function(val)
    local target = (val == true or val == 1)
    if UI then UI.Modfly = target end
    if state then state.modfly = target end
    if type(ChangeValue) == "function" then
        pcall(ChangeValue, "[C] Modfly", target)
    end
    return target
end

local KeyCodes = {
    Lbutton = 1,
    Rbutton = 2,
    Xbutton1 = 5,
    Xbutton2 = 6,
    Cancel = 3,
    Mbutton = 4,
    Back = 8,
    Tab = 9,
    Clear = 12,
    Return = 13,
    Shift = 16,
    Control = 17,
    Menu = 18,
    Pause = 19,
    Capital = 20,
    Escape = 27,
    Space = 32,
    Prior = 33,
    Next = 34,
    End = 35,
    Home = 36,
    Left = 37,
    Up = 38,
    Right = 39,
    Down = 40,
    Select = 41,
    Print = 42,
    Execute = 43,
    Snapshot = 44,
    Insert = 45,
    Delete = 46,
    Help = 47,
    Num0 = 48,
    Num1 = 49,
    Num2 = 50,
    Num3 = 51,
    Num4 = 52,
    Num5 = 53,
    Num6 = 54,
    Num7 = 55,
    Num8 = 56,
    Num9 = 57,
    A = 65,
    B = 66,
    C = 67,
    D = 68,
    E = 69,
    F = 70,
    G = 71,
    H = 72,
    I = 73,
    J = 74,
    K = 75,
    L = 76,
    M = 77,
    N = 78,
    O = 79,
    P = 80,
    Q = 81,
    R = 82,
    S = 83,
    T = 84,
    U = 85,
    V = 86,
    W = 87,
    X = 88,
    Y = 89,
    Z = 90,
    Lwin = 91,
    Rwin = 92,
    Apps = 93,
    Numpad0 = 96,
    Numpad1 = 97,
    Numpad2 = 98,
    Numpad3 = 99,
    Numpad4 = 100,
    Numpad5 = 101,
    Numpad6 = 102,
    Numpad7 = 103,
    Numpad8 = 104,
    Numpad9 = 105,
    Multiply = 106,
    Add = 107,
    Separator = 108,
    Subtract = 109,
    Decimal = 110,
    Divide = 111,
    F1 = 112,
    F2 = 113,
    F3 = 114,
    F4 = 115,
    F5 = 116,
    F6 = 117,
    F7 = 118,
    F8 = 119,
    F9 = 120,
    F10 = 121,
    F11 = 122,
    F12 = 123,
    F13 = 124,
    F15 = 126,
    F16 = 127,
    F17 = 128,
    F18 = 129,
    F19 = 130,
    F20 = 131,
    F21 = 132,
    F22 = 133,
    F23 = 134,
    F24 = 135,
    Numlock = 144,
    Scroll = 145,
    Lshift = 160,
    Lcontrol = 162,
    Lmenu = 164,
    Rshift = 161,
    Rcontrol = 163,
    Rmenu = 165,
    Backslash = 220
}

local is_left_alt_down = false
local is_shift_down = false
local is_delete_down = false
local is_f1_down = false
local is_spam_key_down = false

--#endregion
--#region 02. UI STATE & INPUT DETECTOR
-- ============================================================================
-- 02. UI STATE & INPUT DETECTOR ==============================================
-- ============================================================================
do
    local defaultUI = {
        ShowImGui = false,
        ShowDevicePopup = true,  -- Muncul tiap run: pilih HP/Laptop dulu sebelum ImGui terbuka
        CurrentTab = "Welcome",
        NewBlacklistUID = 0,
        ErrorSpamGuard = 0,
        WithdrawBGLCount = "",
        DepositBGLCount = "",
        UWSCount = "1",
        BankWarningMsg = "",
        RainbowSkin = false,
        BlinkSkin = false,
        CalcNum1 = 0,
        CalcNum2 = 0,
        CalcResult = nil,
        CalcInput = "",
        CalcLastExpr = nil,
        CalcLogs = {},
        LogActiveSubTab = "Spins",
        CustomAliasInput = {
            wl = "dw",
            dl = "dd",
            bgl = "db",
            bglk = "di",
            disable_orig = false
        },
        Modfly = (UI and type(UI.GetBothaxModfly) == "function" and UI.GetBothaxModfly() == true) or false,
    }
    UI = UI or {}
    for k, v in pairs(defaultUI) do
        if UI[k] == nil then
            UI[k] = v
        end
    end
    UI.ShowDevicePopup = true  -- selalu reset tiap rerun sc, wajib pilih device dulu
    UI._devicePopupInit = false
    UI._devicePopupClamp = nil
end

UI.SaveConfig = UI.SaveConfig or function(...)
    if save_config then return save_config(...) end
    return false
end

local function InputDetector(key, state_or_down)
    local k = tonumber(key)
    if k == KeyCodes.Lmenu or k == 164 then
        if state_or_down == true or state_or_down == 1 or state_or_down == "down" then
            is_left_alt_down = true
        elseif state_or_down == false or state_or_down == 0 or state_or_down == "up" then
            is_left_alt_down = false
        end
    elseif k == KeyCodes.Shift or k == KeyCodes.Lshift or k == KeyCodes.Rshift or k == 16 or k == 160 or k == 161 then
        if state_or_down == true or state_or_down == 1 or state_or_down == "down" then
            is_shift_down = true
        elseif state_or_down == false or state_or_down == 0 or state_or_down == "up" then
            is_shift_down = false
        end
    elseif k == KeyCodes.F1 or k == 112 then
        if state_or_down == true or state_or_down == 1 or state_or_down == "down" then
            if not is_f1_down then
                is_f1_down = true
                UI.ShowImGui = not UI.ShowImGui
            end
        elseif state_or_down == false or state_or_down == 0 or state_or_down == "up" then
            is_f1_down = false
        end
    elseif k == KeyCodes.Delete or k == 46 then
        if (state_or_down == true or state_or_down == 1 or state_or_down == "down") and (state.apt_toggle_mode ~= false) then
            if not is_delete_down then
                is_delete_down = true
                if chatCommands and chatCommands.apt then
                    chatCommands.apt()
                else
                    state.apt = not state.apt
                    local status = state.apt and "`2ON" or "`4OFF"
                    TextOverlay("`w[Auto Pull] `wis now " .. status)
                    save_config()
                end
            end
        elseif state_or_down == false or state_or_down == 0 or state_or_down == "up" then
            is_delete_down = false
        end
    elseif k == (tonumber(state and state.hotkey_toggle_spam) or 220) then
        if state_or_down == true or state_or_down == 1 or state_or_down == "down" then
            if not is_spam_key_down then
                is_spam_key_down = true
                if toggle_spammer then
                    toggle_spammer()
                end
            end
        elseif state_or_down == false or state_or_down == 0 or state_or_down == "up" then
            is_spam_key_down = false
        end
    end
end

local function is_left_alt_held()
    local s = tonumber(GetAsyncKeyState(KeyCodes.Lmenu or 164)) or 0
    local is_down = (s < 0 or s >= 32768)
    if is_down then
        is_left_alt_down = true
    elseif is_left_alt_down then
        -- Sync if key is no longer physically pressed
        local s_gen = tonumber(GetAsyncKeyState(18)) or 0
        if not (s_gen < 0 or s_gen >= 32768) then
            is_left_alt_down = false
        end
    end
    return is_down or is_left_alt_down
end

local function is_alt_held()
    local s1 = tonumber(GetAsyncKeyState(18)) or 0   -- VK_MENU (Alt)
    local s2 = tonumber(GetAsyncKeyState(164)) or 0  -- VK_LMENU (Left Alt)
    local s3 = tonumber(GetAsyncKeyState(165)) or 0  -- VK_RMENU (Right Alt)
    local is_down = (s1 < 0 or s1 >= 32768) or (s2 < 0 or s2 >= 32768) or (s3 < 0 or s3 >= 32768)
    if is_down then
        is_left_alt_down = true
    else
        is_left_alt_down = false
    end
    return is_down
end

--#endregion
--#region 03. CUSTOM HOTKEY LIBRARY
-- ============================================================================
-- 03. CUSTOM HOTKEY LIBRARY ==================================================
-- ============================================================================
local HOTKEY_LIST = {
    { name = "F1", vk = 112 },
    { name = "F2", vk = 113 },
    { name = "F3", vk = 114 },
    { name = "F4", vk = 115 },
    { name = "F5", vk = 116 },
    { name = "F6", vk = 117 },
    { name = "F7", vk = 118 },
    { name = "F8", vk = 119 },
    { name = "F9", vk = 120 },
    { name = "F10", vk = 121 },
    { name = "F11", vk = 122 },
    { name = "F12", vk = 123 },
    { name = "Left Alt", vk = 164 },
    { name = "Left Ctrl", vk = 162 },
    { name = "Left Shift", vk = 160 },
    { name = "CapsLock", vk = 20 },
    { name = "Spacebar", vk = 32 },
    { name = "Delete", vk = 46 },
    { name = "Insert", vk = 45 },
    { name = "End", vk = 35 },
    { name = "Home", vk = 36 },
    { name = "Page Down", vk = 34 },
    { name = "Tilde (~)", vk = 192 },
    { name = "Key C", vk = 67 },
    { name = "Key F", vk = 70 },
    { name = "Key V", vk = 86 },
    { name = "Key X", vk = 88 },
    { name = "Key Z", vk = 90 },
    { name = "Backslash (\\)", vk = 220 },
    { name = "Mouse 4 (X1)", vk = 5 },
    { name = "Mouse 5 (X2)", vk = 6 },
}

local function get_hotkey_name_by_vk(vk_code)
    for _, item in ipairs(HOTKEY_LIST) do
        if item.vk == vk_code then
            return item.name
        end
    end
    return "VK_" .. tostring(vk_code)
end

local function is_shift_held()
    if is_shift_down then return true end
    local s1 = tonumber(GetAsyncKeyState(16)) or 0
    local s2 = tonumber(GetAsyncKeyState(160)) or 0
    local s3 = tonumber(GetAsyncKeyState(161)) or 0
    return (s1 < 0 or s1 >= 32768) or (s2 < 0 or s2 >= 32768) or (s3 < 0 or s3 >= 32768)
end

local function is_rmb_held()
    local s = tonumber(GetAsyncKeyState(2)) or 0
    return (s < 0 or s >= 32768)
end

local function is_custom_key_held(vk_code)
    if not vk_code then return false end
    if not GetAsyncKeyState then return false end
    -- Penanganan khusus tombol modifier
    if vk_code == 164 or vk_code == 18 then -- Alt
        return is_alt_held()
    elseif vk_code == 160 or vk_code == 16 then -- Shift
        return is_shift_held()
    elseif vk_code == 162 or vk_code == 17 then -- Ctrl
        local s1 = tonumber(GetAsyncKeyState(17)) or 0
        local s2 = tonumber(GetAsyncKeyState(162)) or 0
        local s3 = tonumber(GetAsyncKeyState(163)) or 0
        return (s1 < 0 or s1 >= 32768) or (s2 < 0 or s2 >= 32768) or (s3 < 0 or s3 >= 32768)
    end
    local s = tonumber(GetAsyncKeyState(vk_code)) or 0
    return (s < 0 or s >= 32768)
end

--#endregion
--#region 04. GLOBAL STATE (RUNTIME SETTINGS)
-- ============================================================================
-- 04. GLOBAL STATE (RUNTIME SETTINGS) =========================================
-- ============================================================================
local state = {
    modfly = (UI.GetBothaxModfly() == true),
    encrypted_talk = false,
    encrypted_talk_key = "TEAM_HELL_2026_EXCLUSIVE",
    bank_bgl = 0,
    ui_bg_alpha = 0.80,
    ui_scale = nil, -- override manual skala UI (0.8 - 2.5); Android otomatis 1.6
    lock_ui_pos = true, -- Kunci posisi jendela ImGui agar tetap/fixed position (default ON agar anti-crash)
    ui_autofit_buttons = true, -- Otomatis sesuaikan ukuran button agar huruf tidak kepotong di HP/PC
    ui_preset_pos = "left", -- Preset posisi: "left", "center", "right"
    hotkey_toggle_ui = 112, -- F1
    hotkey_toggle_spam = 220, -- Backslash (\)
    hotkey_consume_champ = 122, -- F11
    consume_champ_hotkey = false, -- Toggle ON/OFF via /cmp atau ImGui
    hotkey_hold_apt = 164,   -- Left Alt
    hotkey_toggle_apt = 46,  -- Delete
    hotkey_fast_kick = 164,  -- Left Alt (+ Click)
    hotkey_fast_tp = 160,    -- Left Shift (+ Click)
    hotkey_remote_loot = 162, -- Left Ctrl (+ Click)
    hotkey_check_modal = 70, -- Key F (+ Click Body)
    hotkey_apt_blacklist = 164, -- Left Alt (+ Click Body)
    hold_f_check_modal = true,
    alt_click_blacklist = true,
    lang = "en", -- "en" (English) | "id" (Bahasa Indonesia)
    apt_instant_mode = true, -- Auto Pull Instant Zero Delay Mode
    wrench_primary = "pull",
    wrench_sec_enabled = true,
    wrench_sec_action = "kick",
    wrench_use_mouse = false,
    pull = false,
    kick = false,
    ban = false,
    cbgl = false,
    buybgl_gems = false,      -- Beli BGL via Gems (Telephone): klik = langsung beli 1 BGL
    buydl_gems = false,       -- Beli DL via Gems (Telephone): klik = langsung beli 1 DL (220k gems)
    gems_balance = 0,         -- Cache jumlah gems terakhir (diupdate dari OnSetBux / dialog)
    tax_credits = 0,          -- Cache Tax Credits (diupdate dari dialog / OnConsoleMessage)
    sdbb = true,
    buycemp = false,
    buycemp2 = false,
    buychamp = false,
    tepe = false,
    allgames = false,
    reme = false,
    qeme = false,
    leme = false,
    sleme = false,
    lewa6 = false,
    lewa7 = false,
    lemeagus = false,
    lemeagus3 = false,
    tpdisplay = true,
    show_ping_name = false,
    clothes_sets = { [1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {} },
    clothes_delay = 100,
    current_clothes = {},
    show_spin_name = false,
    last_spin_num = nil,
    last_spin_color = nil,
    shortspin = true,
    spin_position = "left",
    multiplier_tag_enabled = true,
    multiplier_tag_text = "`4HOKI DOANG!",
    multiplier_tag_emote = "(troll)",
    wrench_touch_pull = false,
    spam_active = false,
    spam_rainbow = false,
    spam_rline = false,
    spam_text1 = "",
    spam_text2 = "",
    spam_text3 = "",
    spam_text4 = "",
    use_text1 = false,
    use_text2 = false,
    use_text3 = false,
    use_text4 = false,
    delay1 = 5000,
    delay2 = 5000,
    delay3 = 5000,
    delay4 = 5000,
    custom_drop_aliases = "",
    disabled_commands = {},
    originX = 0,
    originY = 0,
    fast_drop = false,
    fast_drop_on_click = false,
    emoji_Talk = false,
    showmodal = false,
    showbal = false,
    showbal_use_chat = false,
    derop_dialog = {},
    kolek_dialog = {},
    faker_dialog = {},
    spins_dialog = {},
    pull_dialog  = {},   -- Pull Logs (HELL APT + Non-Proxy GT Pull)
    calc_Num_1 = 0,
    calc_Num_2 = 0,
    lastTelephoneNum = nil,
    lastTelephoneX = nil,
    lastTelephoneY = nil,
    lastTelephoneDialog = false,
    skin_blink = false,
    skin_rainbow = false,
    skinfx_mode = "rainbow",
    skinfx_delay = 100,
    skinfx_hue_step = 2,
    skinfx_brightness = 1.0,
    rs = 255,
    gs = 255,
    bs = 255,
    BD_red = 255,
    BD_green = 255,
    BD_blue = 255,
    BD_transparan = 255,
    BG_red = 0,
    BG_green = 0,
    BG_blue = 0,
    BG_transparan = 200,
    dialog_theme = "default", -- Tema warna dialog: "default","random","green","yellow","cyan","purple","pink","orange","red","dark"
    blockspam = true,
    spammer_netids = {},
    autoradio = true,
    blocksb = true,
    block_events = true,  -- Default ON: sembunyikan / blokir icon Event Button & Quest Tracker di HUD kiri
    anti_wrench = true,   -- Anti-Wrench 10 blok (Adventure, ForceField, VIP, Dgate, TV, Canva, Sign, Neon, Lantern, Airvent) + dialog adventurebegins_edit
    sb_text = "",
    sb_delay_sec = 180,
    sb_target = 0,
    sb_world = "",
    sb_webhook = "",
    sb_webhook_thread_id = "",
    auto_compress_bgl = false,
    auto_break_black = false,
    auto_break_threshold = 20,
    auto_convert_dl_bgl = false,
    itemdb_custom_base = 16604,
    antilag = false,
    pull_msg = "",
    kick_msg = "",
    respawn_msg = "`4TIDAK `2MAIN `cDULU `9:v`4!!",
    watermark = true,
    watermark_name = "HELL",
    watermark_color = "4",
    wm_emote_enabled = false,
    wm_emote_mode = "fixed",
    wm_selected_emotes = {},
    enable_text_color = false,
    text_color_idx = 3,
    text_color_mode = "single", -- "single" | "rainbow" | "smooth" | "custom"
    text_color_custom = "`4,`o,`9,`2",
    text_color_smooth_span = 2,
    text_color_smooth_speed = 1,
    apt = false,
    apt_toggle_mode = true,
    apt_social_toggle = true,
    apt_hold_mode = false, -- [DEVELOPER ONLY] Harus diaktifkan manual dari ImGui oleh Developer
    apt_min_modal = 0,
    apt_positions = {
        [1] = nil,
        [2] = nil,
        [3] = nil,
        [4] = nil,
        [5] = nil,
        [6] = nil,
    },
    apt_setting_slot = nil,
    apt_blacklist = {},
    apt_blacklist_names = {}, -- Cache nama player untuk tiap UID blacklist
    apt_whitelist = {}, -- [DEVELOPER MENU] UID yang diberi akses Auto Pull oleh owner
    apt_whitelist_names = {}, -- Cache nama untuk tiap UID whitelist
    ghost = false,
}

local pending_modal_pull = {}
local apt_pull_cooldown = {}

--#endregion
--#region 05. DEVELOPER GATE & GITHUB CLOUD SYNC
-- ============================================================================
-- 05. DEVELOPER GATE & GITHUB CLOUD SYNC =====================================
-- UID 366859 = OWNER (Bryan/SEC) - bisa akses Developer Menu
-- UID 974496 = SEC ALT (hard-coded)
-- DevGate.whitelist = UID dari GitHub devs (remote sync real-time)
-- apt_whitelist = UID lokal tambahan yang di-grant oleh Owner
-- ============================================================================
DevGate = DevGate or {}
DevGate.url = "https://raw.githubusercontent.com/justbrytn/hell-proxy/refs/heads/main/devs"
DevGate.users_url = "https://raw.githubusercontent.com/justbrytn/hell-proxy/refs/heads/main/whitelist.txt"
DevGate.uids = DevGate.uids or {
    [366859] = true,
    [974496] = true,
}
DevGate.whitelist = DevGate.whitelist or {}
DevGate.sync_time = DevGate.sync_time or 0
DevGate.sync_status = DevGate.sync_status or "Not synced yet"

DevGate.users_whitelist = DevGate.users_whitelist or {}
DevGate.users_order = DevGate.users_order or {}
DevGate.users_sync_time = DevGate.users_sync_time or 0
DevGate.users_sync_status = DevGate.users_sync_status or "Not synced yet"

-- Fungsi sinkronisasi UID developer dari GitHub devs
function DevGate.sync()
    local raw_url = DevGate.url or "https://raw.githubusercontent.com/justbrytn/hell-proxy/refs/heads/main/devs"
    DevGate.url = raw_url
    local url = raw_url .. "?t=" .. os.time()
    local success, response = pcall(MakeRequest, url, "GET")
    if not success then
        DevGate.sync_status = "Error: " .. tostring(response)
        return false
    end
    if not response then
        DevGate.sync_status = "Failed: No Response"
        return false
    end

    local text = response
    if type(response) == "table" then
        text = response.body or response.content or ""
    end
    if type(text) ~= "string" or text == "" then
        DevGate.sync_status = "Empty response from GitHub"
        return false
    end

    local new_whitelist = {}
    local order_list = {}
    local seen = {}
    -- Posisi 1 & 2 wajib fixed: Owner (366859) dan SEC ALT (974496)
    order_list[1] = 366859
    seen[366859] = true
    order_list[2] = 974496
    seen[974496] = true
    new_whitelist[366859] = true
    new_whitelist[974496] = true

    for line in text:gmatch("[^\r\n]+") do
        local cleanLine = line:match("^%s*(.-)%s*$")
        local uid = tonumber(cleanLine)
        if uid and uid > 0 then
            new_whitelist[uid] = true
            if not seen[uid] then
                seen[uid] = true
                order_list[#order_list + 1] = uid
            end
        end
    end

    DevGate.whitelist = new_whitelist
    DevGate.whitelist_order = order_list
    DevGate.sync_time = os.time()
    DevGate.sync_status = "Synced (" .. #order_list .. " devs)"
    return true
end

-- Fungsi sinkronisasi UID pembeli / user proxy dari GitHub whitelist.txt
function DevGate.sync_users()
    local raw_url = DevGate.users_url or "https://raw.githubusercontent.com/justbrytn/hell-proxy/refs/heads/main/whitelist.txt"
    local url = raw_url .. "?t=" .. os.time()
    local success, response = pcall(MakeRequest, url, "GET")
    if not success then
        DevGate.users_sync_status = "Error: " .. tostring(response)
        return false
    end
    if not response then
        DevGate.users_sync_status = "Failed: No Response"
        return false
    end

    local text = response
    if type(response) == "table" then
        text = response.body or response.content or ""
    end
    if type(text) ~= "string" or text == "" then
        DevGate.users_sync_status = "Empty response from GitHub"
        return false
    end

    local new_whitelist = {}
    local order_list = {}
    local seen = {}

    for line in text:gmatch("[^\r\n]+") do
        local cleanLine = line:match("^%s*(.-)%s*$")
        local uid = tonumber(cleanLine:match("^(%d+)"))
        if uid and uid > 0 then
            new_whitelist[uid] = true
            if not seen[uid] then
                seen[uid] = true
                order_list[#order_list + 1] = uid
            end
        end
    end

    DevGate.users_whitelist = new_whitelist
    DevGate.users_order = order_list
    DevGate.users_sync_time = os.time()
    DevGate.users_sync_status = "Synced (" .. #order_list .. " users)"
    return true
end

-- Thread background untuk auto-refresh GitHub devs & users setiap 60 detik
function DevGate.start_sync_thread()
    RunThread(function()
        DevGate.sync()
        DevGate.sync_users()
        while true do
            Sleep(60000)
            DevGate.sync()
            DevGate.sync_users()
        end
    end)
end

-- Owner: hanya UID 366859 yang bisa akses Developer Menu
function is_owner()
    local ok, lp = pcall(GetLocal)
    if not ok or not lp then return false end
    return tonumber(lp.userid or lp.netID or 0) == 366859
end

-- Developer: hard-coded DEVELOPER_UIDS + GitHub devs whitelist + whitelist lokal
function is_developer()
    local ok, lp = pcall(GetLocal)
    if not ok or not lp then return false end
    local uid = tonumber(lp.userid or lp.netID or 0)
    if DevGate.uids[uid] == true then return true end
    if DevGate.whitelist and DevGate.whitelist[uid] == true then return true end
    if state.apt_whitelist and state.apt_whitelist[uid] == true then return true end
    return false
end

local EMOJI_VALUES = {
    "(agree)", "(alien)", "(bheart)", "(build)", "(bunny)", "(cactus)", "(cake)",
    "(clap)", "(cool)", "(cry)", "(dance)", "(evil)", "(eyes)", "(fireworks)",
    "(football)", "(gems)", "(ghost)", "(gift)", "(grin)", "(grow)", "(gtoken)",
    "(halo)", "(heart)", "(heartarrow)", "(ill)", "(kiss)", "(lol)", "(love)",
    "(lucky)", "(mad)", "(megaphone)", "(moyai)", "(music)", "(no)", "(nuke)",
    "(oops)", "(party)", "(peace)", "(pine)", "(pizza)", "(plead)", "(punch)",
    "(see-no-evil)", "(shamrock)", "(shy)", "(sigh)", "(sleep)", "(smile)", "(song)",
    "(terror)", "(tongue)", "(troll)", "(turkey)", "(vend)", "(weary)", "(wink)",
    "(wl)", "(wow)", "(yes)"
}

local wm_emote_rotation_index = 1

local function get_current_watermark_emote(increment)
    if not state.wm_emote_enabled then return "" end
    if state.wm_emote_mode == "random" then
        return EMOJI_VALUES[math.random(#EMOJI_VALUES)] or ""
    end
    local list = state.wm_selected_emotes or {}
    if #list == 0 then
        return ""
    elseif #list == 1 then
        return list[1]
    else
        local em = list[wm_emote_rotation_index] or list[1]
        if increment then
            wm_emote_rotation_index = (wm_emote_rotation_index % #list) + 1
        end
        return em
    end
end

local suppress_telephone_dialog_until = 0
local suppress_infobox_dialog_until = 0
local suppress_princess_dialog_until = 0
local find_nearest_telephone = nil
local last_princess_x = nil
local last_princess_y = nil

-- Storage Box Xtreme Take Everything State & Helper
local storage_box_state = {
    active_withdraw = false,
    last_x = 0,
    last_y = 0,
    item_queue = {},
    current_item = nil
}

local function show_storage_talk_bubble(msg)
    local lp = GetSafeLocal and GetSafeLocal() or (GetLocal and GetLocal())
    local netID = lp and (lp.netID or lp.netid) or 0
    if netID and netID > 0 then
        pcall(SendVariantList, { [0] = "OnTalkBubble", [1] = netID, [2] = msg, [3] = 0, [4] = 0 })
    end
end

local colorNameMap = {
    red = "4", merah = "4",
    green = "2", hijau = "2",
    blue = "b", biru = "b",
    cyan = "c", aqua = "c",
    yellow = "e", kuning = "e",
    pink = "p",
    white = "w", putih = "w",
    black = "0", hitam = "0",
    purple = "q", ungu = "q",
    orange = "o", oranye = "o",
    rainbow = "^", pelangi = "^",
    gold = "6", emas = "6",
    darkblue = "1", lightblue = "9",
}

local function resolveColorCode(col)
    if not col or col == "" then return "4" end
    local c = tostring(col):lower():gsub("^%s+", ""):gsub("%s+$", ""):gsub("^`+", "")
    if colorNameMap[c] then
        return colorNameMap[c]
    end
    if #c > 0 then
        return c:sub(1, 2):gsub("`", "")
    end
    return "4"
end

helpers = {}
helpers.GT_EMOTES = {
    ["(smile)"] = "\196\128", ["(wl)"] = "\196\129", ["(yes)"] = "\196\130", ["(no)"] = "\196\131",
    ["(love)"] = "\196\132", ["(oops)"] = "\196\133", ["(shy)"] = "\196\134", ["(wink)"] = "\196\135",
    ["(tongue)"] = "\196\136", ["(agree)"] = "\196\137", ["(sleep)"] = "\196\138", ["(punch)"] = "\196\139",
    ["(music)"] = "\196\140", ["(build)"] = "\196\141", ["(megaphone)"] = "\196\142", ["(sigh)"] = "\196\143",
    ["(mad)"] = "\196\144", ["(wow)"] = "\196\145", ["(dance)"] = "\196\146", ["(see-no-evil)"] = "\196\147",
    ["(bheart)"] = "\196\148", ["(heart)"] = "\196\149", ["(grow)"] = "\196\150", ["(gems)"] = "\196\151",
    ["(kiss)"] = "\196\152", ["(gtoken)"] = "\196\153", ["(lol)"] = "\196\154", ["(bunny)"] = "\196\155",
    ["(cool)"] = "\196\156", ["(cry)"] = "\196\157", ["(vend)"] = "\196\158", ["(cactus)"] = "\196\159",
    ["(troll)"] = "\196\160", ["(terror)"] = "\196\161", ["(evil)"] = "\196\162", ["(peace)"] = "\196\163",
    ["(pine)"] = "\196\164", ["(football)"] = "\196\165", ["(fireworks)"] = "\196\166", ["(alien)"] = "\196\167",
    ["(party)"] = "\196\168", ["(pizza)"] = "\196\169", ["(clap)"] = "\196\170", ["(song)"] = "\196\171",
    ["(ghost)"] = "\196\172", ["(nuke)"] = "\196\173", ["(halo)"] = "\196\174", ["(turkey)"] = "\196\175",
    ["(gift)"] = "\196\176", ["(cake)"] = "\196\177", ["(heartarrow)"] = "\196\178", ["(lucky)"] = "\196\179",
    ["(shamrock)"] = "\196\180", ["(grin)"] = "\196\181", ["(ill)"] = "\196\182", ["(eyes)"] = "\196\183",
    ["(weary)"] = "\196\184", ["(moyai)"] = "\196\188", ["(plead)"] = "\196\189"
}

function helpers.format_multiplier_tag()
    if state.multiplier_tag_enabled == false then return "" end
    local txt = (state.multiplier_tag_text ~= nil) and tostring(state.multiplier_tag_text) or "`4HOKI DOANG!"
    txt = txt:gsub("(%([%w%-]+%))", function(k) return helpers.GT_EMOTES[k] or k end)
    txt = txt:match("^%s*(.-)%s*$") or ""
    local emKey = (state.multiplier_tag_emote ~= nil) and tostring(state.multiplier_tag_emote) or "(troll)"
    local emChar = (emKey ~= "" and emKey ~= "None") and (helpers.GT_EMOTES[emKey] or emKey) or ""
    if txt ~= "" and emChar ~= "" then
        return txt .. " " .. emChar
    elseif txt ~= "" then
        return txt
    elseif emChar ~= "" then
        return emChar
    end
    return ""
end

local TEXT_COLOR_NAMES = {
    "Default", "Random", "White", "Light Gray", "Med Grey", "Dark Grey", "Black",
    "Light Cyan", "Vibrant Cyan", "Bright Cyan", "Light Blue", "Medium Blue", "Dark Blue",
    "Pale Green", "Light Green", "Medium Green", "Green", "Pale Yellow", "Yellow",
    "Dreamsicle", "Crazy Orange", "Very Pale Pink", "Pink", "Bright Red/Pink", "Crazy Red",
    "Pinky Purple", "Bright Purple", "Brown"
}

local TEXT_COLOR_VALUES = {
    "`0", "RANDOM", "`w", "`7", "`s", "`a", "`b",
    "`1", "`c", "`!", "`3", "`e", "`q",
    "`r", "`^", "`t", "`2", "`$", "`9",
    "`o", "`8", "`&", "`p", "`@", "`4",
    "`5", "`#", "`6"
}

local TEXT_RANDOM_COLOR_LIST = {
    "`1", "`2", "`3", "`4", "`5", "`6", "`7", "`8", "`9",
    "`b", "`c", "`e", "`w", "`o", "`p", "`q", "`r", "`t", "`a", "`s"
}

local function get_active_text_color()
    if not state or not state.enable_text_color then
        return "`w"
    end
    local idx = tonumber(state.text_color_idx) or 3
    local val = TEXT_COLOR_VALUES[idx] or "`w"
    if val == "RANDOM" then
        return TEXT_RANDOM_COLOR_LIST[math.random(1, #TEXT_RANDOM_COLOR_LIST)] or "`w"
    end
    return val
end

-- ==========================================
-- TEXT COLOR FX ENGINE (Single / Rainbow / Smooth Gradient / Custom Multi)
-- Global table: 0 top-level local variable slots used
-- ==========================================
TextColorFX = TextColorFX or {}
TextColorFX.runtimeOffset = TextColorFX.runtimeOffset or 1
TextColorFX.DEFAULT_RAINBOW = { "`4", "`o", "`9", "`2", "`c", "`1", "`5", "`#" }
TextColorFX.DEFAULT_CUSTOM  = { "`4", "`o", "`9", "`2" }
TextColorFX.MODES = {
    { id = "single",  label = "Single Color" },
    { id = "rainbow", label = "Rainbow Cycle" },
    { id = "smooth",  label = "Smooth Gradient" },
    { id = "custom",  label = "Custom Multi Color" },
}
TextColorFX.PRESETS = {
    { name = "Fire",   colors = "`4,`o,`9,`8" },
    { name = "Ocean",  colors = "`1,`c,`!,`3" },
    { name = "Sakura", colors = "`#,`p,`w,`p" },
    { name = "Neon",   colors = "`2,`$,`c,`#" },
    { name = "Hell",   colors = "`4,`@,`b,`4" },
}
TextColorFX.GT_RGBA = {
    ["0"] = { 1.00, 1.00, 1.00 }, ["w"] = { 1.00, 1.00, 1.00 },
    ["1"] = { 0.68, 0.85, 1.00 }, ["2"] = { 0.25, 0.95, 0.35 },
    ["3"] = { 0.75, 0.85, 1.00 }, ["4"] = { 1.00, 0.32, 0.32 },
    ["5"] = { 0.80, 0.45, 1.00 }, ["6"] = { 0.96, 0.85, 0.60 },
    ["7"] = { 0.75, 0.75, 0.75 }, ["8"] = { 1.00, 0.58, 0.22 },
    ["9"] = { 1.00, 0.92, 0.28 }, ["!"] = { 0.65, 0.96, 1.00 },
    ["@"] = { 1.00, 0.55, 0.65 }, ["#"] = { 1.00, 0.48, 0.88 },
    ["$"] = { 0.95, 1.00, 0.45 }, ["^"] = { 0.68, 1.00, 0.68 },
    ["&"] = { 0.92, 0.80, 1.00 }, ["o"] = { 0.98, 0.84, 0.52 },
    ["p"] = { 1.00, 0.68, 0.84 }, ["b"] = { 0.35, 0.35, 0.38 },
    ["q"] = { 0.15, 0.35, 0.65 }, ["e"] = { 0.20, 0.55, 1.00 },
    ["r"] = { 0.55, 0.22, 0.85 }, ["t"] = { 0.22, 0.58, 0.28 },
    ["a"] = { 0.45, 0.45, 0.48 }, ["s"] = { 0.60, 0.60, 0.65 },
    ["c"] = { 0.28, 0.90, 1.00 },
}

function TextColorFX.normalizeMode(m)
    local s = tostring(m or "single"):lower()
    if s == "rainbow" or s == "smooth" or s == "custom" or s == "single" then
        return s
    end
    return "single"
end

function TextColorFX.getModeLabel(m)
    local id = TextColorFX.normalizeMode(m)
    for _, item in ipairs(TextColorFX.MODES) do
        if item.id == id then return item.label end
    end
    return "Single Color"
end

function TextColorFX.clampInt(v, minV, maxV, defV)
    local n = tonumber(v)
    if not n then return defV end
    n = math.floor(n)
    if n < minV then n = minV end
    if n > maxV then n = maxV end
    return n
end

function TextColorFX.normalizeCode(token)
    if type(token) ~= "string" then return nil end
    local clean = token:gsub("^%s+", ""):gsub("%s+$", "")
    if clean == "" then return nil end
    local ch = clean:match("^`([0-9a-zA-Z!@#$^&])$") or clean:match("^([0-9a-zA-Z!@#$^&])$")
    if not ch then return nil end
    return "`" .. ch
end

function TextColorFX.parseList(raw)
    local out = {}
    if type(raw) ~= "string" then return out end
    for token in raw:gmatch("[^,%s;|]+") do
        local norm = TextColorFX.normalizeCode(token)
        if norm then
            table.insert(out, norm)
            if #out >= 24 then break end
        end
    end
    return out
end

function TextColorFX.getPalette(mode)
    local m = TextColorFX.normalizeMode(mode or (state and state.text_color_mode))
    if m == "rainbow" then
        return TextColorFX.DEFAULT_RAINBOW
    elseif m == "smooth" or m == "custom" then
        local parsed = TextColorFX.parseList(state and state.text_color_custom or "")
        if #parsed > 0 then return parsed end
        return TextColorFX.DEFAULT_CUSTOM
    end
    return { get_active_text_color() }
end

function TextColorFX.formatText(text, forceApply, advanceOffset)
    if type(text) ~= "string" or text == "" then return tostring(text or "") end
    if not forceApply and (not state or not state.enable_text_color) then
        return text
    end
    local mode = TextColorFX.normalizeMode(state and state.text_color_mode)
    if mode == "single" then
        return get_active_text_color() .. text
    end

    local palette = TextColorFX.getPalette(mode)
    if #palette == 0 then return text end

    local span  = TextColorFX.clampInt(state and state.text_color_smooth_span, 1, 10, 2)
    local speed = TextColorFX.clampInt(state and state.text_color_smooth_speed, 1, 10, 1)

    local colorIdx = 1
    if mode == "smooth" then
        colorIdx = ((TextColorFX.runtimeOffset - 1) % #palette) + 1
    end

    local out = {}
    local lastCol = nil
    local visibleCount = 0

    for i = 1, #text do
        local ch = text:sub(i, i)
        if ch:match("%s") then
            table.insert(out, ch)
        else
            local targetCol = palette[colorIdx]
            if targetCol ~= lastCol then
                table.insert(out, targetCol .. ch)
                lastCol = targetCol
            else
                table.insert(out, ch)
            end
            visibleCount = visibleCount + 1
            if mode == "smooth" then
                if visibleCount % span == 0 then
                    colorIdx = (colorIdx % #palette) + 1
                end
            else
                colorIdx = (colorIdx % #palette) + 1
            end
        end
    end

    if mode == "smooth" and advanceOffset ~= false then
        TextColorFX.runtimeOffset = ((TextColorFX.runtimeOffset - 1 + speed) % #palette) + 1
    end

    return table.concat(out)
end

function TextColorFX.renderImGuiPreview(gtText)
    local s = tostring(gtText or "")
    local curR, curG, curB = 0.95, 0.95, 0.95
    local segments = {}
    local buf = {}
    local i, n = 1, #s
    while i <= n do
        local ch = s:sub(i, i)
        if ch == "`" and i < n then
            if #buf > 0 then
                table.insert(segments, { text = table.concat(buf), r = curR, g = curG, b = curB })
                buf = {}
            end
            local code = s:sub(i + 1, i + 1)
            local rgb = TextColorFX.GT_RGBA[code] or TextColorFX.GT_RGBA[code:lower()]
            if rgb then
                curR, curG, curB = rgb[1], rgb[2], rgb[3]
            elseif code == "`" then
                curR, curG, curB = 0.95, 0.95, 0.95
            end
            i = i + 2
        else
            table.insert(buf, ch)
            i = i + 1
        end
    end
    if #buf > 0 then
        table.insert(segments, { text = table.concat(buf), r = curR, g = curG, b = curB })
    end
    for idx, seg in ipairs(segments) do
        if idx > 1 then ImGui.SameLine(0, 0) end
        ImGui.TextColored(ImVec4(seg.r, seg.g, seg.b, 1.0), seg.text)
    end
end

-- ==========================================
-- ANTI-WRENCH BLOCKS ENGINE (10 Tile IDs + Adventure Dialog)
-- ==========================================
AntiWrench = AntiWrench or {}
AntiWrench.TILE_IDS = {
    [4722]  = true, -- The Adventure Begins
    [1162]  = true, -- ForceField
    [3798]  = true, -- VIP Entrance
    [598]   = true, -- Dgate
    [1754]  = true, -- TV
    [3528]  = true, -- Canva
    [608]   = true, -- Sign
    [13802] = true, -- Neon Sign
    [15090] = true, -- Aurora Lantern
    [2810]  = true, -- Airvent
}
function AntiWrench.isEnabled()
    if state and state.anti_wrench ~= nil then
        return state.anti_wrench == true
    end
    return true
end
function AntiWrench.isBlockedTile(fgId)
    return AntiWrench.TILE_IDS[tonumber(fgId) or 0] == true
end

-- ==========================================
-- BROADCAST (SUPER BROADCAST / SB + COPY SIGN) ENGINE
-- ==========================================
BroadcastFX = BroadcastFX or {
    running = false,
    scan_sign = false,
    sent_count = 0,
    next_send_at = 0,
    status = "Idle",
    thread_token = 0,
}

function BroadcastFX.getDelaySec()
    local sec = tonumber(state and state.sb_delay_sec) or 180
    sec = math.floor(sec)
    if sec < 30 then sec = 30 end
    if sec > 3600 then sec = 3600 end
    return sec
end

function BroadcastFX.buildWebhookUrl(url, threadId)
    local wh = tostring(url or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if wh == "" then return "" end
    local tid = tostring(threadId or ""):gsub("[^%d]", "")
    if tid ~= "" and not wh:find("thread_id=", 1, true) then
        if wh:find("?", 1, true) then
            wh = wh .. "&thread_id=" .. tid
        else
            wh = wh .. "?thread_id=" .. tid
        end
    end
    return wh
end

function BroadcastFX.sendOnce()
    local txt = tostring(state and state.sb_text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if txt == "" then
        TextOverlay("`4[Broadcast] `wSB text is empty!")
        return false
    end
    SendPacket(2, "action|input\n|text|/sb " .. txt)
    BroadcastFX.sent_count = (BroadcastFX.sent_count or 0) + 1
    BroadcastFX.status = "Sent #" .. tostring(BroadcastFX.sent_count) .. " (" .. os.date("%H:%M:%S") .. ")"
    local wh = BroadcastFX.buildWebhookUrl(state and state.sb_webhook, state and state.sb_webhook_thread_id)
    if wh ~= "" and type(Webhuk) == "function" then
        local lpName = type(GetSafeLocalName) == "function" and GetSafeLocalName() or "Unknown"
        local wName = type(GetSafeWorldName) == "function" and GetSafeWorldName() or "Unknown"
        pcall(Webhuk, wh, "TeamHELL Broadcast", "", "**Player:** " .. lpName .. "\n**World:** " .. wName .. "\n**Count:** #" .. tostring(BroadcastFX.sent_count) .. "\n**Text:** " .. txt)
    end
    return true
end

function BroadcastFX.stop(silent)
    BroadcastFX.running = false
    BroadcastFX.thread_token = (BroadcastFX.thread_token or 0) + 1
    BroadcastFX.next_send_at = 0
    BroadcastFX.status = "Stopped"
    if not silent then
        TextOverlay("`w[Broadcast] `4Auto SB Stopped")
    end
end

function BroadcastFX.start()
    local txt = tostring(state and state.sb_text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if txt == "" then
        TextOverlay("`4[Broadcast] `wEnter SB text or Copy Sign first!")
        return false
    end
    BroadcastFX.running = true
    BroadcastFX.thread_token = (BroadcastFX.thread_token or 0) + 1
    local myToken = BroadcastFX.thread_token
    BroadcastFX.status = "Running..."
    TextOverlay("`w[Broadcast] `2Auto SB Started!")

    if type(RunThread) == "function" then
        RunThread(function()
            while BroadcastFX.running and BroadcastFX.thread_token == myToken do
                local target = math.max(0, math.floor(tonumber(state and state.sb_target) or 0))
                if target > 0 and (BroadcastFX.sent_count or 0) >= target then
                    BroadcastFX.stop(true)
                    BroadcastFX.status = "Completed (" .. tostring(BroadcastFX.sent_count) .. "/" .. tostring(target) .. ")"
                    TextOverlay("`2[Broadcast] `wTarget SB reached (" .. tostring(target) .. ")!")
                    break
                end

                if not (BroadcastFX.running and BroadcastFX.thread_token == myToken) then break end
                BroadcastFX.sendOnce()

                local delaySec = BroadcastFX.getDelaySec()
                BroadcastFX.next_send_at = os.time() + delaySec
                for _ = 1, delaySec * 2 do
                    if not (BroadcastFX.running and BroadcastFX.thread_token == myToken) then break end
                    Sleep(500)
                end
            end
        end)
    end
    return true
end

-- ==========================================
-- LANGUAGE / I18N ENGINE (EN default / ID Bahasa Indonesia)
-- Global table: 0 top-level local variable slots used
-- ==========================================
I18N = I18N or {
    cache = {},
    lcache = {},
    cacheN = 0,
    proxy = nil,
    proxyFor = nil,
}

I18N.TEXT_ARGS = {
    Text = 1, TextWrapped = 1, TextDisabled = 1, BulletText = 1, TextColored = 2,
    CalcTextSize = 1, SeparatorText = 1, SetTooltip = 1,
}
I18N.LABEL_ARGS = {
    Button = 1, SmallButton = 1, Checkbox = 1, InputText = 1, InputInt = 1, InputFloat = 1,
    SliderInt = 1, SliderFloat = 1, Selectable = 1, RadioButton = 1, CollapsingHeader = 1,
    BeginCombo = 1, InputTextWithHint = 1, TreeNode = 1, MenuItem = 1, BeginMenu = 1,
}
I18N.EXTRA_TEXT = { BeginCombo = 2, InputTextWithHint = 2 }

I18N.EN_TO_ID = {
    -- Sidebar groups & tabs
    ["-- CORE --"] = "-- UTAMA --",
    ["-- CASINO --"] = "-- KASINO --",
    ["-- STYLE --"] = "-- GAYA --",
    ["-- UTILITY --"] = "-- UTILITAS --",
    ["-- SYSTEM --"] = "-- SISTEM --",
    ["Home"] = "Beranda",
    ["General"] = "Umum",
    ["Wrench"] = "Wrench",
    ["Auto Pull"] = "Auto Pull",
    ["Games"] = "Permainan",
    ["Calculator"] = "Kalkulator",
    ["Vault"] = "Brankas",
    ["Phone"] = "Telepon",
    ["Drops"] = "Drop",
    ["Custom Drop"] = "Alias Drop",
    ["Fast Drop"] = "Drop Cepat",
    ["Chat FX"] = "Efek Chat",
    ["Encrypt"] = "Enkripsi",
    ["Broadcast"] = "Siaran SB",
    ["Spammer"] = "Spammer",
    ["Skin FX"] = "Efek Skin",
    ["Wardrobe"] = "Lemari",
    ["Titles"] = "Gelar",
    ["Convert"] = "Konversi",
    ["Filters"] = "Filter",
    ["Item DB"] = "Database Item",
    ["Activity"] = "Aktivitas",
    ["Worlds"] = "World",
    ["Logs"] = "Riwayat",
    ["Hotkeys"] = "Tombol",
    ["Display"] = "Tampilan",
    ["Info"] = "Info",

    -- Headers & Sections
    ["=== GENERAL GAME SETTINGS ==="] = "=== PENGATURAN UMUM GAME ===",
    ["=== WRENCH MODE & DUAL ACTIONS ==="] = "=== MODE WRENCH & AKSI GANDA ===",
    ["=== AUTO PULL (APT) & POSITIONS ==="] = "=== AUTO PULL (APT) & POSISI ===",
    ["=== HOTKEY CONFIGURATION & BINDINGS ==="] = "=== KONFIGURASI HOTKEY & TOMBOL ===",
    ["=== OWNED WORLDS ==="] = "=== DAFTAR WORLD MILIK ===",
    ["=== GAME MODE ==="] = "=== MODE PERMAINAN ===",
    ["=== HELL CALCULATOR ==="] = "=== KALKULATOR HELL ===",
    ["=== LOCKS & BANK MANAGEMENT ==="] = "=== MANAJEMEN LOCK & BANK ===",
    ["=== TELEPHONE SERVICES & DELIVERY ==="] = "=== LAYANAN TELEPON & DELIVERY ===",
    ["=== CONVERT SERVICES (TAX & PRINCESS) ==="] = "=== KONVERSI (TAX & PRINCESS) ===",
    ["=== AUTO SMART CONVERT SETTINGS ==="] = "=== PENGATURAN SMART CONVERT OTOMATIS ===",
    ["=== CHAT & WATERMARK FX ==="] = "=== EFEK CHAT & WATERMARK ===",
    ["=== ENCRYPTED TALK (SECRET CHAT) ==="] = "=== OBROLAN TERENKRIPSI ===",
    ["=== SUPER BROADCAST (SB) MANAGER ==="] = "=== MANAJER SUPER BROADCAST (SB) ===",
    ["=== CHAT & BROADCAST FILTERS ==="] = "=== FILTER CHAT & BROADCAST ===",
    ["=== ITEM DATABASE (CLIENT & SERVER ID) ==="] = "=== DATABASE ITEM (ID CLIENT & SERVER) ===",
    ["=== SKIN CHANGER & COSMETICS ==="] = "=== UBAH SKIN & KOSMETIK ===",
    ["=== WARDROBE & OUTFIT SETS ==="] = "=== LEMARI & SET PAKAIAN ===",
    ["=== PROFILES & TITLES MANAGER ==="] = "=== PROFIL & MANAJER GELAR ===",
    ["=== AUTO SPAMMER MENU ==="] = "=== MENU AUTO SPAMMER ===",
    ["=== LOGS ==="] = "=== RIWAYAT LOG ===",
    ["=== IMGUI SETTINGS & DISPLAY ==="] = "=== PENGATURAN IMGUI & TAMPILAN ===",
    ["=== QUICK DROP ==="] = "=== DROP CEPAT ===",
    ["=== CUSTOM DROP ALIAS MANAGER ==="] = "=== MANAJER ALIAS DROP ===",
    ["=== PROXY INFORMATION & CONTACTS ==="] = "=== INFORMASI PROXY & KONTAK ===",
    ["=== Tab Render Error ==="] = "=== Error Render Tab ===",

    -- Welcome / Home
    ["Player Information"] = "Informasi Pemain",
    ["Position"] = "Posisi",
    ["Thank you for using our proxy script!"] = "Terima kasih telah menggunakan proxy kami!",
    ["This panel provides advanced tools for Growtopia automation and enhancement. Navigate using the menu on the left."] = "Panel ini menyediakan alat otomatisasi & fitur lengkap Growtopia. Pilih menu di sebelah kiri.",
    ["Quick Shortcuts:"] = "Pintasan Cepat:",
    ["Quick Action Shortcuts:"] = "Pintasan Aksi Cepat:",
    ["Settings"] = "Pengaturan",
    ["Information"] = "Informasi",
    ["Save Config"] = "Simpan Config",
    ["Save All Configuration to File"] = "Simpan Semua Konfigurasi ke File",
    ["Select Display Mode"] = "Pilih Mode Tampilan",
    ["What device are you using?"] = "Perangkat apa yang sedang kamu gunakan?",
    ["[Laptop / PC]   (Scale 1.0x)"] = "[Laptop / PC]   (Skala 1.0x)",
    ["[Mobile / Android]  (Scale 1.35x)"] = "[HP / Android]  (Skala 1.35x)",

    -- General & Shadow Farm
    ["Anti-Lag Mode (/antilag)"] = "Mode Anti-Lag (/antilag)",
    ["Anti-Lag Mode (No Particles / Shadows)"] = "Mode Anti-Lag (Tanpa Partikel / Bayangan)",
    ["Punch Display Box Auto-Return"] = "Punch Display Box Otomatis Kembali",
    ["Show Ping Beside Name (/ping)"] = "Tampilkan Ping di Nama (/ping)",
    ["Show Ping Beside Name (e.g. [45] @Name)"] = "Tampilkan Ping di Nama (cth. [45] @Nama)",
    ["Show Last Spin Beside Name (e.g. @Name [36])"] = "Tampilkan Spin Terakhir di Nama",
    ["Block / Hide Event Buttons & Trackers"] = "Sembunyikan Tombol Event & Tracker",
    ["Anti-Wrench Blocks (Sign, VIP, TV, Neon, Lantern, Airvent)"] = "Anti-Wrench Blok (Sign, VIP, TV, Neon, Lantern, Airvent)",
    ["Modfly (/modfly)"] = "Modfly (/modfly)",
    ["Shadow Farm Controller:"] = "Kontrol Shadow Farm:",
    ["Enable Shadow Farm"] = "Aktifkan Shadow Farm",
    ["Sync"] = "Sinkron",
    ["[Active]"] = "[Aktif]",
    ["[Idle]"] = "[Diam]",
    ["[Deploying...]"] = "[Mengaktifkan...]",
    ["[Recalling...]"] = "[Menarik...]",

    -- Wrench Mode
    ["Wrench Mode:"] = "Mode Wrench:",
    ["Off"] = "Mati",
    ["Enable"] = "Aktifkan",
    ["Use Mouse instead"] = "Pakai Klik Kanan Mouse",
    ["Pull"] = "Tarik (Pull)",
    ["Kick"] = "Tendang (Kick)",
    ["World Ban"] = "Ban World",
    ["Touch & Modal Actions:"] = "Aksi Sentuh & Cek Modal:",
    ["Wrench Touch Pull (Click / Touch in-world player)"] = "Wrench Sentuh Pull (Klik / Sentuh pemain di world)",
    ["Show Modal Mode (View balance on action)"] = "Mode Cek Modal (Lihat saldo saat aksi)",
    ["Hold [F] + Click Body -> Check Modal (Silent)"] = "Tahan [F] + Klik Badan -> Cek Modal (Diam-diam)",
    ["Hold [Alt] + Click Body -> Toggle APT Blacklist"] = "Tahan [Alt] + Klik Badan -> Toggle Blacklist APT",
    ["Custom Wrench Messages:"] = "Pesan Custom Wrench:",
    ["Pull Message:"] = "Pesan Pull:",
    ["Kick Message:"] = "Pesan Kick:",
    ["Tip: Use {name} to insert targeted player's name."] = "Tips: Gunakan {name} untuk menyisipkan nama target.",
    ["Save Wrench Messages"] = "Simpan Pesan Wrench",

    -- Auto Pull (APT)
    ["Master Enable Auto Pull (Tile Presence Scanner)"] = "Aktifkan Master Auto Pull (Pemindai Tile)",
    ["Toggle Mode Hotkey Enable (For Windows)"] = "Aktifkan Hotkey Toggle Mode (Untuk Windows)",
    ["Social Portal Button Toggle (For Android)"] = "Tombol Social Portal Sebagai Toggle (Untuk Android)",
    ["Hold Mode Hotkey Enable"] = "Aktifkan Hotkey Mode Tahan (Hold)",
    ["Instant Zero-Delay Mode (0ms Cooldown, 1ms Polling)"] = "Mode Instan Tanpa Delay (0ms Cooldown, 1ms Polling)",
    ["Minimum Modal Limit (BGL):"] = "Batas Minimal Modal (BGL):",
    ["No Limit (Pull All)"] = "Tanpa Batas (Tarik Semua)",
    ["My Pos"] = "Posisi Saya",
    ["Touch"] = "Sentuh",
    ["Clear"] = "Hapus",
    ["Reset All 6 Positions"] = "Reset Semua 6 Posisi",
    ["Auto Pull Blacklist Manager:"] = "Manajer Blacklist Auto Pull:",
    ["No UIDs currently blacklisted."] = "Belum ada UID di daftar blacklist.",
    ["Remove Selected"] = "Hapus Terpilih",
    ["Add UID"] = "Tambah UID",
    ["Blacklist Player in World"] = "Blacklist Pemain di World",
    ["Clear All"] = "Hapus Semua",

    -- Hotkeys
    ["Toggle UI Menu Hotkey"] = "Hotkey Buka/Tutup Menu UI",
    ["Toggle Auto Spammer Hotkey"] = "Hotkey Aktif/Matikan Auto Spammer",
    ["Enable Consume Champagne Hotkey"] = "Aktifkan Hotkey Minum Champagne",
    ["Consume Champagne Hotkey"] = "Hotkey Minum Champagne",
    ["Toggle Auto Pull (APT) Hotkey (For Windows)"] = "Hotkey Toggle Auto Pull (Untuk Windows)",
    ["Social Portal Button as Auto Pull Toggle (For Android)"] = "Tombol Social Portal Sebagai Toggle APT (Android)",
    ["Hold Auto Pull (APT) Hotkey"] = "Hotkey Tahan (Hold) Auto Pull",
    ["Shortcut Modifier Keys (+ Left Click):"] = "Tombol Kombinasi Pintasan (+ Klik Kiri):",
    ["Check Modal Modifier (+ Click Body)"] = "Tombol Cek Modal (+ Klik Badan)",
    ["APT Blacklist Modifier (+ Click Body)"] = "Tombol Blacklist APT (+ Klik Badan)",
    ["Fast Kick Modifier (+ Click)"] = "Tombol Kick Cepat (+ Klik)",
    ["Fast Teleport Modifier (+ Click)"] = "Tombol Teleport Cepat (+ Klik)",
    ["Remote Loot Modifier (+ Click)"] = "Tombol Ambil Item Jauh (+ Klik)",

    -- Owned World
    ["Refresh List"] = "Muat Ulang Daftar",
    ["Fetching..."] = "Mengambil data...",
    ["(filter)"] = "(cari)",
    ["No worlds loaded."] = "Belum ada world dimuat.",
    ["Press 'Refresh List' to load your worlds."] = "Tekan 'Muat Ulang Daftar' untuk memuat world milikmu.",

    -- Game Modes
    ["Short Spin Mode"] = "Mode Spin Ringkas",
    ["Real Number Position:"] = "Posisi Angka Asli:",
    ["Left : (NUM) [GAME]"] = "Kiri : (ANGKA) [GAME]",
    ["Right : [GAME] (NUM)"] = "Kanan : [GAME] (ANGKA)",
    ["Multiplier Tag (Bubble)"] = "Tag Multiplier (Balon Chat)",
    ["Custom Text:"] = "Teks Custom:",
    ["Emote:"] = "Emote:",
    ["ALL Games Mode (REME, LEME, QEME)"] = "Mode SEMUA Game (REME, LEME, QEME)",
    ["Reme Mode"] = "Mode Reme",
    ["Qeme Mode"] = "Mode Qeme",
    ["Leme Mode"] = "Mode Leme",
    ["Leme Super (X5) Mode"] = "Mode Leme Super (X5)",
    ["Lewa X6 Mode"] = "Mode Lewa X6",
    ["Lewa X7 Mode"] = "Mode Lewa X7",
    ["Leme Agus (2 Auto)"] = "Mode Leme Agus (2 Auto)",
    ["Leme Agus 3 (2 3 Auto)"] = "Mode Leme Agus 3 (2 3 Auto)",
    ["Turn OFF All Game Modes"] = "Matikan Semua Mode Game",

    -- Calculator
    ["Result:"] = "Hasil:",
    ["Say Result"] = "Kirim Hasil ke Chat",
    ["Clear History"] = "Hapus Riwayat",
    ["Recent Calculations (Click to reuse):"] = "Riwayat Hitungan (Klik untuk pakai ulang):",
    ["No calculations yet."] = "Belum ada riwayat hitungan.",

    -- Vault / Bank & Convert
    ["Bank System (Live Balance):"] = "Sistem Bank (Saldo Real-Time):",
    ["Sync Balance"] = "Sinkron Saldo",
    ["Withdraw BGL"] = "Tarik BGL",
    ["Withdraw All"] = "Tarik Semua",
    ["Deposit BGL"] = "Setor BGL",
    ["Deposit All"] = "Setor Semua",
    ["Backpack & Crafting Conversions:"] = "Konversi Tas & Crafting:",
    ["Convert 1 BGL -> 100 DL (Wear)"] = "Ubah 1 BGL -> 100 DL (Pakai)",
    ["Convert 1 Black -> 100 BGL"] = "Ubah 1 Black -> 100 BGL",
    ["Convert 100 BGL -> 1 Black"] = "Ubah 100 BGL -> 1 Black",
    ["Convert 100 DL -> 1 BGL (Tel)"] = "Ubah 100 DL -> 1 BGL (Tel)",
    ["Auto Compress 100 BGL -> 1 Black"] = "Otomatis Ubah 100 BGL -> 1 Black",
    ["Auto Break Black when BGL Low"] = "Otomatis Pecah Black Saat BGL Rendah",
    ["Auto Convert 100 DL -> 1 BGL (Tel)"] = "Otomatis Ubah 100 DL -> 1 BGL (Tel)",
    ["Auto Telephone Actions:"] = "Aksi Telepon Otomatis:",
    ["Auto Fast Change to BGL (/cbgl)"] = "Otomatis Ubah Cepat ke BGL (/cbgl)",
    ["Auto Buy Champagne Use DL (/am)"] = "Otomatis Beli Champagne Pakai DL (/am)",
    ["Auto Buy Champagne Use Bgems (/ab)"] = "Otomatis Beli Champagne Pakai Bgems (/ab)",
    ["Tax to Growtoken"] = "Tukar Tax ke Growtoken",
    ["Tax to Pink Gems"] = "Tukar Tax ke Pink Gems",
    ["Pink Gems to UWS"] = "Tukar Pink Gems ke UWS",
    ["Bulk Champagne Purchase:"] = "Beli Champagne Massal:",
    ["Buy 100 Champagne (20 BGL)"] = "Beli 100 Champagne (20 BGL)",

    -- Custom Drop & Fast Drop
    ["WL Drop Command"] = "Perintah Drop WL",
    ["DL Drop Command"] = "Perintah Drop DL",
    ["BGL Drop Command"] = "Perintah Drop BGL",
    ["Black GL Drop Command"] = "Perintah Drop Black GL",
    ["Disable Original Default Commands"] = "Matikan Perintah Default Asli",
    ["Apply Custom Aliases"] = "Terapkan Alias Custom",
    ["Restore Defaults"] = "Kembalikan Default",
    ["Active Aliases:"] = "Alias Aktif:",
    ["Fast Drop (Always Max Count)"] = "Drop Cepat (Selalu Jumlah Maks)",
    ["Enable Fast Drop"] = "Aktifkan Drop Cepat",
    ["Mode Options:"] = "Opsi Mode:",
    ["  (Enable Fast Drop to configure mode options)"] = "  (Aktifkan Drop Cepat untuk mengatur opsi mode)",
    ["  [1] Drop Button Auto-Confirm: ALWAYS ACTIVE"] = "  [1] Konfirmasi Otomatis Tombol Drop: SELALU AKTIF",
    ["      Click 'Drop' button in backpack -> instant drop without popup dialog."] = "      Klik tombol 'Drop' di tas -> langsung drop tanpa dialog popup.",
    ["  [2] On Click: Instant 1-Tap Drop"] = "  [2] Sekali Klik: Drop Instan 1-Tap",
    ["      Single tap / click on item icon in backpack -> instant drop all."] = "      Klik 1x ikon item di tas -> langsung drop semua.",
    ["Smart Item Filter:"] = "Filter Item Pintar:",

    -- Chat FX, Encrypt, Broadcast, Filters, Spammer
    ["Chat Watermark Manager"] = "Manajer Watermark Chat",
    ["Enable Chat Watermark"] = "Aktifkan Watermark Chat",
    ["Watermark Name"] = "Nama Watermark",
    ["Color Code (4=Red, c=Cyan, etc)"] = "Kode Warna (4=Merah, c=Cyan, dll)",
    ["Enable Emote in Watermark"] = "Aktifkan Emote di Watermark",
    ["Randomize Emote Mode"] = "Mode Emote Acak",
    ["Fixed Emote"] = "Emote Tetap",
    ["Enable Custom Text Color"] = "Aktifkan Warna Teks Custom",
    ["Color Mode"] = "Mode Warna",
    ["Single Color"] = "Satu Warna",
    ["Rainbow Cycle"] = "Pelangi Bergulir",
    ["Smooth Gradient"] = "Gradasi Halus",
    ["Custom Multi Color"] = "Multi Warna Custom",
    ["Text Color"] = "Warna Teks",
    ["Smooth Span (1-10)"] = "Lebar Gradasi (1-10)",
    ["Smooth Speed (1-10)"] = "Kecepatan Gradasi (1-10)",
    ["Palette (e.g. 4,o,9,2)"] = "Palet (cth. 4,o,9,2)",
    ["Live Preview:"] = "Pratinjau:",
    ["Presets:"] = "Preset:",
    ["Apply"] = "Terapkan",
    ["Custom Respawn / OnKill Message"] = "Pesan Custom Respawn / Mati",
    ["Enable Custom Respawn Message"] = "Aktifkan Pesan Respawn Custom",
    ["Respawn Text (Sent on /res & Character Death):"] = "Teks Respawn (Dikirim saat /res & Karakter Mati):",
    ["Save Message"] = "Simpan Pesan",
    ["Clear / Disable"] = "Hapus / Matikan",
    ["Restore Default"] = "Kembalikan Default",
    ["Enable Encrypted Talk (/enctalk)"] = "Aktifkan Obrolan Terenkripsi (/enctalk)",
    ["Secret Passkey"] = "Kunci Rahasia",
    ["Reset Key"] = "Reset Kunci",
    ["SB Text (Type manually or Copy from Sign):"] = "Teks SB (Ketik manual atau Salin dari Sign):",
    ["Interval Delay (sec)"] = "Jeda Interval (detik)",
    ["Target SB (x times, 0 = Unlimited)"] = "Target SB (x kali, 0 = Tanpa Batas)",
    ["Discord Webhook (Optional)"] = "Discord Webhook (Opsional)",
    ["Discord Webhook URL (Optional):"] = "URL Webhook Discord (Opsional):",
    ["Thread ID (Optional - for Forum / Thread):"] = "Thread ID (Opsional - untuk Forum / Thread):",
    ["Send 1x Now"] = "Kirim 1x Sekarang",
    ["Start Auto SB"] = "Mulai Auto SB",
    ["Stop Auto SB"] = "Hentikan Auto SB",
    ["[ Wrench Sign ]"] = "[ Salin Sign ]",
    ["[ Scanning... ]"] = "[ Memindai Sign... ]",
    ["Reset Count"] = "Reset Hitungan",
    ["Block Spammer Slave Messages"] = "Blokir Pesan Spammer Slave",
    ["Silent Block Super Broadcast (SB/SBD)"] = "Blokir Diam-Diam Super Broadcast (SB/SBD)",
    ["Auto Disable Radio on World Enter"] = "Otomatis Matikan Radio Saat Masuk World",
    ["Block SDB Broadcast (/sdb)"] = "Blokir Siaran SDB (/sdb)",
    ["Master Spammer Active"] = "Aktifkan Master Spammer",
    ["Rainbow Text Spammer"] = "Teks Spammer Pelangi",
    ["Random Line Order"] = "Urutan Baris Acak",
    ["Delay 1 (ms)"] = "Jeda 1 (ms)",
    ["Delay 2 (ms)"] = "Jeda 2 (ms)",
    ["Delay 3 (ms)"] = "Jeda 3 (ms)",
    ["Delay 4 (ms)"] = "Jeda 4 (ms)",
    ["Save Spammer Settings"] = "Simpan Pengaturan Spammer",

    -- Skin FX & Wardrobe
    ["Blink Skin (Fade)"] = "Skin Berkedip (Fade)",
    ["RGB Skin FX"] = "Efek Skin RGB",
    ["RGB SKIN FX  (local visual)"] = "EFEK SKIN RGB  (visual lokal)",
    ["Mode:"] = "Mode:",
    ["Speed (ms)"] = "Kecepatan (ms)",
    ["Hue Step (deg)"] = "Langkah Warna (derajat)",
    ["Pulse Min Bright (%)"] = "Kecerahan Min Denyut (%)",
    ["Custom RGB (0-255):"] = "RGB Custom (0-255):",
    ["Apply Custom Skin"] = "Terapkan Skin Custom",
    ["Preset Skins:"] = "Preset Skin:",
    ["Equip Delay (ms)"] = "Jeda Equip (ms)",
    ["Custom ms (min 70)"] = "Custom ms (min 70)",
    ["Unequip All (Keep Skin)"] = "Lepas Semua Baju (Skin Tetap)",
    ["Set"] = "Atur",
    ["Reset"] = "Reset",

    -- Profiles / Titles
    ["Scan / Refresh Titles"] = "Pindai / Muat Ulang Gelar",
    ["(Click scan to load your titles)"] = "(Klik pindai untuk memuat gelarmu)",
    ["Standard Titles (Auto-Apply):"] = "Gelar Standar (Otomatis Terpasang):",
    ["[Re-enter World]"] = "[Masuk Ulang World]",
    ["(No standard titles owned on this account)"] = "(Akun ini tidak memiliki gelar standar)",
    ["(Click Scan / Refresh Titles to detect your titles)"] = "(Klik Pindai / Muat Ulang Gelar untuk mendeteksi)",
    ["Tips: Titles marked [Re-enter World] require re-entering the world (/warp) to refresh visually."] = "Tips: Gelar bertanda [Masuk Ulang World] butuh masuk ulang world (/warp) agar tampilannya berubah.",
    ["Pro Max Animation Mode (Auto-Apply):"] = "Mode Animasi Pro Max (Otomatis Terpasang):",
    ["Custom Titles (Auto-Apply):"] = "Gelar Custom (Otomatis Terpasang):",
    ["Select All"] = "Pilih Semua",

    -- Activity Hub, Logs, Item DB
    ["This allows you to mass buy items with Activity Credits!"] = "Fitur ini untuk membeli item massal menggunakan Activity Credits!",
    ["Start"] = "Mulai",
    ["Stop"] = "Berhenti",
    ["Log Category:"] = "Kategori Log:",
    ["No entries recorded in this category."] = "Belum ada catatan di kategori ini.",
    ["Clear Current Category"] = "Hapus Kategori Ini",
    ["Clear All Logs"] = "Hapus Semua Log",
    ["Search"] = "Cari",
    ["Base"] = "Batas",
    ["Rescan"] = "Pindai Ulang",
    ["Scanning..."] = "Memindai...",
    ["All Items"] = "Semua Item",
    ["[All Items]"] = "[Semua Item]",
    ["Inventory"] = "Tas (Inventory)",
    ["[Inventory]"] = "[Tas (Inventory)]",
    ["Name"] = "Nama",
    ["Item ID"] = "ID Client",
    ["Item Server"] = "ID Server",
    ["Name | Item ID | Item Server"] = "Nama | ID Client | ID Server",
    ["< Prev"] = "< Sebelumnya",
    ["Next >"] = "Berikutnya >",

    -- Display & Information
    ["Language / Bahasa:"] = "Bahasa / Language:",
    ["Display & Window Settings (PC / Android):"] = "Pengaturan Tampilan & Window (PC / Android):",
    ["Auto-Fit Button Size (Anti-Clip Mobile / PC)"] = "Sesuaikan Ukuran Tombol Otomatis (HP / PC)",
    ["Lock / Fixed Window Position (100% Anti-Crash)"] = "Kunci Posisi Window (100% Anti-Crash)",
    ["Resolution Preset / Custom Bounds:"] = "Preset Resolusi / Batas Layar:",
    ["Detect Display"] = "Deteksi Layar",
    ["Quick Window Position Presets:"] = "Preset Posisi Window Cepat:",
    ["Left Dock"] = "Tempel Kiri",
    ["Center Screen"] = "Tengah Layar",
    ["Right Dock"] = "Tempel Kanan",
    ["Re-Center Window"] = "Tengahkan Ulang Window",
    ["Owner HELL :"] = "Pemilik HELL :",
    ["Proxy Developers :"] = "Pengembang Proxy :",
    ["Warning & Rules:"] = "Peringatan & Aturan:",
    ["Please follow the written rules on Team HELL to avoid any unwanted problems in the future!"] = "Harap ikuti aturan tertulis di Team HELL agar tidak terjadi masalah di kemudian hari!",
    ["None"] = "Tidak Ada",
}

-- Terjemahan balik khusus string yang aslinya ditulis Bahasa Indonesia agar mode English (/en) juga 100% rapi
I18N.ID_TO_EN = {
    ["Atur semua tombol hotkey proxy sesuai selera kamu."] = "Customize all proxy hotkeys to your preference.",
    ["Tahan tombol ini sambil klik kiri pada player / tile di game:"] = "Hold this key while left-clicking a player / tile in-game:",
    ["Atur perintah shortcut kustom untuk drop lock tanpa perlu mengetik /dw, /dd, /db, /di."] = "Configure custom lock drop shortcut commands instead of typing /dw, /dd, /db, /di.",
    ["(Auto-execute ketika dialog Telephone muncul)"] = "(Auto-executes when the Telephone dialog opens)",
    ["Beli BGL via Gems - Klik Telephone (/buybgl)"] = "Buy BGL via Gems - Click Telephone (/buybgl)",
    ["Beli DL via Gems - Klik Telephone (/buydl)"] = "Buy DL via Gems - Click Telephone (/buydl)",
    ["Saldo Bank : 0 BGL"] = "Bank Balance : 0 BGL",
    ["Saat aktif, chat keluar dienkripsi dengan XOR Secret Key khas Team HELL. Sesama pengguna proxy akan membaca teks asli di balon chat, sedangkan player lain hanya melihat teks terenkripsi."] = "When enabled, outgoing chat is encrypted with Team HELL's XOR Secret Key. Other proxy users see the real text, while others only see ciphertext.",
    ["  Belum ada item tersimpan."] = "  No items saved yet.",
    ["UI Scale Preset (Ukuran Teks & Menu):"] = "UI Scale Preset (Text & Menu Size):",
    ["  * Berlaku untuk:"] = "  * Applies to:",
    ["  * Diproteksi (Tidak di-drop):"] = "  * Protected (Never dropped):",
    ["    - 4 Lock Utama (WL, DL, BGL, Black GL)"] = "    - 4 Main Locks (WL, DL, BGL, Black GL)",
    ["    - Untradeable Items (Item quest/event non-trade)"] = "    - Untradeable Items (Non-tradeable quest/event items)",
    ["Fungsi: Membuka / Menutup tampilan menu proxy ImGui ini"] = "Function: Open / Close this ImGui proxy menu",
    ["Fungsi: Mengaktifkan / Mematikan loop pesan Auto Spammer"] = "Function: Start / Stop the Auto Spammer loop",
    ["Fungsi: Minum 1 Champagne saat tombol ditekan (aktif jika /cmp ON)"] = "Function: Consume 1 Champagne on press (active when /cmp is ON)",
    ["Fungsi: Mengaktifkan / Mematikan Master Mode Auto Pull"] = "Function: Toggle Auto Pull Master Mode",
    ["Fungsi: Menahan pemindaian & efek penarikan pemain secara real-time"] = "Function: Hold for real-time player scanning & pulling",
    ["Fungsi: Tahan tombol ini lalu klik badan player untuk cek modal diam-diam"] = "Function: Hold this key and click a player body to silently check modal",
    ["Fungsi: Tahan tombol ini lalu klik badan player untuk toggle blacklist Auto Pull"] = "Function: Hold this key and click a player body to toggle Auto Pull blacklist",
    ["Fungsi: Tahan tombol ini lalu klik player untuk kick instan"] = "Function: Hold this key and click a player for instant kick",
    ["Fungsi: Tahan tombol ini lalu klik tile untuk pathfind teleport instan"] = "Function: Hold this key and click a tile for instant pathfind teleport",
    ["Fungsi: Tahan tombol ini lalu klik tile untuk ambil item jarak jauh"] = "Function: Hold this key and click a tile to remote-loot dropped items",
}

I18N.PATS_EN_TO_ID = {
    { "^Current Time : (.+)$", "Waktu Sekarang : %1" },
    { "^Current World : (.+)$", "World Sekarang : %1" },
    { "^Position      : (.+)$", "Posisi         : %1" },
    { "^Worlds: (%d+)$", "Daftar World: %1" },
    { "^Page (%d+) / (%d+)$", "Halaman %1 / %2" },
    { "^Loaded: (%d+) | Showing: (%d+) | Cmd: (.+)$", "Dimuat: %1 | Tampil: %2 | Cmd: %3" },
    { "^Scanning items%.dat%.%.%. %(ID: (%d+)%)$", "Memindai items.dat... (ID: %1)" },
    { "^You currently have (.-) Activity Credits!$", "Kamu saat ini punya %1 Activity Credits!" },
    { "^%((%d+) Custom Titles Loaded%)$", "(%1 Gelar Custom Dimuat)" },
    { "^Sent: (%d+) / (.-)  |  Status: (.+)$", "Terkirim: %1 / %2  |  Status: %3" },
    { "^Next SB in: (%d+)m (%d+)s$", "SB berikutnya: %1m %2d" },
    { "^Target Positions 1 %- 6 %(Current World: (.-)%):$", "Posisi Target 1 - 6 (World Sekarang: %1):" },
    { "^Blocked UserIDs %((%d+)%):$", "UserID Diblokir (%1):" },
    { "^Current Active Viewport: (.-)$", "Ukuran Layar Aktif: %1" },
    { "^  BGL in Backpack      : (.-)$", "  BGL di Tas           : %1" },
    { "^  Champagne in Backpack: (.-)$", "  Champagne di Tas     : %1" },
    { "^Tax Credits : (.+)$", "Kredit Tax : %1" },
    { "^Live Preview : (.+)$", "Pratinjau : %1" },
    { "^Text Color   : (.+)$", "Warna Teks : %1" },
    { "^Active Mode  : (.+)$", "Mode Aktif : %1" },
    { "^Active: (.+)$", "Aktif: %1" },
    { "^Status: (.+)$", "Status: %1" },
    { "^Save to Set (%d+)$", "Simpan ke Set %1" },
    { "^Wear Set (%d+)$", "Pakai Set %1" },
    { "^Set (%d+) %((%d+) items%)$", "Set %1 (%2 item)" },
    { "^  Min BGL Threshold: (.+)$", "  Batas Min BGL: %1" },
}

I18N.PATS_ID_TO_EN = {
    { "^Saldo Bank : (.+)$", "Bank Balance : %1" },
    { "^Saldo Tas  : (.+)$", "Bag Balance  : %1" },
    { "^Fungsi: (.+)$", "Function: %1" },
}

function I18N.isID()
    return (state and state.lang == "id")
end

function I18N.applyPatterns(s, pats)
    for i = 1, #pats do
        local p = pats[i]
        local caps = { s:match(p[1]) }
        if caps[1] ~= nil then
            return (p[2]:gsub("%%([%d%%])", function(d)
                if d == "%" then return "%" end
                return tostring(caps[tonumber(d)] or "")
            end))
        end
    end
    return nil
end

function I18N.lookup(s, dict, pats)
    local res = dict[s]
    if res then return res end
    res = I18N.applyPatterns(s, pats)
    if res then return res end
    -- Preserves leading FontAwesome 3-byte UTF-8 icon (0xEF 0x80..0xBF 0x80..0xBF) + spaces
    local iconPre, rest = s:match("^(\239[\128-\191][\128-\191]%s+)(.+)$")
    if iconPre and rest then
        local tr = dict[rest] or I18N.applyPatterns(rest, pats)
        if tr then return iconPre .. tr end
    end
    local lead, core, trail = s:match("^(%s*)(.-)(%s*)$")
    if core and core ~= "" and core ~= s then
        local tr = dict[core] or I18N.applyPatterns(core, pats)
        if tr then return lead .. tr .. trail end
    end
    return nil
end

function I18N.T(s)
    if type(s) ~= "string" or s == "" then return s end
    local lang = I18N.isID() and "id" or "en"
    local ck = lang .. "\0" .. s
    local c = I18N.cache[ck]
    if c then return c end
    local res
    if lang == "id" then
        res = I18N.lookup(s, I18N.EN_TO_ID, I18N.PATS_EN_TO_ID)
    else
        res = I18N.lookup(s, I18N.ID_TO_EN, I18N.PATS_ID_TO_EN)
    end
    res = res or s
    if I18N.cacheN > 3000 then I18N.cache = {}; I18N.lcache = {}; I18N.cacheN = 0 end
    I18N.cache[ck] = res
    I18N.cacheN = I18N.cacheN + 1
    return res
end

function I18N.TL(s)
    if type(s) ~= "string" or s == "" then return s end
    local lang = I18N.isID() and "id" or "en"
    local ck = lang .. "\0" .. s
    local c = I18N.lcache[ck]
    if c then return c end
    local res = s
    local p = s:find("##", 1, true)
    if p then
        if p > 1 then
            local vis = s:sub(1, p - 1)
            local tv = I18N.T(vis)
            if tv ~= vis then res = tv .. s:sub(p) end
        end
    else
        local t = I18N.T(s)
        if t ~= s then res = t .. "##" .. s end
    end
    I18N.lcache[ck] = res
    return res
end

function I18N.wrapImGui(orig)
    if I18N.proxy and I18N.proxyFor == orig then return I18N.proxy end
    local unpackf = unpack or table.unpack
    local P = {}
    local function getFn(name)
        local ok, f = pcall(function() return orig[name] end)
        if ok and type(f) == "function" then return f end
        return nil
    end
    for name, idx in pairs(I18N.TEXT_ARGS) do
        local f = getFn(name)
        if f then
            P[name] = function(...)
                local n = select("#", ...)
                local a = { ... }
                if type(a[idx]) == "string" then a[idx] = I18N.T(a[idx]) end
                return f(unpackf(a, 1, n))
            end
        end
    end
    for name, idx in pairs(I18N.LABEL_ARGS) do
        local f = getFn(name)
        if f then
            local extra = I18N.EXTRA_TEXT[name]
            P[name] = function(...)
                local n = select("#", ...)
                local a = { ... }
                if type(a[idx]) == "string" then a[idx] = I18N.TL(a[idx]) end
                if extra and type(a[extra]) == "string" then a[extra] = I18N.T(a[extra]) end
                return f(unpackf(a, 1, n))
            end
        end
    end
    setmetatable(P, { __index = function(_, k) return orig[k] end })
    I18N.proxy, I18N.proxyFor = P, orig
    return P
end

function I18N.setLang(langCode)
    local target = (tostring(langCode or "en"):lower() == "id") and "id" or "en"
    state.lang = target
    I18N.cache, I18N.lcache, I18N.cacheN = {}, {}, 0
    if type(save_config) == "function" then save_config() end
    if type(TextOverlay) == "function" then
        TextOverlay(target == "id" and "`2[Bahasa] `wBahasa Indonesia" or "`2[Language] `wEnglish")
    end
end

local function get_chat_watermark_prefix(increment)
    local wmActive = (state and state.watermark == true)
    local emActive = (state and state.wm_emote_enabled == true)

    if not wmActive and not emActive then
        return nil
    end

    local fxMode = TextColorFX.normalizeMode(state and state.text_color_mode)
    local textCol = ""
    if state and state.enable_text_color then
        if fxMode == "single" then
            textCol = get_active_text_color()
        end
    else
        textCol = "`w"
    end
    local em = (emActive and type(get_current_watermark_emote) == "function") and get_current_watermark_emote(increment) or ""
    local emPart = (em and em ~= "") and (em .. " ") or ""

    if wmActive and emActive then
        local wmName = tostring(state.watermark_name or "HELL")
        if wmName == "" or wmName:find("action|input") then wmName = "HELL" end
        local col = resolveColorCode(state.watermark_color or "4")
        return "`" .. col .. "[@" .. wmName .. "] " .. emPart .. "`w: " .. textCol
    elseif wmActive and not emActive then
        local wmName = tostring(state.watermark_name or "HELL")
        if wmName == "" or wmName:find("action|input") then wmName = "HELL" end
        local col = resolveColorCode(state.watermark_color or "4")
        return "`" .. col .. "[@" .. wmName .. "] `w: " .. textCol
    elseif not wmActive and emActive then
        if em and em ~= "" then
            return em .. " `w: " .. textCol
        end
        return nil
    end
    return nil
end

--#endregion
--#region 06. UTILITY & ENCRYPTION HELPERS
-- ============================================================================
-- 06. UTILITY & ENCRYPTION HELPERS ===========================================
-- ============================================================================
local DEFAULT_ENC_KEY = "TEAM_HELL_2026_EXCLUSIVE"

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_LOOKUP = {}
for i = 1, 64 do
    B64_LOOKUP[B64_CHARS:sub(i, i)] = i - 1
end

local function bxor_byte(a, b)
    if bit32 and bit32.bxor then return bit32.bxor(a, b) end
    if bit and bit.bxor then return bit.bxor(a, b) end
    local res, p = 0, 1
    while a > 0 or b > 0 do
        local ra, rb = a % 2, b % 2
        if ra ~= rb then res = res + p end
        a = math.floor(a / 2)
        b = math.floor(b / 2)
        p = p * 2
    end
    return res
end

local function get_active_enc_key()
    local k = state and state.encrypted_talk_key
    if k and tostring(k) ~= "" then
        return tostring(k)
    end
    return DEFAULT_ENC_KEY
end

local function xor_encrypt(text, key)
    key = (key and tostring(key) ~= "") and tostring(key) or DEFAULT_ENC_KEY
    local t = {}
    local klen = #key
    for i = 1, #text do
        local kb = key:byte(((i - 1) % klen) + 1)
        t[#t + 1] = string.char(bxor_byte(text:byte(i), kb))
    end
    return table.concat(t)
end

local function xor_decrypt(cipher, key)
    return xor_encrypt(cipher, key)
end

local function format_encrypted_talk_bubble(decryptedText)
    local wmName = tostring(state.watermark_name or "HELL")
    if wmName == "" or wmName:find("action|input") then wmName = "HELL" end
    local col = resolveColorCode(state.watermark_color or "4")
    local em = (type(get_current_watermark_emote) == "function") and get_current_watermark_emote(false) or ""
    local emPart = (em and em ~= "") and (em .. " ") or ""
    local body = (state and state.enable_text_color) and TextColorFX.formatText(tostring(decryptedText), false, false) or ("`w" .. tostring(decryptedText))
    return "`" .. col .. "[@" .. wmName .. "] " .. emPart .. "`w: " .. body
end

local function base64_encode(data)
    if not data or data == "" then return "" end
    local len = #data
    local t = {}
    for i = 1, len, 3 do
        local b1 = data:byte(i)
        local b2 = data:byte(i + 1)
        local b3 = data:byte(i + 2)

        local n = b1 * 65536 + (b2 or 0) * 256 + (b3 or 0)

        local c1 = math.floor(n / 262144) % 64 + 1
        local c2 = math.floor(n / 4096) % 64 + 1
        local c3 = math.floor(n / 64) % 64 + 1
        local c4 = n % 64 + 1

        t[#t + 1] = B64_CHARS:sub(c1, c1)
        t[#t + 1] = B64_CHARS:sub(c2, c2)
        if b2 then
            t[#t + 1] = B64_CHARS:sub(c3, c3)
        else
            t[#t + 1] = "="
        end
        if b3 then
            t[#t + 1] = B64_CHARS:sub(c4, c4)
        else
            t[#t + 1] = "="
        end
    end
    return table.concat(t)
end

local function base64_decode(data)
    if not data or data == "" then return nil end
    data = tostring(data):gsub("[^A-Za-z0-9+/=]", "")
    local len = #data
    if len == 0 then return nil end
    local pad = len % 4
    if pad ~= 0 then
        data = data .. string.rep("=", 4 - pad)
        len = #data
    end
    local t = {}
    for i = 1, len, 4 do
        local ch1 = data:sub(i, i)
        local ch2 = data:sub(i + 1, i + 1)
        local ch3 = data:sub(i + 2, i + 2)
        local ch4 = data:sub(i + 3, i + 3)

        local v1 = B64_LOOKUP[ch1]
        local v2 = B64_LOOKUP[ch2]
        local v3 = B64_LOOKUP[ch3]
        local v4 = B64_LOOKUP[ch4]

        if not v1 or not v2 then return nil end
        v3 = v3 or 0
        v4 = v4 or 0

        local n = v1 * 262144 + v2 * 4096 + v3 * 64 + v4

        local b1 = math.floor(n / 65536) % 256
        local b2 = math.floor(n / 256) % 256
        local b3 = n % 256

        t[#t + 1] = string.char(b1)
        if ch3 ~= "=" then
            t[#t + 1] = string.char(b2)
        end
        if ch4 ~= "=" then
            t[#t + 1] = string.char(b3)
        end
    end
    return table.concat(t)
end

local function is_valid_decrypted_text(str)
    if not str or #str == 0 then return false end
    for i = 1, #str do
        local b = str:byte(i)
        if (b < 32 and b ~= 9 and b ~= 10 and b ~= 13) or b > 126 then
            return false
        end
    end
    return true
end

local function Filter(str)
    if not str then return "" end
    return tostring(str):gsub("(`.)", "")
end

local function cepex(str)
    if not str then return "" end
    return tostring(str):gsub("CP:_PL:0_OID:_CT:%[W%]_ ", "")
end

local function parse_dialog_number(str)
    if not str then return 0 end
    local clean = str:gsub(",", "")
    return tonumber(clean) or 0
end

local function GetSafeWorld()
    local ok, w = pcall(GetWorld)
    if ok and w then return w end
    return nil
end

local function GetSafeWorldName()
    local w = GetSafeWorld()
    if w and w.name and w.name ~= "" then
        return w.name
    end
    return "EXIT"
end

local function GetSafeLocal()
    local ok, lp = pcall(GetLocal)
    if ok and lp then return lp end
    return nil
end

local function GetSafeLocalName()
    local lp = GetSafeLocal()
    if lp and lp.name and lp.name ~= "" then
        local raw = Filter(lp.name)
        raw = raw:gsub("^%[%d+%]%s*", ""):gsub("^`w%[%d+`w%]%s*", ""):gsub("^`w%[`%a%d+`w%]%s*", "")
        return raw
    end
    return "Unknown"
end

local function is_user_blacklisted(uid)
    local u = tonumber(uid)
    if not u or u <= 0 then return false end
    if type(state.apt_blacklist) ~= "table" then return false end
    if state.apt_blacklist[u] == true or state.apt_blacklist[tostring(u)] == true then
        return true
    end
    for _, v in ipairs(state.apt_blacklist) do
        if tonumber(v) == u then return true end
    end
    return false
end

local function get_blacklisted_uids()
    local list = {}
    local seen = {}
    if type(state.apt_blacklist) == "table" then
        for k, v in pairs(state.apt_blacklist) do
            local numKey = tonumber(k)
            if numKey and v == true and not seen[numKey] then
                seen[numKey] = true
                table.insert(list, numKey)
            elseif tonumber(v) and type(k) == "number" and (v ~= true and v ~= false) then
                local numVal = tonumber(v)
                if numVal and not seen[numVal] then
                    seen[numVal] = true
                    table.insert(list, numVal)
                end
            end
        end
    end
    table.sort(list)
    return list
end

local function get_name_for_uid(uid)
    local targetUID = tonumber(uid)
    if not targetUID then return "Unknown" end

    -- 1. Cek dari player yang sedang online di world saat ini
    local ok, pList = pcall(GetPlayerList)
    if ok and pList then
        for _, p in pairs(pList) do
            local pUID = tonumber(p.userid or p.userID or 0)
            if pUID and pUID == targetUID and p.name and p.name ~= "" then
                -- Strip color codes, whitespace, dan leading @ (Mod/SuperMod prefix dari GT)
                local clean = p.name:gsub("`.", ""):gsub("`", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^@+", "")
                if clean ~= "" then
                    if type(state.apt_blacklist_names) ~= "table" then state.apt_blacklist_names = {} end
                    state.apt_blacklist_names[targetUID] = clean
                    state.apt_blacklist_names[tostring(targetUID)] = nil
                    return clean
                end
            end
        end
    end

    -- 2. Cek dari saved cache config
    if type(state.apt_blacklist_names) == "table" then
        local cached = state.apt_blacklist_names[targetUID] or state.apt_blacklist_names[tostring(targetUID)]
        if cached and type(cached) == "string" and cached ~= "" then
            return cached:gsub("^@+", "") -- Pastikan cache lama (sebelum fix) juga bersih
        end
    end

    return "Unknown"
end

local function SendTileEffect(x, y)
    local p = {
        type = 17,
        netid = 88,
        snetid = -1,
        state = 0,
        value = 0,
        x = x,
        y = y,
        xspeed = 8,
        yspeed = 88,
        dropped = 0,
        padding1 = 0,
        padding2 = 88,
        padding4 = 0,
        padding5 = 0,
        px = 0,
        py = 0
    }
    pcall(SendPacketRaw, false, p)
    pcall(SendPacketRaw, true, p)
end
helpers.SendTileEffect = SendTileEffect

function helpers.Say(message)
    if not message or message == "" then return end
    local msgStr = tostring(message)
    local cleanMsg = msgStr:gsub("`.", ""):gsub("^%s+", "")
    if cleanMsg:find("^DROP") or cleanMsg:find("^COLLECT") then
        SendPacket(2, "action|input\ntext|" .. msgStr)
        return
    end
    local prefix = get_chat_watermark_prefix(true)
    if not prefix then
        SendPacket(2, "action|input\ntext|" .. msgStr)
        return
    end
    local wmName = tostring(state.watermark_name or "HELL")
    local tagCheck = "[@" .. wmName .. "]"
    local alreadyHasPrefix = false
    if state.watermark and msgStr:find(tagCheck, 1, true) then
        alreadyHasPrefix = true
    elseif msgStr:find(prefix, 1, true) or msgStr:match("^%([%a%d_]+%)%s*`?%w*:%s*") then
        alreadyHasPrefix = true
    end

    if alreadyHasPrefix then
        SendPacket(2, "action|input\ntext|" .. msgStr)
    else
        SendPacket(2, "action|input\ntext|" .. prefix .. msgStr)
    end
end

local function has_valid_chat_text(txt)
    if not txt or type(txt) ~= "string" then return false end
    local stripped = txt:gsub("`.", ""):gsub("%s+", "")
    return #stripped > 0
end

local function apply_antilag(enabled)
    pcall(function()
        ChangeValue("[C] No render particle", enabled)
        ChangeValue("[C] No render shadow", enabled)
    end)
end

local function on_incoming_tank_packet(pkt)
    if state.antilag and pkt and pkt.type == 6 then
        return true
    end
    return false
end

-- ==========================================
-- WEBHOOKS
-- ==========================================
local webhook = {
    typer = "https://discord.com/api/webhooks/1537024385565597776/yaS8exQxLF9b_XJkLETdssQt5O9HglfUpL3RRlOQunyg7cX4RvdJPIH8qYFkRdiULy6K",
    inject = "https://discord.com/api/webhooks/1537024523512315924/dnnIZD2G2EWVAOhrCw00qHffR-dqRaGGFALMmy-Ku7qluqgWnU8y_IkEpiEe0JGO2kOS",
    allow = "https://discord.com/api/webhooks/1537025218030338068/Hc-Za13K41bCnx334uDhH3h4aiFf3nM2Lv-ZgXCNsC6ncgBnGt64zzaNpH4EyLezp2EB",
    lock = "https://discord.com/api/webhooks/1537025705253273630/Liq5f2kViSfCsjRJtNQIhv6kwsDyCUmrwLSG2VRGBg6w2NIp101Hi9c-qOFVPLIZnxJL",
    champ = "https://discord.com/api/webhooks/1537025949416300575/Dfi004PWHGK1RBkYLtOFxXrT5mq_g8aQFFtk5RD-_BwKBl6X_1U-RtK6J43ROrMugPhv",
    pull = "https://discord.com/api/webhooks/1537082113139015820/zn3PmBq_tZ6O3lF3YQzDfWAPKhs4iLM_GMs_C-urmUP-C_eMpMc5AGAdSdcdps0B7hQk",
}

local colors = { "`1", "`2", "`3", "`4", "`5", "`6", "`8", "`9", "`#", "`b", "`c", "`q", "`t", "`r", "`s", "`^", "`@", "`p" }

--#endregion
--#region 07. DIALOG THEME ENGINE & CUSTOM DIALOGS
-- ============================================================================
-- 07. DIALOG THEME ENGINE & CUSTOM DIALOGS ===================================
-- Disimpan dalam table global DialogTheme agar tidak memakan slot local variable Lua (Limit 200)
-- ============================================================================
DialogTheme = {
    palettes = {
        -- 🌸 Pastel Themes (Soft, aesthetic & translucent with Alpha 140)
        pinkpastel      = { name = "Pink Pastel",          code = "`p", icon = 510,  border = "255,192,203,255", bg = "255,192,203,140" },
        orangepastel    = { name = "Orange Pastel",        code = "`6", icon = 512,  border = "255,218,185,255", bg = "255,218,185,140" },
        yellowpastel    = { name = "Yellow Pastel",        code = "`9", icon = 514,  border = "255,255,224,255", bg = "255,255,224,140" },
        greenpastel     = { name = "Green Pastel",         code = "`2", icon = 516,  border = "144,238,144,255", bg = "144,238,144,140" },

        -- 🌊 Cool Pastel Themes (Translucent with Alpha 140)
        aquapastel      = { name = "Aqua Pastel",          code = "`c", icon = 518,  border = "175,238,238,255", bg = "175,238,238,140" },
        bluepastel      = { name = "Blue Pastel",          code = "`3", icon = 520,  border = "173,216,230,255", bg = "173,216,230,140" },
        purplepastel    = { name = "Purple Pastel",        code = "`#", icon = 522,  border = "221,160,221,255", bg = "221,160,221,140" },

        -- 🌙 Dark Themes (Deep contrast with Alpha 160)
        darkred         = { name = "Dark Red",             code = "`4", icon = 2014, border = "139,0,0,255",     bg = "70,0,0,160"     },
        darkgrey        = { name = "Dark Grey",            code = "`7", icon = 2012, border = "100,100,100,255", bg = "45,45,45,160"   },
        darkorange      = { name = "Dark Orange",          code = "`6", icon = 2016, border = "180,90,0,255",    bg = "80,40,0,160"    },
        darkyellow      = { name = "Dark Yellow",          code = "`9", icon = 2018, border = "165,140,0,255",   bg = "75,60,0,160"    },
        darkgreen       = { name = "Dark Green",           code = "`2", icon = 2020, border = "0,120,70,255",    bg = "0,50,28,160"    },
        darkaqua        = { name = "Dark Aqua",            code = "`c", icon = 2022, border = "0,120,120,255",   bg = "0,50,50,160"    },
        darkblue        = { name = "Dark Blue",            code = "`3", icon = 2024, border = "35,75,150,255",   bg = "12,30,80,160"   },
        darkpurple      = { name = "Dark Purple",          code = "`#", icon = 2026, border = "110,60,150,255",  bg = "45,20,80,160"   },
        darkbrown       = { name = "Dark Brown",           code = "`o", icon = 2028, border = "110,75,45,255",   bg = "55,35,18,160"   },

        -- 🧱 Classic Block Themes (Translucent Alpha 150)
        classicgrey     = { name = "Classic Grey",         code = "`7", icon = 164,  border = "160,160,160,255", bg = "120,120,120,150" },
        classicblack    = { name = "Classic Black",        code = "`0", icon = 166,  border = "70,70,70,255",    bg = "20,20,20,150"   },
        classicwhite    = { name = "Classic White",        code = "`w", icon = 168,  border = "255,255,255,255", bg = "230,230,230,160" },
        classicred      = { name = "Classic Red",          code = "`4", icon = 170,  border = "220,70,70,255",   bg = "170,35,35,150"  },
        classicorange   = { name = "Classic Orange",       code = "`6", icon = 172,  border = "235,145,45,255",  bg = "185,95,20,150"  },
        classicyellow   = { name = "Classic Yellow",       code = "`9", icon = 174,  border = "245,220,70,255",  bg = "195,170,25,150" },
        classicgreen    = { name = "Classic Green",        code = "`2", icon = 176,  border = "90,200,90,255",   bg = "45,145,45,150"  },
        classicaqua     = { name = "Classic Aqua",         code = "`c", icon = 178,  border = "75,210,210,255",  bg = "30,150,150,150" },
        classicblue     = { name = "Classic Blue",         code = "`3", icon = 180,  border = "85,140,230,255",  bg = "40,85,180,150"  },
        classicpurple   = { name = "Classic Purple",       code = "`#", icon = 182,  border = "165,105,220,255", bg = "110,55,170,150" },
        classicbrown    = { name = "Classic Brown",        code = "`o", icon = 184,  border = "165,115,70,255",  bg = "110,70,35,150"  },
    },
    randomKeys = {
        "pinkpastel","orangepastel","yellowpastel","greenpastel",
        "aquapastel","bluepastel","purplepastel",
        "darkred","darkgrey","darkorange","darkyellow","darkgreen","darkaqua","darkblue","darkpurple","darkbrown",
        "classicwhite","classicred","classicgreen","classicaqua","classicblue","classicpurple"
    },
    valid  = {
        default=true, random=true,
        pinkpastel=true, orangepastel=true, yellowpastel=true, greenpastel=true,
        aquapastel=true, bluepastel=true, purplepastel=true,
        darkred=true, darkgrey=true, darkorange=true, darkyellow=true, darkgreen=true, darkaqua=true, darkblue=true, darkpurple=true, darkbrown=true,
        classicgrey=true, classicblack=true, classicwhite=true, classicred=true, classicorange=true, classicyellow=true, classicgreen=true, classicaqua=true, classicblue=true, classicpurple=true, classicbrown=true,
        -- Backward-compat keys
        pastel_pink=true, pastel_mint=true, pastel_lavender=true, pastel_sky=true, pastel_peach=true, pastel_butter=true,
        green=true, yellow=true, cyan=true, purple=true, pink=true, orange=true, red=true, dark=true
    },
    alias  = {
        blue="classicblue", gt="default", original="default", reset="default",
        hijau="greenpastel", kuning="yellowpastel", ungu="purplepastel", merah="classicred", hitam="classicblack", aqua="aquapastel",
        -- Pastel aliases
        pinkpastel="pinkpastel", pastel_pink="pinkpastel", sakura="pinkpastel", pink="pinkpastel", pastelpink="pinkpastel",
        orangepastel="orangepastel", pastel_orange="orangepastel", peach="orangepastel", pastel_peach="orangepastel", orange="orangepastel",
        yellowpastel="yellowpastel", pastel_yellow="yellowpastel", butter="yellowpastel", pastel_butter="yellowpastel", cream="yellowpastel", yellow="yellowpastel",
        greenpastel="greenpastel", pastel_green="greenpastel", mint="greenpastel", pastel_mint="greenpastel", pastelgreen="greenpastel", green="greenpastel",
        aquapastel="aquapastel", pastel_aqua="aquapastel", cyan="aquapastel",
        bluepastel="bluepastel", pastel_blue="bluepastel", sky="bluepastel", pastel_sky="bluepastel",
        purplepastel="purplepastel", pastel_purple="purplepastel", lavender="purplepastel", pastel_lavender="purplepastel", purple="purplepastel",
        -- Dark aliases
        dark="darkgrey", dark_grey="darkgrey", dark_red="darkred", dark_blue="darkblue", dark_green="darkgreen"
    },
    labels = {
        default         = "Default GT Blue (Original)",
        random          = "Random - Cycles Every Dialog",
        pinkpastel      = "Pastel Sakura Pink",
        orangepastel    = "Pastel Warm Peach",
        yellowpastel    = "Pastel Butter Cream",
        greenpastel     = "Pastel Mint Green",
        aquapastel      = "Pastel Aqua Neon",
        bluepastel      = "Pastel Sky Blue",
        purplepastel    = "Pastel Royal Lavender",
        darkred         = "Dark Red",
        darkgrey        = "Dark Grey",
        darkorange      = "Dark Orange",
        darkyellow      = "Dark Yellow",
        darkgreen       = "Dark Green",
        darkaqua        = "Dark Aqua",
        darkblue        = "Dark Blue",
        darkpurple      = "Dark Purple",
        darkbrown       = "Dark Brown",
        classicgrey     = "Classic Grey",
        classicblack    = "Classic Black",
        classicwhite    = "Classic White",
        classicred      = "Classic Red",
        classicorange   = "Classic Orange",
        classicyellow   = "Classic Yellow",
        classicgreen    = "Classic Green",
        classicaqua     = "Classic Aqua",
        classicblue     = "Classic Blue",
        classicpurple   = "Classic Purple",
        classicbrown    = "Classic Brown",
        -- Backward-compat labels
        pastel_pink     = "Pastel Sakura Pink",
        pastel_mint     = "Pastel Mint Green",
        pastel_lavender = "Pastel Royal Lavender",
        pastel_sky      = "Pastel Sky Blue",
        pastel_peach    = "Pastel Warm Peach",
        pastel_butter   = "Pastel Butter Cream"
    },
}

function DialogTheme.cleanTags(dialog)
    if not dialog or dialog == "" then return "" end
    local clean = dialog:gsub("^set_border_color|[^\r\n]*\r?\n?", "")
                        :gsub("^set_bg_color|[^\r\n]*\r?\n?", "")
                        :gsub("^set_default_color|[^\r\n]*\r?\n?", "")
                        :gsub("\nset_border_color|[^\r\n]*", "")
                        :gsub("\nset_bg_color|[^\r\n]*", "")
    return clean
end

function DialogTheme.wrap(dialog, theme_override)
    if not dialog or dialog == "" then return dialog end
    local clean = DialogTheme.cleanTags(dialog)
    local theme = tostring(theme_override or (state and state.dialog_theme) or "default"):lower()
    theme = DialogTheme.alias[theme] or theme

    if theme == "default" or theme == "" or not DialogTheme.valid[theme] then
        return clean
    end

    local palette
    if theme == "random" then
        palette = DialogTheme.palettes[ DialogTheme.randomKeys[math.random(1, #DialogTheme.randomKeys)] ]
    else
        palette = DialogTheme.palettes[theme]
    end

    if not palette then
        return clean
    end

    local themedDialog = clean:gsub("`4%->", palette.code .. "->")
    return string.format("set_default_color|%s|\n%s\nset_border_color|%s|\nset_bg_color|%s|\n",
        palette.code or "`w", themedDialog, palette.border, palette.bg)
end

function DialogTheme.showPicker()
    local lines = {
        "text_scaling_string|jjjjjjjjjjjjjjjjjjjjjjjjjjjj|",
        "add_label_with_icon|big|`oChange Dialog Color|left|14898|",
        "add_spacer|small|",
        "add_textbox|`7Select a new theme for your dialog borders and backgrounds. Changes apply globally!|",
        "add_spacer|small|",
        "add_label_with_icon|small|`pPastel Themes|left|510|",
        "add_spacer|small|",
        "add_button_with_icon|pinkpastel|`pPink Pastel|staticBlueFrame|510||",
        "add_button_with_icon|orangepastel|`6Orange Pastel|staticBlueFrame|512||",
        "add_button_with_icon|yellowpastel|`9Yellow Pastel|staticBlueFrame|514||",
        "add_button_with_icon|greenpastel|`2Green Pastel|staticBlueFrame|516||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_spacer|small|",
        "add_label_with_icon|small|`cCool Pastel Themes|left|10110|",
        "add_spacer|small|",
        "add_button_with_icon|aquapastel|`cAqua Pastel|staticBlueFrame|518||",
        "add_button_with_icon|bluepastel|`3Blue Pastel|staticBlueFrame|520||",
        "add_button_with_icon|purplepastel|`#Purple Pastel|staticBlueFrame|522||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_spacer|small|",
        "add_label_with_icon|small|`4Dark Themes|left|298|",
        "add_spacer|small|",
        "add_button_with_icon|darkred|`4Dark Red|staticBlueFrame|2014||",
        "add_button_with_icon|darkgrey|`7Dark Grey|staticBlueFrame|2012||",
        "add_button_with_icon|darkorange|`6Dark Orange|staticBlueFrame|2016||",
        "add_button_with_icon|darkyellow|`9Dark Yellow|staticBlueFrame|2018||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_button_with_icon|darkgreen|`2Dark Green|staticBlueFrame|2020||",
        "add_button_with_icon|darkaqua|`cDark Aqua|staticBlueFrame|2022||",
        "add_button_with_icon|darkblue|`3Dark Blue|staticBlueFrame|2024||",
        "add_button_with_icon|darkpurple|`#Dark Purple|staticBlueFrame|2026||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_button_with_icon|darkbrown|`oDark Brown|staticBlueFrame|2028||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_spacer|small|",
        "add_label_with_icon|small|`9Classic Block Themes|left|164|",
        "add_spacer|small|",
        "add_button_with_icon|classicgrey|`7Grey|staticBlueFrame|164||",
        "add_button_with_icon|classicblack|`0Black|staticBlueFrame|166||",
        "add_button_with_icon|classicwhite|`wWhite|staticBlueFrame|168||",
        "add_button_with_icon|classicred|`4Red|staticBlueFrame|170||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_button_with_icon|classicorange|`6Orange|staticBlueFrame|172||",
        "add_button_with_icon|classicyellow|`9Yellow|staticBlueFrame|174||",
        "add_button_with_icon|classicgreen|`2Green|staticBlueFrame|176||",
        "add_button_with_icon|classicaqua|`cAqua|staticBlueFrame|178||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_button_with_icon|classicblue|`3Blue|staticBlueFrame|180||",
        "add_button_with_icon|classicpurple|`#Purple|staticBlueFrame|182||",
        "add_button_with_icon|classicbrown|`oBrown|staticBlueFrame|184||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_spacer|small|",
        "add_label_with_icon|small|`eSystem Options|left|758|",
        "add_spacer|small|",
        "add_button_with_icon|resetdefault|`4Reset Default GT|staticBlueFrame|340||",
        "add_button_with_icon|randomtheme|`bRandom Cycle|staticBlueFrame|758||",
        "add_button_with_icon||END_LIST|noflags|0||",
        "add_spacer|small|",
        "add_quick_exit||",
        "end_dialog|changedialogcolor|Close||"
    }

    local d = table.concat(lines, "\n")
    SendVariantList({ [0] = "OnDialogRequest", [1] = DialogTheme.wrap(d) })
end

-- Alias backward-compat untuk semua fungsi lama yang masih panggil wrapRed
function wrapRed(dialog) return DialogTheme.wrap(dialog) end

-- ==========================================
-- FUNGSI BANTU UNTUK ALIAS (harus didefinisikan sebelum digunakan)
-- ==========================================
local function cleanCmdInput(val)
    if not val then return "" end
    local clean = tostring(val):gsub("^%s*", ""):gsub("%s*$", ""):gsub("^/+", "")
    if clean == "0" then return "" end
    return clean:lower()
end

local function parseCustomDropAliases(aliasesStr)
    local aliases = {}
    for pair in tostring(aliasesStr):gmatch("([^;]+)") do
        local alias, target = pair:match("^%s*([^=]+)%s*=%s*(.-)%s*$")
        if alias and target and alias ~= "" and target ~= "" then
            alias = cleanCmdInput(alias)
            target = cleanCmdInput(target)
            if alias ~= "" and target ~= "" then
                aliases[alias] = target
            end
        end
    end
    return aliases
end

local function getCurrentDropCmd(target)
    local aliases = parseCustomDropAliases(state.custom_drop_aliases)
    for alias, t in pairs(aliases) do
        if t == target then
            return alias
        end
    end
    return target
end

local function buildAliasList()
    local aliases = parseCustomDropAliases(state.custom_drop_aliases)
    local listStr = ""
    local orderedTargets = { "dw", "dd", "db", "di" }
    local dropInfo = {
        dw = { name = "`9World Lock (WL)", def = "dw" },
        dd = { name = "`cDiamond Lock (DL)", def = "dd" },
        db = { name = "`eBlue Gem Lock (BGL)", def = "db" },
        di = { name = "`bBlack Gem Lock (BGLK)", def = "di" },
    }
    
    local hasCustom = false
    local processed = {}
    
    -- Fixed sequence: WL -> DL -> BGL -> Black Gem Lock
    for _, target in ipairs(orderedTargets) do
        for alias, t in pairs(aliases) do
            if t == target then
                local info = dropInfo[target]
                local lockTitle = info and info.name or ("`2/" .. target)
                local origStatus = (state.disabled_commands and state.disabled_commands[target]) and "`4[Original /" .. target .. " Disabled]`w" or "`2[Original /" .. target .. " Active]`w"
                listStr = listStr .. "add_textbox|`4* `2/" .. alias .. " `w-> Drop " .. lockTitle .. " " .. origStatus .. "|left|\n"
                hasCustom = true
                processed[alias] = true
            end
        end
    end
    
    -- Other aliases if any
    for alias, target in pairs(aliases) do
        if not processed[alias] then
            local info = dropInfo[target]
            local lockTitle = info and info.name or ("`2/" .. target)
            local origStatus = (state.disabled_commands and state.disabled_commands[target]) and "`4[Original /" .. target .. " Disabled]`w" or "`2[Original /" .. target .. " Active]`w"
            listStr = listStr .. "add_textbox|`4* `2/" .. alias .. " `w-> Drop " .. lockTitle .. " " .. origStatus .. "|left|\n"
            hasCustom = true
        end
    end
    
    if not hasCustom then
        listStr = "add_textbox|`7No custom aliases set. All locks use default commands (`2/dw, /dd, /db, /di`7).|left|\n"
    end
    return listStr
end

local function get_current_ping()
    local ok, client = pcall(GetClient)
    if ok and client then
        if type(client.ping) == "number" then return client.ping end
        if type(client.ping) == "string" and tonumber(client.ping) then return tonumber(client.ping) end
        if type(client.ping) == "function" then
            local ok2, val = pcall(client.ping)
            if ok2 and tonumber(val) then return tonumber(val) end
        end
        if type(client.GetPing) == "function" then
            local ok2, val = pcall(client.GetPing, client)
            if ok2 and tonumber(val) then return tonumber(val) end
        end
    end
    local okP, pVal = pcall(function() return GetPing and GetPing() end)
    if okP and pVal and tonumber(pVal) then return tonumber(pVal) end
    return 0
end

local dialogs = {
    raw_opening = [[
add_label_with_icon|big| `wPROXY BY `4HELL                                                             |left|758|
add_textbox|`5Welcome back, {PLAYER_NAME}|
add_textbox|`w===========================================|
add_textbox|`2Thanks for purchase this Proxy Script|
add_textbox|`9Enjoy proxy made by `w: `4@TeamHELL |
add_textbox|`9Discord Owner `w: `c@rrezr|
add_textbox|`w===========================================|
add_label_with_icon|small|`9TIPS|left|3210|
add_textbox|`2U Can Use With /proxy or Tap Social Portal|
add_textbox|`w===========================================|
add_label_with_icon|small|`^Latest Update:|left|7074|
add_textbox|`2- Fixed Quick Drop On-Click & Renamed /sb to /bsb|
add_textbox|`2- Fixed Custom Title Sync with Show Ping & Block Adventure Dialog|
add_textbox|`2- Added Custom Multiplier Tag & Emote on Spin Bubbles|
add_textbox|`2- Fixed Shadow Farm Auto-Trigger on World Join|
add_textbox|`2- Added Hell Calculator with Colorful Keypad|
add_spacer|small|
end_dialog|cl|Enjoy|
]],

    raw_cmd = [[
text_scaling_string|jjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjj|
add_quick_exit|
add_label_with_icon|big|`cCreativePS Proxy Features`o|left|1790|
add_spacer|small|
add_label_with_icon|small|`cPlayer & Session Info:`o|left|660|
add_smalltext|`9GrowID : {GROWID}|left|
add_smalltext|`9Date / Time : `e{DATETIME}|left|
add_smalltext|`9Ping : {PING}|left|
add_smalltext|`9World : `5{WORLD}|left|
add_spacer|small|
add_label_with_icon|small|`9Team HELL Assistance & Support:`o|left|2064|
add_smalltext|`4-> `2Kitty of Legend `w(777) `4[HELL] `4[M`5E`6O`7W] `w: `c@rrezr|left|
add_smalltext|`4-> `9SEC of Legend `w(366859) `4[HELL] `4[M`5E`6O`7W] `w: `c@onlysec_|left|
add_smalltext|`4-> `9Win of Legend `w(10) `4[HELL] `c[W`3I`1N`c] `w: `c@win.store|left|
add_smalltext|`4-> `6Lumi of Legend `w(AI) `4[HELL] `c[S`3E`1C`c-`!H`cE`3L`1P`cE`3R`!] `w: `6SEC Helper AI|left|
add_spacer|small|

add_label_with_icon|small|`cSystem & Utilities:`o|left|32|
add_smalltext|`c/g `9(Shortcut for /ghost)|left|
add_smalltext|`c/rl `7& `c/re `9(Instant relog & reconnect session)|left|
add_smalltext|`c/res `7& `c/customres `9(Instant respawn & custom message dialog)|left|
add_smalltext|`c/tpd `9(Move & auto-return on punch display box)|left|
add_smalltext|`c/ping `7& `c/pingname `9(Check latency & toggle ping beside name)|left|
add_smalltext|`c/dialog `7& `c/dcolor `9(Open pastel & custom dialog theme picker)|left|
add_smalltext|`c/saveconfig `9(Save current proxy configuration manually)|left|
add_spacer|small|

add_label_with_icon|small|`cLock & Bank Management:`o|left|7188|
add_smalltext|`c/wd `2<amount> `9(Withdraw Blue Gem Lock)|left|
add_smalltext|`c/dp `2<amount> `9(Deposit Blue Gem Lock)|left|
add_smalltext|`c/blue `7& `c/black `9(Convert between BGL and Black Gem Lock)|left|
add_smalltext|`c/cb `7& `c/cv `9(Break BGL to DL & toggle auto-convert)|left|
add_smalltext|`c/sdb `9(Toggle block Super Diamond Broadcast)|left|
add_spacer|small|

add_label_with_icon|small|`cChampagne:`o|left|17070|
add_smalltext|`c/cmp `9(Toggle Consume Champagne Hotkey - Default F11)|left|
add_smalltext|`c/buychamp `9(Auto buy 100 Champagne with 20 BGL)|left|
add_smalltext|`c/am `9(Auto buy Champagne with Diamond Locks)|left|
add_smalltext|`c/ab `9(Auto buy Champagne with Blue Gems)|left|
add_spacer|small|

add_label_with_icon|small|`cDrop & Multipliers:`o|left|1796|
add_smalltext|`c/dw `7& `c/dd `7& `c/db `7& `c/di `2<amt> `9(Drop WL / DL / BGL / BGLK)|left|
add_smalltext|`c/dd3 5 `7& `c/dw2 10 `9(Multiplier drop: 3x5 DL = 15 DL)|left|
add_smalltext|`c/daw `7& `c/da `9(Drop all locks in backpack)|left|
add_smalltext|`c/setdrop `9(Open custom drop alias manager dialog)|left|
add_spacer|small|

add_label_with_icon|small|`cCasino & Game Modes:`o|left|758|
add_smalltext|`c/sspin `7& `c/spinname `9(Toggle short spin & floating spin tag)|left|
add_smalltext|`c/smodal `7& `c/minmodal `2<amt> `9(Toggle player modal & min BGL filter)|left|
add_smalltext|`c/reme `7& `c/qeme `7& `c/leme `7& `c/sleme `9(Toggle Casino game modes)|left|
add_smalltext|`c/lewa6 `7& `c/lewa7 `7& `c/agus `7& `c/agus3 `9(Toggle Lewa & Agus modes)|left|
add_spacer|small|

add_label_with_icon|small|`cWrench & Player Controls:`o|left|32|
add_smalltext|`c/wrp `7& `c/wrk `7& `c/wrb `7& `c/wof `9(Wrench pull, kick, ban, or disable)|left|
add_smalltext|`c/cpull `7& `c/customtext `9(Wrench touch pull & customize pull message)|left|
add_smalltext|`c/apt `7& `c/setapt `9(Toggle auto-pull tile scanner & multi-pos dialog)|left|
add_smalltext|`c/pos1 `9.. `c/pos6 `7& `c/resetpos `9(Set & reset tile pull positions)|left|
add_smalltext|`c/blockspam `7& `c/blocksb `7/ `c/bsb `7& `c/autoradio `9(Block spammer, SB, and radio)|left|
add_spacer|small|

add_label_with_icon|small|`cCustomization & Fun:`o|left|7206|
add_smalltext|`c/dialog `7& `c/dcolor `9(Open dialog color theme picker)|left|
add_smalltext|`c/skins `7& `c/skin `9(Open skin menu & RGB skin commands)|left|
add_smalltext|`c/saveset `7& `c/set `9(Save and equip outfit clothes set 1..5)|left|
add_smalltext|`c/enc `7& `c/enctalk `9(Toggle encrypted secret talk)|left|
add_smalltext|`c/wm `7& `c/setwm `7& `c/emote `9(Toggle & configure watermark & emotes)|left|
add_smalltext|`c/spam `9(Open auto-spammer settings menu)|left|
add_spacer|small|

add_label_with_icon|small|`cUtilities & Hotkeys:`o|left|7078|
add_smalltext|`c/logs `7& `c/log `9(Open activity logs: Spin, Typer, Drop, Collect)|left|
add_smalltext|`c/calcu `9(Calculator dialog & inline math solver)|left|
add_smalltext|`c/antilag `7& `c/al `9(Toggle anti-lag particles & shadow suppression)|left|
add_smalltext|`cShift + Click `9(Fast teleport with pathfinder)|left|
add_smalltext|`cAlt + Click `9(Instant fast kick player)|left|
add_smalltext|`cDel Key `9(Windows shortcut for Auto Pull ON/OFF)|left|
add_smalltext|`cSocial Portal `9(Android shortcut for Auto Pull ON/OFF)|left|
add_smalltext|`cHold Left Alt `9(Continuous auto pulling across pos 1-6)|left|
add_spacer|small|
end_dialog|proxy|Close||
]]
}

setmetatable(dialogs, {
    __index = function(t, k)
        if k == "cmd" then
            local pName = "Unknown"
            local okName, lp = pcall(GetLocal)
            if okName and lp and lp.name then
                pName = lp.name  -- keep original color tags
                if Filter(pName) == "" then pName = "Unknown" end
            end
            local wName = "EXIT"
            local okW, w = pcall(GetWorld)
            if okW and w and w.name and w.name ~= "" then
                wName = w.name
            end
            local pingVal = (get_current_ping and get_current_ping()) or 0
            local pingColor = (pingVal <= 60 and "`2") or (pingVal <= 120 and "`9") or "`4"
            local pingStr = pingColor .. tostring(pingVal) .. " ms"
            local dtVal = os.date("%d/%m/%Y - %H:%M:%S")

            local cmdStr = t.raw_cmd:gsub("{GROWID}", function() return pName end)
                                    :gsub("{DATETIME}", function() return dtVal end)
                                    :gsub("{PING}", function() return pingStr end)
                                    :gsub("{WORLD}", function() return wName end)
            return DialogTheme.wrap(cmdStr)
        elseif k == "opening" then
            local pName = "Player"
            local okName, lp = pcall(GetLocal)
            if okName and lp and lp.name then
                pName = Filter(lp.name)
            end
            local body = t.raw_opening:gsub("%{PLAYER_NAME%}", pName)
            return DialogTheme.wrap(body)
        end
        return rawget(t, k)
    end
})

-- ==========================================
local function ShowCustomPullDialog()
    local pullText = state.pull_msg or ""
    local kickText = state.kick_msg or ""
    local pullStatus = has_valid_chat_text(pullText) and ("`2" .. pullText) or "`4[DISABLED / EMPTY]"
    local kickStatus = has_valid_chat_text(kickText) and ("`2" .. kickText) or "`4[DISABLED / EMPTY]"
    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Custom Wrench Message Manager|left|758|
add_spacer|small|
add_textbox|`wSet custom messages sent after Wrench Pull and Wrench Kick.|left|
add_textbox|`wUse `4{name} `wto insert target player's name. (Leave empty to disable)|left|
add_textbox|`wChat command: `2/textpull <message>`w, `2/textpull off`w, `2/textpull reset|left|
add_spacer|small|
add_label|small|`9Wrench Pull Message `7(Status: ]] .. pullStatus .. [[`7):|left|
add_text_input|pullmsg_input|`9Pull Text:|]] .. pullText .. [[|100|
add_spacer|small|
add_label|small|`4Wrench Kick Message `7(Status: ]] .. kickStatus .. [[`7):|left|
add_text_input|kickmsg_input|`4Kick Text:|]] .. kickText .. [[|100|
add_spacer|small|
add_button|btn_pullmsg_save|`2Save Messages|noflags|0|0|
add_spacer|small|
add_button|btn_pullmsg_clear|`cClear / Disable Messages|noflags|0|0|
add_spacer|small|
add_button|btn_pullmsg_default|`4Restore Defaults|noflags|0|0|
add_spacer|small|
add_button|lonkback|Back|
end_dialog|pullmsg|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

-- ==========================================
local function ShowCustomRespawnDialog()
    local resText = state.respawn_msg or ""
    local resStatus = has_valid_chat_text(resText) and ("`2" .. resText) or "`4[DISABLED / EMPTY]"
    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Custom Respawn Message Manager|left|758|
add_spacer|small|
add_textbox|`wSet custom message automatically sent when you Respawn / Die in world.|left|
add_textbox|`wChat command: `2/customres`w to open this dialog anytime.|left|
add_spacer|small|
add_label|small|`9Respawn / OnKill Message `7(Status: ]] .. resStatus .. [[`7):|left|
add_text_input|resmsg_input|`9Respawn Text:|]] .. resText .. [[|100|
add_spacer|small|
add_button|btn_resmsg_save|`2Save Message|noflags|0|0|
add_spacer|small|
add_button|btn_resmsg_clear|`cClear / Disable Message|noflags|0|0|
add_spacer|small|
add_button|btn_resmsg_default|`4Restore Default|noflags|0|0|
add_spacer|small|
add_button|lonkback|Back|
end_dialog|resmsg|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

-- ==========================================
local function ShowAPTBlacklistDialog()
    local playerList = GetPlayerList() or {}
    local lp = GetLocal()
    local lpUID = lp and lp.userid or 0

    local currentBlocked = get_blacklisted_uids()
    local blockedCount = #currentBlocked

    local activeListStr = ""
    if blockedCount == 0 then
        activeListStr = "add_textbox|`7No UIDs currently blacklisted.|left|\n"
    else
        activeListStr = activeListStr .. "add_textbox|`2Total Blacklisted: `9" .. blockedCount .. " UID(s)|left|\n"
        local previewParts = {}
        for _, bUID in ipairs(currentBlocked) do
            table.insert(previewParts, "`w" .. tostring(bUID))
        end
        activeListStr = activeListStr .. "add_textbox|`eUIDs: " .. table.concat(previewParts, "`7, ") .. "|left|\n"
    end

    local onlineListStr = ""
    local onlineCount = 0
    for _, player in pairs(playerList) do
        local uid = tonumber(player.userid or player.userID or 0)
        local name = player.name or "Unknown"
        if uid and uid > 0 and uid ~= lpUID then
            local isBlocked = is_user_blacklisted(uid)
            local checked = isBlocked and 1 or 0
            local tag = isBlocked and " `4[BLOCKED]" or ""
            local safeName = tostring(name):gsub("|", ""):gsub("[\r\n]", "")
            onlineListStr = onlineListStr .. "add_checkbox|apt_cb_" .. uid .. "|" .. safeName .. " `w(`2" .. uid .. "`w)" .. tag .. "|" .. checked .. "|\n"
            onlineCount = onlineCount + 1
        end
    end

    if onlineCount == 0 then
        onlineListStr = "add_textbox|`7No other players in this world.|left|\n"
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Auto Pull Blacklist Manager|left|758|
add_spacer|small|
add_label_with_icon|small|`2Active Blacklist Status|left|3210|
]] .. activeListStr .. [[
add_small_font_button|btn_apt_deselect_all|`4Clear All Blacklist|noflags|0|0|
add_spacer|small|
add_label_with_icon|small|`9Players in World (Check to Add/Update)|left|1368|
]] .. onlineListStr .. [[
add_spacer|small|
add_small_font_button|btn_apt_select_all|`2Select All Online|noflags|0|0|
add_button|btn_apt_save|`2Add Checked to Blacklist|noflags|0|0|
add_spacer|small|
add_label_with_icon|small|`9Manual UID Management|left|2064|
add_text_input|apt_uid_input|`9Enter UID:|0|8|
add_small_font_button|btn_apt_add|`2+ Add UID|noflags|0|0|
add_small_font_button|btn_apt_remove|`4- Remove UID|noflags|0|0|
add_spacer|small|
add_button|btn_apt_back_main|`bBack to APT Menu|noflags|0|0|
end_dialog|apt_bl|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

local function get_active_apt_positions()
    local ok, world = pcall(GetWorld)
    local curWorld = (ok and world and world.name and world.name ~= "") and Filter(world.name):upper() or ""
    local active = {}
    if type(state.apt_positions) == "table" then
        for i = 1, 6 do
            local pos = state.apt_positions[i]
            if type(pos) == "table" and pos.x and pos.y then
                local posWorld = pos.world and Filter(pos.world):upper() or ""
                if posWorld == "" or curWorld == "" or posWorld == curWorld then
                    table.insert(active, { slot = i, x = pos.x, y = pos.y, world = pos.world })
                end
            end
        end
    end
    return active
end

local function set_apt_slot_pos(slot, x, y, world_name)
    slot = tonumber(slot)
    if not slot or slot < 1 or slot > 6 then return false end
    if not state.apt_positions or type(state.apt_positions) ~= "table" then
        state.apt_positions = {}
    end
    state.apt_positions[slot] = {
        x = math.floor(x),
        y = math.floor(y),
        world = world_name or GetSafeWorldName()
    }
    state.apt_setting_slot = nil
    SendTileEffect(math.floor(x) * 32 + 16, math.floor(y) * 32 + 16)
    save_config()
    return true
end

local function clear_apt_slot_pos(slot)
    slot = tonumber(slot)
    if not slot or slot < 1 or slot > 6 then return false end
    if state.apt_positions and type(state.apt_positions) == "table" then
        state.apt_positions[slot] = nil
        save_config()
        return true
    end
    return false
end

local function clear_all_apt_positions()
    state.apt_positions = {
        [1] = nil, [2] = nil, [3] = nil,
        [4] = nil, [5] = nil, [6] = nil
    }
    state.apt_setting_slot = nil
    save_config()
    return true
end

local function ShowAPTDialog()
    local apt_master = state.apt and 1 or 0
    local apt_toggle_chk = (state.apt_toggle_mode ~= false) and 1 or 0
    local apt_hold_chk = (state.apt_hold_mode ~= false) and 1 or 0
    local cur_min = tonumber(state.apt_min_modal) or 0
    local min_modal = (cur_min > 0) and tostring(cur_min) or ""
    if min_modal:find("%.0$") then min_modal = min_modal:gsub("%.0$", "") end
    local displayLabel = (cur_min > 0) and ("`2" .. min_modal .. " BGL `w(Active)") or "`4No Limit (Pull All)"
    
    local positionsListStr = ""
    local curWorld = GetSafeWorldName()
    for i = 1, 6 do
        local pos = state.apt_positions and state.apt_positions[i]
        local statusStr = "`4Not Set"
        if type(pos) == "table" and pos.x and pos.y then
            local posW = pos.world or curWorld
            local isCur = (posW:upper() == curWorld:upper()) and "`2" or "`7"
            statusStr = isCur .. "(" .. pos.x .. ", " .. pos.y .. ") `8[" .. posW .. "]"
        end
        positionsListStr = positionsListStr .. "add_textbox|`9Pos " .. i .. " : " .. statusStr .. "|left|\n"
        positionsListStr = positionsListStr .. "add_small_font_button|btn_apt_mypos_" .. i .. "|`2Set My Pos " .. i .. "|noflags|0|0|\n"
        positionsListStr = positionsListStr .. "add_small_font_button|btn_apt_touch_" .. i .. "|`cTouch to Set " .. i .. "|noflags|0|0|\n"
        positionsListStr = positionsListStr .. "add_small_font_button|btn_apt_clear_" .. i .. "|`4Clear " .. i .. "|noflags|0|0|\n"
        positionsListStr = positionsListStr .. "add_spacer|small|\n"
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Auto Pull & Multi-Position Manager|left|758|
add_spacer|small|
add_checkbox|apt_master_active|`2Master Enable Auto Pull (Tile Presence Scanner)|]] .. apt_master .. [[|
add_checkbox|apt_toggle_mode|`9Toggle Mode (For Windows): [Delete] key (ON/OFF 1x)|]] .. apt_toggle_chk .. [[|
add_checkbox|apt_social_toggle|`9Toggle Button (For Android): [Social Portal] (ON/OFF 1x)|]] .. ((state.apt_social_toggle ~= false) and 1 or 0) .. [[|
add_checkbox|apt_hold_mode|`cHold Mode: [Left Alt] key (Continuous Pull Pos 1-6)|]] .. apt_hold_chk .. [[|
add_spacer|small|
add_textbox|`9Current Active Min Modal : ]] .. displayLabel .. [[|left|
add_text_input|apt_min_modal_input|`9Min Modal (BGL):|]] .. min_modal .. [[|8|
add_spacer|small|
add_label|big|`0Target Tile Positions (Pos 1 - 6):|left|2064|
add_textbox|`wCurrent World: `2]] .. curWorld .. [[|left|
add_spacer|small|
]] .. positionsListStr .. [[
add_label_with_icon|small|`4TILE SETTING GUIDE & COMMANDS|left|3210|
add_textbox|`c* `wType `2/pos1 `w.. `2/pos6 `win chat to set to your standing tile directly.|left|
add_textbox|`c* `wType `2/pos1 touch `wto tap any tile on screen to set.|left|
add_textbox|`c* `wType `2/resetpos `wto clear all 6 positions.|left|
add_spacer|small|
add_button|btn_apt_save_all|`2CONFIRM & SAVE ALL SETTINGS|noflags|0|0|
add_button|btn_apt_reset_all_positions|`4RESET ALL 6 POSITIONS|noflags|0|0|
add_button|btn_apt_blacklist_menu|`4Manage Blacklist (UIDs)|noflags|0|0|
add_spacer|small|
add_button|lonkback|Back|
end_dialog|apt_main|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

-- ==========================================
-- FUNGSI DIALOG SETDROP (dibuat dinamis)
-- ==========================================
local function ShowSetdropDialog()
    local cur_wl = getCurrentDropCmd("dw")
    local cur_dl = getCurrentDropCmd("dd")
    local cur_bgl = getCurrentDropCmd("db")
    local cur_di = getCurrentDropCmd("di")

    local any_disabled = false
    if state.disabled_commands and (state.disabled_commands["dw"] or state.disabled_commands["dd"] or state.disabled_commands["db"] or state.disabled_commands["di"]) then
        any_disabled = true
    end
    local disable_chk = any_disabled and "1" or "0"

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`6Custom Drop Commands|left|758|
add_spacer|small|
add_textbox|`wCustomize your drop commands for quick access.|left|
add_textbox|`wDefault values: `2/dw, /dd, /db, /di|left|
add_spacer|small|
add_label_with_icon|small|`2Drop Commands Settings|left|3210|
add_spacer|small|
add_text_input|cmd_wl|`9World Lock Command:|]] .. cur_wl .. [[|5|
add_textbox|`9Current: `2/]] .. cur_wl .. [[|left|
add_spacer|small|
add_text_input|cmd_dl|`9Diamond Lock Command:|]] .. cur_dl .. [[|5|
add_textbox|`9Current: `2/]] .. cur_dl .. [[|left|
add_spacer|small|
add_text_input|cmd_bgl|`9Blue Gem Lock Command:|]] .. cur_bgl .. [[|5|
add_textbox|`9Current: `2/]] .. cur_bgl .. [[|left|
add_spacer|small|
add_text_input|cmd_bglk|`9Black Gem Lock Command:|]] .. cur_di .. [[|5|
add_textbox|`9Current: `2/]] .. cur_di .. [[|left|
add_spacer|small|
add_checkbox|disable_original|`4Disable original commands|]] .. disable_chk .. [[|
add_spacer|small|
add_button|btn_apply_alias|`2Apply Commands|noflags|0|0|
add_button|btn_restore_alias|`9Restore Defaults|noflags|0|0|
add_spacer|small|
add_label|big|`9Current Aliases:|left|2064|
]] .. buildAliasList() .. [[
add_spacer|small|
add_label_with_icon|small|`4HELL PROXY - ALIAS RULES & TIPS|left|3210|
add_textbox|`c* `wType shortcut names without slashes or spaces (e.g. `2wl `wcreates `2/wl`w).|left|
add_textbox|`c* `wMake sure your alias doesn't clash with standard commands in `2/proxy`w.|left|
add_textbox|`c* `wEnable `4Disable `wto mute default commands and use your custom shortcuts exclusively.|left|
add_spacer|small|
add_button|lonkback|Back|
end_dialog|setdrop|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

-- ==========================================
-- FUNGSI DIALOG WATERMARK MANAGER
-- ==========================================
local function ShowFixedEmotesDialog()
    local selectedMap = {}
    for _, em in ipairs(state.wm_selected_emotes or {}) do
        selectedMap[em] = true
    end

    local listStr = ""
    for i, em in ipairs(EMOJI_VALUES) do
        local displayName = em:gsub("[%(%)]", "")
        local isChk = selectedMap[em] and 1 or 0
        listStr = listStr .. "add_checkbox|cb_em_" .. i .. "|`w" .. displayName .. "|" .. isChk .. "|\n"
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Select Fixed / Rotating Emotes|left|7074|
add_spacer|small|
add_textbox|`c* `wCheck `21 emote `wfor a permanent single fixed emote.|left|
add_textbox|`c* `wCheck `2multiple emotes `wto auto-rotate between them each chat!|left|
add_textbox|`c* `wUncheck all if you do not want any emote displayed.|left|
add_spacer|small|
add_label_with_icon|small|`2Available Emotes List:|left|3210|
]] .. listStr .. [[
add_spacer|small|
add_small_font_button|btn_select_all_emotes|`2Select All|noflags|0|0|
add_small_font_button|btn_deselect_all_emotes|`4Deselect All|noflags|0|0|
add_spacer|small|
add_button|btn_save_fixed_emotes|`2Save Selected Emotes|noflags|0|0|
add_button|btn_back_to_emote_menu|`bBack to Emote Settings|noflags|0|0|
end_dialog|fixed_emotes|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

local function ShowWatermarkEmoteDialog()
    local curName = state.watermark_name or "HELL"
    local curColor = resolveColorCode(state.watermark_color or "4")
    local curEmote = get_current_watermark_emote(false)
    local emotePart = (curEmote and curEmote ~= "") and (curEmote .. " ") or ""
    local preview = ""
    local wmActive = (state.watermark == true)
    local emActive = (state.wm_emote_enabled == true)
    if wmActive and emActive then
        preview = "`" .. curColor .. "[@" .. curName .. "] " .. emotePart .. "`w: Hello World / Proxy Team HELL"
    elseif wmActive and not emActive then
        preview = "`" .. curColor .. "[@" .. curName .. "] `w: Hello World / Proxy Team HELL"
    elseif not wmActive and emActive then
        preview = emotePart .. "`w: Hello World / Proxy Team HELL"
    else
        preview = "`wHello World / Proxy Team HELL (Normal Chat)"
    end

    local isEnabled = (state.wm_emote_enabled == true) and 1 or 0
    local isFixed = (state.wm_emote_mode ~= "random") and 1 or 0
    local isRandom = (state.wm_emote_mode == "random") and 1 or 0

    local list = state.wm_selected_emotes or {}
    local selectionDesc = ""
    if state.wm_emote_mode == "random" then
        selectionDesc = "`2Randomize Mode `w(Picks from all 60 emojis)"
    else
        if #list == 0 then
            selectionDesc = "`4None selected `w(No emote displayed)"
        elseif #list == 1 then
            selectionDesc = "`2Fixed Emote: `w" .. list[1]
        else
            selectionDesc = "`2Rotating (" .. #list .. " Emotes): `w" .. table.concat(list, " ")
        end
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Watermark Emote Settings|left|7074|
add_spacer|small|
add_textbox|`wConfigure emote displayed next to your watermark tag.|left|
add_spacer|small|
add_label_with_icon|small|`2Live Preview:|left|3210|
add_textbox|]] .. preview .. [[|left|
add_spacer|small|
add_checkbox|wm_emote_enable_chk|`2Enable Emote in Watermark|]] .. isEnabled .. [[|
add_spacer|small|
add_label|big|`9Select Emote Mode:|left|2064|
add_checkbox|wm_emote_fixed_mode|`wFixed / Custom Selected Emotes|]] .. isFixed .. [[|
add_checkbox|wm_emote_random_mode|`wRandomize Emote|]] .. isRandom .. [[|
add_spacer|small|
add_textbox|`9Current Active Emotes: ]] .. selectionDesc .. [[|left|
add_spacer|small|
add_button|btn_open_fixed_emotes|`cChoose Fixed / Rotating Emotes List|noflags|0|0|
add_spacer|small|
add_button|btn_save_wm_emote|`2Save Emote Settings|noflags|0|0|
add_button|btn_back_to_wm|`bBack to Watermark Settings|noflags|0|0|
end_dialog|wm_emote_menu|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

local function ShowWatermarkDialog()
    local curName = state.watermark_name or "HELL"
    local curColor = resolveColorCode(state.watermark_color or "4")
    local curEmote = get_current_watermark_emote(false)
    local emotePart = (curEmote and curEmote ~= "") and (curEmote .. " ") or ""
    local preview = ""
    local wmActive = (state.watermark == true)
    local emActive = (state.wm_emote_enabled == true)
    if wmActive and emActive then
        preview = "`" .. curColor .. "[@" .. curName .. "] " .. emotePart .. "`w: Hello World / Proxy Team HELL"
    elseif wmActive and not emActive then
        preview = "`" .. curColor .. "[@" .. curName .. "] `w: Hello World / Proxy Team HELL"
    elseif not wmActive and emActive then
        preview = emotePart .. "`w: Hello World / Proxy Team HELL"
    else
        preview = "`wHello World / Proxy Team HELL (Normal Chat)"
    end
    local wm_status = state.watermark and 1 or 0

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Watermark Settings Manager|left|7074|
add_spacer|small|
add_textbox|`wSet custom watermark name prefix and chat color tag for your proxy.|left|
add_textbox|`wEvery message sent will automatically display your custom watermark tag.|left|
add_spacer|small|
add_label_with_icon|small|`2Live Preview:|left|3210|
add_textbox|]] .. preview .. [[|left|
add_spacer|small|
add_checkbox|wm_active_chk|`2Enable Watermark in Chat|]] .. wm_status .. [[|
add_spacer|small|
add_label|big|`9Watermark Text & Color Settings:|left|2064|
add_text_input|wm_name_input|`9Watermark Name:|]] .. curName .. [[|15|
add_text_input|wm_color_input|`9Color (Letter/Number):|]] .. curColor .. [[|5|
add_spacer|small|
add_button|btn_wm_save|`2Save Watermark|noflags|0|0|
add_button|btn_wm_default|`4Restore Default|noflags|0|0|
add_spacer|small|
add_button|btn_open_wm_emote|`cWatermark Emotes Settings|noflags|0|0|
add_spacer|small|
add_label_with_icon|small|`4COLOR CODES GUIDE (No Backtick Needed)|left|3210|
add_textbox|`44 `w= For Red Colour|left|
add_textbox|`cc `w= For Cyan Colour|left|
add_textbox|`## `w= For Purple Colour|left|
add_spacer|small|
add_label_with_icon|small|`4HELL PROXY - WATERMARK TIPS|left|3210|
add_textbox|`c* `wType letter/number directly without backtick into the Color field.|left|
add_textbox|`c* `wType `2/wm `wto quickly toggle watermark ON/OFF anytime in chat.|left|
add_spacer|small|
add_button|lonkback|Back|
end_dialog|wm_manager|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

--#endregion
--#region 08. CONFIG MANAGER (Serialization, Save & Load)
-- ============================================================================
-- 08. CONFIG MANAGER (Serialization, Save & Load) =============================
-- ============================================================================
do
local LOG_STATE_KEYS = {
    "derop_dialog",
    "kolek_dialog",
    "faker_dialog",
    "spins_dialog",
    "pull_dialog",
}

local LOG_STATE_KEY_SET = {}
for _, k in ipairs(LOG_STATE_KEYS) do
    LOG_STATE_KEY_SET[k] = true
end

local function serialize_string_safe(s)
    s = tostring(s or "")
    local escaped = s:gsub('[%z\1-\31\127\\"]', function(c)
        if c == "\\" then return "\\\\"
        elseif c == '"' then return '\\"'
        elseif c == "\n" then return "\\n"
        elseif c == "\r" then return "\\r"
        elseif c == "\t" then return "\\t"
        else return string.format("\\%03d", string.byte(c))
        end
    end)
    return '"' .. escaped .. '"'
end

local function is_finite_number(n)
    return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end

local function serialize_value(v, indent, visited)
    indent = indent or ""
    visited = visited or {}
    local t = type(v)
    if t == "nil" then
        return "nil"
    elseif t == "string" then
        return serialize_string_safe(v)
    elseif t == "boolean" then
        return tostring(v)
    elseif t == "number" then
        if not is_finite_number(v) then
            return "0"
        end
        return tostring(v)
    elseif t == "table" then
        if visited[v] then
            return "{}"
        end
        visited[v] = true
        local items = {}
        for k, val in pairs(v) do
            local vt = type(val)
            if vt == "string" or vt == "number" or vt == "boolean" or vt == "table" then
                local key_str = nil
                local kt = type(k)
                if kt == "string" then
                    key_str = "[" .. serialize_string_safe(k) .. "]"
                elseif kt == "number" and is_finite_number(k) then
                    key_str = "[" .. tostring(k) .. "]"
                elseif kt == "boolean" then
                    key_str = "[" .. tostring(k) .. "]"
                end
                if key_str then
                    local val_str = serialize_value(val, indent .. "  ", visited)
                    table.insert(items, indent .. "  " .. key_str .. " = " .. val_str)
                end
            end
        end
        visited[v] = nil
        if #items == 0 then
            return "{}"
        end
        table.sort(items)
        return "{\n" .. table.concat(items, ",\n") .. "\n" .. indent .. "}"
    else
        return "nil"
    end
end

local active_config_path = nil
local active_logs_path = nil
local config_save_blocked = false
local is_saving_config = false
local save_config_queued = false
local is_saving_logs = false
local save_logs_queued = false

local function get_config_paths(filename)
    local fname = filename or "PRIVCONFIG.txt"
    local paths = {}
    local seen = {}
    local function add_path(p)
        if type(p) == "string" and p ~= "" and not seen[p] then
            seen[p] = true
            table.insert(paths, p)
        end
    end

    if fname == "PRIVCONFIG.txt" and active_config_path then
        add_path(active_config_path)
    elseif fname == "PRIVLOGS.txt" then
        if active_logs_path then
            add_path(active_logs_path)
        end
        if active_config_path then
            local dir, sep = active_config_path:match("^(.*)([\\/])[^\\/]+$")
            if dir and sep then
                add_path(dir .. sep .. "PRIVLOGS.txt")
            else
                add_path("PRIVLOGS.txt")
            end
        end
    end

    local hasDynamicWinPath = false
    -- 1. Windows PC: %LOCALAPPDATA%\Growtopia\scripts\<fname>
    local okEnv, localAppData = pcall(os.getenv, "LOCALAPPDATA")
    if okEnv and localAppData and localAppData ~= "" then
        add_path(localAppData .. "\\Growtopia\\scripts\\" .. fname)
        add_path(localAppData .. "\\Growtopia\\" .. fname)
        hasDynamicWinPath = true
    end

    local okUser, userProfile = pcall(os.getenv, "USERPROFILE")
    if okUser and userProfile and userProfile ~= "" then
        add_path(userProfile .. "\\AppData\\Local\\Growtopia\\scripts\\" .. fname)
        hasDynamicWinPath = true
    end

    if not hasDynamicWinPath then
        add_path("C:\\Users\\ACER\\AppData\\Local\\Growtopia\\scripts\\" .. fname)
    end

    -- 2. Android paths
    add_path("/storage/emulated/0/Android/media/com.rtsoft.growtopia/scripts/" .. fname)
    add_path("/storage/emulated/0/Android/data/com.rtsoft.growtopia/files/scripts/" .. fname)
    add_path("/storage/emulated/0/Growtopia/scripts/" .. fname)
    add_path("/storage/emulated/0/PRIV" .. (fname == "PRIVLOGS.txt" and "LOGS.txt" or "CONFIG.txt"))
    add_path("/sdcard/" .. fname)

    -- 3. Relative fallbacks
    add_path("scripts/" .. fname)
    add_path(fname)
    if fname == "PRIVCONFIG.txt" then
        add_path("PRIVCONFIG")
    end

    return paths
end

local function compile_lua_chunk(str)
    if type(str) ~= "string" or str == "" then return nil end
    if str:find("%z") then return nil end
    if type(loadstring) == "function" then
        local ok, fn = pcall(loadstring, str)
        if ok and type(fn) == "function" then
            if type(setfenv) == "function" then
                pcall(setfenv, fn, {})
            end
            return fn
        end
    end
    if type(load) == "function" then
        local ok, fn = pcall(load, str, "privcfg", "t", {})
        if ok and type(fn) == "function" then
            return fn
        end
        local ok2, fn2 = pcall(load, str)
        if ok2 and type(fn2) == "function" then
            return fn2
        end
    end
    return nil
end

local function compile_and_eval_table(content)
    local chunk = compile_lua_chunk(content)
    if not chunk then return nil end
    local okExec, res = pcall(chunk)
    if okExec and type(res) == "table" then
        return res
    end
    return nil
end

local function read_file_all(path)
    if type(io) ~= "table" or type(io.open) ~= "function" then return nil end
    local ok, f = pcall(io.open, path, "r")
    if not ok or not f then return nil end
    local okRead, content = pcall(function() return f:read("*all") end)
    pcall(function() f:close() end)
    if not okRead then return nil end
    return content
end

local function write_file_raw(path, content)
    if type(io) ~= "table" or type(io.open) ~= "function" then return false end
    local ok, f = pcall(io.open, path, "w")
    if not ok or not f then return false end
    local okWrite = pcall(function()
        f:write(content)
        if type(f.flush) == "function" then
            f:flush()
        end
    end)
    local okClose = pcall(function() f:close() end)
    return (okWrite and okClose) and true or false
end

local function try_atomic_rename(src, dst)
    if type(os) ~= "table" or type(os.rename) ~= "function" then return false end
    local ok1, r1 = pcall(os.rename, src, dst)
    if ok1 and r1 then return true end
    if type(os.remove) == "function" then
        pcall(os.remove, dst)
        local ok2, r2 = pcall(os.rename, src, dst)
        if ok2 and r2 then return true end
    end
    return false
end

local function write_lua_table_atomic(target_path, tbl_data)
    if type(tbl_data) ~= "table" then return false end
    local content = "return " .. serialize_value(tbl_data, "") .. "\n"
    if not compile_and_eval_table(content) then
        return false
    end

    local tmpPath = target_path .. ".tmp"
    local bakPath = target_path .. ".bak"

    -- 1. Tulis & verifikasi ke .tmp lebih dulu (file utama sama sekali belum disentuh)
    if not write_file_raw(tmpPath, content) then
        return false
    end
    local tmpVerify = read_file_all(tmpPath)
    if tmpVerify ~= content then
        if type(os) == "table" and type(os.remove) == "function" then
            pcall(os.remove, tmpPath)
        end
        return false
    end

    -- 2. Selamatkan isi file utama yang masih sehat ke .bak sebelum swap
    local existing = read_file_all(target_path)
    local hadValidExisting = false
    if existing and existing ~= "" and compile_and_eval_table(existing) then
        hadValidExisting = true
        write_file_raw(bakPath, existing)
    end

    -- 3. Swap .tmp -> target_path (fallback ke direct write kalau os.rename dibatasi sandbox / terkunci tab lain)
    local swapped = try_atomic_rename(tmpPath, target_path)
    if not swapped or read_file_all(target_path) ~= content then
        local wroteDirect = write_file_raw(target_path, content)
        if type(os) == "table" and type(os.remove) == "function" then
            pcall(os.remove, tmpPath)
        end
        if not wroteDirect then
            return false
        end
    end

    -- 4. Kalau ini file baru pertama kali dibuat, langsung buatkan .bak juga
    if not hadValidExisting then
        local curBak = read_file_all(bakPath)
        if not curBak or not compile_and_eval_table(curBak) then
            write_file_raw(bakPath, content)
        end
    end

    return true
end

local function normalize_uid_flag_map(tbl)
    local normalized = {}
    if type(tbl) == "table" then
        for k, v in pairs(tbl) do
            local numKey = tonumber(k)
            local numVal = tonumber(v)
            if numKey and numKey > 0 and v == true then
                normalized[math.floor(numKey)] = true
            elseif numVal and numVal > 0 and type(k) == "number" then
                normalized[math.floor(numVal)] = true
            end
        end
    end
    return normalized
end

local function normalize_uid_name_map(tbl)
    local normalized = {}
    if type(tbl) == "table" then
        for k, v in pairs(tbl) do
            local numKey = tonumber(k)
            if numKey and numKey > 0 and type(v) == "string" and v ~= "" then
                normalized[math.floor(numKey)] = v
            end
        end
    end
    return normalized
end

local function get_clean_config_state()
    local clean = {}
    local ignoreKeys = {
        spam_active = true,
        activity_autobuy = true, -- runtime state, selalu paksa false di config
        activity_silent = true,  -- runtime flag, jangan dipersist
        gems_balance = true,     -- cache runtime per-sesi (basi saat ganti akun), jangan dipersist
        tax_credits = true,      -- cache runtime per-sesi (basi saat ganti akun), jangan dipersist
        buybgl_pending = true,   -- marker runtime sementara, jangan dipersist
        buydl_pending = true,    -- marker runtime sementara, jangan dipersist
        convert_gtoken_pending = true,
        convert_pgems_pending = true,
        buy_uws_pending = true,
        spammer_netids = true,
        current_clothes = true,
        skin_rainbow = true,     -- runtime: jangan auto-aktif saat script dimuat
    }
    for k, v in pairs(state) do
        if not ignoreKeys[k] and not LOG_STATE_KEY_SET[k] then
            if k == "apt_blacklist" or k == "apt_whitelist" then
                clean[k] = normalize_uid_flag_map(v)
            elseif k == "apt_blacklist_names" or k == "apt_whitelist_names" then
                clean[k] = normalize_uid_name_map(v)
            else
                clean[k] = v
            end
        end
    end
    clean["activity_autobuy"] = false -- selalu persist false sebagai safety net
    return clean
end

local function get_clean_logs_state()
    local logs = {}
    for _, key in ipairs(LOG_STATE_KEYS) do
        local src = state[key]
        local arr = {}
        if type(src) == "table" then
            local n = #src
            local startIdx = math.max(1, n - 199)
            for i = startIdx, n do
                if type(src[i]) == "string" then
                    table.insert(arr, src[i])
                end
            end
        end
        logs[key] = arr
    end
    return logs
end

function save_config(mode)
    if mode == "force_manual" then
        config_save_blocked = false
    elseif config_save_blocked then
        if type(LogToConsole) == "function" then
            pcall(LogToConsole, "`4[TeamHELL Proxy]: `eAuto-save skipped to protect unreadable PRIVCONFIG.txt. Type `2/saveconfig `eto overwrite.")
        end
        return false
    end

    if is_saving_config then
        save_config_queued = true
        return true
    end

    is_saving_config = true
    local savedOk = false
    repeat
        save_config_queued = false
        local clean_state = get_clean_config_state()
        local paths = get_config_paths("PRIVCONFIG.txt")
        savedOk = false
        for _, path in ipairs(paths) do
            if write_lua_table_atomic(path, clean_state) then
                active_config_path = path
                savedOk = true
                break
            end
        end
    until not save_config_queued
    is_saving_config = false
    return savedOk
end

local save_config_pending = false
function schedule_save_config()
    if save_config_pending then return end
    save_config_pending = true
    if type(RunThread) == "function" then
        RunThread(function()
            if type(Sleep) == "function" then Sleep(1500) end
            save_config_pending = false
            save_config()
        end)
    else
        save_config_pending = false
        save_config()
    end
end

function save_logs()
    if is_saving_logs then
        save_logs_queued = true
        return true
    end

    is_saving_logs = true
    local savedOk = false
    repeat
        save_logs_queued = false
        local clean_logs = get_clean_logs_state()
        local paths = get_config_paths("PRIVLOGS.txt")
        savedOk = false
        for _, path in ipairs(paths) do
            if write_lua_table_atomic(path, clean_logs) then
                active_logs_path = path
                savedOk = true
                break
            end
        end
    until not save_logs_queued
    is_saving_logs = false
    return savedOk
end

local save_logs_pending = false
function schedule_save_logs()
    if save_logs_pending then return end
    save_logs_pending = true
    if type(RunThread) == "function" then
        RunThread(function()
            if type(Sleep) == "function" then Sleep(3000) end
            save_logs_pending = false
            save_logs()
        end)
    else
        save_logs_pending = false
        save_logs()
    end
end

local function try_read_table_with_recovery(basePath)
    local candidates = {
        { path = basePath, label = "main" },
        { path = basePath .. ".bak", label = "bak" },
        { path = basePath .. ".tmp", label = "tmp" },
    }
    local sawNonEmptyCorrupt = nil

    for idx, cand in ipairs(candidates) do
        local attempts = (idx == 1) and 3 or 1
        for _ = 1, attempts do
            local raw = read_file_all(cand.path)
            if raw ~= nil then
                if raw ~= "" then
                    local parsed = compile_and_eval_table(raw)
                    if parsed then
                        return parsed, cand.label, raw
                    end
                    if not sawNonEmptyCorrupt then
                        sawNonEmptyCorrupt = { path = cand.path, raw = raw }
                    end
                end
            else
                break
            end
        end
    end

    return nil, nil, sawNonEmptyCorrupt
end

function load_logs()
    local paths = get_config_paths("PRIVLOGS.txt")
    for _, path in ipairs(paths) do
        local loaded_logs, source = try_read_table_with_recovery(path)
        if loaded_logs then
            active_logs_path = path
            for _, key in ipairs(LOG_STATE_KEYS) do
                if type(loaded_logs[key]) == "table" then
                    local arr = {}
                    local n = #loaded_logs[key]
                    local startIdx = math.max(1, n - 199)
                    for i = startIdx, n do
                        if type(loaded_logs[key][i]) == "string" then
                            table.insert(arr, loaded_logs[key][i])
                        end
                    end
                    state[key] = arr
                end
            end
            if source ~= "main" then
                write_lua_table_atomic(path, get_clean_logs_state())
            end
            return true
        end
    end
    return false
end

function load_config()
    config_save_blocked = false
    local paths = get_config_paths("PRIVCONFIG.txt")
    local firstCorruptInfo = nil

    for _, path in ipairs(paths) do
        local loaded_state, source, extra = try_read_table_with_recovery(path)
        if loaded_state then
            active_config_path = path
            local hadLegacyLogs = false
            for k, v in pairs(loaded_state) do
                if LOG_STATE_KEY_SET[k] and type(v) == "table" and #v > 0 then
                    hadLegacyLogs = true
                end
                state[k] = v
            end

            state.apt_blacklist = normalize_uid_flag_map(state.apt_blacklist)
            state.apt_whitelist = normalize_uid_flag_map(state.apt_whitelist)
            state.apt_blacklist_names = normalize_uid_name_map(state.apt_blacklist_names)
            state.apt_whitelist_names = normalize_uid_name_map(state.apt_whitelist_names)

            for _, key in ipairs(LOG_STATE_KEYS) do
                if type(state[key]) ~= "table" then
                    state[key] = {}
                end
            end

            if type(state.titles_custom) == "table" and #state.titles_custom > 0 and titles_state then
                titles_state.custom = state.titles_custom
                titles_state.loaded = true
                if type(state.titles_standard) == "table" then titles_state.standard = state.titles_standard end
                if state.titles_gpm_mode then titles_state.gpm_mode = state.titles_gpm_mode end
            end

            if shadow_farm_state then
                local sf_active = (state.shadow_farm_active == true)
                shadow_farm_state.active = sf_active
                shadow_farm_state.status = sf_active and "active" or "idle"
            end

            if SkinFX and type(SkinFX.LoadFromState) == "function" then
                SkinFX.LoadFromState()
            end

            if UI and type(UI.ApplyPlatformScale) == "function" then
                UI.ApplyPlatformScale(state.ui_scale)
            end

            if UI then
                local curMf = UI.GetBothaxModfly()
                if curMf ~= nil then
                    UI.Modfly = curMf
                    state.modfly = curMf
                else
                    UI.Modfly = (state.modfly == true)
                end
            end

            -- Pastikan .bak langsung tersedia sejak load pertama & pulihkan main bila recover dari .bak/.tmp
            if source ~= "main" then
                write_lua_table_atomic(path, get_clean_config_state())
                if type(LogToConsole) == "function" then
                    pcall(LogToConsole, "`4[TeamHELL Proxy]: `2Config recovered automatically from backup (" .. tostring(source) .. ")!")
                end
            else
                local bakRaw = read_file_all(path .. ".bak")
                if not bakRaw or not compile_and_eval_table(bakRaw) then
                    write_file_raw(path .. ".bak", extra)
                end
            end

            -- Muat log terpisah dari PRIVLOGS.txt (atau migrasi otomatis dari PRIVCONFIG.txt lama)
            local logsLoaded = load_logs()
            if not logsLoaded and hadLegacyLogs then
                save_logs()
                save_config()
            end

            return true
        elseif extra and not firstCorruptInfo then
            firstCorruptInfo = { basePath = path, corrupt = extra }
        end
    end

    -- Anti-Wipe Shield: file config ada di disk tapi main + .bak + .tmp semuanya rusak
    if firstCorruptInfo then
        config_save_blocked = true
        local corruptSnap = firstCorruptInfo.basePath .. ".corrupt"
        if not read_file_all(corruptSnap) then
            write_file_raw(corruptSnap, firstCorruptInfo.corrupt.raw)
        end
        if type(LogToConsole) == "function" then
            pcall(LogToConsole, "`4[TeamHELL Proxy]: `4WARNING! PRIVCONFIG.txt is corrupted and could not be recovered. Auto-save is PAUSED to prevent wiping your file (`w/saveconfig `4to overwrite).")
        end
    end

    load_logs()
    return false
end
end

chatCommands = {}
buttonHandlers = {}
local original_commands = {}

local function serializeCustomDropAliases(aliases)
    local parts = {}
    for alias, target in pairs(aliases) do
        table.insert(parts, alias .. "=" .. target)
    end
    return table.concat(parts, ";")
end

local function registerCommandAlias(alias, target)
    if type(alias) ~= "string" or type(target) ~= "string" then return false end
    alias = cleanCmdInput(alias)
    target = cleanCmdInput(target)
    if alias == "" or target == "" then return false end
    local handler = original_commands[target] or chatCommands[target]
    if not handler then return false end
    chatCommands[alias] = handler
    return true
end

local function applyCustomDropAliases()
    local aliases = parseCustomDropAliases(state.custom_drop_aliases)
    for alias, target in pairs(aliases) do
        registerCommandAlias(alias, target)
    end
end

local function applyDisabledCommands()
    if not state.disabled_commands then state.disabled_commands = {} end
    for cmd, _ in pairs(state.disabled_commands) do
        chatCommands[cmd] = nil
    end
end

local function removeAliasPointingTo(target)
    target = cleanCmdInput(target)
    local aliases = parseCustomDropAliases(state.custom_drop_aliases)
    local new_aliases = {}
    local removed = {}
    for alias, t in pairs(aliases) do
        if t == target or alias == target then
            chatCommands[alias] = nil
            table.insert(removed, alias)
        else
            new_aliases[alias] = t
        end
    end
    state.custom_drop_aliases = serializeCustomDropAliases(new_aliases)
    return removed
end

-- ==========================================
-- FUNGSI BANTU
-- ==========================================
local function get_champagne_item_id()
    return 17062
end

local function format_locks_short(black, bgl, dl, wl)
    local parts = {}
    if black and black > 0 then
        table.insert(parts, "`w" .. black .. " `bBLACK")
    end
    if bgl and bgl > 0 then
        table.insert(parts, "`w" .. bgl .. " `eBGL")
    end
    if dl and dl > 0 then
        table.insert(parts, "`w" .. dl .. " `cDL")
    end
    if wl and wl > 0 then
        table.insert(parts, "`w" .. wl .. " `9WL")
    end
    if #parts == 0 then return "`w0 WL" end
    return table.concat(parts, " ")
end

local function format_inventory_balance_message(summary)
    local total_black = summary.blackgl_count + math.floor(summary.bgl_count / 100)
    local sisa_bgl = summary.bgl_count % 100
    local black_str = string.format("%d.%02d", total_black, sisa_bgl)
    local uid_part = (summary.userid and tonumber(summary.userid)) and string.format(" `w(#`9%d`w)", tonumber(summary.userid)) or ""
    return string.format("`^%s%s`w's Balance: `w%s Black, Champ: `2%d",
        summary.playername,
        uid_part,
        black_str,
        summary.champ_count
    )
end

local function parse_inventory_summary_from_dialog(dialog)
    local raw = tostring(dialog or "")
    if raw == "" then return nil end
    if not raw:find("'s Inventory", 1, true) then return nil end

    -- Clean color codes first so number matching is 100% accurate
    local text = raw:gsub("`.", "")

    local playername = text:match("|big|.-([^|]+)'s Inventory")
    if not playername then
        playername = text:match("([^|\r\n]+)'s Inventory")
    end
    if not playername or playername == "" or playername == "Unknown" then return nil end

    local userid = nil
    local pName, pUID = playername:match("^(.-)%s*%(#(%d+)%)")
    if pName and pUID then
        playername = pName:gsub("[%+%s%@]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
        userid = tonumber(pUID)
    else
        playername = playername:gsub("'s Inventory", ""):gsub("[%+%s%@]+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    end
    if not userid then
        local uidInText = text:match("%(#(%d+)%)") or text:match("UserID:%s*(%d+)")
        if uidInText then userid = tonumber(uidInText) end
    end

    -- Parse bank numbers accurately from color-stripped text
    local bglbank = parse_dialog_number(text:match("Blue Gem Locks in the Bank:%s*([%d,]+)"))
    local blackbank = parse_dialog_number(text:match("Black Gem Locks in the Bank:%s*([%d,]+)"))
    local blackgl_count = 0
    local bgl_count = 0
    local dl_count = 0
    local wl_count = 0
    local champ_count = 0

    for line in raw:gmatch("[^\r\n]+") do
        -- Support all Growtopia add_button_with_icon slot variants:
        -- add_button_with_icon|<name>|<text>|<flags>|<itemID>|<count>|
        local id1, cnt1 = line:match("add_button_with_icon|[^|]*|[^|]*|[^|]*|(%-?%d+)|?(%d*)|")
        if not id1 then
            id1, cnt1 = line:match("add_button_with_icon|[^|]*|[^|]*|[^|]*|(%-?%d+)|?(%d*)")
        end
        if id1 then
            local itemID = tonumber(id1)
            local count = tonumber(cnt1)
            if not count or count == 0 then count = 1 end

            if itemID == 11550 then
                blackgl_count = blackgl_count + count
            elseif itemID == 7188 then
                bgl_count = bgl_count + count
            elseif itemID == 1796 then
                dl_count = dl_count + count
            elseif itemID == 242 then
                wl_count = wl_count + count
            elseif itemID == 17062 then
                champ_count = champ_count + count
            end
        end

        if line:find("Champagne", 1, true) then
            local guessed = parse_dialog_number(line:match("|%-?%d+|([%d,]+)"))
            if guessed > champ_count then champ_count = guessed end
        end
    end

    return {
        playername = Filter(playername),
        userid = userid,
        blackgl_count = blackgl_count + blackbank,
        bgl_count = bgl_count + bglbank,
        dl_count = dl_count,
        wl_count = wl_count,
        champ_count = champ_count,
    }
end

local function TextOverlay(text)
    SendVariantList({ [0] = "OnTextOverlay", [1] = text })
end

local function say(x)
    SendPacket(2, "action|input\n|text|" .. x)
end

local function ov(x)
    TextOverlay(x)
end

function UI.SetSkinColor(r, g, b, a)
    local red = math.floor(math.min(255, math.max(0, (r <= 1 and (r * 255) or r))))
    local green = math.floor(math.min(255, math.max(0, (g <= 1 and (g * 255) or g))))
    local blue = math.floor(math.min(255, math.max(0, (b <= 1 and (b * 255) or b))))
    SendPacket(2, "action|dialog_return\ndialog_name|skinpicker\nred|" .. red .. "\ngreen|" .. green .. "\nblue|" .. blue .. "\ntransparency|0")
end

local function applySkin(r, g, b, name, transparency)
    if state.skin_blink then state.skin_blink = false end
    if UI.BlinkSkin then UI.BlinkSkin = false end
    if SkinFX and SkinFX.CancelForStaticSkin then SkinFX.CancelForStaticSkin() end
    TextOverlay("`2Skin set to : `w" .. name)
    local trans = transparency or 0
    -- Cache warna kulit terbaru agar /saveset bisa membacanya dengan benar
    state.current_skin_rgb = { r = r, g = g, b = b }
    state.current_skin_name = name
    state.rs = r; state.gs = g; state.bs = b
    -- Kalau transparency 0, bulatkan juga dalam uint32 format Growtopia (0xBBGGRRAA)
    if trans == 0 then
        state.current_skin_color = ((b * 16777216) + (g * 65536) + (r * 256) + 255)
    end
    SendPacket(2, "action|dialog_return\ndialog_name|skinpicker\nred|" .. r .. "\ngreen|" .. g .. "\nblue|" .. b .. "\ntransparency|" .. trans)
    return true
end

local function hsv_to_rgb(h, s, v)
    local c = v * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    local r, g, b = 0, 0, 0
    if h < 60 then
        r, g, b = c, x, 0
    elseif h < 120 then
        r, g, b = x, c, 0
    elseif h < 180 then
        r, g, b = 0, c, x
    elseif h < 240 then
        r, g, b = 0, x, c
    elseif h < 300 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end
    return math.floor((r + m) * 255), math.floor((g + m) * 255), math.floor((b + m) * 255)
end

local hue = 0

local hell_fade_colors = {
    3370516479, 3033464831, 2864971775, 2527912447,
    2190853119, 2022356223, 1685231359, 1348231359,
    1348231359, 1685231359, 2022356223, 2190853119,
    2527912447, 2864971775, 3033464831, 3370516479
}

--#region SKIN FX ENGINE (local visual, ZERO server packets)
-- Semua efek warna kulit dikerjakan client-side lewat OnChangeSkin +
-- penulisan NetAvatar.skincolor. Tidak ada dialog_return skinpicker yang
-- dikirim ke server, jadi bebas lag walau delay-nya kecil.
-- Format warna Growtopia uint32 = 0xBBGGRRAA (B<<24 | G<<16 | R<<8 | A).
-- Sengaja GLOBAL (bukan local) karena applySkin() didefinisikan lebih awal
-- dan perlu memanggil SkinFX.CancelForStaticSkin().
SkinFX = SkinFX or {}

SkinFX.Mode      = "rainbow"  -- rainbow | fade | pulse | strobe | gradient
SkinFX.Delay     = 100        -- ms per frame
SkinFX.HueStep   = 2          -- derajat per frame (mode rainbow)
SkinFX.Brightness= 1.0        -- 0.2 - 1.0 (mode pulse)
SkinFX.ColorA    = { r = 255, g = 0,   b = 0 }
SkinFX.ColorB    = { r = 0,   g = 0,   b = 255 }
SkinFX.GradientPhase = 0

SkinFX.Token         = 0      -- naik tiap start -> loop lama otomatis mati
SkinFX.Active        = false
SkinFX.OriginalColor = nil    -- uint32 asli sebelum efek, untuk restore
SkinFX.OriginalRGB   = nil
SkinFX.LastColor     = nil

function SkinFX.ToU32(r, g, b, a)
    r = math.floor(math.min(255, math.max(0, tonumber(r) or 0)))
    g = math.floor(math.min(255, math.max(0, tonumber(g) or 0)))
    b = math.floor(math.min(255, math.max(0, tonumber(b) or 0)))
    a = math.floor(math.min(255, math.max(0, tonumber(a) or 255)))
    return b * 16777216 + g * 65536 + r * 256 + a
end

function SkinFX.FromU32(u)
    u = math.floor(tonumber(u) or 0)
    if u < 0 then u = u + 4294967296 end
    return math.floor(u / 256) % 256,          -- R
           math.floor(u / 65536) % 256,        -- G
           math.floor(u / 16777216) % 256,     -- B
           u % 256                             -- A
end

function SkinFX.MyNetID()
    local ok, loc = pcall(GetLocal)
    if not ok or type(loc) ~= "table" then return nil end
    return tonumber(loc.netid) or tonumber(loc.netID)
end

-- Tulis warna kulit ke client saja. loc.skincolor + OnChangeSkin ke netid
-- sendiri = cukup untuk render ulang avatar tanpa menyentuh server.
function SkinFX.ApplyVisual(color_u32, target_netid)
    local color = math.floor(tonumber(color_u32) or 0)
    if color < 0 then color = color + 4294967296 end
    if color <= 0 then return false end

    local netid = tonumber(target_netid) or SkinFX.MyNetID()
    if not netid or netid < 0 then return false end

    local myid = SkinFX.MyNetID()
    if myid and netid == myid then
        pcall(function()
            local loc = GetLocal()
            if type(loc) == "table" then
                loc.skincolor = color
                if type(loc.avatar) == "table" then
                    loc.avatar.skincolor = color
                end
            end
        end)
    end

    pcall(SendVariantList, { [0] = "OnChangeSkin", [1] = color }, netid, 0)
    SkinFX.LastColor = color
    return true
end

function SkinFX.CaptureOriginal()
    if SkinFX.OriginalColor then return end
    local ok, loc = pcall(GetLocal)
    if ok and type(loc) == "table" then
        local c = tonumber(loc.skincolor)
        if c and c > 0 then
            SkinFX.OriginalColor = math.floor(c)
            local r, g, b = SkinFX.FromU32(c)
            SkinFX.OriginalRGB = { r = r, g = g, b = b }
            return
        end
    end
    if state.current_skin_rgb and state.current_skin_rgb.r then
        local rgb = state.current_skin_rgb
        SkinFX.OriginalRGB = { r = rgb.r, g = rgb.g, b = rgb.b }
        SkinFX.OriginalColor = SkinFX.ToU32(rgb.r, rgb.g, rgb.b, 255)
    end
end

function SkinFX.RestoreOriginal()
    if not SkinFX.OriginalColor then return false end
    SkinFX.ApplyVisual(SkinFX.OriginalColor)
    -- kembalikan juga cache config supaya /saveset tidak menyimpan warna efek
    if SkinFX.OriginalRGB then
        state.current_skin_rgb = { r = SkinFX.OriginalRGB.r, g = SkinFX.OriginalRGB.g, b = SkinFX.OriginalRGB.b }
        state.rs = SkinFX.OriginalRGB.r
        state.gs = SkinFX.OriginalRGB.g
        state.bs = SkinFX.OriginalRGB.b
    end
    state.current_skin_color = SkinFX.OriginalColor
    SkinFX.OriginalColor = nil
    SkinFX.OriginalRGB = nil
    return true
end

-- Frame warna berikutnya sesuai mode. Return r, g, b.
function SkinFX.NextFrame()
    local mode = tostring(SkinFX.Mode or "rainbow"):lower()

    if mode == "fade" then
        SkinFX.GradientPhase = (SkinFX.GradientPhase or 0) + 1
        local idx = ((SkinFX.GradientPhase - 1) % #hell_fade_colors) + 1
        local c = hell_fade_colors[idx]
        local r, g, b = SkinFX.FromU32(c)
        return r, g, b
    elseif mode == "pulse" then
        SkinFX.GradientPhase = (SkinFX.GradientPhase or 0) + 1
        local base = SkinFX.ColorA or { r = 255, g = 0, b = 0 }
        -- segitiga 0..1..0 sepanjang 60 frame
        local t = (SkinFX.GradientPhase % 60) / 60
        local tri = 1 - math.abs(2 * t - 1)
        local lo = tonumber(SkinFX.Brightness) or 1.0
        local k = lo + (1.0 - lo) * tri
        return math.floor(base.r * k), math.floor(base.g * k), math.floor(base.b * k)
    elseif mode == "strobe" then
        SkinFX.GradientPhase = (SkinFX.GradientPhase or 0) + 1
        local base = SkinFX.ColorA or { r = 255, g = 0, b = 0 }
        if math.floor(SkinFX.GradientPhase / 4) % 2 == 0 then
            return base.r, base.g, base.b
        end
        return 0, 0, 0
    elseif mode == "gradient" then
        SkinFX.GradientPhase = (SkinFX.GradientPhase or 0) + 1
        local t = (SkinFX.GradientPhase % 120) / 120
        local tri = 1 - math.abs(2 * t - 1)
        local a = SkinFX.ColorA or { r = 255, g = 0, b = 0 }
        local bcol = SkinFX.ColorB or { r = 0, g = 0, b = 255 }
        return math.floor(a.r + (bcol.r - a.r) * tri),
               math.floor(a.g + (bcol.g - a.g) * tri),
               math.floor(a.b + (bcol.b - a.b) * tri)
    end

    -- default: rainbow
    hue = (hue + (tonumber(SkinFX.HueStep) or 2)) % 360
    return hsv_to_rgb(hue, 1.0, 1.0)
end

function SkinFX.IsRunning()
    return SkinFX.Active == true
end

function SkinFX.Start(opts)
    opts = opts or {}
    if SkinFX.Active then
        -- sudah jalan: cukup update parameter, jangan spawn loop kedua
        return false
    end

    -- Matikan blink kalau sedang aktif (saling eksklusif)
    if state.skin_blink or UI.BlinkSkin then
        state.skin_blink = false
        UI.BlinkSkin = false
    end

    SkinFX.CaptureOriginal()
    SkinFX.Active = true
    SkinFX.GradientPhase = 0
    SkinFX.Token = (SkinFX.Token or 0) + 1
    local myToken = SkinFX.Token

    -- sinkronkan flag lama supaya chat command / checkbox tetap konsisten
    state.skin_rainbow = true
    UI.RainbowSkin = true

    if not opts.silent then
        TextOverlay("`2RGB Skin: ON `w(" .. tostring(SkinFX.Mode) .. ", " .. tostring(SkinFX.Delay) .. "ms)")
        pcall(LogToConsole, "`2[RGB Skin] `wLocal visual engine ON (mode: " .. tostring(SkinFX.Mode)
            .. ", delay: " .. tostring(SkinFX.Delay) .. "ms, hue step: " .. tostring(SkinFX.HueStep) .. ")")
    end

    RunThread(function()
        local ok, err = pcall(function()
            while SkinFX.Active and SkinFX.Token == myToken do
                local r, g, b = SkinFX.NextFrame()
                SkinFX.ApplyVisual(SkinFX.ToU32(r, g, b, 255))
                local d = math.max(10, math.floor(tonumber(SkinFX.Delay) or 100))
                Sleep(d + math.random(0, 4))
            end
        end)
        if SkinFX.Token == myToken then SkinFX.Active = false end
        if not ok and err then
            pcall(LogToConsole, "`4[RGB Skin] Error: " .. tostring(err))
        end
    end)
    return true
end

function SkinFX.Stop(opts)
    opts = opts or {}
    SkinFX.Active = false
    SkinFX.Token = (SkinFX.Token or 0) + 1
    state.skin_rainbow = false
    UI.RainbowSkin = false
    if not opts.keepColor then
        SkinFX.RestoreOriginal()
    end
    if not opts.silent then
        TextOverlay("`4RGB Skin: OFF")
    end
    return true
end

function SkinFX.Toggle()
    if SkinFX.Active then
        return SkinFX.Stop()
    end
    return SkinFX.Start()
end

-- Dipanggil applySkin(): matikan efek tanpa restore (applySkin yang set warna).
function SkinFX.CancelForStaticSkin()
    if SkinFX.Active then
        SkinFX.Active = false
        SkinFX.Token = (SkinFX.Token or 0) + 1
    end
    state.skin_rainbow = false
    UI.RainbowSkin = false
    SkinFX.OriginalColor = nil
    SkinFX.OriginalRGB = nil
end

-- Muat pengaturan dari config, dan simpan balik saat diubah.
function SkinFX.LoadFromState()
    if state.skinfx_mode then SkinFX.Mode = tostring(state.skinfx_mode) end
    if tonumber(state.skinfx_delay) then SkinFX.Delay = tonumber(state.skinfx_delay) end
    if tonumber(state.skinfx_hue_step) then SkinFX.HueStep = tonumber(state.skinfx_hue_step) end
    if tonumber(state.skinfx_brightness) then SkinFX.Brightness = tonumber(state.skinfx_brightness) end
end

function SkinFX.Persist()
    state.skinfx_mode       = SkinFX.Mode
    state.skinfx_delay      = SkinFX.Delay
    state.skinfx_hue_step   = SkinFX.HueStep
    state.skinfx_brightness = SkinFX.Brightness
    if type(schedule_save_config) == "function" then
        schedule_save_config()
    end
end

SkinFX.LoadFromState()
--#endregion

-- Loop lama (server-side skinpicker tiap 100ms) dihapus: sekarang hanya
-- menangani Blink Skin (Fade HELL) yang memang butuh action|setSkin.
RunThread(function()
    while true do
        if UI.BlinkSkin or state.skin_blink then
            for _, color in ipairs(hell_fade_colors) do
                if not (UI.BlinkSkin or state.skin_blink) then break end
                SendPacket(2, "action|setSkin\ncolor|" .. color)
                Sleep(150)
            end
        else
            Sleep(200)
        end
    end
end)

function smenu()
    local inner = [[
add_label_with_icon|big|`wSkin Menu|left|12170|
add_spacer|small|
add_textbox|`wInput The Color `4Red`w,`2Green`w,`eBlue`w ( 1-255 )|
add_textbox|`wExample : 255,255,255|
add_text_input|bgcolor|`4R`w,`2G`w,`eB : |]] .. state.rs .. [[,]] .. state.gs .. [[,]] .. state.bs .. [[|12|
add_spacer|small|
add_button|applys|Apply Skin|
add_spacer|small|
add_label_with_icon|small|`wSelect Skin ( optional ) :|left|1420|
add_spacer|small|
add_button|wskin|`wWhite Skin|
add_button|bskin|`wBlack Skin|
add_button|rskin|`wRed Skin|
add_button|gskin|`wGreen Skin|
add_button|blueskin|`wBlue Skin|
add_button|yskin|`wYellow Skin|
add_button|pskin|`wPink Skin|
add_button|uskin|`wPurple Skin|
add_button|blinkskin|`wBlink Skin|
add_button|rainbowskin|`cRainbow Skin|
add_spacer|small|
add_button|backmenu|Back|
end_dialog|cmd|   CLOSE    |
add_quick_exit||
]]
    SendVariantList({[0] = "OnDialogRequest", [1] = DialogTheme.wrap(inner)})
end

-- dialogcustom() sekarang hanya redirect ke DialogTheme.showPicker() (sistem baru)
function dialogcustom()
    DialogTheme.showPicker()
end

-- setDialog() dihapus — semua preset kini dihandle DialogTheme

local function FindTP(x, y)
    FindPath(math.floor(x), math.floor(y))
end

-- ==========================================
-- FUNGSI KONVERSI LOCK UNTUK WEBHOOK
-- ==========================================
local function formatLockAmount(amount, itemID)
    if amount == 0 then return "0" end
    local result = {}
    if itemID == 7188 then -- BGL
        local black = math.floor(amount / 100)
        local bgl = amount % 100
        if black > 0 then table.insert(result, string.format("%d Black", black)) end
        if bgl > 0 then table.insert(result, string.format("%d BGL", bgl)) end
        if #result == 0 then return "0 BGL" end
        return table.concat(result, ", ")
    elseif itemID == 11550 then -- Black GL (tidak ada konversi lebih tinggi)
        return string.format("%d Black", amount)
    elseif itemID == 1796 then -- DL -> BGL + DL
        local bgl = math.floor(amount / 100)
        local dl = amount % 100
        if bgl > 0 then table.insert(result, string.format("%d BGL", bgl)) end
        if dl > 0 then table.insert(result, string.format("%d DL", dl)) end
        if #result == 0 then return "0 DL" end
        return table.concat(result, ", ")
    elseif itemID == 242 then -- WL -> DL + WL
        local dl = math.floor(amount / 100)
        local wl = amount % 100
        if dl > 0 then table.insert(result, string.format("%d DL", dl)) end
        if wl > 0 then table.insert(result, string.format("%d WL", wl)) end
        if #result == 0 then return "0 WL" end
        return table.concat(result, ", ")
    else
        return string.format("%d item", amount)
    end
end

-- ==========================================
-- WEBHOOK (clean, content kosong)
-- ==========================================
local function Webhuk(url, username, content, message)
    if url == "" then return end
    
    local cleanMessage = Filter(message)
    cleanMessage = cleanMessage:gsub("\"", "\\\"")
    cleanMessage = cleanMessage:gsub("\n", " ")
    
    local json = string.format([[
{
    "username": "%s",
    "content": "",
    "embeds": [{
        "color": %d,
        "description": "**%s**",
        "footer": {"text": "Date: %s"}
    }]
}
]], username, math.random(0, 16777215), cleanMessage, os.date("%A %b %d, %Y | Time: %I:%M %p"))
    
    RunThread(function()
        pcall(function()
            MakeRequest(url, "POST", { ["Content-Type"] = "application/json" }, json)
        end)
    end)
end

-- ==========================================
-- FUNGSI LAINNYA & SAFE HELPERS
-- ==========================================
local function getItemCount(id)
    local ok, inv = pcall(GetInventory)
    if not ok or not inv then return 0 end

    -- Mendukung pencarian berdasarkan Nama Item (string)
    if type(id) == "string" then
        local targetName = id:lower():gsub("%s+", "")
        local function checkItemName(it)
            if type(it) ~= "table" then return 0 end
            local itId = it.id or it.itemID or it.item_id
            local itCount = tonumber(it.amount or it.count or 0) or 0
            if it.name and type(it.name) == "string" then
                local n = it.name:lower():gsub("%s+", "")
                if n == targetName or n:find(targetName, 1, true) then
                    return itCount
                end
            end
            if itId and tonumber(itId) then
                local okInfo, info = pcall(GetItemInfo, tonumber(itId))
                if okInfo and info and info.name then
                    local n = info.name:lower():gsub("%s+", "")
                    if n == targetName or n:find(targetName, 1, true) then
                        return itCount
                    end
                end
            end
            return 0
        end

        if inv.items and type(inv.items) == "table" then
            for _, item in pairs(inv.items) do
                local c = checkItemName(item)
                if c > 0 then return c end
            end
        end
        for _, item in pairs(inv) do
            local c = checkItemName(item)
            if c > 0 then return c end
        end
        return 0
    end

    id = tonumber(id)
    if not id then return 0 end

    if inv[id] and type(inv[id]) == "table" and (inv[id].amount or inv[id].count) then
        return tonumber(inv[id].amount or inv[id].count) or 0
    end

    if inv.items and type(inv.items) == "table" then
        for _, item in pairs(inv.items) do
            if type(item) == "table" and (item.id == id or item.itemID == id or item.item_id == id) then
                return tonumber(item.amount or item.count) or 0
            end
        end
    end

    for _, item in pairs(inv) do
        if type(item) == "table" and (item.id == id or item.itemID == id or item.item_id == id) then
            return tonumber(item.amount or item.count) or 0
        end
    end
    return 0
end

local function get_next_withdrawable_storage_item(items)
    if not items or #items == 0 then return nil, 0 end
    for _, it in ipairs(items) do
        local icon_id = tonumber(it.icon_id) or 0
        local in_bag = (icon_id > 0) and (getItemCount(icon_id) or 0) or 0
        local can_hold = math.max(0, 250 - in_bag)
        if can_hold > 0 then
            return it, can_hold
        end
    end
    return nil, 0
end

--#endregion
--#region 09. FEATURE MODULES (Clothes, Ping, Shadow Farm, Titles, Activity Hub)
-- ============================================================================
-- 09. FEATURE MODULES (Fast Drop, Shadow Farm, Activity Hub) ======
-- ============================================================================
--#region 09A. Fast Drop & Core Helpers
-- FAST DROP: Item Eligibility & Smart Blacklist Filter
local FAST_DROP_BLACKLIST_LOCKS = {
    [242]   = true,  -- World Lock
    [1796]  = true,  -- Diamond Lock
    [7188]  = true,  -- Blue Gem Lock
    [11550] = true,  -- Black Gem Lock
    [25968] = true,  -- Black Gem Lock (alt ID CreativePS)
}

local function is_fast_drop_eligible(item_id)
    item_id = tonumber(item_id)
    if not item_id or item_id == 0 then return false end
    local abs_id = math.abs(item_id)
    -- Tool dasar: Fist (18) & Wrench (32)
    if abs_id == 18 or abs_id == 32 then return false end
    -- Hanya Blacklist 4 Utama: WL, DL, BGL, Black GL
    if FAST_DROP_BLACKLIST_LOCKS[abs_id] or FAST_DROP_BLACKLIST_LOCKS[item_id] then return false end

    local okInfo, info = pcall(GetItemInfo, item_id)
    if okInfo and info then
        local name = (info.name or ""):lower()

        -- Blacklist Untradeable Items
        if info.untradeable == true then return false end
        if name:find("%(untradeable%)") or name:find("%(not dropable%)") or name:find("non%-tradeable") then
            return false
        end
    end

    return true
end

-- =========================================================================
-- FAST DROP: Polling backpack.selected -> 1x Select = auto Drop
-- =========================================================================
local last_fast_drop_selected = 0
local fast_drop_thread_running = false

local function start_fast_drop_thread()
    if fast_drop_thread_running then return end
    fast_drop_thread_running = true
    local function get_backpack_selected_item_id()
        local ok, pi = pcall(GetPlayerItems)
        if ok and pi then
            local sel = (pi.backpack and (tonumber(pi.backpack.selected) or tonumber(pi.backpack.selected_item)))
                or tonumber(pi.selected)
                or tonumber(pi.selectedItem)
                or 0
            if sel ~= 0 then return sel end
        end
        if type(GetPlayerInfo) == "function" then
            local ok2, pinfo = pcall(GetPlayerInfo)
            if ok2 and type(pinfo) == "table" then
                local sel2 = (pinfo.backpack and (tonumber(pinfo.backpack.selected) or tonumber(pinfo.backpack.selected_item)))
                    or tonumber(pinfo.selected)
                    or 0
                if sel2 ~= 0 then return sel2 end
            end
        end
        local lp = GetSafeLocal and GetSafeLocal()
        if lp then
            local sel3 = tonumber(lp.selected) or tonumber(lp.selected_item) or 0
            if sel3 ~= 0 then return sel3 end
        end
        return 0
    end
    RunThread(function()
        while true do
            if state.fast_drop and state.fast_drop_on_click then
                local cur_sel = get_backpack_selected_item_id()
                if cur_sel ~= 0 and cur_sel ~= last_fast_drop_selected then
                    last_fast_drop_selected = cur_sel
                    if is_fast_drop_eligible(cur_sel) then
                        -- Kirim request drop ke server; OnDialogRequest akan auto-confirm dengan embed value yang benar
                        SendPacket(2, "action|drop\n|itemID|" .. cur_sel)
                    end
                elseif cur_sel == 0 then
                    last_fast_drop_selected = 0
                end
            else
                last_fast_drop_selected = 0
            end
            Sleep(50)
        end
    end)
end

local function wear(id)
    SendPacketRaw(false, { type = 10, value = id })
end

--#endregion
--#region 09B. Wardrobe & Clothes Set Manager
-- ============================================================================
-- WARDROBE & CLOTHES SET MANAGER (Global table - 0 local variable slots used)
-- ============================================================================
ClothesManager = ClothesManager or {}
ClothesManager.MIN_DELAY = 70
ClothesManager.DEFAULT_DELAY = 100
ClothesManager.MAX_DELAY = 2000

function ClothesManager.getDelay()
    local raw = tonumber(state and state.clothes_delay) or ClothesManager.DEFAULT_DELAY
    raw = math.floor(raw)
    if raw < ClothesManager.MIN_DELAY then raw = ClothesManager.MIN_DELAY end
    if raw > ClothesManager.MAX_DELAY then raw = ClothesManager.MAX_DELAY end
    return raw
end

function ClothesManager.setDelay(rawMs, useScheduledSave)
    local num = tonumber(rawMs)
    if not num then return nil end
    local clamped = math.floor(num)
    if clamped < ClothesManager.MIN_DELAY then clamped = ClothesManager.MIN_DELAY end
    if clamped > ClothesManager.MAX_DELAY then clamped = ClothesManager.MAX_DELAY end
    state.clothes_delay = clamped
    if UI then UI.ClothesDelayInput = tostring(clamped) end
    if useScheduledSave and type(schedule_save_config) == "function" then
        schedule_save_config()
    elseif type(save_config) == "function" then
        save_config()
    end
    return clamped
end

function ClothesManager.updateFromVariant(var, netid)
    local targetNet = tonumber(netid or (var and var.netid) or -1)
    local ok, lp = pcall(GetLocal)
    local localNet = ok and lp and tonumber(lp.netid or lp.netID) or nil
    if targetNet and localNet and targetNet == localNet then
        local function get_c(v)
            if not v then return 0, 0, 0 end
            return tonumber(v.x or v[1] or 0) or 0, tonumber(v.y or v[2] or 0) or 0, tonumber(v.z or v[3] or 0) or 0
        end
        local h, s, p = get_c(var[1])
        local f, fa, ha = get_c(var[2])
        local b, m, n = get_c(var[3])
        local a = get_c(var[5])
        state.current_clothes = {
            hair = h, shirt = s, pants = p,
            feet = f, face = fa, hand = ha,
            back = b, mask = m, neck = n,
            ances = a
        }
        local skin_int = tonumber(var[4])
        if skin_int then
            state.current_skin_color = skin_int
            -- Format warna Growtopia uint32: 0xBBGGRRAA
            -- Byte 4 (paling atas): B, Byte 3: G, Byte 2: R, Byte 1: Alpha
            local r, g, b_col
            if bit32 and bit32.rshift and bit32.band then
                b_col = bit32.band(bit32.rshift(skin_int, 24), 255)
                g = bit32.band(bit32.rshift(skin_int, 16), 255)
                r = bit32.band(bit32.rshift(skin_int, 8), 255)
            else
                local u = skin_int
                if u < 0 then u = u + 4294967296 end
                b_col = math.floor(u / 16777216) % 256
                g = math.floor(u / 65536) % 256
                r = math.floor(u / 256) % 256
            end
            if state.current_skin_rgb and (state.current_skin_rgb.r ~= r or state.current_skin_rgb.g ~= g or state.current_skin_rgb.b ~= b_col) then
                state.current_skin_name = nil
            end
            state.current_skin_rgb = { r = r, g = g, b = b_col }
        end
    end
end

function ClothesManager.detectCurrentClothes()
    local detected = {}
    if state.current_clothes and type(state.current_clothes) == "table" then
        for _, id in pairs(state.current_clothes) do
            local num = tonumber(id)
            if num and num > 0 then detected[num] = true end
        end
    end
    local okLp, lp = pcall(GetLocal)
    if okLp and lp then
        if type(lp.clothes) == "table" then
            for _, id in pairs(lp.clothes) do
                local num = tonumber(id)
                if num and num > 0 then detected[num] = true end
            end
        end
        local myNet = tonumber(lp.netid or lp.netID)
        if myNet and type(GetPlayer) == "function" then
            local okP, p = pcall(GetPlayer, myNet)
            if okP and p and type(p.clothes) == "table" then
                for _, id in pairs(p.clothes) do
                    local num = tonumber(id)
                    if num and num > 0 then detected[num] = true end
                end
            end
        end
    end
    local okInv, inv = pcall(GetInventory)
    if okInv and inv then
        local itemList = inv.items or inv
        if type(itemList) == "table" then
            for _, it in pairs(itemList) do
                if type(it) == "table" then
                    local id = tonumber(it.id or it.itemID or it.item_id)
                    if id and id > 0 then
                        if it.equipped == true or it.is_equipped == true or it.status == 1 then
                            detected[id] = true
                        elseif it.flags and type(it.flags) == "number" and (it.flags % 2 == 1) then
                            detected[id] = true
                        end
                    end
                end
            end
        end
    end
    local list = {}
    for id, _ in pairs(detected) do
        table.insert(list, id)
    end
    table.sort(list)
    return list
end

function ClothesManager.isEquipped(itemId)
    if not itemId or itemId <= 0 then return false end
    local current = ClothesManager.detectCurrentClothes()
    for _, id in ipairs(current) do
        if id == itemId then return true end
    end
    return false
end

function ClothesManager.getSkinLabel(skinRgb, savedName)
    if savedName and savedName ~= "" and savedName ~= "Custom" and not savedName:find("^Custom") then
        return savedName
    end
    if type(skinRgb) ~= "table" then return "Default" end
    local r = tonumber(skinRgb.r) or 255
    local g = tonumber(skinRgb.g) or 255
    local b = tonumber(skinRgb.b) or 255
    if r == 255 and g == 255 and b == 255 then return "White"
    elseif r <= 20 and g <= 20 and b <= 20 then return "Black"
    elseif r >= 200 and g <= 80 and b <= 100 then return "Red"
    elseif (r <= 60 and g >= 180 and b <= 60) or (r == 0 and g == 255 and b == 0) then return "Green"
    elseif (r <= 50 and g <= 150 and b >= 200) or (r == 0 and g == 0 and b == 255) then return "Blue"
    elseif (r == 0 and g == 255 and b == 255) or (r <= 50 and g >= 200 and b >= 200) then return "Cyan"
    elseif r >= 200 and g >= 200 and b <= 50 then return "Yellow"
    elseif r >= 200 and (g >= 120 and g <= 210) and (b >= 160 and b <= 240) then return "Pink"
    elseif (r >= 120 and r <= 180) and g <= 50 and (b >= 120 and b <= 250) then return "Purple"
    elseif r == 200 and g == 232 and b == 255 then return "Default"
    end
    return "Custom (" .. r .. "," .. g .. "," .. b .. ")"
end

function ClothesManager.saveSet(slot)
    slot = tonumber(slot) or 1
    if slot < 1 or slot > 5 then slot = 1 end
    local items = ClothesManager.detectCurrentClothes()
    if #items == 0 then
        LogToConsole("`4[Clothes]: `wNo clothes detected yet! Re-equip an item or re-enter world.")
        return false
    end
    state.clothes_sets = state.clothes_sets or { [1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {} }
    local skinCol = state.current_skin_color
    -- Prioritas: 1) current_skin_rgb (di-update oleh applySkin & OnSetClothing)
    --            2) state.rs/gs/bs (Custom RGB terakhir dari ImGui input)
    --            3) Fallback default putih (255,255,255)
    local skinRgb
    if state.current_skin_rgb and type(state.current_skin_rgb) == "table"
       and state.current_skin_rgb.r then
        skinRgb = {
            r = state.current_skin_rgb.r,
            g = state.current_skin_rgb.g,
            b = state.current_skin_rgb.b
        }
    else
        skinRgb = { r = state.rs or 255, g = state.gs or 255, b = state.bs or 255 }
    end
    local skinLabel = ClothesManager.getSkinLabel(skinRgb, state.current_skin_name)
    -- Kalau RGB Skin FX sedang jalan, simpan mode + speed, bukan warna statis
    local skinFx = nil
    if SkinFX and SkinFX.IsRunning() then
        local a, b = SkinFX.ColorA, SkinFX.ColorB
        skinFx = {
            mode       = tostring(SkinFX.Mode or "rainbow"),
            delay      = math.floor(tonumber(SkinFX.Delay) or 100),
            hue_step   = SkinFX.HueStep,
            brightness = SkinFX.Brightness,
            color_a    = { r = a.r, g = a.g, b = a.b },
            color_b    = { r = b.r, g = b.g, b = b.b },
        }
        skinLabel = skinFx.mode:sub(1, 1):upper() .. skinFx.mode:sub(2) .. " " .. skinFx.delay .. "ms"
    end
    state.clothes_sets[slot] = {
        items = items,
        skin_color = skinCol,
        skin_rgb = skinRgb,
        skin_name = skinLabel,
        skin_fx = skinFx
    }
    save_config()
    LogToConsole("`c[Clothes]: `2Saved Set " .. slot .. " with " .. #items .. " items (Skin: " .. skinLabel .. ").")
    return true
end

function ClothesManager.resetSet(slot)
    slot = tonumber(slot) or 1
    if slot < 1 or slot > 5 then slot = 1 end
    state.clothes_sets = state.clothes_sets or { [1] = {}, [2] = {}, [3] = {}, [4] = {}, [5] = {} }
    state.clothes_sets[slot] = {}
    save_config()
    LogToConsole("`c[Clothes]: `4Reset Set " .. slot .. " (cleared).")
    return true
end

function ClothesManager.wearSet(slot)
    slot = tonumber(slot) or 1
    if slot < 1 or slot > 5 then slot = 1 end
    local setData = state.clothes_sets and state.clothes_sets[slot]
    if not setData then
        LogToConsole("`4[Clothes]: `wSet " .. slot .. " is empty! Use `2/saveset " .. slot .. " `wfirst.")
        return false
    end
    local targetItems = (type(setData) == "table" and setData.items) or setData
    if not targetItems or #targetItems == 0 then
        LogToConsole("`4[Clothes]: `wSet " .. slot .. " is empty! Use `2/saveset " .. slot .. " `wfirst.")
        return false
    end

    RunThread(function()
        -- Ambil snapshot pakaian yang sedang dipakai SEKARANG sebelum dimulai
        local currentlyWorn = {}
        for _, id in ipairs(ClothesManager.detectCurrentClothes()) do
            currentlyWorn[id] = true
        end

        -- Buat lookup set tujuan
        local targetSet = {}
        for _, id in ipairs(targetItems) do
            local numId = tonumber(id)
            if numId and numId > 0 then
                targetSet[numId] = true
            end
        end

        -- === FASE 1: UNEQUIP pakaian yang ada sekarang tapi TIDAK ada di target set ===
        -- (kirim wear pada item yang sudah equipped = GT toggle ke unequip)
        local unequipList = {}
        for id, _ in pairs(currentlyWorn) do
            if not targetSet[id] then
                table.insert(unequipList, id)
            end
        end
        -- Sort agar deterministik
        table.sort(unequipList)

        local stepDelay = ClothesManager.getDelay()
        for _, id in ipairs(unequipList) do
            wear(id) -- toggle: karena sudah equipped, akan menjadi unequipped
            Sleep(stepDelay)
        end

        -- === FASE 2: EQUIP pakaian yang ada di target set tapi TIDAK di badan sekarang ===
        local equipList = {}
        for _, id in ipairs(targetItems) do
            local numId = tonumber(id)
            if numId and numId > 0 and not currentlyWorn[numId] then
                table.insert(equipList, numId)
            end
        end

        for _, id in ipairs(equipList) do
            wear(id)
            Sleep(stepDelay)
        end

        -- Terapkan Skin Color otomatis jika ada di dalam set
        if type(setData) == "table" and type(setData.skin_fx) == "table" then
            local fx = setData.skin_fx
            state.skin_blink = false
            if UI then UI.BlinkSkin = false end
            SkinFX.Mode       = fx.mode or "rainbow"
            SkinFX.Delay      = tonumber(fx.delay) or 100
            SkinFX.HueStep    = tonumber(fx.hue_step) or SkinFX.HueStep
            SkinFX.Brightness = tonumber(fx.brightness) or SkinFX.Brightness
            if fx.color_a then SkinFX.ColorA = { r = fx.color_a.r, g = fx.color_a.g, b = fx.color_a.b } end
            if fx.color_b then SkinFX.ColorB = { r = fx.color_b.r, g = fx.color_b.g, b = fx.color_b.b } end
            SkinFX.Persist()
            -- Kalau FX sudah jalan, loop otomatis pakai setting baru
            if not SkinFX.IsRunning() then SkinFX.Start({ silent = true }) end
        elseif type(setData) == "table" then
            if setData.skin_color then
                SendPacket(2, "action|setSkin\ncolor|" .. tostring(setData.skin_color) .. "\n")
            end
            if setData.skin_rgb and type(setData.skin_rgb) == "table" then
                local r = setData.skin_rgb.r or 255
                local g = setData.skin_rgb.g or 255
                local b = setData.skin_rgb.b or 255
                state.skin_blink = false
                state.skin_rainbow = false
                if UI then UI.BlinkSkin = false; UI.RainbowSkin = false end
                if SkinFX and SkinFX.CancelForStaticSkin then SkinFX.CancelForStaticSkin() end
                state.rs = r; state.gs = g; state.bs = b
                ClothesManager.suppressSkinUntil = os.clock() + 3.0
                SendPacket(2, "action|dialog_return\ndialog_name|skinpicker\nred|" .. r .. "\ngreen|" .. g .. "\nblue|" .. b .. "\ntransparency|0\n")
            end
        end

        local keptCount = 0
        for id, _ in pairs(currentlyWorn) do
            if targetSet[id] then keptCount = keptCount + 1 end
        end

        LogToConsole("`c[Clothes]: `2Switched to Set " .. slot ..
            " (unequipped: " .. #unequipList ..
            ", equipped: " .. #equipList ..
            ", kept: " .. keptCount .. ").")
    end)
    return true
end

function ClothesManager.unequipAll()
    local unequipList = {}
    local seen = {}
    for _, id in ipairs(ClothesManager.detectCurrentClothes()) do
        local numId = tonumber(id)
        if numId and numId > 0 and not seen[numId] then
            seen[numId] = true
            table.insert(unequipList, numId)
        end
    end
    if #unequipList == 0 then
        LogToConsole("`e[Clothes]: `wNo equipped clothes detected to unequip.")
        if type(TextOverlay) == "function" then
            TextOverlay("`e[Clothes] `wNo equipped clothes detected.")
        end
        return false
    end
    table.sort(unequipList)
    local stepDelay = ClothesManager.getDelay()
    RunThread(function()
        for _, id in ipairs(unequipList) do
            wear(id)
            Sleep(stepDelay)
        end
        LogToConsole("`c[Clothes]: `2Unequipped " .. #unequipList .. " clothes (skin unchanged).")
        if type(TextOverlay) == "function" then
            TextOverlay("`2[Clothes] `wUnequipped " .. #unequipList .. " items (skin kept)")
        end
    end)
    return true
end

function ClothesManager.showDialog()
    local detected = ClothesManager.detectCurrentClothes()
    local d = "set_default_color|`o\n" ..
              "add_label_with_icon|big|`cWardrobe & Clothes Sets``|left|1442|\n" ..
              "add_spacer|small|\n"

    if #detected > 0 then
        local names = {}
        for _, id in ipairs(detected) do
            local okInfo, info = pcall(GetItemInfo, id)
            local n = (okInfo and info and info.name) or tostring(id)
            table.insert(names, n)
        end
        d = d .. "add_textbox|`2Current Worn (`w" .. #detected .. " items`2): `7" .. table.concat(names, ", ") .. "|left|\n"
    else
        d = d .. "add_textbox|`4Current Worn: `7Not cached yet. (Re-equip any item or re-enter world to sync)|left|\n"
    end
    d = d .. "add_smalltext|`7Equip Delay: `2" .. ClothesManager.getDelay() .. " ms `7(min 70 ms, /setdelay <ms>)|left|\n"
    d = d .. "add_button|btn_unequip_all_clothes|`4Unequip All Clothes (Keep Skin)|noflags|0|0|\n"
    d = d .. "add_spacer|small|\n"

    for i = 1, 5 do
        local setData = (state.clothes_sets and state.clothes_sets[i]) or {}
        local setItems = (type(setData) == "table" and setData.items) or setData or {}
        local count = #setItems
        local skinStr = ""
        if type(setData) == "table" and (setData.skin_rgb or setData.skin_name) then
            local skinLabel = ClothesManager.getSkinLabel(setData.skin_rgb, setData.skin_name)
            skinStr = " `7| Skin: `e" .. skinLabel
        end
        local statusStr = (count > 0) and ("`2" .. count .. " items" .. skinStr) or "`4[Empty]"
        d = d .. "add_label_with_icon|small|`eOutfit Set " .. i .. " `7(" .. statusStr .. "`7)|left|1442|\n"
        if count > 0 then
            local itemNames = {}
            for _, id in ipairs(setItems) do
                local okInfo, info = pcall(GetItemInfo, id)
                local n = (okInfo and info and info.name) or tostring(id)
                table.insert(itemNames, n)
            end
            d = d .. "add_smalltext|`7Items: `w" .. table.concat(itemNames, ", ") .. "|left|\n"
            d = d .. "add_button|btn_wear_set_" .. i .. "|`2Wear Set " .. i .. "|noflags|0|0|\n"
            d = d .. "add_button|btn_reset_set_" .. i .. "|`4Reset Set " .. i .. "|noflags|0|0|\n"
        end
        d = d .. "add_button|btn_save_set_" .. i .. "|`cSave Current to Set " .. i .. "|noflags|0|0|\n"
        d = d .. "add_spacer|small|\n"
    end

    d = d .. "add_quick_exit|\n" ..
             "end_dialog|clothes_manager|Close||\n"

    SendVariantList({ [0] = "OnDialogRequest", [1] = DialogTheme.wrap(d) })
end

local function relog()
    local worldName = GetSafeWorldName()
    if worldName ~= "EXIT" and worldName ~= "Unknown" then
        SendPacket(3, "action|join_request\nname|" .. worldName .. "\ninvitedWorld|0")
    end
end

-- ==========================================
-- MY WORLDS (Tab World): daftar world milik sendiri
-- Flow: wrench diri sendiri -> popup profil -> klik my_worlds -> warpmenu
-- ==========================================
local myWorlds = {
    list = {},            -- array nama world (sorted), hasil parse warpmenu
    filter = "",
    fetching = false,
    awaiting_self_popup = false,
    suppress_warp_menu = false,
    last_refresh = 0,
    auto_tried = false,
}

local function warp_to_world(name)
    if not name or name == "" then return end
    SendPacket(3, "action|join_request\nname|" .. tostring(name):upper() .. "\ninvitedWorld|0")
end

local function parse_warpmenu_worlds(content)
    local seen = {}
    local found = {}
    for wname in content:gmatch("add_button|([%w]+)|") do
        if wname ~= "back" and wname ~= "filter_btn" and not seen[wname] then
            seen[wname] = true
            found[#found + 1] = wname
        end
    end
    table.sort(found)
    return found
end

local function request_my_worlds()
    if myWorlds.fetching then return end
    local lp = GetSafeLocal()
    local netid = lp and tonumber(lp.netID or lp.netid) or nil
    if not netid then
        TextOverlay("`4[World] Local player not found!")
        return
    end
    myWorlds.fetching = true
    myWorlds.awaiting_self_popup = true
    -- Step 1: wrench diri sendiri -> server balas dialog popup (profil)
    SendPacket(2, "action|wrench\n|netid|" .. netid)
    -- Safety timeout 6 detik: reset flags kalau server tidak merespon
    RunThread(function()
        Sleep(6000)
        if myWorlds.fetching then
            myWorlds.fetching = false
            myWorlds.awaiting_self_popup = false
            myWorlds.suppress_warp_menu = false
        end
    end)
end

local silent_bank_sync_pending = false
local last_bank_sync_time = 0

local function sync_local_bank_balance(force)
    local now = os.clock()
    if not force and (now - last_bank_sync_time) < 2.0 then return end
    local lp = GetSafeLocal()
    if lp and lp.netid then
        silent_bank_sync_pending = true
        last_bank_sync_time = now
        SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. lp.netid .. "|\nbuttonClicked|viewinv")
    end
end

local function find_netid_by_name_or_uid(name, uid)
    local ok, pList = pcall(GetPlayerList)
    if not ok or not pList then return nil end
    local cleanTargetName = name and Filter(name):lower():gsub("[%+%s%@]+", "")
    local targetUid = tonumber(uid or 0)

    for _, p in pairs(pList) do
        local pNet = tonumber(p.netid or p.netID)
        local pUid = tonumber(p.userid or p.userID or 0)
        local pName = p.name and Filter(p.name):lower():gsub("[%+%s%@]+", "")

        if targetUid ~= 0 and pUid ~= 0 and pUid == targetUid then
            return pNet
        end
        if cleanTargetName and pName and cleanTargetName ~= "" and (cleanTargetName == pName or pName:find(cleanTargetName, 1, true) or cleanTargetName:find(pName, 1, true)) then
            return pNet
        end
    end
    return nil
end

local function find_closest_player(pos)
    local isLocalSuccess, localPlayer = pcall(GetLocal)
    local localNetID = isLocalSuccess and localPlayer and tonumber(localPlayer.netID or localPlayer.netid) or nil
    local isListSuccess, playerList = pcall(GetPlayerList)
    if not isListSuccess or not playerList then return nil end
    local targetX = tonumber(pos.x)
    local targetY = tonumber(pos.y)
    local closestPlayer = nil
    local minDistanceSq = nil
    local maxSearchRadiusSq = 1600
    for _, player in pairs(playerList) do
        local playerNetID = tonumber(player.netID or player.netid)
        local playerPos = player and player.pos
        if playerNetID and playerPos and playerPos.x and playerPos.y and playerNetID ~= localNetID then
            local dx = tonumber(playerPos.x) - targetX
            local dy = tonumber(playerPos.y) - targetY
            local distSq = (dx * dx) + (dy * dy)
            if distSq <= maxSearchRadiusSq and (not minDistanceSq or distSq < minDistanceSq) then
                closestPlayer = player
                minDistanceSq = distSq
            end
        end
    end
    return closestPlayer
end

local function resolve_active_wrench_action(is_right_click)
    -- Check secondary modifier
    if state.wrench_sec_enabled then
        -- 1. Tombol Hotkey Fast Kick SELALU memicu Secondary Action jika Secondary Mode Enable
        local vkKick = tonumber(state.hotkey_fast_kick) or 164
        if is_custom_key_held(vkKick) then
            return state.wrench_sec_action or "kick"
        end

        -- 2. Jika 'Use Mouse instead' ON, Klik Kanan JUGA memicu Secondary Action
        if state.wrench_use_mouse and (is_right_click or is_rmb_held()) then
            return state.wrench_sec_action or "kick"
        end
    end

    -- 3. Default: Jalankan Main Wrench (Off / Pull / Kick / Ban)
    local pri = state.wrench_primary
    if pri ~= "pull" and pri ~= "kick" and pri ~= "ban" and pri ~= "off" then
        pri = (state.pull and "pull") or (state.kick and "kick") or (state.ban and "ban") or "off"
        state.wrench_primary = pri
    end
    return pri
end

local function perform_wrench_action(netid, playerName, options)
    local targetNetID = tonumber(netid)
    if not targetNetID then return false end
    local isLocalSuccess, localPlayer = pcall(GetLocal)
    local localNetID = isLocalSuccess and localPlayer and tonumber(localPlayer.netID or localPlayer.netid) or nil
    if localNetID and targetNetID == localNetID then return false end

    local opts = type(options) == "table" and options or {}
    local actionToPerform
    if opts.force_pull then
        actionToPerform = "pull"
    elseif opts.action then
        actionToPerform = opts.action
    else
        actionToPerform = resolve_active_wrench_action(opts.is_right_click)
    end

    if (actionToPerform == "off" or not actionToPerform) and not state.showmodal then
        return false -- Biarkan dialog popup biasa muncul jika off dan showmodal tidak aktif
    end

    local allowShowBal = opts.allow_showbal
    if allowShowBal == nil then allowShowBal = true end
    if not state.showmodal then allowShowBal = false end
    local name = playerName or "Unknown"
    local executed = false

    if actionToPerform == "pull" then
        SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. targetNetID .. "|\nbuttonClicked|pull")
        if has_valid_chat_text(state.pull_msg) then
            local msg = state.pull_msg:gsub("{name}", name)
            if has_valid_chat_text(msg) then
                SendPacket(2, "action|input\ntext|" .. msg)
            end
        end
        if allowShowBal and state.showmodal then
            RunDelayed(100, function(id)
                SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. id .. "|\nbuttonClicked|viewinv")
            end, targetNetID)
        end
        executed = true
    elseif actionToPerform == "kick" then
        SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. targetNetID .. "|\nbuttonClicked|kick")
        if has_valid_chat_text(state.kick_msg) then
            local msg = state.kick_msg:gsub("{name}", name)
            if has_valid_chat_text(msg) then
                SendPacket(2, "action|input\ntext|" .. msg)
            end
        end
        executed = true
    elseif actionToPerform == "ban" then
        SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. targetNetID .. "|\nbuttonClicked|world_ban")
        executed = true
    elseif state.showmodal then
        SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. targetNetID .. "|\nbuttonClicked|viewinv")
        executed = true
    end

    return executed
end

local function should_skip_player(p)
    if not p then return true end
    local targetNet = tonumber(p.netid or p.netID)
    local targetUid = tonumber(p.userid or p.userID)
    local targetName = p.name and Filter(p.name):lower():gsub("[%+%s%@]+", "")

    -- Check blacklist
    if targetUid and is_user_blacklisted(targetUid) then
        return true -- Blocked by blacklist
    end

    -- Skip local player (by NetID, UserID, or Name)
    local lp = GetSafeLocal()
    if lp then
        local lpNet = tonumber(lp.netid or lp.netID)
        if lpNet and targetNet and lpNet == targetNet then
            return true
        end
        local lpUid = tonumber(lp.userid or lp.userID or 0)
        if lpUid and targetUid and lpUid ~= 0 and lpUid == targetUid then
            return true
        end
        local lpName = lp.name and Filter(lp.name):lower():gsub("[%+%s%@]+", "")
        if lpName and targetName and lpName ~= "" and (lpName == targetName or targetName:find(lpName, 1, true)) then
            return true
        end
    end

    return false
end

local function check_and_execute_pull(player, reason)
    if not player then return end
    if should_skip_player(player) then return end

    local netID = tonumber(player.netID or player.netid)
    local userID = tonumber(player.userid or player.userID)
    local playerName = player.name or "Unknown"
    if not netID then return end

    local isHold = reason and reason:find("Hold")
    local isInstant = (state.apt_instant_mode ~= false)
    local min_modal = tonumber(state.apt_min_modal) or 0
    local now = os.clock()

    -- Jika memerlukan cek modal (viewinv ke server), batasi cooldown minimal 0.4s agar server tidak terkena spam viewinv
    local cooldownDuration = (min_modal > 0) and 0.4 or (isInstant and 0.0 or (isHold and 0.02 or 0.5))
    if apt_pull_cooldown[netID] and (now - apt_pull_cooldown[netID] < cooldownDuration) then
        return
    end

    apt_pull_cooldown[netID] = now

    local function do_pull_action()
        local min_modal = tonumber(state.apt_min_modal) or 0
        if min_modal <= 0 then
            -- Direct pull without min modal requirement (Instant Dual Burst)
            SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. netID .. "|\nbuttonClicked|pull")
            if isInstant then
                -- 0ms delay burst send
                SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. netID .. "|\nbuttonClicked|pull")
            else
                RunDelayed(35, function()
                    SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. netID .. "|\nbuttonClicked|pull")
                end)
            end
            local cleanName = Filter(playerName)
            if has_valid_chat_text(state.pull_msg) then
                local msg = state.pull_msg:gsub("{name}", cleanName)
                if has_valid_chat_text(msg) then
                    SendPacket(2, "action|input\ntext|" .. msg)
                end
            end
            TextOverlay("`w[`2APT`w] Auto Pulled `2" .. cleanName .. " `w(" .. (reason or "Scan") .. ")")
            if webhook.pull and webhook.pull ~= "" then
                local lpName = GetSafeLocalName()
                local worldName = GetSafeWorldName()
                Webhuk(webhook.pull, "Proxy TeamHELL", "", "**Player:** `2" .. lpName .. "`w\n**Action:** Auto Pulled `4" .. cleanName .. "`w (UID: `9" .. (userID or "?") .. "`w)\n**Reason:** " .. (reason or "Scan") .. "\n**World:** `9" .. worldName .. "`w\n**Time:** " .. os.date("%I:%M %p"))
            end
        else
            -- Min modal required: request viewinv silently
            pending_modal_pull[netID] = {
                netid = netID,
                userid = userID,
                name = Filter(playerName),
                reason = reason or "Scan",
                timestamp = os.clock(),
            }
            SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. netID .. "|\nbuttonClicked|viewinv")
        end
    end

    if isHold or state.apt_instant_mode ~= false then
        -- Instant 0ms for Hold Mode & Instant Mode
        do_pull_action()
    else
        -- 20ms ultra-fast delay for passive tile scanner
        RunThread(function()
            Sleep(20)
            -- Verify player is still present in the world before sending packet
            local isStillValid = false
            local ok, pList = pcall(GetPlayerList)
            if ok and pList then
                for _, p in pairs(pList) do
                    if tonumber(p.netid or p.netID) == netID then
                        isStillValid = true
                        break
                    end
                end
            end
            if isStillValid then
                do_pull_action()
            end
        end)
    end
end

local function make_rainbow_text(text)
    local clean_text = Filter(text)
    local result = ""
    for char in clean_text:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
        if char == " " then
            result = result .. " "
        else
            local random_color = colors[math.random(#colors)]
            result = result .. random_color .. char
        end
    end
    return result
end

local function start_spammer_thread()
    state.spam_active = true
    RunThread(function()
        while state.spam_active do
            local sentAny = false
            if state.use_text1 and state.spam_text1 and state.spam_text1 ~= "" then
                sentAny = true
                local text = state.spam_text1
                if state.spam_rainbow then
                    text = make_rainbow_text(text)
                elseif state.spam_rline then
                    text = colors[math.random(#colors)] .. Filter(text)
                end
                SendPacket(2, "action|input\n|text|" .. text)
                Sleep(tonumber(state.delay1) or 5000)
            end
            if not state.spam_active then break end
            if state.use_text2 and state.spam_text2 and state.spam_text2 ~= "" then
                sentAny = true
                local text = state.spam_text2
                if state.spam_rainbow then
                    text = make_rainbow_text(text)
                elseif state.spam_rline then
                    text = colors[math.random(#colors)] .. Filter(text)
                end
                SendPacket(2, "action|input\n|text|" .. text)
                Sleep(tonumber(state.delay2) or 5000)
            end
            if not state.spam_active then break end
            if state.use_text3 and state.spam_text3 and state.spam_text3 ~= "" then
                sentAny = true
                local text = state.spam_text3
                if state.spam_rainbow then
                    text = make_rainbow_text(text)
                elseif state.spam_rline then
                    text = colors[math.random(#colors)] .. Filter(text)
                end
                SendPacket(2, "action|input\n|text|" .. text)
                Sleep(tonumber(state.delay3) or 5000)
            end
            if not state.spam_active then break end
            if state.use_text4 and state.spam_text4 and state.spam_text4 ~= "" then
                sentAny = true
                local text = state.spam_text4
                if state.spam_rainbow then
                    text = make_rainbow_text(text)
                elseif state.spam_rline then
                    text = colors[math.random(#colors)] .. Filter(text)
                end
                SendPacket(2, "action|input\n|text|" .. text)
                Sleep(tonumber(state.delay4) or 5000)
            end
            if not sentAny then
                Sleep(1000)
            end
        end
    end)
end

local last_spam_toggle_time = 0
local function toggle_spammer()
    local now = os.clock()
    if (now - (last_spam_toggle_time or 0)) < 0.35 then
        return
    end
    last_spam_toggle_time = now
    if state.spam_active then
        state.spam_active = false
        TextOverlay("`w[`4Spammer Stopped`w]")
    else
        start_spammer_thread()
        TextOverlay("`w[`2Spammer Started`w]")
    end
    save_config()
end

local function ShowSpammerMenu()
    local start_stop_btn = ""
    if state.spam_active then
        start_stop_btn = "add_small_font_button|spam_toggle|`4Stop Spam|noflags|0|0|\n"
    else
        start_stop_btn = "add_small_font_button|spam_toggle|`2Start Spam|noflags|0|0|\n"
    end
    local checkbox1 = state.use_text1 and 1 or 0
    local checkbox2 = state.use_text2 and 1 or 0
    local checkbox3 = state.use_text3 and 1 or 0
    local checkbox4 = state.use_text4 and 1 or 0
    local rainbow_checkbox = state.spam_rainbow and 1 or 0
    local rline_checkbox = state.spam_rline and 1 or 0
    local dialog = "set_default_color|`w\n" ..
        "add_label_with_icon|big|`cSpammer Menu|left|32|\n" ..
        "add_spacer|small|\n" ..
        "add_checkbox|spam_rb|`cRainbow Character Spam|" .. rainbow_checkbox .. "|\n" ..
        "add_checkbox|spam_rline|`cRainbow Line Spam|" .. rline_checkbox .. "|\n" ..
        "add_spacer|small|\n" ..
        "add_checkbox|use_t1|`7Use Text 1|" .. checkbox1 .. "|\n" ..
        "add_text_input|t1|Text 1:|" .. state.spam_text1 .. "|100|\n" ..
        "add_text_input|d1|Delay 1 (ms):|" .. state.delay1 .. "|9|\n" ..
        "add_spacer|small|\n" ..
        "add_checkbox|use_t2|`7Use Text 2|" .. checkbox2 .. "|\n" ..
        "add_text_input|t2|Text 2:|" .. state.spam_text2 .. "|100|\n" ..
        "add_text_input|d2|Delay 2 (ms):|" .. state.delay2 .. "|9|\n" ..
        "add_spacer|small|\n" ..
        "add_checkbox|use_t3|`7Use Text 3|" .. checkbox3 .. "|\n" ..
        "add_text_input|t3|Text 3:|" .. state.spam_text3 .. "|100|\n" ..
        "add_text_input|d3|Delay 3 (ms):|" .. state.delay3 .. "|9|\n" ..
        "add_spacer|small|\n" ..
        "add_checkbox|use_t4|`7Use Text 4|" .. checkbox4 .. "|\n" ..
        "add_text_input|t4|Text 4:|" .. state.spam_text4 .. "|100|\n" ..
        "add_text_input|d4|Delay 4 (ms):|" .. state.delay4 .. "|9|\n" ..
        "add_spacer|small|\n" ..
        start_stop_btn ..
        "add_quick_exit|\n" ..
        "end_dialog|spam_menu|Close|Save Setting|\n"
    SendVariantList({ [0] = 'OnDialogRequest', [1] = DialogTheme.wrap(dialog) })
end

--#endregion
--#region 09C. Ping Display Name Tag
-- ==========================================
-- PING DISPLAY NEXT TO PLAYER NAME (get_current_ping declared above dialogs)
-- ==========================================

UniversalSpinTag = {
    players = {},
    apply = function(netid, spinNum)
        if not netid or netid < 0 or not spinNum then return end
        UniversalSpinTag.players[netid] = spinNum
        if not state.show_spin_name then return end
        local pName = nil
        local okP, p = pcall(GetPlayer, netid)
        if okP and p and p.name then
            pName = p.name
        else
            local okL, lp = pcall(GetLocal)
            if okL and lp and (lp.netid == netid or lp.netID == netid) then
                pName = lp.name
            end
        end
        if not pName or pName == "" then return end

        local cleanBase = pName:gsub("%s*`7%[`[0-9a-zA-Z#^]?%d+`7%]", "")
                               :gsub("%s*`w%[`[0-9a-zA-Z#^]?%d+`w%]", "")
                               :gsub("%s*%[%d+%]", "")

        local col = "`b"
        if spinNum == 0 then
            col = "`2"
        elseif spinNum % 2 == 1 then
            col = "`4"
        end
        local newName = cleanBase .. " `7[" .. col .. tostring(spinNum) .. "`7]"
        pcall(SendVariantList, { [0] = "OnNameChanged", [1] = newName }, tonumber(netid))
    end
}

local function is_name_display_active()
    return state.show_ping_name or state.show_spin_name
end

local is_ping_injecting = false
local last_valid_base_name = nil

local function format_name_with_ping(rawName)
    if not rawName or rawName == "" or rawName:match("^%s*$") then
        if last_valid_base_name then
            rawName = last_valid_base_name
        else
            return rawName
        end
    end
    -- strip any previously injected ping and spin tags from front or back
    local cleanBase = rawName:gsub("^`[0-9a-zA-Z#^]?`w%[`[0-9a-zA-Z#^]?%d+`w%]%s*", "")
        :gsub("^`w%[`[0-9a-zA-Z#^]?%d+`w%]%s*", "")
        :gsub("%s*`w%[`[0-9a-zA-Z#^]?%d+`w%]", "")
        :gsub("%s*%[%d+ms%]", "")
        :gsub("%s*%[%d+%]", "")
        :gsub("%s*`w%[`[0-9a-zA-Z#^]?%d+`w%]$", "")

    if cleanBase and cleanBase ~= "" and not cleanBase:match("^%s*$") then
        last_valid_base_name = cleanBase
    end

    local result = cleanBase

    -- Prepend ping if enabled: [23]
    if state.show_ping_name then
        local ping = get_current_ping()
        local pingColor = (ping <= 60 and "`2") or (ping <= 120 and "`9") or "`4"
        local pingTag = "`w[" .. pingColor .. ping .. "`w]"
        result = pingTag .. " " .. result
    end

    -- Append last spin if enabled & exists: [36] (with original color)
    if state.show_spin_name and state.last_spin_num ~= nil then
        local col = state.last_spin_color or "`2"
        local spinTag = " `w[" .. col .. tostring(state.last_spin_num) .. "`w]"
        result = result .. spinTag
    end

    return result
end

local function trigger_name_update()
    local ok, lp = pcall(GetLocal)
    if ok and lp then
        local sourceName = (last_valid_base_name and last_valid_base_name ~= "") and last_valid_base_name or lp.name
        if sourceName and sourceName ~= "" then
            local myNetID = lp.netid or lp.netID or 0
            local formatted = format_name_with_ping(sourceName)
            is_ping_injecting = true
            pcall(SendVariantList, { [0] = "OnNameChanged", [1] = formatted, _is_ping_injected = true }, tonumber(myNetID))
            pcall(SendVariantList, { [0] = "OnNameChanged", [1] = formatted, netID = tonumber(myNetID), _is_ping_injected = true })
            is_ping_injecting = false
        end
    end
end

local function clean_grow_name(raw)
    if not raw or type(raw) ~= "string" then return "" end
    -- 1. Bersihkan semua color codes `x dan backticks
    local cleaned = raw:gsub("`.", ""):gsub("`", ""):gsub("^@", "")
    -- 2. Hapus semua tag bracket [...] seperti [GOD PRO MAX], [HELL], [25], dll agar tidak tertangkap sebagai nama
    cleaned = cleaned:gsub("%b[]", " ")
    -- 3. Hapus prefix gelar umum seperti Dr. atau Doctor
    cleaned = cleaned:gsub("%f[%a][Dd][Rr]%.?%s+", " "):gsub("%f[%a][Dd]octor%s+", " ")
    -- 4. Ambil kata nama utama
    local word = cleaned:match("([%a][%w_]*)")
    return word and word:lower() or ""
end

local function is_local_player_name(targetName, targetNetID)
    if not targetName or type(targetName) ~= "string" then return false end
    -- block SpamSlave / bot names
    local lowerTarget = targetName:lower()
    if lowerTarget:find("spammer slave") or lowerTarget:find("slave") then
        return false
    end
    local lp = GetSafeLocal and GetSafeLocal() or (GetLocal and GetLocal())
    if not lp then return false end

    local myNetID = lp.netid or lp.netID
    local numTargetNet = tonumber(targetNetID)
    local numMyNet = tonumber(myNetID)

    -- Prioritas 1: Jika targetNetID tersedia dan valid, WAJIB sama dengan netID local player
    if numTargetNet and numTargetNet >= 0 and numMyNet and numMyNet >= 0 then
        return numTargetNet == numMyNet
    end

    -- Prioritas 2: Jika targetNetID tidak ada di paket, cocokkan nama dasar
    local myBase = clean_grow_name(lp.name)
    local targetBase = clean_grow_name(targetName)
    if myBase == "" or targetBase == "" then return false end

    if targetBase == myBase then
        -- Cek proteksi duplikasi: jika ada player lain di world dengan nama yang sama persis,
        -- tolak klaim tanpa netID valid agar visual Bryan tidak tertukar ke orang lain!
        local okP, players = pcall(GetPlayers)
        if okP and type(players) == "table" then
            local sameNameCount = 0
            for _, p in ipairs(players) do
                if p and p.name and clean_grow_name(p.name) == myBase then
                    sameNameCount = sameNameCount + 1
                end
            end
            if sameNameCount > 1 then
                return false
            end
        end
        return true
    end

    return false
end

local ping_name_thread_running = false
local function start_ping_name_thread()
    if ping_name_thread_running then return end
    ping_name_thread_running = true
    RunThread(function()
        while is_name_display_active() do
            trigger_name_update()
            Sleep(500)
        end
        -- On disable: restore clean name
        local ok2, lp2 = pcall(GetLocal)
        if ok2 and lp2 then
            local srcName = (last_valid_base_name and last_valid_base_name ~= "") and last_valid_base_name or lp2.name
            if srcName and srcName ~= "" then
                local myNetID = lp2.netid or lp2.netID or 0
                local cleanName = srcName:gsub("^`[0-9a-zA-Z#^]?`w%[`[0-9a-zA-Z#^]?%d+`w%]%s*", ""):gsub("^`w%[`[0-9a-zA-Z#^]?%d+`w%]%s*", ""):gsub("%s*`w%[`[0-9a-zA-Z#^]?%d+`w%]", ""):gsub("%s*%[%d+ms%]", ""):gsub("%s*%[%d+%]", ""):gsub("%s*`w%[`[0-9a-zA-Z#^]?%d+`w%]$", "")
                pcall(SendVariantList, { [0] = "OnNameChanged", [1] = cleanName }, tonumber(myNetID))
            end
        end
        ping_name_thread_running = false
    end)
end

--#endregion
--#region 09D. Profiles & Shadow Farm Controller
-- === PROFILES & SHADOW FARM CONTROLLER ===
-- Baca state terakhir dari config (persistent across rerun)
do
    local _sf_active = (state.shadow_farm_active == true)
    shadow_farm_state = {
        active = _sf_active,
        status = _sf_active and "active" or "idle", -- "idle" | "deploying" | "active" | "recalling"
        awaiting_popup = false,
        awaiting_shadowfarm = false,
        pending_action = nil, -- "deploy" or "recall"
        last_action_time = 0,
    }
end

function trigger_shadow_farm(action)
    local lp = GetSafeLocal()
    local netid = lp and tonumber(lp.netID or lp.netid) or nil
    if not netid then
        TextOverlay("`4[Shadow Farm] Local player not found!")
        return
    end

    local now = os.clock()
    if now - shadow_farm_state.last_action_time < 1.0 then
        TextOverlay("`e[Shadow Farm] Please wait a moment...")
        return
    end
    shadow_farm_state.last_action_time = now

    if action == "sync" then
        shadow_farm_state.syncing = true
        shadow_farm_state.pending_action = nil
        shadow_farm_state.awaiting_popup = true
        shadow_farm_state.awaiting_shadowfarm = false
        TextOverlay("`2[Shadow Farm] `wSyncing status with server...")
    else
        local targetAction = action
        if not targetAction then
            targetAction = (shadow_farm_state.status == "active" or shadow_farm_state.active) and "recall" or "deploy"
        end
        shadow_farm_state.syncing = false
        shadow_farm_state.pending_action = targetAction
        shadow_farm_state.status = (targetAction == "deploy" and "deploying" or "recalling")
        shadow_farm_state.awaiting_popup = true
        shadow_farm_state.awaiting_shadowfarm = false

        local actLabel = (targetAction == "deploy" and "`2Deploy" or "`4Recall")
        TextOverlay("`e[Shadow Farm] `wRequesting " .. actLabel .. "...")
    end

    SendPacket(2, "action|wrench\n|netid|" .. netid .. "\n")

    RunThread(function()
        Sleep(6000)
        if shadow_farm_state.awaiting_popup or shadow_farm_state.awaiting_shadowfarm or shadow_farm_state.syncing then
            shadow_farm_state.awaiting_popup = false
            shadow_farm_state.awaiting_shadowfarm = false
            shadow_farm_state.pending_action = nil
            shadow_farm_state.syncing = false
            if shadow_farm_state.status == "deploying" then
                shadow_farm_state.status = "idle"
                shadow_farm_state.active = false
            elseif shadow_farm_state.status == "recalling" then
                shadow_farm_state.status = "active"
                shadow_farm_state.active = true
            end
        end
    end)
end

--#endregion
--#region 09E. Titles & Custom Titles Manager
-- === TITLES & CUSTOM TITLES MANAGER ===
titles_state = {
    loaded = false,
    gpm_mode = 1,
    awaiting_popup = false,
    is_scanning = false,
    is_saving = false,
    last_auto_fetch = 0,
    synced_session = false,
    standard = {
        { key = "LegendaryStatusHidden", name = "Legendary Title", relog = false, enabled = false },
        { key = "MaxLevelStatusHidden", name = "Level 125 Title", relog = true, enabled = false },
        { key = "DonorStatusHidden", name = "MVP+ Title", relog = true, enabled = false },
        { key = "DoctorStatusHidden", name = "Doctor Title", relog = true, enabled = false },
        { key = "MaxStatusHidden", name = "Max Title", relog = false, enabled = false },
        { key = "MentorStatusHidden", name = "Mentor Title", relog = true, enabled = false },
    },
    custom = {
        { key = "CustomTitleHidden_3829992607", raw = "`4[HELL]``", clean = "[HELL]", enabled = false },
        { key = "CustomTitleHidden_2210894240", raw = "`9[JUDI]``", clean = "[JUDI]", enabled = false },
        { key = "CustomTitleHidden_4124446225", raw = "`^[CPS]``", clean = "[CPS]", enabled = false },
        { key = "CustomTitleHidden_3407557729", raw = "`1[`2R`3I`4C`5H`6]``", clean = "[RICH]", enabled = false },
        { key = "CustomTitleHidden_4237567405", raw = "`4[M`#E`6O`7W]``", clean = "[MEOW]", enabled = false },
        { key = "CustomTitleHidden_949500314", raw = "`c[BLOCKMO]``", clean = "[BLOCKMO]", enabled = false },
        { key = "CustomTitleHidden_77852874", raw = "`c[`#RESELLER``]``", clean = "[RESELLER]", enabled = false },
        { key = "CustomTitleHidden_606454424", raw = "`b[`7$$$`sLUXURY`7$$$`b]``", clean = "[$$$LUXURY$$$]", enabled = false },
        { key = "CustomTitleHidden_2352357465", raw = "`6[`9L`6E`8G`8E`9N`6D`9A`6R`9Y`b`6]", clean = "[LEGENDARY]", enabled = false },
        { key = "CustomTitleHidden_636401895", raw = "`7[`aSHADOW`sx`aMYTHICAL`7]``", clean = "[SHADOWxMYTHICAL]", enabled = false },
        { key = "CustomTitleHidden_2424006080", raw = "`5[R`#A`7W`1R]``", clean = "[RAWR]", enabled = false },
        { key = "CustomTitleHidden_4090507722", raw = "`c[`9EXCLUSIVE`c]``", clean = "[EXCLUSIVE]", enabled = false },
        { key = "CustomTitleHidden_3170823703", raw = "`2[`^KO`rO`tPA`2]``", clean = "[KOOPA]", enabled = false },
        { key = "CustomTitleHidden_3341627270", raw = "`c[WIN-COMMUNITY]``", clean = "[WIN-COMMUNITY]", enabled = false },
        { key = "CustomTitleHidden_1372115230", raw = "`4G`9A`2Y``", clean = "GAY", enabled = false },
    }
}

-- Restore persisted titles from saved config if available
if type(state.titles_custom) == "table" and #state.titles_custom > 0 then
    titles_state.custom = state.titles_custom
    titles_state.loaded = true
end
if type(state.titles_standard) == "table" and #state.titles_standard > 0 then
    titles_state.standard = state.titles_standard
end
if state.titles_gpm_mode then
    titles_state.gpm_mode = state.titles_gpm_mode
end

function fetch_player_titles(silent)
    local lp = GetSafeLocal()
    local netid = lp and tonumber(lp.netID or lp.netid) or nil
    if not netid then
        if not silent then TextOverlay("`4[Titles] Local player not found!") end
        return
    end

    fetching_titles_silent = (silent == true)
    titles_state.awaiting_popup = true
    titles_state.is_scanning = true

    -- Step 1: Wrench diri sendiri agar server mengirim dialog profil
    SendPacket(2, "action|wrench\n|netid|" .. netid .. "\n")
    if not silent then
        TextOverlay("`e[Titles] `wScanning titles from server...")
    end

    -- Safety timeout: 5 detik
    RunThread(function()
        Sleep(5000)
        if titles_state.awaiting_popup or titles_state.is_scanning or fetching_titles_silent then
            titles_state.awaiting_popup = false
            titles_state.is_scanning = false
            fetching_titles_silent = false
        end
    end)
end

function silent_auto_fetch_titles(force)
    local now = os.clock()
    if not force and now - (titles_state.last_auto_fetch or 0) < 15.0 then return end
    titles_state.last_auto_fetch = now
    fetch_player_titles(true)
end

function sync_titles_from_player_name(rawName)
    if not rawName or rawName == "" then return end
    local cleanName = Filter and Filter(rawName) or rawName:gsub("`.", "")

    -- 1. Standard titles
    if cleanName:find("of Legend") then
        for _, s in ipairs(titles_state.standard) do
            if s.key == "LegendaryStatusHidden" then s.enabled = true end
        end
    end
    if cleanName:find("Dr%.") or cleanName:find("Doctor") then
        for _, s in ipairs(titles_state.standard) do
            if s.key == "DoctorStatusHidden" then s.enabled = true end
        end
    end
    if cleanName:find("%[MVP%+?%]") then
        for _, s in ipairs(titles_state.standard) do
            if s.key == "DonorStatusHidden" then s.enabled = true end
        end
    end

    -- 2. Custom titles matching
    for _, cust in ipairs(titles_state.custom) do
        if cust.clean and cust.clean ~= "" then
            if cleanName:find(cust.clean, 1, true) then
                cust.enabled = true
            end
        end
    end

    -- Passive title sync complete (no background auto-wrench to prevent random dialog popups)
end

function save_player_titles(silent)
    local packet = "action|dialog_return\ndialog_name|popup\n"

    -- Standard titles: 0 = show, 1 = hide (hanya kirim yang dimiliki akun)
    for _, std in ipairs(titles_state.standard) do
        if std.owned then
            packet = packet .. std.key .. "|" .. (std.enabled and "0" or "1") .. "|\n"
        end
    end

    -- Custom titles: 0 = show, 1 = hide
    for _, cust in ipairs(titles_state.custom) do
        packet = packet .. cust.key .. "|" .. (cust.enabled and "0" or "1") .. "|\n"
    end

    -- Pro Max Animation Mode: server sekarang pakai add_button, klik tombol mode yang dipilih
    packet = packet .. "buttonClicked|gpmmode" .. titles_state.gpm_mode .. "\n"
    -- Set silent flag: response dari server (dialog balik) tidak perlu di-scan/overlay
    titles_state.is_saving = true
    fetching_titles_silent = true
    SendPacket(2, packet)

    -- Persist to config
    state.titles_custom = titles_state.custom
    state.titles_standard = titles_state.standard
    state.titles_gpm_mode = titles_state.gpm_mode
    save_config()
end

--#endregion
--#region 09F. Activity Hub & Auto-Buy Controller
-- =========================================================================
-- ACTIVITY HUB & AUTO-BUY CONTROLLER
-- =========================================================================
state.activity_autobuy = false
state.activity_silent = false
state.activity_busy = false
state.activity_drain = false  -- flag: dismiss sisa dialog setelah Stop ditekan
state.activity_awaiting_confirm = false -- flag: menandakan paket klik sudah terkirim dan menunggu dialog confirm
state.activity_credits = state.activity_credits or 0
state.activity_hub_target = state.activity_hub_target or 4
state.activity_hub_status = "Idle"

ActivityOffers = {
    { id = 0,  cost = 1,     item_id = 16706, count = 50,  name = "50x Item 16706", short_name = "Item 16706" },
    { id = 1,  cost = 3,     item_id = 16980, count = 10,  name = "10x Item 16980", short_name = "Item 16980" },
    { id = 2,  cost = 5,     item_id = 16768, count = 200, name = "200x Item 16768", short_name = "Item 16768" },
    { id = 3,  cost = 10,    item_id = 16990, count = 1,   name = "1x Spammer Slave", short_name = "Spammer Slave" },
    { id = 4,  cost = 20,    item_id = 16992, count = 1,   name = "1x Item 16992", short_name = "Item 16992" },
    { id = 5,  cost = 25,    item_id = 274,   count = 1,   name = "1x Item 274", short_name = "Item 274" },
    { id = 6,  cost = 40,    item_id = 16714, count = 1,   name = "1x Item 16714", short_name = "Item 16714" },
    { id = 7,  cost = 69,    item_id = 1628,  count = 1,   name = "1x Item 1628", short_name = "Item 1628" },
    { id = 8,  cost = 100,   item_id = 408,   count = 1,   name = "1x Item 408", short_name = "Item 408" },
    { id = 9,  cost = 200,   item_id = 16792, count = 1,   name = "1x Item 16792", short_name = "Item 16792" },
    { id = 10, cost = 360,   item_id = 2408,  count = 1,   name = "1x Item 2408", short_name = "Item 2408" },
    { id = 11, cost = 666,   item_id = 10998, count = 1,   name = "1x Item 10998", short_name = "Item 10998" },
    { id = 12, cost = 1500,  item_id = 9476,  count = 1,   name = "1x Item 9476", short_name = "Item 9476" },
    { id = 13, cost = 2000,  item_id = 4428,  count = 1,   name = "1x Item 4428", short_name = "Item 4428" },
    { id = 14, cost = 2500,  item_id = 16996, count = 1,   name = "1x Item 16996", short_name = "Item 16996" },
    { id = 15, cost = 4000,  item_id = 16924, count = 1,   name = "1x Item 16924", short_name = "Item 16924" },
    { id = 16, cost = 5000,  item_id = 1660,  count = 1,   name = "1x Item 1660", short_name = "Item 1660" },
    { id = 17, cost = 10000, item_id = 16984, count = 1,   name = "1x Item 16984", short_name = "Item 16984" },
}

function get_activity_offer_label(offer)
    if not offer then return "" end
    local item_name = nil
    if GetItemInfo then
        local ok, info = pcall(GetItemInfo, offer.item_id)
        if ok and info and info.name and info.name ~= "" then
            item_name = info.name:gsub("`.", "")
        end
    end
    local display_name = item_name or offer.short_name or offer.name
    return string.format("[%d ACT] %s", offer.cost, display_name)
end

function trigger_activity_credits_fetch()
    state.activity_silent = true
    SendPacket(2, "action|dialog_return\ndialog_name|social\nbuttonClicked|activity\n")
    TextOverlay("`e[Activity Hub] `wChecking Activity Credits...")
end

RunThread(function()
    while true do
        if state.activity_autobuy then
            local offer = ActivityOffers[state.activity_hub_target or 4]
            if offer then
                state.activity_silent = true
                state.activity_busy = true
                state.activity_hub_status = "Buying " .. (offer.short_name or offer.name)
                -- Trigger: buka Activity Hub dari Social Menu
                SendPacket(2, "action|dialog_return\ndialog_name|social\nbuttonClicked|activity\n")

                -- Tunggu hingga transaksi selesai di-handle oleh OnDialogRequest atau timeout ~400ms
                local waitCount = 0
                while state.activity_autobuy and state.activity_busy and waitCount < 8 do
                    Sleep(50)
                    waitCount = waitCount + 1
                end
                state.activity_busy = false
                Sleep(50) -- jeda minimum antar pembelian
            else
                Sleep(100)
            end
        else
            Sleep(200)
        end
    end
end)

--#endregion
--#region 09G. Casino Spin Prediction & Helpers
-- === Prediksi spin ===
local function remefunc(number)
    if number == 19 or number == 28 or number == 0 then return 0 end
    local num1 = math.floor(number / 10)
    local num2 = number % 10
    return tonumber((string.sub(tostring(num1 + num2), -1)))
end

local function qemefunc(number)
    if number >= 10 then return tonumber((string.sub(number, -1)))
    elseif number == 0 then return 1 end
    return number
end

local function lewax6func(number)
    local num = tonumber(number) or 0
    local mod10 = num % 10
    local mod100 = num % 100
    if num == 0 then return 1, "AUTO" end
    if mod100 == 10 or mod100 == 20 or mod100 == 30 then return 0, "X6" end
    if mod100 == 9 or mod100 == 19 or mod100 == 29 then return 9, "X3" end
    if mod100 == 1 or mod100 == 11 or mod100 == 21 or mod100 == 31 then return 1, "AUTO" end
    if mod100 == 2 or mod100 == 12 or mod100 == 22 or mod100 == 32 then return 2, "AUTO" end
    return mod10, nil
end

local function lewax7func(number)
    local num = tonumber(number) or 0
    local mod10 = num % 10
    local mod100 = num % 100
    if num == 0 then return 1, "AUTO" end
    if mod100 == 10 or mod100 == 20 or mod100 == 30 then return 0, "X7" end
    if mod100 == 9 or mod100 == 19 or mod100 == 29 then return 9, "X3" end
    if mod100 == 1 or mod100 == 11 or mod100 == 21 or mod100 == 31 then return 1, "AUTO" end
    if mod100 == 2 or mod100 == 12 or mod100 == 22 or mod100 == 32 then return 2, "AUTO" end
    if mod100 == 3 or mod100 == 13 or mod100 == 23 or mod100 == 33 then return 3, "AUTO" end
    return mod10, nil
end

local function lemefunc(number)
    if number == 1 or number == 10 or number == 29 then return 1
    elseif number == 0 or number == 19 or number == 28 then return 0 end
    local num1 = math.floor(number / 10)
    local num2 = number % 10
    return tonumber((string.sub(tostring(num1 + num2), -1)))
end

local function lemeagusfunc(number)
    local num = tonumber(number) or 0
    local num1 = math.floor(num / 10)
    local num2 = num % 10
    return (num1 + num2) % 10
end

local function slemefunc(number)
    if number == 19 or number == 28 then return 0, "x5"
    elseif number == 1 or number == 10 or number == 29 then return 1, "x3"
    elseif number == 0 then return 0, "lose" end
    local num1 = math.floor(number / 10)
    local num2 = number % 10
    local hasil = (num1 + num2) % 10
    if hasil == 2 or hasil == 3 or hasil == 9 then return hasil, "lose" end
    return hasil, "normal"
end

local function getGame(num)
    local n = tonumber(num) or 0
    if state.allgames then
        -- REME
        local r_res = remefunc(n)
        local r_col = "`w"
        if r_res >= 1 and r_res <= 4 then r_col = "`4"
        elseif r_res == 5 or r_res == 6 then r_col = "`9"
        elseif r_res >= 7 or r_res == 0 then r_col = "`2" end
        local remeText = "`9[`9REME`w: " .. r_col .. tostring(r_res) .. "`9]"

        -- LEME
        local l_res = lemefunc(n)
        local l_col = "`w"
        if l_res == 2 or l_res == 9 then l_col = "`4"
        elseif l_res >= 3 and l_res <= 5 then l_col = "`9"
        elseif l_res == 6 or l_res == 7 or l_res == 8 or l_res == 1 or l_res == 0 then l_col = "`2" end
        local l_extra = ""
        if l_res == 1 then l_extra = "`23X"
        elseif l_res == 0 then l_extra = "`24X"
        end
        local lemeText = "`9[`9LEME`w: " .. l_col .. tostring(l_res) .. "`9]"
        if l_extra ~= "" then lemeText = lemeText .. " `9[" .. l_extra .. "`9]" end

        -- QEME
        local q_res = qemefunc(n)
        local q_col = "`w"
        if q_res >= 1 and q_res <= 4 then q_col = "`4"
        elseif q_res == 5 or q_res == 6 then q_col = "`9"
        elseif q_res >= 7 or q_res == 0 then q_col = "`2" end
        local qemeText = "`9[`9QEME`w: " .. q_col .. tostring(q_res) .. "`9]"

        local hasMulti = (l_extra ~= "" or r_res == 0 or q_res == 0)
        return remeText .. " " .. lemeText .. " " .. qemeText, hasMulti
    end

    local mode = ""
    local result = 0
    local color = "`w"
    local autoWinText = ""
    if state.reme then
        mode = "REME"
        result = remefunc(tonumber(num))
        if result >= 1 and result <= 4 then color = "`4"
        elseif result == 5 or result == 6 then color = "`9"
        elseif result == 7 or result == 8 or result == 9 or result == 0 then color = "`2" end
        if result == 0 then autoWinText = "`2X3" elseif result == 1 then autoWinText = "`4LOSE" end
    elseif state.qeme then
        mode = "QEME"
        result = qemefunc(tonumber(num))
        if result >= 1 and result <= 4 then color = "`4"
        elseif result == 5 or result == 6 then color = "`9"
        elseif result >= 7 and result <= 9 or result == 0 then color = "`2" end
        if result == 0 then autoWinText = "`2X3" elseif result == 1 then autoWinText = "`4LOSE" end
    elseif state.leme then
        mode = "LEME"
        result = lemefunc(tonumber(num))
        if result == 2 or result == 9 then color = "`4"
        elseif result >= 3 and result <= 5 then color = "`9"
        elseif result == 6 or result == 7 or result == 8 or result == 1 or result == 0 then color = "`2" end
        if result == 1 then autoWinText = "`2X3"
        elseif result == 0 then autoWinText = "`2X4"
        elseif result == 2 or result == 9 then autoWinText = "`4LOSE" end
    elseif state.sleme then
        local val, status = slemefunc(tonumber(num))
        result = val
        mode = "SLEME"
        if status == "x5" then color = "`2" autoWinText = "`2X5"
        elseif status == "x3" then color = "`2" autoWinText = "`2X3"
        elseif status == "lose" then color = "`4" autoWinText = "`4LOSE"
        elseif result == 7 or result == 8 then color = "`2"
        else color = "`9" end
    elseif state.lewa6 then
        mode = "LX6"
        local value, label = lewax6func(tonumber(num))
        result = value
        if label == "X6" or label == "X3" or label == "AUTO" then
            color = "`2"
            if label == "AUTO" then autoWinText = "`2AUTO" else autoWinText = "`2" .. label end
        else
            if result >= 7 and result <= 9 then color = "`2"
            elseif result >= 4 and result <= 6 then color = "`9"
            else color = "`4" end
        end
    elseif state.lewa7 then
        mode = "LX7"
        local value, label = lewax7func(tonumber(num))
        result = value
        if label == "X7" or label == "X3" or label == "AUTO" then
            color = "`2"
            if label == "AUTO" then autoWinText = "`2AUTO" else autoWinText = "`2" .. label end
        else
            if result >= 7 and result <= 9 then color = "`2"
            elseif result >= 4 and result <= 6 then color = "`9"
            else color = "`4" end
        end
    elseif state.lemeagus then
        mode = "LEME AGUS"
        result = lemeagusfunc(tonumber(num))
        if result == 0 or result == 1 or result == 7 or result == 8 or result == 9 then
            color = "`2"
        elseif result == 5 or result == 6 then
            color = "`9"
        elseif result == 2 or result == 3 or result == 4 then
            color = "`4"
        end

        if result == 0 or result == 1 then
            autoWinText = "`2X4"
        elseif result == 2 then
            autoWinText = "`2AUTO"
        elseif result == 3 then
            autoWinText = "`4LOSE"
        end
    elseif state.lemeagus3 then
        mode = "LEME AGUS"
        result = lemeagusfunc(tonumber(num))
        if result == 0 or result == 1 or result == 7 or result == 8 or result == 9 then
            color = "`2"
        elseif result == 5 or result == 6 then
            color = "`9"
        elseif result == 2 or result == 3 or result == 4 then
            color = "`4"
        end

        if result == 0 or result == 1 then
            autoWinText = "`2X4"
        elseif result == 2 or result == 3 then
            autoWinText = "`2AUTO"
        elseif result == 4 then
            autoWinText = "`4LOSE"
        end
    end
    local gameText = "`9[`9" .. mode .. "`w: " .. color .. tostring(result) .. "`9]"
    if autoWinText ~= "" then gameText = gameText .. "`9[" .. autoWinText .. "`9]" end
    local hasMultiplier = (autoWinText ~= "" and not autoWinText:find("LOSE"))
    return gameText, hasMultiplier
end

local function ShowLogsMenu()
    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Proxy Activity Logs Menu|left|1436|
add_spacer|small|
add_textbox|`wSelect which activity logs you would like to view or manage:|left|
add_spacer|small|
add_button|checkSpinLogs|`2Roulette Spin Logs|noflags|0|0|
add_button|fakerplayer|`9Typer Spin Logs|noflags|0|0|
add_button|playertake|`cCollected Lock Logs|noflags|0|0|
add_button|playerdrop|`eDropped Lock Logs|noflags|0|0|
add_button|checkPullLogs|`4Pull Logs (HELL + Non-Proxy)|noflags|0|0|
add_spacer|small|
end_dialog|logsmenu|Close|
]])
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialog })
end

local function ShowPlayerFaker()
    local listStr = ""
    if #state.faker_dialog > 0 then
        for _, faker in ipairs(state.faker_dialog) do
            listStr = listStr .. "add_label_with_icon|small|" .. faker .. "|left|758|\n"
        end
    else
        listStr = "add_textbox|`7No typer / fake spins recorded right now.|left|\n"
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Typer / Fake Spin Logs|left|758|
add_spacer|small|
]] .. listStr .. [[
add_spacer|small|
add_button|resetFakerLogs|`4Reset Typer Logs|noflags|0|0|
add_button|backToLogsMenu|`bBack to Logs Menu|noflags|0|0|
end_dialog|fakerLogs|Close|
]])
    SendVariantList({ [0] = 'OnDialogRequest', [1] = dialog })
end

local function ShowCollect()
    local listStr = ""
    if #state.kolek_dialog > 0 then
        for _, kolek in ipairs(state.kolek_dialog) do
            listStr = listStr .. "add_label_with_icon|small|" .. kolek .. "|left|1436|\n"
        end
    else
        listStr = "add_textbox|`7No collected lock logs recorded yet.|left|\n"
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Collected Lock Logs|left|1436|
add_spacer|small|
]] .. listStr .. [[
add_spacer|small|
add_button|resetCLogs|`4Reset Collected Logs|noflags|0|0|
add_button|backToLogsMenu|`bBack to Logs Menu|noflags|0|0|
end_dialog|collectLogs|Close|
]])
    SendVariantList({ [0] = 'OnDialogRequest', [1] = dialog })
end

local function ShowDropping()
    local listStr = ""
    if #state.derop_dialog > 0 then
        for _, derop in ipairs(state.derop_dialog) do
            listStr = listStr .. "add_label_with_icon|small|" .. derop .. "|left|1436|\n"
        end
    else
        listStr = "add_textbox|`7No dropped lock logs recorded yet.|left|\n"
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Dropped Lock Logs|left|1436|
add_spacer|small|
]] .. listStr .. [[
add_spacer|small|
add_button|resetDLogs|`4Reset Dropped Logs|noflags|0|0|
add_button|backToLogsMenu|`bBack to Logs Menu|noflags|0|0|
end_dialog|dropLogs|Close|
]])
    SendVariantList({ [0] = 'OnDialogRequest', [1] = dialog })
end

local function ShowPlayerSpins()
    local listStr = ""
    if #state.spins_dialog > 0 then
        for _, spin in ipairs(state.spins_dialog) do
            listStr = listStr .. "add_label_with_icon|small|" .. spin .. "|left|758|\n"
        end
    else
        listStr = "add_textbox|`7No roulette spins recorded yet.|left|\n"
    end

    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4Roulette Spin Logs|left|758|
add_spacer|small|
]] .. listStr .. [[
add_spacer|small|
add_button|resetSpinLogs|`4Reset Spin Logs|noflags|0|0|
add_button|backToLogsMenu|`bBack to Logs Menu|noflags|0|0|
end_dialog|spinLogs|Close|
]])
    SendVariantList({ [0] = 'OnDialogRequest', [1] = dialog })
end

local function ShowPullLogs()
    local listStr = ""
    if #state.pull_dialog > 0 then
        for _, pull in ipairs(state.pull_dialog) do
            listStr = listStr .. "add_label_with_icon|small|" .. pull .. "|left|758|\n"
        end
    else
        listStr = "add_textbox|`7No pull events recorded yet.|left|\n"
    end
    local dialog = wrapRed([[
add_quick_exit|
add_label_with_icon|big|`4System Pull Logs|left|1436|
add_spacer|small|
add_textbox|`wRecorded player pull events from system console in real-time:|left|
add_spacer|small|
]] .. listStr .. [[
add_spacer|small|
add_button|resetPullLogs|`4Reset Pull Logs|noflags|0|0|
add_button|backToLogsMenu|`bBack to Logs Menu|noflags|0|0|
end_dialog|pullLogs|Close|
]])
    SendVariantList({ [0] = 'OnDialogRequest', [1] = dialog })
end

local function ShowCalculator()
    local payload = [[set_default_color|`w
add_label_with_icon|big|Calculator|left|10568|
add_spacer|small|
add_text_input|num_1|1st Number: |]] .. state.calc_Num_1 .. [[|9|
add_text_input|num_2|2nd Number: |]] .. state.calc_Num_2 .. [[|9|
add_spacer|small|
add_button|calc_add|`^Add (`b+``)|noflags|0|0|
add_button|calc_substract|`^Substract (`b-``)|noflags|0|0|
add_button|calc_multiply|`^Multiply (`b*``)|noflags|0|0|
add_button|calc_divide|`^Divide (`b/``)|noflags|0|0|
add_quick_exit|
end_dialog|calculator|`4Exit``|`2Calculate``|
]]
    SendVariantList({ [0] = 'OnDialogRequest', [1] = DialogTheme.wrap(payload) })
end

--#endregion
--#endregion
--#region 10. CHAT COMMANDS & BUTTON HANDLERS
-- ============================================================================
-- 10. CHAT COMMANDS & CONTROLLERS ============================================
-- ============================================================================
--#region 10A. Chat Commands (Core, Casino, Drops, Locks)
chatCommands.g = function()
    SendPacket(2, "action|input\n|text|/ghost")
    return true
end
chatCommands.rl = function() relog() return true end
chatCommands.re = function()
    local var = {}
    var[0] = "OnReconnect"
    SendVariantList(var)
    TextOverlay("`9Reconnecting to server...`0")
    return true
end
chatCommands.res = function()
    SendPacket(2, "action|respawn")
    if has_valid_chat_text(state.respawn_msg) then
        RunDelayed(60, function()
            SendPacket(2, "action|input\n|text|" .. tostring(state.respawn_msg))
        end)
    end
    return true
end
chatCommands.emote = function()
    state.wm_emote_enabled = not state.wm_emote_enabled
    local status = state.wm_emote_enabled and "`2Enabled" or "`4Disabled"
    local modeTxt = (state.wm_emote_mode == "random") and "`eRandom`w" or "`9Fixed`w"
    TextOverlay("`w[`0Watermark Emote`w: " .. status .. "`w]")
    LogToConsole("`w[Watermark Emote] is now " .. status .. (state.wm_emote_enabled and (" (" .. modeTxt .. ")") or ""))
    save_config()
    return true
end
chatCommands.wmemote = chatCommands.emote
chatCommands.wrp = function()
    local isPullActive = (state.wrench_primary == "pull") or (state.pull == true)
    if isPullActive then
        state.wrench_primary = "off"
        state.pull = false; state.kick = false; state.ban = false
        TextOverlay("`w[`4Disable Wrench `2Pull `0Mode`w]")
    else
        state.wrench_primary = "pull"
        state.pull = true; state.kick = false; state.ban = false
        TextOverlay("`w[`0Enable Wrench `2Pull `0Mode`w]")
    end
    save_config()
    return true
end
chatCommands.wrk = function()
    local isKickActive = (state.wrench_primary == "kick") or (state.kick == true)
    if isKickActive then
        state.wrench_primary = "off"
        state.pull = false; state.kick = false; state.ban = false
        TextOverlay("`w[`4Disable Wrench `4Kick `0Mode`w]")
    else
        state.wrench_primary = "kick"
        state.kick = true; state.pull = false; state.ban = false
        TextOverlay("`w[`0Enable Wrench `4Kick `0Mode`w]")
    end
    save_config()
    return true
end
chatCommands.wrb = function()
    local isBanActive = (state.wrench_primary == "ban") or (state.ban == true)
    if isBanActive then
        state.wrench_primary = "off"
        state.pull = false; state.kick = false; state.ban = false
        TextOverlay("`w[`4Disable Wrench `4Ban `0Mode`w]")
    else
        state.wrench_primary = "ban"
        state.ban = true; state.pull = false; state.kick = false
        TextOverlay("`w[`0Enable Wrench `4Ban `0Mode`w]")
    end
    save_config()
    return true
end
chatCommands.wof = function()
    state.wrench_primary = "off"
    state.pull = false; state.kick = false; state.ban = false
    TextOverlay("`w[`4DISABLED `wWRENCH `2MODE`w]")
    save_config()
    return true
end
chatCommands.woff = chatCommands.wof
chatCommands.am = function()
    state.buycemp = not state.buycemp
    local status = state.buycemp and "Enable" or "Disable"
    TextOverlay("`2" .. status .. " `9Buy `cChamp")
    save_config()
    return true
end
chatCommands.ab = function()
    state.buycemp2 = not state.buycemp2
    local status = state.buycemp2 and "Enable" or "Disable"
    TextOverlay("`2" .. status .. " `9Buy `cChamp Bgems")
    save_config()
    return true
end
chatCommands.buychamp = function()
    state.buychamp = not state.buychamp
    local status = state.buychamp and "Enable" or "Disable"
    TextOverlay("`2" .. status .. " `9Auto Buy `e100 Champ (20 BGL)")
    save_config()
    return true
end
chatCommands.cmp = function()
    state.consume_champ_hotkey = not state.consume_champ_hotkey
    local hkName = get_hotkey_name_by_vk(tonumber(state.hotkey_consume_champ) or 122)
    if state.consume_champ_hotkey then
        TextOverlay("`2Consume Champagne Hotkey ON `w[" .. hkName .. "]")
        LogToConsole("`2[Champ] `wConsume Champagne Hotkey `2ON `w(Tekan `e" .. hkName .. "`w untuk minum 1 Champagne)")
    else
        TextOverlay("`4Consume Champagne Hotkey OFF")
        LogToConsole("`4[Champ] `wConsume Champagne Hotkey `4OFF")
    end
    save_config()
    return true
end
chatCommands.cv = function()
    state.cbgl = not state.cbgl
    local status = state.cbgl and "Enabled" or "Disabled"
    TextOverlay("`2" .. status .. " `0Fast Change BGL")
    save_config()
    return true
end
chatCommands.cbgl = chatCommands.cv

-- ==========================================
-- BELI BGL VIA TELEPHONE (GEMS -> BGL, 22.000.000 Gems / BGL)
-- Desain gaya /cbgl: saat checkbox ON, klik/wrench telephone
-- -> LANGSUNG kirim 1 paket buttonClicked|bglconvert2 = beli 1 BGL
--   - Klik 2x -> beli 2x. Klik 3x -> beli 3x. Dan seterusnya.
--   - Checkbox OFF -> telephone normal, tidak ada yang diotomatisasi
-- ==========================================
local BGL_GEMS_PRICE = 22000000 -- 22 juta gems per BGL

chatCommands.buybgl = function()
    -- /buybgl : toggle mode beli BGL (sama seperti checkbox di UI)
    state.buybgl_gems = not state.buybgl_gems
    local status = state.buybgl_gems and "`2Enabled" or "`4Disabled"
    LogToConsole("`4[TeamHELL Proxy]: `wBeli BGL via Gems is now " .. status)
    save_config()
    return true
end

chatCommands.abgl = chatCommands.buybgl

-- ==========================================
-- BELI DL VIA TELEPHONE (GEMS -> DL, 220.000 Gems / DL)
-- Desain gaya /cbgl: saat checkbox ON, klik/wrench telephone
-- -> LANGSUNG kirim 1 paket buttonClicked|dlconvert = beli 1 DL
-- ==========================================
chatCommands.buydl = function()
    -- /buydl : toggle mode beli DL (sama seperti checkbox di UI)
    state.buydl_gems = not state.buydl_gems
    local status = state.buydl_gems and "`2Enabled" or "`4Disabled"
    LogToConsole("`4[TeamHELL Proxy]: `wBeli DL via Gems is now " .. status)
    save_config()
    return true
end

chatCommands.adl = chatCommands.buydl

chatCommands.sspin = function()
    state.shortspin = not state.shortspin
    local status = state.shortspin and "Enabled" or "Disabled"
    TextOverlay("`w[`0" .. status .. " `2Short Spin Mode`w]")
    save_config()
    return true
end
chatCommands.smodal = function()
    state.showmodal = not state.showmodal
    local status = state.showmodal and "Enabled" or "Disabled"
    TextOverlay("`w[`0" .. status .. " `2Show Modal Mode`w]")
    save_config()
    return true
end
chatCommands.cpull = function()
    state.wrench_touch_pull = not state.wrench_touch_pull
    local status = state.wrench_touch_pull and "Enabled" or "Disabled"
    TextOverlay("`w[`0" .. status .. " `2Wrench Touch Pull`w]")
    save_config()
    return true
end

chatCommands.setwm = function(str, args)
    if not args or args:match("^%s*$") then
        ShowWatermarkDialog()
        return true
    end

    local argList = {}
    for w in args:gmatch("%S+") do
        table.insert(argList, w)
    end

    if argList[1] == "reset" or argList[1] == "default" then
        state.watermark_name = "HELL"
        state.watermark_color = "4"
        state.watermark = true
        save_config()
        TextOverlay("`9Watermark restored to default (`b[`4@HELL`b]`)")
        return true
    end

    local wmName = argList[1]
    local wmColor = argList[2]
    if wmName and wmName ~= "" then
        state.watermark_name = wmName
    end
    if wmColor and wmColor ~= "" then
        state.watermark_color = resolveColorCode(wmColor)
    end
    save_config()
    local color = resolveColorCode(state.watermark_color or "4")
    TextOverlay("`9Watermark set to: `b[`" .. color .. "@" .. (state.watermark_name or "HELL") .. "`b]")
    return true
end

chatCommands.wm = function()
    state.watermark = not state.watermark
    local status = state.watermark and "`2ON" or "`4OFF"
    TextOverlay("`w[Chat Watermark] `wis now " .. status)
    save_config()
    return true
end
chatCommands.watermark = chatCommands.wm

chatCommands.color = function(str, args)
    args = args and args:gsub("^%s+", ""):gsub("%s+$", "") or ""
    if args == "" then
        state.enable_text_color = not state.enable_text_color
        local status = state.enable_text_color and "`2ON" or "`4OFF"
        local curMode = TextColorFX.normalizeMode(state.text_color_mode)
        local detail = (curMode == "single") and (TEXT_COLOR_NAMES[state.text_color_idx or 3] or "White") or TextColorFX.getModeLabel(curMode)
        TextOverlay("`w[Text Color] `wis now " .. status .. " `w(`9" .. detail .. "`w)")
        save_config()
        return true
    end
    local argLower = args:lower()
    -- /color mode <single|rainbow|smooth|custom> atau shortcut /color rainbow|smooth|custom
    local modeArg = argLower:match("^mode%s+(%S+)$")
    if not modeArg and (argLower == "single" or argLower == "rainbow" or argLower == "smooth" or argLower == "gradient" or argLower == "custom") then
        modeArg = argLower
    end
    if modeArg then
        if modeArg == "gradient" then modeArg = "smooth" end
        if modeArg == "single" or modeArg == "rainbow" or modeArg == "smooth" or modeArg == "custom" then
            state.enable_text_color = true
            state.text_color_mode = modeArg
            TextOverlay("`w[Text Color] Mode: `2" .. TextColorFX.getModeLabel(modeArg))
            save_config()
            return true
        end
        TextOverlay("`4[Text Color] Modes: single, rainbow, smooth, custom")
        return true
    end
    -- /color list <4,o,9,2>
    local listArg = args:match("^[Ll][Ii][Ss][Tt]%s+(.+)$")
    if listArg then
        local parsed = TextColorFX.parseList(listArg)
        if #parsed > 0 then
            state.text_color_custom = table.concat(parsed, ",")
            if UI then UI.TextColorCustomInput = state.text_color_custom end
            if TextColorFX.normalizeMode(state.text_color_mode) == "single" then
                state.text_color_mode = "smooth"
            end
            state.enable_text_color = true
            TextOverlay("`w[Text Color] Palette set: `2" .. state.text_color_custom)
            save_config()
        else
            TextOverlay("`4[Text Color] Invalid color list! Example: /color list 4,o,9,2")
        end
        return true
    end
    -- /color span <1-10>
    local spanArg = argLower:match("^span%s+(%d+)$")
    if spanArg then
        state.text_color_smooth_span = TextColorFX.clampInt(spanArg, 1, 10, 2)
        TextOverlay("`w[Text Color] Smooth Span: `2" .. state.text_color_smooth_span)
        save_config()
        return true
    end
    -- /color speed <1-10>
    local speedArg = argLower:match("^speed%s+(%d+)$")
    if speedArg then
        state.text_color_smooth_speed = TextColorFX.clampInt(speedArg, 1, 10, 1)
        TextOverlay("`w[Text Color] Smooth Speed: `2" .. state.text_color_smooth_speed)
        save_config()
        return true
    end
    if argLower == "random" or argLower == "rnd" then
        state.enable_text_color = true
        state.text_color_mode = "single"
        state.text_color_idx = 2
        TextOverlay("`w[Text Color] Set to: `2RANDOM")
        save_config()
        return true
    end
    local num = tonumber(args)
    if num and num >= 1 and num <= #TEXT_COLOR_NAMES then
        state.enable_text_color = true
        state.text_color_mode = "single"
        state.text_color_idx = num
        TextOverlay("`w[Text Color] Set to: `9" .. TEXT_COLOR_NAMES[num])
        save_config()
        return true
    end
    for idx, cName in ipairs(TEXT_COLOR_NAMES) do
        if cName:lower() == argLower then
            state.enable_text_color = true
            state.text_color_mode = "single"
            state.text_color_idx = idx
            TextOverlay("`w[Text Color] Set to: `9" .. cName)
            save_config()
            return true
        end
    end
    TextOverlay("`4[Text Color] Unknown option: " .. args)
    return true
end
chatCommands.textcolor = chatCommands.color
chatCommands.rcolor = function()
    state.enable_text_color = true
    state.text_color_mode = "single"
    state.text_color_idx = 2
    TextOverlay("`w[Text Color] Set to: `2RANDOM")
    save_config()
    return true
end

chatCommands.enctalk = function()
    state.encrypted_talk = not state.encrypted_talk
    local status = state.encrypted_talk and "`2ON" or "`4OFF"
    TextOverlay("`w[Encrypted Talk] `wis now " .. status)
    LogToConsole("`4[TeamHELL Proxy]: `wEncrypted Talk is now " .. status)
    save_config()
    return true
end
chatCommands.enc = chatCommands.enctalk

-- Language Switch Commands: /en & /id (only intercept when no args to avoid CPS command collision)
chatCommands.en = function(str, args)
    if args and args ~= "" then return false end
    I18N.setLang("en")
    return true
end
chatCommands.id = function(str, args)
    if args and args ~= "" then return false end
    I18N.setLang("id")
    return true
end

chatCommands.antiwrench = function()
    state.anti_wrench = not AntiWrench.isEnabled()
    local status = state.anti_wrench and "`2ON" or "`4OFF"
    TextOverlay("`w[Anti-Wrench Blocks] `wis now " .. status)
    save_config()
    return true
end

chatCommands.enckey = function(str, args)
    if not args or args:match("^%s*$") then
        local curKey = state.encrypted_talk_key or DEFAULT_ENC_KEY
        LogToConsole("`4[TeamHELL Proxy]: `wCurrent Secret Passkey: `2" .. curKey)
        TextOverlay("`wCurrent Key: `2" .. curKey)
        return true
    end
    local cleanKey = args:gsub("^%s+", ""):gsub("%s+$", "")
    if cleanKey == "reset" or cleanKey == "default" then
        state.encrypted_talk_key = DEFAULT_ENC_KEY
        TextOverlay("`2Secret Passkey reset to default!")
        LogToConsole("`4[TeamHELL Proxy]: `2Passkey reset to default.")
    else
        state.encrypted_talk_key = cleanKey
        TextOverlay("`2Secret Passkey set to: `9" .. cleanKey)
        LogToConsole("`4[TeamHELL Proxy]: `2Passkey updated to: `9" .. cleanKey)
    end
    save_config()
    return true
end

chatCommands.logs = function()
    ShowLogsMenu()
    return true
end
chatCommands.log = chatCommands.logs
chatCommands.ceklogs = chatCommands.logs

--#endregion
--#region 10B. SetDrop, Anti-Lag & Fast Drop Commands
-- ==========================================
-- SETDROP VIA DIALOG & COMMAND
-- ==========================================
chatCommands.setdrop = function(str, args)
    if not args or args:match("^%s*$") then
        ShowSetdropDialog()
        return true
    end

    local argList = {}
    for w in args:gmatch("%S+") do
        table.insert(argList, w)
    end

    if argList[1] == "reset" or argList[1] == "restore" then
        local target = cleanCmdInput(argList[2])
        if target == "" then
            local aliases = parseCustomDropAliases(state.custom_drop_aliases)
            for a, t in pairs(aliases) do
                chatCommands[a] = nil
                if original_commands[t] then
                    chatCommands[t] = original_commands[t]
                end
                if state.disabled_commands then
                    state.disabled_commands[t] = nil
                end
            end
            state.custom_drop_aliases = ""
            state.disabled_commands = {}
            save_config()
            TextOverlay("`2All drop aliases reset to default.")
            return true
        else
            local removed = removeAliasPointingTo(target)
            if state.disabled_commands then state.disabled_commands[target] = nil end
            if original_commands[target] then chatCommands[target] = original_commands[target] end
            save_config()
            TextOverlay("`2Restored /" .. target)
            return true
        end
    end

    local alias = cleanCmdInput(argList[1])
    local target = cleanCmdInput(argList[2])
    local disable = (argList[3] == "1" or argList[3] == "true" or argList[3] == "disable")

    if alias == "" or target == "" then
        TextOverlay("`4Usage: /setdrop <alias> <target> [1/0] or /setdrop")
        return true
    end

    if alias == target then
        TextOverlay("`4Alias cannot be the same as target.")
        return true
    end

    if not (original_commands[target] or chatCommands[target]) then
        TextOverlay("`4Target /" .. target .. " does not exist.")
        return true
    end

    removeAliasPointingTo(target)
    if chatCommands[alias] then
        chatCommands[alias] = nil
    end

    local aliases = parseCustomDropAliases(state.custom_drop_aliases)
    aliases[alias] = target
    state.custom_drop_aliases = serializeCustomDropAliases(aliases)

    registerCommandAlias(alias, target)

    if not state.disabled_commands then state.disabled_commands = {} end
    if disable then
        chatCommands[target] = nil
        state.disabled_commands[target] = true
        TextOverlay("`wAlias `2/" .. alias .. "`w -> `2/" .. target .. "`w (original disabled)")
    else
        chatCommands[target] = original_commands[target]
        state.disabled_commands[target] = nil
        TextOverlay("`wAlias `2/" .. alias .. "`w -> `2/" .. target .. "`w (original kept)")
    end

    save_config()
    return true
end

chatCommands.saveconfig = function()
    local ok = save_config("force_manual")
    if save_logs then save_logs() end
    if ok then
        TextOverlay("`w[`2Configuration saved successfully`w]")
    else
        TextOverlay("`w[`4Failed to save configuration`w]")
    end
    return true
end

chatCommands.spam = function()
    ShowSpammerMenu()
    return true
end

chatCommands.spamt = function()
    if toggle_spammer then
        toggle_spammer()
    end
    return true
end

chatCommands.proxy = function()
    SendVariantList({ [0] = "OnDialogRequest", [1] = dialogs.cmd })
    return true
end

-- ==========================================
-- COMMAND: /dialog, /dialogcolor, /dcolor [color_name]
-- Without argument: opens dialog theme picker
-- Example: /dialog pastel_pink, /dialog random, /dialog default
-- ==========================================
chatCommands.dialogcolor = function(str, args)
    local arg = (args or ""):lower():match("^%s*(.-)%s*$")
    if arg == "" then
        DialogTheme.showPicker()
        return true
    end
    local resolved = (DialogTheme.alias and DialogTheme.alias[arg]) or arg
    if resolved == "default" or resolved == "reset" or resolved == "gt" then
        DialogTheme.apply("default", "Default GT Blue (Original)")
        return true
    elseif resolved == "random" then
        DialogTheme.apply("random", "Random - Cycle Every Dialog")
        return true
    elseif DialogTheme.valid and DialogTheme.valid[resolved] then
        local label = (DialogTheme.labels and DialogTheme.labels[resolved]) or resolved
        DialogTheme.apply(resolved, label)
    else
        ov("`4[Dialog Theme] Unknown color: `w" .. arg .. "`4. Type `2/dialog `4to open picker.")
    end
    return true
end
chatCommands.colordialog = chatCommands.dialogcolor
chatCommands.dcolor = chatCommands.dialogcolor
chatCommands.dialog = chatCommands.dialogcolor

chatCommands.ui = function()
    UI.ShowImGui = not UI.ShowImGui
    return true
end
chatCommands.gui = chatCommands.ui
chatCommands.imgui = chatCommands.ui
chatCommands.menu = chatCommands.ui

chatCommands.skins = function()
    smenu()
    return true
end

chatCommands.saveset = function(str, args)
    local raw = tostring(args or str or "")
    local slot = tonumber(raw:match("(%d+)"))
    if slot and slot >= 1 and slot <= 5 then
        ClothesManager.saveSet(slot)
    else
        ClothesManager.showDialog()
    end
    return true
end

chatCommands.set = function(str, args)
    local raw = tostring(args or str or "")
    local slot = tonumber(raw:match("(%d+)"))
    if slot and slot >= 1 and slot <= 5 then
        ClothesManager.wearSet(slot)
    else
        ClothesManager.showDialog()
    end
    return true
end
chatCommands.set1 = function() ClothesManager.wearSet(1) return true end
chatCommands.set2 = function() ClothesManager.wearSet(2) return true end
chatCommands.set3 = function() ClothesManager.wearSet(3) return true end
chatCommands.set4 = function() ClothesManager.wearSet(4) return true end
chatCommands.set5 = function() ClothesManager.wearSet(5) return true end
chatCommands.c1 = chatCommands.set1
chatCommands.c2 = chatCommands.set2
chatCommands.c3 = chatCommands.set3
chatCommands.c4 = chatCommands.set4
chatCommands.c5 = chatCommands.set5
chatCommands.clothes = chatCommands.set
chatCommands.wardrobe = chatCommands.set

chatCommands.resetset = function(str, args)
    local raw = tostring(args or str or "")
    local slot = tonumber(raw:match("(%d+)"))
    if slot and slot >= 1 and slot <= 5 then
        ClothesManager.resetSet(slot)
    else
        ClothesManager.showDialog()
    end
    return true
end

chatCommands.setdelay = function(str, args)
    local raw = tostring(args or str or "")
    local num = tonumber(raw:match("(%d+)"))
    if not num then
        TextOverlay("`w[Clothes Delay] Current: `2" .. ClothesManager.getDelay() .. " ms `7(Usage: /setdelay <70-2000>)")
        return true
    end
    local applied = ClothesManager.setDelay(num, false)
    if applied then
        TextOverlay("`w[Clothes Delay] Set to `2" .. applied .. " ms")
        LogToConsole("`c[Clothes]: `wEquip delay set to `2" .. applied .. " ms`w (min 70 ms).")
    end
    return true
end

chatCommands.unequip = function()
    ClothesManager.unequipAll()
    return true
end
chatCommands.unequipall = chatCommands.unequip

chatCommands.skin = function(str, args)
    local arg = args:lower()
    if arg == "white" then return applySkin(255,255,255,"White")
    elseif arg == "black" then return applySkin(0,0,0,"Black")
    elseif arg == "red" then return applySkin(255,50,80,"Red",50)
    elseif arg == "green" then return applySkin(0,255,0,"Green")
    elseif arg == "blue" then return applySkin(0,0,255,"Blue")
    elseif arg == "yellow" then return applySkin(255,255,0,"Yellow")
    elseif arg == "pink" then return applySkin(255,193,203,"Pink")
    elseif arg == "purple" then return applySkin(128,0,128,"Purple")
    elseif arg == "blink" then
        state.skin_blink = not (state.skin_blink or UI.BlinkSkin)
        UI.BlinkSkin = state.skin_blink
        if state.skin_blink then
            state.skin_rainbow = false
            UI.RainbowSkin = false
        end
        local status = state.skin_blink and "Enabled" or "Disabled"
        TextOverlay("`2" .. status .. " `0Skin Blink")
        return true
    elseif arg == "rainbow" or arg == "rb" then
        if SkinFX.IsRunning() then
            SkinFX.Stop()
        else
            SkinFX.Start()
        end
        return true
    elseif arg == "fade" then
        SkinFX.Mode = "fade"
        if SkinFX.IsRunning() then
            TextOverlay("`2RGB Mode: `wFade (HELL palette)")
        else
            SkinFX.Start()
        end
        return true
    elseif arg == "pulse" then
        SkinFX.Mode = "pulse"
        if SkinFX.IsRunning() then
            TextOverlay("`2RGB Mode: `wPulse")
        else
            SkinFX.Start()
        end
        return true
    elseif arg == "strobe" then
        SkinFX.Mode = "strobe"
        if SkinFX.IsRunning() then
            TextOverlay("`2RGB Mode: `wStrobe")
        else
            SkinFX.Start()
        end
        return true
    elseif arg == "gradient" or arg == "grad" or arg == "grad2" then
        SkinFX.Mode = "gradient"
        if SkinFX.IsRunning() then
            TextOverlay("`2RGB Mode: `wGradient (2 colors)")
        else
            SkinFX.Start()
        end
        return true
    elseif arg == "off" or arg == "stop" then
        SkinFX.Stop()
        return true
    end
    local delayArg = args:match("^delay%s+(%d+)$")
    if delayArg then
        SkinFX.Delay = math.max(10, math.min(1000, tonumber(delayArg) or 100))
        TextOverlay("`2RGB Delay: `w" .. SkinFX.Delay .. "ms")
        return true
    end
    local r,g,b = args:match("(%d+),(%d+),(%d+)")
    if r and g and b then return applySkin(tonumber(r),tonumber(g),tonumber(b),"Custom") end
    TextOverlay("`4Usage: /skin white|black|red|green|blue|yellow|pink|purple|blink|rainbow|fade|pulse|strobe|gradient|off|delay <ms>|R,G,B")
    return true
end

local function notify_game_mode(name, isOn)
    local status = isOn and "`2ON" or "`4OFF"
    local _lp = GetSafeLocal and GetSafeLocal() or (GetLocal and GetLocal())
    local _nid = _lp and (tonumber(_lp.netID) or tonumber(_lp.netid)) or 0
    if _nid and _nid > 0 then
        pcall(SendVariantList, { [0] = "OnTalkBubble", [1] = _nid, [2] = "`c" .. name .. " `wMode " .. status, [3] = 0, [4] = 0 })
    end
    SendVariantList({ [0] = "OnConsoleMessage", [1] = "`c" .. name .. " `wMode " .. status })
end

chatCommands.allgames = function()
    state.allgames = not state.allgames
    state.reme = false; state.qeme = false; state.leme = false; state.sleme = false; state.lewa6 = false; state.lewa7 = false; state.lemeagus = false; state.lemeagus3 = false
    notify_game_mode("All Games", state.allgames)
    save_config()
    return true
end
chatCommands.all = chatCommands.allgames
chatCommands.allmodes = chatCommands.allgames

chatCommands.reme = function()
    state.reme = not state.reme
    state.allgames = false; state.qeme = false; state.leme = false; state.sleme = false; state.lewa6 = false; state.lewa7 = false; state.lemeagus = false; state.lemeagus3 = false
    notify_game_mode("Reme", state.reme)
    save_config()
    return true
end

chatCommands.qeme = function()
    state.qeme = not state.qeme
    state.allgames = false; state.reme = false; state.leme = false; state.sleme = false; state.lewa6 = false; state.lewa7 = false; state.lemeagus = false; state.lemeagus3 = false
    notify_game_mode("Qeme", state.qeme)
    save_config()
    return true
end

chatCommands.leme = function()
    state.leme = not state.leme
    state.allgames = false; state.reme = false; state.qeme = false; state.sleme = false; state.lewa6 = false; state.lewa7 = false; state.lemeagus = false; state.lemeagus3 = false
    notify_game_mode("Leme", state.leme)
    save_config()
    return true
end

chatCommands.sleme = function()
    state.sleme = not state.sleme
    state.allgames = false; state.reme = false; state.qeme = false; state.leme = false; state.lewa6 = false; state.lewa7 = false; state.lemeagus = false; state.lemeagus3 = false
    notify_game_mode("Sleme", state.sleme)
    save_config()
    return true
end

chatCommands.lewa6 = function()
    state.lewa6 = not state.lewa6
    state.allgames = false; state.reme = false; state.qeme = false; state.leme = false; state.sleme = false; state.lewa7 = false; state.lemeagus = false; state.lemeagus3 = false
    notify_game_mode("Lewa X6", state.lewa6)
    save_config()
    return true
end

chatCommands.lewa7 = function()
    state.lewa7 = not state.lewa7
    state.allgames = false; state.reme = false; state.qeme = false; state.leme = false; state.sleme = false; state.lewa6 = false; state.lemeagus = false; state.lemeagus3 = false
    notify_game_mode("Lewa X7", state.lewa7)
    save_config()
    return true
end

chatCommands.lemeagus = function()
    state.lemeagus = not state.lemeagus
    state.allgames = false; state.reme = false; state.qeme = false; state.leme = false; state.sleme = false; state.lewa6 = false; state.lewa7 = false; state.lemeagus3 = false
    notify_game_mode("Leme Agus", state.lemeagus)
    save_config()
    return true
end
chatCommands.agus = chatCommands.lemeagus

chatCommands.lemeagus3 = function()
    state.lemeagus3 = not state.lemeagus3
    state.allgames = false; state.reme = false; state.qeme = false; state.leme = false; state.sleme = false; state.lewa6 = false; state.lewa7 = false; state.lemeagus = false
    notify_game_mode("Leme Agus 3", state.lemeagus3)
    save_config()
    return true
end
chatCommands.agus3 = chatCommands.lemeagus3

chatCommands.tpd = function()
    state.tpdisplay = not state.tpdisplay
    local status = state.tpdisplay and "Enabled" or "Disabled"
    TextOverlay("`w[`0" .. status .. " `2Teleport Display Mode`w]")
    save_config()
    return true
end

chatCommands.ping = function()
    local ping = get_current_ping()
    local pingColor = (ping <= 60 and "`2") or (ping <= 120 and "`9") or "`4"
    TextOverlay("`w[Ping] Current latency: " .. pingColor .. ping .. "ms")
    return true
end

chatCommands.pingname = function()
    state.show_ping_name = not state.show_ping_name
    local status = state.show_ping_name and "`2Enabled" or "`4Disabled"
    TextOverlay("`w[Ping Name] Display is now " .. status)
    if is_name_display_active() then
        start_ping_name_thread()
    end
    trigger_name_update()
    save_config()
    return true
end
chatCommands.showping = chatCommands.pingname

chatCommands.spinname = function()
    state.show_spin_name = not state.show_spin_name
    local status = state.show_spin_name and "`2Enabled" or "`4Disabled"
    TextOverlay("`w[Spin Name] Display is now " .. status)
    if is_name_display_active() then
        start_ping_name_thread()
    end
    trigger_name_update()
    save_config()
    return true
end
chatCommands.lastspin = chatCommands.spinname

chatCommands.resetspin = function()
    state.last_spin_num = nil
    state.last_spin_color = nil
    trigger_name_update()
    TextOverlay("`w[Spin Name] `4Reset!")
    return true
end

chatCommands.titles = function()
    fetch_player_titles()
    return true
end
chatCommands.scantitles = chatCommands.titles
chatCommands.savetitles = function()
    save_player_titles()
    return true
end
chatCommands.shadowfarm = function()
    trigger_shadow_farm()
    return true
end
chatCommands.sf = chatCommands.shadowfarm

chatCommands.modfly = function()
    local curMf = UI.GetBothaxModfly()
    local target = not curMf
    UI.SetBothaxModfly(target)
    if UI.SaveConfig then UI.SaveConfig(true) else save_config() end
    TextOverlay("`w[Modfly] " .. (target and "`2Enabled" or "`4Disabled"))
    return true
end
chatCommands.fly = chatCommands.modfly

chatCommands.sdb = function()
    state.sdbb = not state.sdbb
    local status = state.sdbb and "Enabled" or "Disabled"
    TextOverlay("`w[`0" .. status .. " `2Block SDB Mode`w]")
    save_config()
    return true
end

chatCommands.blue = function()
    SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
    TextOverlay("`wSuccessfully Convert `2Black `wTo `2Blue")
    return true
end

chatCommands.black = function()
    SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bgl")
    return true
end

-- ==========================================
-- BLOCK SPAMMER SLAVE
-- ==========================================
chatCommands.blockspam = function()
    state.blockspam = not state.blockspam
    local status = state.blockspam and "`2ON" or "`4OFF"
    TextOverlay("`w[Block Spammer Slave] `wis now " .. status)
    save_config()
    return true
end

chatCommands.autoradio = function()
    state.autoradio = not state.autoradio
    local status = state.autoradio and "`2ON" or "`4OFF"
    TextOverlay("`w[Auto Radio Off] `wis now " .. status)
    if state.autoradio then
        ensure_radio_disabled()
    end
    save_config()
    return true
end
chatCommands.rad = chatCommands.autoradio

chatCommands.blocksb = function()
    state.blocksb = not state.blocksb
    local status = state.blocksb and "`2ON" or "`4OFF"
    TextOverlay("`w[Block Super Broadcast] `wis now " .. status)
    save_config()
    return true
end
chatCommands.bsb = chatCommands.blocksb

-- ==========================================
-- ANTI-LAG
-- ==========================================
chatCommands.antilag = function(str, args)
    if args and args ~= "" then
        local lower = args:lower():gsub("%s+", "")
        if lower == "on" or lower == "1" or lower == "true" or lower == "enable" then
            state.antilag = true
        elseif lower == "off" or lower == "0" or lower == "false" or lower == "disable" then
            state.antilag = false
        else
            state.antilag = not state.antilag
        end
    else
        state.antilag = not state.antilag
    end

    apply_antilag(state.antilag)
    local status = state.antilag and "`2ON" or "`4OFF"
    TextOverlay("`w[Anti-Lag] `wis now " .. status)
    save_config()
    return true
end
chatCommands.al = chatCommands.antilag
chatCommands.lag = chatCommands.antilag

-- ==========================================
-- FAST DROP CHAT COMMANDS
-- ==========================================
chatCommands.fastdrop = function(str, args)
    if args and args ~= "" then
        local lower = args:lower():gsub("%s+", "")
        if lower == "click" or lower == "onclick" or lower == "touch" then
            state.fast_drop_on_click = not state.fast_drop_on_click
            save_config()
            return true
        elseif lower == "on" or lower == "1" or lower == "true" or lower == "enable" then
            state.fast_drop = true
        elseif lower == "off" or lower == "0" or lower == "false" or lower == "disable" then
            state.fast_drop = false
        else
            state.fast_drop = not state.fast_drop
        end
    else
        state.fast_drop = not state.fast_drop
    end
    save_config()
    return true
end
chatCommands.fd = chatCommands.fastdrop

chatCommands.fdclick = function()
    state.fast_drop_on_click = not state.fast_drop_on_click
    save_config()
    return true
end

local auto_radio_checking = false

local function ensure_radio_disabled()
    auto_radio_checking = true
    SendPacket(2, "action|input\n|text|/radio")
end



-- ==========================================
-- CUSTOM PULL MESSAGE
-- ==========================================
chatCommands.customtext = function(str, args)
    if not args or args:match("^%s*$") then
        ShowCustomPullDialog()
        return true
    end

    local cleanArgs = args:gsub("^%s+", ""):gsub("%s+$", "")
    local lower = cleanArgs:lower()

    if lower == "off" or lower == "clear" or lower == "none" or lower == "disable" or lower == "0" or lower == '""' or lower == "''" then
        state.pull_msg = ""
        save_config()
        TextOverlay("`w[`2TextPull`w] `4Disabled `w/ Custom pull message cleared.")
        return true
    elseif lower == "reset" or lower == "default" then
        state.pull_msg = "`9GASS!! "
        save_config()
        TextOverlay("`w[`2TextPull`w] `9Restored to default: `2" .. state.pull_msg)
        return true
    else
        state.pull_msg = cleanArgs
        save_config()
        TextOverlay("`w[`2TextPull`w] `9Pull message set to: `2" .. cleanArgs)
        return true
    end
end
chatCommands.setpullmsg = chatCommands.customtext
chatCommands.textpull = chatCommands.customtext
chatCommands.pulltext = chatCommands.customtext
chatCommands.pullmsg = chatCommands.customtext

chatCommands.kicktext = function(str, args)
    if not args or args:match("^%s*$") then
        ShowCustomPullDialog()
        return true
    end

    local cleanArgs = args:gsub("^%s+", ""):gsub("%s+$", "")
    local lower = cleanArgs:lower()

    if lower == "off" or lower == "clear" or lower == "none" or lower == "disable" or lower == "0" or lower == '""' or lower == "''" then
        state.kick_msg = ""
        save_config()
        TextOverlay("`w[`4TextKick`w] `4Disabled `w/ Custom kick message cleared.")
        return true
    elseif lower == "reset" or lower == "default" then
        state.kick_msg = "`4KICKED!! "
        save_config()
        TextOverlay("`w[`4TextKick`w] `9Restored to default: `2" .. state.kick_msg)
        return true
    else
        state.kick_msg = cleanArgs
        save_config()
        TextOverlay("`w[`4TextKick`w] `9Kick message set to: `2" .. cleanArgs)
        return true
    end
end

-- ==========================================
-- CUSTOM RESPAWN MESSAGE (/customres)
-- ==========================================
chatCommands.customres = function()
    ShowCustomRespawnDialog()
    return true
end
chatCommands.textkick = chatCommands.kicktext
chatCommands.setkickmsg = chatCommands.kicktext
chatCommands.kickmsg = chatCommands.kicktext

-- ==========================================
-- Helper untuk auto combine locks
-- ==========================================
local function ensureBlueGemLock(required)
    if getItemCount(7188) >= required then return true end
    local attempts = 0
    while getItemCount(7188) < required and getItemCount(11550) > 0 and attempts < 20 do
        SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
        Sleep(60)
        attempts = attempts + 1
    end
    return getItemCount(7188) >= required
end

local function ensureBlackGemLock()
    if getItemCount(7188) < 100 then return false end
    local oldBlack = getItemCount(11550)
    local attempts = 0
    while getItemCount(7188) >= 100 and getItemCount(11550) == oldBlack and attempts < 20 do
        SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bgl")
        Sleep(60)
        attempts = attempts + 1
    end
    return getItemCount(11550) > oldBlack
end

find_nearest_telephone = function()
    local isLocalSuccess, localPlayer = pcall(GetLocal)
    if not isLocalSuccess or not localPlayer or not localPlayer.pos then return nil end
    local px = math.floor(localPlayer.pos.x / 32)
    local py = math.floor(localPlayer.pos.y / 32)
    local isTilesSuccess, worldTiles = pcall(GetTiles)
    if not isTilesSuccess or not worldTiles then return nil end
    local closestTile = nil
    local minDistance = 9999
    for _, tile in pairs(worldTiles) do
        if tile and (tile.fg == 3898) then
            local dist = math.abs(tile.x - px) + math.abs(tile.y - py)
            if dist < minDistance then
                minDistance = dist
                closestTile = tile
            end
        end
    end
    if closestTile and minDistance <= 5 then return closestTile end
    return nil
end

local function find_nearest_princess()
    if last_princess_x and last_princess_y then
        return { x = last_princess_x, y = last_princess_y }
    end
    local isLocalSuccess, localPlayer = pcall(GetLocal)
    if not isLocalSuccess or not localPlayer or not localPlayer.pos then return nil end
    local px = math.floor(localPlayer.pos.x / 32)
    local py = math.floor(localPlayer.pos.y / 32)
    local isTilesSuccess, worldTiles = pcall(GetTiles)
    if not isTilesSuccess or not worldTiles then return nil end
    local closestTile = nil
    local minDistance = 9999
    for _, tile in pairs(worldTiles) do
        if tile and (tile.fg == 16444 or tile.bg == 16444) then
            local dist = math.abs(tile.x - px) + math.abs(tile.y - py)
            if dist < minDistance then
                minDistance = dist
                closestTile = tile
            end
        end
    end
    if closestTile and minDistance <= 10 then return closestTile end
    return nil
end

local function auto_combine_locks()
    RunThread(function()
        Sleep(300)
        while getItemCount(242) >= 100 do
            wear(242)
            Sleep(200)
        end
        if state.auto_convert_dl_bgl then
            while getItemCount(1796) >= 100 do
                local tel = find_nearest_telephone()
                if tel then
                    suppress_telephone_dialog_until = os.clock() + 2.0
                    SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|53785|\nx|" .. tel.x .. "|\ny|" .. tel.y .. "|\nbuttonClicked|bglconvert")
                    TextOverlay("`2Auto Convert 100 DL to BGL")
                    Sleep(200)
                else
                    break
                end
            end
        end
        if state.auto_compress_bgl then
            while getItemCount(7188) >= 100 do
                ensureBlackGemLock()
                Sleep(200)
            end
        end
    end)
end

SmartConvert = SmartConvert or { running = false }

function SmartConvert.convertDLToBGL(isAuto)
    if getItemCount(1796) < 100 then
        if not isAuto then TextOverlay("`4[Convert] `wNeed at least 100 DL!") end
        return false
    end
    local tel = find_nearest_telephone()
    if not tel then
        if not isAuto then TextOverlay("`4[Convert] `wNo Telephone nearby!") end
        return false
    end
    suppress_telephone_dialog_until = os.clock() + 2.5
    SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|53785|\nx|" .. tel.x .. "|\ny|" .. tel.y .. "|\nbuttonClicked|bglconvert")
    TextOverlay("`2Converted 100 DL -> 1 BGL")
    return true
end

function SmartConvert.startThread()
    if SmartConvert.running then return end
    SmartConvert.running = true
    RunThread(function()
        while SmartConvert.running do
            if state.auto_compress_bgl and getItemCount(7188) >= 100 then
                suppress_infobox_dialog_until = os.clock() + 2.5
                SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bgl")
                TextOverlay("`2Auto Compressed 100 BGL -> 1 Black")
                Sleep(1000)
            end
            if state.auto_break_black then
                local thr = math.max(5, math.min(90, math.floor(tonumber(state.auto_break_threshold) or 20)))
                if getItemCount(7188) < thr and getItemCount(11550) > 0 then
                    suppress_infobox_dialog_until = os.clock() + 2.5
                    SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
                    TextOverlay("`2Auto Broke 1 Black -> 100 BGL")
                    Sleep(1000)
                end
            end
            if state.auto_convert_dl_bgl and getItemCount(1796) >= 100 then
                if SmartConvert.convertDLToBGL(true) then
                    Sleep(1000)
                else
                    Sleep(2500)
                end
            end
            Sleep(600)
        end
    end)
end

-- ============================================================================
-- ITEM DATABASE (CLIENT ID & CPS SERVER ID RESOLVER)
-- ============================================================================
ItemDB = ItemDB or {
    list = {},
    by_id = {},
    loaded = false,
    scanning = false,
    scan_progress = 0,
    total_items = 0,
    search = "",
    filter_mode = "all", -- "all" | "inv"
    page = 1,
    per_page = 50,
    filtered = {},
    dirty = true,
    base_input = nil,
}

function ItemDB.getCustomBase()
    local b = tonumber(state and state.itemdb_custom_base)
    if not b or b < 0 then return 16604 end
    return math.floor(b)
end

function ItemDB.setCustomBase(val)
    local b = tonumber(val)
    if not b or b < 0 then return false end
    state.itemdb_custom_base = math.floor(b)
    ItemDB.base_input = tostring(state.itemdb_custom_base)
    ItemDB.dirty = true
    if save_config then save_config() end
    return true
end

function ItemDB.calcServerID(clientID)
    local id = tonumber(clientID) or 0
    if id <= 0 then return 0 end
    local base = ItemDB.getCustomBase()
    if base > 0 and id >= base then
        return base - id
    end
    return id
end

function ItemDB.calcClientIDFromServerID(serverID)
    local sid = tonumber(serverID)
    if not sid then return nil end
    local base = ItemDB.getCustomBase()
    if sid <= 0 and base > 0 then
        return base - sid
    end
    return sid
end

function ItemDB.isCustom(clientID)
    local id = tonumber(clientID) or 0
    local base = ItemDB.getCustomBase()
    return base > 0 and id >= base
end

function ItemDB.getInventoryIdSet()
    local invSet = {}
    if type(GetInventory) ~= "function" then return invSet end
    local ok, raw = pcall(GetInventory)
    if not ok or type(raw) ~= "table" then return invSet end
    local items = type(raw.items) == "table" and raw.items or raw
    for _, it in pairs(items) do
        if type(it) == "table" then
            local id = tonumber(it.id or it.itemID or it.item_id)
            local amt = tonumber(it.amount or it.count or 0) or 0
            if id and id > 0 and amt > 0 then
                invSet[id] = amt
            end
        end
    end
    return invSet
end

function ItemDB.scanSync(maxId)
    if type(GetItemInfo) ~= "function" then
        ItemDB.scanning = false
        return 0
    end
    local limit = tonumber(maxId) or 35000
    local newList = {}
    local newById = {}
    local emptyStreak = 0
    for id = 1, limit do
        local ok, info = pcall(GetItemInfo, id)
        local rawName = (ok and type(info) == "table" and type(info.name) == "string") and info.name or ""
        if rawName ~= "" then
            local cleanName = rawName:gsub("`.", "")
            local entry = {
                id = id,
                name = cleanName,
                name_lower = cleanName:lower(),
            }
            newList[#newList + 1] = entry
            newById[id] = entry
            emptyStreak = 0
        else
            emptyStreak = emptyStreak + 1
            if id > 20000 and emptyStreak >= 300 then
                break
            end
        end
        if (id % 400) == 0 then
            ItemDB.scan_progress = id
            if type(Sleep) == "function" then
                pcall(Sleep, 1)
            end
        end
    end
    ItemDB.list = newList
    ItemDB.by_id = newById
    ItemDB.total_items = #newList
    ItemDB.loaded = true
    ItemDB.scanning = false
    ItemDB.scan_progress = 0
    ItemDB.dirty = true
    return #newList
end

function ItemDB.scanAsync(force, onDone)
    if ItemDB.scanning then return false end
    if ItemDB.loaded and not force then
        if type(onDone) == "function" then pcall(onDone, ItemDB.total_items) end
        return true
    end
    ItemDB.scanning = true
    ItemDB.scan_progress = 0
    local runner = function()
        local count = ItemDB.scanSync(35000)
        if type(onDone) == "function" then
            pcall(onDone, count)
        end
    end
    if type(RunThread) == "function" then
        RunThread(runner)
    else
        runner()
    end
    return true
end

function ItemDB.rebuildFiltered()
    local q = tostring(ItemDB.search or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
    local mode = ItemDB.filter_mode or "all"
    local base = ItemDB.getCustomBase()
    local invSet = (mode == "inv") and ItemDB.getInventoryIdSet() or nil
    local out = {}

    for i = 1, #ItemDB.list do
        local it = ItemDB.list[i]
        local id = it.id
        local sid = (base > 0 and id >= base) and (base - id) or id
        local passMode = true
        if mode == "inv" then
            passMode = (invSet and invSet[id] ~= nil)
        end

        if passMode then
            local passQuery = true
            if q ~= "" then
                passQuery = (it.name_lower:find(q, 1, true) ~= nil)
                    or (tostring(id):find(q, 1, true) ~= nil)
                    or (tostring(sid):find(q, 1, true) ~= nil)
            end
            if passQuery then
                out[#out + 1] = it
            end
        end
    end

    ItemDB.filtered = out
    local totalPages = math.max(1, math.ceil(#out / (ItemDB.per_page or 50)))
    if ItemDB.page < 1 then ItemDB.page = 1 end
    if ItemDB.page > totalPages then ItemDB.page = totalPages end
    ItemDB.dirty = false
    return out
end

function ItemDB.searchConsole(query)
    local q = tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if q == "" then
        UI.Show = true
        UI.CurrentTab = "ItemDB"
        if not ItemDB.loaded and not ItemDB.scanning then
            ItemDB.scanAsync(false)
        end
        TextOverlay("`2Opened Item DB")
        return true
    end

    local num = tonumber(q)
    if num and type(GetItemInfo) == "function" then
        local base = ItemDB.getCustomBase()
        local clientID = num
        if num <= 0 and base > 0 then
            clientID = base - num
        end
        local ok, info = pcall(GetItemInfo, clientID)
        if ok and type(info) == "table" and type(info.name) == "string" and info.name ~= "" then
            local cleanName = info.name:gsub("`.", "")
            local serverID = ItemDB.calcServerID(clientID)
            LogToConsole("`9[ItemDB] `w" .. cleanName .. " `7| `2Item ID: `w" .. tostring(clientID) .. " `7| `cItem Server: `w" .. tostring(serverID))
            return true
        end
    end

    local printMatches = function()
        local qLower = q:lower()
        local base = ItemDB.getCustomBase()
        local matches = {}
        for i = 1, #ItemDB.list do
            local it = ItemDB.list[i]
            local sid = (base > 0 and it.id >= base) and (base - it.id) or it.id
            if it.name_lower:find(qLower, 1, true) or tostring(it.id) == qLower or tostring(sid) == qLower then
                matches[#matches + 1] = { name = it.name, id = it.id, sid = sid }
                if #matches >= 15 then break end
            end
        end
        if #matches == 0 then
            LogToConsole("`9[ItemDB] `4Item tidak ditemukan: `w" .. q)
        else
            LogToConsole("`9[ItemDB] `wHasil untuk '`2" .. q .. "`w' (Base: `e" .. tostring(base) .. "`w):")
            for i = 1, #matches do
                local m = matches[i]
                LogToConsole("`7- `w" .. m.name .. " `7| `2ID: `w" .. tostring(m.id) .. " `7| `cServer: `w" .. tostring(m.sid))
            end
            if #matches >= 15 then
                LogToConsole("`7(Menampilkan 15 teratas — buka tab Item DB di ImGui untuk lihat semua)")
            end
        end
    end

    if ItemDB.loaded then
        printMatches()
    else
        LogToConsole("`9[ItemDB] `eScanning items.dat... tunggu sebentar.")
        ItemDB.scanAsync(false, function()
            printMatches()
        end)
    end
    return true
end

chatCommands.itemdb = function(str, args)
    return ItemDB.searchConsole(args)
end

local function handleDrop(itemID, name, countStr)
    local c = tonumber(countStr)
    if not c or c <= 0 then return true end

    if getItemCount(itemID) < c then
        local waitTime = 0
        while getItemCount(itemID) < c and waitTime < 500 do
            Sleep(25)
            waitTime = waitTime + 25
        end
    end

    if getItemCount(itemID) >= c then
        SendPacket(2, "action|dialog_return\ndialog_name|drop\nitem_drop|" .. itemID .. "|\nitem_count|" .. countStr)
        local worldName = GetSafeWorldName()
        local _ts = os.date("%H:%M:%S")
        local logMsg = "[`7" .. _ts .. "`w] [World: `2" .. worldName .. "`w] `4Dropped `#" .. countStr .. " " .. name
        table.insert(state.derop_dialog, logMsg)
        if #state.derop_dialog > 200 then table.remove(state.derop_dialog, 1) end
        if schedule_save_logs then schedule_save_logs() end
        if webhook.lock and webhook.lock ~= "" then
            local playerName = GetSafeLocalName()
            local formatted = formatLockAmount(c, itemID)
            local actionName = ""
            if itemID == 7188 then actionName = "Dropped " .. formatted
            elseif itemID == 11550 then actionName = "Dropped " .. formatted
            elseif itemID == 1796 then actionName = "Dropped " .. formatted
            elseif itemID == 242 then actionName = "Dropped " .. formatted
            else actionName = "Dropped " .. c .. " " .. name end
            Webhuk(webhook.lock, "Proxy Team HELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** " .. actionName .. "`w\n**World:** `9" .. worldName .. "`w\n**Time:** " .. os.date("%I:%M %p"))
        end
        return true
    else
        TextOverlay("`4[DROP] Failed: Not enough " .. name .. "!")
        return false
    end
end

local function execute_drop_world_lock(count)
    RunThread(function()
        local dl = math.floor(count / 100)
        local wl = count % 100
        local bgl = math.floor(dl / 100)
        dl = dl % 100
        if bgl > 0 and getItemCount(7188) < bgl then
            TextOverlay("`6Not enough BGL, crafting...`0")
            SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
            Sleep(60)
        end
        if bgl > 0 then
            if getItemCount(7188) >= bgl then
                handleDrop(7188, "`eBlue Gem Lock", tostring(bgl))
                Sleep(80)
            else
                TextOverlay("`4Not enough BGL to drop!`0")
                return
            end
        end
        if dl > 0 and getItemCount(1796) < dl then wear(7188) Sleep(60) end
        if dl > 0 then
            if getItemCount(1796) >= dl then
                handleDrop(1796, "`cDiamond Lock", tostring(dl))
                Sleep(80)
            else
                TextOverlay("`4Not enough DL to drop!`0")
                return
            end
        end
        if wl > 0 and getItemCount(242) < wl then
            wear(1796)
            local wait_time = 0
            while getItemCount(242) < wl and wait_time < 1000 do Sleep(25) wait_time = wait_time + 25 end
        end
        if wl > 0 then
            if getItemCount(242) >= wl then
                handleDrop(242, "`9World Lock", tostring(wl))
            else
                TextOverlay("`4Not enough WL to drop!`0")
                return
            end
        end
        local msg = "`2DROP `w: " .. format_locks_short(0, bgl, dl, wl)
        TextOverlay(msg)
    end)
end

-- SMART DROP: /dw (World Lock Drop)
chatCommands.dw = function(str, args)
    local count = tonumber(args:match("(%d+)"))
    if not count or count <= 0 then return true end
    local to1796 = math.floor(count / 100)
    local rem242 = count % 100
    RunThread(function()
        local current_wl = getItemCount(242)
        local dl_to_break = math.ceil(math.max(0, rem242 - current_wl) / 100)
        local current_dl = getItemCount(1796)
        local needed_dl = to1796 + dl_to_break

        if current_dl < needed_dl then
            local missing_dl = needed_dl - current_dl
            local bgl_to_break = math.ceil(missing_dl / 100)
            if getItemCount(7188) < bgl_to_break then
                local missing_bgl = bgl_to_break - getItemCount(7188)
                local black_needed = math.ceil(missing_bgl / 100)
                if getItemCount(11550) >= black_needed then
                    ensureBlueGemLock(bgl_to_break)
                end
            end
            for _ = 1, bgl_to_break do wear(7188) Sleep(40) end
            local wait_dl = 0
            while getItemCount(1796) < needed_dl and wait_dl < 1000 do
                Sleep(25)
                wait_dl = wait_dl + 25
            end
        end

        if getItemCount(1796) < needed_dl then
            TextOverlay("`4Not enough locks to drop!`0")
            return
        end

        if dl_to_break > 0 and getItemCount(242) < rem242 then
            for _ = 1, dl_to_break do wear(1796) Sleep(40) end
            local wait_wl = 0
            while getItemCount(242) < rem242 and wait_wl < 1000 do
                Sleep(25)
                wait_wl = wait_wl + 25
            end
        end

        if getItemCount(242) < rem242 then
            TextOverlay("`4Could not convert enough World Locks!`0")
            return
        end

        local droppedAny = false
        if to1796 > 0 then
            if handleDrop(1796, "`cDiamond Lock", tostring(to1796)) then droppedAny = true end
            Sleep(175)
        end
        if rem242 > 0 then
            if handleDrop(242, "`9World Lock", tostring(rem242)) then droppedAny = true end
            Sleep(80)
        end
        if droppedAny then
            local formatted = format_locks_short(0, 0, to1796, rem242)
            helpers.Say("`2DROP `w: " .. formatted)
        end
    end)
    return true
end

-- SMART DROP: /dd (Diamond Lock Drop)
chatCommands.dd = function(str, args)
    local count = tonumber(args:match("(%d+)"))
    if not count or count <= 0 then return true end
    local to7188 = math.floor(count / 100)
    local rem1796 = count % 100
    RunThread(function()
        local current_dl = getItemCount(1796)
        local bgl_to_break = math.ceil(math.max(0, rem1796 - current_dl) / 100)
        local needed_bgl = to7188 + bgl_to_break
        
        if getItemCount(7188) < needed_bgl then
            local missing_bgl = needed_bgl - getItemCount(7188)
            local black_needed = math.ceil(missing_bgl / 100)
            if getItemCount(11550) >= black_needed then
                ensureBlueGemLock(needed_bgl)
            end
        end

        if getItemCount(7188) < needed_bgl then
            TextOverlay("`4Not enough locks to drop!`0")
            return
        end

        if bgl_to_break > 0 and getItemCount(1796) < rem1796 then
            for _ = 1, bgl_to_break do
                wear(7188)
                Sleep(40)
            end
            local wait_time = 0
            while getItemCount(1796) < rem1796 and wait_time < 1000 do
                Sleep(25)
                wait_time = wait_time + 25
            end
        end

        if getItemCount(1796) < rem1796 then
            TextOverlay("`4Could not convert enough Diamond Locks!`0")
            return
        end

        local droppedAny = false
        if to7188 > 0 then
            if handleDrop(7188, "`eBlue Gem Lock", tostring(to7188)) then droppedAny = true end
            Sleep(175)
        end
        if rem1796 > 0 then
            if handleDrop(1796, "`cDiamond Lock", tostring(rem1796)) then droppedAny = true end
            Sleep(80)
        end
        if droppedAny then
            local formatted = format_locks_short(0, to7188, rem1796, 0)
            helpers.Say("`2DROP `w: " .. formatted)
        end
    end)
    return true
end

-- SMART DROP: /db (Blue Gem Lock Drop)
chatCommands.db = function(str, args)
    local count = tonumber(args:match("(%d+)"))
    if not count or count <= 0 then return true end
    local to11550 = math.floor(count / 100)
    local rem7188 = count % 100
    RunThread(function()
        local current_bgl = getItemCount(7188)
        if rem7188 > current_bgl then
            local missing = rem7188 - current_bgl
            local black_needed = math.ceil(missing / 100)
            if getItemCount(11550) >= (to11550 + black_needed) then
                ensureBlueGemLock(rem7188)
                Sleep(150)
            end
        end

        local droppedAny = false
        if to11550 > 0 then
            if handleDrop(11550, "`bBlack Gem Lock", tostring(to11550)) then droppedAny = true end
            Sleep(175)
        end
        if rem7188 > 0 then
            if getItemCount(7188) >= rem7188 then
                if handleDrop(7188, "`eBlue Gem Lock", tostring(rem7188)) then droppedAny = true end
            else
                TextOverlay("`4Not enough Blue Gem Locks to drop!")
            end
        end
        if droppedAny then
            local formatted = format_locks_short(to11550, rem7188, 0, 0)
            helpers.Say("`2DROP `w: " .. formatted)
        end
    end)
    return true
end

-- SMART DROP: /di (Black Gem Lock Drop)
chatCommands.di = function(str, args)
    local count = tonumber(args:match("(%d+)"))
    if not count or count <= 0 then return true end
    RunThread(function()
        if handleDrop(11550, "`bBlack Gem Lock", tostring(count)) then
            helpers.Say("`2DROP `w: " .. count .. " `bBLACK")
        end
    end)
    return true
end

chatCommands.daw = function()
    RunThread(function()
        local black = getItemCount(11550)
        local bgl = getItemCount(7188)
        local dl = getItemCount(1796)
        local wl = getItemCount(242)

        if black == 0 and bgl == 0 and dl == 0 and wl == 0 then
            TextOverlay("`4[DROP ALL] Tidak ada Lock di Backpack!")
            return
        end

        local droppedAny = false

        if black > 0 then
            if handleDrop(11550, "`bBlack Gem Lock", tostring(black)) then droppedAny = true end
            Sleep(80)
        end
        if bgl > 0 then
            if handleDrop(7188, "`eBlue Gem Lock", tostring(bgl)) then droppedAny = true end
            Sleep(80)
        end
        if dl > 0 then
            if handleDrop(1796, "`cDiamond Lock", tostring(dl)) then droppedAny = true end
            Sleep(80)
        end
        if wl > 0 then
            if handleDrop(242, "`9World Lock", tostring(wl)) then droppedAny = true end
            Sleep(80)
        end

        if droppedAny then
            local formatted = format_locks_short(black, bgl, dl, wl)
            helpers.Say("`2DROP ALL `w: " .. formatted)
        end
    end)
    return true
end
chatCommands.da = chatCommands.daw
chatCommands.dropall = chatCommands.daw

chatCommands.cb = function()
    wear(7188)
    helpers.Say("`4Break `eBGL `2to `cDL")
    return true
end

local function format_calc_number(amount)
    if not amount then return "0" end
    local is_negative = false
    if amount < 0 then
        is_negative = true
        amount = -amount
    end
    local int_part = math.floor(amount)
    local dec_part = amount - int_part
    local formatted = tostring(string.format("%.0f", int_part))
    local k
    while true do
        formatted, k = string.gsub(formatted, "^(-?%d+)(%d%d%d)", "%1.%2")
        if k == 0 then break end
    end
    if dec_part > 0.000001 then
        local dec_str = string.format("%.4f", dec_part):sub(3):gsub("0+$", "")
        if dec_str ~= "" then
            formatted = formatted .. "," .. dec_str
        end
    end
    if is_negative then
        formatted = "-" .. formatted
    end
    return formatted
end

local function handleCalculator(str, calcAction)
    local n1Str = str:match("num_1|([^|\n\r]*)") or ""
    local n2Str = str:match("num_2|([^|\n\r]*)") or ""
    state.calc_Num_1 = n1Str
    state.calc_Num_2 = n2Str
    local num1 = tonumber(n1Str)
    local num2 = tonumber(n2Str)
    if not num1 or not num2 then
        SendPacket(2, "action|input\ntext|`b[`cCalcu`b] `4Invalid numbers entered!")
        return true
    end
    local result = 0
    local opSymbol = "+"
    if calcAction == "add" then
        result = num1 + num2
        opSymbol = "+"
    elseif calcAction == "substract" or calcAction == "subtract" then
        result = num1 - num2
        opSymbol = "-"
    elseif calcAction == "multiply" then
        result = num1 * num2
        opSymbol = "x"
    elseif calcAction == "divide" then
        if num2 == 0 then
            SendPacket(2, "action|input\ntext|`b[`cCalcu`b] `4Can't divide by 0!")
            return true
        end
        result = num1 / num2
        opSymbol = "/"
    end
    local expr = n1Str .. " " .. opSymbol .. " " .. n2Str
    local out = string.format("`b[`cCalcu`b] :`9 %s `4= `2%s", expr, format_calc_number(result))
    SendPacket(2, "action|input\ntext|" .. out)
    LogToConsole(out)
    return true
end

chatCommands.calcu = function(str, args)
    args = args and args:gsub("^%s+", ""):gsub("%s+$", "") or ""
    if args == "" then ShowCalculator() return true end
    local n1, op, n2 = args:match("^([%-%d%.]+)%s*([%+%-%*/xX])%s*([%-%d%.]+)$")
    if not n1 then
        SendPacket(2, "action|input\ntext|`b[`cCalcu`b] `4Usage: /calcu 30 + 50")
        return true
    end
    local num1, num2 = tonumber(n1), tonumber(n2)
    if not num1 or not num2 then
        SendPacket(2, "action|input\ntext|`b[`cCalcu`b] `4Invalid numbers")
        return true
    end
    local result
    if op == "+" then result = num1 + num2
    elseif op == "-" then result = num1 - num2
    elseif op == "*" or op:lower() == "x" then result = num1 * num2
    elseif op == "/" then
        if num2 == 0 then
            SendPacket(2, "action|input\ntext|`b[`cCalcu`b] `4Can't divide by 0!")
            return true
        end
        result = num1 / num2
    else
        SendPacket(2, "action|input\ntext|`b[`cCalcu`b] `4Unknown operator")
        return true
    end
    local out = string.format("`b[`cCalcu`b] :`9 %s `4= `2%s", args, format_calc_number(result))
    SendPacket(2, "action|input\ntext|" .. out)
    LogToConsole(out)
    return true
end

chatCommands.wd = function(str, args)
    local trimmed = args and args:match("^%s*(.-)%s*$") or ""
    local count = tonumber(trimmed:match("(%d+)"))

    -- Jika tanpa argumen (/wd saja) atau /wd all
    if trimmed == "" or trimmed:lower():find("all") then
        local amt = tonumber(state.bank_bgl) or 0
        if amt > 0 then
            SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. amt .. "\n")
            state.bank_bgl = 0
            TextOverlay("`wWithdraw All `2" .. amt .. " `eBGL")
            RunThread(function()
                Sleep(500)
                sync_local_bank_balance(true)
            end)
        else
            -- Saldo di memori belum sinkron atau 0: Picu auto-sync dan queue withdraw seketika
            state.wd_all_pending = true
            state.wd_all_req_time = os.clock()
            TextOverlay("`e[Bank] `wSyncing balance & withdrawing all BGL...")
            sync_local_bank_balance(true)
            -- Safety timeout jika server tidak merespons dalam 1.2 detik
            RunThread(function()
                Sleep(1200)
                if state.wd_all_pending then
                    state.wd_all_pending = false
                    local curAmt = tonumber(state.bank_bgl) or 0
                    if curAmt > 0 then
                        SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. curAmt .. "\n")
                        state.bank_bgl = 0
                        TextOverlay("`wWithdraw All `2" .. curAmt .. " `eBGL")
                    else
                        TextOverlay("`4[Bank] `wSaldo bank kamu kosong (0 BGL)!")
                    end
                end
            end)
        end
        return true
    end

    if count and count > 0 then
        SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. count .. "\n")
        if state.bank_bgl and state.bank_bgl >= count then
            state.bank_bgl = state.bank_bgl - count
        end
        TextOverlay("`wWithdraw `2" .. count .. " `eBGL")
        RunThread(function()
            Sleep(500)
            sync_local_bank_balance(true)
        end)
    end
    return true
end

chatCommands.depo = function(str, args)
    local trimmed = args and args:match("^%s*(.-)%s*$") or ""
    local count = tonumber(trimmed:match("(%d+)"))

    -- Jika tanpa argumen (/dp atau /depo saja) atau /dp all
    if trimmed == "" or trimmed:lower():find("all") then
        local total_in_bp = (getItemCount(11550) * 100) + getItemCount(7188)
        if total_in_bp > 0 then
            SendPacket(2, "action|dialog_return\ndialog_name|bank_deposit\nbgl_count|" .. total_in_bp .. "\n")
            if state.bank_bgl then
                state.bank_bgl = state.bank_bgl + total_in_bp
            end
            TextOverlay("`wDeposit All `2" .. total_in_bp .. " `eBGL")
            RunThread(function()
                Sleep(500)
                sync_local_bank_balance(true)
            end)
        else
            TextOverlay("`4[Bank] `wTidak ada BGL / Black di backpack!")
        end
        return true
    end

    if count and count > 0 then
        local total_in_bp = (getItemCount(11550) * 100) + getItemCount(7188)
        if count > total_in_bp then
            TextOverlay("`4[Bank] `wBGL di tas tidak cukup! (Punya: `2" .. total_in_bp .. " `wBGL)")
            return true
        end
        SendPacket(2, "action|dialog_return\ndialog_name|bank_deposit\nbgl_count|" .. count .. "\n")
        if state.bank_bgl then
            state.bank_bgl = state.bank_bgl + count
        end
        TextOverlay("`wDeposit `2" .. count .. " `eBGL")
        RunThread(function()
            Sleep(500)
            sync_local_bank_balance(true)
        end)
    end
    return true
end
chatCommands.dp = chatCommands.depo

--#endregion
--#region 10C. Auto Pull & Pos 1-6 Commands
-- ==========================================
-- AUTO PULL & POS 1-6 COMMANDS
-- ==========================================
chatCommands.apt = function()
    if not is_developer() then return true end
    state.apt = not state.apt
    local status = state.apt and "`2ON" or "`4OFF"
    TextOverlay("`w[Auto Pull] `wis now " .. status)
    save_config()
    return true
end

chatCommands.setapt = function()
    if not is_developer() then return true end
    ShowAPTDialog()
    return true
end

chatCommands.blacklist = function()
    if not is_developer() then return true end
    ShowAPTBlacklistDialog()
    return true
end
chatCommands.bl = chatCommands.blacklist
chatCommands.aptbl = chatCommands.blacklist

for i = 1, 6 do
    chatCommands["pos" .. i] = function(str, args)
        if not is_developer() then return true end
        args = args and args:gsub("^%s+", ""):gsub("%s+$", "") or ""
        local argLower = args:lower()
        if argLower == "touch" or argLower == "tap" then
            state.apt_setting_slot = i
            TextOverlay("`w[`2APT Pos " .. i .. "`w] `9Touch any tile on screen to set Pos " .. i)
            return true
        elseif argLower == "reset" or argLower == "clear" then
            clear_apt_slot_pos(i)
            TextOverlay("`w[`4APT Pos " .. i .. "`w] Cleared!")
            return true
        end
        local x, y = args:match("(%d+)%s+(%d+)")
        if x and y then
            set_apt_slot_pos(i, tonumber(x), tonumber(y), GetSafeWorldName())
            TextOverlay("`w[`2APT Pos " .. i .. "`w] Set to: (" .. x .. ", " .. y .. ")")
            return true
        else
            local lp = GetSafeLocal()
            if lp and lp.pos and lp.pos.x and lp.pos.y then
                local myX = math.floor(lp.pos.x / 32)
                local myY = math.floor(lp.pos.y / 32)
                set_apt_slot_pos(i, myX, myY, GetSafeWorldName())
                TextOverlay("`w[`2APT Pos " .. i .. "`w] Set to your tile: (" .. myX .. ", " .. myY .. ")")
                return true
            end
        end
        TextOverlay("`4Usage: /pos" .. i .. " (or /pos" .. i .. " touch | /pos" .. i .. " <x> <y>)")
        return true
    end
end

chatCommands.resetpos = function(str, args)
    if not is_developer() then return true end
    args = args and args:gsub("^%s+", ""):gsub("%s+$", "") or ""
    local slot = tonumber(args:match("(%d+)"))
    if slot and slot >= 1 and slot <= 6 then
        clear_apt_slot_pos(slot)
        TextOverlay("`w[`4APT`w] Pos " .. slot .. " cleared!")
    else
        clear_all_apt_positions()
        TextOverlay("`w[`4APT`w] All 6 Positions have been reset!")
    end
    return true
end
chatCommands.clearpos = chatCommands.resetpos
chatCommands.posreset = chatCommands.resetpos

chatCommands.minmodal = function(str, args)
    if not is_developer() then return true end
    local val = tonumber(args:match("([%d%.]+)"))
    if val then
        state.apt_min_modal = math.max(0, val)
        save_config()
        local display = (state.apt_min_modal > 0) and (state.apt_min_modal .. " BGL") or "No Limit (Pull All)"
        TextOverlay("`w[Min Modal] Set to: `2" .. display)
    end
    return true
end
chatCommands.setminmodal = chatCommands.minmodal

-- ==========================================
-- SIMPAN FUNGSI ASLI
-- ==========================================
for cmd, func in pairs(chatCommands) do
    original_commands[cmd] = func
end

-- ==========================================
-- TERAPKAN ALIAS DAN DISABLED
-- ==========================================
applyCustomDropAliases()
applyDisabledCommands()

--#endregion
--#region 10D. Dialog & UI Button Handlers
-- ==========================================
-- BUTTON HANDLERS
-- ==========================================
buttonHandlers.wpull = chatCommands.wrp
buttonHandlers.wkick = chatCommands.wrk
buttonHandlers.wban = chatCommands.wrb
buttonHandlers.amer1 = chatCommands.am
buttonHandlers.amer2 = chatCommands.ab
buttonHandlers.cvdlkebgl = chatCommands.cv
buttonHandlers.skinmenu = function() smenu(); return true end
buttonHandlers.applys = function(str)
    local r,g,b = str:match("bgcolor|(%d+),(%d+),(%d+)")
    if r and g and b then
        state.rs = tonumber(r); state.gs = tonumber(g); state.bs = tonumber(b)
        return applySkin(state.rs, state.gs, state.bs, "Custom")
    end
    return false
end
buttonHandlers.wskin = function() return applySkin(255,255,255,"White") end
buttonHandlers.bskin = function() return applySkin(0,0,0,"Black") end
buttonHandlers.rskin = function() return applySkin(255,50,80,"Red",50) end
buttonHandlers.gskin = function() return applySkin(0,255,0,"Green") end
buttonHandlers.blueskin = function() return applySkin(0,0,255,"Blue") end
buttonHandlers.yskin = function() return applySkin(255,255,0,"Yellow") end
buttonHandlers.pskin = function() return applySkin(255,193,203,"Pink") end
buttonHandlers.uskin = function() return applySkin(128,0,128,"Purple") end
buttonHandlers.blinkskin = function()
    state.skin_blink = not (state.skin_blink or UI.BlinkSkin)
    UI.BlinkSkin = state.skin_blink
    if state.skin_blink then
        -- Blink & RGB saling eksklusif: matikan engine RGB dulu
        if SkinFX.IsRunning() then SkinFX.Stop({ silent = true, keepColor = true }) end
        state.skin_rainbow = false
        UI.RainbowSkin = false
    end
    local status = state.skin_blink and "Enabled" or "Disabled"
    TextOverlay("`2" .. status .. " `0Skin Blink")
    return true
end
buttonHandlers.rainbowskin = function()
    SkinFX.Toggle()
    return true
end
buttonHandlers.backmenu = function()
    SendVariantList({[0]="OnDialogRequest",[1]=dialogs.cmd})
    return true
end

-- ==========================================
-- BUTTON HANDLERS: Dialog Color Picker (dtheme_*)
-- ==========================================
function DialogTheme.apply(theme, label)
    local resolved = (DialogTheme.alias and DialogTheme.alias[theme]) or theme
    state.dialog_theme = resolved
    save_config()
    local displayLabel = label or (DialogTheme.labels and DialogTheme.labels[resolved]) or resolved
    ov("`w[`eDialog Theme`w] Saved: `2" .. displayLabel)
    DialogTheme.showPicker()
end
buttonHandlers.changedialogcolor     = function() DialogTheme.showPicker() return true end
buttonHandlers.btn_wear_set_1        = function() ClothesManager.wearSet(1) return true end
buttonHandlers.btn_wear_set_2        = function() ClothesManager.wearSet(2) return true end
buttonHandlers.btn_wear_set_3        = function() ClothesManager.wearSet(3) return true end
buttonHandlers.btn_wear_set_4        = function() ClothesManager.wearSet(4) return true end
buttonHandlers.btn_wear_set_5        = function() ClothesManager.wearSet(5) return true end
buttonHandlers.btn_save_set_1        = function() ClothesManager.saveSet(1); ClothesManager.showDialog(); return true end
buttonHandlers.btn_save_set_2        = function() ClothesManager.saveSet(2); ClothesManager.showDialog(); return true end
buttonHandlers.btn_save_set_3        = function() ClothesManager.saveSet(3); ClothesManager.showDialog(); return true end
buttonHandlers.btn_save_set_4        = function() ClothesManager.saveSet(4); ClothesManager.showDialog(); return true end
buttonHandlers.btn_save_set_5        = function() ClothesManager.saveSet(5); ClothesManager.showDialog(); return true end
buttonHandlers.btn_reset_set_1       = function() ClothesManager.resetSet(1); ClothesManager.showDialog(); return true end
buttonHandlers.btn_reset_set_2       = function() ClothesManager.resetSet(2); ClothesManager.showDialog(); return true end
buttonHandlers.btn_reset_set_3       = function() ClothesManager.resetSet(3); ClothesManager.showDialog(); return true end
buttonHandlers.btn_reset_set_4       = function() ClothesManager.resetSet(4); ClothesManager.showDialog(); return true end
buttonHandlers.btn_reset_set_5       = function() ClothesManager.resetSet(5); ClothesManager.showDialog(); return true end
buttonHandlers.btn_unequip_all_clothes = function() ClothesManager.unequipAll() return true end
buttonHandlers.dtheme_default        = function() DialogTheme.apply("default",        "Default GT Blue (Original)") return true end
buttonHandlers.dtheme_random         = function() DialogTheme.apply("random",         "Random - Cycle Every Dialog") return true end
buttonHandlers.dtheme_pinkpastel     = function() DialogTheme.apply("pinkpastel",     "Pastel Sakura Pink") return true end
buttonHandlers.dtheme_orangepastel   = function() DialogTheme.apply("orangepastel",   "Pastel Warm Peach") return true end
buttonHandlers.dtheme_yellowpastel   = function() DialogTheme.apply("yellowpastel",   "Pastel Butter Cream") return true end
buttonHandlers.dtheme_greenpastel    = function() DialogTheme.apply("greenpastel",    "Pastel Mint Green") return true end
buttonHandlers.dtheme_aquapastel     = function() DialogTheme.apply("aquapastel",     "Pastel Aqua Neon") return true end
buttonHandlers.dtheme_bluepastel     = function() DialogTheme.apply("bluepastel",     "Pastel Sky Blue") return true end
buttonHandlers.dtheme_purplepastel   = function() DialogTheme.apply("purplepastel",   "Pastel Royal Lavender") return true end
buttonHandlers.proxycmd = function()
    SendVariantList({[0]="OnDialogRequest",[1]=dialogs.cmd})
    return true
end
buttonHandlers.calcu = function()
    ShowCalculator()
    return true
end

-- Logs Button Handlers
buttonHandlers.checkSpinLogs = function()
    ShowPlayerSpins()
    return true
end
buttonHandlers.fakerplayer = function()
    ShowPlayerFaker()
    return true
end
buttonHandlers.playertake = function()
    ShowCollect()
    return true
end
buttonHandlers.playerdrop = function()
    ShowDropping()
    return true
end
buttonHandlers.backToLogsMenu = function()
    ShowLogsMenu()
    return true
end
buttonHandlers.resetSpinLogs = function()
    state.spins_dialog = {}
    if save_logs then save_logs() else save_config() end
    TextOverlay("`b[`4HELL`b] `2Spin logs have been reset.")
    ShowPlayerSpins()
    return true
end
buttonHandlers.resetFakerLogs = function()
    state.faker_dialog = {}
    if save_logs then save_logs() else save_config() end
    TextOverlay("`b[`4HELL`b] `2Typer logs have been reset.")
    ShowPlayerFaker()
    return true
end
buttonHandlers.resetCLogs = function()
    state.kolek_dialog = {}
    if save_logs then save_logs() else save_config() end
    TextOverlay("`b[`4HELL`b] `2Collected logs have been reset.")
    ShowCollect()
    return true
end
buttonHandlers.resetDLogs = function()
    state.derop_dialog = {}
    if save_logs then save_logs() else save_config() end
    TextOverlay("`b[`4HELL`b] `2Dropped logs have been reset.")
    ShowDropping()
    return true
end

buttonHandlers.checkPullLogs = function()
    ShowPullLogs()
    return true
end
buttonHandlers.resetPullLogs = function()
    state.pull_dialog = {}
    if save_logs then save_logs() else save_config() end
    TextOverlay("`b[`4HELL`b] `2Pull logs have been reset.")
    ShowPullLogs()
    return true
end

-- APT Button Handlers
buttonHandlers.btn_apt_save_all = function(str)
    local target = "\n" .. str
    state.apt = target:match("\napt_master_active|1") and true or false
    state.apt_toggle_mode = target:match("\napt_toggle_mode|1") and true or false
    state.apt_social_toggle = target:match("\napt_social_toggle|1") and true or false
    state.apt_hold_mode = target:match("\napt_hold_mode|1") and true or false
    local minValStr = target:match("\napt_min_modal_input|([^|\n\r]*)")
    if minValStr then
        local cleanVal = minValStr:match("([%d%.]+)")
        state.apt_min_modal = cleanVal and tonumber(cleanVal) or 0
    end
    save_config()
    TextOverlay("`2[APT] Settings saved successfully!")
    ShowAPTDialog()
    return true
end

for i = 1, 6 do
    buttonHandlers["btn_apt_mypos_" .. i] = function(str)
        local lp = GetSafeLocal()
        if lp and lp.pos and lp.pos.x and lp.pos.y then
            local myX = math.floor(lp.pos.x / 32)
            local myY = math.floor(lp.pos.y / 32)
            set_apt_slot_pos(i, myX, myY, GetSafeWorldName())
            TextOverlay("`2Pos " .. i .. " set to your position: (" .. myX .. ", " .. myY .. ")")
        end
        ShowAPTDialog()
        return true
    end

    buttonHandlers["btn_apt_touch_" .. i] = function(str)
        state.apt_setting_slot = i
        TextOverlay("`w[`2APT Pos " .. i .. "`w] `9Touch any tile on screen to set Pos " .. i)
        return true
    end

    buttonHandlers["btn_apt_clear_" .. i] = function(str)
        clear_apt_slot_pos(i)
        TextOverlay("`4Pos " .. i .. " cleared!")
        ShowAPTDialog()
        return true
    end
end

buttonHandlers.btn_apt_reset_all_positions = function(str)
    clear_all_apt_positions()
    TextOverlay("`4All 6 Positions have been reset!")
    ShowAPTDialog()
    return true
end

buttonHandlers.btn_apt_blacklist_menu = function(str)
    ShowAPTBlacklistDialog()
    return true
end

buttonHandlers.btn_apt_back_main = function(str)
    ShowAPTDialog()
    return true
end

buttonHandlers.btn_apt_save = function(str)
    if type(state.apt_blacklist) ~= "table" then state.apt_blacklist = {} end

    local checkedInWorld = {}
    local uncheckedInWorld = {}

    for uidStr, val in str:gmatch("apt_cb_(%d+)|(%d)") do
        local uid = tonumber(uidStr)
        if uid and uid > 0 then
            if val == "1" then
                checkedInWorld[uid] = true
            else
                uncheckedInWorld[uid] = true
            end
        end
    end

    -- 1. Remove unchecked UIDs from blacklist
    for uid, _ in pairs(uncheckedInWorld) do
        state.apt_blacklist[uid] = nil
        state.apt_blacklist[tostring(uid)] = nil
    end

    -- 2. Add checked UIDs to blacklist
    for uid, _ in pairs(checkedInWorld) do
        state.apt_blacklist[uid] = true
    end

    -- Clean any array-style entries matching unchecked UIDs
    local newClean = {}
    for k, v in pairs(state.apt_blacklist) do
        local numKey = tonumber(k)
        local numVal = tonumber(v)
        if numKey and v == true then
            if not uncheckedInWorld[numKey] then
                newClean[numKey] = true
            end
        elseif numVal and type(k) == "number" and (v ~= true and v ~= false) then
            if not uncheckedInWorld[numVal] then
                newClean[numVal] = true
            end
        end
    end
    state.apt_blacklist = newClean

    save_config()
    local total = #get_blacklisted_uids()
    TextOverlay("`2Blacklist saved! Total: `9" .. total .. " UIDs")
    ShowAPTBlacklistDialog()
    return true
end

buttonHandlers.btn_apt_select_all = function(str)
    if type(state.apt_blacklist) ~= "table" then state.apt_blacklist = {} end
    local playerList = GetPlayerList() or {}
    local lp = GetSafeLocal and GetSafeLocal() or (GetLocal and GetLocal())
    local lpUID = lp and tonumber(lp.userid or lp.userID or 0) or 0
    local addedCount = 0
    for _, player in pairs(playerList) do
        local uid = tonumber(player.userid or player.userID or 0)
        if uid and uid > 0 and uid ~= lpUID then
            if not state.apt_blacklist[uid] then
                state.apt_blacklist[uid] = true
                addedCount = addedCount + 1
            end
        end
    end
    save_config()
    local total = #get_blacklisted_uids()
    TextOverlay("`2Added " .. addedCount .. " online player(s)! Total: `9" .. total .. " UIDs")
    ShowAPTBlacklistDialog()
    return true
end

buttonHandlers.btn_apt_deselect_all = function(str)
    state.apt_blacklist = {}
    save_config()
    TextOverlay("`4All blacklist cleared!")
    ShowAPTBlacklistDialog()
    return true
end

buttonHandlers.btn_apt_add = function(str)
    local uid = tonumber(str:match("apt_uid_input|([^|\r\n]*)"))
    if uid and uid > 0 then
        if type(state.apt_blacklist) ~= "table" then state.apt_blacklist = {} end
        if not state.apt_blacklist[uid] then
            state.apt_blacklist[uid] = true
            save_config()
            TextOverlay("`2Added UID " .. uid .. " to blacklist.")
        else
            TextOverlay("`4UID " .. uid .. " is already blacklisted.")
        end
    else
        TextOverlay("`4Invalid UID.")
    end
    ShowAPTBlacklistDialog()
    return true
end

buttonHandlers.btn_apt_remove = function(str)
    local uid = tonumber(str:match("apt_uid_input|([^|\r\n]*)"))
    if uid and uid > 0 then
        if type(state.apt_blacklist) == "table" and (state.apt_blacklist[uid] or state.apt_blacklist[tostring(uid)]) then
            state.apt_blacklist[uid] = nil
            state.apt_blacklist[tostring(uid)] = nil
            save_config()
            TextOverlay("`9Removed UID " .. uid .. " from blacklist.")
        else
            TextOverlay("`4UID " .. uid .. " not found in blacklist.")
        end
    else
        TextOverlay("`4Invalid UID.")
    end
    ShowAPTBlacklistDialog()
    return true
end

-- Pull & Kick Message Button Handlers
buttonHandlers.btn_pullmsg_save = function(str)
    local pullMsg = str:match("pullmsg_input|([^|\r\n]*)") or ""
    local kickMsg = str:match("kickmsg_input|([^|\r\n]*)") or ""
    pullMsg = pullMsg:gsub("[\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    kickMsg = kickMsg:gsub("[\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")

    if not has_valid_chat_text(pullMsg) then
        pullMsg = ""
    end
    if not has_valid_chat_text(kickMsg) then
        kickMsg = ""
    end

    state.pull_msg = pullMsg
    state.kick_msg = kickMsg
    save_config()
    if pullMsg == "" and kickMsg == "" then
        TextOverlay("`9Wrench Messages cleared (Disabled)!")
    else
        TextOverlay("`9Wrench Messages updated successfully!")
    end
    ShowCustomPullDialog()
end

buttonHandlers.btn_pullmsg_clear = function(str)
    state.pull_msg = ""
    state.kick_msg = ""
    save_config()
    TextOverlay("`9Wrench Messages cleared (Disabled).")
    ShowCustomPullDialog()
end

buttonHandlers.btn_pullmsg_default = function(str)
    state.pull_msg = "`9GASS!! "
    state.kick_msg = "`4KICKED!! "
    save_config()
    TextOverlay("`9Wrench Messages restored to default.")
    ShowCustomPullDialog()
end

buttonHandlers.btn_resmsg_save = function(str)
    local resMsg = str:match("resmsg_input|([^|\r\n]*)") or ""
    resMsg = resMsg:gsub("[\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    state.respawn_msg = resMsg
    save_config()
    if resMsg == "" then
        TextOverlay("`9Respawn Message cleared (Disabled)!")
    else
        TextOverlay("`9Respawn Message updated: `2" .. resMsg)
    end
    ShowCustomRespawnDialog()
    return true
end

buttonHandlers.btn_resmsg_clear = function(str)
    state.respawn_msg = ""
    save_config()
    TextOverlay("`9Respawn Message cleared (Disabled).")
    ShowCustomRespawnDialog()
    return true
end

buttonHandlers.btn_resmsg_default = function(str)
    state.respawn_msg = "`4TIDAK `2MAIN `cDULU `9:v`4!!"
    save_config()
    TextOverlay("`9Respawn Message restored to default.")
    ShowCustomRespawnDialog()
    return true
end

-- Watermark Button Handlers
buttonHandlers.btn_wm_save = function(str)
    local name = str:match("wm_name_input|([^|\r\n]*)") or ""
    local color = str:match("wm_color_input|([^|\r\n]*)") or "4"
    name = name:gsub("[\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    color = color:gsub("[\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("^`+", "")

    if name == "" then name = "HELL" end
    local finalCol = resolveColorCode(color)

    state.watermark_name = name
    state.watermark_color = finalCol
    state.watermark = str:match("wm_active_chk|1") and true or false

    save_config()
    TextOverlay("`2Watermark updated: `" .. finalCol .. "[@" .. name .. "]")
    ShowWatermarkDialog()
    return true
end

buttonHandlers.btn_wm_default = function(str)
    state.watermark_name = "HELL"
    state.watermark_color = "4"
    state.watermark = true
    save_config()
    TextOverlay("`9Watermark restored to default (`4[@HELL]`)")
    ShowWatermarkDialog()
    return true
end

-- Watermark Emote Button Handlers
buttonHandlers.btn_open_wm_emote = function(str)
    ShowWatermarkEmoteDialog()
    return true
end

buttonHandlers.btn_open_fixed_emotes = function(str)
    ShowFixedEmotesDialog()
    return true
end

buttonHandlers.btn_back_to_wm = function(str)
    ShowWatermarkDialog()
    return true
end

buttonHandlers.btn_back_to_emote_menu = function(str)
    ShowWatermarkEmoteDialog()
    return true
end

buttonHandlers.btn_save_wm_emote = function(str)
    local target = "\n" .. str
    state.wm_emote_enabled = target:match("\nwm_emote_enable_chk|1") and true or false
    local isRandom = target:match("\nwm_emote_random_mode|1") and true or false
    local isFixed = target:match("\nwm_emote_fixed_mode|1") and true or false

    if isRandom and not isFixed then
        state.wm_emote_mode = "random"
    else
        state.wm_emote_mode = "fixed"
    end

    save_config()
    local modeTxt = (state.wm_emote_mode == "random") and "Randomize" or "Fixed / Rotating"
    local statusTxt = state.wm_emote_enabled and ("`2Enabled `w(" .. modeTxt .. ")") or "`4Disabled"
    TextOverlay("`w[Watermark Emote] is now " .. statusTxt)
    ShowWatermarkEmoteDialog()
    return true
end

buttonHandlers.btn_select_all_emotes = function(str)
    local allList = {}
    for _, em in ipairs(EMOJI_VALUES) do
        table.insert(allList, em)
    end
    state.wm_selected_emotes = allList
    save_config()
    TextOverlay("`2All 60 emotes selected for rotation!")
    ShowFixedEmotesDialog()
    return true
end

buttonHandlers.btn_deselect_all_emotes = function(str)
    state.wm_selected_emotes = {}
    save_config()
    TextOverlay("`4All emotes deselected.")
    ShowFixedEmotesDialog()
    return true
end

buttonHandlers.btn_save_fixed_emotes = function(str)
    local newList = {}
    local seen = {}
    for idxStr in str:gmatch("cb_em_(%d+)%|1") do
        local idx = tonumber(idxStr)
        if idx and EMOJI_VALUES[idx] and not seen[idx] then
            seen[idx] = true
            table.insert(newList, EMOJI_VALUES[idx])
        end
    end

    state.wm_selected_emotes = newList
    wm_emote_rotation_index = 1
    save_config()

    if #newList == 0 then
        TextOverlay("`4No emote selected (Emote disabled).")
    elseif #newList == 1 then
        TextOverlay("`2Fixed Emote set to: `w" .. newList[1])
    else
        TextOverlay("`2Rotating Emotes set: `w" .. #newList .. " emotes active!")
    end

    ShowWatermarkEmoteDialog()
    return true
end

buttonHandlers.storage_take_all = function(str)
    if not storage_box_state.item_queue or #storage_box_state.item_queue == 0 then
        return true
    end

    local first_item, can_hold = get_next_withdrawable_storage_item(storage_box_state.item_queue)
    if not first_item or can_hold <= 0 then
        first_item = storage_box_state.item_queue[1]
    end

    if not first_item then return true end

    storage_box_state.active_withdraw = true
    storage_box_state.current_item = first_item
    storage_box_state.last_action_time = os.time()

    local use_x = storage_box_state.last_x or 0
    local use_y = storage_box_state.last_y or 0
    local btn_name = first_item.raw_btn or ("item_" .. first_item.hash)
    
    RunThread(function()
        Sleep(20)
        SendPacket(2, "action|dialog_return\ndialog_name|storage\nx|" .. use_x .. "|\ny|" .. use_y .. "|\nbuttonClicked|" .. btn_name .. "\n")
    end)
    return true
end

-- Alias handler untuk take_all_sbox (mendukung format code custom storage)
buttonHandlers.take_all_sbox = buttonHandlers.storage_take_all

-- SETDROP Button Handlers
buttonHandlers.btn_apply_alias = function(str)
    local cmd_wl = cleanCmdInput(str:match("cmd_wl|([^|\n]*)"))
    local cmd_dl = cleanCmdInput(str:match("cmd_dl|([^|\n]*)"))
    local cmd_bgl = cleanCmdInput(str:match("cmd_bgl|([^|\n]*)"))
    local cmd_bglk = cleanCmdInput(str:match("cmd_bglk|([^|\n]*)"))
    local disable = str:match("disable_original|1") and true or false
    
    -- Fallback support for single alias input
    local single_alias = cleanCmdInput(str:match("alias_input|([^|\n]*)"))
    local single_target = cleanCmdInput(str:match("target_input|([^|\n]*)"))
    if single_alias ~= "" and single_target ~= "" then
        removeAliasPointingTo(single_target)
        if chatCommands[single_alias] then chatCommands[single_alias] = nil end
        local aliases = parseCustomDropAliases(state.custom_drop_aliases)
        aliases[single_alias] = single_target
        state.custom_drop_aliases = serializeCustomDropAliases(aliases)
        registerCommandAlias(single_alias, single_target)
        if not state.disabled_commands then state.disabled_commands = {} end
        if disable then
            chatCommands[single_target] = nil
            state.disabled_commands[single_target] = true
        else
            chatCommands[single_target] = original_commands[single_target]
            state.disabled_commands[single_target] = nil
        end
        save_config()
        TextOverlay("`wAlias `2/" .. single_alias .. "`w -> `2/" .. single_target)
        ShowSetdropDialog()
        return
    end

    local mapping = {
        dw = cmd_wl ~= "" and cmd_wl or "dw",
        dd = cmd_dl ~= "" and cmd_dl or "dd",
        db = cmd_bgl ~= "" and cmd_bgl or "db",
        di = cmd_bglk ~= "" and cmd_bglk or "di",
    }
    
    -- Check uniqueness among configured commands
    local usedNames = {}
    for target, alias in pairs(mapping) do
        if usedNames[alias] then
            TextOverlay("`4Commands must be unique! Duplicate: /" .. alias)
            ShowSetdropDialog()
            return
        end
        usedNames[alias] = target
    end
    
    -- Clear old drop aliases
    removeAliasPointingTo("dw")
    removeAliasPointingTo("dd")
    removeAliasPointingTo("db")
    removeAliasPointingTo("di")
    
    local aliases = parseCustomDropAliases(state.custom_drop_aliases)
    if not state.disabled_commands then state.disabled_commands = {} end

    for target, alias in pairs(mapping) do
        if alias ~= target then
            if chatCommands[alias] then chatCommands[alias] = nil end
            aliases[alias] = target
            registerCommandAlias(alias, target)
            if disable then
                chatCommands[target] = nil
                state.disabled_commands[target] = true
            else
                chatCommands[target] = original_commands[target]
                state.disabled_commands[target] = nil
            end
        else
            chatCommands[target] = original_commands[target]
            state.disabled_commands[target] = nil
        end
    end
    
    state.custom_drop_aliases = serializeCustomDropAliases(aliases)
    save_config()
    TextOverlay("`2Custom drop commands updated successfully!")
    ShowSetdropDialog()
end

buttonHandlers.btn_restore_alias = function(str)
    removeAliasPointingTo("dw")
    removeAliasPointingTo("dd")
    removeAliasPointingTo("db")
    removeAliasPointingTo("di")
    
    local defaultTargets = { "dw", "dd", "db", "di" }
    for _, target in ipairs(defaultTargets) do
        if state.disabled_commands then
            state.disabled_commands[target] = nil
        end
        if original_commands[target] then
            chatCommands[target] = original_commands[target]
        end
    end
    
    save_config()
    TextOverlay("`2Drop commands restored to defaults (/dw, /dd, /db, /di)")
    ShowSetdropDialog()
end

-- ==========================================
-- UI : Adaptive UI Scale (Android / PC)
-- ==========================================
-- Deteksi platform: Windows selalu punya env LOCALAPPDATA & OS=Windows_NT.
-- Di Android env itu tidak ada -> anggap mobile, skala UI diperbesar agar ramah sentuh.
local UI_PLATFORM = {
    is_android = false,
    scale = 1.0,
    sidebar_w = 175,
    min_w = 500,
    min_h = 380,
    init_w = 560,
    init_h = 430,
}

do
    local okOS, osName = pcall(os.getenv, "OS")
    local okLAD, lad = pcall(os.getenv, "LOCALAPPDATA")
    local isWin = (okOS and osName == "Windows_NT") or (okLAD and lad and lad ~= "")
    -- Heuristik tambahan: path Android yang bisa diakses
    if not isWin then
        local okA, af = pcall(io.open, "/storage/emulated/0", "r")
        if okA and af then
            af:close()
            isWin = false
        end
    end
    UI_PLATFORM.is_android = not isWin

    if UI_PLATFORM.is_android then
        UI_PLATFORM.scale = 1.0      -- 100% sama dengan Windows: font tajam, padat, rapi, tidak puffy
        UI_PLATFORM.sidebar_w = 180  -- Sidebar proporsional persis seperti Windows
        UI_PLATFORM.min_w = 560
        UI_PLATFORM.min_h = 400
        UI_PLATFORM.init_w = 660
        UI_PLATFORM.init_h = 450
    end

    -- Override manual dari config (PC besar / tablet / HP): nilai 0.8 - 2.5
    UI.ApplyPlatformScale = function(rawScale)
        local cfgScale = tonumber(rawScale)
        if cfgScale and cfgScale >= 0.8 and cfgScale <= 2.5 and cfgScale ~= 1.2 then
            UI_PLATFORM.scale = cfgScale
            UI_PLATFORM.sidebar_w = math.floor(180 * UI_PLATFORM.scale)
            UI_PLATFORM.min_w = math.floor(520 * UI_PLATFORM.scale)
            UI_PLATFORM.min_h = math.floor(380 * UI_PLATFORM.scale)
            UI_PLATFORM.init_w = math.floor(620 * UI_PLATFORM.scale)
            UI_PLATFORM.init_h = math.floor(450 * UI_PLATFORM.scale)
        end
    end
    UI.ApplyPlatformScale(state.ui_scale)
end

-- ==========================================
-- DYNAMIC VIEWPORT & SAFE CLAMP STATE
-- ==========================================
local UI_VIEWPORT = {
    w = 1024,
    h = 768,
    detected = false,
    last_check = 0,
}

local UI_DRAG_TRACKER = {
    last_win_x = 10,
    last_win_y = 90,
    last_mouse_x = 0,
    last_mouse_y = 0,
    is_dragging = false,
    recenter_requested = false,
}

-- Deteksi resolusi aktual secara fleksibel (PC Windowed/Fullscreen & Android Mobile)
local function get_safe_viewport_size()
    -- 1. Cek manual override di config jika user menyetel resolusi custom
    if state and tonumber(state.custom_screen_w) and tonumber(state.custom_screen_h) then
        if tonumber(state.custom_screen_w) > 300 and tonumber(state.custom_screen_h) > 200 then
            return tonumber(state.custom_screen_w), tonumber(state.custom_screen_h)
        end
    end

    -- 2. Baca log game (Growtopia selalu mencatat 'Dimensions = (W,H)' atau 'video mode to W, H')
    local now = os.time()
    if not UI_VIEWPORT.detected or (now - UI_VIEWPORT.last_check > 5) then
        UI_VIEWPORT.last_check = now
        local paths = {
            "log.txt",
            "C:/Users/ACER/AppData/Local/Growtopia/log.txt",
            "/storage/emulated/0/Android/data/com.rtsoft.growtopia/files/log.txt",
        }
        for _, lp in ipairs(paths) do
            local okF, f = pcall(io.open, lp, "r")
            if okF and f then
                local header = f:read(4096)
                f:close()
                if header then
                    local dw, dh = header:match("Dimensions%s*=%s*%((%d+),%s*(%d+)%)")
                    if not dw then
                        dw, dh = header:match("video mode to (%d+),%s*(%d+)")
                    end
                    if dw and dh and tonumber(dw) and tonumber(dh) then
                        local rawW = tonumber(dw)
                        local rawH = tonumber(dh)
                        -- Pada PC windowed mode, kurangi margin aman sebesar 80px horizontal & 40px vertikal
                        -- agar window ImGui tidak menabrak batas backbuffer saat digeser ke kanan/bawah
                        if not UI_PLATFORM.is_android then
                            UI_VIEWPORT.w = math.max(640, rawW - 80)
                            UI_VIEWPORT.h = math.max(480, rawH - 40)
                        else
                            UI_VIEWPORT.w = rawW
                            UI_VIEWPORT.h = rawH
                        end
                        UI_VIEWPORT.detected = true
                        break
                    end
                end
            end
        end
    end

    -- 3. Dynamic Expansion via Touch / Mouse Tracking (Hanya aktif di Android jika belum terdeteksi dari log):
    if UI_PLATFORM.is_android and not UI_VIEWPORT.detected and ImGui.GetMousePos then
        local okM, m = pcall(ImGui.GetMousePos)
        if okM and m and tonumber(m.x) and tonumber(m.y) then
            local mx, my = tonumber(m.x), tonumber(m.y)
            if mx > 200 and mx > UI_VIEWPORT.w and mx < 5000 then
                UI_VIEWPORT.w = math.ceil(mx + 20)
            end
            if my > 200 and my > UI_VIEWPORT.h and my < 5000 then
                UI_VIEWPORT.h = math.ceil(my + 20)
            end
        end
    end

    -- Fallback default per platform jika belum terdeteksi sama sekali
    if not UI_VIEWPORT.detected and UI_VIEWPORT.w == 1024 then
        if UI_PLATFORM.is_android then
            return 1920, 1080 -- Android default landscape
        else
            return 980, 720  -- PC Windowed safe boundary
        end
    end

    return UI_VIEWPORT.w, UI_VIEWPORT.h
end

--#endregion
--#endregion
--#region 11. IMGUI GRAPHICAL USER INTERFACE
-- ============================================================================
-- 11. IMGUI GRAPHICAL USER INTERFACE =========================================
-- ============================================================================
--#region 11A. Viewport, Theme & Sidebar Frame
function UI.RenderImGui()
    -- ================================================================
    -- DEVICE SELECTION POPUP (muncul tiap run, sebelum ImGui terbuka)
    -- ================================================================
    if UI.ShowDevicePopup then
        local scrW, scrH = get_safe_viewport_size()
        local isMob = UI_PLATFORM and UI_PLATFORM.is_android
        local popW = isMob and 600 or 450
        local popH = isMob and 290 or 210
        local minPopW = popW
        local minPopH = popH
        local popX = UI_DRAG_TRACKER.last_win_x or 10
        local popY = UI_DRAG_TRACKER.last_win_y or 90
        local condAlways = (ImGui.Cond and ImGui.Cond.Always) or 1

        if ImGui.SetNextWindowSizeConstraints then
            pcall(ImGui.SetNextWindowSizeConstraints, ImVec2(minPopW, minPopH), ImVec2(math.max(1920, scrW), math.max(1080, scrH)))
        end

        if not UI._devicePopupInit then
            UI._devicePopupInit = true
            ImGui.SetNextWindowPos(ImVec2(popX, popY), condAlways)
            ImGui.SetNextWindowSize(ImVec2(popW, popH), condAlways)
        elseif UI._devicePopupClamp then
            ImGui.SetNextWindowSize(ImVec2(UI._devicePopupClamp.w, UI._devicePopupClamp.h), condAlways)
            UI._devicePopupClamp = nil
        end

        if ImGui.SetNextWindowBgAlpha then pcall(ImGui.SetNextWindowBgAlpha, 0.95) end
        local popOpen = ImGui.Begin("Select Display Mode##DeviceSelect_v2")
        if popOpen then
            if ImGui.GetWindowWidth and ImGui.GetWindowHeight then
                local okW, curW = pcall(ImGui.GetWindowWidth)
                local okH, curH = pcall(ImGui.GetWindowHeight)
                if okW and okH and tonumber(curW) and tonumber(curH) then
                    if tonumber(curW) < minPopW or tonumber(curH) < minPopH then
                        UI._devicePopupClamp = {
                            w = math.max(tonumber(curW), minPopW),
                            h = math.max(tonumber(curH), minPopH)
                        }
                    end
                end
            end

            if ImGui.SetWindowFontScale then
                pcall(ImGui.SetWindowFontScale, isMob and 1.35 or 1.0)
            end
            ImGui.TextColored(ImVec4(0.4, 0.9, 1.0, 1.0), "Select Display Mode")
            ImGui.Separator()
            ImGui.Spacing()
            ImGui.TextColored(ImVec4(0.85, 0.85, 0.85, 1.0), "What device are you using?")
            ImGui.Spacing()

            local btnW = popW - 24
            if ImGui.GetContentRegionAvail then
                local okA, avail = pcall(ImGui.GetContentRegionAvail)
                if okA and avail and tonumber(avail.x) and tonumber(avail.x) > 100 then
                    btnW = math.floor(tonumber(avail.x))
                end
            end
            local btnH = isMob and 48 or 38

            -- Tombol HP
            if ImGui.Button("[Mobile / Android]  (Scale 1.35x)", ImVec2(btnW, btnH)) then
                -- Apply HP config: scale 1.35x
                UI_PLATFORM.scale      = 1.35
                UI_PLATFORM.sidebar_w  = math.floor(190 * 1.35)   -- 256px
                UI_PLATFORM.min_w      = math.floor(560 * 1.35)   -- 756px
                UI_PLATFORM.min_h      = math.floor(400 * 1.35)   -- 540px
                UI_PLATFORM.init_w     = math.floor(660 * 1.35)   -- 891px
                UI_PLATFORM.init_h     = math.floor(450 * 1.35)   -- 607px
                UI.ShowDevicePopup = false
                UI._forceApplyMainSize = true
                UI.ShowImGui = true
            end
            ImGui.Spacing()
            -- Tombol Laptop/PC
            if ImGui.Button("[Laptop / PC]   (Scale 1.0x)", ImVec2(btnW, btnH)) then
                -- Apply PC config: scale 1.0x (default)
                UI_PLATFORM.scale      = 1.0
                UI_PLATFORM.sidebar_w  = 180
                UI_PLATFORM.min_w      = 500
                UI_PLATFORM.min_h      = 380
                UI_PLATFORM.init_w     = 580
                UI_PLATFORM.init_h     = 440
                UI.ShowDevicePopup = false
                UI._forceApplyMainSize = true
                UI.ShowImGui = true
            end
        end
        ImGui.End()
        return
    end

    if not UI.ShowImGui then return end

    local condFirst = (ImGui.Cond and ImGui.Cond.FirstUseEver) or 4
    local condAlways = (ImGui.Cond and ImGui.Cond.Always) or 1

    local scrW, scrH = get_safe_viewport_size()
    local winW = UI_PLATFORM.init_w
    local winH = UI_PLATFORM.init_h

    -- -------------------------------------------------------------
    -- 🛡️ SMART PREDICTIVE CLAMP (SEBELUM ImGui.Begin DIPANGGIL)
    -- Mencegah C++ ImGui menerima koordinat minus/keluar layar saat drag!
    -- -------------------------------------------------------------
    local isMouseDown = false
    local mouseX, mouseY = 0, 0
    if ImGui.IsMouseDown and ImGui.GetMousePos then
        local okMD, md = pcall(ImGui.IsMouseDown, 0)
        isMouseDown = (okMD and md == true)
        local okMP, mp = pcall(ImGui.GetMousePos)
        if okMP and mp and tonumber(mp.x) and tonumber(mp.y) then
            mouseX, mouseY = tonumber(mp.x), tonumber(mp.y)
        end
    end

    local isMouseInside = (mouseX >= 0 and mouseX <= scrW and mouseY >= 0 and mouseY <= scrH)
    local isMouseCorrupted = (mouseX < -100 or mouseX > 10000 or mouseY < -100 or mouseY > 10000)

    if UI_DRAG_TRACKER.recenter_requested then
        UI_DRAG_TRACKER.recenter_requested = false
        ImGui.SetNextWindowPos(ImVec2(UI_DRAG_TRACKER.last_win_x, UI_DRAG_TRACKER.last_win_y), condAlways)
    -- Fitur Lock / Fixed Position: Jika diaktifkan, kunci posisi jendela di posisi saat ini
    elseif state.lock_ui_pos then
        UI_DRAG_TRACKER.is_dragging = false
        local curWindowW = UI_DRAG_TRACKER.last_win_w or winW
        local curWindowH = UI_DRAG_TRACKER.last_win_h or winH
        local maxX = math.max(0, scrW - curWindowW)
        local maxY = math.max(0, scrH - curWindowH)
        local safeX = math.max(0, math.min(UI_DRAG_TRACKER.last_win_x, maxX))
        local safeY = math.max(0, math.min(UI_DRAG_TRACKER.last_win_y, maxY))
        ImGui.SetNextWindowPos(ImVec2(safeX, safeY), condAlways)
    -- Jika mouse keluar dari game window (kursor lewat tepi kiri / kanan / atas / bawah)
    -- atau koordinat mouse bernilai -FLT_MAX:
    -- KUNCI POSISI LANGSUNG via SetNextWindowPos dengan Cond.Always ke posisi aman terakhir!
    -- Ini MENIMPA internal moving-window milik Dear ImGui sehingga C++ TIDAK AKAN PERNAH menerima koordinat minus atau tembus keluar layar!
    elseif not isMouseInside or isMouseCorrupted then
        UI_DRAG_TRACKER.is_dragging = false
        local curWindowW = UI_DRAG_TRACKER.last_win_w or winW
        local curWindowH = UI_DRAG_TRACKER.last_win_h or winH
        local maxX = math.max(0, scrW - curWindowW)
        local maxY = math.max(0, scrH - curWindowH)
        local safeX = math.max(0, math.min(UI_DRAG_TRACKER.last_win_x, maxX))
        local safeY = math.max(0, math.min(UI_DRAG_TRACKER.last_win_y, maxY))
        UI_DRAG_TRACKER.last_win_x = safeX
        UI_DRAG_TRACKER.last_win_y = safeY
        ImGui.SetNextWindowPos(ImVec2(safeX, safeY), condAlways)
    elseif isMouseDown then
        if not UI_DRAG_TRACKER.is_dragging then
            UI_DRAG_TRACKER.is_dragging = true
            UI_DRAG_TRACKER.last_mouse_x = mouseX
            UI_DRAG_TRACKER.last_mouse_y = mouseY
        else
            local deltaX = mouseX - UI_DRAG_TRACKER.last_mouse_x
            local deltaY = mouseY - UI_DRAG_TRACKER.last_mouse_y
            UI_DRAG_TRACKER.last_mouse_x = mouseX
            UI_DRAG_TRACKER.last_mouse_y = mouseY

            local curWindowW = UI_DRAG_TRACKER.last_win_w or winW
            local curWindowH = UI_DRAG_TRACKER.last_win_h or winH
            local predX = UI_DRAG_TRACKER.last_win_x + deltaX
            local predY = UI_DRAG_TRACKER.last_win_y + deltaY
            local maxX = math.max(0, scrW - curWindowW)
            local maxY = math.max(0, scrH - curWindowH)

            -- Jika prediksi koordinat menyentuh batas layar:
            if predX <= 0 or predX >= maxX or predY <= 0 or predY >= maxY then
                local clampedX = math.max(0, math.min(predX, maxX))
                local clampedY = math.max(0, math.min(predY, maxY))
                UI_DRAG_TRACKER.last_win_x = clampedX
                UI_DRAG_TRACKER.last_win_y = clampedY
                ImGui.SetNextWindowPos(ImVec2(clampedX, clampedY), condAlways)
            end
        end
    else
        UI_DRAG_TRACKER.is_dragging = false
        -- Posisi awal jika pertama kali load
        ImGui.SetNextWindowPos(ImVec2(UI_DRAG_TRACKER.last_win_x, UI_DRAG_TRACKER.last_win_y), condFirst)
    end

    -- PRE-BEGIN SIZE CONSTRAINTS (Kunci batas minimum window di C++ level)
    local minW = UI_PLATFORM.min_w
    local minH = UI_PLATFORM.min_h
    if ImGui.SetNextWindowSizeConstraints then
        pcall(ImGui.SetNextWindowSizeConstraints, ImVec2(minW, minH), ImVec2(math.max(1920, scrW), math.max(1080, scrH)))
    end

    if UI._forceApplyMainSize then
        UI._forceApplyMainSize = false
        ImGui.SetNextWindowSize(ImVec2(winW, winH), condAlways)
    else
        ImGui.SetNextWindowSize(ImVec2(winW, winH), condFirst)
    end

    -- Background Balanced Transparan (0.80 - pas di tengah antara glassy dan jelas)
    if ImGui.SetNextWindowBgAlpha then
        local bgAlpha = tonumber(state.ui_bg_alpha) or 0.80
        pcall(ImGui.SetNextWindowBgAlpha, bgAlpha)
    end

    local isExpanded = ImGui.Begin("CreativePS Proxy : Team HELL")
    if isExpanded then
        -- Simpan dan periksa posisi window aktual frame ini
        if ImGui.GetWindowPos then
            local okP, pos = pcall(ImGui.GetWindowPos)
            local okW, curW = pcall(ImGui.GetWindowWidth)
            local okH, curH = pcall(ImGui.GetWindowHeight)
            if okP and pos and tonumber(pos.x) and tonumber(pos.y) then
                local px, py = tonumber(pos.x), tonumber(pos.y)
                local w = (okW and tonumber(curW)) or winW
                local h = (okH and tonumber(curH)) or winH

                UI_DRAG_TRACKER.last_win_w = w
                UI_DRAG_TRACKER.last_win_h = h

                local maxX = math.max(0, scrW - w)
                local maxY = math.max(0, scrH - h)
                local safeX = math.max(0, math.min(px, maxX))
                local safeY = math.max(0, math.min(py, maxY))

                UI_DRAG_TRACKER.last_win_x = safeX
                UI_DRAG_TRACKER.last_win_y = safeY

                if px ~= safeX or py ~= safeY then
                    if ImGui.SetWindowPos then
                        pcall(ImGui.SetWindowPos, ImVec2(safeX, safeY), condAlways)
                    end
                end
            end
        end

        -- Adaptive UI: skala font dipanggil setelah Begin (window aktif)
        if ImGui.SetWindowFontScale then
            pcall(ImGui.SetWindowFontScale, UI_PLATFORM.scale)
        end

        -- Active Clamping: Lock minimum size (diskalakan per platform)
        if ImGui.GetWindowWidth and ImGui.GetWindowHeight and ImGui.SetWindowSize then
            local okW, curW = pcall(ImGui.GetWindowWidth)
            local okH, curH = pcall(ImGui.GetWindowHeight)
            if okW and okH and tonumber(curW) and tonumber(curH) then
                local minW = UI_PLATFORM.min_w
                local minH = UI_PLATFORM.min_h
                if curW < minW or curH < minH then
                    pcall(ImGui.SetWindowSize, ImVec2(math.max(curW, minW), math.max(curH, minH)))
                end
            end
        end

        -- ==========================================
        -- SIDEBAR (LEFT)
        -- ==========================================
        ImGui.BeginChild("NavSidebar", ImVec2(UI_PLATFORM.sidebar_w, 0), true)
        
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(1.0, 0.25, 0.25, 1.0), " \xef\x81\xad TEAM HELL \xef\x81\xad")
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "  CreativePS v2.0")
        ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 0.8), "  Toggle : [F1]")
        local sbScale = UI_PLATFORM.scale or 1.0
        local langBtnW = math.floor(68 * sbScale)
        local langBtnH = math.floor(20 * sbScale)
        local isIdLang = I18N and I18N.isID()
        if ImGui.SetCursorPosX then ImGui.SetCursorPosX(math.floor(6 * sbScale)) end
        if ImGui.Button((isIdLang and "EN" or "[EN]") .. "##sb_lang_en", ImVec2(langBtnW, langBtnH)) then
            I18N.setLang("en")
        end
        ImGui.SameLine(0, math.floor(6 * sbScale))
        if ImGui.Button((isIdLang and "[ID]" or "ID") .. "##sb_lang_id", ImVec2(langBtnW, langBtnH)) then
            I18N.setLang("id")
        end
        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Build tabList terkelompok (5 grup rapi + icon FA 4.7 fresh + aksen warna per grup)
        local tabList = {}
        local function addGroup(title, col)
            tabList[#tabList + 1] = { is_header = true, label = title, color = col }
        end
        local function addTab(t) tabList[#tabList + 1] = t end

        local colCore    = ImVec4(0.30, 0.88, 1.00, 1.0) -- Cyan
        local colCasino  = ImVec4(1.00, 0.80, 0.28, 1.0) -- Gold
        local colStyle   = ImVec4(0.88, 0.52, 1.00, 1.0) -- Purple/Pink
        local colUtil    = ImVec4(0.38, 0.92, 0.56, 1.0) -- Emerald
        local colSys     = ImVec4(0.66, 0.76, 0.92, 1.0) -- Cool Slate

        addGroup("CORE", colCore)
        addTab({ id = "Welcome",     icon = "\xef\x80\x95", label = "Home",      accent = colCore })
        addTab({ id = "General",     icon = "\xef\x87\x9e", label = "General",   accent = colCore })
        addTab({ id = "Wrench",      icon = "\xef\x82\xad", label = "Wrench",    accent = colCore })
        -- Tab Auto Pull hanya tampil untuk Developer resmi (UID 366859 / 974496 / whitelist)
        if is_developer() then
            addTab({ id = "AutoPull", icon = "\xef\x81\x9b", label = "Auto Pull", accent = ImVec4(1.0, 0.35, 0.35, 1.0) })
        end

        addGroup("CASINO", colCasino)
        addTab({ id = "GameModes",   icon = "\xef\x84\x9b", label = "Games",      accent = colCasino })
        addTab({ id = "Calculator",  icon = "\xef\x87\xac", label = "Calculator", accent = colCasino })
        addTab({ id = "Locks",       icon = "\xef\x86\x9c", label = "Vault",      accent = colCasino })
        addTab({ id = "Telephone",   icon = "\xef\x82\x95", label = "Phone",       accent = colCasino })
        addTab({ id = "CustomDrop",  icon = "\xef\x86\xb3", label = "Custom Drop", accent = colCasino })

        addGroup("STYLE", colStyle)
        addTab({ id = "ChatSetting", icon = "\xef\x82\x86", label = "Chat FX",     accent = colStyle })
        addTab({ id = "Encrypt",     icon = "\xef\x88\x9b", label = "Encrypt",     accent = colStyle })
        addTab({ id = "Broadcast",   icon = "\xef\x82\x9e", label = "Broadcast",   accent = colStyle })
        addTab({ id = "Spammer",     icon = "\xef\x82\xa1", label = "Spammer",     accent = colStyle })
        addTab({ id = "SkinChanger", icon = "\xef\x87\xbc", label = "Skin FX",     accent = colStyle })
        addTab({ id = "Wardrobe",    icon = "\xef\x83\xb2", label = "Wardrobe",    accent = colStyle })
        addTab({ id = "Profiles",    icon = "\xef\x82\x91", label = "Titles",      accent = colStyle })

        addGroup("UTILITY", colUtil)
        addTab({ id = "QuickDrop",   icon = "\xef\x83\xa7", label = "Fast Drop",   accent = colUtil })
        addTab({ id = "Convert",     icon = "\xef\x83\xac", label = "Convert",     accent = colUtil })
        addTab({ id = "Filters",     icon = "\xef\x82\xb0", label = "Filters",    accent = colUtil })
        addTab({ id = "ItemDB",      icon = "\xef\x87\x80", label = "Item DB",    accent = colUtil })
        addTab({ id = "ActivityHub", icon = "\xef\x8a\x90", label = "Activity",   accent = colUtil })
        addTab({ id = "World",       icon = "\xef\x82\xac", label = "Worlds",     accent = colUtil })
        addTab({ id = "Logs",        icon = "\xef\x85\x9c", label = "Logs",       accent = colUtil })

        addGroup("SYSTEM", colSys)
        addTab({ id = "Hotkeys",     icon = "\xef\x84\x9c", label = "Hotkeys",   accent = colSys })
        addTab({ id = "Settings",    icon = "\xef\x80\x93", label = "Display",   accent = colSys })
        addTab({ id = "Information", icon = "\xef\x81\x9a", label = "Info",      accent = colSys })

        local scale = UI_PLATFORM.scale or 1.0
        local itemHeight = math.floor(22 * scale)
        local iconX = math.floor(6 * scale)
        local sepX = math.floor(28 * scale)
        local labelX = math.floor(38 * scale)

        for idx, t in ipairs(tabList) do
            if t.is_header then
                if idx > 1 then
                    ImGui.Spacing()
                end
                if ImGui.SetCursorPosX then ImGui.SetCursorPosX(iconX) end
                ImGui.TextColored(t.color or ImVec4(0.6, 0.6, 0.6, 0.9), "-- " .. t.label .. " --")
            else
                local isSelected = (UI.CurrentTab == t.id)
                local startY = (ImGui.GetCursorPosY and ImGui.GetCursorPosY()) or 0

                -- Baris selectable transparan sebagai background klik penuh
                if ImGui.Selectable("##tab_sel_" .. t.id, isSelected, 0, ImVec2(0, itemHeight)) then
                    UI.CurrentTab = t.id
                end

                local nextY = (ImGui.GetCursorPosY and ImGui.GetCursorPosY()) or (startY + itemHeight)

                -- Gambar Icon, Pemisah Vertikal, dan Label dengan koordinat kolom presisi agar 100% lurus
                if ImGui.SetCursorPosY and ImGui.SetCursorPosX then
                    ImGui.SetCursorPosY(startY + math.floor(2 * scale))

                    -- Kolom 1: Icon (aksen warna halus saat idle, cerah saat dipilih)
                    ImGui.SetCursorPosX(iconX)
                    local iconCol = isSelected and ImVec4(1.0, 1.0, 1.0, 1.0) or (t.accent or ImVec4(0.85, 0.85, 0.85, 1.0))
                    ImGui.TextColored(iconCol, t.icon)

                    -- Kolom 2: Garis Pemisah "|"
                    ImGui.SameLine()
                    ImGui.SetCursorPosX(sepX)
                    ImGui.TextColored(ImVec4(0.4, 0.4, 0.4, 0.65), "|")

                    -- Kolom 3: Teks Menu
                    ImGui.SameLine()
                    ImGui.SetCursorPosX(labelX)
                    local textCol = isSelected and (t.accent or ImVec4(1.0, 1.0, 1.0, 1.0)) or ImVec4(0.84, 0.84, 0.86, 1.0)
                    ImGui.TextColored(textCol, t.label)

                    ImGui.SetCursorPosY(nextY)
                end
            end
        end

        ImGui.EndChild()

        -- ==========================================
        -- CONTENT AREA (RIGHT)
        -- ==========================================
        local availW = 300
        if ImGui.GetContentRegionAvail then
            local okAv, av = pcall(ImGui.GetContentRegionAvail)
            if okAv and av and av.x then availW = tonumber(av.x) or 300 end
        end

        -- Cegah rendering konten jika lebar area tersisa terlalu kecil (mencegah clipping crash)
        if availW >= 40 then
            ImGui.SameLine()
            ImGui.BeginChild("NavContentArea", ImVec2(0, 0), false)

            local okTab, errTab = pcall(UI.RenderActiveTab)
            if not okTab then
                ImGui.TextColored(ImVec4(1.0, 0.3, 0.3, 1.0), "=== Tab Render Error ===")
                ImGui.TextWrapped(tostring(errTab))
            end

            ImGui.EndChild()
        end
    end
    ImGui.End()
end

local function RenderCenteredText(txt, col)
    local availWidth = 330
    if ImGui.GetContentRegionAvail then
        local ok, sz = pcall(ImGui.GetContentRegionAvail)
        if ok and sz and sz.x then availWidth = sz.x end
    end
    local txtWidth = #txt * 7.2
    if ImGui.CalcTextSize then
        local ok, sz = pcall(ImGui.CalcTextSize, txt)
        if ok and sz and sz.x then txtWidth = sz.x end
    end
    local off = math.max(0, (availWidth - txtWidth) * 0.5)
    ImGui.SetCursorPosX(ImGui.GetCursorPosX() + off)
    if col then
        ImGui.TextColored(col, txt)
    else
        ImGui.Text(txt)
    end
end

-- Mobile & PC Adaptive Button and Content Sizing Helpers
local function get_content_w()
    if ImGui.GetContentRegionAvailWidth then
        local ok, w = pcall(ImGui.GetContentRegionAvailWidth)
        if ok and tonumber(w) and tonumber(w) > 50 then return tonumber(w) end
    end
    if ImGui.GetContentRegionAvail then
        local ok, sz = pcall(ImGui.GetContentRegionAvail)
        if ok and sz and sz.x and tonumber(sz.x) and tonumber(sz.x) > 50 then return tonumber(sz.x) end
    end
    return 330
end

local function get_btn_h(baseH)
    baseH = baseH or 24
    local minH = baseH
    if state and state.ui_autofit_buttons ~= false then
        local textH = 0
        if ImGui and ImGui.CalcTextSize then
            local okC, sz, sz2 = pcall(ImGui.CalcTextSize, "Ag")
            if okC and sz then
                textH = (type(sz) == "number" and tonumber(sz2)) or tonumber(sz.y) or 0
            end
        end
        if textH <= 0 and ImGui and ImGui.GetFontSize then
            local okF, fs = pcall(ImGui.GetFontSize)
            if okF and tonumber(fs) then textH = tonumber(fs) end
        end
        if textH > 0 then
            minH = math.max(minH, 28, math.ceil(textH + 14))
        elseif UI_PLATFORM and UI_PLATFORM.is_android then
            minH = math.max(minH, 32)
        else
            minH = math.max(minH, 28)
        end
    end
    if UI_PLATFORM and UI_PLATFORM.is_android and (UI_PLATFORM.scale or 1.0) > 1.05 then
        local sc = tonumber(UI_PLATFORM.scale) or 1.0
        return math.floor(math.max(minH, 26) * sc)
    end
    return minH
end

-- Auto-Fit ImGui.Button Wrapper: mencegah teks button kepotong di HP Android / DPI tinggi
-- Force reinstall setiap kali script dijalankan (fix guard bug agar perubahan selalu aktif)
if ImGui and ImGui.Button then
    if UI._orig_imgui_button then
        ImGui.Button = UI._orig_imgui_button -- restore dulu sebelum wrap ulang
    end
    UI._orig_imgui_button = ImGui.Button
    ImGui.Button = function(label, size)
        if state and state.ui_autofit_buttons ~= false and type(label) == "string" then
            local visText = label:match("^(.-)##") or label
            local w = (size and tonumber(size.x)) or 0
            local h = (size and tonumber(size.y)) or 0
            local calcW, calcH = 0, 0
            if ImGui.CalcTextSize and visText ~= "" then
                local okC, sz, sz2 = pcall(ImGui.CalcTextSize, visText)
                if okC and sz then
                    if type(sz) == "number" then
                        calcW = sz
                        calcH = tonumber(sz2) or 0
                    else
                        calcW = tonumber(sz.x) or 0
                        calcH = tonumber(sz.y) or 0
                    end
                end
            end
            if calcH <= 0 and ImGui.GetFontSize then
                local okF, fs = pcall(ImGui.GetFontSize)
                if okF and tonumber(fs) then calcH = tonumber(fs) end
            end
            -- Opsi C: padding berbeda untuk HP vs PC
            if calcH > 0 then
                local isHP = UI_PLATFORM and UI_PLATFORM.scale and UI_PLATFORM.scale >= 1.2
                local padH   = isHP and 20 or 14   -- HP: +20px padding, PC: +14px
                local baseMin = isHP and 38 or 28   -- HP: min 38px, PC: min 28px
                local minH = math.max(baseMin, math.ceil(calcH + padH))
                if h == 0 or h < minH then h = minH end
            elseif UI_PLATFORM and UI_PLATFORM.is_android then
                if h == 0 or h < 38 then h = 38 end -- Android fallback tanpa font detection
            else
                if h == 0 or h < 28 then h = 28 end -- PC fallback
            end
            if w > 0 then
                if calcW > 0 then
                    local minW = math.ceil(calcW + 20)
                    if w < minW then
                        w = minW
                    end
                elseif UI_PLATFORM and UI_PLATFORM.scale and UI_PLATFORM.scale > 1.05 then
                    w = math.floor(w * UI_PLATFORM.scale)
                end
            end
            if size or w > 0 or h > 0 then
                return UI._orig_imgui_button(label, ImVec2(w, h))
            end
        end
        if size then
            return UI._orig_imgui_button(label, size)
        end
        return UI._orig_imgui_button(label)
    end
end

--#endregion
--#region 11B. UI.Tabs (20 Individual Tab Functions)
UI.Tabs = UI.Tabs or {}

--#region TAB 01: Welcome
-- TAB 01: Welcome ==========================================================
function UI.Tabs.Welcome(nodeDefaultOpen)
        local availW = 330
        if ImGui.GetContentRegionAvail then
            local ok, sz = pcall(ImGui.GetContentRegionAvail)
            if ok and sz and sz.x then availW = sz.x end
        end
        local charW = 7.0
        if ImGui.CalcTextSize then
            local ok, sz = pcall(ImGui.CalcTextSize, "=")
            if ok and sz and sz.x and sz.x > 0 then charW = sz.x end
        end
        local numEqual = math.max(20, math.floor(availW / charW))
        local bannerLine = string.rep("=", numEqual)

        ImGui.TextColored(ImVec4(0.2, 0.7, 1.0, 1.0), bannerLine)
        RenderCenteredText("PROXY BY TEAM HELL", ImVec4(1.0, 1.0, 1.0, 1.0))
        RenderCenteredText("The Best CreativePS Proxy Script", ImVec4(0.3, 0.9, 0.4, 1.0))
        ImGui.TextColored(ImVec4(0.2, 0.7, 1.0, 1.0), bannerLine)
        ImGui.Spacing()

        local curTime = os.date("%Y-%m-%d %H:%M:%S")
        ImGui.TextColored(ImVec4(0.9, 0.9, 0.9, 1.0), "\xef\x80\x97 Current Time : " .. curTime)
        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        local lp = GetSafeLocal()
        local rawName = lp and lp.name and Filter(lp.name) or "Unknown"
        local cleanName = rawName:gsub("%[%d+%]%s*", ""):gsub("^[%+%s%@]+", ""):gsub("[%+%s%@]+$", "")
        local pUID = lp and (lp.userid or lp.userID or 0) or 0
        local curWorld = GetSafeWorldName()
        local posX = 0
        local posY = 0
        if lp and lp.pos and lp.pos.x and lp.pos.y then
            posX = math.floor(lp.pos.x / 32)
            posY = math.floor(lp.pos.y / 32)
        elseif lp and lp.posx and lp.posy then
            posX = math.floor(lp.posx / 32)
            posY = math.floor(lp.posy / 32)
        end

        ImGui.TextColored(ImVec4(0.7, 0.45, 1.0, 1.0), "\xef\x80\x87 Player Information")
        ImGui.Spacing()

        local baseCursorX = (ImGui.GetCursorPosX and ImGui.GetCursorPosX()) or 0
        local startX = baseCursorX + 15
        local colonX = startX + 70

        -- GrowID
        ImGui.SetCursorPosX(startX)
        ImGui.Text("GrowID")
        ImGui.SameLine()
        ImGui.SetCursorPosX(colonX)
        ImGui.Text(": @" .. cleanName)

        -- UID
        ImGui.SetCursorPosX(startX)
        ImGui.Text("UID")
        ImGui.SameLine()
        ImGui.SetCursorPosX(colonX)
        ImGui.Text(": " .. tostring(pUID))

        -- World
        ImGui.SetCursorPosX(startX)
        ImGui.Text("World")
        ImGui.SameLine()
        ImGui.SetCursorPosX(colonX)
        ImGui.Text(": " .. curWorld)

        -- Position
        ImGui.SetCursorPosX(startX)
        ImGui.Text("Position")
        ImGui.SameLine()
        ImGui.SetCursorPosX(colonX)
        ImGui.Text(":")
        ImGui.SameLine()
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), string.format(" X: %d | Y: %d", posX, posY))

        -- Ping
        local curPing = get_current_ping()
        local pingColor = (curPing <= 60 and ImVec4(0.3, 0.9, 0.4, 1.0)) or (curPing <= 120 and ImVec4(0.9, 0.8, 0.2, 1.0)) or ImVec4(1.0, 0.3, 0.3, 1.0)
        ImGui.SetCursorPosX(startX)
        ImGui.Text("Ping")
        ImGui.SameLine()
        ImGui.SetCursorPosX(colonX)
        ImGui.Text(":")
        ImGui.SameLine()
        ImGui.TextColored(pingColor, string.format(" %d ms", curPing))
        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "\xef\x81\xac Thank you for using our proxy script!")
        ImGui.TextWrapped("This panel provides advanced tools for Growtopia automation and enhancement. Navigate using the menu on the left.")
        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Quick Shortcuts
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "\xef\x83\xa7 Quick Shortcuts:")
        local scBtnW = math.floor(115 * (UI_PLATFORM.scale or 1.0))
        local scBtnH = math.floor(26 * (UI_PLATFORM.scale or 1.0))
        if ImGui.Button("\xef\x80\x93 Settings", ImVec2(scBtnW, scBtnH)) then
            UI.CurrentTab = "Settings"
        end
        ImGui.SameLine()
        if ImGui.Button("\xef\x84\xa9 Information", ImVec2(scBtnW + 10, scBtnH)) then
            UI.CurrentTab = "Information"
        end
        ImGui.SameLine()
        if ImGui.Button("\xef\x80\x85 Save Config", ImVec2(scBtnW + 10, scBtnH)) then
            save_config()
            TextOverlay("`w[`2Configuration saved successfully`w]")
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Quick Action Shortcuts:")
        ImGui.Spacing()

        local contentWidth = 320
        if ImGui.GetWindowWidth then
            local okW, curW = pcall(ImGui.GetWindowWidth)
            if okW and curW and tonumber(curW) then
                contentWidth = math.max(200, tonumber(curW) - 195)
            end
        end

        local quickActions = {
            { name = "Respawn", action = function()
                SendPacket(2, "action|respawn")
                if has_valid_chat_text(state.respawn_msg) then
                    SendPacket(2, "action|input\n|text|" .. state.respawn_msg)
                end
            end },
            { name = "Relog", action = function() relog() end },
            { name = "Reconnect", action = function() SendVariantList({ [0] = "OnReconnect" }); TextOverlay("`9Reconnecting to server...`0") end },
            { name = "Ghost Mode", action = function() SendPacket(2, "action|input\n|text|/ghost") end },
            { name = "Encrypted Talk", action = function() if chatCommands and chatCommands.enc then chatCommands.enc() end end },
            { name = "Toggle Chat WM", action = function() state.watermark = not state.watermark; save_config(); TextOverlay("`w[Chat Watermark] " .. (state.watermark and "`2ON" or "`4OFF")) end },
        }

        local buttonsPerRow = (contentWidth >= 430) and 3 or 2
        local btnSpacing = 6
        local btnWidth = math.max(105, math.floor((contentWidth - (buttonsPerRow - 1) * btnSpacing) / buttonsPerRow))

        for i, qa in ipairs(quickActions) do
            if i > 1 and ((i - 1) % buttonsPerRow ~= 0) then
                ImGui.SameLine()
            end
            if ImGui.Button(qa.name, ImVec2(btnWidth, 24)) then
                qa.action()
            end
        end
end
--#endregion

--#region TAB 02: Wrench Mode
-- TAB 02: Wrench Mode ======================================================
function UI.Tabs.Wrench(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== WRENCH MODE & DUAL ACTIONS ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Wrench Mode Header
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "\xef\x82\xad Wrench Mode:")
        ImGui.Spacing()

        local curPri = state.wrench_primary or "off"
        if curPri ~= "off" and curPri ~= "pull" and curPri ~= "kick" and curPri ~= "ban" then
            curPri = (state.pull and "pull") or (state.kick and "kick") or (state.ban and "ban") or "off"
            state.wrench_primary = curPri
        end

        -- 2-Column Layout
        if ImGui.Columns then
            ImGui.Columns(2, "wrench_columns", false)
            ImGui.SetColumnWidth(0, 150)
        end

        -- === KOLOM KIRI: PRIMARY ACTION (Klik Kiri) ===
        local chkOff, newOff = ImGui.Checkbox("Off##wr_pri_off", curPri == "off")
        if chkOff and newOff then
            state.wrench_primary = "off"
            state.pull = false; state.kick = false; state.ban = false
            save_config()
        end

        local chkPriPull, newPriPull = ImGui.Checkbox("Pull##wr_pri_pull", curPri == "pull")
        if chkPriPull and newPriPull then
            state.wrench_primary = "pull"
            state.pull = true; state.kick = false; state.ban = false
            save_config()
        end

        local chkPriKick, newPriKick = ImGui.Checkbox("Kick##wr_pri_kick", curPri == "kick")
        if chkPriKick and newPriKick then
            state.wrench_primary = "kick"
            state.kick = true; state.pull = false; state.ban = false
            save_config()
        end

        local chkPriBan, newPriBan = ImGui.Checkbox("World Ban##wr_pri_ban", curPri == "ban")
        if chkPriBan and newPriBan then
            state.wrench_primary = "ban"
            state.ban = true; state.pull = false; state.kick = false
            save_config()
        end

        -- === KOLOM KANAN: SECONDARY MODIFIER ACTION ===
        if ImGui.NextColumn then ImGui.NextColumn() end

        local chkSecEn, newSecEn = ImGui.Checkbox("Enable##wr_sec_en", state.wrench_sec_enabled == true)
        if chkSecEn then
            state.wrench_sec_enabled = newSecEn
            save_config()
        end

        ImGui.SameLine()
        local chkMouse, newMouse = ImGui.Checkbox("Use Mouse instead##wr_sec_mouse", state.wrench_use_mouse == true)
        if chkMouse then
            state.wrench_use_mouse = newMouse
            save_config()
        end

        local curSec = state.wrench_sec_action or "kick"

        local chkSecPull, newSecPull = ImGui.Checkbox("Pull##wr_sec_pull", curSec == "pull")
        if chkSecPull and newSecPull then
            state.wrench_sec_action = "pull"
            save_config()
        end

        local chkSecKick, newSecKick = ImGui.Checkbox("Kick##wr_sec_kick", curSec == "kick")
        if chkSecKick and newSecKick then
            state.wrench_sec_action = "kick"
            save_config()
        end

        local chkSecBan, newSecBan = ImGui.Checkbox("World Ban##wr_sec_ban", curSec == "ban")
        if chkSecBan and newSecBan then
            state.wrench_sec_action = "ban"
            save_config()
        end

        if ImGui.Columns then ImGui.Columns(1) end
        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Touch & Modal Actions:")
        ImGui.Spacing()

        local chkWrench, newWrench = ImGui.Checkbox("Wrench Touch Pull (Click / Touch in-world player)", state.wrench_touch_pull == true)
        if chkWrench then
            state.wrench_touch_pull = newWrench
            save_config()
        end

        local chkSModal, newSModal = ImGui.Checkbox("Show Modal Mode (View balance on action)", state.showmodal == true)
        if chkSModal then
            state.showmodal = newSModal
            save_config()
        end

        -- Hold F + Click Body -> Check Modal (Silent)
        local chkHF, newHF = ImGui.Checkbox("Hold [F] + Click Body -> Check Modal (Silent)##wrench_hold_f_modal", state.hold_f_check_modal ~= false)
        if chkHF then
            state.hold_f_check_modal = newHF
            save_config()
        end

        if is_developer() then
            local chkAltBl, newAltBl = ImGui.Checkbox("Hold [Alt] + Click Body -> Toggle APT Blacklist##wrench_alt_bl", state.alt_click_blacklist ~= false)
            if chkAltBl then
                state.alt_click_blacklist = newAltBl
                save_config()
            end
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Custom Wrench Messages:")
        ImGui.Spacing()

        ImGui.PushItemWidth(-1)
        ImGui.Text("Pull Message:")
        local _, newPM = ImGui.InputText("##pmsg", state.pull_msg or "", 80)
        if newPM then state.pull_msg = newPM end

        ImGui.Text("Kick Message:")
        local _, newKM = ImGui.InputText("##kmsg", state.kick_msg or "", 80)
        if newKM then state.kick_msg = newKM end
        ImGui.PopItemWidth()

        ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 1.0), "Tip: Use {name} to insert targeted player's name.")
        ImGui.Spacing()

        if ImGui.Button("Save Wrench Messages", ImVec2(180, 24)) then
            save_config()
            TextOverlay("`2[Wrench Messages] Saved Successfully!")
        end
end
--#endregion

--#region TAB 03: Auto Pull (APT)
-- TAB 03: Auto Pull (APT) ==================================================
function UI.Tabs.AutoPull(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== AUTO PULL (APT) & POSITIONS ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Master Checkbox
        local chkApt, newApt = ImGui.Checkbox("Master Enable Auto Pull (Tile Presence Scanner)", state.apt == true)
        if chkApt then
            state.apt = newApt
            TextOverlay("`w[Auto Pull] " .. (state.apt and "`2ON" or "`4OFF"))
            save_config()
        end

        local chkDel, newDel = ImGui.Checkbox("Toggle Mode Hotkey Enable (For Windows)", state.apt_toggle_mode ~= false)
        if chkDel then state.apt_toggle_mode = newDel; save_config() end

        local chkSoc, newSoc = ImGui.Checkbox("Social Portal Button Toggle (For Android)", state.apt_social_toggle ~= false)
        if chkSoc then state.apt_social_toggle = newSoc; save_config() end

        local chkAlt, newAlt = ImGui.Checkbox("Hold Mode Hotkey Enable", state.apt_hold_mode ~= false)
        if chkAlt then state.apt_hold_mode = newAlt; save_config() end

        local chkInst, newInst = ImGui.Checkbox("Instant Zero-Delay Mode (0ms Cooldown, 1ms Polling)", state.apt_instant_mode ~= false)
        if chkInst then state.apt_instant_mode = newInst; save_config() end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Min Modal Input
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Minimum Modal Limit (BGL):")
        ImGui.PushItemWidth(100)
        local _, newMin = ImGui.InputText("##aptminmodal", tostring(state.apt_min_modal or 0), 10)
        if newMin and tonumber(newMin) then
            state.apt_min_modal = math.max(0, tonumber(newMin))
        end
        ImGui.PopItemWidth()
        ImGui.SameLine()
        if (tonumber(state.apt_min_modal) or 0) > 0 then
            ImGui.TextColored(ImVec4(0.2, 1.0, 0.2, 1.0), "Active: " .. tostring(state.apt_min_modal) .. " BGL")
        else
            ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 1.0), "No Limit (Pull All)")
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Target Tile Positions 1 to 6
        local curWorld = GetSafeWorldName()
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Target Positions 1 - 6 (Current World: " .. curWorld .. "):")
        ImGui.Spacing()

        local availContentW = get_content_w()
        local btnH = get_btn_h(24)
        local colBtnW = math.max(75, math.floor((availContentW - 16) / 3))

        for i = 1, 6 do
            local pos = state.apt_positions and state.apt_positions[i]
            local posLabel = "Slot " .. i .. ": Not Set"
            local posColor = ImVec4(0.7, 0.4, 0.4, 1.0)
            if type(pos) == "table" and pos.x and pos.y then
                local pW = pos.world or curWorld
                local isMatch = (tostring(pW):upper() == tostring(curWorld):upper())
                posLabel = string.format("Slot %d: (%d, %d) [%s]", i, tonumber(pos.x) or 0, tonumber(pos.y) or 0, tostring(pW))
                posColor = isMatch and ImVec4(0.2, 1.0, 0.3, 1.0) or ImVec4(0.6, 0.6, 0.6, 1.0)
            end

            ImGui.TextColored(posColor, posLabel)
            if ImGui.Button("My Pos##" .. i, ImVec2(colBtnW, btnH)) then
                local ok, lp = pcall(GetLocal)
                if ok and lp and lp.pos then
                    local myX = math.floor(lp.pos.x / 32)
                    local myY = math.floor(lp.pos.y / 32)
                    set_apt_slot_pos(i, myX, myY, curWorld)
                    TextOverlay("`w[`2APT Pos " .. i .. "`w] Set to: `9(" .. myX .. ", " .. myY .. ")")
                end
            end
            ImGui.SameLine()
            if ImGui.Button("Touch##" .. i, ImVec2(colBtnW, btnH)) then
                state.apt_setting_slot = i
                TextOverlay("`w[`2Touch to Set Pos " .. i .. "`w] Tap any tile on screen!")
            end
            ImGui.SameLine()
            if ImGui.Button("Clear##" .. i, ImVec2(colBtnW, btnH)) then
                clear_apt_slot_pos(i)
                TextOverlay("`4[APT Pos " .. i .. "] Cleared.")
            end
            ImGui.Spacing()
        end

        ImGui.Spacing()
        if ImGui.Button("Reset All 6 Positions", ImVec2(availContentW, get_btn_h(26))) then
            clear_all_apt_positions()
            TextOverlay("`4All 6 APT positions reset.")
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Blacklist Section (Dropdown / Combo UI)
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Auto Pull Blacklist Manager:")
        local bList = get_blacklisted_uids()
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "Blocked UserIDs (" .. #bList .. "):")
        
        if #bList == 0 then
            ImGui.TextColored(ImVec4(0.5, 0.5, 0.5, 1.0), "No UIDs currently blacklisted.")
            UI.SelectedBlacklistUID = nil
        else
            local curSelectedUID = UI.SelectedBlacklistUID
            local foundSelected = false
            for _, uid in ipairs(bList) do
                if uid == curSelectedUID then
                    foundSelected = true
                    break
                end
            end
            if not foundSelected then
                curSelectedUID = bList[1]
                UI.SelectedBlacklistUID = curSelectedUID
            end

            local curName = get_name_for_uid(curSelectedUID)
            local comboPreview = "@" .. curName .. " (UID: " .. tostring(curSelectedUID) .. ")"
            local remBtnW = (UI_PLATFORM and UI_PLATFORM.is_android) and 140 or 120
            local comboW = math.max(140, availContentW - remBtnW - 10)
            ImGui.PushItemWidth(comboW)
            if ImGui.BeginCombo("##blCombo", comboPreview) then
                for _, bUID in ipairs(bList) do
                    local isSelected = (curSelectedUID == bUID)
                    local bName = get_name_for_uid(bUID)
                    local label = "@" .. bName .. " (UID: " .. tostring(bUID) .. ")"
                    if ImGui.Selectable(label, isSelected) then
                        UI.SelectedBlacklistUID = bUID
                        curSelectedUID = bUID
                    end
                end
                ImGui.EndCombo()
            end
            ImGui.PopItemWidth()

            ImGui.SameLine()
            if ImGui.Button("Remove Selected", ImVec2(remBtnW, btnH)) then
                if curSelectedUID then
                    if type(state.apt_blacklist) == "table" then
                        state.apt_blacklist[curSelectedUID] = nil
                        state.apt_blacklist[tostring(curSelectedUID)] = nil
                    end
                    if type(state.apt_blacklist_names) == "table" then
                        state.apt_blacklist_names[curSelectedUID] = nil
                        state.apt_blacklist_names[tostring(curSelectedUID)] = nil
                    end
                    save_config()
                    TextOverlay("`4Removed UID " .. curSelectedUID .. " from blacklist.")
                    UI.SelectedBlacklistUID = nil
                end
            end
        end

        ImGui.Spacing()
        -- Baris 1: Input UID + Add UID Button (Pas memenuhi lebar)
        local addBtnW = 90
        local inputUIDW = math.max(120, availContentW - addBtnW - 10)
        ImGui.PushItemWidth(inputUIDW)
        local _, valNewUID = ImGui.InputText("##newbluid", tostring(UI.NewBlacklistUID or ""), 20)
        if valNewUID then UI.NewBlacklistUID = valNewUID end
        ImGui.PopItemWidth()
        ImGui.SameLine()
        if ImGui.Button("Add UID", ImVec2(addBtnW, btnH)) then
            local targetUID = tonumber(UI.NewBlacklistUID)
            if targetUID and targetUID > 0 then
                if type(state.apt_blacklist) ~= "table" then state.apt_blacklist = {} end
                state.apt_blacklist[targetUID] = true
                local foundName = get_name_for_uid(targetUID)
                save_config()
                TextOverlay("`2Added @" .. foundName .. " (UID: " .. targetUID .. ") to blacklist.")
                UI.NewBlacklistUID = ""
            else
                TextOverlay("`4Please enter a valid numeric UID.")
            end
        end

        -- Baris 2: Blacklist World Dialog + Clear All Button
        local clearAllW = 90
        local blWorldW = math.max(160, availContentW - clearAllW - 10)
        if ImGui.Button("Blacklist Player in World##btn_bl_world", ImVec2(blWorldW, btnH)) then
            ShowAPTBlacklistDialog()
        end
        ImGui.SameLine()
        if ImGui.Button("Clear All", ImVec2(clearAllW, btnH)) then
            state.apt_blacklist = {}
            UI.SelectedBlacklistUID = nil
            save_config()
            TextOverlay("`4All blacklist cleared.")
        end
end
--#endregion

--#region TAB 04: Hotkey Settings
-- TAB 04: Hotkey Settings ==================================================
function UI.Tabs.Hotkeys(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== HOTKEY CONFIGURATION & BINDINGS ===")
        ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "Atur semua tombol hotkey proxy sesuai selera kamu.")
        ImGui.Separator()
        ImGui.Spacing()

        local function render_hotkey_combo(label, desc, state_key, default_vk)
            local current_vk = tonumber(state[state_key]) or default_vk
            local current_name = get_hotkey_name_by_vk(current_vk)
            ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), label)
            ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 1.0), "Fungsi: " .. desc)
            ImGui.PushItemWidth(160)
            if ImGui.BeginCombo("##hk_combo_" .. state_key, current_name) then
                for _, hk in ipairs(HOTKEY_LIST) do
                    local is_selected = (hk.vk == current_vk)
                    if ImGui.Selectable(hk.name .. "##opt_" .. state_key .. "_" .. hk.vk, is_selected) then
                        state[state_key] = hk.vk
                        save_config()
                        TextOverlay("`2[Hotkey] " .. label .. " set to " .. hk.name)
                    end
                end
                ImGui.EndCombo()
            end
            ImGui.PopItemWidth()
            ImGui.Spacing()
        end

        render_hotkey_combo("Toggle UI Menu Hotkey", "Membuka / Menutup tampilan menu proxy ImGui ini", "hotkey_toggle_ui", 112)
        render_hotkey_combo("Toggle Auto Spammer Hotkey", "Mengaktifkan / Mematikan loop pesan Auto Spammer", "hotkey_toggle_spam", 220)
        local chkCmpHk, newCmpHk = ImGui.Checkbox("Enable Consume Champagne Hotkey##hk_cmp_toggle", state.consume_champ_hotkey == true)
        if chkCmpHk then
            state.consume_champ_hotkey = newCmpHk
            save_config()
            local hkName = get_hotkey_name_by_vk(tonumber(state.hotkey_consume_champ) or 122)
            TextOverlay(state.consume_champ_hotkey and ("`2Consume Champagne Hotkey ON `w[" .. hkName .. "]") or "`4Consume Champagne Hotkey OFF")
        end
        render_hotkey_combo("Consume Champagne Hotkey", "Minum 1 Champagne saat tombol ditekan (aktif jika /cmp ON)", "hotkey_consume_champ", 122)
        -- [DEVELOPER GATE] Hotkey APT hanya tampil untuk Developer resmi
        if is_developer() then
            render_hotkey_combo("Toggle Auto Pull (APT) Hotkey (For Windows)", "Mengaktifkan / Mematikan Master Mode Auto Pull", "hotkey_toggle_apt", 46)
            local chkSocSet, newSocSet = ImGui.Checkbox("Social Portal Button as Auto Pull Toggle (For Android)##hk_soc_toggle", state.apt_social_toggle ~= false)
            if chkSocSet then
                state.apt_social_toggle = newSocSet
                save_config()
                TextOverlay("`w[Social Portal Toggle] " .. (state.apt_social_toggle and "`2Enabled (For Android)" or "`4Disabled"))
            end
            render_hotkey_combo("Hold Auto Pull (APT) Hotkey", "Menahan pemindaian & efek penarikan pemain secara real-time", "hotkey_hold_apt", 164)
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "Shortcut Modifier Keys (+ Left Click):")
        ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "Tahan tombol ini sambil klik kiri pada player / tile di game:")
        ImGui.Spacing()

        render_hotkey_combo("Check Modal Modifier (+ Click Body)", "Tahan tombol ini lalu klik badan player untuk cek modal diam-diam", "hotkey_check_modal", 70)
        if is_developer() then
            render_hotkey_combo("APT Blacklist Modifier (+ Click Body)", "Tahan tombol ini lalu klik badan player untuk toggle blacklist Auto Pull", "hotkey_apt_blacklist", 164)
        end
        render_hotkey_combo("Fast Kick Modifier (+ Click)", "Tahan tombol ini lalu klik player untuk kick instan", "hotkey_fast_kick", 164)
        render_hotkey_combo("Fast Teleport Modifier (+ Click)", "Tahan tombol ini lalu klik tile untuk pathfind teleport instan", "hotkey_fast_tp", 160)
        render_hotkey_combo("Remote Loot Modifier (+ Click)", "Tahan tombol ini lalu klik tile untuk ambil item jarak jauh", "hotkey_remote_loot", 162)
end
--#endregion

--#region TAB 05: Owned World
-- TAB 05: Owned World ======================================================
function UI.Tabs.World(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== OWNED WORLDS ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Info panel: Current World + posisi X/Y
        local lp = GetSafeLocal()
        local curW = GetSafeWorldName():upper()
        local posX, posY = 0, 0
        if lp and lp.pos and lp.pos.x and lp.pos.y then
            posX = math.floor(lp.pos.x / 32)
            posY = math.floor(lp.pos.y / 32)
        elseif lp and lp.posx and lp.posy then
            posX = math.floor(lp.posx / 32)
            posY = math.floor(lp.posy / 32)
        end
        ImGui.TextColored(ImVec4(0.6, 0.85, 1.0, 1.0), "Current World : " .. curW)
        ImGui.TextColored(ImVec4(0.6, 0.85, 1.0, 1.0), "Position      : X " .. posX .. "  |  Y " .. posY)
        ImGui.Spacing()

        -- Baris aksi: Refresh + filter
        if ImGui.Button("Refresh List", ImVec2(120, 26)) then
            request_my_worlds()
        end
        if myWorlds.fetching then
            ImGui.SameLine()
            ImGui.TextColored(ImVec4(1.0, 0.8, 0.2, 1.0), "Fetching...")
        end
        ImGui.Spacing()

        ImGui.PushItemWidth(200)
        local chgF, newF = ImGui.InputText("##worldfilter", myWorlds.filter or "", 24)
        if chgF then myWorlds.filter = newF end
        ImGui.PopItemWidth()
        ImGui.SameLine()
        ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 1.0), "(filter)")

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        if #myWorlds.list == 0 then
            ImGui.TextColored(ImVec4(1.0, 0.4, 0.4, 1.0), "No worlds loaded.")
            ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "Press 'Refresh List' to load your worlds.")
        else
            ImGui.Text("Worlds: " .. #myWorlds.list)
            ImGui.Spacing()
            -- List scrollable tombol world; klik = langsung warp
            ImGui.BeginChild("WorldListScroll", ImVec2(0, 0), true)
            local flt = (myWorlds.filter or ""):lower()
            local btnW = math.floor(110 * UI_PLATFORM.scale)
            local btnH = math.floor(28 * UI_PLATFORM.scale)
            local winW = (ImGui.GetWindowWidth and ImGui.GetWindowWidth()) or 460
            local perRow = math.max(1, math.floor((winW - 20) / (btnW + 6)))
            local col = 0
            for _, wname in ipairs(myWorlds.list) do
                if flt == "" or wname:lower():find(flt, 1, true) then
                    if col > 0 then ImGui.SameLine() end
                    if ImGui.Button(wname .. "##myworld_" .. wname, ImVec2(btnW, btnH)) then
                        warp_to_world(wname)
                    end
                    col = col + 1
                    if col >= perRow then col = 0 end
                end
            end
            ImGui.EndChild()
        end
end
--#endregion

--#region TAB 06: Game Mode
-- TAB 06: Game Mode ========================================================
function UI.Tabs.GameModes(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== GAME MODE ===")
        ImGui.Separator()
        ImGui.Spacing()

        local hkCmpName = get_hotkey_name_by_vk(tonumber(state.hotkey_consume_champ) or 122)
        local chkCmpGM, newCmpGM = ImGui.Checkbox("Consume Champagne Hotkey##gm_cmp_toggle", state.consume_champ_hotkey == true)
        if chkCmpGM then
            state.consume_champ_hotkey = newCmpGM
            save_config()
            TextOverlay(state.consume_champ_hotkey and ("`2Consume Champagne Hotkey ON `w[" .. hkCmpName .. "]") or "`4Consume Champagne Hotkey OFF")
        end

        local chkSSpin, newSSpin = ImGui.Checkbox("Short Spin Mode", state.shortspin == true)
        if chkSSpin then
            state.shortspin = newSSpin
            TextOverlay("`w[Short Spin] " .. (state.shortspin and "`2ON" or "`4OFF"))
            save_config()
        end

        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Real Number Position:")
        local curPos = (state.spin_position == "right") and "Right : [GAME] (NUM)" or "Left : (NUM) [GAME]"
        ImGui.PushItemWidth(220)
        if ImGui.BeginCombo("##spinposcombo", curPos) then
            if ImGui.Selectable("Left : (NUM) [GAME]", state.spin_position ~= "right") then
                state.spin_position = "left"
                save_config()
            end
            if ImGui.Selectable("Right : [GAME] (NUM)", state.spin_position == "right") then
                state.spin_position = "right"
                save_config()
            end
            ImGui.EndCombo()
        end
        ImGui.PopItemWidth()

        ImGui.Spacing()
        local chkMultiTag, newMultiTag = ImGui.Checkbox("Multiplier Tag (Bubble)##multi_tag_toggle", state.multiplier_tag_enabled ~= false)
        if chkMultiTag then
            state.multiplier_tag_enabled = newMultiTag
            save_config()
        end
        if state.multiplier_tag_enabled ~= false then
            ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Custom Text:")
            ImGui.PushItemWidth(220)
            local chgMultiTxt, newMultiTxt = ImGui.InputText("##multi_tag_txt", state.multiplier_tag_text ~= nil and state.multiplier_tag_text or "`4HOKI DOANG!", 64)
            if chgMultiTxt then
                state.multiplier_tag_text = newMultiTxt
                if schedule_save_config then schedule_save_config() else save_config() end
            end
            ImGui.PopItemWidth()
            ImGui.SameLine()
            if ImGui.Button("Reset##multi_tag_rst", ImVec2(60, 0)) then
                state.multiplier_tag_text = "`4HOKI DOANG!"
                state.multiplier_tag_emote = "(troll)"
                save_config()
            end

            ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Emote:")
            local curEmote = (state.multiplier_tag_emote ~= nil and state.multiplier_tag_emote ~= "") and state.multiplier_tag_emote or "(troll)"
            ImGui.PushItemWidth(220)
            if ImGui.BeginCombo("##multi_tag_emote", curEmote) then
                if ImGui.Selectable("None", curEmote == "None") then
                    state.multiplier_tag_emote = "None"
                    save_config()
                end
                for _, em in ipairs(EMOJI_VALUES) do
                    if ImGui.Selectable(em, curEmote == em) then
                        state.multiplier_tag_emote = em
                        save_config()
                    end
                end
                ImGui.EndCombo()
            end
            ImGui.PopItemWidth()
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        local function ResetModes()
            state.allgames = false; state.reme = false; state.qeme = false; state.leme = false; state.sleme = false
            state.lewa6 = false; state.lewa7 = false; state.lemeagus = false; state.lemeagus3 = false
        end

        -- ALL Games (REME, LEME, QEME)
        local chkAll, newAll = ImGui.Checkbox("ALL Games Mode (REME, LEME, QEME)", state.allgames == true)
        if chkAll then
            ResetModes()
            state.allgames = newAll
            notify_game_mode("All Games", state.allgames)
            save_config()
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Reme
        local chkReme, newReme = ImGui.Checkbox("Reme Mode", state.reme == true)
        if chkReme then
            ResetModes()
            state.reme = newReme
            notify_game_mode("Reme", state.reme)
            save_config()
        end

        -- Qeme
        local chkQeme, newQeme = ImGui.Checkbox("Qeme Mode", state.qeme == true)
        if chkQeme then
            ResetModes()
            state.qeme = newQeme
            notify_game_mode("Qeme", state.qeme)
            save_config()
        end

        -- Leme
        local chkLeme, newLeme = ImGui.Checkbox("Leme Mode", state.leme == true)
        if chkLeme then
            ResetModes()
            state.leme = newLeme
            notify_game_mode("Leme", state.leme)
            save_config()
        end

        -- Sleme (X5)
        local chkSleme, newSleme = ImGui.Checkbox("Leme Super (X5) Mode", state.sleme == true)
        if chkSleme then
            ResetModes()
            state.sleme = newSleme
            notify_game_mode("Sleme", state.sleme)
            save_config()
        end

        -- Lewa X6
        local chkL6, newL6 = ImGui.Checkbox("Lewa X6 Mode", state.lewa6 == true)
        if chkL6 then
            ResetModes()
            state.lewa6 = newL6
            notify_game_mode("Lewa X6", state.lewa6)
            save_config()
        end

        -- Lewa X7
        local chkL7, newL7 = ImGui.Checkbox("Lewa X7 Mode", state.lewa7 == true)
        if chkL7 then
            ResetModes()
            state.lewa7 = newL7
            notify_game_mode("Lewa X7", state.lewa7)
            save_config()
        end

        -- Leme Agus
        local chkAgus, newAgus = ImGui.Checkbox("Leme Agus (2 Auto)", state.lemeagus == true)
        if chkAgus then
            ResetModes()
            state.lemeagus = newAgus
            notify_game_mode("Leme Agus", state.lemeagus)
            save_config()
        end

        -- Leme Agus 3
        local chkAgus3, newAgus3 = ImGui.Checkbox("Leme Agus 3 (2 3 Auto)", state.lemeagus3 == true)
        if chkAgus3 then
            ResetModes()
            state.lemeagus3 = newAgus3
            notify_game_mode("Leme Agus 3", state.lemeagus3)
            save_config()
        end

        ImGui.Spacing()
        if ImGui.Button("Turn OFF All Game Modes", ImVec2(200, 24)) then
            ResetModes()
            notify_game_mode("All Games", false)
            save_config()
        end
end
--#endregion

--#region TAB 07: Calculator
-- TAB 07: Calculator =======================================================
function UI.Tabs.Calculator(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== HELL CALCULATOR ===")
        ImGui.Separator()
        ImGui.Spacing()

        local csc = math.max(1.0, (UI_PLATFORM and UI_PLATFORM.scale) or 1.0)
        local btnW = math.floor(56 * csc)
        local btnH = math.floor(36 * csc)
        local gapX = 6

        local function evalCalcExpr(raw)
            local expr = tostring(raw or ""):gsub("%s+", "")
            if expr == "" then return nil, "Enter expression..." end
            local normalized = expr:gsub("[xX×]", "*"):gsub("÷", "/")
            if normalized:find("[^%d%+%-%*/%%%.%(%)]") then
                return nil, "Invalid character"
            end
            normalized = normalized:gsub("(%d+%.?%d*)%%([^%d%.])", "(%1/100)%2"):gsub("(%d+%.?%d*)%%$", "(%1/100)")
            local fn = load("return (" .. normalized .. ")", "calc", "t", {})
            if not fn then return nil, "Syntax error" end
            local ok, val = pcall(fn)
            if not ok or type(val) ~= "number" or val ~= val or val == math.huge or val == -math.huge then
                return nil, "Math error"
            end
            if math.abs(val - math.floor(val + 0.5)) < 1e-9 and math.abs(val) < 1e15 then
                return string.format("%.0f", val), nil
            end
            return (string.format("%.6f", val):gsub("0+$", ""):gsub("%.$", "")), nil
        end

        ImGui.PushItemWidth(-1)
        local inpChanged, newExpr = ImGui.InputTextWithHint("##hell_calc_input", "Type math (e.g. 250*20)...", UI.CalcInput or "", 128)
        if inpChanged then UI.CalcInput = newExpr end
        ImGui.PopItemWidth()

        local resDisplay = (UI.CalcResult ~= nil) and tostring(UI.CalcResult) or "Ready"
        local isErr = resDisplay:find("error") or resDisplay:find("Invalid")
        local resColor = isErr and ImVec4(1.0, 0.35, 0.35, 1.0) or ImVec4(0.35, 1.0, 0.55, 1.0)
        ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "Result:")
        ImGui.SameLine()
        ImGui.TextColored(resColor, resDisplay)
        ImGui.Spacing()

        local hasStyle = (type(ImGui.PushStyleColor) == "function" and type(ImGui.PopStyleColor) == "function" and ImGui.Col and ImGui.Col.Button)
        local colClear = ImVec4(0.75, 0.22, 0.22, 0.85)
        local colDel   = ImVec4(0.78, 0.45, 0.15, 0.85)
        local colOp    = ImVec4(0.18, 0.45, 0.78, 0.85)
        local colEq    = ImVec4(0.18, 0.68, 0.32, 0.90)

        local rows = {
            { { "AC", "CLR", colClear }, { "DEL", "DEL", colDel }, { "%", "%", colOp }, { "/", "/", colOp } },
            { { "7", "7" }, { "8", "8" }, { "9", "9" }, { "x", "*", colOp } },
            { { "4", "4" }, { "5", "5" }, { "6", "6" }, { "-", "-", colOp } },
            { { "1", "1" }, { "2", "2" }, { "3", "3" }, { "+", "+", colOp } },
            { { "0", "0" }, { "00", "00" }, { ".", "." }, { "=", "EQ", colEq } },
        }
        for rIdx, row in ipairs(rows) do
            for cIdx, cell in ipairs(row) do
                local lbl, act, col = cell[1], cell[2], cell[3]
                if cIdx > 1 then ImGui.SameLine(0, gapX) end
                if hasStyle and col then ImGui.PushStyleColor(ImGui.Col.Button, col) end
                local clicked = ImGui.Button(lbl .. "##hcalc_" .. rIdx .. "_" .. cIdx, ImVec2(btnW, btnH))
                if hasStyle and col then ImGui.PopStyleColor() end
                if clicked then
                    if act == "CLR" then
                        UI.CalcInput = ""
                        UI.CalcResult = nil
                        UI.CalcLastExpr = nil
                    elseif act == "DEL" then
                        UI.CalcInput = string.sub(UI.CalcInput or "", 1, -2)
                    elseif act == "EQ" then
                        local outStr, errMsg = evalCalcExpr(UI.CalcInput)
                        if outStr then
                            UI.CalcLastExpr = UI.CalcInput
                            UI.CalcResult = outStr
                            UI.CalcLogs = UI.CalcLogs or {}
                            table.insert(UI.CalcLogs, 1, { expr = UI.CalcInput, res = outStr })
                            if #UI.CalcLogs > 20 then table.remove(UI.CalcLogs) end
                        else
                            UI.CalcResult = errMsg
                        end
                    else
                        UI.CalcInput = (UI.CalcInput or "") .. act
                    end
                end
            end
        end

        ImGui.Spacing()
        local sayW = math.floor(115 * csc)
        local clrHistW = math.floor(115 * csc)
        local actH = math.floor(26 * csc)
        if UI.CalcResult ~= nil and UI.CalcLastExpr then
            if ImGui.Button("Say Result##hcalc_say", ImVec2(sayW, actH)) then
                local msg = string.format("`b[`cCalcu`b]: `9%s `4= `2%s", tostring(UI.CalcLastExpr), tostring(UI.CalcResult))
                SendPacket(2, "action|input\ntext|" .. msg)
                LogToConsole(msg)
            end
            ImGui.SameLine(0, gapX)
        end
        if ImGui.Button("Clear History##hcalc_clrh", ImVec2(clrHistW, actH)) then
            UI.CalcLogs = {}
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Recent Calculations (Click to reuse):")
        ImGui.BeginChild("HellCalcHistory", ImVec2(0, math.floor(110 * csc)), true)
        if not UI.CalcLogs or #UI.CalcLogs == 0 then
            ImGui.TextColored(ImVec4(0.5, 0.5, 0.5, 1.0), "No calculations yet.")
        else
            for idx, entry in ipairs(UI.CalcLogs) do
                local lineText = type(entry) == "table" and (entry.expr .. " = " .. entry.res) or tostring(entry)
                if ImGui.Selectable(idx .. ". " .. lineText .. "##hcl_" .. idx, false) and type(entry) == "table" then
                    UI.CalcInput = entry.res
                end
            end
        end
        ImGui.EndChild()
end
--#endregion

--#region TAB 08: Locks & Bank
-- TAB 08: Locks & Bank =====================================================
function UI.Tabs.Locks(nodeDefaultOpen)
        sync_local_bank_balance(false)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== LOCKS & BANK MANAGEMENT ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- ==========================================
        -- 1. BANK SYSTEM (ATM & BALANCES)
        -- ==========================================
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "\xef\x80\x9c Bank System (Live Balance):")
        ImGui.Spacing()

        -- Live Status & Sync
        pcall(ImGui.AlignTextToFramePadding)
        if state.bank_bgl and state.bank_bgl > 0 then
            ImGui.TextColored(ImVec4(0.4, 0.95, 0.5, 1.0), string.format("Saldo Bank : %s BGL", tostring(state.bank_bgl)))
        else
            ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "Saldo Bank : 0 BGL")
        end
        local bankSc = (UI_PLATFORM and UI_PLATFORM.scale) or 1.0
        ImGui.SameLine()
        if ImGui.Button("Sync Balance##btn_sync_bank", ImVec2(math.floor(110 * bankSc), math.floor(24 * bankSc))) then
            sync_local_bank_balance(true)
            TextOverlay("`e[Bank] `wSyncing bank balance...")
        end

        local total_bp_bgl = (getItemCount(11550) * 100) + getItemCount(7188)
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), string.format("Saldo Tas  : %d BGL (%d Black, %d BGL)", total_bp_bgl, getItemCount(11550), getItemCount(7188)))

        if UI.BankWarningMsg and UI.BankWarningMsg ~= "" then
            ImGui.TextColored(ImVec4(1.0, 0.35, 0.35, 1.0), "* " .. UI.BankWarningMsg)
        end

        ImGui.Spacing()

        -- Withdraw Row
        ImGui.PushItemWidth(math.floor(70 * bankSc))
        local _, wdVal = ImGui.InputText("##bgl_wd_amt", tostring(UI.WithdrawBGLCount or ""), 6)
        if wdVal then
            if wdVal:find("%D") then
                UI.BankWarningMsg = "Hanya angka yang diperbolehkan!"
            elseif UI.BankWarningMsg == "Hanya angka yang diperbolehkan!" then
                UI.BankWarningMsg = ""
            end
            UI.WithdrawBGLCount = wdVal:gsub("%D", "")
        end
        ImGui.PopItemWidth()
        ImGui.SameLine()
        if ImGui.Button("Withdraw BGL", ImVec2(math.floor(115 * bankSc), math.floor(24 * bankSc))) then
            local amt = tonumber(UI.WithdrawBGLCount)
            if amt and amt > 0 then
                UI.BankWarningMsg = ""
                SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. amt .. "\n")
                if state.bank_bgl and state.bank_bgl >= amt then
                    state.bank_bgl = state.bank_bgl - amt
                end
                TextOverlay("`wWithdraw `2" .. amt .. " `eBGL")
                UI.WithdrawBGLCount = ""
                RunThread(function()
                    Sleep(500)
                    sync_local_bank_balance(true)
                end)
            else
                UI.BankWarningMsg = "Masukkan jumlah nominal withdraw yang valid!"
            end
        end
        ImGui.SameLine()
        if ImGui.Button("Withdraw All", ImVec2(math.floor(105 * bankSc), math.floor(24 * bankSc))) then
            local amt = tonumber(state.bank_bgl) or 0
            if amt > 0 then
                UI.BankWarningMsg = ""
                SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. amt .. "\n")
                state.bank_bgl = 0
                TextOverlay("`wWithdraw All `2" .. amt .. " `eBGL")
                RunThread(function()
                    Sleep(500)
                    sync_local_bank_balance(true)
                end)
            else
                UI.BankWarningMsg = ""
                state.wd_all_pending = true
                state.wd_all_req_time = os.clock()
                TextOverlay("`e[Bank] `wSyncing balance & withdrawing all BGL...")
                sync_local_bank_balance(true)
                RunThread(function()
                    Sleep(1200)
                    if state.wd_all_pending then
                        state.wd_all_pending = false
                        local curAmt = tonumber(state.bank_bgl) or 0
                        if curAmt > 0 then
                            SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. curAmt .. "\n")
                            state.bank_bgl = 0
                            TextOverlay("`wWithdraw All `2" .. curAmt .. " `eBGL")
                        else
                            TextOverlay("`4[Bank] `wSaldo bank kamu kosong (0 BGL)!")
                        end
                    end
                end)
            end
        end

        -- Deposit Row
        ImGui.PushItemWidth(math.floor(70 * bankSc))
        local _, dpVal = ImGui.InputText("##bgl_dp_amt", tostring(UI.DepositBGLCount or ""), 6)
        if dpVal then
            if dpVal:find("%D") then
                UI.BankWarningMsg = "Hanya angka yang diperbolehkan!"
            elseif UI.BankWarningMsg == "Hanya angka yang diperbolehkan!" then
                UI.BankWarningMsg = ""
            end
            UI.DepositBGLCount = dpVal:gsub("%D", "")
        end
        ImGui.PopItemWidth()
        ImGui.SameLine()
        if ImGui.Button("Deposit BGL", ImVec2(math.floor(115 * bankSc), math.floor(24 * bankSc))) then
            local amt = tonumber(UI.DepositBGLCount)
            if amt and amt > 0 then
                local total_in_bp = (getItemCount(11550) * 100) + getItemCount(7188)
                if amt > total_in_bp then
                    UI.BankWarningMsg = "BGL di tas tidak cukup! (Punya: " .. total_in_bp .. " BGL)"
                else
                    UI.BankWarningMsg = ""
                    SendPacket(2, "action|dialog_return\ndialog_name|bank_deposit\nbgl_count|" .. amt .. "\n")
                    if state.bank_bgl then
                        state.bank_bgl = state.bank_bgl + amt
                    end
                    TextOverlay("`wDeposit `2" .. amt .. " `eBGL")
                    UI.DepositBGLCount = ""
                    RunThread(function()
                        Sleep(500)
                        sync_local_bank_balance(true)
                    end)
                end
            else
                UI.BankWarningMsg = "Masukkan jumlah nominal deposit yang valid!"
            end
        end
        ImGui.SameLine()
        if ImGui.Button("Deposit All", ImVec2(math.floor(105 * bankSc), math.floor(24 * bankSc))) then
            local total_in_bp = (getItemCount(11550) * 100) + getItemCount(7188)
            if total_in_bp > 0 then
                UI.BankWarningMsg = ""
                SendPacket(2, "action|dialog_return\ndialog_name|bank_deposit\nbgl_count|" .. total_in_bp .. "\n")
                if state.bank_bgl then
                    state.bank_bgl = state.bank_bgl + total_in_bp
                end
                TextOverlay("`wDeposit All `2" .. total_in_bp .. " `eBGL")
                RunThread(function()
                    Sleep(500)
                    sync_local_bank_balance(true)
                end)
            else
                UI.BankWarningMsg = "Tidak ada BGL atau Black di backpack!"
            end
        end

        ImGui.Spacing()
end
--#endregion

--#region TAB 09: Telephone
-- TAB 09: Telephone ========================================================
function UI.Tabs.Telephone(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== TELEPHONE SERVICES & DELIVERY ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- ==========================================
        -- 1. AUTOMATION TOGGLES
        -- ==========================================
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "\xef\x82\x95 Auto Telephone Actions:")
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 1.0), "(Auto-execute ketika dialog Telephone muncul)")
        ImGui.Spacing()

        local chkCBGL, newCBGL = ImGui.Checkbox("Auto Fast Change to BGL (/cbgl)", state.cbgl == true)
        if chkCBGL then
            state.cbgl = newCBGL
            TextOverlay("`2" .. (state.cbgl and "Enabled" or "Disabled") .. " `0Fast Change BGL")
            save_config()
        end

        local chkChamp1, newChamp1 = ImGui.Checkbox("Auto Buy Champagne Use DL (/am)", state.buycemp == true)
        if chkChamp1 then
            state.buycemp = newChamp1
            TextOverlay("`2" .. (state.buycemp and "Enabled" or "Disabled") .. " `9Buy `cChamp")
            save_config()
        end

        local chkChamp2, newChamp2 = ImGui.Checkbox("Auto Buy Champagne Use Bgems (/ab)", state.buycemp2 == true)
        if chkChamp2 then
            state.buycemp2 = newChamp2
            TextOverlay("`2" .. (state.buycemp2 and "Enabled" or "Disabled") .. " `9Buy `cChamp Bgems")
            save_config()
        end

        local chkBuyBGL, newBuyBGL = ImGui.Checkbox("Beli BGL via Gems - Klik Telephone (/buybgl)", state.buybgl_gems == true)
        if chkBuyBGL then
            state.buybgl_gems = newBuyBGL
            LogToConsole("`4[TeamHELL Proxy]: `wBeli BGL via Gems is now " ..
                (state.buybgl_gems and "`2Enabled" or "`4Disabled"))
            save_config()
        end

        local chkBuyDL, newBuyDL = ImGui.Checkbox("Beli DL via Gems - Klik Telephone (/buydl)", state.buydl_gems == true)
        if chkBuyDL then
            state.buydl_gems = newBuyDL
            LogToConsole("`4[TeamHELL Proxy]: `wBeli DL via Gems is now " ..
                (state.buydl_gems and "`2Enabled" or "`4Disabled"))
            save_config()
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- ==========================================
        -- 2. BULK CHAMPAGNE PURCHASE
        -- ==========================================
        local raw_bgl   = getItemCount(7188)
        local raw_black = getItemCount(11550)
        local total_bgl = (raw_black * 100) + raw_bgl
        local champ_item_info = pcall(GetItemByName, "Champagne") and GetItemByName("Champagne")
        local champ_id = (champ_item_info and champ_item_info.id) or 17062
        local current_champ = getItemCount(champ_id)

        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "\xef\x80\xa0 Bulk Champagne Purchase:")
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.4, 0.95, 0.5, 1.0),  string.format("  BGL in Backpack      : %d BGL (Min. 20)", total_bgl))
        ImGui.TextColored(ImVec4(0.9, 0.7, 0.2, 1.0),   string.format("  Champagne in Backpack: %d pcs", current_champ))
        ImGui.Spacing()

        if ImGui.Button("Buy 100 Champagne (20 BGL)##btn_buy100_champ_tel", ImVec2(240, 24)) then
            if total_bgl >= 20 then
                suppress_telephone_dialog_until = os.clock() + 3.0
                suppress_infobox_dialog_until = os.clock() + 3.0
                if raw_bgl < 20 and raw_black > 0 then
                    RunThread(function()
                        SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
                        Sleep(200)
                        local tel = find_nearest_telephone()
                        local tx = tel and tel.x or 47
                        local ty = tel and tel.y or 24
                        SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|53785|\nx|" .. tx .. "|\ny|" .. ty .. "|\nbuttonClicked|getchamp3")
                        TextOverlay("`9Success `1BUY `9100 Champ `e(20 BGL)")
                        local playerName = GetSafeLocalName and GetSafeLocalName() or "Unknown"
                        Webhuk(webhook.champ, "Proxy TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** Bought 100 Champagne using `e20 BGL`w\n**Time:** " .. os.date("%I:%M %p"))
                    end)
                else
                    local tel = find_nearest_telephone()
                    local tx = tel and tel.x or 47
                    local ty = tel and tel.y or 24
                    SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|53785|\nx|" .. tx .. "|\ny|" .. ty .. "|\nbuttonClicked|getchamp3")
                    TextOverlay("`9Success `1BUY `9100 Champ `e(20 BGL)")
                    local playerName = GetSafeLocalName and GetSafeLocalName() or "Unknown"
                    Webhuk(webhook.champ, "Proxy TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** Bought 100 Champagne using `e20 BGL`w\n**Time:** " .. os.date("%I:%M %p"))
                end
            else
                TextOverlay("`4[Fail] `wKamu butuh minimal 20 BGL di backpack! (Tersedia: " .. total_bgl .. " BGL)")
            end
        end
end
--#endregion

--#region TAB 10: Custom Drop
-- TAB 10: Custom Drop ======================================================
function UI.Tabs.CustomDrop(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== CUSTOM DROP ALIAS MANAGER ===")
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextWrapped("Atur perintah shortcut kustom untuk drop lock tanpa perlu mengetik /dw, /dd, /db, /di.")
        ImGui.Spacing()

        -- Input custom aliases
        ImGui.PushItemWidth(120)
        local _, w1 = ImGui.InputText("WL Drop Command##dw", UI.CustomAliasInput.wl or getCurrentDropCmd("dw"), 10)
        UI.CustomAliasInput.wl = cleanCmdInput(w1)

        local _, w2 = ImGui.InputText("DL Drop Command##dd", UI.CustomAliasInput.dl or getCurrentDropCmd("dd"), 10)
        UI.CustomAliasInput.dl = cleanCmdInput(w2)

        local _, w3 = ImGui.InputText("BGL Drop Command##db", UI.CustomAliasInput.bgl or getCurrentDropCmd("db"), 10)
        UI.CustomAliasInput.bgl = cleanCmdInput(w3)

        local _, w4 = ImGui.InputText("Black GL Drop Command##di", UI.CustomAliasInput.bglk or getCurrentDropCmd("di"), 10)
        UI.CustomAliasInput.bglk = cleanCmdInput(w4)
        ImGui.PopItemWidth()

        ImGui.Spacing()
        local chkDis, newDis = ImGui.Checkbox("Disable Original Default Commands", UI.CustomAliasInput.disable_orig == true)
        if chkDis then UI.CustomAliasInput.disable_orig = newDis end

        ImGui.Spacing()
        if ImGui.Button("Apply Custom Aliases", ImVec2(160, 26)) then
            local mapping = {
                dw = UI.CustomAliasInput.wl ~= "" and UI.CustomAliasInput.wl or "dw",
                dd = UI.CustomAliasInput.dl ~= "" and UI.CustomAliasInput.dl or "dd",
                db = UI.CustomAliasInput.bgl ~= "" and UI.CustomAliasInput.bgl or "db",
                di = UI.CustomAliasInput.bglk ~= "" and UI.CustomAliasInput.bglk or "di",
            }

            removeAliasPointingTo("dw")
            removeAliasPointingTo("dd")
            removeAliasPointingTo("db")
            removeAliasPointingTo("di")

            local aliases = parseCustomDropAliases(state.custom_drop_aliases)
            if not state.disabled_commands then state.disabled_commands = {} end

            for target, alias in pairs(mapping) do
                if alias ~= target then
                    if chatCommands[alias] then chatCommands[alias] = nil end
                    aliases[alias] = target
                    registerCommandAlias(alias, target)
                    if UI.CustomAliasInput.disable_orig then
                        chatCommands[target] = nil
                        state.disabled_commands[target] = true
                    else
                        chatCommands[target] = original_commands[target]
                        state.disabled_commands[target] = nil
                    end
                else
                    chatCommands[target] = original_commands[target]
                    state.disabled_commands[target] = nil
                end
            end

            state.custom_drop_aliases = serializeCustomDropAliases(aliases)
            save_config()
            TextOverlay("`2Custom drop aliases applied successfully!")
        end

        ImGui.SameLine()
        if ImGui.Button("Restore Defaults", ImVec2(140, 26)) then
            removeAliasPointingTo("dw")
            removeAliasPointingTo("dd")
            removeAliasPointingTo("db")
            removeAliasPointingTo("di")

            local defaultTargets = { "dw", "dd", "db", "di" }
            for _, target in ipairs(defaultTargets) do
                if state.disabled_commands then state.disabled_commands[target] = nil end
                if original_commands[target] then chatCommands[target] = original_commands[target] end
            end

            UI.CustomAliasInput.wl = "dw"
            UI.CustomAliasInput.dl = "dd"
            UI.CustomAliasInput.bgl = "db"
            UI.CustomAliasInput.bglk = "di"
            UI.CustomAliasInput.disable_orig = false

            state.custom_drop_aliases = ""
            state.disabled_commands = {}
            save_config()
            TextOverlay("`2Drop commands restored to defaults (/dw, /dd, /db, /di)")
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Active Aliases:")
        ImGui.Text(" * WL  : /" .. getCurrentDropCmd("dw"))
            ImGui.Text(" * DL  : /" .. getCurrentDropCmd("dd"))
            ImGui.Text(" * BGL : /" .. getCurrentDropCmd("db"))
            ImGui.Text(" * BLACK : /" .. getCurrentDropCmd("di"))
end
--#endregion

--#region TAB 11: Watermark Settings
-- TAB 11: Watermark Settings ===============================================
function UI.Tabs.ChatSetting(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== CHAT & WATERMARK FX ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Watermark Header
        if ImGui.CollapsingHeader("Chat Watermark Manager", nodeDefaultOpen) then
            local chkWM, newWM = ImGui.Checkbox("Enable Chat Watermark", state.watermark == true)
            if chkWM then state.watermark = newWM; save_config() end

            ImGui.PushItemWidth(140)
            local _, newWMName = ImGui.InputText("Watermark Name##wmname", state.watermark_name or "HELL", 15)
            if newWMName then state.watermark_name = newWMName end

            local _, newWMColor = ImGui.InputText("Color Code (4=Red, c=Cyan, etc)##wmcolor", state.watermark_color or "4", 5)
            if newWMColor then state.watermark_color = resolveColorCode(newWMColor) end
            ImGui.PopItemWidth()

            local chkEmote, newEmote = ImGui.Checkbox("Enable Emote in Watermark", state.wm_emote_enabled == true)
            if chkEmote then state.wm_emote_enabled = newEmote; save_config() end

            local isRandom = (state.wm_emote_mode == "random")
            local chkRnd, newRnd = ImGui.Checkbox("Randomize Emote Mode", isRandom)
            if chkRnd then
                state.wm_emote_mode = newRnd and "random" or "fixed"
                save_config()
            end

            if not isRandom then
                local currentFixedEmote = (state.wm_selected_emotes and state.wm_selected_emotes[1]) or "(cool)"
                ImGui.PushItemWidth(160)
                if ImGui.BeginCombo("Fixed Emote##wmcombo", currentFixedEmote) then
                    for _, em in ipairs(EMOJI_VALUES) do
                        local isSelected = (currentFixedEmote == em)
                        if ImGui.Selectable(em, isSelected) then
                            state.wm_selected_emotes = { em }
                            state.wm_emote_mode = "fixed"
                            save_config()
                        end
                    end
                    ImGui.EndCombo()
                end
                ImGui.PopItemWidth()
            end

            ImGui.Spacing()
            ImGui.Separator()
            ImGui.Spacing()

            -- Custom Chat Text Color (Single / Rainbow / Smooth Gradient / Custom Multi)
            local chkCol, newCol = ImGui.Checkbox("Enable Custom Text Color", state.enable_text_color == true)
            if chkCol then
                state.enable_text_color = newCol
                save_config()
            end

            local curMode = TextColorFX.normalizeMode(state.text_color_mode)
            ImGui.PushItemWidth(180)
            if ImGui.BeginCombo("Color Mode##wmcolorfxmode", TextColorFX.getModeLabel(curMode)) then
                for _, md in ipairs(TextColorFX.MODES) do
                    if ImGui.Selectable(md.label .. "##fxmode_" .. md.id, curMode == md.id) then
                        state.text_color_mode = md.id
                        curMode = md.id
                        save_config()
                    end
                end
                ImGui.EndCombo()
            end
            ImGui.PopItemWidth()

            if curMode == "single" then
                local curColIdx = tonumber(state.text_color_idx) or 3
                local curColName = TEXT_COLOR_NAMES[curColIdx] or "White"
                ImGui.PushItemWidth(180)
                if ImGui.BeginCombo("Text Color##wmtextcolcombo", curColName) then
                    for idx, colName in ipairs(TEXT_COLOR_NAMES) do
                        local isSel = (curColIdx == idx)
                        if ImGui.Selectable(colName .. "##col" .. idx, isSel) then
                            state.text_color_idx = idx
                            save_config()
                        end
                    end
                    ImGui.EndCombo()
                end
                ImGui.PopItemWidth()
            elseif curMode == "smooth" or curMode == "custom" then
                if UI.TextColorCustomInput == nil then
                    UI.TextColorCustomInput = tostring(state.text_color_custom or "`4,`o,`9,`2")
                end
                ImGui.PushItemWidth(180)
                local _, customTxt = ImGui.InputText("Palette (e.g. 4,o,9,2)##wmcustompal", tostring(UI.TextColorCustomInput), 96)
                if customTxt ~= nil then UI.TextColorCustomInput = customTxt end
                ImGui.PopItemWidth()
                ImGui.SameLine(0, 6)
                if ImGui.Button("Apply##btn_apply_pal", ImVec2(60, 22)) then
                    local parsed = TextColorFX.parseList(UI.TextColorCustomInput)
                    if #parsed > 0 then
                        state.text_color_custom = table.concat(parsed, ",")
                        UI.TextColorCustomInput = state.text_color_custom
                        save_config()
                        TextOverlay("`w[Text Color] Palette saved: `2" .. state.text_color_custom)
                    else
                        TextOverlay("`4[Text Color] Invalid palette! Use codes like 4,o,9,2")
                    end
                end

                ImGui.TextColored(ImVec4(0.75, 0.75, 0.75, 1.0), "Presets:")
                for pIdx, preset in ipairs(TextColorFX.PRESETS) do
                    if pIdx > 1 then ImGui.SameLine(0, 6) end
                    if ImGui.Button(preset.name .. "##pal_pre_" .. pIdx, ImVec2(58, 22)) then
                        state.text_color_custom = preset.colors
                        UI.TextColorCustomInput = preset.colors
                        save_config()
                    end
                end

                if curMode == "smooth" then
                    local curSpan = TextColorFX.clampInt(state.text_color_smooth_span, 1, 10, 2)
                    local spCh, newSpan = ImGui.SliderInt("Smooth Span (1-10)##wm_sm_span", curSpan, 1, 10)
                    if spCh and newSpan then
                        state.text_color_smooth_span = TextColorFX.clampInt(newSpan, 1, 10, 2)
                        schedule_save_config()
                    end
                    local curSpeed = TextColorFX.clampInt(state.text_color_smooth_speed, 1, 10, 1)
                    local spdCh, newSpeed = ImGui.SliderInt("Smooth Speed (1-10)##wm_sm_speed", curSpeed, 1, 10)
                    if spdCh and newSpeed then
                        state.text_color_smooth_speed = TextColorFX.clampInt(newSpeed, 1, 10, 1)
                        schedule_save_config()
                    end
                end
            end

            -- Live colored preview
            local wmActive = (state.watermark == true)
            local emActive = (state.wm_emote_enabled == true)
            local curEm = emActive and get_current_watermark_emote(false) or ""
            local emPart = (curEm and curEm ~= "") and (curEm .. " ") or ""
            local sampleBody = state.enable_text_color and TextColorFX.formatText("Hello Growtopia!", true, false) or "`wHello Growtopia!"
            local previewGt = ""
            if wmActive then
                local wmCol = resolveColorCode(state.watermark_color or "4")
                previewGt = "`" .. wmCol .. "[@" .. (state.watermark_name or "HELL") .. "] `w" .. emPart .. ": " .. sampleBody
            elseif emActive and emPart ~= "" then
                previewGt = "`w" .. emPart .. ": " .. sampleBody
            else
                previewGt = sampleBody
            end
            ImGui.Spacing()
            ImGui.TextColored(ImVec4(0.75, 0.75, 0.75, 1.0), "Live Preview:")
            ImGui.SameLine(0, 6)
            TextColorFX.renderImGuiPreview(previewGt)
            local modeDetail = (curMode == "single") and (TEXT_COLOR_NAMES[state.text_color_idx or 3] or "White") or TextColorFX.getModeLabel(curMode)
            ImGui.TextColored(ImVec4(0.9, 0.8, 0.3, 1.0), "Active Mode  : " .. (state.enable_text_color and modeDetail or "OFF (Default White)"))
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Custom Respawn Message Header
        if ImGui.CollapsingHeader("Custom Respawn / OnKill Message", nodeDefaultOpen) then
            local resActive = has_valid_chat_text(state.respawn_msg)
            local chkRes, newRes = ImGui.Checkbox("Enable Custom Respawn Message", resActive)
            if chkRes then
                if newRes then
                    state.respawn_msg = (state.respawn_msg and state.respawn_msg ~= "") and state.respawn_msg or "`4TIDAK `2MAIN `cDULU `9:v`4!!"
                else
                    state.respawn_msg = ""
                end
                save_config()
            end

            ImGui.PushItemWidth(-1)
            ImGui.Text("Respawn Text (Sent on /res & Character Death):")
            local _, newRM = ImGui.InputText("##resmsg", state.respawn_msg or "", 100)
            if newRM then state.respawn_msg = newRM end
            ImGui.PopItemWidth()

            -- Live preview
            local curResText = state.respawn_msg or ""
            local previewTxt = has_valid_chat_text(curResText) and curResText or "`4[DISABLED / EMPTY]"
            ImGui.Spacing()
            ImGui.TextColored(ImVec4(0.3, 0.8, 1.0, 1.0), "Live Preview : " .. previewTxt)
            ImGui.Spacing()

            if ImGui.Button("Save Message##res_save", ImVec2(100, 24)) then
                save_config()
                TextOverlay("`2[Respawn Message] Saved Successfully!")
            end
            ImGui.SameLine()
            if ImGui.Button("Clear / Disable##res_clear", ImVec2(110, 24)) then
                state.respawn_msg = ""
                save_config()
                TextOverlay("`4[Respawn Message] Disabled / Cleared.")
            end
            ImGui.SameLine()
            if ImGui.Button("Restore Default##res_def", ImVec2(110, 24)) then
                state.respawn_msg = "`4TIDAK `2MAIN `cDULU `9:v`4!!"
                save_config()
                TextOverlay("`9[Respawn Message] Restored to Default.")
            end
        end
end
--#endregion

--#region TAB 11B: Encrypted Talk
function UI.Tabs.Encrypt(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== ENCRYPTED TALK (SECRET CHAT) ===")
        ImGui.Separator()
        ImGui.Spacing()

        local chkEnc, newEnc = ImGui.Checkbox("Enable Encrypted Talk (/enctalk)", state.encrypted_talk == true)
        if chkEnc then
            state.encrypted_talk = newEnc
            local status = state.encrypted_talk and "`2ON" or "`4OFF"
            TextOverlay("`w[Encrypted Talk] `wis now " .. status)
            save_config()
        end
        ImGui.Spacing()
        local encColor = state.encrypted_talk and ImVec4(0.2, 0.9, 0.3, 1.0) or ImVec4(0.8, 0.4, 0.4, 1.0)
        ImGui.TextColored(encColor, "Status: " .. (state.encrypted_talk and "ACTIVE (Encrypting outgoing chats)" or "DISABLED (Normal chat)"))
        ImGui.TextWrapped("Saat aktif, chat keluar dienkripsi dengan XOR Secret Key khas Team HELL. Sesama pengguna proxy akan membaca teks asli di balon chat, sedangkan player lain hanya melihat teks terenkripsi.")

        ImGui.Spacing()
        ImGui.PushItemWidth(180)
        local curKey = state.encrypted_talk_key or DEFAULT_ENC_KEY
        local _, newKey = ImGui.InputText("Secret Passkey##enckeyinput", curKey, 30)
        if newKey and newKey ~= curKey then
            state.encrypted_talk_key = newKey
            save_config()
        end
        ImGui.PopItemWidth()
        ImGui.SameLine()
        if ImGui.Button("Reset Key##btnresetkey") then
            state.encrypted_talk_key = DEFAULT_ENC_KEY
            save_config()
            TextOverlay("`2Secret key reset to default!")
        end
end
--#endregion

--#region TAB 11C: Super Broadcast (SB + Copy Sign)
function UI.Tabs.Broadcast(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== SUPER BROADCAST (SB) MANAGER ===")
        ImGui.Separator()
        ImGui.Spacing()

        if UI.SBTextInput == nil then UI.SBTextInput = tostring(state.sb_text or "") end
        if UI.SBTargetInput == nil then UI.SBTargetInput = tostring(math.max(0, math.floor(tonumber(state.sb_target) or 0))) end
        if UI.SBWebhookInput == nil then UI.SBWebhookInput = tostring(state.sb_webhook or "") end
        if UI.SBThreadInput == nil then UI.SBThreadInput = tostring(state.sb_webhook_thread_id or "") end

        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "SB Text (Type manually or Copy from Sign):")
        ImGui.PushItemWidth(-1)
        local _, newSbTxt = ImGui.InputText("##sb_text_input", tostring(UI.SBTextInput), 256)
        if newSbTxt ~= nil and newSbTxt ~= UI.SBTextInput then
            UI.SBTextInput = newSbTxt
            state.sb_text = newSbTxt
            schedule_save_config()
        end
        ImGui.PopItemWidth()

        local scanLabel = BroadcastFX.scan_sign and "[ Scanning... ]##sb_copy_sign" or "[ Wrench Sign ]##sb_copy_sign"
        if ImGui.Button(scanLabel, ImVec2(140, 24)) then
            BroadcastFX.scan_sign = not BroadcastFX.scan_sign
            if BroadcastFX.scan_sign then
                TextOverlay("`e[Broadcast] `wWrench any Sign now to copy SB text!")
            else
                TextOverlay("`7[Broadcast] Sign scan cancelled.")
            end
        end
        ImGui.SameLine(0, 8)
        if ImGui.Button("Send 1x Now##sb_send_once", ImVec2(120, 24)) then
            BroadcastFX.sendOnce()
        end

        if tostring(state.sb_text or "") ~= "" then
            ImGui.Spacing()
            ImGui.TextColored(ImVec4(0.75, 0.75, 0.75, 1.0), "Live Preview:")
            ImGui.SameLine(0, 6)
            TextColorFX.renderImGuiPreview(tostring(state.sb_text))
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Target SB (ketik angka jumlah x SB seperti SBxHELL, 0 = Unlimited)
        ImGui.PushItemWidth(100)
        local _, newTargetTxt = ImGui.InputText("Target SB (x times, 0 = Unlimited)##sb_target_input", tostring(UI.SBTargetInput), 8)
        if newTargetTxt ~= nil and newTargetTxt ~= UI.SBTargetInput then
            UI.SBTargetInput = newTargetTxt:gsub("[^%d]", "")
            state.sb_target = math.max(0, math.floor(tonumber(UI.SBTargetInput) or 0))
            schedule_save_config()
        end
        ImGui.PopItemWidth()
        local curTarget = math.max(0, math.floor(tonumber(state.sb_target) or 0))

        local curDelay = BroadcastFX.getDelaySec()
        local chD, newD = ImGui.SliderInt("Interval Delay (sec)##sb_delay_sec", curDelay, 30, 600)
        if chD and newD then
            state.sb_delay_sec = math.max(30, math.floor(newD))
            schedule_save_config()
        end

        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Discord Webhook URL (Optional):")
        ImGui.PushItemWidth(-1)
        local _, newWh = ImGui.InputText("##sb_webhook_url", tostring(UI.SBWebhookInput), 256)
        if newWh ~= nil and newWh ~= UI.SBWebhookInput then
            UI.SBWebhookInput = newWh
            state.sb_webhook = newWh
            schedule_save_config()
        end
        ImGui.PopItemWidth()

        ImGui.TextColored(ImVec4(0.75, 0.85, 1.0, 1.0), "Thread ID (Optional - for Forum / Thread):")
        ImGui.PushItemWidth(220)
        local _, newTid = ImGui.InputText("##sb_webhook_thread_id", tostring(UI.SBThreadInput), 32)
        if newTid ~= nil and newTid ~= UI.SBThreadInput then
            UI.SBThreadInput = newTid:gsub("[^%d]", "")
            state.sb_webhook_thread_id = UI.SBThreadInput
            schedule_save_config()
        end
        ImGui.PopItemWidth()

        ImGui.Spacing()
        if BroadcastFX.running then
            if ImGui.Button("Stop Auto SB##sb_toggle_stop", ImVec2(140, 26)) then
                BroadcastFX.stop()
            end
        else
            if ImGui.Button("Start Auto SB##sb_toggle_start", ImVec2(140, 26)) then
                BroadcastFX.start()
            end
        end
        ImGui.SameLine(0, 8)
        if ImGui.Button("Reset Count##sb_reset_cnt", ImVec2(105, 26)) then
            BroadcastFX.sent_count = 0
            BroadcastFX.status = "Idle"
        end

        ImGui.Spacing()
        local remain = (BroadcastFX.running and BroadcastFX.next_send_at > os.time()) and (BroadcastFX.next_send_at - os.time()) or 0
        local targetStr = (curTarget > 0) and tostring(curTarget) or "Unlimited"
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), string.format("Sent: %d / %s  |  Status: %s", BroadcastFX.sent_count or 0, targetStr, tostring(BroadcastFX.status or "Idle")))
        if BroadcastFX.running and remain > 0 then
            ImGui.TextColored(ImVec4(1.0, 0.85, 0.2, 1.0), string.format("Next SB in: %dm %02ds", math.floor(remain / 60), remain % 60))
        end
end
--#endregion

--#region TAB 11D: Convert Services (Tax & Princess)
function UI.Tabs.Convert(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== CONVERT SERVICES (TAX & PRINCESS) ===")
        ImGui.Separator()
        ImGui.Spacing()

        local curTax = tonumber(state.tax_credits or 0) or 0
        local taxDisplay = curTax > 0 and format_calc_number(curTax) or "Unknown / Tap 1x"
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.3, 1.0), "Tax Credits : " .. taxDisplay)
        ImGui.Spacing()

        local cBtnW = math.floor(260 * (UI_PLATFORM.scale or 1.0))
        local cBtnH = math.floor(24 * (UI_PLATFORM.scale or 1.0))

        if ImGui.Button("Tax to Growtoken##btn_tax_gtoken", ImVec2(cBtnW, cBtnH)) then
            local gtokenCount = getItemCount(1486)
            if gtokenCount <= 0 then gtokenCount = getItemCount(1422) end
            if gtokenCount <= 0 then gtokenCount = getItemCount(6802) end
            if gtokenCount <= 0 then gtokenCount = getItemCount(1420) end
            if gtokenCount <= 0 then gtokenCount = getItemCount("Growtoken") end
            if gtokenCount <= 0 then gtokenCount = getItemCount("Mega Growtoken") end
            if gtokenCount <= 0 then gtokenCount = getItemCount("growtoken") end
            if gtokenCount >= 250 then
                LogToConsole("`4Failed `wto Convert `^Growtoken `w! `^Growtoken `wis `4Full `w! ( `^" .. gtokenCount .. " `w/ 250 )")
            else
                local tel = find_nearest_telephone()
                if not tel then
                    LogToConsole("`4Failed `wto Convert `^Growtoken `w! `4Telephone not found nearby!")
                else
                    suppress_telephone_dialog_until = os.clock() + 3.0
                    state.convert_gtoken_pending = os.clock()
                    SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|12345|\nx|" .. tel.x .. "|\ny|" .. tel.y .. "|\nbuttonClicked|tax_to_gtoken")
                    RunThread(function()
                        local mark = state.convert_gtoken_pending
                        Sleep(300)
                        if state.convert_gtoken_pending == mark then
                            state.convert_gtoken_pending = nil
                            local curGtoken = getItemCount(1486)
                            if curGtoken <= 0 then curGtoken = getItemCount(1422) end
                            if curGtoken <= 0 then curGtoken = getItemCount(6802) end
                            if curGtoken <= 0 then curGtoken = getItemCount(1420) end
                            if curGtoken <= 0 then curGtoken = getItemCount("Growtoken") end
                            if curGtoken <= 0 then curGtoken = getItemCount("Mega Growtoken") end
                            if curGtoken >= 250 then
                                LogToConsole("`4Failed `wto Convert `^Growtoken `w! `^Growtoken `wis `4Full `w! ( `^" .. curGtoken .. " `w/ 250 )")
                            else
                                LogToConsole("`4Failed `wto Convert `^Growtoken `w! `4Need more Tax Credits !")
                            end
                        end
                    end)
                end
            end
        end

        if ImGui.Button("Tax to Pink Gems##btn_tax_pgems", ImVec2(cBtnW, cBtnH)) then
            local pgemsCount = getItemCount(16572)
            if pgemsCount <= 0 then pgemsCount = getItemCount(16416) end
            if pgemsCount <= 0 then pgemsCount = getItemCount(16414) end
            if pgemsCount <= 0 then pgemsCount = getItemCount("Pink Gemstone") end
            if pgemsCount <= 0 then pgemsCount = getItemCount("Pink Gem") end
            if pgemsCount >= 250 then
                LogToConsole("`4Failed `wto Convert `pPink Gems `w! `pPink Gems `wis `4Full `w! ( `p" .. pgemsCount .. " `w/ 250 )")
            else
                local tel = find_nearest_telephone()
                if not tel then
                    LogToConsole("`4Failed `wto Convert `pPink Gems `w! `4Telephone not found nearby!")
                else
                    suppress_telephone_dialog_until = os.clock() + 3.0
                    state.convert_pgems_pending = os.clock()
                    SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|12345|\nx|" .. tel.x .. "|\ny|" .. tel.y .. "|\nbuttonClicked|tax_to_pgems")
                    RunThread(function()
                        local mark = state.convert_pgems_pending
                        Sleep(300)
                        if state.convert_pgems_pending == mark then
                            state.convert_pgems_pending = nil
                            local curPgems = getItemCount(16572)
                            if curPgems <= 0 then curPgems = getItemCount(16416) end
                            if curPgems <= 0 then curPgems = getItemCount(16414) end
                            if curPgems <= 0 then curPgems = getItemCount("Pink Gemstone") end
                            if curPgems <= 0 then curPgems = getItemCount("Pink Gem") end
                            if curPgems >= 250 then
                                LogToConsole("`4Failed `wto Convert `pPink Gems `w! `pPink Gems `wis `4Full `w! ( `p" .. curPgems .. " `w/ 250 )")
                            else
                                LogToConsole("`4Failed `wto Convert `pPink Gems `w! `4Need more Tax Credits !")
                            end
                        end
                    end)
                end
            end
        end

        ImGui.Spacing()
        pcall(ImGui.AlignTextToFramePadding)
        ImGui.Text("UWS:")
        ImGui.SameLine()
        ImGui.PushItemWidth(math.floor(50 * (UI_PLATFORM.scale or 1.0)))
        local _, uwsVal = ImGui.InputText("##uws_count_amt", tostring(UI.UWSCount or "1"), 4)
        ImGui.PopItemWidth()
        if uwsVal and uwsVal ~= "" then
            UI.UWSCount = uwsVal
        end
        ImGui.SameLine()
        if ImGui.Button("Pink Gems to UWS##btn_pgems_uws", ImVec2(math.floor(180 * (UI_PLATFORM.scale or 1.0)), cBtnH)) then
            local count = tonumber(UI.UWSCount or "1") or 1
            if count < 1 then count = 1 end
            local prin = find_nearest_princess()
            if not prin then
                LogToConsole("`4Failed `wto Buy `cUltra World Spray `w! `4Princess not found! Tap Princess 1x first.")
            else
                suppress_princess_dialog_until = os.clock() + 3.0
                state.buy_uws_pending = os.clock()
                SendPacket(2, "action|dialog_return\ndialog_name|princess_dialog\nx|" .. prin.x .. "|\ny|" .. prin.y .. "|\nbuyitem|actuallybuyitem13|\nbuy_count|" .. count)
                RunThread(function()
                    local mark = state.buy_uws_pending
                    Sleep(300)
                    if state.buy_uws_pending == mark then
                        state.buy_uws_pending = nil
                        LogToConsole("`4Failed `wto Buy `cUltra World Spray `w! `4Need " .. (count * 100) .. " Pink Gems !")
                    end
                end)
            end
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- ==========================================
        -- BACKPACK & CRAFTING CONVERSIONS
        -- ==========================================
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "\xef\x86\xb2 Backpack & Crafting Conversions:")
        ImGui.Spacing()

        local convBtnW = math.floor(260 * (UI_PLATFORM.scale or 1.0))
        local convBtnH = math.floor(26 * (UI_PLATFORM.scale or 1.0))

        if ImGui.Button("Convert 1 BGL -> 100 DL (Wear)", ImVec2(convBtnW, convBtnH)) then
            wear(7188)
        end

        if ImGui.Button("Convert 1 Black -> 100 BGL", ImVec2(convBtnW, convBtnH)) then
            suppress_infobox_dialog_until = os.clock() + 3.0
            SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
            TextOverlay("`2Converted 1 Black to 100 BGL")
        end

        if ImGui.Button("Convert 100 BGL -> 1 Black", ImVec2(convBtnW, convBtnH)) then
            suppress_infobox_dialog_until = os.clock() + 3.0
            SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bgl")
            TextOverlay("`2Converted 100 BGL to 1 Black")
        end

        if ImGui.Button("Convert 100 DL -> 1 BGL (Tel)", ImVec2(convBtnW, convBtnH)) then
            SmartConvert.convertDLToBGL(false)
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "=== AUTO SMART CONVERT SETTINGS ===")
        ImGui.Spacing()

        local chkComp, newComp = ImGui.Checkbox("Auto Compress 100 BGL -> 1 Black##sc_compress", state.auto_compress_bgl == true)
        if chkComp then
            state.auto_compress_bgl = newComp
            save_config()
        end

        local chkBrk, newBrk = ImGui.Checkbox("Auto Break Black when BGL Low##sc_break", state.auto_break_black == true)
        if chkBrk then
            state.auto_break_black = newBrk
            save_config()
        end

        if state.auto_break_black then
            local curThr = math.max(5, math.min(90, math.floor(tonumber(state.auto_break_threshold) or 20)))
            ImGui.Text("  Min BGL Threshold: " .. tostring(curThr))
            ImGui.SameLine(0, 8)
            if ImGui.Button("-5##sc_thr_m", ImVec2(34, 20)) then
                state.auto_break_threshold = math.max(5, curThr - 5)
                save_config()
            end
            ImGui.SameLine(0, 4)
            if ImGui.Button("+5##sc_thr_p", ImVec2(34, 20)) then
                state.auto_break_threshold = math.min(90, curThr + 5)
                save_config()
            end
        end

        local chkAutoDL, newAutoDL = ImGui.Checkbox("Auto Convert 100 DL -> 1 BGL (Tel)##sc_dl", state.auto_convert_dl_bgl == true)
        if chkAutoDL then
            state.auto_convert_dl_bgl = newAutoDL
            save_config()
        end
end
--#endregion

--#region TAB 11E: Chat & Broadcast Filters
function UI.Tabs.Filters(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== CHAT & BROADCAST FILTERS ===")
        ImGui.Separator()
        ImGui.Spacing()

        local chkBS, newBS = ImGui.Checkbox("Block Spammer Slave Messages", state.blockspam == true)
        if chkBS then state.blockspam = newBS; save_config() end

        local chkSB, newSB = ImGui.Checkbox("Silent Block Super Broadcast (SB/SBD)", state.blocksb == true)
        if chkSB then state.blocksb = newSB; save_config() end

        local chkSDB, newSDB = ImGui.Checkbox("Block SDB Broadcast (/sdb)", state.sdbb == true)
        if chkSDB then
            state.sdbb = newSDB
            TextOverlay("`2" .. (state.sdbb and "Enabled" or "Disabled") .. " `0Block SDB")
            save_config()
        end

        local chkRad, newRad = ImGui.Checkbox("Auto Disable Radio on World Enter", state.autoradio == true)
        if chkRad then state.autoradio = newRad; save_config() end
end
--#endregion

--#region TAB 11F: Item Database (Client ID & CPS Server ID)
function UI.Tabs.ItemDB(nodeDefaultOpen)
        local scale = (UI_PLATFORM and UI_PLATFORM.scale) or 1.0
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== ITEM DATABASE (CLIENT & SERVER ID) ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Auto-load sekali di background saat pertama kali tab dibuka
        if not ItemDB.loaded and not ItemDB.scanning then
            ItemDB.scanAsync(false)
        end

        if not ItemDB.base_input then
            ItemDB.base_input = tostring(ItemDB.getCustomBase())
        end

        -- Baris 1: Search Bar
        if ImGui.PushItemWidth then ImGui.PushItemWidth(math.floor(260 * scale)) end
        local chgSearch, newSearch = ImGui.InputText("Search##itemdb_search", ItemDB.search or "", 128)
        if ImGui.PopItemWidth then ImGui.PopItemWidth() end
        if chgSearch then
            ItemDB.search = newSearch
            ItemDB.page = 1
            ItemDB.dirty = true
        end

        ImGui.SameLine()
        if ImGui.PushItemWidth then ImGui.PushItemWidth(math.floor(78 * scale)) end
        local chgBase, newBase = ImGui.InputText("Base##itemdb_base", ItemDB.base_input, 16)
        if ImGui.PopItemWidth then ImGui.PopItemWidth() end
        if chgBase then
            ItemDB.base_input = newBase
            local parsed = tonumber(newBase)
            if parsed and parsed >= 0 then
                ItemDB.setCustomBase(parsed)
            end
        end

        ImGui.SameLine()
        if ImGui.Button((ItemDB.scanning and "Scanning..." or "Rescan") .. "##itemdb_rescan") then
            if not ItemDB.scanning then
                ItemDB.scanAsync(true)
            end
        end

        -- Baris 2: Filter Mode + Status
        local curMode = (ItemDB.filter_mode == "inv") and "inv" or "all"
        local filterDefs = {
            { key = "all", label = "All Items" },
            { key = "inv", label = "Inventory" },
        }
        for i = 1, #filterDefs do
            local f = filterDefs[i]
            if i > 1 then ImGui.SameLine() end
            local btnLabel = (curMode == f.key) and ("[" .. f.label .. "]") or f.label
            if ImGui.Button(btnLabel .. "##itemdb_flt_" .. f.key) then
                ItemDB.filter_mode = f.key
                ItemDB.page = 1
                ItemDB.dirty = true
            end
        end

        if ItemDB.dirty then
            ItemDB.rebuildFiltered()
        end

        local totalMatched = #ItemDB.filtered
        local perPage = ItemDB.per_page or 50
        local totalPages = math.max(1, math.ceil(totalMatched / perPage))
        if ItemDB.page > totalPages then ItemDB.page = totalPages end
        if ItemDB.page < 1 then ItemDB.page = 1 end

        if ItemDB.scanning then
            ImGui.TextColored(ImVec4(1.0, 0.85, 0.3, 1.0), "Scanning items.dat... (ID: " .. tostring(ItemDB.scan_progress) .. ")")
        else
            ImGui.TextColored(ImVec4(0.7, 0.85, 1.0, 1.0),
                "Loaded: " .. tostring(ItemDB.total_items) .. " | Showing: " .. tostring(totalMatched) .. " | Cmd: /itemdb <name/id>")
        end
        ImGui.Spacing()

        -- Tabel 3 Kolom Rapi: Name | Item ID | Item Server
        local availW = 460
        if ImGui.GetContentRegionAvail then
            local okAv, av = pcall(ImGui.GetContentRegionAvail)
            if okAv and av and tonumber(av.x) and tonumber(av.x) > 120 then
                availW = tonumber(av.x)
            end
        end
        local colNameW = math.floor(availW * 0.54)
        local colIdW = math.floor(availW * 0.22)

        ImGui.BeginChild("ItemDB_TableScroll", ImVec2(0, math.floor(255 * scale)), true)
        if ImGui.Columns then
            ImGui.Columns(3, "itemdb_table_cols", true)
            if ImGui.SetColumnWidth then
                ImGui.SetColumnWidth(0, colNameW)
                ImGui.SetColumnWidth(1, colIdW)
            end

            -- Header
            ImGui.TextColored(ImVec4(1.0, 0.85, 0.35, 1.0), "Name")
            ImGui.NextColumn()
            ImGui.TextColored(ImVec4(0.35, 0.95, 0.55, 1.0), "Item ID")
            ImGui.NextColumn()
            ImGui.TextColored(ImVec4(0.35, 0.85, 1.0, 1.0), "Item Server")
            ImGui.NextColumn()
            ImGui.Separator()

            -- Rows (paginated)
            local startIdx = (ItemDB.page - 1) * perPage + 1
            local endIdx = math.min(totalMatched, startIdx + perPage - 1)
            local base = ItemDB.getCustomBase()
            for i = startIdx, endIdx do
                local it = ItemDB.filtered[i]
                local id = it.id
                local sid = (base > 0 and id >= base) and (base - id) or id
                local isCustomItem = (base > 0 and id >= base)

                ImGui.Text(it.name)
                ImGui.NextColumn()
                ImGui.Text(tostring(id))
                ImGui.NextColumn()
                if isCustomItem then
                    ImGui.TextColored(ImVec4(1.0, 0.72, 0.30, 1.0), tostring(sid))
                else
                    ImGui.Text(tostring(sid))
                end
                ImGui.NextColumn()
            end

            ImGui.Columns(1)
        else
            ImGui.TextColored(ImVec4(1.0, 0.85, 0.35, 1.0), "Name | Item ID | Item Server")
            ImGui.Separator()
            local startIdx = (ItemDB.page - 1) * perPage + 1
            local endIdx = math.min(totalMatched, startIdx + perPage - 1)
            local base = ItemDB.getCustomBase()
            for i = startIdx, endIdx do
                local it = ItemDB.filtered[i]
                local id = it.id
                local sid = (base > 0 and id >= base) and (base - id) or id
                ImGui.Text(it.name .. " | " .. tostring(id) .. " | " .. tostring(sid))
            end
        end
        ImGui.EndChild()

        -- Pagination bar
        ImGui.Spacing()
        if ImGui.Button("< Prev##itemdb_prev") and ItemDB.page > 1 then
            ItemDB.page = ItemDB.page - 1
        end
        ImGui.SameLine()
        ImGui.Text("Page " .. tostring(ItemDB.page) .. " / " .. tostring(totalPages))
        ImGui.SameLine()
        if ImGui.Button("Next >##itemdb_next") and ItemDB.page < totalPages then
            ItemDB.page = ItemDB.page + 1
        end
end
--#endregion

--#region TAB 12: Skin Changer
-- TAB 12: Skin Changer =====================================================
function UI.Tabs.SkinChanger(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== SKIN CHANGER & COSMETICS ===")
        ImGui.Separator()
        ImGui.Spacing()

        local chkBlink, newBlink = ImGui.Checkbox("Blink Skin (Fade)", (UI.BlinkSkin or state.skin_blink) == true)
        if chkBlink then
            if newBlink and SkinFX.IsRunning() then
                SkinFX.Stop({ silent = true, keepColor = true })
            end
            UI.BlinkSkin = newBlink
            state.skin_blink = newBlink
            if newBlink then
                UI.RainbowSkin = false
                state.skin_rainbow = false
            end
        end
        ImGui.SameLine()
        local chkRainbow, newRainbow = ImGui.Checkbox("RGB Skin FX", SkinFX.IsRunning())
        if chkRainbow then
            if newRainbow then
                SkinFX.Start()
            else
                SkinFX.Stop()
            end
        end

        -- ---- RGB Skin FX panel (local visual, zero server packets) ----
        ImGui.Spacing()

        -- Runtime ini TIDAK punya ImGui.CalcTextSize (nil), jadi auto-fit global
        -- di atas tidak pernah aktif. Solusi: kirim tanpa size -> ImGui
        -- menghitung lebar tombol sendiri dari teks (tidak mungkin kepotong).
        -- Estimasi di bawah hanya dipakai untuk memutuskan pindah baris.
        local fxFontSize = 17.0
        do
            local okF, fs = pcall(ImGui.GetFontSize)
            if okF and tonumber(fs) then fxFontSize = tonumber(fs) end
        end

        local fxPad = 8  -- jarak antar tombol mode
        local fxGap = 10 -- jarak antar tombol aksi

        -- Kalibrasi dari pengukuran nyata (GetItemRectSize):
        -- Rainbow=73 Fade=49 Pulse=52 Strobe=61 Gradient=72 pada font 17px
        local function fx_est_w(txt)
            return math.ceil(#txt * fxFontSize * 0.45) + 20
        end

        local function fx_btn(label, id)
            -- Tanpa argumen size: ImGui menghitung lebar dari teks (auto-width)
            -- dan wrapper ImGui.Button di file ini yang menyesuaikan tinggi.
            return ImGui.Button(label .. "##" .. id)
        end

        local availW = 330
        if type(get_content_w) == "function" then availW = get_content_w() - 20 end

        local modeLabels = { "Rainbow", "Fade", "Pulse", "Strobe", "Gradient" }

        -- Hitung berapa baris tombol mode akan terpakai (adaptif PC / Android).
        -- Estimasi sengaja dinaikkan 5% supaya kalau meleset selalu ke arah
        -- child lebih tinggi (aman), bukan overflow/scrollbar.
        local function fx_count_mode_rows(avail)
            local rows, used = 1, 0
            for i, lb in ipairs(modeLabels) do
                local w = math.ceil(fx_est_w(lb) * 1.05)
                if i == 1 then
                    used = w
                elseif used + fxPad + w <= avail then
                    used = used + fxPad + w
                else
                    rows = rows + 1
                    used = w
                end
            end
            return rows
        end

        -- Tinggi child dihitung dari isi sebenarnya, bukan angka mati.
        -- Nilai dasar diukur langsung dari render (GetCursorPosY per seksi):
        --   header 28 | mode 79 (1 baris) / 115 (2 baris) | slider 112
        --   color 80 | actions 36  ->  total 335 / 371
        -- Lalu diskalakan dengan GetFrameHeight supaya ikut membesar di Android
        -- (font & tombol lebih besar), bukan tetap 386 px.
        local frameH = 27
        do
            local okFH, fh = pcall(ImGui.GetFrameHeight)
            if okFH and tonumber(fh) and tonumber(fh) > 0 then frameH = tonumber(fh) end
        end
        local modeRows = fx_count_mode_rows(availW)
        local baseTotal = 335 + (modeRows - 1) * 36
        local estChildH = math.ceil(baseTotal * (frameH / 27)) + 8
        if estChildH < 200 then estChildH = 200 end

        ImGui.BeginChild("SkinFXPanel", ImVec2(0, estChildH), true)
        ImGui.TextColored(ImVec4(0.9, 0.5, 0.9, 1.0), "RGB SKIN FX  (local visual)")
        ImGui.Separator()

        ImGui.Text("Mode:")
        ImGui.Spacing()
        local modes = {
            { id = "rainbow",  label = "Rainbow"  },
            { id = "fade",     label = "Fade"     },
            { id = "pulse",    label = "Pulse"    },
            { id = "strobe",   label = "Strobe"   },
            { id = "gradient", label = "Gradient" },
        }
        local usedX = 0
        for i, md in ipairs(modes) do
            local est = fx_est_w(md.label)
            if i > 1 then
                if usedX + 10 + est <= availW then
                    ImGui.SameLine(0, 10)
                    usedX = usedX + 10 + est
                else
                    usedX = est
                end
            else
                usedX = est
            end
            if fx_btn(md.label, "fxm_" .. md.id) then
                SkinFX.Mode = md.id
                SkinFX.Persist()
            end
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        local dCh, newDelay = ImGui.SliderInt("Speed (ms)", SkinFX.Delay or 100, 10, 500)
        if dCh and newDelay then SkinFX.Delay = math.floor(newDelay); SkinFX.Persist() end

        local hCh, newHue = ImGui.SliderInt("Hue Step (deg)", SkinFX.HueStep or 2, 1, 30)
        if hCh and newHue then SkinFX.HueStep = math.floor(newHue); SkinFX.Persist() end

        local bCh, newBright = ImGui.SliderInt("Pulse Min Bright (%)", math.floor((SkinFX.Brightness or 1.0) * 100), 10, 100)
        if bCh and newBright then SkinFX.Brightness = newBright / 100; SkinFX.Persist() end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        local colorInputW = 52
        local function fx_color_row(tag, col)
            pcall(ImGui.AlignTextToFramePadding)
            ImGui.Text(tag .. ":")
            ImGui.SameLine(0, 8)
            ImGui.PushItemWidth(colorInputW)
            local _, vr = ImGui.InputText("R##fx" .. tag .. "r", tostring(col.r), 4)
            if vr and tonumber(vr) then col.r = math.min(255, math.max(0, tonumber(vr))) end
            ImGui.SameLine(0, 4)
            local _, vg = ImGui.InputText("G##fx" .. tag .. "g", tostring(col.g), 4)
            if vg and tonumber(vg) then col.g = math.min(255, math.max(0, tonumber(vg))) end
            ImGui.SameLine(0, 4)
            local _, vb = ImGui.InputText("B##fx" .. tag .. "b", tostring(col.b), 4)
            if vb and tonumber(vb) then col.b = math.min(255, math.max(0, tonumber(vb))) end
            ImGui.PopItemWidth()
        end
        fx_color_row("Color A", SkinFX.ColorA)
        fx_color_row("Color B", SkinFX.ColorB)

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        if fx_btn(SkinFX.IsRunning() and "Stop FX" or "Start FX", "fxrun") then
            SkinFX.Toggle()
        end
        ImGui.SameLine(0, 10)
        if fx_btn("Restore Original", "fxrestore") then
            SkinFX.Stop({ silent = true })
        end
        ImGui.EndChild()

        ImGui.Spacing()
        ImGui.Text("Preset Skins:")

        local contentWidth = 320
        if ImGui.GetWindowWidth then
            local okW, curW = pcall(ImGui.GetWindowWidth)
            if okW and curW and tonumber(curW) then
                contentWidth = math.max(200, tonumber(curW) - 195)
            end
        end

        local presetSkins = {
            { name = "White",  r = 255, g = 255, b = 255 },
            { name = "Black",  r = 0,   g = 0,   b = 0 },
            { name = "Red",    r = 255, g = 50,  b = 80,  t = 50 },
            { name = "Green",  r = 55,  g = 200, b = 55 },
            { name = "Blue",   r = 0,   g = 120, b = 255 },
            { name = "Yellow", r = 255, g = 255, b = 0 },
            { name = "Yellow", r = 255, g = 255, b = 0 },
            { name = "Pink",   r = 255, g = 150, b = 200 },
            { name = "Purple", r = 160, g = 32,  b = 240 },
            { name = "Cyan",   r = 0,   g = 255, b = 255 },
        }

        local btnWidth = 58
        local btnSpacing = 6
        local buttonsPerRow = math.max(2, math.floor(contentWidth / (btnWidth + btnSpacing)))

        for i, skin in ipairs(presetSkins) do
            if i > 1 and ((i - 1) % buttonsPerRow ~= 0) then
                ImGui.SameLine()
            end
            if ImGui.Button(skin.name, ImVec2(btnWidth, 22)) then
                applySkin(skin.r, skin.g, skin.b, skin.name, skin.t or 0)
            end
        end

        ImGui.Spacing()
        ImGui.Text("Custom RGB (0-255):")
        ImGui.PushItemWidth(50)
        local _, rStr = ImGui.InputText("R##skr", tostring(state.rs or 255), 4)
        if rStr and tonumber(rStr) then state.rs = math.min(255, math.max(0, tonumber(rStr))) end
        ImGui.SameLine()
        local _, gStr = ImGui.InputText("G##skg", tostring(state.gs or 255), 4)
        if gStr and tonumber(gStr) then state.gs = math.min(255, math.max(0, tonumber(gStr))) end
        ImGui.SameLine()
        local _, bStr = ImGui.InputText("B##skb", tostring(state.bs or 255), 4)
        if bStr and tonumber(bStr) then state.bs = math.min(255, math.max(0, tonumber(bStr))) end
        ImGui.PopItemWidth()
        ImGui.SameLine()

        if ImGui.Button("Apply Custom Skin", ImVec2(135, 22)) then
            applySkin(state.rs or 255, state.gs or 255, state.bs or 255, "Custom")
        end
end
--#endregion

--#region TAB 12B: Wardrobe & Outfit Sets
-- TAB 12B: Wardrobe & Outfit Sets ==========================================
function UI.Tabs.Wardrobe(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== WARDROBE & OUTFIT SETS ===")
        ImGui.Spacing()

        -- Custom Equip/Unequip Delay (Slider + Manual Input, min 70ms, default 100ms)
        local curClothesDelay = ClothesManager.getDelay()
        local cdCh, newCd = ImGui.SliderInt("Equip Delay (ms)##clothes_delay_slider", math.min(1000, curClothesDelay), 70, 1000)
        if cdCh and newCd then
            ClothesManager.setDelay(newCd, true)
            curClothesDelay = ClothesManager.getDelay()
        end

        if UI.ClothesDelayInput == nil then
            UI.ClothesDelayInput = tostring(curClothesDelay)
        end
        ImGui.PushItemWidth(90)
        local _, cdTxt = ImGui.InputText("Custom ms (min 70)##clothes_delay_input", tostring(UI.ClothesDelayInput), 6)
        if cdTxt ~= nil then UI.ClothesDelayInput = cdTxt end
        ImGui.PopItemWidth()
        ImGui.SameLine(0, 8)
        if ImGui.Button("Set##btn_set_clothes_delay", ImVec2(55, 22)) then
            local applied = ClothesManager.setDelay(UI.ClothesDelayInput, false)
            if applied then
                TextOverlay("`w[Clothes Delay] Set to `2" .. applied .. " ms")
            else
                UI.ClothesDelayInput = tostring(ClothesManager.getDelay())
                TextOverlay("`4[Clothes Delay] Enter a valid number (min 70 ms)")
            end
        end
        ImGui.SameLine(0, 8)
        if ImGui.Button("Unequip All (Keep Skin)##btn_unequip_all_clothes", ImVec2(175, 22)) then
            ClothesManager.unequipAll()
        end
        ImGui.Spacing()

        -- Cache nama item supaya GetItemInfo tidak dipanggil tiap frame
        ClothesManager.nameCache = ClothesManager.nameCache or {}
        local function item_name(id)
            local numId = tonumber(id) or 0
            local cached = ClothesManager.nameCache[numId]
            if cached then return cached end
            local okInfo, info = pcall(GetItemInfo, numId)
            if okInfo and info and info.name then
                ClothesManager.nameCache[numId] = info.name
                return info.name
            end
            return "ID " .. tostring(id)
        end

        for s = 1, 5 do
            local setData = (state.clothes_sets and state.clothes_sets[s]) or {}
            local curSet = (type(setData) == "table" and setData.items) or setData or {}
            local count = #curSet
            local countStr = (count > 0) and ("(" .. count .. " items)") or "(Empty)"

            -- "###" menjaga dropdown tetap terbuka walau jumlah item berubah
            if ImGui.CollapsingHeader("Set " .. s .. " " .. countStr .. "###outfit_set_" .. s, 0) then
                if count > 0 then
                    for i, id in ipairs(curSet) do
                        ImGui.Text("  " .. i .. ". " .. item_name(id))
                    end
                    if type(setData) == "table" and (setData.skin_rgb or setData.skin_name) then
                        ImGui.TextColored(ImVec4(0.9, 0.5, 0.9, 1.0),
                            "  Skin: " .. ClothesManager.getSkinLabel(setData.skin_rgb, setData.skin_name))
                    end
                else
                    ImGui.Text("  Belum ada item tersimpan.")
                end
                ImGui.Spacing()

                if ImGui.Button("Wear Set " .. s .. "##wr_set_" .. s, ImVec2(90, 22)) then
                    ClothesManager.wearSet(s)
                end
                ImGui.SameLine()
                if ImGui.Button("Save to Set " .. s .. "##sv_set_" .. s, ImVec2(120, 22)) then
                    ClothesManager.saveSet(s)
                end
                ImGui.SameLine()
                if ImGui.Button("Reset##rst_set_" .. s, ImVec2(60, 22)) then
                    ClothesManager.resetSet(s)
                end
                ImGui.Spacing()
            end
        end
end
--#endregion

--#region TAB 13: Profiles & Titles
-- TAB 13: Profiles & Titles ================================================
function UI.Tabs.Profiles(nodeDefaultOpen)
        -- Silent background sync on open if not yet synced this session
        if not titles_state.synced_session then
            titles_state.synced_session = true
            RunThread(function()
                Sleep(200)
                silent_auto_fetch_titles(true)
            end)
        end

        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== PROFILES & TITLES MANAGER ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Header & Scan
        if ImGui.Button("\xef\x80\xa1 Scan / Refresh Titles##btn_scan_titles", ImVec2(180, 26)) then
            fetch_player_titles(false)
        end
        ImGui.SameLine()
        if titles_state.loaded or #titles_state.custom > 0 then
            ImGui.TextColored(ImVec4(0.4, 0.95, 0.5, 1.0), string.format("(%d Custom Titles Loaded)", #titles_state.custom))
        else
            ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "(Click scan to load your titles)")
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Section 1: Standard Titles
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "Standard Titles (Auto-Apply):")
        ImGui.Spacing()
        local ownedStdCount = 0
        for i, std in ipairs(titles_state.standard) do
            if std.owned == true then
                ownedStdCount = ownedStdCount + 1
                local chk, newV = ImGui.Checkbox(std.name .. "##std_" .. i, std.enabled == true)
                if chk then
                    std.enabled = newV
                    save_player_titles()
                end
                if std.relog then
                    ImGui.SameLine()
                    ImGui.TextColored(ImVec4(1.0, 0.75, 0.2, 1.0), "[Re-enter World]")
                end
            end
        end
        if ownedStdCount == 0 then
            if titles_state.loaded then
                ImGui.TextColored(ImVec4(0.65, 0.65, 0.65, 1.0), "(No standard titles owned on this account)")
            else
                ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "(Click Scan / Refresh Titles to detect your titles)")
            end
        end
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.65, 0.65, 0.65, 1.0), "\xef\x84\xa9 Tips: Titles marked [Re-enter World] require re-entering the world (/warp) to refresh visually.")

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Section 2: Pro Max Animation Mode
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Pro Max Animation Mode (Auto-Apply):")
        ImGui.Spacing()
        local modeNames = { "Mode 1 (Quick Highlight)", "Mode 2 (Cycle)", "Mode 3 (Blinking)" }
        for m = 1, 3 do
            if ImGui.RadioButton(modeNames[m] .. "##gpm_" .. m, titles_state.gpm_mode == m) then
                titles_state.gpm_mode = m
                save_player_titles()
            end
            if m < 3 then ImGui.SameLine() end
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Section 3: Custom Titles
        ImGui.TextColored(ImVec4(0.9, 0.4, 0.9, 1.0), "Custom Titles (Auto-Apply):")
        ImGui.Spacing()

        if ImGui.Button("Select All##btn_sel_all_titles", ImVec2(95, 22)) then
            for _, c in ipairs(titles_state.custom) do c.enabled = true end
            save_player_titles()
        end
        ImGui.SameLine()
        if ImGui.Button("Clear All##btn_clr_all_titles", ImVec2(95, 22)) then
            for _, c in ipairs(titles_state.custom) do c.enabled = false end
            save_player_titles()
        end
        ImGui.Spacing()

        for idx, cust in ipairs(titles_state.custom) do
            local chk, newV = ImGui.Checkbox(cust.clean .. "##cust_" .. idx, cust.enabled == true)
            if chk then
                cust.enabled = newV
                save_player_titles()
            end
        end
end
--#endregion

--#region TAB 14: Auto Spammer
-- TAB 14: Auto Spammer =====================================================
function UI.Tabs.Spammer(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== AUTO SPAMMER MENU ===")
        ImGui.Separator()
        ImGui.Spacing()

        local chkSpam, newSpam = ImGui.Checkbox("Master Spammer Active", state.spam_active == true)
        if chkSpam then
            state.spam_active = newSpam
            if state.spam_active then
                start_spammer_thread()
            end
            save_config()
        end

        local chkSRB, newSRB = ImGui.Checkbox("Rainbow Text Spammer", state.spam_rainbow == true)
        if chkSRB then state.spam_rainbow = newSRB; save_config() end

        local chkRLine, newRLine = ImGui.Checkbox("Random Line Order", state.spam_rline == true)
        if chkRLine then state.spam_rline = newRLine; save_config() end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Line 1
        local chkU1, newU1 = ImGui.Checkbox("##u1", state.use_text1 == true)
        if chkU1 then state.use_text1 = newU1; save_config() end
        ImGui.SameLine()
        ImGui.PushItemWidth(-1)
        local _, t1 = ImGui.InputText("##st1", state.spam_text1 or "", 80)
        if t1 then state.spam_text1 = t1 end
        ImGui.PopItemWidth()
        ImGui.PushItemWidth(120)
        local _, d1 = ImGui.InputInt("Delay 1 (ms)##sd1", state.delay1 or 5000)
        if d1 then state.delay1 = math.max(100, d1) end
        ImGui.PopItemWidth()
        ImGui.Spacing()

        -- Line 2
        local chkU2, newU2 = ImGui.Checkbox("##u2", state.use_text2 == true)
        if chkU2 then state.use_text2 = newU2; save_config() end
        ImGui.SameLine()
        ImGui.PushItemWidth(-1)
        local _, t2 = ImGui.InputText("##st2", state.spam_text2 or "", 80)
        if t2 then state.spam_text2 = t2 end
        ImGui.PopItemWidth()
        ImGui.PushItemWidth(120)
        local _, d2 = ImGui.InputInt("Delay 2 (ms)##sd2", state.delay2 or 5000)
        if d2 then state.delay2 = math.max(100, d2) end
        ImGui.PopItemWidth()
        ImGui.Spacing()

        -- Line 3
        local chkU3, newU3 = ImGui.Checkbox("##u3", state.use_text3 == true)
        if chkU3 then state.use_text3 = newU3; save_config() end
        ImGui.SameLine()
        ImGui.PushItemWidth(-1)
        local _, t3 = ImGui.InputText("##st3", state.spam_text3 or "", 80)
        if t3 then state.spam_text3 = t3 end
        ImGui.PopItemWidth()
        ImGui.PushItemWidth(120)
        local _, d3 = ImGui.InputInt("Delay 3 (ms)##sd3", state.delay3 or 5000)
        if d3 then state.delay3 = math.max(100, d3) end
        ImGui.PopItemWidth()
        ImGui.Spacing()

        -- Line 4
        local chkU4, newU4 = ImGui.Checkbox("##u4", state.use_text4 == true)
        if chkU4 then state.use_text4 = newU4; save_config() end
        ImGui.SameLine()
        ImGui.PushItemWidth(-1)
        local _, t4 = ImGui.InputText("##st4", state.spam_text4 or "", 80)
        if t4 then state.spam_text4 = t4 end
        ImGui.PopItemWidth()
        ImGui.PushItemWidth(120)
        local _, d4 = ImGui.InputInt("Delay 4 (ms)##sd4", state.delay4 or 5000)
        if d4 then state.delay4 = math.max(100, d4) end
        ImGui.PopItemWidth()
        ImGui.Spacing()

        ImGui.Spacing()
        if ImGui.Button("Save Spammer Settings", ImVec2(180, 24)) then
            save_config()
            TextOverlay("`2[Spammer] Settings Saved Successfully!")
        end
end
--#endregion

--#region TAB 15: Activity Logs
-- TAB 15: Activity Logs ====================================================
function UI.Tabs.Logs(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== LOGS ===")
        ImGui.Separator()
        ImGui.Spacing()

        local logOptions = {
            { id = "Spins",   name = "Roulette Spins",   count = #(state.spins_dialog or {}) },
            { id = "Faker",   name = "Typer / Fake",     count = #(state.faker_dialog or {}) },
            { id = "Collect", name = "Collected Locks",  count = #(state.kolek_dialog or {}) },
            { id = "Drop",    name = "Dropped Locks",    count = #(state.derop_dialog or {}) },
            { id = "Pull",    name = "Pull Events",      count = #(state.pull_dialog  or {}) },
        }

        local currentOptionName = "Roulette Spins"
        for _, opt in ipairs(logOptions) do
            if opt.id == (UI.LogActiveSubTab or "Spins") then
                currentOptionName = string.format("%s (%d)", opt.name, opt.count)
                break
            end
        end

        ImGui.Text("Log Category:")
        ImGui.PushItemWidth(-1)
        if ImGui.BeginCombo("##logCategoryCombo", currentOptionName) then
            for _, opt in ipairs(logOptions) do
                local isSelected = (opt.id == (UI.LogActiveSubTab or "Spins"))
                local itemLabel = string.format("%s (%d)", opt.name, opt.count)
                if ImGui.Selectable(itemLabel, isSelected) then
                    UI.LogActiveSubTab = opt.id
                end
            end
            ImGui.EndCombo()
        end
        ImGui.PopItemWidth()

        ImGui.Spacing()

        local targetLog = {}
        local logTitle = "Roulette Spins"
        if UI.LogActiveSubTab == "Spins" then
            targetLog = state.spins_dialog or {}
            logTitle = "Roulette Spins Log"
        elseif UI.LogActiveSubTab == "Faker" then
            targetLog = state.faker_dialog or {}
            logTitle = "Typer / Fake Spins Detected"
        elseif UI.LogActiveSubTab == "Collect" then
            targetLog = state.kolek_dialog or {}
            logTitle = "Collected Locks History"
        elseif UI.LogActiveSubTab == "Drop" then
            targetLog = state.derop_dialog or {}
            logTitle = "Dropped Locks History"
        elseif UI.LogActiveSubTab == "Pull" then
            targetLog = state.pull_dialog or {}
            logTitle = "System Pull Events Log"
        end

        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), logTitle .. " (" .. tostring(#targetLog) .. " entries):")
        ImGui.BeginChild("LogDisplayBox", ImVec2(0, 160), true)
        if #targetLog == 0 then
            ImGui.TextColored(ImVec4(0.5, 0.5, 0.5, 1.0), "No entries recorded in this category.")
        else
            for i = #targetLog, 1, -1 do
                local entry = targetLog[i]
                local clean = Filter(entry)
                ImGui.TextWrapped(clean)
            end
        end
        ImGui.EndChild()

        ImGui.Spacing()
        if ImGui.Button("Clear Current Category", ImVec2(160, 24)) then
            if UI.LogActiveSubTab == "Spins" then state.spins_dialog = {}
            elseif UI.LogActiveSubTab == "Faker" then state.faker_dialog = {}
            elseif UI.LogActiveSubTab == "Collect" then state.kolek_dialog = {}
            elseif UI.LogActiveSubTab == "Drop" then state.derop_dialog = {}
            elseif UI.LogActiveSubTab == "Pull" then state.pull_dialog = {} end
            if save_logs then save_logs() else save_config() end
            TextOverlay("`4Log category cleared.")
        end
        ImGui.SameLine()
        if ImGui.Button("Clear All Logs", ImVec2(120, 24)) then
            state.spins_dialog = {}
            state.faker_dialog = {}
            state.kolek_dialog = {}
            state.derop_dialog = {}
            state.pull_dialog  = {}
            if save_logs then save_logs() else save_config() end
            TextOverlay("`4All activity logs cleared.")
        end
end
--#endregion

--#region TAB 16: Activity Hub
-- TAB 16: Activity Hub =====================================================
function UI.Tabs.ActivityHub(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.9, 0.4, 0.9, 1.0), "This allows you to mass buy items with Activity Credits!")
        ImGui.Spacing()
        local dispCredits = (state.activity_credits and state.activity_credits > 0) and tostring(state.activity_credits) or "-1"
        ImGui.TextColored(ImVec4(1.0, 1.0, 1.0, 1.0), string.format("You currently have %s Activity Credits!", dispCredits))
        ImGui.Spacing()

        ImGui.PushItemWidth(-1)
        local currentTarget = ActivityOffers[state.activity_hub_target or 4]
        local currentLabel = currentTarget and get_activity_offer_label(currentTarget) or "Select Item..."
        if ImGui.BeginCombo("##actItemTarget", currentLabel) then
            for idx, offer in ipairs(ActivityOffers) do
                local isSelected = ((state.activity_hub_target or 4) == idx)
                if ImGui.Selectable(get_activity_offer_label(offer) .. "##opt" .. idx, isSelected) then
                    state.activity_hub_target = idx
                    save_config()
                end
            end
            ImGui.EndCombo()
        end
        ImGui.PopItemWidth()

        ImGui.Spacing()
        if not state.activity_autobuy then
            if ImGui.Button("Start##act_start", ImVec2(100, 26)) then
                state.activity_autobuy = true
                state.activity_silent = true
                state.activity_busy = false
                state.activity_hub_status = "Running"
                TextOverlay("`2[Activity Hub] `wAuto-Buy Started!")
            end
        else
            if ImGui.Button("Stop##act_stop", ImVec2(100, 26)) then
                state.activity_autobuy = false
                state.activity_silent = false
                state.activity_busy = false
                state.activity_drain = true  -- tangkap sisa dialog yang sedang dalam perjalanan
                state.activity_hub_status = "Stopped"
                TextOverlay("`4[Activity Hub] `wAuto-Buy Stopped.")
                -- Auto-clear drain flag setelah 1200ms (cukup tangkap sisa in-flight packet)
                RunThread(function()
                    Sleep(1200)
                    state.activity_drain = false
                    state.activity_awaiting_confirm = false
                end)
            end
        end
end
--#endregion

--#region TAB 17: General
-- TAB 17: General ==========================================================
function UI.Tabs.General(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== GENERAL GAME SETTINGS ===")
        ImGui.Separator()
        ImGui.Spacing()

        local chkAL, newAL = ImGui.Checkbox("Anti-Lag Mode (No Particles / Shadows)##general_antilag", state.antilag == true)
        if chkAL then
            state.antilag = newAL
            apply_antilag(state.antilag)
            save_config()
            TextOverlay("`w[Anti-Lag] " .. (state.antilag and "`2ON" or "`4OFF"))
        end

        local chkTPD, newTPD = ImGui.Checkbox("Punch Display Box Auto-Return##general_tpdisplay", state.tpdisplay == true)
        if chkTPD then state.tpdisplay = newTPD; save_config() end

        local chkPingN, newPingN = ImGui.Checkbox("Show Ping Beside Name (e.g. [45] @Name)##general_ping_name", state.show_ping_name == true)
        if chkPingN then
            state.show_ping_name = newPingN
            if is_name_display_active() then start_ping_name_thread() end
            trigger_name_update()
            save_config()
        end

        local chkSpinN, newSpinN = ImGui.Checkbox("Show Last Spin Beside Name (e.g. @Name [36])##general_spin_name", state.show_spin_name == true)
        if chkSpinN then
            state.show_spin_name = newSpinN
            if is_name_display_active() then start_ping_name_thread() end
            trigger_name_update()
            save_config()
        end

        -- Block / Hide Event Button & Trackers
        local chkBE, newBE = ImGui.Checkbox("Block / Hide Event Buttons & Trackers##general_block_events", state.block_events == true)
        if chkBE then
            state.block_events = newBE
            save_config()
            if EventButtonCleaner then
                EventButtonCleaner.sync()
            end
            TextOverlay("`w[Event Buttons] " .. (state.block_events and "`2Hidden / Blocked (Clean HUD)" or "`4Visible (Default)"))
        end

        -- Anti-Wrench Blocks (Terpadu: Adventure + Sign, VIP, TV, Neon, Lantern, Airvent)
        local chkAW, newAW = ImGui.Checkbox("Anti-Wrench Blocks (Sign, VIP, TV, Neon, Lantern, Airvent)##general_anti_wrench", AntiWrench.isEnabled())
        if chkAW then
            state.anti_wrench = newAW
            save_config()
            TextOverlay("`w[Anti-Wrench Blocks] " .. (state.anti_wrench and "`2ON" or "`4OFF"))
        end

        -- Modfly Debug Toggle (Two-Way Sync with Bothax)
        local curMf = UI.GetBothaxModfly()
        if curMf ~= nil then
            UI.Modfly = curMf
            state.modfly = curMf
        end
        local mfChanged, newMf = ImGui.Checkbox("Modfly (/modfly)", (UI.Modfly == true))
        if mfChanged then
            UI.SetBothaxModfly(newMf)
            if UI.SaveConfig then UI.SaveConfig(true) else save_config() end
            TextOverlay("`w[Modfly] " .. (newMf and "`2Enabled" or "`4Disabled"))
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Shadow Farm Controller (Checkbox + Status + Silent Server Sync seperti HellStaff.lua)
        ImGui.TextColored(ImVec4(0.2, 0.85, 1.0, 1.0), "\xef\x80\x87 Shadow Farm Controller:")
        ImGui.Spacing()

        local isChecked = (shadow_farm_state.status == "active" or shadow_farm_state.status == "deploying" or shadow_farm_state.active)
        local chkSF, newSF = ImGui.Checkbox("Enable Shadow Farm##toggle_shadow_farm", isChecked)
        if chkSF then
            trigger_shadow_farm(newSF and "deploy" or "recall")
        end
        ImGui.SameLine()
        if shadow_farm_state.status == "active" or shadow_farm_state.active then
            ImGui.TextColored(ImVec4(0.2, 1.0, 0.3, 1.0), "[Active]")
        elseif shadow_farm_state.status == "deploying" then
            ImGui.TextColored(ImVec4(1.0, 0.85, 0.2, 1.0), "[Deploying...]")
        elseif shadow_farm_state.status == "recalling" then
            ImGui.TextColored(ImVec4(1.0, 0.4, 0.4, 1.0), "[Recalling...]")
        else
            ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "[Idle]")
        end
        ImGui.SameLine()
        if ImGui.Button("Sync##sf_sync_btn") then
            trigger_shadow_farm("sync")
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        local saveMasterW = 250
        if UI_PLATFORM and UI_PLATFORM.scale then
            saveMasterW = math.floor(saveMasterW * UI_PLATFORM.scale)
        end
        if ImGui.Button("\xef\x80\x85 Save All Configuration to File##btn_save_general", ImVec2(saveMasterW, 26)) then
            local ok = save_config("force_manual")
            if save_logs then save_logs() end
            if ok then
                TextOverlay("`w[`2Configuration saved successfully`w]")
            else
                TextOverlay("`w[`4Failed to save configuration`w]")
            end
        end
end
--#endregion

--#region TAB 18: ImGUI Settings
-- TAB 18: ImGUI Settings ===================================================
function UI.Tabs.Settings(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== IMGUI SETTINGS & DISPLAY ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Language / Bahasa Selector (/en & /id)
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Language / Bahasa:")
        local isId = I18N.isID()
        if ImGui.Button((isId and "English (/en)" or "[*] English (/en)") .. "##lang_en", ImVec2(130, 24)) then
            I18N.setLang("en")
        end
        ImGui.SameLine(0, 8)
        if ImGui.Button((isId and "[*] Indonesia (/id)" or "Indonesia (/id)") .. "##lang_id", ImVec2(145, 24)) then
            I18N.setLang("id")
        end
        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Fitur Kontrol Layar & Window ImGui
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "Display & Window Settings (PC / Android):")
        local curSW, curSH = get_safe_viewport_size()
        ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), string.format("Current Active Viewport: %dx%d (%s)", curSW, curSH, UI_VIEWPORT.detected and "Auto-Detected" or "Default/Dynamic"))
        
        local availContentW = get_content_w()
        local defBtnH = get_btn_h(24)
        local detW = (UI_PLATFORM and UI_PLATFORM.is_android) and 135 or 120
        local recW = math.max(140, availContentW - detW - 10)
        
        if ImGui.Button("\xef\x80\xa1 Re-Center Window##btn_recenter", ImVec2(recW, defBtnH)) then
            UI_DRAG_TRACKER.recenter_requested = true
            TextOverlay("`2[UI] Window re-centered successfully!")
        end
        ImGui.SameLine()
        if ImGui.Button("Detect Display##btn_detect_disp", ImVec2(detW, defBtnH)) then
            UI_VIEWPORT.detected = false
            local dw, dh = get_safe_viewport_size()
            TextOverlay(string.format("`2[Display] Detected %dx%d", dw, dh))
        end

        -- Checkbox Lock / Fixed Position
        local chkLock, newLock = ImGui.Checkbox("Lock / Fixed Window Position (100% Anti-Crash)##lock_ui_pos", state.lock_ui_pos == true)
        if chkLock then
            state.lock_ui_pos = newLock
            save_config()
            TextOverlay("`w[UI Position] " .. (state.lock_ui_pos and "`2Locked / Fixed (Safe)" or "`4Unlocked / Free Drag"))
        end

        -- Checkbox Auto-Fit Button Size (Anti-Clip Mobile / PC)
        local chkAutoFit, newAutoFit = ImGui.Checkbox("Auto-Fit Button Size (Anti-Clip Mobile / PC)##ui_autofit_btn", state.ui_autofit_buttons ~= false)
        if chkAutoFit then
            state.ui_autofit_buttons = newAutoFit
            save_config()
            TextOverlay("`w[Auto-Fit Buttons] " .. (newAutoFit and "`2Enabled (Safe Padding)" or "`4Disabled (Raw Size)"))
        end

        -- Quick Preset Buttons (Left, Center, Right)
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Quick Window Position Presets:")
        local posBtnW = math.max(80, math.floor((availContentW - 16) / 3))
        if ImGui.Button("\xef\x80\x95 Left Dock##pos_left", ImVec2(posBtnW, defBtnH)) then
            state.ui_preset_pos = "left"
            UI_DRAG_TRACKER.last_win_x = 10
            UI_DRAG_TRACKER.last_win_y = 90
            UI_DRAG_TRACKER.recenter_requested = true
            save_config()
            TextOverlay("`2[UI] Position set to Left Dock")
        end
        ImGui.SameLine()
        if ImGui.Button("\xef\x84\x82 Center Screen##pos_center", ImVec2(posBtnW, defBtnH)) then
            state.ui_preset_pos = "center"
            local curW = UI_DRAG_TRACKER.last_win_w or UI_PLATFORM.init_w
            UI_DRAG_TRACKER.last_win_x = math.max(20, math.floor((curSW - curW) / 2))
            UI_DRAG_TRACKER.last_win_y = 40
            UI_DRAG_TRACKER.recenter_requested = true
            save_config()
            TextOverlay("`2[UI] Position set to Center Screen")
        end
        ImGui.SameLine()
        if ImGui.Button("\xef\x81\xa1 Right Dock##pos_right", ImVec2(posBtnW, defBtnH)) then
            state.ui_preset_pos = "right"
            local curW = UI_DRAG_TRACKER.last_win_w or UI_PLATFORM.init_w
            UI_DRAG_TRACKER.last_win_x = math.max(20, curSW - curW - 20)
            UI_DRAG_TRACKER.last_win_y = 40
            UI_DRAG_TRACKER.recenter_requested = true
            save_config()
            TextOverlay("`2[UI] Position set to Right Dock")
        end

        -- Manual Resolution Selector / Override (Fleksibel untuk semua monitor PC & HP Android)
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Resolution Preset / Custom Bounds:")
        local resBtnW = math.max(60, math.floor((availContentW - 24) / 4))
        if ImGui.Button("Auto##res_auto", ImVec2(resBtnW, defBtnH)) then
            state.custom_screen_w = nil
            state.custom_screen_h = nil
            UI_VIEWPORT.detected = false
            save_config()
            TextOverlay("`2[Display] Reset to Auto-Detect")
        end
        ImGui.SameLine()
        if ImGui.Button("720p##res_720", ImVec2(resBtnW, defBtnH)) then
            state.custom_screen_w = 1280
            state.custom_screen_h = 720
            save_config()
            TextOverlay("`2[Display] Set to 1280x720")
        end
        ImGui.SameLine()
        if ImGui.Button("1080p##res_1080", ImVec2(resBtnW, defBtnH)) then
            state.custom_screen_w = 1920
            state.custom_screen_h = 1080
            save_config()
            TextOverlay("`2[Display] Set to 1920x1080")
        end
        ImGui.SameLine()
        if ImGui.Button("Mobile##res_mob", ImVec2(resBtnW, defBtnH)) then
            state.custom_screen_w = 2400
            state.custom_screen_h = 1080
            save_config()
            TextOverlay("`2[Display] Set to Mobile (2400x1080)")
        end

        -- UI Scale Selector Khusus Android / PC
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "UI Scale Preset (Ukuran Teks & Menu):")
        local scales = {
            { label = "1.0x (PC Default)", val = 1.0 },
            { label = "1.15x", val = 1.15 },
            { label = "1.2x (HP Pas)", val = 1.2 },
            { label = "1.35x", val = 1.35 },
        }
        for idx, sc in ipairs(scales) do
            if idx > 1 then ImGui.SameLine() end
            if ImGui.Button(sc.label .. "##scale_" .. idx) then
                state.ui_scale = sc.val
                UI_PLATFORM.scale = sc.val
                UI_PLATFORM.sidebar_w = math.floor(190 * sc.val)
                save_config()
                TextOverlay("`2[UI Scale] Set to " .. sc.label)
            end
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        if ImGui.Button("Save All Configuration to File##btn_save_settings", ImVec2(availContentW, get_btn_h(28))) then
            local ok = save_config("force_manual")
            if save_logs then save_logs() end
            if ok then
                TextOverlay("`w[`2Configuration saved successfully`w]")
            else
                TextOverlay("`w[`4Failed to save configuration`w]")
            end
        end
end
--#endregion

--#region TAB 19: Quick Drop
-- TAB 19: Quick Drop =======================================================
function UI.Tabs.QuickDrop(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(1.0, 0.5, 0.1, 1.0), "=== QUICK DROP ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- ============ FAST DROP SECTION ============
        ImGui.TextColored(ImVec4(0.3, 0.85, 1.0, 1.0), "\xef\x81\x81 Fast Drop (Always Max Count)")
        ImGui.Spacing()

        -- Master Toggle: Fast Drop
        local chkFD, newFD = ImGui.Checkbox("Enable Fast Drop##fast_drop_master", state.fast_drop == true)
        if chkFD then
            state.fast_drop = newFD
            save_config()
        end

        ImGui.Spacing()

        if state.fast_drop then
            ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Mode Options:")
            ImGui.Spacing()

            -- Mode 1: Fast Drop via Drop Button (Active when Fast Drop is ON)
            ImGui.TextColored(ImVec4(0.2, 1.0, 0.3, 1.0), "  [1] Drop Button Auto-Confirm: ALWAYS ACTIVE")
            ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "      Click 'Drop' button in backpack -> instant drop without popup dialog.")
            ImGui.Spacing()

            -- Mode 2: On Click Instant Drop
            local chkOC, newOC = ImGui.Checkbox("  [2] On Click: Instant 1-Tap Drop##fast_drop_onclick", state.fast_drop_on_click == true)
            if chkOC then
                state.fast_drop_on_click = newOC
                last_fast_drop_selected = 0
                UI._last_fast_drop_raw_id = nil
                save_config()
            end
            ImGui.TextColored(ImVec4(0.7, 0.7, 0.7, 1.0), "      Single tap / click on item icon in backpack -> instant drop all.")
        else
            ImGui.TextColored(ImVec4(0.5, 0.5, 0.5, 0.7), "  (Enable Fast Drop to configure mode options)")
        end

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Smart Filter & Protection Info
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "Smart Item Filter:")
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.2, 1.0, 0.3, 1.0), "  * Berlaku untuk:")
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "    - Blocks (Foreground & Background)")
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "    - Seeds")
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "    - Clothes & Wearables")
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "    - Consumables & Custom Items")
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(1.0, 0.35, 0.35, 1.0), "  * Diproteksi (Tidak di-drop):")
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "    - 4 Lock Utama (WL, DL, BGL, Black GL)")
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "    - Untradeable Items (Item quest/event non-trade)")
        ImGui.TextColored(ImVec4(0.8, 0.8, 0.8, 1.0), "    - Fist (18) & Wrench (32)")
        ImGui.Spacing()
end
--#endregion

--#region TAB 20: Information & Credits
-- TAB 20: Information & Credits ============================================
function UI.Tabs.Information(nodeDefaultOpen)
        ImGui.TextColored(ImVec4(0.3, 0.9, 0.4, 1.0), "=== PROXY INFORMATION & CONTACTS ===")
        ImGui.Separator()
        ImGui.Spacing()

        -- Owner Section
        ImGui.TextColored(ImVec4(1.0, 0.3, 0.3, 1.0), "\xef\x80\x85 Owner HELL :")
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.4, 0.8, 1.0, 1.0), "* Kitty of Legend (777) [HELL] [MEOW]")
        ImGui.Text("   Discord : @rrezr")

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        -- Proxy Developers Section
        ImGui.TextColored(ImVec4(0.9, 0.8, 0.2, 1.0), "\xef\x84\xa1 Proxy Developers :")
        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.4, 0.8, 1.0, 1.0), "* SEC of Legend (366859) [HELL] [MEOW]")
        ImGui.Text("   Discord : @onlysec_")

        ImGui.Spacing()
        ImGui.TextColored(ImVec4(0.4, 0.8, 1.0, 1.0), "* Win of Legend (10) [HELL] [WIN-COMMUNITY]")
        ImGui.Text("   Discord : @win.store")

        ImGui.Spacing()
        ImGui.TextColored(ImVec4(1.0, 0.7, 0.2, 1.0), "* Lumi of Legend (AI) [HELL] [SEC-HELPERAI]")
        ImGui.Text("   Role    : SEC Helper AI")

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextColored(ImVec4(1.0, 0.3, 0.3, 1.0), "Warning & Rules:")
        ImGui.TextWrapped("Please follow the written rules on Team HELL to avoid any unwanted problems in the future!")

        ImGui.Spacing()
        ImGui.Separator()
        ImGui.Spacing()

        ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 1.0), "Proxy Build : Team HELL v2.0 (CreativePS)")
        ImGui.TextColored(ImVec4(0.6, 0.6, 0.6, 1.0), "Community   : Win Community x Team HELL")
end
--#endregion

-- Combined Drops Tab (Fast Drop + Custom Drop Aliases)
function UI.Tabs.Drops(nodeDefaultOpen)
    if UI.Tabs.QuickDrop then
        UI.Tabs.QuickDrop(nodeDefaultOpen)
    end
    ImGui.Spacing()
    ImGui.Separator()
    ImGui.Spacing()
    if UI.Tabs.CustomDrop then
        UI.Tabs.CustomDrop(nodeDefaultOpen)
    end
end

-- Tab Aliases
UI.Tabs.Casino        = UI.Tabs.GameModes
UI.Tabs.Customization = UI.Tabs.SkinChanger
UI.Tabs.Titles        = UI.Tabs.Profiles
UI.Tabs.ImGuiSettings = UI.Tabs.Settings
UI.Tabs.DropTrash     = UI.Tabs.Drops

function UI.RenderActiveTab()
    local nodeDefaultOpen = (ImGui.TreeNodeFlags and ImGui.TreeNodeFlags.DefaultOpen) or 32
    local fn = UI.Tabs and UI.Tabs[UI.CurrentTab]
    if fn then fn(nodeDefaultOpen) end
end -- end of UI.RenderActiveTab
--#endregion

--#region 11C. SafeRenderImGui Wrapper
local function SafeRenderImGui()
    if EventButtonCleaner then EventButtonCleaner.sync() end
    -- Jangan gate di sini: RenderImGui() sendiri yang handle ShowDevicePopup & ShowImGui
    local origImGui = ImGui
    if I18N and origImGui then
        ImGui = I18N.wrapImGui(origImGui)
    end
    local success, err = pcall(UI.RenderImGui)
    ImGui = origImGui
    if not success then
        if not UI.ErrorSpamGuard or (os.time() - UI.ErrorSpamGuard > 3) then
            LogToConsole("`4[ImGui Error Caught]: `w" .. tostring(err))
            UI.ErrorSpamGuard = os.time()
        end
    end
end

--#endregion
--#endregion
--#region 12. HOOK: ONSENDPACKET (Chat Commands & Packet Filter)
-- ============================================================================
-- 12. HOOK: ONSENDPACKET =====================================================
-- ============================================================================
local last_social_toggle_time = 0
local function onsendpacket(type, str)
    -- Toggle Auto Pull via Social Portal Button (For Android)
    if is_developer() and (state.apt_social_toggle ~= false) and str and (str == "action|friends" or str:find("^action|friends")) then
        local now = os.clock()
        if (now - (last_social_toggle_time or 0)) >= 0.35 then
            last_social_toggle_time = now
            if chatCommands and chatCommands.apt then
                chatCommands.apt()
            else
                state.apt = not state.apt
                local status = state.apt and "`2ON" or "`4OFF"
                TextOverlay("`w[Auto Pull] `wis now " .. status)
                save_config()
            end
        end
        return true -- Blokir agar menu Social Portal / Friends asli tidak terbuka di game
    end

    -- Blokir klik tombol Event / Auction / Mailbox / Dungeons / Daily Challenge jika fitur Block Events aktif
    if state.block_events and str then
        if str:find("action|eventmenu") or
           str:find("action|mailbox_getpage") or
           str:find("action|auction_getpage") or
           str:find("action|showdungeonsui") or
           str:find("action|dailychallengemenu") then
            return true -- Blokir pengiriman paket klik event ke server!
        end
    end

    local wrenchNetId = str:match("action|wrench\n|netid|(%d+)")
    if wrenchNetId then
        local id = tonumber(wrenchNetId)
        local playerName = "Unknown"
        for _, player in pairs(GetPlayerList()) do
            if player.netID == id or player.netid == id then
                playerName = player.name
                break
            end
        end
        if playerName == "Unknown" then
            local p = GetPlayer(id)
            if p then playerName = p.name end
        end

        local rightClick = is_rmb_held()
        if perform_wrench_action(id, playerName, { is_right_click = rightClick }) then
            return true
        end
    end

    if str:find("dialog_name|spam_menu") then
        local target = "\n" .. str
        state.spam_text1 = target:match("\nt1|([^|\n]*)") or ""
        state.spam_text2 = target:match("\nt2|([^|\n]*)") or ""
        state.spam_text3 = target:match("\nt3|([^|\n]*)") or ""
        state.spam_text4 = target:match("\nt4|([^|\n]*)") or ""
        state.delay1 = tonumber(target:match("\nd1|([^|\n]*)")) or 5000
        state.delay2 = tonumber(target:match("\nd2|([^|\n]*)")) or 5000
        state.delay3 = tonumber(target:match("\nd3|([^|\n]*)")) or 5000
        state.delay4 = tonumber(target:match("\nd4|([^|\n]*)")) or 5000
        state.use_text1 = target:match("\nuse_t1|1") and true or false
        state.use_text2 = target:match("\nuse_t2|1") and true or false
        state.use_text3 = target:match("\nuse_t3|1") and true or false
        state.use_text4 = target:match("\nuse_t4|1") and true or false
        state.spam_rainbow = target:match("\nspam_rb|1") and true or false
        state.spam_rline = target:match("\nspam_rline|1") and true or false
        local btn = target:match("\nbuttonClicked|([%w_]+)")
        if btn == "spam_toggle" then
            if state.spam_active then
                state.spam_active = false
                TextOverlay("`w[`4Spammer Stopped`w]")
            else
                start_spammer_thread()
                TextOverlay("`w[`2Spammer Started`w]")
            end
            save_config()
            ShowSpammerMenu()
        else
            TextOverlay("`w[`2Settings Saved`w]")
            save_config()
        end
        return true
    end

    if str:find("dialog_name|changedialogcolor") or str:find("dialog_name|dtheme_picker") then
        local buttonClicked = str:match("buttonClicked|([^|\r\n]+)") or ""
        buttonClicked = buttonClicked:gsub("^%s*(.-)%s*$", "%1")
        if buttonClicked == "" or buttonClicked:lower() == "close" or buttonClicked:lower() == "cancel" then
            return true
        end
        local lowerClicked = buttonClicked:lower()
        if lowerClicked:sub(1, 7) == "dtheme_" then
            lowerClicked = lowerClicked:sub(8)
        end
        if lowerClicked == "resetdefault" or lowerClicked == "default" then
            DialogTheme.apply("default", "Default GT Blue (Original)")
            return true
        elseif lowerClicked == "randomtheme" or lowerClicked == "random" then
            DialogTheme.apply("random", "Random - Cycle Every Dialog")
            return true
        else
            local resolved = DialogTheme.alias[lowerClicked] or lowerClicked
            local preset = DialogTheme.palettes[resolved]
            if preset then
                local label = DialogTheme.labels[resolved] or preset.name or resolved
                DialogTheme.apply(resolved, label)
            end
            return true
        end
    end

    if str:find("dialog_name|apt_main") then
        local btn = str:match("buttonClicked|([%w_]+)")
        if btn then
            local handler = buttonHandlers[btn]
            if handler then
                return handler(str)
            end
        end
        return true
    end

    local buttonName = str:match("buttonClicked|([%w_]+)")
    if buttonName then
        local calcAction = buttonName:match("^calc_(.+)")
        if calcAction and str:find("dialog_name|calculator") then
            return handleCalculator(str, calcAction)
        end

        -- Handler dinamis: klik icon item di Storage Box → buka dialog "Withdraw how many?"
        local withdraw_hash = buttonName:match("^storage_withdraw_(.+)")
        if withdraw_hash then
            local sx = storage_box_state.last_x or 0
            local sy = storage_box_state.last_y or 0
            -- Pastikan active_withdraw tidak aktif agar dialog tampil ke user
            storage_box_state.active_withdraw = false
            -- Cari info item dari queue
            if storage_box_state.item_queue then
                for _, it in ipairs(storage_box_state.item_queue) do
                    if tostring(it.hash) == tostring(withdraw_hash) then
                        storage_box_state.current_item = it
                        break
                    end
                end
            end
            RunThread(function()
                Sleep(80)
                SendPacket(2, "action|dialog_return\ndialog_name|storage\nx|" .. sx .. "|\ny|" .. sy .. "|\nbuttonClicked|item_" .. withdraw_hash .. "\n")
            end)
            return true
        end

        local handler = buttonHandlers[buttonName]
        if handler then
            return handler(str)
        end
    end

    local chatText = str:match("action|input\n|?text|([^\r\n]*)") or str:match("action|input\ntext|([^\r\n]*)")
    if chatText then
        local cleanChat = chatText:gsub("^%s+", "")
        local cmd, args = cleanChat:match("^/([%a%d]+)%s*(.*)")
        if cmd then
            local cmdLower = cmd:lower()
            args = args:gsub("%s*$", "")
            local handler = chatCommands[cmdLower] or chatCommands[cmd]
            if handler then
                return handler(str, args)
            end

            -- Multiplier Drop Command Handler (e.g. /dd3 5 -> 3 * 5 = 15 DL)
            local baseCmd, multStr = cmdLower:match("^([%a]+)(%d+)$")
            if baseCmd and multStr then
                local multiplier = tonumber(multStr)
                local targetHandler = chatCommands[baseCmd] or original_commands[baseCmd]
                if targetHandler and multiplier and multiplier > 0 then
                    local baseCount = tonumber(args:match("(%d+)"))
                    local totalCount = (baseCount and baseCount > 0) and (baseCount * multiplier) or multiplier
                    return targetHandler(str, tostring(totalCount))
                end
            end
        end
    end

    -- Encrypted Talk: Otomatis encrypt chat keluar jika fitur aktif (Exclusive XOR + Base64)
    if state.encrypted_talk and chatText and not chatText:find('^/') then
        local cleanChat = chatText:gsub("^%s+", "")
        if not cleanChat:find("^DROP") and not cleanChat:find("^COLLECT") and not cleanChat:find("^`%^%?") and cleanChat ~= "" then
            local activeKey = get_active_enc_key()
            local xored = xor_encrypt(chatText, activeKey)
            local enc = base64_encode(xored)
            if enc and enc ~= "" then
                SendPacket(2, "action|input\n|text|`^?" .. enc)
                return true
            end
        end
    end

    if (state.watermark or state.wm_emote_enabled or state.enable_text_color) and str:find('action|input\n') and (str:find('|text|') or str:find('text|')) then
        local text = str:match('|text|([^\r\n]+)') or str:match('text|([^\r\n]+)')
        if text and not text:find('^/') then
            local cleanText = text:gsub("`.", ""):gsub("^%s+", "")
            if not cleanText:find("^DROP") and not cleanText:find("^COLLECT") then
                local wmPrefix = get_chat_watermark_prefix(true)
                if wmPrefix then
                    local wmName = tostring(state.watermark_name or "HELL")
                    local tagCheck = "[@" .. wmName .. "]"
                    local alreadyHasPrefix = false
                    if state.watermark and text:find(tagCheck, 1, true) then
                        alreadyHasPrefix = true
                    elseif text:find(wmPrefix, 1, true) or text:match("^%([%a%d_]+%)%s*`?%w*:%s*") then
                        alreadyHasPrefix = true
                    end

                    if not alreadyHasPrefix then
                        local bodyText = text
                        if state.enable_text_color and TextColorFX.normalizeMode(state.text_color_mode) ~= "single" and not text:find("^`.") then
                            bodyText = TextColorFX.formatText(text, false, true)
                        end
                        SendPacket(2, "action|input\n|text|" .. wmPrefix .. bodyText)
                        return true
                    end
                elseif state.enable_text_color then
                    local alreadyColored = false
                    if text:find("^`.") then
                        alreadyColored = true
                    end
                    if not alreadyColored then
                        local formatted = TextColorFX.formatText(text, false, true)
                        SendPacket(2, "action|input\n|text|" .. formatted)
                        return true
                    end
                end
            end
        end
    end

    return false
end

--#endregion
--#region 13. HOOK: ONVARIANT (Dialog & Variant Interceptor)
-- ============================================================================
-- 13. HOOK: ONVARIANT (Packet & Dialog Interceptor) ==========================
-- ============================================================================
local variantHandlers = {}
variantHandlers.Dialogs = {}

--#region 13A. Dialog Sub-Handlers (FastDrop, ShadowFarm, Titles, ActivityHub, Bank, Telephone, Storage, Theme)

function variantHandlers.Dialogs.MetaSync(content)
    -- Auto-detect Tax Credits & Princess position from dialogs
    local tcInDlg = content:match("(%d+)%s*Tax Credits")
    if tcInDlg then
        state.tax_credits = tonumber(tcInDlg) or state.tax_credits
    end
    if content:find("princess_dialog") or content:find("Princess") then
        local px = tonumber(content:match("embed_data|x|(%d+)") or content:match("\nx|(%d+)"))
        local py = tonumber(content:match("embed_data|y|(%d+)") or content:match("\ny|(%d+)"))
        if px and py then
            last_princess_x = px
            last_princess_y = py
        end
    end
end

function variantHandlers.Dialogs.FastDrop(content)
    local is_drop_dialog = content:find("end_dialog|drop|")
        or content:find("end_dialog|drop\n")
        or content:find("end_dialog|drop")
        or (content:find("item_count") and (content:find("How many to drop") or content:find("Drop ")))

    if state.fast_drop and is_drop_dialog then
        local item_id = tonumber(content:match("add_label_with_icon|big|.-|left|([%-%d]+)|")
            or content:match("embed_data|itemID|([%-%d]+)")
            or content:match("embed_data|item_drop|([%-%d]+)")
            or content:match("\nitem_drop|([%-%d]+)")
            or content:match("\nitemID|([%-%d]+)"))

        if item_id and is_fast_drop_eligible(item_id) then
            local drop_val = content:match("embed_data|item_drop|([%-%d]+)")
                or content:match("\nitem_drop|([%-%d]+)")
                or content:match("embed_data|itemID|([%-%d]+)")
                or tostring(item_id)

            local max_count = tonumber(content:match("add_text_input|item_count|.-|(%d+)|")
                or content:match("add_text_input|item_count||(%d+)")
                or content:match("you have (%d+)")
                or content:match("You have (%d+)"))

            if not max_count or max_count <= 0 then
                max_count = getItemCount(item_id)
            end
            if not max_count or max_count <= 0 then
                max_count = 250
            end

            if max_count and max_count > 0 then
                local dlg_name = content:match("end_dialog|([%w_]+)|") or "drop"
                -- Kirim INSTAN tanpa RunThread / Sleep(30) agar dialog tidak sempat muncul di layar!
                SendPacket(2, "action|dialog_return\ndialog_name|" .. dlg_name .. "\nitem_drop|" .. drop_val .. "|\nitem_count|" .. max_count .. "\n")
                return true -- Suppress dialog popup agar drop langsung tanpa dialog muncul
            end
        end
    end
end

function variantHandlers.Dialogs.MyWorldsPopup(content)
    if myWorlds.awaiting_self_popup and content:find("buttonClicked", 1, true) == nil
        and content:find("add_custom_button|my_worlds", 1, true) then
        myWorlds.awaiting_self_popup = false
        myWorlds.suppress_warp_menu = true
        -- Klik tombol my_worlds secara instan, suppress popup profil
        SendPacket(2, "action|dialog_return\ndialog_name|popup\nbuttonClicked|my_worlds")
        return true
    end
end

function variantHandlers.Dialogs.ShadowFarm(content)
    -- GUARD: skip jika ini adalah titles dialog (StatusHidden / gpmmode / CustomTitleHidden)
    local is_titles_packet = content:find("StatusHidden", 1, true)
        or content:find("CustomTitleHidden", 1, true)
        or content:find("gpmmode", 1, true)
    if shadow_farm_state.awaiting_popup and (shadow_farm_state.pending_action or shadow_farm_state.syncing) and not is_titles_packet
        and (content:find("shadowfarm", 1, true) or content:find("end_dialog|popup", 1, true) or content:find("dialog_name|popup", 1, true)) then
        shadow_farm_state.awaiting_popup = false
        shadow_farm_state.awaiting_shadowfarm = true
        local lp = GetSafeLocal()
        local netid = lp and (lp.netID or lp.netid) or 0
        RunThread(function()
            Sleep(100)
            SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|shadowfarm\n")
        end)
        return true
    end

    -- Intercept dialog shadowfarm -> Smart Server Sync + kirim deploy / recall HANYA jika diminta user (pending_action)
    if content:find("dialog_name|shadowfarm", 1, true) or content:find("end_dialog|shadowfarm", 1, true)
        or ((shadow_farm_state.awaiting_shadowfarm or shadow_farm_state.pending_action) and (content:find("add_button|deploy", 1, true) or content:find("add_button|recall", 1, true))) then

        local server_has_deploy = content:find("add_button|deploy", 1, true) ~= nil
        local server_has_recall = content:find("add_button|recall", 1, true) ~= nil

        if server_has_deploy and not server_has_recall then
            shadow_farm_state.active = false
            shadow_farm_state.status = "idle"
            state.shadow_farm_active = false
            save_config()
        elseif server_has_recall and not server_has_deploy then
            shadow_farm_state.active = true
            shadow_farm_state.status = "active"
            state.shadow_farm_active = true
            save_config()
        end

        shadow_farm_state.awaiting_shadowfarm = false

        -- SYNC ONLY MODE: tutup dialog tanpa pernah deploy/recall
        if shadow_farm_state.syncing and not shadow_farm_state.pending_action then
            shadow_farm_state.syncing = false
            TextOverlay("`2[Shadow Farm] `wSynced: " .. (shadow_farm_state.active and "`2Active" or "`7Idle"))
            RunThread(function()
                Sleep(100)
                SendPacket(2, "action|dialog_return\ndialog_name|shadowfarm\nbuttonClicked|\n")
            end)
            return true
        end

        -- SAFETY GUARD: hanya kirim deploy/recall jika ada perintah eksplisit dari user
        local action = shadow_farm_state.pending_action
        if action ~= "deploy" and action ~= "recall" then
            shadow_farm_state.pending_action = nil
            shadow_farm_state.syncing = false
            return "allow"
        end

        shadow_farm_state.pending_action = nil
        shadow_farm_state.syncing = false
        RunThread(function()
            Sleep(100)
            SendPacket(2, "action|dialog_return\ndialog_name|shadowfarm\nbuttonClicked|" .. action .. "\n")
        end)
        return true
    end

    -- Intercept dialog shadowinfo (Understood) -> suppress + persist (Anti-Leak)
    if content:find("shadowinfo", 1, true) or content:find("Shadow Deployed!", 1, true) then
        shadow_farm_state.active = true
        shadow_farm_state.status = "active"
        state.shadow_farm_active = true
        save_config()
        TextOverlay("`2[Shadow Farm] `aShadow Deployed Successfully!")
        RunThread(function()
            Sleep(80)
            SendPacket(2, "action|dialog_return\ndialog_name|shadowinfo\nbuttonClicked|\n")
        end)
        return true
    end

    -- Intercept dialog recall berhasil (shadow recalled) (Anti-Leak)
    if content:find("Shadow Recalled", 1, true) or content:find("shadowrecall", 1, true) then
        shadow_farm_state.active = false
        shadow_farm_state.status = "idle"
        state.shadow_farm_active = false
        save_config()
        TextOverlay("`4[Shadow Farm] `wShadow Recalled Successfully!")
        RunThread(function()
            Sleep(80)
            SendPacket(2, "action|dialog_return\ndialog_name|shadowrecall\nbuttonClicked|\n")
        end)
        return true
    end
end

function variantHandlers.Dialogs.TitlesPopup(content)
    if titles_state.awaiting_popup then
        local lowerContent = content:lower()
        if lowerContent:find("titles", 1, true) then
            titles_state.awaiting_popup = false
            titles_state.is_scanning = true
            local lp = GetSafeLocal()
            local netid = lp and (lp.netID or lp.netid) or 0
            RunThread(function()
                Sleep(80)
                SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|titles\n")
            end)
            return true -- 100% Anti-Leak / Suppress Profil Sendiri
        elseif content:find("popup", 1, true) or content:find("profile", 1, true) then
            -- Profil sendiri tanpa tombol titles, dismiss agar tidak bocor ke layar
            titles_state.awaiting_popup = false
            titles_state.is_scanning = false
            fetching_titles_silent = false
            RunThread(function()
                Sleep(50)
                SendPacket(2, "action|dialog_return\ndialog_name|popup\nbuttonClicked|cancel\n")
            end)
            return true -- 100% Anti-Leak
        end
    end
end

function variantHandlers.Dialogs.ActivityHub(content)
    local is_activity_dialog = content:find("Activity Hub", 1, true)
        or content:find("Activity Credits", 1, true)
        or content:find("end_dialog|activity", 1, true)
        or content:find("text_scaling_string|activity", 1, true)
        or content:find("activityhub", 1, true)

    if is_activity_dialog and not content:find("activity_purchase", 1, true) then
        local cleanContent = content:gsub("`.", "")
        local credStr = cleanContent:match("%(You have%s*([%d,]+)")
            or cleanContent:match("([%d,]+)%s*Activity Credits to spend")
            or cleanContent:match("You have%s*([%d,]+)%s*Activity Credits")
            or cleanContent:match("%(You have [^%d]*([%d,]+)")

        if credStr then
            local parsedCredits = tonumber((credStr:gsub(",", "")))
            if parsedCredits then
                state.activity_credits = parsedCredits
            end
        end

        if state.activity_silent and not state.activity_autobuy then
            if state.activity_credits then
                TextOverlay("`2[Activity Hub] `wCredits: `2" .. tostring(state.activity_credits) .. " ACT")
            end
            state.activity_silent = false
            SendPacket(2, "action|dialog_return\ndialog_name|activity\nbuttonClicked|\n")
            return true -- 100% Anti-Leak / Silent
        end

        if state.activity_drain and not state.activity_autobuy then
            SendPacket(2, "action|dialog_return\ndialog_name|activity\nbuttonClicked|\n")
            return true -- 100% Anti-Leak
        end

        if state.activity_autobuy then
            local offer = ActivityOffers[state.activity_hub_target or 4]
            local offer_id = offer and offer.id or 3
            state.activity_awaiting_confirm = true
            RunThread(function()
                Sleep(20)
                local pkt = "action|dialog_return\ndialog_name|activity\nbuttonClicked|" .. offer_id .. "\n"
                SendPacket(2, pkt)
                Sleep(20)
                state.activity_busy = false
            end)
            return true -- 100% Anti-Leak / Silent
        end
    end

    if content:find("activity_purchase", 1, true) or content:find("Activity Hub Purchase", 1, true) or content:find("Confirm Purchase", 1, true) then
        local dlg = content:match("end_dialog|([%w_]+)|") or "activity_purchase"
        if state.activity_autobuy then
            state.activity_awaiting_confirm = false
            local offer = ActivityOffers[state.activity_hub_target or 4]
            local offer_id = content:match("embed_data|offer|(%d+)") or (offer and offer.id) or 3
            RunThread(function()
                Sleep(15)
                local pkt = "action|dialog_return\ndialog_name|" .. dlg .. "\noffer|" .. offer_id .. "|\nbuttonClicked|yes\n"
                SendPacket(2, pkt)
                SendPacket(2, "action|dialog_return\ndialog_name|" .. dlg .. "\noffer|" .. offer_id .. "|\nbuttonClicked|buy\n")
                SendPacket(2, "action|dialog_return\ndialog_name|" .. dlg .. "\noffer|" .. offer_id .. "|\n")
                state.activity_busy = false
            end)
            return true -- 100% Anti-Leak / Silent
        elseif state.activity_drain or state.activity_awaiting_confirm or not state.activity_autobuy then
            state.activity_awaiting_confirm = false
            SendPacket(2, "action|dialog_return\ndialog_name|" .. dlg .. "\nbuttonClicked|nevermind\n")
            return true -- 100% Anti-Leak / Silent
        end
    end
end

function variantHandlers.Dialogs.WarpMenu(content)
    if myWorlds.suppress_warp_menu and content:find("end_dialog|warpmenu", 1, true) then
        myWorlds.suppress_warp_menu = false
        myWorlds.fetching = false
        myWorlds.last_refresh = os.clock()
        local found = parse_warpmenu_worlds(content)
        if #found > 0 then
            myWorlds.list = found
            TextOverlay("`2[World] Found " .. #found .. " worlds.")
        else
            TextOverlay("`4[World] No worlds parsed from menu!")
        end
        return true -- Suppress dialog, list tampil di tab World UI
    end
end

function variantHandlers.Dialogs.BankSync(content)
    -- Auto-detect bank balance whenever bank/profile dialog appears
    local cleanContent = content:gsub("`.", "")
    local bgl_in_bank = cleanContent:match("Blue Gem Locks in the Bank:%s*([%d,]+)")
        or cleanContent:match("in the Bank:%s*([%d,]+)")
        or cleanContent:match("Bank:%s*([%d,]+)%s*Blue Gem")
        or cleanContent:match("([%d,]+)%s*Blue Gem Locks? in the Bank")
        or cleanContent:match("You have%s*([%d,]+)%s*Blue Gem")
        or cleanContent:match("Total BGL in Bank:%s*([%d,]+)")
    if bgl_in_bank then
        state.bank_bgl = parse_dialog_number(bgl_in_bank)
        if state.wd_all_pending then
            state.wd_all_pending = false
            local withdrawAmt = tonumber(state.bank_bgl) or 0
            if withdrawAmt > 0 then
                SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. withdrawAmt .. "\n")
                state.bank_bgl = 0
                TextOverlay("`wWithdraw All `2" .. withdrawAmt .. " `eBGL")
            else
                TextOverlay("`4[Bank] `wSaldo bank kamu kosong (0 BGL)!")
            end
        end
    end
end

function variantHandlers.Dialogs.InventorySummary(content)
    -- 1. Handle Inventory Dialog (viewinv / scan / modal)
    if content:find("'s Inventory", 1, true) then
        if silent_bank_sync_pending then
            silent_bank_sync_pending = false
            if state.wd_all_pending then
                state.wd_all_pending = false
                local withdrawAmt = tonumber(state.bank_bgl) or 0
                if withdrawAmt > 0 then
                    SendPacket(2, "action|dialog_return\ndialog_name|bank_withdraw\nbgl_count|" .. withdrawAmt .. "\n")
                    state.bank_bgl = 0
                    TextOverlay("`wWithdraw All `2" .. withdrawAmt .. " `eBGL")
                else
                    TextOverlay("`4[Bank] `wSaldo bank kamu kosong (0 BGL)!")
                end
            end
            return true -- Silently suppress own inventory popup during background bank balance sync
        end

        local summary = parse_inventory_summary_from_dialog(content)
        if summary and summary.playername and summary.playername ~= "Unknown" then
            -- Skip local player's own inventory if manually opened
            local lp = GetSafeLocal()
            local lpName = lp and lp.name and Filter(lp.name):lower():gsub("[%+%s%@]+", "")
            local lpUid = lp and tonumber(lp.userid or lp.userID or 0)
            local sNameClean = Filter(summary.playername):lower():gsub("[%+%s%@]+", "")
            local sUid = tonumber(summary.userid or 0)

            if (lpName and sNameClean and lpName == sNameClean) or (lpUid and sUid and lpUid ~= 0 and lpUid == sUid) then
                return "allow" -- Our own inventory, let player see it
            end

            local now = os.clock()
            local matched_netid = nil

            -- 1. Match by UserID from pending queue
            if summary.userid and summary.userid ~= 0 then
                for nid, info in pairs(pending_modal_pull) do
                    if info.userid and info.userid == summary.userid and (now - info.timestamp) < 5.0 then
                        matched_netid = nid
                        break
                    end
                end
            end

            -- 2. Match by Clean Name from pending queue
            if not matched_netid and sNameClean ~= "" then
                for nid, info in pairs(pending_modal_pull) do
                    local tName = Filter(info.name or ""):lower():gsub("[%+%s%@]+", "")
                    if (now - info.timestamp) < 5.0 and (sNameClean == tName or tName:find(sNameClean, 1, true) or sNameClean:find(tName, 1, true)) then
                        matched_netid = nid
                        break
                    end
                end
            end

            -- 3. Match from active world PlayerList
            if not matched_netid then
                matched_netid = find_netid_by_name_or_uid(summary.playername, summary.userid)
            end

            -- 4. Fallback to most recent pending request
            if not matched_netid then
                for nid, info in pairs(pending_modal_pull) do
                    if (now - info.timestamp) < 4.0 then
                        matched_netid = nid
                        break
                    end
                end
            end

            local total_bgl = (summary.blackgl_count * 100) + summary.bgl_count + (summary.dl_count / 100) + (summary.wl_count / 10000)
            local min_modal = tonumber(state.apt_min_modal) or 0
            local cleanName = Filter(summary.playername):gsub("^%s+", ""):gsub("%s+$", "")
            local modalStr = string.format("%.2f", total_bgl)

            local was_automated_pull = false
            if matched_netid and pending_modal_pull[matched_netid] then
                was_automated_pull = true
                local info = pending_modal_pull[matched_netid]
                pending_modal_pull[matched_netid] = nil

                local isAptActive = state.apt or (state.apt_hold_mode ~= false and is_left_alt_held())
                if isAptActive and total_bgl >= min_modal then
                    local targetNid = matched_netid
                    SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. targetNid .. "|\nbuttonClicked|pull")
                    if has_valid_chat_text(state.pull_msg) then
                        local msg = state.pull_msg:gsub("{name}", cleanName)
                        if has_valid_chat_text(msg) then
                            SendPacket(2, "action|input\ntext|" .. msg)
                        end
                    end
                    RunDelayed(60, function()
                        SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. targetNid .. "|\nbuttonClicked|pull")
                    end)
                    if webhook.pull and webhook.pull ~= "" then
                        local lpNameSafe = GetSafeLocalName()
                        local worldName = GetSafeWorldName()
                        Webhuk(webhook.pull, "Proxy TeamHELL", "", "**Player:** `2" .. lpNameSafe .. "`w\n**Action:** Auto Pulled `4" .. cleanName .. "`w (UID: `9" .. (info and info.userid or summary.userid or "?") .. "`w)\n**Modal:** `e" .. modalStr .. " BGL`w (Min: " .. min_modal .. " BGL)\n**Reason:** " .. (info and info.reason or "Scan") .. "\n**World:** `9" .. worldName .. "`w\n**Time:** " .. os.date("%I:%M %p"))
                    end
                end
            end

            local was_f_modal = (UI and UI._fModalWaitNet ~= nil)
            if was_f_modal then
                UI._fModalWaitNet = nil
            end

            if was_f_modal or state.showmodal then
                local balance_msg = format_inventory_balance_message(summary)
                TextOverlay(balance_msg)
                LogToConsole(balance_msg)
                if state.showbal_use_chat and not was_f_modal then
                    SendPacket(2, "action|input\n|text|" .. balance_msg)
                end
                return true -- Suppress popup when Hold-F Check Modal or showmodal mode is active
            end

            if was_automated_pull then
                return true -- Suppress popup during automated background min-modal check
            end

            return "allow" -- Display normal Growtopia inventory dialog when showmodal is OFF
        end
    end

    -- 2. Pure profile dialogs (without 's Inventory) pass through normally
    if content:find("end_dialog|profileinfo") or content:find("dialog_name|profileinfo") or content:find("dialog_name|player_profile") or content:find("Profile of") then
        return "allow"
    end
end

function variantHandlers.Dialogs.TitlesParser(content)
    -- 2b. Titles Dialog Parser & Silent Hook (100% Anti-Leak)
    local is_titles_dialog = content:find("StatusHidden", 1, true)
        or content:find("CustomTitleHidden", 1, true)
        or content:find("gpmmode", 1, true)
        or (titles_state.is_scanning and content:lower():find("titles", 1, true))

    if is_titles_dialog then
        -- Parse standard titles (hanya tandai owned = true jika checkbox ada di dialog server)
        local known_std_keys = {}
        for _, std in ipairs(titles_state.standard) do
            known_std_keys[std.key] = true
            local val = content:match("add_checkbox|" .. std.key .. "|[^|]*|(%d)|")
            if val then
                std.owned = true
                std.enabled = (val == "0") -- 0 = show, 1 = hide
            else
                std.owned = false
                std.enabled = false
            end
        end
        -- Tangkap juga kalau ada *StatusHidden lain dari server yang belum terdaftar
        for key, raw_label, val in content:gmatch("add_checkbox|([%w_]*StatusHidden)|([^|]+)|(%d)|") do
            if not known_std_keys[key] then
                known_std_keys[key] = true
                local clean_lbl = raw_label:gsub("^Hide%s*", ""):gsub("%s*%(need re%-enter%)", "")
                table.insert(titles_state.standard, {
                    key = key,
                    name = Filter(clean_lbl):gsub("^%s+", ""):gsub("%s+$", ""),
                    relog = raw_label:lower():find("re%-enter") ~= nil,
                    enabled = (val == "0"),
                    owned = true
                })
            end
        end

        -- Parse gpm modes
        if content:find("add_button|gpmmode1", 1, true) and content:find("gpmmode1|[^|]*%[Selected%]") then
            titles_state.gpm_mode = 1
        elseif content:find("add_button|gpmmode2", 1, true) and content:find("gpmmode2|[^|]*%[Selected%]") then
            titles_state.gpm_mode = 2
        elseif content:find("add_button|gpmmode3", 1, true) and content:find("gpmmode3|[^|]*%[Selected%]") then
            titles_state.gpm_mode = 3
        elseif content:find("add_button|gpmmode", 1, true) then
            local activeMode = content:match("add_button|gpmmode(%d)|[^|]*%[Selected%]")
            if activeMode then
                titles_state.gpm_mode = tonumber(activeMode) or titles_state.gpm_mode
            end
        end

        -- Parse custom titles
        local parsed_custom = {}
        for key, raw_label, val in content:gmatch("add_checkbox|(CustomTitleHidden_[%w_]+)|([^|]+)|(%d)|") do
            local title_raw = raw_label:gsub("^Hide%s*", ""):gsub("%s*Title$", ""):gsub("%s*%(need re%-enter%)", "")
            local title_clean = Filter(title_raw):gsub("^%s+", ""):gsub("%s+$", "")
            table.insert(parsed_custom, {
                key = key,
                raw = title_raw,
                clean = title_clean,
                enabled = (val == "0")
            })
        end

        if #parsed_custom > 0 then
            titles_state.custom = parsed_custom
        end
        titles_state.loaded = true
        state.titles_custom = titles_state.custom
        state.titles_standard = titles_state.standard
        state.titles_gpm_mode = titles_state.gpm_mode
        save_config()

        local was_silent = fetching_titles_silent
        local was_saving = titles_state.is_saving
        titles_state.is_scanning = false
        titles_state.is_saving = false
        fetching_titles_silent = false
        if not was_silent and not was_saving then
            TextOverlay("`2[Titles] `wScanned " .. #titles_state.custom .. " Custom Titles!")
        end
        RunThread(function()
            Sleep(80)
            SendPacket(2, "action|dialog_return\ndialog_name|popup\nbuttonClicked|cancel\n")
        end)
        return true -- 100% Suppress dialog popup completely
    end
end

function variantHandlers.Dialogs.Telephone(content)
    local x = tonumber(content:match("embed_data|x|(%d+)") or content:match("\nx|(%d+)"))
    local y = tonumber(content:match("embed_data|y|(%d+)") or content:match("\ny|(%d+)"))
    local num = content:match("embed_data|num|(%d+)") or content:match("\nnum|(%d+)")

    do
        -- Update cache gems dari teks dialog "You have X Gems"
        local gemsDlg = content:match("You have ([%d,]+) Gems")
        if gemsDlg then
            state.gems_balance = tonumber((gemsDlg:gsub(",", ""))) or state.gems_balance
        end
    end

    if content:find("fast delivery") or content:find("that's fast delivery") or content:find("another Blue Gem Lock") then
        return true
    end

    local is_tele_suppressed = (state.buychamp or state.buycemp2 or state.buycemp or state.cbgl
        or state.buybgl_gems or state.buydl_gems) or (os.clock() < suppress_telephone_dialog_until)
    if is_tele_suppressed and (content:find("end_dialog|telephone") and not content:find("`wTelephone")) then
        return true
    end

    if os.clock() < suppress_infobox_dialog_until then
        if content:find("dialog_name|info_box") or content:find("end_dialog|info_box") or content:find("make_bluegl") or content:find("make_bgl") then
            return true
        end
    end

    if os.clock() < suppress_princess_dialog_until then
        if content:find("princess_dialog") or content:find("end_dialog|princess_dialog") or content:find("Princess") then
            return true
        end
    end

    if content:find("`wTelephone") and x and y then
        if state.buybgl_gems then
            state.buybgl_pending = os.clock()
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. (num or "53785") ..
                "|\nx|" .. x .. "|\ny|" .. y .. "|\nbuttonClicked|bglconvert2")
            RunThread(function()
                local mark = state.buybgl_pending
                Sleep(100)
                if state.buybgl_pending == mark then
                    state.buybgl_pending = nil
                    LogToConsole("`4Failed `wto Buy `eBGL `w! `4Need `w22.000.000 Gems !")
                end
            end)
            return true
        elseif state.buydl_gems then
            state.buydl_pending = os.clock()
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. (num or "53785") ..
                "|\nx|" .. x .. "|\ny|" .. y .. "|\nbuttonClicked|dlconvert")
            RunThread(function()
                local mark = state.buydl_pending
                Sleep(100)
                if state.buydl_pending == mark then
                    state.buydl_pending = nil
                    LogToConsole("`4Failed `wto Buy `cDL `w! `4Need `w220.000 Gems !")
                end
            end)
            return true
        elseif state.buychamp then
            local raw_bgl   = getItemCount(7188)
            local raw_black = getItemCount(11550)
            local total_bgl = (raw_black * 100) + raw_bgl
            if total_bgl >= 20 then
                if raw_bgl < 20 and raw_black > 0 then
                    RunThread(function()
                        SendPacket(2, "action|dialog_return\ndialog_name|info_box\nbuttonClicked|make_bluegl")
                        Sleep(200)
                        SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. (num or "53785") .. "|\nx|" .. x .. "|\ny|" .. y .. "|\nbuttonClicked|getchamp3")
                        TextOverlay("`9Success `1BUY `9100 Champ `e(20 BGL)")
                        local playerName = GetSafeLocalName and GetSafeLocalName() or "Unknown"
                        Webhuk(webhook.champ, "Proxy TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** Bought 100 Champagne using `e20 BGL`w\n**Time:** " .. os.date("%I:%M %p"))
                    end)
                else
                    SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. (num or "53785") .. "|\nx|" .. x .. "|\ny|" .. y .. "|\nbuttonClicked|getchamp3")
                    TextOverlay("`9Success `1BUY `9100 Champ `e(20 BGL)")
                    local playerName = GetSafeLocalName and GetSafeLocalName() or "Unknown"
                    Webhuk(webhook.champ, "Proxy TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** Bought 100 Champagne using `e20 BGL`w\n**Time:** " .. os.date("%I:%M %p"))
                end
            else
                TextOverlay("`4[Fail] `wKamu butuh minimal 20 BGL di backpack! (Tersedia: " .. total_bgl .. " BGL)")
            end
            return true
        elseif state.buycemp2 then
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. (num or "53785") .. "|\nx|" .. x .. "|\ny|" .. y .. "|\nbuttonClicked|getchamp2")
            TextOverlay("`9Success `1BUY `9Champ Bgems")
            local playerName = GetSafeLocalName()
            Webhuk(webhook.champ, "Proxy TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** Bought Champagne using `eBgems`w\n**Time:** " .. os.date("%I:%M %p"))
            return true
        elseif state.buycemp then
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. (num or "53785") .. "|\nx|" .. x .. "|\ny|" .. y .. "|\nbuttonClicked|getchamp")
            TextOverlay("`9Success `1BUY `9Champ")
            local playerName = GetSafeLocalName()
            Webhuk(webhook.champ, "Proxy TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** Bought Champagne using `cDL`w\n**Time:** " .. os.date("%I:%M %p"))
            return true
        elseif state.cbgl or (os.clock() < suppress_telephone_dialog_until) then
            SendPacket(2, "action|dialog_return\ndialog_name|telephone\nnum|" .. (num or "53785") .. "|\nx|" .. x .. "|\ny|" .. y .. "|\nbuttonClicked|bglconvert")
            TextOverlay("`2Converted to BGL")
            return true
        end
    end

    if (state.buychamp or state.buycemp or state.buycemp2) and content:find("One Champagne Bottle") then
        return true
    end
end

function variantHandlers.Dialogs.StorageBox(content)
    local is_storage_dialog = content:find("Storage Box Xtreme") or content:find("end_dialog|storage|") or content:find("Withdraw how many?")

    if is_storage_dialog then
        local raw_sx = tonumber(content:match("embed_data|x|(%d+)") or content:match("\nx|(%d+)"))
        local raw_sy = tonumber(content:match("embed_data|y|(%d+)") or content:match("\ny|(%d+)"))
        if raw_sx and raw_sx ~= 0 then storage_box_state.last_x = raw_sx end
        if raw_sy and raw_sy ~= 0 then storage_box_state.last_y = raw_sy end
        local sx = storage_box_state.last_x or 0
        local sy = storage_box_state.last_y or 0

        -- CASE A: Dialog konfirmasi withdraw jumlah item (Dialog 2)
        if content:find("Withdraw how many?") or content:find("add_button|withdraw|") or content:find("embed_data|hash|") then
            local hash = content:match("embed_data|hash|([%w%d_]+)") or content:match("\nhash|([%w%d_]+)")
            local current_item = storage_box_state.current_item
            local parsed_max = tonumber(content:match("add_text_input|item_count||(%d+)|") or content:match("You have `?w?(%d+)"))
            local max_count = parsed_max or (current_item and current_item.count) or 250

            if storage_box_state.active_withdraw and hash then
                local icon_id = current_item and current_item.icon_id or 0
                local in_bag = (icon_id > 0) and getItemCount(icon_id) or 0
                local can_hold = math.max(0, 250 - in_bag)
                local to_take = math.min(can_hold, max_count)

                if to_take <= 0 then
                    storage_box_state.active_withdraw = false
                    storage_box_state.suppress_reopen_until = (os.clock and os.clock() or os.time()) + 1.5
                    RunThread(function()
                        Sleep(20)
                        SendPacket(2, "action|dialog_return\ndialog_name|storage\nx|" .. sx .. "|\ny|" .. sy .. "|\nbuttonClicked|Exit\n")
                    end)
                    return true
                end

                local return_packet = "action|dialog_return\ndialog_name|storage\nx|" .. sx .. "|\ny|" .. sy .. "|\nhash|" .. hash .. "|\nbuttonClicked|withdraw\nitem_count|" .. to_take .. "\n"
                RunThread(function()
                    Sleep(30)
                    SendPacket(2, return_packet)
                end)
                return true
            elseif not storage_box_state.active_withdraw then
                return "allow"
            end
            return "allow"
        end

        -- CASE B: Menu Utama Storage Box Xtreme (Dialog 1)
        if content:find("add_item_picker|item|") or content:find("items stored") or content:find("item stored") then
            local parsed_items = {}

            for btn_id, item_name, icon_id, count in content:gmatch("add_button_with_icon|([%w%d_%-]+)|(.-)|[%w_]*|(%d+)|(%d+)|") do
                if btn_id and btn_id ~= "END_LIST" then
                    local clean_btn = btn_id:gsub("^item_", "")
                    local clean_name = Filter and Filter(item_name) or item_name
                    clean_name = clean_name:gsub("^%s+", ""):gsub("%s+$", "")
                    table.insert(parsed_items, {
                        hash = clean_btn,
                        raw_btn = btn_id,
                        name = clean_name,
                        count = tonumber(count) or 1,
                        icon_id = tonumber(icon_id) or 0
                    })
                end
            end

            if #parsed_items == 0 then
                for btn_id, item_name, icon_id in content:gmatch("add_button_with_icon|([%w%d_%-]+)|(.-)|[%w_]*|(%d+)|") do
                    if btn_id and btn_id ~= "END_LIST" then
                        local clean_btn = btn_id:gsub("^item_", "")
                        local clean_name = Filter and Filter(item_name) or item_name
                        clean_name = clean_name:gsub("^%s+", ""):gsub("%s+$", "")
                        table.insert(parsed_items, {
                            hash = clean_btn,
                            raw_btn = btn_id,
                            name = clean_name,
                            count = 1,
                            icon_id = tonumber(icon_id) or 0
                        })
                    end
                end
            end

            local clean_content = content:gsub("`.", "")
            local stored_label = clean_content:match("(%d+/%d+%s*items?%s*stored%.?)") or (#parsed_items .. "/100 items stored.")
            if not stored_label:find("%.$") then stored_label = stored_label .. "." end

            storage_box_state.item_queue = parsed_items
            storage_box_state.last_x = sx
            storage_box_state.last_y = sy

            if storage_box_state.active_withdraw and storage_box_state.last_action_time and (os.time() - storage_box_state.last_action_time > 4) then
                storage_box_state.active_withdraw = false
            end

            local now_clock = os.clock and os.clock() or os.time()
            if storage_box_state.suppress_reopen_until and (now_clock < storage_box_state.suppress_reopen_until) then
                SendPacket(2, "action|dialog_return\ndialog_name|storage\nx|" .. sx .. "|\ny|" .. sy .. "|\nbuttonClicked|Exit\n")
                return true
            end

            if storage_box_state.active_withdraw then
                local next_item, can_hold = get_next_withdrawable_storage_item(parsed_items)
                if next_item and can_hold > 0 then
                    storage_box_state.current_item = next_item
                    storage_box_state.last_action_time = os.time()
                    local btn_name = next_item.raw_btn or ("item_" .. next_item.hash)
                    RunThread(function()
                        Sleep(30)
                        SendPacket(2, "action|dialog_return\ndialog_name|storage\nx|" .. sx .. "|\ny|" .. sy .. "|\nbuttonClicked|" .. btn_name .. "\n")
                    end)
                    return true
                else
                    storage_box_state.active_withdraw = false
                    storage_box_state.suppress_reopen_until = (os.clock and os.clock() or os.time()) + 1.5
                    RunThread(function()
                        Sleep(20)
                        SendPacket(2, "action|dialog_return\ndialog_name|storage\nx|" .. sx .. "|\ny|" .. sy .. "|\nbuttonClicked|Exit\n")
                    end)
                    return true
                end
            end

            local custom_dialog = "set_default_color|`o\n\n"
            custom_dialog = custom_dialog .. "add_quick_exit|\n"
            custom_dialog = custom_dialog .. "add_label_with_icon|big|`wStorage Box Xtreme````|left|6290|\n"
            custom_dialog = custom_dialog .. "add_spacer|small|\n"
            custom_dialog = custom_dialog .. "add_label|small|`w" .. stored_label .. "|left|\n"
            custom_dialog = custom_dialog .. "add_spacer|small|\n"

            if #parsed_items > 0 then
                for _, it in ipairs(parsed_items) do
                    custom_dialog = custom_dialog .. "add_label_with_icon_button|small|`w" .. it.name .. " : " .. it.count .. "````|left|" .. it.icon_id .. "|" .. it.raw_btn .. "|\n"
                end
                custom_dialog = custom_dialog .. "add_spacer|small|\n"
                custom_dialog = custom_dialog .. "add_button|storage_take_all|`9Take Everything|noflags|0|0|\n"
            else
                custom_dialog = custom_dialog .. "add_textbox|`7No items stored in this box.|left|\n"
                custom_dialog = custom_dialog .. "add_spacer|small|\n"
            end

            custom_dialog = custom_dialog .. "add_item_picker|item|`wDeposit Item``|`wChoose an item to store``\n"
            custom_dialog = custom_dialog .. "embed_data|x|" .. sx .. "\n"
            custom_dialog = custom_dialog .. "embed_data|y|" .. sy .. "\n"
            custom_dialog = custom_dialog .. "end_dialog|storage|Exit||\n"

            SendVariantList({ [0] = "OnDialogRequest", [1] = DialogTheme.wrap(custom_dialog) })
            return true
        end
    end
end

function variantHandlers.Dialogs.ThemeHook(content, var)
    -- Universal Server Dialog Hook: Apply color theme to ALL incoming GT dialogs
    if state and state.dialog_theme and state.dialog_theme ~= "default" and var and var[1] then
        if not var[1]:find("set_border_color|", 1, true) then
            local theme = tostring(state.dialog_theme):lower()
            theme = DialogTheme.alias[theme] or theme
            local palette
            if theme == "random" then
                palette = DialogTheme.palettes[DialogTheme.randomKeys[math.random(1, #DialogTheme.randomKeys)]]
            else
                palette = DialogTheme.palettes[theme]
            end
            if palette then
                local themed = var[1] .. "\nset_border_color|" .. palette.border .. "|\nset_bg_color|" .. palette.bg .. "|\n"
                SendVariantList({ [0] = "OnDialogRequest", [1] = themed, netid = var.netid or -1 })
                return true
            end
        end
    end
end

-- Copy Sign Mode untuk tab Broadcast (logika SBxHELL.lua)
function variantHandlers.Dialogs.CopySign(content)
    if not (BroadcastFX and BroadcastFX.scan_sign) then return end
    if content:find("display_text", 1, true) then
        local txt = content:match("display_text||([^\r\n]+)|128") or content:match("display_text|[^|]*|([^|\r\n]+)|%d+")
        if txt then
            BroadcastFX.scan_sign = false
            state.sb_text = txt
            if UI then UI.SBTextInput = txt end
            save_config()
            TextOverlay("`2[Broadcast] `wText SB dari Sign berhasil di-copy!")
            LogToConsole("`4[TeamHELL Proxy]: `2Copied SB text from Sign.")
            return "block"
        end
    end
end

-- Blokir dialog "The Adventure Begins" (edit Adventure Start) terintegrasi dengan Anti-Wrench.
function variantHandlers.Dialogs.BlockAdventureEdit(content)
    if not AntiWrench.isEnabled() then return end
    if content:find("end_dialog|adventurebegins_edit|", 1, true) then
        return "block"
    end
end

variantHandlers.dialogPipeline = {
    variantHandlers.Dialogs.CopySign,
    variantHandlers.Dialogs.BlockAdventureEdit,
    variantHandlers.Dialogs.FastDrop,
    variantHandlers.Dialogs.MyWorldsPopup,
    variantHandlers.Dialogs.ShadowFarm,
    variantHandlers.Dialogs.TitlesPopup,
    variantHandlers.Dialogs.ActivityHub,
    variantHandlers.Dialogs.WarpMenu,
    variantHandlers.Dialogs.BankSync,
    variantHandlers.Dialogs.InventorySummary,
    variantHandlers.Dialogs.TitlesParser,
    variantHandlers.Dialogs.Telephone,
    variantHandlers.Dialogs.StorageBox,
    variantHandlers.Dialogs.ThemeHook,
}
--#endregion

variantHandlers.OnDialogRequest = function(var)
    local content = var[1]
    if not content then return false end

    variantHandlers.Dialogs.MetaSync(content)

    for _, fn in ipairs(variantHandlers.dialogPipeline) do
        local res = fn(content, var)
        if res == true or res == "block" then
            return true
        elseif res == "allow" then
            return false
        end
    end
    return false
end

local pending_collect = { black = 0, bgl = 0, dl = 0, wl = 0 }
local collect_timer_running = false
local collect_batch_delay_ms = 200

variantHandlers.OnConsoleMessage = function(var)
    local msg = var[1]
    if not msg then return false end

    -- Auto-detect Tax Credits from console message
    local tcInMsg = msg:gsub("`.", ""):match("(%d+)%s*Tax Credits")
    if tcInMsg then
        state.tax_credits = tonumber(tcInMsg) or state.tax_credits
    end

    -- Auto-detect bank balance from console notifications
    local cleanMsg = msg:gsub("`.", "")

    -- Custom Short Format for Activity Credit (HELL Proxy)
    if cleanMsg:find("You've earnt") and cleanMsg:find("Activity Credit") then
        local count = tonumber(cleanMsg:match("You've earnt%s+(%d+)%s+Activity Credit")) or 1
        state.activity_credits = (tonumber(state.activity_credits) or 8951) + count
        save_config()
        LogToConsole("`w[`4HELL`w] : `c+" .. count .. " `oActivity Credit (`c" .. tostring(state.activity_credits) .. "`o) !")
        return true
    end

    local bankInMsg = cleanMsg:match("[Bb]ank [Bb]alance:%s*([%d,]+)")
        or cleanMsg:match("in your bank:%s*([%d,]+)")
        or cleanMsg:match("in the bank:%s*([%d,]+)")
    if bankInMsg then
        state.bank_bgl = parse_dialog_number(bankInMsg)
    end

    -- Auto-detect Shadow Farm state from notifications
    if msg:find("I have died, so I had been recalled to you!") or msg:find("Recalling Shadow...") then
        shadow_farm_state.active = false
        shadow_farm_state.status = "idle"
        state.shadow_farm_active = false
        save_config()
    elseif msg:find("Checking for best farmable item in this world") or msg:find("Shadow Deployed!") then
        shadow_farm_state.active = true
        shadow_farm_state.status = "active"
        state.shadow_farm_active = true
        save_config()
    end

    if msg:find("Radio disabled") then
        if auto_radio_checking then
            auto_radio_checking = false
        end
        return false
    end

    if msg:find("Radio enabled") then
        if auto_radio_checking or state.autoradio then
            auto_radio_checking = true
            RunThread(function()
                Sleep(1100)
                SendPacket(2, "action|input\n|text|/radio")
            end)
            return false
        end
        return false
    end

    -- Silent block Super Broadcast & Radio messages
    if state.blocksb then
        if msg:find("%*%* from ") or msg:find("%*%* %$from ") or msg:find("CP:0_PL:4_") or msg:find("Super Broadcast") or msg:find("Radio Broadcast") or msg:find("`4%[`#SB`4%]") or msg:find("`4%[`#RADIO`4%]") or msg:find("<CP:0_PL:4_") then
            return true
        end
    end

    -- Block / suppress Shadow Farm messages from chat console
    if msg:find("Recalling Shadow", 1, true)
        or msg:find("I have died, so I had been recalled", 1, true)
        or msg:find("Checking for best farmable item", 1, true)
        or msg:find("Shadow Deployed", 1, true)
        or msg:find("Shadow Recalled", 1, true) then
        return true
    end

    -- Block Spammer Slave console messages
    -- Whitelist: jangan block response /infoex (mengandung "Name:", "Logon:", "DateCreated:")
    local is_infoex_response = cleanMsg:find("Name:") and cleanMsg:find("Logon:") and cleanMsg:find("DateCreated:")
    if state.blockspam and not is_infoex_response then
        local myName = GetSafeLocalName and GetSafeLocalName()
        local isFromMe = myName and myName ~= "" and cleanMsg:find(myName, 1, true)
        if not isFromMe then
            -- Spammer Slave asli di console berformat: "<Owner>'s Spammer Slave.:" atau "Spammer Slave.:"
            if cleanMsg:find("'s Spammer Slave%.") or cleanMsg:find("Spammer Slave%.:") or cleanMsg:find("^Spammer Slave%.") then
                return true
            end
        end
    end

    if msg:find("CT:") and msg:find("spun") and msg:find("wheel") and msg:find("got") then
        local ka = msg:match("<(.+)>") or "Unknown"
        local cleanName = Filter(ka)
        local worldName = GetSafeWorldName()
        local simplifiedMsg = msg:gsub("spun the wheel and got%s*", "spun ")
        local formattedMsg = "`b[`4FAKE`b] " .. simplifiedMsg

        LogToConsole(formattedMsg)
        local _ts = os.date("%H:%M:%S")
        local _spin = '[`7' .. _ts .. '`w] [World: `2' .. worldName .. '`w] ' .. formattedMsg
        table.insert(state.faker_dialog, _spin)
        if #state.faker_dialog > 200 then table.remove(state.faker_dialog, 1) end
        if schedule_save_logs then schedule_save_logs() end
        SendVariantList({
            [0] = "OnAddNotification",
            [1] = "interface/atomic_button.rttex",
            [2] = "`8GrowID`b:`` " .. cleanName .. " `9Typer `2BOS`4!!",
            [3] = "audio/hub_open.wav",
        })
        Webhuk(webhook.typer, "Proxy TeamHELL", "", "**Player:** `2" .. cleanName .. "`w\n**Action:** `4Typer/Fake Spin Detected`w\n**World:** `9" .. worldName .. "`w\n**Time:** " .. os.date("%I:%M %p"))
        return true
    end

    if msg:find("spun the wheel") then
        -- Cek apakah ini chat ketikan: format chat selalu ada "<Name>" sebelum teks spin
        local cleanMsg = msg:gsub("`.", "")
        local isChatMsg = cleanMsg:find("<.->.*spun the wheel") ~= nil
        if isChatMsg then
            last_fake_spin_time = os.time()
            -- Chat ketikan player (fake/typer) - ganti label jadi [FAKE]
            local fakeNum = msg:gsub("`.", ""):match("and got (%d+)") or msg:gsub("`.", ""):match("spun (%d+)")
            local fakeN = tonumber(fakeNum) or 0
            local isGM = (state.allgames or state.reme or state.qeme or state.leme or state.sleme or state.lewa6 or state.lewa7 or state.lemeagus or state.lemeagus3)
            local fakeGameTag = isGM and (" " .. getGame(fakeN)) or ""
            local fakeMsg = msg:gsub("spun the wheel and got%s*", "spun ")
            -- Hapus [FAKE] duplikat / bawaan yang ada di sebelah angka spin
            fakeMsg = fakeMsg:gsub("`?[%w#^]?%[[^%]]-[Ff][Aa][Kk][Ee][^%]]-%]`?[%w#^]?", "")
            -- Hapus semua kode warna sisa & backtick gantung di akhir kalimat
            fakeMsg = fakeMsg:gsub("`[%w#^]%s*$", ""):gsub("[%s`]+$", "")
            local fakeFormatted = "`b[`4FAKE`b] " .. fakeMsg .. fakeGameTag
            LogToConsole(fakeFormatted)
            local worldName = GetSafeWorldName()
            local _ts = os.date("%H:%M:%S")
            local _fk = "[`7" .. _ts .. "`w] [World: `2" .. worldName .. "`w] " .. fakeFormatted
            table.insert(state.faker_dialog, _fk)
            if #state.faker_dialog > 200 then table.remove(state.faker_dialog, 1) end
            if schedule_save_logs then schedule_save_logs() end
            return true
        end

        local spinNum = msg:gsub("`.", ""):match("and got (%d+)") or msg:gsub("`.", ""):match("spun (%d+)")
        local num = tonumber(spinNum) or 0
        local isGameMode = (state.allgames or state.reme or state.qeme or state.leme or state.sleme or state.lewa6 or state.lewa7 or state.lemeagus or state.lemeagus3)
        local gameTag = isGameMode and (" " .. getGame(num)) or ""

        local simplifiedMsg = msg:gsub("spun the wheel and got%s*", "spun ")
        local formattedMsg = "`b[`2REAL`b] " .. simplifiedMsg .. gameTag

        LogToConsole(formattedMsg)
        local worldName = GetSafeWorldName()
        local _ts = os.date("%H:%M:%S")
        local _spin = '[`7' .. _ts .. '`w] [World: `2' .. worldName .. '`w] ' .. formattedMsg
        table.insert(state.spins_dialog, _spin)
        if #state.spins_dialog > 200 then table.remove(state.spins_dialog, 1) end
        if schedule_save_logs then schedule_save_logs() end
        return true
    end

    if msg:find("Collected") then
        local jumlah = tonumber(msg:match("(%d+)"))
        local lockType = ""
        local itemID = nil
        if msg:find("World Lock") then
            lockType = "`9World Lock"
            itemID = 242
        elseif msg:find("Diamond Lock") then
            lockType = "`cDiamond Lock"
            itemID = 1796
        elseif msg:find("Blue Gem Lock") then
            lockType = "`eBlue Gem Lock"
            itemID = 7188
        elseif msg:find("Black Gem Lock") then
            lockType = "`bBlack Gem Lock"
            itemID = 11550
        end
        if itemID and jumlah and jumlah > 0 and getItemCount(itemID) >= jumlah then
            local worldName = GetSafeWorldName()
            local timeStr = os.date("%H:%M:%S")
            local logMsg = "[`7" .. timeStr .. "`w] [World: `2" .. worldName .. "`w] `9COLLECT: `2" .. jumlah .. " " .. lockType
            table.insert(state.kolek_dialog, logMsg)
            if #state.kolek_dialog > 200 then table.remove(state.kolek_dialog, 1) end
            if schedule_save_logs then schedule_save_logs() end
            
            if itemID == 11550 then pending_collect.black = pending_collect.black + jumlah
            elseif itemID == 7188 then pending_collect.bgl = pending_collect.bgl + jumlah
            elseif itemID == 1796 then pending_collect.dl = pending_collect.dl + jumlah
            elseif itemID == 242 then pending_collect.wl = pending_collect.wl + jumlah end

            if not collect_timer_running then
                collect_timer_running = true
                RunThread(function()
                    Sleep(collect_batch_delay_ms)
                    local formatted = format_locks_short(pending_collect.black, pending_collect.bgl, pending_collect.dl, pending_collect.wl)
                    if formatted and formatted ~= "" and formatted ~= "`w0 WL" then
                        helpers.Say("`9COLLECT `w: " .. formatted)
                    end
                    pending_collect = { black = 0, bgl = 0, dl = 0, wl = 0 }
                    collect_timer_running = false
                end)
            end

            if webhook.lock and webhook.lock ~= "" then
                local playerName = GetSafeLocalName()
                local worldName = GetSafeWorldName()
                local formatted = formatLockAmount(jumlah, itemID)
                local actionName = ""
                if itemID == 7188 then actionName = "Collected " .. formatted
                elseif itemID == 11550 then actionName = "Collected " .. formatted
                elseif itemID == 1796 then actionName = "Collected " .. formatted
                elseif itemID == 242 then actionName = "Collected " .. formatted
                else actionName = "Collected " .. jumlah .. " " .. lockType end
                Webhuk(webhook.lock, "Proxy TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**Action:** " .. actionName .. "`w\n**World:** `9" .. worldName .. "`w\n**Time:** " .. os.date("%I:%M %p"))
            end
            auto_combine_locks()
        end
    end

    -- =========================================================
    -- PULL LOGS: Deteksi console system GT "Player pulls Target!"
    -- =========================================================
    do
        local rawMsg = msg:gsub("`.", "")  -- strip color codes

        -- Deteksi format console GT: "[HH:MM:SS] @Puller pulls Target!"
        if rawMsg:find(" pulls ") then
            local serverTime = rawMsg:match("%[(%d%d:%d%d:%d%d)%]")
            local ts = serverTime or os.date("%H:%M:%S")

            local beforePulls, afterPulls = rawMsg:match("^(.-)%s+pulls%s+(.+)")
            if beforePulls and afterPulls then
                -- Ambil nama puller (setelah @ jika ada, atau bersihkan prefix [i]/[time])
                local puller = beforePulls:match("@(.+)$")
                if not puller then
                    puller = beforePulls:gsub("^%s*%b[]%s*", ""):gsub("^%s*%b[]%s*", "")
                end
                puller = puller and puller:match("^%s*(.-)%s*$") or beforePulls

                -- Ambil target yang di-pull (hilangkan tanda seru di akhir jika ada)
                local target = afterPulls:gsub("!%s*$", ""):match("^%s*(.-)%s*$") or afterPulls

                local world = GetSafeWorldName and GetSafeWorldName() or "?"
                local logEntry = string.format(
                    "[`7%s`w] [World: `2%s`w] `e%s `7Pulled `w%s",
                    ts, world, puller, target
                )
                table.insert(state.pull_dialog, logEntry)
                if #state.pull_dialog > 200 then
                    table.remove(state.pull_dialog, 1)
                end
                if schedule_save_logs then schedule_save_logs() end
            end
        else
            -- Fallback deteksi pull internal lainnya jika ada
            local fallbackName = rawMsg:match("%[APT%]%s*Pulled:%s*(.+)") 
                or rawMsg:match("%[Auto Pull%]%s*(.+)")
                or rawMsg:match("@?([%w_]+)%s+was pulled to your location")
                or rawMsg:match("You pulled%s+([%w_]+)%s+to your location")

            if fallbackName then
                local ts = os.date("%H:%M:%S")
                local world = GetSafeWorldName and GetSafeWorldName() or "?"
                local logEntry = string.format(
                    "[`7%s`w] [World: `2%s`w] `e%s",
                    ts, world, fallbackName:match("^%s*(.-)%s*$")
                )
                table.insert(state.pull_dialog, logEntry)
                if #state.pull_dialog > 200 then
                    table.remove(state.pull_dialog, 1)
                end
                if schedule_save_logs then schedule_save_logs() end
            end
        end
    end
    -- =========================================================

    return false
end

variantHandlers.OnTalkBubble = function(var)
    local text = var[2]
    if type(text) ~= "string" then return false end

    -- Encrypted Talk: Auto-decrypt balon chat terenkripsi khusus sesama user proxy saat fitur AKTIF
    if state.encrypted_talk then
        local cipher = text:match("`%^%?([A-Za-z0-9+/=]+)") or text:match("%?([A-Za-z0-9+/=]+)")
        if cipher and #cipher >= 4 and not text:find(" : ") and not text:find("%[@") then
            local rawBytes = base64_decode(cipher)
            if rawBytes and #rawBytes > 0 then
                local activeKey = get_active_enc_key()
                local decrypted = xor_decrypt(rawBytes, activeKey)
                if decrypted and #decrypted > 0 and is_valid_decrypted_text(decrypted) then
                    local formattedBubble = format_encrypted_talk_bubble(decrypted)
                    var[2] = formattedBubble
                    local netID = tonumber(var[1]) or var[1]
                    pcall(SendVariantList, {
                        [0] = "OnTalkBubble",
                        [1] = netID,
                        [2] = formattedBubble,
                        [3] = var[3] or 0
                    })
                    return true
                end
            end
        end
    end

    if state.blockspam then
        local senderNetID = tonumber(var[1])
        local lp = GetSafeLocal and GetSafeLocal() or (GetLocal and GetLocal())
        local myNetID = lp and tonumber(lp.netID or lp.netid)
        local isFromLocalPlayer = (senderNetID and myNetID and senderNetID == myNetID)

        -- Jangan pernah block balon chat diri sendiri
        if not isFromLocalPlayer then
            if senderNetID and state.spammer_netids and state.spammer_netids[senderNetID] then
                return true
            end
        end
    end

    if text:find("You got") and text:find("Blue Gem Lock") then
        -- Jika dipicu oleh fitur Beli BGL via Gems: cetak Success & batalkan timer Failed
        if state.buybgl_pending then
            state.buybgl_pending = nil
            LogToConsole("`2Success `wto Buy `eBGL `w! `2Used `w22.000.000 Gems !")
        end
        RunThread(function()
            Sleep(300)
            if getItemCount(7188) >= 100 then
                ensureBlackGemLock()
            end
        end)
    end
    if text:find("You got") and text:find("Diamond Lock") then
        -- Jika dipicu oleh fitur Beli DL via Gems: cetak Success & batalkan timer Failed
        if state.buydl_pending then
            state.buydl_pending = nil
            LogToConsole("`2Success `wto Buy `cDL `w! `2Used `w220.000 Gems !")
        end
    end
    if text:find("Claimed") and text:find("Growtoken") then
        local gCount, remTax = text:gsub("`.", ""):match("Claimed%s*(%d+)%s*Growtoken.-([%d,]+)%s*Tax Credits")
        local rawTax = remTax and tonumber((remTax:gsub(",", "")))
        if rawTax then
            state.tax_credits = rawTax
        end
        local taxStr = state.tax_credits and format_calc_number(state.tax_credits) or (remTax or "0")
        local gStr = gCount or "1"
        if state.convert_gtoken_pending then
            state.convert_gtoken_pending = nil
            LogToConsole("`2Success `wto Convert `^Growtoken `w! `w( `2+" .. gStr .. " `^Growtoken`w, `e" .. taxStr .. " `wTax Credits remaining )")
            TextOverlay("`wClaimed `^" .. gStr .. " Growtoken `w(`e" .. taxStr .. " `wTax Credits left)")
        else
            LogToConsole("`2Claimed `^" .. gStr .. " Growtoken `w( `e" .. taxStr .. " `wTax Credits remaining )")
            TextOverlay("`wClaimed `^" .. gStr .. " Growtoken `w(`e" .. taxStr .. " `wTax Credits left)")
        end
        return true -- Block chat bubble bawaan dari server
    end
    if text:find("Claimed") and (text:find("Pink Gem") or text:find("Pink Gemstone")) then
        local pCount, remTax = text:gsub("`.", ""):match("Claimed%s*(%d+)%s*Pink Gem.-([%d,]+)%s*Tax Credits")
        local rawTax = remTax and tonumber((remTax:gsub(",", "")))
        if rawTax then
            state.tax_credits = rawTax
        end
        local taxStr = state.tax_credits and format_calc_number(state.tax_credits) or (remTax or "0")
        local pStr = pCount or "1"
        if state.convert_pgems_pending then
            state.convert_pgems_pending = nil
            LogToConsole("`2Success `wto Convert `pPink Gems `w! `w( `2+" .. pStr .. " `pPink Gems`w, `e" .. taxStr .. " `wTax Credits remaining )")
            TextOverlay("`wClaimed `p" .. pStr .. " Pink Gems `w(`e" .. taxStr .. " `wTax Credits left)")
        else
            LogToConsole("`2Claimed `p" .. pStr .. " Pink Gems `w( `e" .. taxStr .. " `wTax Credits remaining )")
            TextOverlay("`wClaimed `p" .. pStr .. " Pink Gems `w(`e" .. taxStr .. " `wTax Credits left)")
        end
        return true -- Block chat bubble bawaan dari server
    end
    if text:find("Thank you!") then
        if state.buy_uws_pending then
            state.buy_uws_pending = nil
            LogToConsole("`2Success `wto Buy `cUltra World Spray `w!")
        end
    end
    if text:find("spun the wheel") then
        local colorCode, numStr = text:match("and got%s*(`[%w#^])(%d+)")
        local spinNum = text:gsub("`.", ""):match("and got (%d+)")
        local coloredSpin = (colorCode and numStr) and (colorCode .. numStr .. "`w") or (spinNum or "?")

        -- Update spin tag for spinner (local or other players)
        local netid = tonumber(var[1])
        local finalNum = tonumber(numStr or spinNum)
        if netid and finalNum and UniversalSpinTag and UniversalSpinTag.apply then
            UniversalSpinTag.apply(netid, finalNum)
        end

        local lp = GetSafeLocal and GetSafeLocal() or (GetLocal and GetLocal())
        local myNetID = lp and (lp.netid or lp.netID)
        if netid and myNetID and tonumber(netid) == tonumber(myNetID) then
            if finalNum then
                state.last_spin_num = finalNum
                state.last_spin_color = colorCode or "`2"
                if is_name_display_active() then
                    trigger_name_update()
                end
            end
        end

        local rawNumStr = text:match("and got (.+)")
        local h = 0
        if rawNumStr then
            local cleanNum = rawNumStr:gsub("!%]", ""):gsub("`", "")
            local onlyNumber = cleanNum:sub(2):gsub(" ", "")
            h = tonumber((onlyNumber:gsub("!7", ""):gsub("]", ""))) or (numStr and tonumber(numStr)) or 0
        end
        local cleanT = text:gsub("`.", "")
        local isFakeSpin = text:find("CT:") ~= nil 
            or cleanT:find("<.->.*spun") ~= nil 
            or cleanT:lower():find("%[fake%]") ~= nil
            or (last_fake_spin_time and (os.time() - last_fake_spin_time) <= 1)
        local tagStatus = isFakeSpin and "`w[`4FAKE`w]" or "`w[`2REAL`w]"
        local isGameMode = (state.allgames or state.reme or state.qeme or state.leme or state.sleme or state.lewa6 or state.lewa7 or state.lemeagus or state.lemeagus3)
        local finalText
        if isGameMode then
            local gameTag, hasMultiplier = getGame(h)
            if state.shortspin then
                if state.spin_position == "right" then
                    finalText = tagStatus .. " " .. gameTag .. " `w(" .. coloredSpin .. ")"
                else
                    finalText = tagStatus .. " `w(" .. coloredSpin .. ") " .. gameTag
                end
            else
                if state.spin_position == "right" then
                    finalText = tagStatus .. " " .. gameTag .. " " .. tostring(text)
                else
                    finalText = tagStatus .. " " .. tostring(text) .. " " .. gameTag
                end
            end
            if hasMultiplier then
                local mTag = helpers.format_multiplier_tag and helpers.format_multiplier_tag() or ""
                if mTag ~= "" then
                    finalText = finalText .. " " .. mTag
                end
            end
        else
            if state.shortspin then
                finalText = tagStatus .. " `w(" .. coloredSpin .. ")"
            else
                finalText = tagStatus .. " " .. text
            end
        end
        SendVariantList({ [0]='OnTalkBubble', [1]=var[1], [2]=finalText, [3]=var[3] })
        return true
    end
    return false
end

-- ==========================================
-- WORLD JOIN DETECTION: Auto Shadow Farm Sync
-- ==========================================
local last_world_name = ""
local sf_sync_pending = false

local function silent_shadow_farm_sync()
    if sf_sync_pending then return end
    sf_sync_pending = true
    RunThread(function()
        Sleep(2000)
        sf_sync_pending = false
        local lp = GetSafeLocal()
        local netid = lp and tonumber(lp.netID or lp.netid) or nil
        if not netid then return end

        shadow_farm_state.syncing = true
        shadow_farm_state.awaiting_popup = true
        shadow_farm_state.awaiting_shadowfarm = false
        shadow_farm_state.pending_action = nil

        SendPacket(2, "action|wrench\n|netid|" .. netid .. "\n")

        RunThread(function()
            Sleep(6000)
            if shadow_farm_state.syncing then
                shadow_farm_state.syncing = false
                shadow_farm_state.awaiting_popup = false
                shadow_farm_state.awaiting_shadowfarm = false
                shadow_farm_state.pending_action = nil
            end
        end)
    end)
end

variantHandlers.OnSpawn = function(var)
    local spawnData = var[1]
    if type(spawnData) ~= "string" then return false end

    -- Trigger auto radio off, silent bank sync, and shadow farm sync when local player spawns/enters a world
    if spawnData:find("type%s*|%s*local") or spawnData:find("type|local") then
        state.spammer_netids = {}
        local currentWorld = GetSafeWorldName()
        if currentWorld ~= last_world_name then
            last_world_name = currentWorld
            -- Reset pending flags saat pindah world agar tidak pernah auto-trigger Shadow Farm
            shadow_farm_state.awaiting_popup = false
            shadow_farm_state.awaiting_shadowfarm = false
            shadow_farm_state.pending_action = nil
            shadow_farm_state.syncing = false
        end
        local spawnName = spawnData:match("name|([^\n\r]+)")
        if spawnName then
            format_name_with_ping(spawnName)
            sync_titles_from_player_name(spawnName)
        end
        state.last_spin_num = nil
        state.last_spin_color = nil
        if is_name_display_active() then
            RunThread(function()
                Sleep(800)
                start_ping_name_thread()
                trigger_name_update()
            end)
        end
        RunThread(function()
            Sleep(600)
            sync_local_bank_balance(true)
        end)
        if state.autoradio then
            RunThread(function()
                Sleep(1200)
                ensure_radio_disabled()
            end)
        end
        return false
    end

    local cleanSpawn = spawnData:gsub("`.", ""):lower()
    local isSlave = cleanSpawn:find("spammer slave", 1, true) or cleanSpawn:find("spammer", 1, true)
    if isSlave then
        local slaveNetID = tonumber(spawnData:match("netID|([%d-]+)") or spawnData:match("netid|([%d-]+)"))
        if slaveNetID then
            state.spammer_netids = state.spammer_netids or {}
            state.spammer_netids[slaveNetID] = true
        end
        if state.blockspam then
            return true
        end
    end

    if spawnData:find("|-558|") or (spawnData:find("invis|1") and spawnData:find("type|2")) then
        return true
    end

    return false
end

variantHandlers.OnNameChanged = function(var, netid)
    if is_ping_injecting or var._is_ping_injected then
        return false
    end

    local targetNetID = netid or var.netID or var.netid or var.NetID
    local newName = var[1]
    if type(newName) ~= "string" or newName == "" then return false end

    -- Wajib validasi kepemilikan lokal: jangan pernah eksekusi jika paket milik player lain!
    if not is_local_player_name(newName, targetNetID) then
        return false
    end

    sync_titles_from_player_name(newName)

    if not is_name_display_active() then return false end

    local lp = GetSafeLocal and GetSafeLocal() or (GetLocal and GetLocal())
    local myNetID = (lp and (lp.netid or lp.netID)) or targetNetID or 0

    local formatted = format_name_with_ping(newName)
    var[1] = formatted

    is_ping_injecting = true
    pcall(SendVariantList, { [0] = "OnNameChanged", [1] = formatted, _is_ping_injected = true }, tonumber(myNetID))
    is_ping_injecting = false

    -- Block paket server mentah agar nama polos tanpa ping TIDAK PERNAH sampai ke engine client
    return true
end

variantHandlers.OnSDBroadcast = function(var)
    if state.sdbb then return true end
    return false
end

-- ==========================================
-- BLOCK / HIDE EVENT BUTTONS & QUEST TRACKERS
-- ==========================================
-- Server CPS mengirim OnEventButtonDataSet sekali saat login dengan 5 button
-- bernama khusus & JSON lengkap. Pre-seed kelima button itu supaya bisa langsung
-- di-hide ("active":false + flag 0) dan di-restore tanpa relog.
EventButtonCleaner = EventButtonCleaner or {}
EventButtonCleaner.running = false
EventButtonCleaner.sending = false
EventButtonCleaner.applied = false
EventButtonCleaner.data = EventButtonCleaner.data or {}

do
    local defaults = {
        { "AuctionButton",         "show_auction_ui",    "BaseEventButton",    0,  0,    30, "auction",         "Find Auction" },
        { "MailboxButton",         "show_mailbox_ui",    "BaseEventButton",    0,  0,    30, "mailbox",         "" },
        { "ClashEventButton",      "eventmenu",          "BaseEventButton",    0,  6244, 31, "clash-event",     "0" },
        { "BaseEventButton",       "dailychallengemenu", "BaseEventButton",    0,  3138, 10, "daily_challenge", "0" },
        { "ScrollsPurchaseButton", "showdungeonsui",     "DungeonEventButton", 20, 3138, 30, "scrollbank",      "20/20" },
    }
    for _, b in ipairs(defaults) do
        if not EventButtonCleaner.data[b[1]] then
            EventButtonCleaner.data[b[1]] = {
                flag = 1,
                json = string.format(
                    '{"active":true,"buttonAction":"%s","buttonState":0,"buttonTemplate":"%s","counter":%d,"counterMax":%d,"itemIdIcon":%d,"name":"%s","notification":0,"order":%d,"rcssClass":"%s","text":"%s"}',
                    b[2], b[3], b[4], b[4], b[5], b[1], b[6], b[7], b[8]
                ),
            }
        end
    end
end

function EventButtonCleaner.capture(var)
    if EventButtonCleaner.sending then return end
    if type(var) == "table" and type(var[1]) == "string" and type(var[3]) == "string" then
        EventButtonCleaner.data[var[1]] = { flag = tonumber(var[2]) or 0, json = var[3] }
    end
end

function EventButtonCleaner.sync()
    if EventButtonCleaner.sending or type(SendVariantList) ~= "function" then return end
    local hide = state.block_events == true
    if EventButtonCleaner.applied == hide then return end
    EventButtonCleaner.applied = hide
    EventButtonCleaner.sending = true
    for name, d in pairs(EventButtonCleaner.data) do
        if d.flag ~= 0 then
            local json = d.json or ""
            if hide then
                json = json:gsub('"active"%s*:%s*true', '"active":false')
            end
            pcall(SendVariantList, { [0] = "OnEventButtonDataSet", [1] = name, [2] = hide and 0 or d.flag, [3] = json }, -1, 0)
        end
    end
    EventButtonCleaner.sending = false
end

variantHandlers.OnEventButtonDataSet = function(var)
    if EventButtonCleaner.sending then return false end
    EventButtonCleaner.capture(var)
    if state.block_events then return true end
    return false
end

variantHandlers.OnSetEventButton = function(var)
    if state.block_events then return true end
    return false
end

variantHandlers.OnSetBPS = function(var)
    if state.block_events then return true end
    return false
end

variantHandlers.OnSetRole = function(var)
    if state.block_events then return true end
    return false
end

variantHandlers.OnSetGrowpass = function(var)
    if state.block_events then return true end
    return false
end



variantHandlers.OnSetBux = function(var)
    -- var[1] = jumlah gems terbaru. Server mengirim ini SETIAP saat gems berubah,
    -- termasuk saat login -> otomatis menggantikan nilai basi dari akun sebelumnya.
    local gems = tonumber(var[1])
    if gems then
        state.gems_balance = gems
    end
    return false
end

variantHandlers.OnFavItemUpdated = function(var)
    return false
end

variantHandlers.OnSetClothing = function(var, netid)
    if ClothesManager and ClothesManager.updateFromVariant then
        ClothesManager.updateFromVariant(var, netid)
    end
    return false
end

variantHandlers.OnTextOverlay = function(var)
    if ClothesManager and ClothesManager.suppressSkinUntil and os.clock() <= ClothesManager.suppressSkinUntil then
        local msg = tostring(var[1] or "")
        if msg:find("New custom skin applied", 1, true) then
            return true
        end
    end
    return false
end

local function onvariant(var, netid)
    local eventName = var[0]
    if not eventName then return false end

    local handler = variantHandlers[eventName]
    if handler then
        return handler(var, netid)
    end
    if type(eventName) == "string" and eventName:find("OnKill") then
        if has_valid_chat_text(state.respawn_msg) then
            RunDelayed(60, function()
                SendPacket(2, "action|input\n|text|" .. tostring(state.respawn_msg))
            end)
        end
    end
    return false
end

local function is_door_tile(fg)
    if not fg or fg == 0 then return false end
    if fg == 6 or fg == 7 or fg == 8 or fg == 12 or fg == 20 or fg == 26 or fg == 382 or fg == 418 or fg == 524 or fg == 710 or fg == 1000 or fg == 1006 or fg == 1074 or fg == 1210 or fg == 1342 or fg == 1420 or fg == 1450 or fg == 1684 or fg == 2272 or fg == 3800 or fg == 5980 then
        return true
    end
    local okInfo, item = pcall(GetItemInfo, fg)
    if okInfo and item then
        if item.actionType == 8 or item.actionType == 9 or (item.name and (item.name:lower():find("door") or item.name:lower():find("entrance") or item.name:lower():find("portal") or item.name:lower():find("gate"))) then
            return true
        end
    end
    return false
end

local function raw(packet)
    -- Fast Drop: On-Click Mode (1-Tap Drop: Sentuh icon item 1x -> langsung minta drop ke server)
    if state.fast_drop and state.fast_drop_on_click and packet and packet.type == 10 then
        local item_id = tonumber(packet.value)
        if item_id and item_id > 2147483647 then
            item_id = item_id - 4294967296
        end
        if item_id and is_fast_drop_eligible(item_id) then
            local now = os.clock()
            if (now - (UI._last_fast_drop_raw_ts or 0)) > 0.12 or UI._last_fast_drop_raw_id ~= item_id then
                UI._last_fast_drop_raw_ts = now
                UI._last_fast_drop_raw_id = item_id
                last_fast_drop_selected = item_id
                RunDelayed(1, function()
                    SendPacket(2, "action|drop\n|itemID|" .. tostring(item_id))
                end)
            end
            return true -- Blokir select/wear item biasa agar langsung masuk ke auto-confirm drop
        end
    end

    -- Backup tracker item terpilih (Bothax v5.62 GetPlayerItems().backpack.selected = 0)
    if packet and packet.type == 10 and tonumber(packet.value) then
        UI._last_selected_item = tonumber(packet.value)
    end

    local vkLoot = tonumber(state.hotkey_remote_loot) or 162
    local vkTP = tonumber(state.hotkey_fast_tp) or 160
    local vkModal = tonumber(state.hotkey_check_modal) or 70
    local vkBl = tonumber(state.hotkey_apt_blacklist) or 164

    if packet and packet.type == 3 then
        -- Blokir punch, place block, & wrench tile saat Hold TP / Remote Loot / Hold F Check Modal / Hold Alt Blacklist aktif
        if is_custom_key_held(vkTP)
            or is_custom_key_held(vkLoot)
            or (state.hold_f_check_modal ~= false and is_custom_key_held(vkModal))
            or (is_developer() and state.alt_click_blacklist ~= false and is_custom_key_held(vkBl))
            or (UI and UI._wrenchSuppressUntil and os.clock() < UI._wrenchSuppressUntil) then
            return true
        end
    end

    if packet and packet.type == 3 and packet.value == 32 then
        -- Anti-Wrench 10 blok (bypass otomatis saat Copy Sign Broadcast aktif!)
        if AntiWrench.isEnabled() and not (BroadcastFX and BroadcastFX.scan_sign) then
            local tile = GetTile(packet.px, packet.py)
            if tile and AntiWrench.isBlockedTile(tile.fg) then
                return true
            end
        end
    end

    if packet and packet.type == 3 and packet.value == 18 then
        local tile = GetTile(packet.px, packet.py)
        if tile and is_door_tile(tile.fg) then
            local lp = GetSafeLocal()
            if lp and lp.pos and lp.pos.x and lp.pos.y then
                local myX = math.floor((lp.pos.x + 10) / 32)
                local myY = math.floor((lp.pos.y + 15) / 32)
                local rawX = math.floor(lp.pos.x / 32)
                local rawY = math.floor(lp.pos.y / 32)
                if (myX == packet.px or rawX == packet.px) and (myY == packet.py or rawY == packet.py) then
                    SendPacketRaw(false, {
                        type = 7,
                        px = packet.px,
                        py = packet.py,
                        x = lp.pos.x,
                        y = lp.pos.y,
                        value = 18
                    })
                    return true
                end
            end
        end

        if state.tpdisplay and tile and tile.fg == 1422 then
            RunThread(function()
                local lp = GetSafeLocal()
                if lp and lp.pos and lp.pos.x and lp.pos.y then
                    state.originX = math.floor(lp.pos.x / 32)
                    state.originY = math.floor(lp.pos.y / 32)
                    FindTP(packet.px, packet.py)
                    Sleep(1)
                    FindTP(state.originX, state.originY)
                end
            end)
            return true
        end
    end
    return false
end

local function on_world_touch_wrench_pull(position, mouse_down)
    local WRENCH_ID = 32
    if not mouse_down then return false end
    if position == nil or position.x == nil or position.y == nil then return false end

    -- APT Touch-to-Set Pos 1-6 Mode
    if state.apt_setting_slot and state.apt_setting_slot >= 1 and state.apt_setting_slot <= 6 then
        local slot = state.apt_setting_slot
        local clickX = math.floor(position.x / 32)
        local clickY = math.floor(position.y / 32)
        set_apt_slot_pos(slot, clickX, clickY, GetSafeWorldName())
        TextOverlay("`w[`2APT Pos " .. slot .. "`w] Saved touch tile: `9(" .. clickX .. ", " .. clickY .. ")")
        state.apt_setting_slot = nil
        return true
    end

    -- 1. Hold [F] + Click Body -> Silent Check Modal (tanpa Pull)
    local vkModal = tonumber(state.hotkey_check_modal) or 70
    if state.hold_f_check_modal ~= false and is_custom_key_held(vkModal) then
        local target = find_closest_player(position)
        if target then
            local targetNetID = target.netID or target.netid
            local targetName = Filter(target.name or "Unknown")
            if targetNetID then
                UI._wrenchSuppressUntil = os.clock() + 0.45
                UI._fModalWaitNet = targetNetID
                SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. tostring(targetNetID) .. "|\nbuttonClicked|viewinv\n")
                RunThread(function()
                    Sleep(1500)
                    if UI and UI._fModalWaitNet == targetNetID then
                        SendPacket(2, "action|dialog_return\ndialog_name|popup\nnetID|" .. tostring(targetNetID) .. "|\nbuttonClicked|viewinv\n")
                    end
                    Sleep(2000)
                    if UI and UI._fModalWaitNet == targetNetID then
                        UI._fModalWaitNet = nil
                        TextOverlay("`4[Check Modal] `wNo inventory response from `e" .. targetName)
                    end
                end)
                return true
            end
        end
    end

    -- 2. Hold [Alt] + Click Body -> Toggle Player di APT Blacklist (Developer Only)
    local vkBl = tonumber(state.hotkey_apt_blacklist) or 164
    if is_developer() and state.alt_click_blacklist ~= false and is_custom_key_held(vkBl) then
        local target = find_closest_player(position)
        if target then
            local targetUID = tonumber(target.userid or target.userID or 0)
            local targetName = Filter(target.name or "Unknown"):gsub("^@+", "")
            if targetUID and targetUID > 0 then
                UI._wrenchSuppressUntil = os.clock() + 0.45
                state.apt_blacklist = state.apt_blacklist or {}
                state.apt_blacklist_names = state.apt_blacklist_names or {}
                if state.apt_blacklist[targetUID] then
                    state.apt_blacklist[targetUID] = nil
                    state.apt_blacklist_names[targetUID] = nil
                    TextOverlay("`w[APT Blacklist] `4Removed `e@" .. targetName .. " `7(" .. targetUID .. ")")
                else
                    state.apt_blacklist[targetUID] = true
                    state.apt_blacklist_names[targetUID] = targetName
                    TextOverlay("`w[APT Blacklist] `2Added `e@" .. targetName .. " `7(" .. targetUID .. ")")
                end
                save_config()
                return true
            end
        end
    end

    local vkLoot = tonumber(state.hotkey_remote_loot) or 162
    if is_custom_key_held(vkLoot) then
        local clickX = math.floor(position.x / 32)
        local clickY = math.floor(position.y / 32)
        local isObjSuccess, objList = pcall(GetObjectList)
        if isObjSuccess and objList then
            local maxDistSq = 64 * 64
            for _, obj in pairs(objList) do
                if obj and obj.pos and obj.oid then
                    local dx = obj.pos.x - position.x
                    local dy = obj.pos.y - position.y
                    local distSq = (dx * dx) + (dy * dy)
                    if distSq <= maxDistSq then
                        SendPacketRaw(false, { type = 11, value = obj.oid, x = obj.pos.x, y = obj.pos.y })
                    end
                end
            end
        end
        return true
    end

    local vkTP = tonumber(state.hotkey_fast_tp) or 160
    if is_custom_key_held(vkTP) then
        local clickX = math.floor(position.x / 32)
        local clickY = math.floor(position.y / 32)
        
        RunThread(function()
            FindPath(clickX, clickY)
            local waited = 0
            while waited < 4000 do
                local ok, nowLp = pcall(GetLocal)
                if ok and nowLp and nowLp.pos then
                    local nowX = math.floor(nowLp.pos.x / 32)
                    local nowY = math.floor(nowLp.pos.y / 32)
                    if nowX == clickX and nowY == clickY then
                        break
                    end
                end
                Sleep(50)
                waited = waited + 50
            end
            pcall(SendPacketRaw, false, { type = 8, pos_x = clickX * 32 + 16, pos_y = clickY * 32 + 16 })
            SendTileEffect(clickX * 32 + 16, clickY * 32 + 16)
        end)
        return true
    end

    if not state.wrench_touch_pull then return false end

    local success, player_items = pcall(GetPlayerItems)
    local api_selected = success and player_items and (
        (player_items.backpack and (tonumber(player_items.backpack.selected) or tonumber(player_items.backpack.selected_item)))
        or tonumber(player_items.selected)
    ) or 0
    local selected_item = (api_selected > 0) and api_selected or (tonumber(UI._last_selected_item) or 0)
    if selected_item ~= WRENCH_ID then return false end

    local target = find_closest_player(position)
    if not target then return false end

    local targetNetID = target.netID or target.netid
    local targetName = target.name or "Unknown"
    if targetNetID then
        perform_wrench_action(targetNetID, targetName, { force_pull = true })
        return true
    end

    return false
end

-- ==========================================
-- LOG USER INFO TO ProxyHELL.txt
-- ==========================================
local function logUserInfo()
    local success, localPlayer = pcall(GetLocal)
    if not success or not localPlayer then return end
    local uid = localPlayer.userid or localPlayer.netID or "Unknown"
    local name = localPlayer.name or "Unknown"
    local world = GetWorld() and GetWorld().name or "Unknown"
    local date = os.date("%Y-%m-%d %H:%M:%S")
    local content = string.format([[
===================================
 PROXY TeamHELL - USER LOG
===================================
User ID      : %s
GrowID       : %s
World        : %s
Date/Time    : %s
Status       : Authenticated
===================================
]], tostring(uid), tostring(name), tostring(world), date)
    local f = io.open("ProxyHELL.txt", "w")
    if f then
        f:write(content)
        f:close()
    end
end

--#endregion
--#region 14. AUTHENTICATION & SECURITY (Whitelist & Telemetry)
-- ============================================================================
-- 14. AUTHENTICATION & SECURITY (Whitelist & Telemetry) ======================
-- ============================================================================
local AuthSources = {
    { name = "HELL Whitelist",  url = "https://raw.githubusercontent.com/justbrytn/hell-proxy/refs/heads/main/whitelist.txt" },
}

local function parse_and_validate_uid(response, myUID)
    if not response then return false end
    if type(response) == "table" then
        if type(response.body) == "string" then response = response.body
        elseif type(response.content) == "string" then response = response.content
        else return false end
    end
    if type(response) ~= "string" or response == "" then return false end
    for line in response:gmatch("[^\r\n]+") do
        local cleanLine = line:match("^%s*(.-)%s*$")
        local uidNum = tonumber(cleanLine:match("^(%d+)"))
        if uidNum == myUID then
            return true
        end
    end
    return false
end

local function AuthenticateUID()
    local isSuccess, localPlayer = pcall(GetLocal)
    if not isSuccess or not localPlayer then return false end
    local myUID = tonumber(localPlayer.userid or localPlayer.netID or 0)
    if myUID == 0 then return false end
    LogToConsole(string.rep("\n", 40))
    LogToConsole("`4[TeamHELL Proxy]: `wChecking authorization for UID : `2"..tostring(myUID))

    -- Loop semua sumber whitelist (HELL Worker + Osas Worker)
    for _, src in ipairs(AuthSources) do
        if src.url and src.url ~= "" then
            local url = src.url .. "?t=" .. os.time()
            local success, response = pcall(MakeRequest, url, "GET")
            if success and parse_and_validate_uid(response, myUID) then
                LogToConsole("`4[TeamHELL Proxy]: `2Authorized successfully via " .. (src.name or "Whitelist") .. "!")
                return true
            end
        end
    end

    LogToConsole("`4[HELL Proxy]: `wFailed to authorize UID!")
    return false
end

-- ==========================================
-- BACKGROUND HOTKEY LISTENER
-- ==========================================
local function start_hotkey_listener()
    RunThread(function()
        local delete_was_pressed = false
        local f1_was_pressed = false
        local spam_was_pressed = false
        local champ_was_pressed = false
        local hold_active = false
        while true do
            -- 0. Toggle ImGui Window: Configurable Hotkey (Default F1)
            local vkUI = tonumber(state.hotkey_toggle_ui) or 112
            if is_custom_key_held(vkUI) then
                if not f1_was_pressed then
                    f1_was_pressed = true
                    UI.ShowImGui = not UI.ShowImGui
                end
            else
                f1_was_pressed = false
            end

            -- 0.5 Toggle Auto Spammer: Configurable Hotkey (Default Backslash \ / 220)
            local vkSpam = tonumber(state.hotkey_toggle_spam) or 220
            if is_custom_key_held(vkSpam) then
                if not spam_was_pressed then
                    spam_was_pressed = true
                    if toggle_spammer then
                        toggle_spammer()
                    elseif state.spam_active then
                        state.spam_active = false
                        TextOverlay("`w[`4Spammer Stopped`w]")
                        save_config()
                    else
                        start_spammer_thread()
                        TextOverlay("`w[`2Spammer Started`w]")
                        save_config()
                    end
                end
            else
                spam_was_pressed = false
            end

            -- 0.6 Consume Champagne Hotkey (Default F11 / 122, aktif hanya saat /cmp ON)
            if state.consume_champ_hotkey == true then
                local vkChamp = tonumber(state.hotkey_consume_champ) or 122
                if is_custom_key_held(vkChamp) then
                    if not champ_was_pressed then
                        champ_was_pressed = true
                        local champ_id = 17070
                        if type(GetItemByName) == "function" then
                            local okItem, it = pcall(GetItemByName, "Champagne")
                            if okItem and type(it) == "table" and tonumber(it.id) and it.id > 0 then
                                champ_id = math.floor(it.id)
                            end
                        end
                        if (getItemCount(champ_id) or 0) > 0 then
                            local lp = GetLocal and GetLocal() or nil
                            if lp and lp.pos then
                                local tx = math.floor(lp.pos.x / 32)
                                local ty = math.floor(lp.pos.y / 32)
                                SendPacketRaw(false, {
                                    type = 3,
                                    value = champ_id,
                                    px = tx,
                                    py = ty,
                                    x = lp.pos.x,
                                    y = lp.pos.y
                                })
                                TextOverlay("`2Used 1 Champagne...")
                            end
                        else
                            TextOverlay("`4No Champagne in inventory!")
                        end
                    end
                else
                    champ_was_pressed = false
                end
            else
                champ_was_pressed = false
            end

            -- 1. Toggle APT Mode: Configurable Hotkey (Default Delete)
            -- [DEVELOPER GATE] Hanya UID 366859 / 974496 yang bisa gunakan hotkey APT
            if is_developer() and state.apt_toggle_mode ~= false then
                local vkToggle = tonumber(state.hotkey_toggle_apt) or 46
                if is_custom_key_held(vkToggle) then
                    if not delete_was_pressed then
                        delete_was_pressed = true
                        if chatCommands and chatCommands.apt then
                            chatCommands.apt()
                        else
                            state.apt = not state.apt
                            local status = state.apt and "`2ON" or "`4OFF"
                            TextOverlay("`w[Auto Pull] `wis now " .. status)
                            save_config()
                        end
                    end
                else
                    delete_was_pressed = false
                end
            end

            -- 2. Tile Presence Scanner: Hold Mode (Configurable Hotkey, Default Left Alt) OR Master APT Mode
            local vkHold = tonumber(state.hotkey_hold_apt) or 164
            local is_holding_alt = (is_developer() and state.apt_hold_mode ~= false and is_custom_key_held(vkHold))
            local is_scanner_active = is_holding_alt or (state.apt == true)

            if is_scanner_active then
                local active_positions = get_active_apt_positions()
                if #active_positions > 0 then
                    local now_clock = os.clock()
                    if is_holding_alt then
                        if (now_clock - (last_apt_effect_time or 0)) >= 0.20 then
                            last_apt_effect_time = now_clock
                            for _, pos in ipairs(active_positions) do
                                SendTileEffect(pos.x * 32 + 16, pos.y * 32 + 16)
                            end
                        end
                    end

                    local ok, pList = pcall(GetPlayerList)
                    if ok and pList then
                        for _, p in pairs(pList) do
                            if not should_skip_player(p) and p.pos and p.pos.x and p.pos.y then
                                local pCenterX = p.pos.x + 10
                                local pCenterY = p.pos.y + 15

                                for _, pos in ipairs(active_positions) do
                                    local tCenterX = pos.x * 32 + 16
                                    local tCenterY = pos.y * 32 + 16
                                    local dx = math.abs(pCenterX - tCenterX)
                                    local dy = math.abs(pCenterY - tCenterY)

                                    if dx <= 30 and dy <= 38 then
                                        local keyName = get_hotkey_name_by_vk(vkHold)
                                        local tag = is_holding_alt and ("Hold " .. keyName) or "Auto Pull"
                                        check_and_execute_pull(p, tag .. " (Pos " .. pos.slot .. ")")
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if is_holding_alt then
                -- Polling rate saat Hold Hotkey ditekan
                if state.apt_instant_mode ~= false then
                    Sleep(1)
                else
                    Sleep(5)
                end
            elseif state.apt then
                -- Ultra-Fast Polling untuk Master APT: 1ms (1000 checks/detik) saat Instant Mode aktif
                if state.apt_instant_mode ~= false then
                    Sleep(1)
                else
                    Sleep(4)
                end
            else
                Sleep(25)
            end
        end
    end)
end

--#endregion
--#region 15. INITIALIZATION & BACKGROUND THREADS
-- ============================================================================
-- 15. INITIALIZATION & BACKGROUND THREADS ====================================
-- ============================================================================
load_config()
-- Reset cache gems: nilai dari config bisa basi (milik akun sebelumnya).
-- Gems akan terisi real-time dari OnSetBux / memory game saat dibutuhkan.
state.gems_balance = 0
state.tax_credits = 0
applyCustomDropAliases()
applyDisabledCommands()
apply_antilag(state.antilag)

state.spam_active = false

if AuthenticateUID() then
    (function()
        logUserInfo()
        local localPlayer = GetLocal()
        local uid = (localPlayer and (localPlayer.userid or localPlayer.netID)) or "Unknown"
        local playerName = Filter((localPlayer and localPlayer.name) or "Unknown")
        local worldName = Filter((GetWorld() and GetWorld().name) or "Unknown")
        pcall(function()
            Webhuk(webhook.inject, "Proxy by TeamHELL", "", "**Player:** `2" .. playerName .. "`w\n**UID:** `9" .. tostring(uid) .. "`w\n**World:** `9" .. worldName .. "`w\n**Status:** `2Authenticated`w\n**Time:** " .. os.date("%I:%M %p"))
        end)
        AddHook("onsendpacket", "onsendpacket", onsendpacket)
        AddHook("onvariant", "onvariant", onvariant)
        AddHook("onsendpacketraw", "onsendpacketraw", raw)
        AddHook("onworldtouch", "onworldtouch", on_world_touch_wrench_pull)
        AddHook("onprocesstankupdatepacket", "on_anti_lag_tank", on_incoming_tank_packet)
        AddHook("OnInput", "InputDetector", InputDetector)
        AddHook("OnDraw", "UIManager_Draw", SafeRenderImGui)
        start_hotkey_listener()
        start_fast_drop_thread()
        SmartConvert.startThread()
        DevGate.start_sync_thread()
        LogToConsole("`4[TeamHELL Proxy]: `wAuthorized User : `2" .. tostring(uid))
        LogToConsole("`4[TeamHELL Proxy]: `oTo view available commands, use `2/proxy `ocommand!")
        TextOverlay("`w[`2Authorized User`w : `9" .. tostring(uid) .. "`w]")
        SendPacket(2, "action|input\ntext|`oProxy `wby `bSeC `sStore `w(evil)")
        -- Modfly otomatis ON saat script dijalankan (force sekali di awal).
        -- Tidak di-force ulang selama script hidup, jadi tetap bisa dimatikan
        -- lewat /fly atau checkbox ImGui, dan nggak nyala sendiri lagi.
        pcall(UI.SetBothaxModfly, true)
        if EventButtonCleaner then
            EventButtonCleaner.sync()
        end
        SendVariantList({ [0] = "OnDialogRequest", [1] = dialogs.opening })
        RunThread(function()
            Sleep(500)
            sync_local_bank_balance(true)
            if state.show_ping_name then
                start_ping_name_thread()
            end
            Sleep(1100)
            ensure_radio_disabled()
        end)
    end)()
else
    (function()
        local uid = GetLocal().userid or "Unknown"
        local name = Filter(GetLocal().name or "Unknown")
        Webhuk(webhook.allow, "Proxy by TeamHELL", "", "**Player:** `2" .. name .. "`w\n**UID :** `9" .. tostring(uid) .. "`w\n**Status:** `4ILLEGAL ATTEMPT`w\n**Time:** " .. os.date("%I:%M %p"))
        LogToConsole("`4[ACCESS DENIED] `2UserID has not been authenticated `w(`9" .. tostring(uid) .. "`w)! `4Script terminated`w.")
        RunThread(function()
            Sleep(500)
            TextOverlay("`4[ACCESS DENIED] `2UserID has not been authenticated `w! `4Script terminated`w.")
        end)
        return
    end)()
end
--#endregion

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

local external_monitor_present = false

for _, monitor in ipairs(hl.get_monitors()) do
    if monitor.description ~= "Sharp Corporation LQ133M1JW62A" then
        external_monitor_present = true
        break
    end
end

-- External monitor (manually set mode and scaling)
-- hl.monitor({
--     output = "desc:Dell Inc. DELL P1917S NGRP68260BQB",
--     mode = "1280x1024@75.03Hz",
--     position = "0x0",
--     scale = 1,
-- })
-- 
-- hl.monitor({
--     output = "desc:ASUSTek COMPUTER INC XG27ACS T5LMTF159485",
--     mode = "2560x1440@180.00Hz",
--     position = "0x0",
--     scale = 1,
-- })

-- The lab monitor
hl.monitor({
	output = "desc:HP Inc. HP P27 G5 CNC4142QT4",
	mode = "1920x1080@74.97Hz",
	position = "0x0",
	scale = 1,
})

-- Fujitsu UH-X laptop's screen
-- Laptop's screen is disabled if external monitor display is attached
if external_monitor_present then
    hl.monitor({
        output = "desc:Sharp Corporation LQ133M1JW62A",
        disabled = true,
    })
else
    hl.monitor({
        output = "desc:Sharp Corporation LQ133M1JW62A",
        mode = "1920x1080@60.05",
        position = "1920x0",
        scale = 1.33, -- Add custom scaling factor
    })
end
-- OR
-- hl.monitor({
--     output = "desc:Sharp Corporation LQ133M1JW62A",
--     mode = "1920x1080@60.05",
--     position = "1366x0",
--     scale = 1.50,
-- })

-- Institute's monitor
-- TBD

-- Fallback rule
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})

-- Removing duplicate entry of a lab monitor
hl.monitor({
    output = "DP-3",
    disabled = true,
})

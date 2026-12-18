-- Switch macOS light/dark at sunrise/sunset, right away.
-- macOS "Auto" appearance waits until the Mac is idle before switching.

local timer = nil

local function setDark(dark)
	if (hs.host.interfaceStyle() == "Dark") == dark then
		return
	end
	hs.osascript.applescript(
		"tell application \"System Events\" to tell appearance preferences to set dark mode to " .. tostring(dark)
	)
end

local function utcOffsetHours()
	local now = os.time()
	local utc = os.date("!*t", now)
	utc.isdst = os.date("*t", now).isdst
	return os.difftime(now, os.time(utc)) / 3600
end

local function update()
	if timer then
		timer:stop()
		timer = nil
	end

	local loc = hs.location.get()
	if not loc then
		return
	end

	local now = os.time()
	local offset = utcOffsetHours()
	local sunrise = hs.location.sunrise(loc.latitude, loc.longitude, offset)
	local sunset = hs.location.sunset(loc.latitude, loc.longitude, offset)
	if type(sunrise) ~= "number" or type(sunset) ~= "number" then
		return
	end

	setDark(now < sunrise or now >= sunset)

	local nextChange
	if now < sunrise then
		nextChange = sunrise
	elseif now < sunset then
		nextChange = sunset
	else
		nextChange = hs.location.sunrise(loc.latitude, loc.longitude, offset, os.date("*t", now + 24 * 3600))
	end
	if type(nextChange) ~= "number" then
		return
	end

	-- +5s so the next run lands after the boundary, not just before it
	timer = hs.timer.doAfter(math.max(nextChange - now, 0) + 5, update)
end

hs.location.start()
hs.location.register("appearance", update)

-- Timers don't fire while the Mac sleeps, so catch up on wake
local wakeWatcher = hs.caffeinate.watcher.new(function(event)
	if event == hs.caffeinate.watcher.systemDidWake or event == hs.caffeinate.watcher.screensDidUnlock then
		update()
	end
end)
wakeWatcher:start()

update()

return { update = update, wakeWatcher = wakeWatcher }

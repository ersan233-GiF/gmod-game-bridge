-- Game Bridge v6 — HTTP 模式
-- Python HTTP server @ 127.0.0.1:27808
-- GMod 通过 http.Fetch 通信
if SERVER then

local BRIDGE_URL = "http://127.0.0.1:27808"
local HB_INTERVAL = 2
local active = false
local retry_count = 0

-- ====== 执行命令 ======
local function execute(cmd)
	local ok, err = pcall(function()
		local parts = {}
		for part in cmd:gmatch("%S+") do parts[#parts+1] = part end
		local op = parts[1] or ""
		local arg = parts[2]

		if op == "exec" then
			local c = cmd:sub(6)
			RunConsoleCommand(unpack(string.Explode(" ", c)))
			return "OK: exec " .. c

		elseif op == "lua" then
			local code = cmd:sub(5)
			local fn, e = CompileString(code, "bridge", false)
			if fn then
				local result = { fn() }
				local out = {}
				for _, v in ipairs(result) do out[#out+1] = tostring(v) end
				return "LUA: " .. table.concat(out, ", ")
			else
				return "LUA_ERR: " .. tostring(e)
			end

		elseif op == "map" then
			if arg then RunConsoleCommand("changelevel", arg); return "OK: map " .. arg
			else return "ERR: map requires name" end

		elseif op == "gamemode" then
			if arg then RunConsoleCommand("gamemode", arg); return "OK: gamemode " .. arg
			else return "ERR: gamemode requires name" end

		elseif op == "cvars" then
			local lines = {}
			for _, n in ipairs({"sv_airaccelerate","sv_accelerate","sv_friction","sv_maxvelocity","sv_maxspeed","sv_gravity","sv_stepsize","sv_stopspeed","mp_falldamage","physgun_limited","sbox_godmode","sbox_noclip","sbox_weapons","sbox_playershurtplayers"}) do
				lines[#lines+1] = n .. "=" .. (GetConVarString(n) or "?")
			end
			return "CVARS: " .. table.concat(lines, " | ")

		elseif op == "players" then
			local lines = {}
			for _, ply in ipairs(player.GetAll()) do
				local vel = ply:GetVelocity()
				lines[#lines+1] = string.format("%s|%s|HP=%d|Run=%.0f|Walk=%.0f|Jump=%.0f|Grav=%.2f|Step=%.1f|MaxSpd=%.0f|Spd2D=%d",
					ply:SteamID() or "?", ply:Nick(), ply:Health(),
					ply:GetRunSpeed(), ply:GetWalkSpeed(), ply:GetJumpPower(),
					ply:GetGravity(), ply:GetStepSize(), ply:GetMaxSpeed(),
					math.floor(vel:Length2D()))
			end
			return "PLAYERS: " .. table.concat(lines, "\n")

		elseif op == "bhop" then
			local pname, limit = arg, tonumber(parts[3]) or 0
			if not pname then return "ERR: bhop requires player name" end
			local targets = {}
			for _, p in ipairs(player.GetAll()) do
				if p:Nick():lower():find(pname:lower(), 1, true) then targets[#targets+1] = p end
			end
			if #targets == 0 then return "ERR: player not found" end
			if ulx and ulx.bhop then
				ulx.bhop(game.GetWorld(), targets, limit, false)
				return "OK: bhop " .. #targets .. "p limit=" .. limit
			end
			return "ERR: ulx.bhop unavailable"

		elseif op == "unbhop" then
			local pname = arg
			if not pname then return "ERR: unbhop requires player name" end
			local targets = {}
			for _, p in ipairs(player.GetAll()) do
				if p:Nick():lower():find(pname:lower(), 1, true) then targets[#targets+1] = p end
			end
			if #targets == 0 then return "ERR: player not found" end
			if ulx and ulx.bhop then
				ulx.bhop(game.GetWorld(), targets, 0, true)
				return "OK: unbhop " .. #targets .. "p"
			end
			return "ERR: ulx.bhop unavailable"

		elseif op == "status" then
			return string.format("STATUS map=%s mode=%s players=%d ents=%d",
				game.GetMap(), GAMEMODE and GAMEMODE.Name or "?", #player.GetAll(), #ents.GetAll())

		elseif op == "help" then
			return "命令: exec|lu a|map|gamemode|cvars|players|bhop|unbhop|status|help"

		elseif op == "echo" then
			return cmd:sub(6)

		else
			return "ERR: unknown '" .. op .. "'"
		end
	end)
	if not ok then return "CRASH: " .. tostring(err) end
	return ok
end

-- ====== 心跳 + 取命令 ======
local function heartbeat()
	local qs = "map=" .. (game.GetMap() or "?") .. "&players=" .. #player.GetAll()
	http.Fetch(BRIDGE_URL .. "/heartbeat?" .. qs,
		function(body)
			if body and #body > 0 then
				MsgC(Color(100,200,255), "[Bridge] ← " .. body .. "\n")
				local result = execute(body)
				-- 结果发回
				if result and result ~= "" then
					http.Post(BRIDGE_URL .. "/result", { data = result },
						function(_) end, function(_) end)
				end
			end
		end,
		function(err)
			if retry_count < 5 then
				retry_count = retry_count + 1
			end
		end
	)
end

-- ====== 激活 ======
local function activate()
	if active then return end
	active = true
	MsgC(Color(100,255,100), "[Game Bridge] HTTP → " .. BRIDGE_URL .. "\n")
	heartbeat()
	timer.Create("BridgeHB", HB_INTERVAL, 0, heartbeat)
end

-- cvar 变化触发 (server.cfg 加载时触发)
cvars.AddChangeCallback("sv_airaccelerate", activate, "bridge_act")
-- 兜底
timer.Create("BridgeFallback", 5, 1, activate)

end -- SERVER

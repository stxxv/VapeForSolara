local cloneref = cloneref or function(obj)
	return obj
end

local playersService = cloneref(game:GetService('Players'))
local inputService = cloneref(game:GetService('UserInputService'))
local replicatedStorage = cloneref(game:GetService('ReplicatedStorage'))
local collectionService = cloneref(game:GetService('CollectionService'))
local runService = cloneref(game:GetService('RunService'))

local gameCamera = workspace.CurrentCamera
local lplr = playersService.LocalPlayer
local vape = shared.vape
local entitylib = vape.Libraries.entity
local targetinfo = vape.Libraries.targetinfo
local prediction = vape.Libraries.prediction

local function getTool()
	return lplr.Character and lplr.Character:FindFirstChildWhichIsA('Tool', true) or nil
end

local function notif(...)
	return vape:CreateNotification(...)
end

local function parsePositions(v, func)
	if v:IsA('Part') then
		local start = -(v.Size / 2) + Vector3.new(1.5, 1.5, 1.5)
		for x = 0, v.Size.X - 1, 3 do
			for y = 0, v.Size.Y - 1, 3 do
				for z = 0, v.Size.Z - 1, 3 do
					local vec = start + Vector3.new(x, y, z)
					vec = v.CFrame:PointToWorldSpace(vec)
					vec = Vector3.new(math.round(vec.X), math.round(vec.Y), math.round(vec.Z))
					func(vec)
				end
			end
		end
	end
end

local function run(func)
	xpcall(func, function(err)
        local time, timestamp, date, filecontents, contents = string.lower(os.date('%I:%M%p')), nil, os.date('%d/%m/%y')

        do
            if isfile('newvape/error.txt') then
                filecontents = readfile('newvape/error.txt')
            end

            timestamp = `{time}, {date}`
            contents = ((filecontents and filecontents ~= '') and `{filecontents}\n\ntimestamp: {timestamp}\nerror: {debug.traceback(err, 2)}`) or `timestamp: {timestamp}\nerror: {debug.traceback(err, 2)}`
        end

        writefile('newvape/error.txt', contents)
        notif('Vape', `Module failed to load: {tostring(err)}`, 10, 'alert')
    end)
end

local function ceCheck()
	if not (require or debug.getupvalue or debug.getupvalues or debug.getconstants or debug.getconstant or debug.getproto or debug.getprotos or debug.setconstant) then
		return true
	end

	local exec = string.lower(getexecutorname()) or 'none'
	if table.find({ 'xeno', 'solara', 'none' }, exec) then
		return true
	end

	local request = http and http.request or http_request or request or httprequest
	local req = request({
		Url = 'https://mockhttp.org/get',
		Method = 'GET',
		Headers = {
			['Content-Type'] = 'application/json',
		},
	})

	if req.Success then
		local data = httpService:JSONDecode(req.Body)

		for i, v in data.headers do
			if string.find(i, 'xeno') then
				return true
			end
		end
	end

	local suc, res = pcall(function()
		return require(lplr.PlayerScripts.PlayerModule).controls
	end)

	if not suc or not res or type(res) ~= 'table' then
		return true
	end

	return false
end

getgenv().ce = ce
if not ce then
    run(function()
        local Knit = require(replicatedStorage.Modules.Knit.Client)
        if not debug.getupvalue(Knit.Start, 1) then
            repeat task.wait() until debug.getupvalue(Knit.Start, 1)
        end

        bd = setmetatable({
            BedwarsShop = require(replicatedStorage.Constants.BedWarsShop),
            BedwarsUpgrades = require(replicatedStorage.Constants.BedWarsTeamUpgrades),
            Blink = require(replicatedStorage.Blink.Client),
            BreakTimes = require(replicatedStorage.Constants.Blocks),
            BowClient = require(replicatedStorage.Client.Components.All.Tools.BowClient),
            CombatConstants = require(replicatedStorage.Constants.Melee),
            Communication = require(replicatedStorage.Client.Communication),
            Knit = Knit,
            Entity = require(replicatedStorage.Modules.Entity),
            ServerData = require(replicatedStorage.Modules.ServerData),
        }, {
            __index = function(self, ind)
                rawset(self, ind, ind:find('Service') and Knit.GetService(ind) or Knit.GetController(ind))
                return rawget(self, ind)
            end
        })

        task.spawn(function()
            local map = workspace:WaitForChild('Map', 99999)
            if map and vape.Loaded ~= nil then
                vape:Clean(map.DescendantAdded:Connect(function(v)
                    parsePositions(v, function(pos)
                        store.blocks[pos] = v
                    end)
                end))
                vape:Clean(map.DescendantRemoving:Connect(function(v)
                    parsePositions(v, function(pos)
                        if store.blocks[pos] == v then
                            store.blocks[pos] = nil
                            store.serverBlocks[pos] = nil
                        end
                    end)
                end))
                for _, v in map:GetDescendants() do
                    parsePositions(v, function(pos)
                        store.blocks[pos] = v
                        store.serverBlocks[pos] = v
                    end)
                end
            end
        end)

        vape:Clean(function()
            table.clear(store.blocks)
            table.clear(store)
        end)
    end)

    return {loaded = true}
end

notif('Vape', 'Solara support not completed yet for Bridge Duel. Use Frost @ projectfrost.live for an compatible executor.', 60, 'alert')
return {loaded = false}
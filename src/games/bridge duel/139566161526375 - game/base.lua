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

getgenv().bd = {}
getgenv().store = {
	blocks = {},
	serverBlocks = {}
}

vape:Clean(function()
	for _, v in {'bd', 'store'} do
		getgenv()[v] = nil
	end
end)

local function getTool()
	return lplr.Character and lplr.Character:FindFirstChildWhichIsA('Tool', true) or nil
end

local function notif(...)
	return vape:CreateNotification(...)
end

local function createDownloader(text)
	local downloader = vape.Downloader
	if not downloader then
		downloader = Instance.new('TextLabel')
		downloader.BackgroundTransparency = 1
		downloader.FontFace = uipallet.Font
		downloader.Size = UDim2.new(1, 0, 0, 40)
		downloader.TextColor3 = Color3.new(1, 1, 1)
		downloader.TextSize = 20
		downloader.TextStrokeTransparency = 0
		downloader.Parent = vape.gui
		vape.Downloader = downloader
	end

	downloader.Text = 'Downloading '..text
end

local function downloadFile(path, callback)
	if not isfile(path) then
		createDownloader(path)
		local success, data = pcall(function()
			return game:HttpGet('https://raw.githubusercontent.com/stxxv/VapeCompiled/'..readfile('newvape/profiles/commit.txt')..'/'..select(1, path:gsub('newvape/', '')), true)
		end)
		if not success or data == '404: Not Found' then
			error(data)
		end
		if path:find('.lua') then
			data = '--This watermark is used to delete the file if its cached, remove it to make the file persist after vape updates.\n'..data
		end
		writefile(path, data)
	end
	return (callback or readfile)(path)
end
getgenv().downloadFile = downloadFile

run(function()
	for _, v in {'newvape/libraries/bridgeduel', 'newvape/libraries/bridgeduel/game'} do
		if not isfolder(v) then
			makefolder(v)
		end
	end

	local construct = loadstring(downloadFile('newvape/libraries/bridgeduel/game/construct.lua'))()
	repeat task.wait() until construct ~= nil and construct.loaded
end)

for _, v in {'Reach', 'SilentAim', 'Disabler', 'HitBoxes', 'MurderMystery', 'AutoRejoin'} do
	vape:Remove(v)
end
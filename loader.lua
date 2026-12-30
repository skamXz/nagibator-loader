--[[
    nagibator.v2 loader (этот файл можно выкладывать на публичный GitHub)

    Что делает: спрашивает у сервера владельца, можно ли тебе запускать скрипт, и если можно - запускает его.
    Что уходит на сервер: твой ник Roblox, UserId, PlaceId игры, время запроса и ключ, который выдал владелец.
    Больше ничего не собирается и не отправляется. Владелец видит эти запуски у себя в журнале.

    Как запускать:
        getgenv().NAG_KEY = "твой ключ"   -- только первый раз, дальше ключ хранится в файле skeet.hub/user.key
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ИМЯ/РЕПОЗИТОРИЙ/main/loader.lua"))()

    Владелец первый раз запускает так (ключ владельца запоминается в файле skeet.hub/owner.key):
        getgenv().NAG_ADMIN_KEY = "ключ владельца"
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ИМЯ/РЕПОЗИТОРИЙ/main/loader.lua"))()
]]

local BASE = "https://nagibator-w1.kirill2708sam.workers.dev" -- адрес твоего Worker, без слеша в конце

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local env = (type(getgenv) == "function" and getgenv()) or _G
local FOLDER = "skeet.hub"

local function say(text)
    print("[nagibator.v2] " .. text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "nagibator.v2", Text = text, Duration = 6,
        })
    end)
end

-- ключи: из getgenv() (и запоминаются в файл) или из файла
local function loadSaved(globalName, fileName)
    local value = env[globalName]
    local path = FOLDER .. "/" .. fileName
    if type(value) == "string" and value ~= "" then
        pcall(function()
            if not isfolder(FOLDER) then makefolder(FOLDER) end
            writefile(path, value)
        end)
        return value
    end
    local ok, data = pcall(function() return isfile(path) and readfile(path) or "" end)
    return (ok and type(data) == "string") and (data:gsub("%s+", "")) or ""
end

local userKey = loadSaved("NAG_KEY", "user.key")
local adminKey = loadSaved("NAG_ADMIN_KEY", "owner.key")

local requestFn = (type(request) == "function" and request)
    or (type(http_request) == "function" and http_request)
    or (type(syn) == "table" and type(syn.request) == "function" and syn.request) or nil

local lp = Players.LocalPlayer
local query = {
    "uid=" .. tostring(lp.UserId),
    "name=" .. HttpService:UrlEncode(lp.Name),
    "place=" .. tostring(game.PlaceId),
}
if userKey ~= "" then query[#query + 1] = "key=" .. HttpService:UrlEncode(userKey) end

local headers
if adminKey ~= "" then
    if requestFn then
        headers = { ["X-Admin-Key"] = adminKey }
    else
        query[#query + 1] = "admin=" .. HttpService:UrlEncode(adminKey)
    end
end
local url = BASE .. "/load?" .. table.concat(query, "&")

say("checking access (nickname, UserId, place id and time are sent to the script owner's server)")

local status, body
if requestFn then
    local ok, res = pcall(requestFn, { Url = url, Method = "GET", Headers = headers })
    if ok and type(res) == "table" then
        status, body = res.StatusCode or res.Status, res.Body
    else
        body = tostring(res)
    end
else
    local ok, res = pcall(function() return game:HttpGet(url, true) end)
    if ok then
        status, body = 200, res
    else
        body = tostring(res)
    end
end

if status ~= 200 or type(body) ~= "string" then
    if status == 403 then
        say("access denied: " .. tostring(body))
    else
        say("could not reach the server (" .. tostring(status or body) .. ")")
    end
    return
end

local fn, err = loadstring(body, "=nagibator.v2")
if not fn then
    say("script error: " .. tostring(err))
    return
end
local ok, runErr = pcall(fn)
if not ok then say("script crashed: " .. tostring(runErr)) end

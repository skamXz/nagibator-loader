# nagibator.v2 loader

This repository contains only the loader. The script itself is not stored here: it is delivered by the
owner's server to people on the owner's whitelist.

## What the loader sends

When you run it, the loader sends the following to the owner's server, and nothing else:

- your Roblox username and UserId
- the PlaceId of the game you are in
- the time of the request (added by the server)
- the access key you were given (if the server requires one)

The owner sees these launches in a log. The code collects no IP address, hardware id or file list.

## Usage

```lua
getgenv().NAG_KEY = "your key" -- first run only, it is saved to skeet.hub/user.key
loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/loader.lua"))()
```

If you are not on the whitelist the loader prints "access denied" and stops.

fx_version "bodacious"
game "gta5"

author "Erioz"
description "ONE - Powerful FiveM Anticheat"
version "1.0.0"

lua54 "yes"

ui_page "resource/ui/index.html"

files {
    "resource/wrapper.lua",
    "resource/ui/index.html",
    'resource/ui//script.js'
}

shared_scripts {
    "resource/shared/shared.lua",
    "resource/shared/logger.lua",
    "config.lua",
    "resource/index/secure/*.lua"
}

client_scripts {
    "resource/client/client.lua",
    "resource/client/secure/*.lua"
}

server_scripts {
    "@oxmysql/lib/MySQL.lua",
    "resource/ui/server.js",
    "resource/server/players.lua",
    "resource/server/bans.lua",
    "resource/server/logs.lua",
    "resource/server/server.lua",
    "resource/server/secure/*.lua"
}

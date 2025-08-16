fx_version 'cerulean'
game 'gta5'

author 'Emergent Garage System'
description 'Modern FiveM Garage System with Samsung One UI 7 Design'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/server.lua'
}

ui_page 'web/build/index.html'

files {
    'web/build/index.html',
    'web/build/**/*'
}

dependencies {
    'oxmysql'
}
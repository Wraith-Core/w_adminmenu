fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'

name 'w_adminmenu'
author 'Wraith Studio'
version '1.0.0'
description 'Open-source RedM Admin Menu built entirely with w_lib interfaces for Wraith Framework RedM'
license 'MIT'
repository 'https://github.com/Wraith-Core/w_adminmenu'

dependencies {
    'w_lib',
    'w_core',
}

shared_scripts {
    '@w_lib/init.lua',
    'shared/contract.lua',
    'config.lua',
}

client_scripts {
    'client/tools.lua',
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}

files {
    'locales/*.json',
}

w_lib {
    'locale',
}

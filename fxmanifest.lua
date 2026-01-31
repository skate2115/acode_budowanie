fx_version 'cerulean'
game 'gta5'

author 'alphaczeq'
description 'System budowania na serwer Zombie Zone'

lua54 'yes'

files {
    'stream/wood_foundament.ytyp',
    'stream/wood_wall.ytyp'
}

data_file 'DLC_ITYP_REQUEST' 'stream/wood_foundament.ytyp'
data_file 'DLC_ITYP_REQUEST' 'stream/wood_wall.ytyp'

shared_scripts {
    'config.lua',
    '@ox_lib/init.lua'
}

client_scripts {
    'client/utils.lua',
    'client/snapping.lua',
    'client/building_fundament.lua',
    'client/building_wall.lua',
    'client/main.lua'
}

server_scripts {
    'server/main.lua'
}
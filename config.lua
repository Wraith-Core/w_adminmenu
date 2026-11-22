Config = {}

-- Command to open the admin menu.
Config.Command = 'admin'

-- Default keybind to open the admin menu (players can rebind in RedM settings; set false to disable).
Config.Keybind = 'F10'

-- ACE permission checked alongside w_core's admin/god permissions.
Config.Permission = 'w_adminmenu.open'

-- Noclip speed presets (normal, fast with Shift, slow with Ctrl).
Config.Noclip = {
    speed     = 0.85,
    fastMult  = 3.0,
    slowMult  = 0.25,
}

-- Quick town teleport locations.
Config.Towns = {
    { label = 'Valentine',   coords = vec4(-275.34, 804.68, 119.38, 280.0) },
    { label = 'Rhodes',      coords = vec4(1225.56, -1305.45, 76.90, 180.0) },
    { label = 'Saint Denis', coords = vec4(2511.24, -1309.52, 48.95, 90.0) },
    { label = 'Strawberry',  coords = vec4(-1764.61, -384.62, 157.74, 270.0) },
    { label = 'Blackwater',  coords = vec4(-813.18, -1324.29, 43.68, 90.0) },
    { label = 'Armadillo',   coords = vec4(-3685.15, -2622.74, -13.43, 0.0) },
    { label = 'Tumbleweed',  coords = vec4(-5512.14, -2950.85, -1.75, 20.0) },
    { label = 'Annesburg',   coords = vec4(2931.71, 1288.62, 44.65, 250.0) },
    { label = 'Van Horn',    coords = vec4(2984.90, 571.65, 44.62, 180.0) },
}

-- Supported RDR2 weather presets (used with w_weathersync).
Config.Weathers = {
    'SUNNY',
    'HIGHPRESSURE',
    'CLOUDS',
    'OVERCAST',
    'MISTY',
    'FOG',
    'DRIZZLE',
    'RAIN',
    'THUNDERSTORM',
    'SNOWLIGHT',
    'SNOW',
    'BLIZZARD',
    'SANDSTORM',
}

-- Quick horse & wagon spawn presets.
Config.SpawnPresets = {
    { label = 'White Arabian Horse',      model = 'A_C_Horse_Arabian_White',     kind = 'ped' },
    { label = 'Black Arabian Horse',      model = 'A_C_Horse_Arabian_Black',     kind = 'ped' },
    { label = 'Missouri Fox Trotter',     model = 'A_C_Horse_MissouriFoxTrotter_SilverDapplePinto', kind = 'ped' },
    { label = 'Turkoman Gold',            model = 'A_C_Horse_Turkoman_Gold',     kind = 'ped' },
    { label = 'Stagecoach (Coach 4)',     model = 'coach4',                      kind = 'vehicle' },
    { label = 'Buggy',                    model = 'buggy01',                     kind = 'vehicle' },
    { label = 'Supply Wagon',             model = 'wagon02x',                    kind = 'vehicle' },
}

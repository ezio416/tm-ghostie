namespace Sounds {
    const string CARSPORT_PATH = "GameData/Vehicles/Cars/CarSport/Audio";
    const string[] SOUND_PATHS = {
        "GameData/Stadium/Media/Audio/MicWind.Sound.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/BodyVibrations.Sound.Gbx",  // quiet but audible clicks
        "GameData/Vehicles/Cars/CarDesert/Audio/EngineDesert.SoundEngine.Gbx",
        "GameData/Vehicles/Cars/CarRally/Audio/EngineRally.SoundEngine.Gbx",
        "GameData/Vehicles/Cars/CarSnow/Audio/EngineSnow.SoundEngine.Gbx",
        "GameData/Vehicles/Cars/CarSport/Audio/EngineSport.SoundEngine.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/HornContinuous.Sound.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/Sparkles.SoundMulti.Gbx",  // scraping
        "GameData/Vehicles/Cars/CommonMedia/Audio/SpecialBoost_Loop.Sound.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/SpecialBoost_Loop_2.Sound.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/SpecialBoost_Start.Sound.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/SpecialBoost_Start_2.Sound.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/Turbo.Sound.Gbx",
        "GameData/Vehicles/Cars/CommonMedia/Audio/WheelSurface.SoundSurface.Gbx",
        "GameData/Vehicles/Media/Audio/Sound/CommonCarWheel2.SoundSurface.Gbx"  // water
    };

    Sound@[] sounds;
    Sound@   temporaryEngineSound;

    class Sound {
        string      name;
        CPlugSound@ sound;  // for some reason these are safe to hold on to

        private float _defaultVolume = 0.0f;
        float get_defaultVolume() {
            return _defaultVolume;
        }

        float volume {
            get {
                return sound !is null ? sound.VolumedB : 0.0f;
            }

            set {
                if (true
                    and sound !is null
                    and sound.VolumedB != value
                ) {
                    sound.VolumedB = value;

                    LogDebug("setting volume of " + name + " to " + value, "Sounds::Sound::set_volume");
                }
            }
        }

        Sound(CPlugSound@ sound, const string&in name) {
            @this.sound = sound;
            this.name = name;

            _defaultVolume = volume;
        }

        ~Sound() {
            if (volume != _defaultVolume) {
                Restore();
            }
        }

        void Mute() {
            volume = -100.0f;
        }

        void Restore() {
            if (volume != _defaultVolume) {
                volume = _defaultVolume;
            }
        }
    }

    bool Init() {
        const string funcName = "Sounds::Init";

        string name;
        CSystemFidFile@ File;
        CPlugSound@ PlugSound;

        for (uint i = 0; i < SOUND_PATHS.Length; i++) {
            name = Path::GetFileName(SOUND_PATHS[i]).Split(".")[0];

            @File = Fids::GetGame(SOUND_PATHS[i]);
            if (File is null) {
                LogError("sound not found: " + name, funcName);
                return false;
            }

            @PlugSound = cast<CPlugSound>(Fids::Preload(File));
            if (PlugSound is null) {
                LogError("sound failed to load: " + name, funcName);
                return false;
            }

            sounds.InsertLast(Sound(PlugSound, name));

            LogDebug("loaded sound: " + name, funcName);
        }

        LogDebug("done", funcName);
        return true;
    }

    void Mute() {
        LogDebug("", "Sounds::MuteAll");

        for (uint i = sounds.Length; i --> 0;) {
            sounds[i].Mute();
        }

        if (temporaryEngineSound !is null) {
            temporaryEngineSound.Mute();
        }
    }

    void Restore() {
        LogDebug("", "Sounds::RestoreAll");

        for (uint i = sounds.Length; i --> 0;) {
            sounds[i].Restore();
        }

        if (temporaryEngineSound !is null) {
            temporaryEngineSound.Restore();
        }
    }

    void SetVolumes(const float volume) {
        LogTrace(tostring(volume), "Sounds::SetVolumes");

        for (uint i = sounds.Length; i --> 0;) {
            sounds[i].volume = sounds[i].defaultVolume + volume;
        }

        if (temporaryEngineSound !is null) {
            temporaryEngineSound.volume = temporaryEngineSound.defaultVolume + volume;
        }
    }

    void Soften() {
        SetVolumes(S_SofterVolume);
    }
}

-- Route the Amlogic fallback stereo sink to the HDMI PCM.
-- hw:0,1 is the PCM verified to produce HDMI audio on VIM5.
table.insert(alsa_monitor.rules, {
  matches = {
    {
      { "node.name", "matches", "alsa_output.platform-auge_sound.stereo-fallback" },
    },
  },
  apply_properties = {
    ["api.alsa.path"] = "hw:0,1",
    ["api.alsa.pcm.device"] = "1",
    ["alsa.device"] = "1",
    ["node.description"] = "HDMI Audio Stereo",
    ["node.nick"] = "HDMI",
    ["priority.driver"] = 2000,
    ["priority.session"] = 2000,
  },
})

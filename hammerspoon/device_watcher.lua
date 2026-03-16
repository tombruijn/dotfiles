local alert = require("hs.alert")
local audiodevice = require("hs.audiodevice")
local usb = require("hs.usb")
local caffeinate = require("hs.caffeinate")
local Keyboards = require("keyboards")
local watcher = caffeinate.watcher
local preferredMicrophone = "Elgato Wave:3"

local function ensureCorrectMicrophone()
  local defaultInputDevice = audiodevice.defaultInputDevice()
  if defaultInputDevice:name() == preferredMicrophone then
    return
  end

  local mic = audiodevice.findInputByName(preferredMicrophone)
  if mic then
    mic:setDefaultInputDevice()
    alert.show("Switched to microphone: " .. preferredMicrophone)
  end
end

local function registerAudioListener()
  hs.audiodevice.watcher.setCallback(function(event)
    -- When the a new audio device connects, ensure the preferred microphone
    -- is the default microphone, and connecting AirPods doesn't 'steal' the
    -- default microphone setting.
    if not (event == "dIn ") then
      return
    end

    hs.timer.doAfter(0.5, function()
      ensureCorrectMicrophone()
    end)
  end)
  hs.audiodevice.watcher.start()
end

ensureCorrectMicrophone()
registerAudioListener()

local usbWatcher = usb.watcher.new(function(event)
  if event.eventType == "added" and event.productName == preferredMicrophone then
    -- When the preferred microphone connects, make it the default microphone
    hs.timer.doAfter(0.5, function()
      ensureCorrectMicrophone()
    end)
  end

  if Keyboards.isErgodoxKeyboard(event.productName) then
    if event.eventType == "added" then
      Keyboards.enableErgodoxKeyboard()
      hs.timer.doAfter(0.5, function()
        Keyboards.connectKeymapp()
      end)
    elseif event.eventType == "removed" then
      Keyboards.enableDefaultKeyboard()
    end
  elseif Keyboards.isVoyagerKeyboard(event.productName) then
    if event.eventType == "added" then
      Keyboards.enableVoyagerKeyboard()
      hs.timer.doAfter(0.5, function()
        Keyboards.connectKeymapp()
      end)
    elseif event.eventType == "removed" then
      Keyboards.enableDefaultKeyboard()
    end
  end
end)
usbWatcher:start()

local caffeinateWatcher = caffeinate.watcher.new(function(event)
  print("caffinate watcher event: " .. event)
  if event == watcher.screensDidWake or event == watcher.screensDidUnlock then
    Keyboards.enableConnectedKeyboard()
    Keyboards.connectKeymapp()
  end
end)
caffeinateWatcher:start()

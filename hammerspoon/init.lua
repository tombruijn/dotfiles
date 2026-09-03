local application = require("hs.application")
local hotkey = require("hs.hotkey")
local alert = require("hs.alert")

local keys = require("keys")
require("triggers")
require("window_management")
require("auto_muter")
require("application_watcher")
require("device_watcher")
local Keyboards = require("keyboards")

function printTable(t, indent)
  indent = indent or 0
  local prefix = string.rep("  ", indent)
  for k, v in pairs(t) do
    if type(v) == "table" then
      print(prefix .. tostring(k) .. " = {")
      printTable(v, indent + 1)
      print(prefix .. "}")
    else
      print(prefix .. tostring(k) .. " = " .. tostring(v))
    end
  end
end

keys.deactivateKeys()
keys.activateKeys()

hs.loadSpoon("URLDispatcher")
spoon.URLDispatcher:start()

alert.show("Hammerspoon loaded!")
Keyboards.enableConnectedKeyboard()

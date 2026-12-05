--[[

 HammerSpoon Configuration File
 ------------------------------

 Set up the following key operations.

 ctrl+h: Left
 ctrl+j: Down
 ctrl+k: Up
 ctrl+l: Right
 ctrl+alt+u/i/o/j/l/m/,/.: Move mouse pointer
 ctrl+alt+shift+u/i/o/j/l/m/,/.: Move mouse pointer faster
 ctrl+alt+k: Left click
 ctrl+alt+;: Right click
 left-command: Change input source to English
 right-command: Change input source to Japanese

]]
local function keyCode(key, modifiers)
   modifiers = modifiers or {}
   return function()
      hs.eventtap.event.newKeyEvent(modifiers, string.lower(key), true):post()
      hs.timer.usleep(1000)
      hs.eventtap.event.newKeyEvent(modifiers, string.lower(key), false):post()      
   end
end

local function remapKey(modifiers, key, keyCode)
   hs.hotkey.bind(modifiers, key, keyCode, nil, keyCode)
end

local function enableAllHotkeys()
   for k, v in pairs(hs.hotkey.getHotkeys()) do
      v['_hk']:enable()
   end
end

remapKey({'ctrl'}, 'h', keyCode('left'))
remapKey({'ctrl'}, 'j', keyCode('down'))
remapKey({'ctrl'}, 'k', keyCode('up'))
remapKey({'ctrl'}, 'l', keyCode('right'))
remapKey({'ctrl', 'shift'}, 'h', keyCode('left', {'shift'}))
remapKey({'ctrl', 'shift'}, 'j', keyCode('down', {'shift'}))
remapKey({'ctrl', 'shift'}, 'k', keyCode('up', {'shift'}))
remapKey({'ctrl', 'shift'}, 'l', keyCode('right', {'shift'}))
remapKey({'ctrl', 'cmd'}, 'h', keyCode('left', {'cmd'}))
remapKey({'ctrl', 'cmd'}, 'j', keyCode('down', {'cmd'}))
remapKey({'ctrl', 'cmd'}, 'k', keyCode('up', {'cmd'}))
remapKey({'ctrl', 'cmd'}, 'l', keyCode('right', {'cmd'}))
remapKey({'ctrl', 'shift', 'cmd'}, 'h', keyCode('left', {'shift', 'cmd'}))
remapKey({'ctrl', 'shift', 'cmd'}, 'j', keyCode('down', {'shift', 'cmd'}))
remapKey({'ctrl', 'shift', 'cmd'}, 'k', keyCode('up', {'shift', 'cmd'}))
remapKey({'ctrl', 'shift', 'cmd'}, 'l', keyCode('right', {'shift', 'cmd'}))


-- Mouse controls (Ctrl + Option; add Shift for faster movement).
local mouseModifiers = {'ctrl', 'alt'}
local fastMouseModifiers = {'ctrl', 'alt', 'shift'}

local function moveMouse(dx, dy, distance)
   return function()
      local position = hs.mouse.absolutePosition()
      local scale = (dx ~= 0 and dy ~= 0) and distance / math.sqrt(2) or distance
      hs.mouse.absolutePosition({x = position.x + dx * scale, y = position.y + dy * scale})
   end
end

local directions = {
   ['u'] = {-1, -1}, ['i'] = {0, -1}, ['o'] = {1, -1},
   ['j'] = {-1,  0},                   ['l'] = {1,  0},
   ['m'] = {-1,  1}, [','] = {0,  1}, ['.'] = {1,  1},
}

for key, direction in pairs(directions) do
   remapKey(mouseModifiers, key, moveMouse(direction[1], direction[2], 10))
   remapKey(fastMouseModifiers, key, moveMouse(direction[1], direction[2], 40))
end

hs.hotkey.bind(mouseModifiers, 'k', function()
   hs.eventtap.leftClick(hs.mouse.absolutePosition())
end)

hs.hotkey.bind(mouseModifiers, ';', function()
   hs.eventtap.rightClick(hs.mouse.absolutePosition())
end)

local prevKeyCode
local escape = 0x35
local leftCommand = 0x37
local rightCommand = 0x36
local eisuu = 0x66
local kana = 0x68

local function keyStroke(modifiers, character)
    hs.eventtap.keyStroke(modifiers, character)
end

local function handleEvent(e)
    local keyCode = e:getKeyCode()
    local isCmdKeyUp = not(e:getFlags()['cmd']) and e:getType() == hs.eventtap.event.types.flagsChanged
    if isCmdKeyUp and prevKeyCode == leftCommand then
        keyStroke({}, eisuu)
    elseif isCmdKeyUp and prevKeyCode == rightCommand then
        keyStroke({}, kana)
    end
    prevKeyCode = keyCode
end

eventtap = hs.eventtap.new({hs.eventtap.event.types.flagsChanged, hs.eventtap.event.types.keyDown, hs.eventtap.event.types.keyUp}, handleEvent)
eventtap:start()

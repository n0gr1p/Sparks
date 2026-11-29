local Runner = dofile('powder_runner.lua')
local function u32(n)
    return string.char(n % 256, math.floor(n / 256) % 256,
        math.floor(n / 65536) % 256, math.floor(n / 16777216) % 256)
end
local function check(allowance, expected, room, requested)
    local responses = {}
    local runner = Runner.new({
        windower = {}, packets = {}, log = function() end,
        clock = function() return 1 end,
    })
    runner.active = true
    runner.phase = 'waiting_menu'
    runner.target = {id=1, index=2, expected_menu=598}
    runner.packets.parse = function()
        return {NPC=1, ['NPC Index']=2, ['Menu ID']=598,
            ['Menu Parameters']=string.rep('\0', 8)..u32(99999)..u32(0)}
    end
    runner._stock = function() return 0, room or 5643 end
    runner._respond = function(_, option) responses[#responses+1] = option end
    runner._release = function() end
    runner.requested = requested
    assert(runner:on_incoming(0x034, '', false, false))
    assert(runner.phase == 'waiting_item_menu' and responses[1] == 10)
    local data = allowance and string.rep('\0',16)..u32(allowance) or string.rep('\0',8)
    assert(runner:on_incoming(0x05C, data, false, false))
    if expected then
        assert(runner.active and runner.batch == expected)
        assert(runner.phase == 'waiting_quantity_menu' and responses[2] == 387)
    else
        assert(not runner.active and #responses == 1)
    end
end
check(100000, 5643)
check(100000, 9999, 10000)
check(100000, 500, 5643, 500)
check(50000, 5000)
check(450, 45)
check(0, nil)
check(nil, nil)
check(100001, nil)
check(100000, 20, 20)
check(100000, 7, 5643, 7)
print('Powder weekly allowance regression checks passed')

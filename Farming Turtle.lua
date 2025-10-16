-- wYp9Xkdq

local bucket = "minecraft:bucket"
local lava_bucket = "minecraft:lava_bucket"
local lever = "minecraft:lever"
local CROP_TAG = "mysticalagriculture:crops"
local CROP_MATURE_AGE = 7

local number_of_lines_param = "lines"
local number_of_columns_param = "columns"
local start_seed_slot = 1

local number_of_lines = 9
local number_of_columns = 9

local useful_items_dict = {
    [bucket] = true,
    [lava_bucket] = true
}

local farmed_seed = nil
local farmed_crop = nil

i = 0
while arg[i] ~= nil do
    if arg[i] == number_of_lines_param then
        number_of_lines = tonumber(arg[i + 1])
    elseif arg[i] == number_of_columns_param then
        number_of_columns = tonumber(arg[i + 1])
    end
    i = i + 1
end

local min_number_of_seeds = number_of_lines * number_of_columns

print("Running main with", number_of_lines, "lines and", number_of_columns, "columns")

function nForward(n)
    if n >= 1 then
        for i = 1, n do
            if not turtle.forward() then
                return false
            end
        end
    end

    return true
end

function goNextLine(line)
    if math.fmod(line, 2) == 0 then
        turtle.turnRight()
        nForward(1)
        turtle.turnRight()
    else
        turtle.turnLeft()
        nForward(1)
        turtle.turnLeft()
    end
end

function checkGrowth()
    isBlock, details = turtle.inspectDown()
    if isBlock and details.tags[CROP_TAG] and details.state.age == CROP_MATURE_AGE then
        return true
    end
    return false
end

function suckAllItems()
    while turtle.suckDown() do
    end
end

function selectByName(name)
    for i = 1, 16 do
        detail = turtle.getItemDetail(i)
        if detail ~= nil and detail.name == name then
            turtle.select(i)
            return true
        end
    end
    return false
end

function resetPosition(lines, columns)
    if math.fmod(lines, 2) == 0 then
        columns = number_of_columns - columns + 1
    else
        turtle.turnRight()
        turtle.turnRight()
    end

    if not nForward(columns - 1) then
        return false
    end

    turtle.turnLeft()
    if not nForward(lines - 1) then
        return false
    end
    turtle.turnRight()

    return true
end

function refuel()
    if turtle.getFuelLevel() < 1000 then
        print("Fuel level too low, refueling")
        turtle.turnLeft()
        if selectByName(bucket) then
            turtle.drop()
        end
        turtle.turnRight()
        while not selectByName(lava_bucket) do
        end
        turtle.refuel()
    end
end

function getNumberOfItems(name)
    count = 0
    for i = 1, 16 do
        detail = turtle.getItemDetail(i)
        if detail ~= nil and detail.name == name then
            count = count + turtle.getItemCount(i)
        end
    end
    return count
end

function dropItem(name, minCount)
    while selectByName(name) and getNumberOfItems(name) > minCount do
        turtle.drop(math.min(getNumberOfItems(name) - minCount, 64))
    end
end

function throwTrash()
    trash = {}
    count = 0
    for i = 1, 16 do
        detail = turtle.getItemDetail(i)
        if detail ~= nil and useful_items_dict[detail.name] == nil then
            trash[count] = detail.name
            count = count + 1
        end
    end

    for i = 0, count - 1 do
        selectByName(trash[i])
        turtle.drop()
    end
end

function emptyInventory()
    turtle.back()
    turtle.turnLeft()
    dropItem(farmed_seed, min_number_of_seeds)
    throwTrash()
    turtle.turnRight()
    turtle.forward()
end

function waitForSignal()
    while true do
        isBlock, details = turtle.inspect()
        if not isBlock or details.name ~= lever or details.state.powered then
            break
        end
    end
end

function stackUp()
    items = {}
    for i = 1, 16 do
        details = turtle.getItemDetail(i)
        if details ~= nil then
            pos = items[details.name]
            if pos == nil then
                items[details.name] = i
            else
                turtle.select(i)
                turtle.transferTo(pos)
                if turtle.getItemSpace(pos) == 0 then
                    items[details.name] = i
                end
            end
        end
    end
end

function endCycle()
    print("Fuel Level: ", turtle.getFuelLevel())
    waitForSignal()
    refuel()
    emptyInventory()
    stackUp()
    return true
end

function harvest()
    turtle.turnRight()
    turtle.turnRight()
    for line = 1, number_of_lines do
        for column = 1, number_of_columns do
            if not turtle.inspectDown() and not selectByName(farmed_seed) then
                return resetPosition(line, column)
            end
            if checkGrowth() then
                turtle.digDown()
            end
            if selectByName(farmed_seed) then
                -- suckAllItems()
                turtle.placeDown()
            end
            if column == number_of_columns then
                if line == number_of_lines then
                    return resetPosition(line, column)
                else
                    goNextLine(line)
                end
            else
                nForward(1)
            end
        end
    end
    return true
end

function main()
    turtle.select(start_seed_slot)
    if turtle.getItemDetail() == nil then 
        print("You must put a seed in slot [", start_seed_slot, "] to start execution")
        return
    end
    farmed_seed = turtle.getItemDetail().name

    if not selectByName(bucket) and not selectByName(lava_bucket) then
        print("You must put a bucket or a lava bucket in any slot to start execution") 
        return
    end

    useful_items_dict[farmed_seed] = true
    
    print("Farming seed:", farmed_seed)

    turtle.digDown()
    selectByName(farmed_seed)
    turtle.placeDown()
    isBlock, details = turtle.inspectDown()
    farmed_crop = details.name

    print("Farming crop:", farmed_crop)

    refuel()

    while endCycle() and harvest() do
    end

    print("Critical error detected, stopping execution")
end

main()
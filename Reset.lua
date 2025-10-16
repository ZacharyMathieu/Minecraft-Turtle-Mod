-- gnF1ZbjH

local NUMBER_OF_LINES_PARAM = "lines"
local NUMBER_OF_COLUMNS_PARAM = "columns"

local number_of_lines = 9
local number_of_columns = 9

i = 0
while arg[i] ~= nil do
    if arg[i] == NUMBER_OF_LINES_PARAM then
        number_of_lines = tonumber(arg[i + 1])
    elseif arg[i] == NUMBER_OF_COLUMNS_PARAM then
        number_of_columns = tonumber(arg[i + 1])
    end
    i = i + 1
end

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

function resetPosition(lines, columns)
    if math.fmod(lines, 2) ~= 0 then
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

function main()
    if arg[1] == nil then
        print("Missing argument: lines")
        return
    end
    if arg[2] == nil then
        print("Missing argument: lines")
        return
    end

    resetPosition(arg[1], arg[2])
end

main()
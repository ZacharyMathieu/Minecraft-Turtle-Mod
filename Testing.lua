-- k0rqky9s

local number_of_columns_param = "columns"

local number_of_columns = 9

i = 0
while arg[i] ~= nil do
    if arg[i] == number_of_columns_param then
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

function main()
    resetPosition(arg[1], arg[2])
end

main()

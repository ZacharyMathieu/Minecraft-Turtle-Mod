-- h89xt3Wz

local MAX_CRAFT_AMOUNT = 48

function isCraftingSpace(index)
    return (index % 4 ~= 0) and (index / 4 <= 3)
end

function fillNextCraftingSpace(index, startIndex, moveAmount)
    details = turtle.getItemDetail(index)
    if details == nil then
        return true
    end
    remain = details.count - moveAmount

    for i = startIndex, 11 do
        if i ~= index and isCraftingSpace(i) and turtle.getItemSpace(i) > 0 then
            turtle.select(index)
            turtle.transferTo(i, details.count - remain)

            details = turtle.getItemDetail(index)
            if details == nil or details.count == remain then
                return true
            end
        end
    end

    return false
end

function getTotalItemCount()
    total = 0
    for i = 1, 16 do
        details = turtle.getItemDetail(i)
        if details ~= nil then
            total = total + details.count
        end
    end
    return total
end

function craft(count)
    turtle.select(16)
    turtle.craft(count)
    turtle.drop()
end

function checkSpread(count)
    for i = 1, 16 do
        details = turtle.getItemDetail(i)
        if isCraftingSpace(i) then
            if details == nil or details.count < count then
                return false
            end
        else
            if details ~= nil then
                return false
            end
        end
    end
    return true
end

function spreadItems(count)
    while not checkSpread(count) do
        for i = 1, 16 do
            details = turtle.getItemDetail(i)
            if details ~= nil then
                if isCraftingSpace(i) then
                    if details.count > count then
                        fillNextCraftingSpace(i, i + 1, details.count - count)
                    end
                else
                    if not fillNextCraftingSpace(i, 0, details.count, 16) then
                        return
                    end
                end
            end
        end
        sleep()
    end
end

function dropAll()
    for i = 1, 16 do
        turtle.select(i)
        turtle.dropUp()
    end
end

function main()
    while true do
        count = getTotalItemCount()
        if count >= 9 then
            craftAmount = math.floor(count / 9)
            if craftAmount >= MAX_CRAFT_AMOUNT then
                print("Too many items at once, dropping all")
                dropAll()
            else
                print("crafting", craftAmount, "items")

                spreadItems(craftAmount)
                craft(craftAmount)
            end
        else
            sleep()
        end
    end
end

main()
-- jrNdDq7b

function getTargetPastebinCode(target)
    io.open(target)
    io.input(target)
    firstLine = io.read()
    return string.gsub(firstLine, "-- ", "")
end

function update(target, pastebin_code)
    shell.run("delete", target)
    print("pastebin", "get", pastebin_code, target)
    shell.run("pastebin", "get", pastebin_code, target)
end

function main()
    target = arg[1]
    if target == nil then
        print("You must specify a target program to update")
        return
    end

    pastebin_code = getTargetPastebinCode(target)
    if pastebin_code == nil then
        print("The target program did not contain its pastebin code")
        return
    end

    print("Updating script [", target, "] from pastebin [", pastebin_code, "]")
    
    update(target, pastebin_code)
end

main()

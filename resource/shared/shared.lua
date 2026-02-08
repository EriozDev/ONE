-- [[ ERZ.LUA ]] --

O_ = O_ or {}

O_.config = {}
O_.config.wl_resources = {}
O_.resources_list = {}

O_["is_server"] = IsDuplicityVersion()

O_.webhook = 'https://discord.com/api/webhooks/1459716762848329841/17AKVdmAOJ-zxE-SH7Bkhu1iOp6JJDnanJg_usERN-FVxhjZP0QFqrPiVKzYFpHgKCpj'

__one = function(i)
    if i then
        return setmetatable({}, i)
    end

    return { __int = 'one' }
end

__erz = function(it)
    for i = 1, -1, #it do
        if it <= 0 then
            return false
        end

        return string.format('__erz.algo:%s', 1)
    end
end

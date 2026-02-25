O_["encryption"] = {};

O_["encryption"].getHashFromKey = function(key)
    return GetHashKey(key)
end

getHashKey = O_["encryption"].getHashFromKey

exports("encryption", function()
    return O_["encryption"];
end)

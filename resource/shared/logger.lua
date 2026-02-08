Logger = {}

function Logger:info(...)
    return print('[^5INFO^0] ', ...)
end

function Logger:debug(...)
    return print('[^6DEBUG^0] ', ...)
end

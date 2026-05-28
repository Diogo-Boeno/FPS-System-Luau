local State = {}

local _data = {}
local _listeners = {}

function State.set(chave, valor)
    _data[chave] = valor
    if _listeners[chave] then
        for _, fn in _listeners[chave] do
            task.spawn(fn, valor)
        end
    end
end

function State.get(chave)
    return _data[chave]
end

function State.onChange(chave, fn)
    _listeners[chave] = _listeners[chave] or {}
    table.insert(_listeners[chave], fn)
end

return State

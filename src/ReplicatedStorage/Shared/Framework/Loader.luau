local Loader = {}

local modules = {}

function Loader.register(module)
    table.insert(modules, module)
end

function Loader.start()
    -- Primeiro passa: inicializa todos
    for _, mod in modules do
        if mod.init then
            mod:init()
        end
    end

    -- Segundo passa: começa todos
    -- (garante que ninguém chama outro módulo antes dele existir)
    for _, mod in modules do
        if mod.start then
            task.spawn(function()
                mod:start()
            end)
        end
    end
end

return Loader

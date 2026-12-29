local Native = require("Augment.Native")
local Mixin = require("Augment.Mixin")
local Logger = require("shared.Logger")

local NativeFields = {}
local fieldsByStruct = {}
local warned = {}

local function warnOnce(key, message)
    if not warned[key] then
        warned[key] = true
        Logger.log(message)
    end
end

function NativeFields.self(ctx)
    if type(ctx) == "table" then
        for _, value in pairs(ctx) do
            if type(value) == "table" and value.self ~= nil then
                return value.self
            end
        end
    end
    warnOnce("hook:self", "Native hook did not expose its self pointer")
    return nil
end

function NativeFields.offset(structName, fieldName)
    if fieldsByStruct[structName] == nil then
        local ok, fields = pcall(Native.fields, structName)
        if not ok or type(fields) ~= "table" then
            warnOnce(structName, "Native fields unavailable for " .. structName .. ": " .. tostring(fields))
            return nil
        end
        local indexed = {}
        for _, field in ipairs(fields) do
            indexed[field.name] = field
        end
        fieldsByStruct[structName] = indexed
    end
    local field = fieldsByStruct[structName][fieldName]
    if not field or type(field.offset) ~= "number" then
        warnOnce(structName .. "." .. fieldName, "Native field unavailable: " .. structName .. "." .. fieldName)
        return nil
    end
    return field.offset, field.kind
end

function NativeFields.read(ptr, structName, fieldName, baseOffset)
    if not ptr then
        return nil
    end
    local offset, kind = NativeFields.offset(structName, fieldName)
    if offset == nil then
        return nil
    end
    local ok, value = pcall(Mixin.read, ptr, (baseOffset or 0) + offset, kind)
    if not ok or value == nil then
        warnOnce(structName .. "." .. fieldName .. ":read",
            "Could not read native field " .. structName .. "." .. fieldName .. ": " .. tostring(value))
        return nil
    end
    return value
end

return NativeFields

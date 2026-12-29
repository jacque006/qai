-- QAI hook (skeleton) on the function that gives an AI player its jobs for a new base.
-- It logs which players have a QAI style. It changes nothing yet: LOUD's own function runs
-- as before for every player.

local QAI_original_AddGlobalBaseTemplate = AddGlobalBaseTemplate

if QAI_original_AddGlobalBaseTemplate then
    LOG('QAI: hook loaded; base AddGlobalBaseTemplate found, passing through unchanged')
else
    LOG('QAI: hook loaded; base AddGlobalBaseTemplate NOT found at hook time (load-order problem)')
end

-- The style that was picked in the lobby, such as 'zerg rush', or nil for stock LOUD. The lobby
-- makes the AI's name part of the player's nickname: 'Somebody (AI: LOUD QAI zerg rush)'.
local function QAI_StyleOf(aiBrain)
    local _, _, style = string.find(aiBrain.Nickname or '', 'AI: LOUD QAI ([^)]+)')
    return style
end

function AddGlobalBaseTemplate(aiBrain, locationType, baseBuilderName)
    -- Every player has one main base, so this logs one line per player.
    if locationType == 'MAIN' then
        local army = 'QAI: army ' .. tostring(aiBrain.ArmyIndex)
        local style = QAI_StyleOf(aiBrain)
        if style then
            LOG(army .. " plays style '" .. style .. "' (styles change nothing yet)")
        else
            LOG(army .. ' is stock LOUD')
        end
    end

    if QAI_original_AddGlobalBaseTemplate then
        return QAI_original_AddGlobalBaseTemplate(aiBrain, locationType, baseBuilderName)
    end
end

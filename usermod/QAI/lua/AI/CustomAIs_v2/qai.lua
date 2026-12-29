-- The AIs that QAI adds to the lobby's list, one per style.
--
-- key:  has to be 'loud', because LOUD checks for that key.
-- name: has to start with 'AI: LOUD QAI ' and have at most 24 characters. LOUD only starts an AI
--       with 'AI: LOUD' in its name, the hook reads the rest as the style, and the lobby cuts
--       off longer names.

AI = {
    AIList = {
        { key = 'loud', name = 'AI: LOUD QAI zerg rush' },
        { key = 'loud', name = 'AI: LOUD QAI turtle' },
    },
}

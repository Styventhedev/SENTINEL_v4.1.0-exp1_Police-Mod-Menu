-- SENTINEL Adapter Template
-- À compléter uniquement avec les fonctions décrites par la documentation du runtime cible.
-- Ne pas charger ce fichier tel quel : les fonctions ci-dessous sont volontairement non implémentées.

SENTINEL_HOST = {
    id = "REPLACE_WITH_RUNTIME_ID",
    version = "REPLACE_WITH_RUNTIME_VERSION",
    capabilities = {
        networkSessions = false, -- true seulement si confirmé officiellement pour ce runtime/serveur
    },

    native = function(name)
        -- Retourner la fonction native correspondant à `name`, sinon nil.
        return nil
    end,

    print = function(message)
        -- Appeler ici la fonction de log/notification documentée.
    end,

    deleteEntity = function(entity)
        -- Appeler ici la fonction documentée de suppression d'entité.
        return false
    end,

    -- now = function() return ... end,
    -- registerFrame = function(callback) ... end,
    -- registerShutdown = function(callback) ... end,
}

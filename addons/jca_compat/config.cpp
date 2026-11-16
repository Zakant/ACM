#include "script_component.hpp"

class CfgPatches {
    class ADDON {
        name = COMPONENT_NAME;
        units[] = {};
        weapons[] = {};
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {"ace_common", "Facewear_F_JCA_IE"};
        skipWhenMissingDependencies = 1;
        author = "Zakant";
        authors[] = {"Zakant"};
        url = ECSTRING(main,URL);
        VERSION_CONFIG;
    };
};

#include "CfgGlasses.hpp"

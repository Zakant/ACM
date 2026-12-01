#include "script_component.hpp"

class CfgPatches
{
    class ACM_zeus_medical_monitor
    {
        name = COMPONENT_NAME;
        author = AUTHOR;
        requiredVersion = REQUIRED_VERSION;
        requiredAddons[] = {
            "cba_main",
            "ace_main",
            "ace_zeus",
            "A3_Modules_F",
            "ace_medical_engine",
            "ACM_main",
            "ACM_core",
            "ACM_airway",
            "ACM_breathing",
            "ACM_circulation",
            "ACM_damage",
            "ACM_cbrn"};
        units[] = {QGVAR(module)};
        weapons[] = {};
    };
};

class CfgFactionClasses
{
    class NO_CATEGORY;
    class GVAR(Category) : NO_CATEGORY
    {
        displayName = "ACM Medical Monitor";
    };
};

#include "CfgVehicles.hpp"
#include "CfgEventHandlers.hpp"

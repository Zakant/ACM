class CfgVehicles {
    class Module_F;

    class GVAR(moduleBase): Module_F {
        curatorCanAttach = 1;
        category = QGVAR(Modules);
        displayName = "Module";
        icon = QACEPATHTOF(zeus,ui\Icon_Module_Zeus_Heal_ca.paa);
        functionPriority = 1;
        isGlobal = 1;
        isTriggerActivated = 0;
        scope = 1;
        scopeCurator = 0;
    };

    class GVAR(unCardiacArrest): GVAR(moduleBase) {
        displayName = CSTRING(Module_UnCardiacArrest);
        function = QFUNC(unCardiacArrest);
        scopeCurator = 2;
    };
    class GVAR(forceWakeUp): GVAR(moduleBase) {
        displayName = CSTRING(Module_ForceWakeUp);
        function = QFUNC(forceWakeUp);
        icon = QACEPATHTOF(zeus,ui\Icon_Module_Zeus_Heal_ca.paa);
        scopeCurator = 2;
    };
    class GVAR(setBloodVolume): GVAR(moduleBase) {
        displayName = CSTRING(Module_SetBloodVolume);
        icon = QPATHTOF(ui\Icon_Module_BloodVolume_ca.paa);
        curatorInfoType = QGVAR(RscSetBloodVolume);
        scopeCurator = 2;
    };
    class GVAR(inflictCardiacArrest): GVAR(moduleBase) {
        displayName = CSTRING(Module_InflictCardiacArrest);
        icon = QPATHTOF(ui\Icon_Module_CardiacArrest_ca.paa);
        curatorInfoType = QGVAR(RscInflictCardiacArrest);
        scopeCurator = 2;
    };
    class GVAR(inflictChestInjury): GVAR(moduleBase) {
        displayName = CSTRING(Module_InflictChestInjury);
        icon = QPATHTOF(ui\Icon_Module_ChestInjury_ca.paa);
        curatorInfoType = QGVAR(RscInflictChestInjury);
        scopeCurator = 2;
    };
    class GVAR(givePain): GVAR(moduleBase) {
        displayName = CSTRING(Module_GivePain);
        icon = QPATHTOF(ui\Icon_Module_GivePain_ca.paa);
        curatorInfoType = QGVAR(RscGivePain);
        scopeCurator = 2;
    };
    class GVAR(setOxygen): GVAR(moduleBase) {
        displayName = CSTRING(Module_SetOxygen);
        icon = QPATHTOF(ui\Icon_Module_SetOxygen_ca.paa);
        curatorInfoType = QGVAR(RscSetOxygen);
        scopeCurator = 2;
    };
    class GVAR(setBloodType): GVAR(moduleBase) {
        displayName = CSTRING(Module_SetBloodType);
        icon = QPATHTOF(ui\Icon_Module_SetBloodType_ca.paa);
        curatorInfoType = QGVAR(RscSetBloodType);
        scopeCurator = 2;
    };
    class GVAR(togglePlotArmor): GVAR(moduleBase) {
        displayName = CSTRING(Module_PlotArmor);
        function = QFUNC(togglePlotArmor);
        icon = QPATHTOF(ui\Icon_Module_PlotArmor_ca.paa);
        scopeCurator = 2;
    };
    class GVAR(assignFullHealFacility): GVAR(moduleBase) {
        displayName = CSTRING(Module_AssignFullHealFacility);
        function = QFUNC(assignFullHealFacility);
        icon = QPATHTOEF(mission,ui\Icon_Module_FullHealFacility_ca.paa);
        scopeCurator = 2;
    };
    class GVAR(medicalMonitor): GVAR(moduleBase)
    {
        displayName = "Medical Status Monitor";
        isDisposable = 1;
        author = "ACM";
        scopeCurator = 2;
        // Placement is handled by the local curator's CuratorObjectPlaced EH.
        // No globally executed module function is used.
    };
};

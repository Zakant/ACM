class CfgVehicles
{
    class Module_F;
    class GVAR(module): Module_F
    {
        scope = 1;
        scopeCurator = 2;
        displayName = "Medical Status Monitor";
        category = QGVAR(Category);
        curatorCanAttach = 1;
        isDisposable = 1;
        author = "ACM";
        // Placement is handled by the local curator's CuratorObjectPlaced EH.
        // No globally executed module function is used.
    };
};

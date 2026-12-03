class CfgWeapons {
    class ACE_ItemCore;
    class CBA_MiscItem_ItemInfo;

    class ACM_Autoinjector_Phoenix: ACE_ItemCore {
        scope = 2;
        author = AUTHOR;
        picture = QPATHTOF(ui\autoinjector_phoenix_ca.paa);
        model = QPATHTOF(data\epinephrine.p3d);
        displayName = CSTRING(Autoinjector_Phoenix);
        descriptionShort = CSTRING(Autoinjector_Phoenix_Desc);
        ACE_isMedicalItem = 1;
        ACE_arsenal_hide = 1;
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 1;
        };
    };
};

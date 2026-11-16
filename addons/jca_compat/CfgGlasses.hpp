#define COLOUR 8.0

class CfgGlasses {
	class None;

	class JCA_G_AirPurifyingRespirator_03_base_F: None {
        ACE_Overlay = "a3\ui_f_enoch\data\objects\data\optics_apr_ca.paa";
        ACE_OverlayCracked = "";
        ACE_Resistance = 2;
        ACE_Protection = 1;
        ACE_Overlay_Angle = 180;
	};

	class JCA_G_AirPurifyingRespirator_03_black_tinted_F: JCA_G_AirPurifyingRespirator_03_base_F {
		ACE_TintAmount = COLOUR*2;
	};
	class JCA_G_AirPurifyingRespirator_03_olive_tinted_F: JCA_G_AirPurifyingRespirator_03_base_F {
		ACE_TintAmount = COLOUR*2;
	};
	class JCA_G_AirPurifyingRespirator_03_sand_tinted_F: JCA_G_AirPurifyingRespirator_03_base_F {
		ACE_TintAmount = COLOUR*2;
	};


	class JCA_G_AirPurifyingRespirator_04_base_F: None {
        ACE_Overlay = "a3\ui_f_enoch\data\objects\data\optics_apr_ca.paa";
        ACE_OverlayCracked = "";
        ACE_Resistance = 2;
        ACE_Protection = 1;
        ACE_Overlay_Angle = 180;
	};

	class JCA_G_AirPurifyingRespirator_04_black_tinted_F: JCA_G_AirPurifyingRespirator_04_base_F {
		ACE_TintAmount = COLOUR*2;
	};
	class JCA_G_AirPurifyingRespirator_04_olive_tinted_F: JCA_G_AirPurifyingRespirator_04_base_F {
		ACE_TintAmount = COLOUR*2;
	};
	class JCA_G_AirPurifyingRespirator_04_sand_tinted_F: JCA_G_AirPurifyingRespirator_04_base_F {
		ACE_TintAmount = COLOUR*2;
	};
};

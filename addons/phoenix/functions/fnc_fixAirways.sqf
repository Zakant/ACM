#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Fix the airways of a patient, clearing collapse and obstructions.
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_fixAirways;
 *
 * Public: No
 */

params ["_patient"];

#ifdef DEBUG_MODE_FULL
	systemChat "Fixing airways"; 
#endif

_patient setVariable [QEGVAR(airway,AirwayCollapse_State), 0, true];
_patient setVariable [QEGVAR(airway,AirwayObstructionVomit_State), 0, true];
_patient setVariable [QEGVAR(airway,AirwayObstructionBlood_State), 0, true];

// This step is never blocking
false

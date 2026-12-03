#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Incrementally fix CBRN damage of a patient. 
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_fixCBRN;
 *
 * Public: No
 */

params ["_patient"];

#ifdef DEBUG_MODE_FULL
	systemChat "Fixing CBRN"; 
#endif

// TODO: Implement!

false

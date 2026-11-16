#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Update the units fatigue duty factor.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: New glasses classname <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "G_AirPurifyingRespirator_01_base_F"] call ACM_CBRN_fnc_updateDutyFactor;
 *
 * Public: No
 */

params ["_unit", "_glasses"];

// Check if the unit just put on a gasmask
if (_glasses in (GVAR(PPE_List) get "gasmask")) then {
	// Set the duty factor. This operation is idempotent.
	[QGVAR(dutyFactor), GVAR(gasMaskDutyFactor)] call ACEFUNC(advanced_fatigue,addDutyFactor);
} else {
	// Remove the duty factor. This operation is idempotent as well.
	[QGVAR(dutyFactor)] call ACEFUNC(advanced_fatigue,removeDutyFactor);
};

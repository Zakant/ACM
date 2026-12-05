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

#define SKIN_IRRITATION_REDUCTION_PER_TICK 5

#ifdef DEBUG_MODE_FULL
	systemChat "Fixing CBRN"; 
#endif

// The CBRN implementation is kept simpler by design
// CBRN issues are not that common, so we can be more lenient.

// Fix airway spasm
if (_patient getVariable [QEGVAR(cbrn,AirwaySpasm), false]) exitWith {
	_patient setVariable [QEGVAR(cbrn,AirwaySpasm), false, true];
	true
};

// Wash eyes / reset blindness
private _wasBlinded = _patient getVariable [QEGVAR(cbrn,Chemical_Chlorine_Blindness), false] || {
	_patient getVariable [QEGVAR(cbrn,Chemical_Lewisite_Blindness), false]
};

if _wasBlinded exitWith {
	_patient setVariable [QEGVAR(cbrn,Chemical_Chlorine_Blindness), false, true];
	_patient setVariable [QEGVAR(cbrn,Chemical_Lewisite_Blindness), false, true];
	[_patient, false] call EFUNC(cbrn,setBlind);
	[] call EFUNC(cbrn,clearBlindEffect);
	true
};

// Clear skin irriation
private _skinIrritation = +(_patient getVariable [QEGVAR(cbrn,SkinIrritation), [0,0,0,0,0,0]]);
private _skinIndex = _skinIrritation findIf { _x > 0 };

if (_skinIndex isNotEqualTo -1) exitWith {
	private _skinIrritationValue = _skinIrritation select _skinIndex;

	_skinIrritationValue = (_skinIrritationValue - SKIN_IRRITATION_REDUCTION_PER_TICK) max 0;
	
	_skinIrritation set [_skinIndex, _skinIrritationValue];
	_patient setVariable [QGVAR(SkinIrritation), _skinIrritation, true];

	true
};

// Fix lung tissue damage
if (_patient getVariable [QEGVAR(cbrn,LungTissueDamage), 0] isNotEqualTo 0) exitWith {
	_patient setVariable [QEGVAR(cbrn,LungTissueDamage), 0, true];
	true
};

// Fix capillary damage
if (_patient getVariable [QEGVAR(cbrn,CapillaryDamage), 0] isNotEqualTo 0) exitWith {
	_patient setVariable [QEGVAR(cbrn,CapillaryDamage), 0, true];
	true
};

// Fix airway inflammation
if (_patient getVariable [QEGVAR(cbrn,AirwayInflammation), 0] isNotEqualTo 0) exitWith {
	_patient setVariable [QEGVAR(cbrn,AirwayInflammation), 0, true];
	true
};

false

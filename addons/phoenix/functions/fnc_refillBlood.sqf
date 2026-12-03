#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Incrementally restore blood of a patient. 
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_refillBlood;
 *
 * Public: No
 */

params ["_patient"];

#define CHANGE_PER_TICK (1.0/60.0)

#ifdef DEBUG_MODE_FULL
	systemChat "Refill blood"; 
#endif

// Get the current blood state of the patient
private _bloodVolume = _patient getVariable [QEGVAR(circulation,Blood_Volume), 6];
private _plasmaVolume = _patient getVariable [QEGVAR(circulation,Plasma_Volume), 0];
private _salineVolume = _patient getVariable [QEGVAR(circulation,Saline_Volume), 0];

private _bloodVolumeInitial = _bloodVolume;
private _missingVolume = DEFAULT_BLOOD_VOLUME - (_bloodVolume + _plasmaVolume + _salineVolume);

// Restore pure blood if still missing
if (_missingVolume > 0) then {
	_bloodVolume = _bloodVolume + (_missingVolume min CHANGE_PER_TICK);
};

// Convert saline and plasma at the same rate
if (_plasmaVolume > 0) then {
	_bloodVolume = _bloodVolume + (_plasmaVolume min CHANGE_PER_TICK);
	_plasmaVolume = _plasmaVolume - (_plasmaVolume min CHANGE_PER_TICK);
};

if (_salineVolume > 0) then {
	_bloodVolume = _bloodVolume + (_salineVolume min CHANGE_PER_TICK);
	_salineVolume = _salineVolume - (_salineVolume min CHANGE_PER_TICK);
};

// Save the modified blood state back to the patient
_patient setVariable [QEGVAR(circulation,Blood_Volume), 0 max _bloodVolume min DEFAULT_BLOOD_VOLUME, true];
_patient setVariable [QEGVAR(circulation,Plasma_Volume), 0 max _plasmaVolume, true];
_patient setVariable [QEGVAR(circulation,Saline_Volume), 0 max _salineVolume, true];


#ifdef DEBUG_MODE_FULL
	systemChat format["  Blood %1 -> %2", _bloodVolumeInitial, _bloodVolume];
#endif

[_patient] call EFUNC(circulation,updateCirculationState);

// Only continue if less than 100 ml were missing at the start
(DEFAULT_BLOOD_VOLUME - _bloodVolumeInitial) > 0.1

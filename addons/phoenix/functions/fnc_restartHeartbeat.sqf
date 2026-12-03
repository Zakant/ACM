#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Reset the heartbeat of a patient.
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_restartHeartbeat;
 *
 * Public: No
 */

params ["_patient"];

#define TICKS_BEFORE_ATTEMPT 10

#ifdef DEBUG_MODE_FULL
	systemChat "Restart heartbeat"; 
#endif

[_patient] call EFUNC(circulation,updateCirculationState);

// Attempt ROSC
if (IN_CRDC_ARRST(_patient)) exitWith {
	private _ticks = _patient getVariable [QGVAR(restartHeartbeatCounter), 0];
	if (_ticks < TICKS_BEFORE_ATTEMPT) then {
		_patient setVariable [QGVAR(restartHeartbeatCounter), _ticks+1];
	} else {
		[QACEGVAR(medical,CPRSucceeded), [_patient]] call CBA_fnc_localEvent;
	};
	true
};

_patient setVariable [QGVAR(restartHeartbeatCounter), 0];

false

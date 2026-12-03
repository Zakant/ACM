#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Wake up a patient.
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player] call ACM_phoenix_fnc_wakeUp;
 *
 * Public: No
 */

params ["_patient"];

#define TICKS_BEFORE_ATTEMPT 5

private _ticks = _patient getVariable [QGVAR(wakeupCounter), 0];

if (_ticks < TICKS_BEFORE_ATTEMPT) exitWith {
	_patient setVariable [QGVAR(wakeupCounter), _ticks+1];
	true
};
_patient setVariable [QGVAR(wakeupCounter), 0];

_patient setVariable [QEGVAR(core,KnockOut_State), false];
if (!([_patient] call ACEFUNC(medical_status,hasStableVitals)) || [_patient] call EFUNC(core,isForcedUnconscious)) exitWith {};
if (IS_UNCONSCIOUS(_patient)) then {
	[QEGVAR(core,playWakeUpSound), _patient] call CBA_fnc_localEvent;
	[QACEGVAR(medical,WakeUp), _patient] call CBA_fnc_localEvent;
};

false

#include "..\script_component.hpp"
/*
 * Author: Zakant
 * XXX
 *
 * Arguments:
 * 0: Patient <OBJECT>
 * 1: Body Part <STRING>
 * 2: Classname <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "RightArm", "Phoenix"] call ACM_phoenix_fnc_handleDose;
 *
 * Public: No
 */

params ["_patient", "_bodyPart", "_className"];

systemChat "Phoenix dose received";

// Check if no phoenix pfh is running for the unit
if !(_patient getVariable [QGVAR(handle), -1] isEqualTo -1) exitWith { };

// Increase the number of phoenix doses the unit has received
private _dosesNew = (_patient getVariable [QGVAR(doses), 0]) + 1;
_patient setVariable [QGVAR(doses), _dosesNew, true];

// Start the pfh
private _handle = [{
	params ["_args", "_handle"];
	_args params ["_patient", "_initialBodyPart"];

	// First check if we are done (or the patient as died...)
	if (!(alive _patient) || !(IS_UNCONSCIOUS(_patient))) exitWith {
		systemChat "Phoenix has finished it's job";

		[_handle] call CBA_fnc_removePerFrameHandler;
		_patient setVariable [QGVAR(handle), -1];
	};

	// Now treat one area after another...

	// Clot wounds
	if ([_patient, _initialBodyPart] call FUNC(clotWounds)) exitWith { };

	// Refill blood
	if ([_patient] call FUNC(refillBlood)) exitWith { };

	// Fix Chest injuries
	if ([_patient] call FUNC(fixChestInjuries)) exitWith {
		[_patient, true] call EFUNC(breathing,updateLungState);
	};

	// Fix airways (this does not abort!)
	[_patient] call FUNC(fixAirways);

	// Refill SpO2 (This does not abort once a certain threshold is reached)
	if ([_patient] call FUNC(refillOxygen)) exitWith { };

	// Reduce Pain (This does not abort once the pain is below a certain threshold)
	if ([_patient] call FUNC(reducePain)) exitWith { };

	// Un-cardiac arrest
	if ([_patient] call FUNC(restartHeart)) exitWith { };

	// Wake Up
	_patient setVariable [QEGVAR(core,KnockOut_State), false];
	if (!([_patient] call ACEFUNC(medical_status,hasStableVitals)) || [_patient] call EFUNC(core,isForcedUnconscious)) exitWith {};
	if (IS_UNCONSCIOUS(_patient)) then {
        [QEGVAR(core,playWakeUpSound), _patient] call CBA_fnc_localEvent;
        [QACEGVAR(medical,WakeUp), _patient] call CBA_fnc_localEvent;
    };

	// Cleanup will happen on the next iteration, so we can just finish here
}, PHOENIX_TICK_INTERVAL, [_patient, _bodyPart]] call CBA_fnc_addPerFrameHandler;
_patient setVariable [QGVAR(handle), _handle];

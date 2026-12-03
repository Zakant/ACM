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

#ifdef DEBUG_MODE_FULL
	systemChat "Phoenix dose received"; 
#endif

// Check if no phoenix pfh is running for the unit
if (_patient getVariable [QGVAR(handle), -1] isNotEqualTo -1) exitWith { };

// Increase the number of phoenix doses the unit has received
private _dosesNew = (_patient getVariable [QGVAR(doses), 0]) + 1;
_patient setVariable [QGVAR(doses), _dosesNew, true];
_patient setVariable [QGVAR(lastDose), CBA_missionTime, true];

// Start the pfh
private _handle = [{
	params ["_args", "_handle"];
	_args params ["_patient", "_initialBodyPart"];

	// First check if we are done (or the patient as died...)
	if (!(alive _patient) || !(IS_UNCONSCIOUS(_patient))) exitWith {
		#ifdef DEBUG_MODE_FULL
			systemChat "Phoenix dose done"; 
		#endif

		[_handle] call CBA_fnc_removePerFrameHandler;
		_patient setVariable [QGVAR(handle), -1];

		// Reset all internal counters
		_patient setVariable [QGVAR(chestInjuryCounter), 0];
		_patient setVariable [QGVAR(restartHeartbeatCounter), 0];
		_patient setVariable [QGVAR(wakeupCounter), 0];
	};

	// Now treat one area after another...

	// Clot wounds
	if ([_patient, _initialBodyPart] call FUNC(clotWounds)) exitWith { };

	#ifdef DEBUG_MODE_FULL
		systemChat "Wound clotting done"; 
	#endif

	// Refill blood
	if ([_patient] call FUNC(refillBlood)) exitWith { };

	#ifdef DEBUG_MODE_FULL
		systemChat "Blood refill done"; 
	#endif

	// Fix Chest injuries
	if ([_patient] call FUNC(fixChestInjuries)) exitWith {
		[_patient, true] call EFUNC(breathing,updateLungState);
	};

	#ifdef DEBUG_MODE_FULL
		systemChat "Chest injuries fixed"; 
	#endif

	// Fix airways (this does not abort!)
	[_patient] call FUNC(fixAirways);

	#ifdef DEBUG_MODE_FULL
		systemChat "Airways fixed"; 
	#endif

	// Fix any CBRN damage
	if([_patient] call FUNC(fixCBRN)) exitWith { };

	#ifdef DEBUG_MODE_FULL
		systemChat "CBRN damage fixed";
	#endif

	// Refill SpO2 (This does not abort once a certain threshold is reached)
	if ([_patient] call FUNC(refillOxygen)) exitWith { };

	#ifdef DEBUG_MODE_FULL
		systemChat "Oxygen refilled"; 
	#endif

	// Reduce Pain (This does not abort once the pain is below a certain threshold)
	if ([_patient] call FUNC(reducePain)) exitWith { };

	#ifdef DEBUG_MODE_FULL
		systemChat "Pain removed"; 
	#endif

	// Un-cardiac arrest
	if ([_patient] call FUNC(restartHeartbeat)) exitWith { };

	#ifdef DEBUG_MODE_FULL
		systemChat "Sinus restored"; 
	#endif

	// Wake Up
	[_patient] call FUNC(wakeUp);

	// Cleanup will happen on the next iteration, if the patient is back alive, so we can just finish here
}, PHOENIX_TICK_INTERVAL, [_patient, _bodyPart]] call CBA_fnc_addPerFrameHandler;
_patient setVariable [QGVAR(handle), _handle];

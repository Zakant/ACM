#include "..\script_component.hpp"
/*
 * Author: Blue
 * Handle patient going unconscious
 *
 * Arguments:
 * 0: Patient <OBJECT>
 * 1: Unconscious State <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, true] call ACM_airway_fnc_onUnconscious;
 *
 * Public: No
 */

params ["_patient", "_state"];

if (!local _patient) exitWith {};

if !(_state) exitWith {
    if !(IS_UNCONSCIOUS(_patient)) then { // On wakeup
        [_patient] call FUNC(resetVariables);
    }; 
};

// Patient has fallen unconscious
// Start airway handling for this generation
private _gen = _patient getVariable [QGVAR(handleAirwayGeneration), 0];
private _newGen = _gen + 1;
_patient setVariable [QGVAR(handleAirwayGeneration), _newGen];
[_patient, _newGen] call FUNC(handleAirway);

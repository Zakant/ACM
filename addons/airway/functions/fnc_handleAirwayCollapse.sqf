#include "..\script_component.hpp"
/*
 * Author: Blue
 * Handle airway collapse due to loss of reflexes.
 *
 * Arguments:
 * 0: Patient <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player] call ACM_airway_fnc_handleAirwayCollapse;
 *
 * Public: No
 */

params ["_patient"];

if (_patient getVariable [QGVAR(AirwayCollapse_PFH), -1] != -1) exitWith {};

private _PFH = [{
    params ["_args", "_idPFH"];
    _args params ["_patient"];

    [{
        params ["_patient", "_idPFH"];

        if (!IS_UNCONSCIOUS(_patient)) exitWith {
            _patient setVariable [QGVAR(AirwayCollapse_PFH), -1];
            [_idPFH] call CBA_fnc_removePerFrameHandler;
        };

        private _collapseState = _patient getVariable [QGVAR(AirwayCollapse_State), 0];

        if (_patient getVariable [QGVAR(AirwayReflex_State), false]) then {
            _patient setVariable [QGVAR(AirwayReflex_State), false, true];
        };

        private _inRecovery = _patient getVariable [QGVAR(RecoveryPosition_State), false];
        private _headTilt = _patient getVariable [QGVAR(HeadTilt_State), false];
        private _hasAirwayItem = (_patient getVariable [QGVAR(AirwayItem_Oral), ""] isNotEqualTo "") || (_patient getVariable [QGVAR(AirwayItem_Nasal), ""] isNotEqualTo "");

        if (_inRecovery || _headTilt || _hasAirwayItem) exitWith {
            if (random 1 < 0.5) then {
                _patient setVariable [QGVAR(AirwayCollapse_State), (_collapseState - 1) max 0, true];
            };
        };

        if (random 1 < (0.3 * GVAR(airwayCollapseChance))) then {
            _patient setVariable [QGVAR(AirwayCollapse_State), (_collapseState + 1) min 3, true];
        };

    }, [_patient, _idPFH], random 15] call CBA_fnc_waitAndExecute;

}, 30, [_patient]] call CBA_fnc_addPerFrameHandler;

_patient setVariable [QGVAR(AirwayCollapse_PFH), _PFH];

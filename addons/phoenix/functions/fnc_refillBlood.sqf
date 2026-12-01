#include "..\script_component.hpp"
/*
 * Author: Zakant
 * XXX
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

private _currentBloodVolume = GET_BLOOD_VOLUME(_patient);

// 1l over 20 seconds
private _newBloodVolume = (_currentBloodVolume + 1.0/20.0 * PHOENIX_TICK_INTERVAL) min DEFAULT_BLOOD_VOLUME;

_patient setVariable [VAR_BLOOD_VOL, _newBloodVolume, true];

// Only continue if less than 100 ml are missing
(DEFAULT_BLOOD_VOLUME - _currentBloodVolume) > 0.1

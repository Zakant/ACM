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
 * [player] call ACM_phoenix_fnc_restartHeart;
 *
 * Public: No
 */

params ["_patient"];

// Get the current heart rhythm
private _currentRhythm = _patient getVariable [QEGVAR(circulation,Cardiac_RhythmState), ACM_Rhythm_Sinus];

if (_currentRhythm isEqualTo ACM_Rhythm_Sinus) exitWith { false }; // Rhythm is fine, we didn't do anything

_patient setVariable [QEGVAR(circulation,Cardiac_RhythmState), ACM_Rhythm_Sinus];

true // Stop here

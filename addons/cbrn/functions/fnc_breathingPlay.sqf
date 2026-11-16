#include "..\script_component.hpp"
/*
* Author: Zakant
*
* Handle the breathing sound for gasMasks
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Generation ID. Used to distinguish different playback loops <INT>
*
* Return Value:
* NONE
*
* Example:
* [player, 0] call acm_cbrn_fnc_breathingPlay;
*
* Public: No
*
*/
params ["_unit", "_generation"];

if (
    isNull _unit ||
    {_generation != (_unit getVariable [QGVAR(breathingGeneration), -1])} ||
    {!alive _unit} ||
    {!([_unit] call FUNC(isWearingGasMask))}
) exitWith { };


// Check if we are actually breathing and how fast
private _respirationRate = GET_RESPIRATION_RATE(_unit);

private _respiratoryArrest = (_respirationRate < 1 || (GET_HEART_RATE(_unit) < 20));
private _airwayBlocked = (GET_AIRWAYSTATE(_unit)) == 0;
private _is_breathing = !_respiratoryArrest && !_airwayBlocked;

if (_is_breathing) then {
    // Determine breathing sound.
    private _is_heavy_breathing = (
        GET_PAIN_PERCEIVED(_unit) >= 0.4 ||
        {_unit getVariable [QACEGVAR(medical,heartrate), 80] >= 105} ||
        _respirationRate >= 22
    );

    private _sound = if (_is_heavy_breathing) then {
        QPATHTOF(sound\heavyBreath.ogg)
    } else {
        selectRandom [
            QPATHTOF(sound\breath1.ogg),
            QPATHTOF(sound\breath2.ogg)
        ]
    };

    // Play sound.
    playSoundUI [
        _sound,
        GVAR(gasMaskSoundVolume),
        1
    ];
};

// Schedule next iteration.
[
    LINKFUNC(breathingPlay),
    [_unit, _generation],
    4
] call CBA_fnc_waitAndExecute;

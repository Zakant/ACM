#include "..\script_component.hpp"
/*
    Read ACE/ACM values through the definitions in ACM's central header.

    Return: [numericPairs, statePairs]
    numericPair: [label, value, unit, precision, deadBand]
    statePair:   [label, displayValue]
*/
params ["_unit"];

private _bloodPressure = GET_BLOOD_PRESSURE(_unit);
private _diastolic = -1;
private _systolic = -1;
if (_bloodPressure isEqualType [] && {count _bloodPressure >= 2}) then {
    // ACM circulation/fnc_getMAP reads the ACE result as [diastolic, systolic].
    _diastolic = _bloodPressure select 0;
    _systolic = _bloodPressure select 1;
};

private _numericPairs = [
    ["SpO2", GET_OXYGEN(_unit), "%", 0, 0.5],
    ["ACE blood volume", _unit getVariable [VAR_BLOOD_VOL, -1], "L", 2, 0.01],
    ["ACM effective blood volume", GET_EFF_BLOOD_VOLUME(_unit), "L", 2, 0.01],
    ["Heart rate", _unit getVariable [VAR_HEART_RATE, -1], "bpm", 0, 1],
    ["Systolic pressure", _systolic, "mmHg", 0, 1],
    ["Diastolic pressure", _diastolic, "mmHg", 0, 1],
    ["Mean arterial pressure", GET_MAP_PATIENT(_unit), "mmHg", 0, 1],
    ["Respiration rate", GET_RESPIRATION_RATE(_unit), "/min", 0, 1],
    ["End-tidal CO2", [_unit] call EFUNC(breathing,getEtCO2), "mmHg", 0, 1],
    ["Platelet reserve", GET_PLATELET_COUNT(_unit), "ACM scale", 2, 0.02],
    ["Internal bleeding rate", GET_INTERNAL_BLEEDRATE(_unit), "ACM rate", 3, 0.005],
    ["Hemothorax bleeding rate", GET_HEMOTHORAX_BLEEDRATE(_unit), "ACM rate", 3, 0.005],
    ["Capillary-damage bleeding rate", GET_CAPILLARYDAMAGE_BLEEDRATE(_unit), "ACM rate", 3, 0.005],
    ["Airway function", 100 * GET_AIRWAYSTATE(_unit), "%", 0, 1],
    ["Breathing function", 100 * GET_BREATHINGSTATE(_unit), "%", 0, 1],
    ["Airway inflammation", GET_AIRWAY_INFLAMMATION(_unit), "ACM scale", 0, 1],
    ["Lung tissue damage", GET_LUNG_TISSUEDAMAGE(_unit), "ACM scale", 1, 0.5],
    ["Capillary damage", GET_CAPILLARY_DAMAGE(_unit), "ACM scale", 1, 0.5],
    ["Vasoconstriction", GET_VASOCONSTRICTION(_unit), "ACM scale", 2, 0.02],
    ["Hemothorax fluid", _unit getVariable [QEGVAR(breathing,Hemothorax_Fluid), 0], "L", 2, 0.01],
    ["CBRN breathing ability", 100 * GET_EXPOSURE_BREATHINGSTATE(_unit), "%", 0, 1],
    ["CS buildup", _unit getVariable [QGVAR_BUILDUP(CS), 0], "ACM buildup", 1, 0.5],
    ["Chlorine buildup", _unit getVariable [QGVAR_BUILDUP(Chlorine), 0], "ACM buildup", 1, 0.5],
    ["Sarin buildup", _unit getVariable [QGVAR_BUILDUP(Sarin), 0], "ACM buildup", 1, 0.5],
    ["Lewisite buildup", _unit getVariable [QGVAR_BUILDUP(Lewisite), 0], "ACM buildup", 1, 0.5]
];

// Sanitize invalid/non-numeric values without changing genuine zero values.
{
    private _value = _x select 1;
    if !(_value isEqualType 0) then {
        _x set [1, -1];
    };
} forEach _numericPairs;

private _statePairs = [_unit] call FUNC(monitor_collectACM);
[_numericPairs, _statePairs]

#include "..\script_component.hpp"
/*
    Explicit ACM state adapter. All identifiers below are derived from
    addons/main/script_macros.hpp and the ACM component functions.

    Return: state pairs [display label, display value].
*/
params ["_unit"];

private _rhythm = _unit getVariable [QEGVAR(circulation,Cardiac_RhythmState), ACM_Rhythm_Sinus];
private _rhythmText = switch (_rhythm) do {
    case ACM_Rhythm_NA: {"N/A"};
    case ACM_Rhythm_CPR: {"CPR IN PROGRESS"};
    case ACM_Rhythm_Sinus: {"SINUS"};
    case ACM_Rhythm_Asystole: {"ASYSTOLE"};
    case ACM_Rhythm_VF: {"VENTRICULAR FIBRILLATION"};
    case ACM_Rhythm_PVT: {"PULSELESS VT"};
    case ACM_Rhythm_VT: {"VENTRICULAR TACHYCARDIA"};
    case ACM_Rhythm_PEA: {"PEA"};
    default {format ["UNKNOWN (%1)", _rhythm]};
};

private _airwayReflex = _unit getVariable [QEGVAR(airway,AirwayReflex_State), false];
private _isUnconscious = IS_UNCONSCIOUS(_unit);
private _spo2 = GET_OXYGEN(_unit);
private _cyanosis = switch (true) do {
    case (_spo2 <= ACM_CYANOSIS_T_SEVERE): {"SEVERE"};
    case (_spo2 <= ACM_CYANOSIS_T_MODERATE): {"MODERATE"};
    case (_spo2 <= ACM_CYANOSIS_T_SLIGHT): {"SLIGHT"};
    default {"NONE"};
};
private _bloodObstruction = _unit getVariable [QEGVAR(airway,AirwayObstructionBlood_State), 0];
private _vomitObstruction = _unit getVariable [QEGVAR(airway,AirwayObstructionVomit_State), 0];
private _collapse = _unit getVariable [QEGVAR(airway,AirwayCollapse_State), 0];
private _pneumothorax = _unit getVariable [QEGVAR(breathing,Pneumothorax_State), 0];
private _tensionPneumothorax = _unit getVariable [QEGVAR(breathing,TensionPneumothorax_State), false];
private _hemothoraxState = _unit getVariable [QEGVAR(breathing,Hemothorax_State), false];

private _states = [
    ["Patient", ["DECEASED", "ALIVE"] select (alive _unit)],
    ["Consciousness", ["CONSCIOUS", "UNCONSCIOUS"] select (_isUnconscious && alive _unit)],
    ["Cyanosis", _cyanosis],
    ["Cardiac arrest", ["NO", "YES"] select (_unit getVariable [VAR_CRDC_ARRST, false])],
    ["Pulse", ["ABSENT", "PRESENT"] select (HAS_PULSE(_unit))],
    ["Cardiac rhythm", _rhythmText],
    ["Critical vitals", ["NO", "YES"] select (IN_CRITICAL_STATE(_unit))],
    ["Internal bleeding", ["NONE", "PRESENT"] select (IS_I_BLEEDING(_unit))],
    ["Airway reflex", if (!_isUnconscious) then {"NOT APPLICABLE (CONSCIOUS)"} else {["ABSENT", "PRESENT"] select _airwayReflex}],
    ["Blood in airway", if (_bloodObstruction > 0) then {format ["PRESENT (%1)", _bloodObstruction]} else {"NONE"}],
    ["Vomit in airway", if (_vomitObstruction > 0) then {format ["PRESENT (%1)", _vomitObstruction]} else {"NONE"}],
    ["Airway collapse", if (_collapse > 0) then {format ["STAGE %1", _collapse]} else {"NONE"}],
    ["Airway spasm", ["NONE", "PRESENT"] select (HAS_AIRWAY_SPASM(_unit))],
    ["Pneumothorax", if (_pneumothorax > 0) then {format ["GRADE %1", _pneumothorax]} else {"NONE"}],
    ["Tension pneumothorax", ["NONE", "PRESENT"] select _tensionPneumothorax],
    ["Hemothorax", ["NONE", "PRESENT"] select (_hemothoraxState isEqualTo true || {_hemothoraxState isEqualType 0 && {_hemothoraxState > 0}})],
    ["CBRN exposure", ["NO", "YES"] select (IS_EXPOSED(_unit))],
    ["External CBRN exposure", ["NO", "YES"] select (IS_EXPOSED_EXT(_unit))],
    ["CBRN contamination", ["NO", "YES"] select (IS_CONTAMINATED(_unit))],
    ["Blindness", ["NONE", "PRESENT"] select (IS_BLINDED(_unit))],
    ["CS exposure", ["NO", "YES"] select (IS_EXPOSEDTO(_unit,CS))],
    ["Chlorine exposure", ["NO", "YES"] select (IS_EXPOSEDTO(_unit,Chlorine))],
    ["Sarin exposure", ["NO", "YES"] select (IS_EXPOSEDTO(_unit,Sarin))],
    ["Lewisite exposure", ["NO", "YES"] select (IS_EXPOSEDTO(_unit,Lewisite))]
];

_states

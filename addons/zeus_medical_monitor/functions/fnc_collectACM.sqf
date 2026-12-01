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
    ["Patient", if (alive _unit) then {"ALIVE"} else {"DECEASED"}],
    ["Consciousness", if (!alive _unit) then {"DECEASED"} else {if (_isUnconscious) then {"UNCONSCIOUS"} else {"CONSCIOUS"}}],
    ["Cyanosis", _cyanosis],
    ["Cardiac arrest", if (_unit getVariable [VAR_CRDC_ARRST, false]) then {"YES"} else {"NO"}],
    ["Pulse", if (HAS_PULSE(_unit)) then {"PRESENT"} else {"ABSENT"}],
    ["Cardiac rhythm", _rhythmText],
    ["Critical vitals", if (IN_CRITICAL_STATE(_unit)) then {"YES"} else {"NO"}],
    ["Internal bleeding", if (IS_I_BLEEDING(_unit)) then {"PRESENT"} else {"NONE"}],
    ["Airway reflex", if (!_isUnconscious) then {"NOT APPLICABLE (CONSCIOUS)"} else {if (_airwayReflex) then {"PRESENT"} else {"ABSENT"}}],
    ["Blood in airway", if (_bloodObstruction > 0) then {format ["PRESENT (%1)", _bloodObstruction]} else {"NONE"}],
    ["Vomit in airway", if (_vomitObstruction > 0) then {format ["PRESENT (%1)", _vomitObstruction]} else {"NONE"}],
    ["Airway collapse", if (_collapse > 0) then {format ["STAGE %1", _collapse]} else {"NONE"}],
    ["Airway spasm", if (HAS_AIRWAY_SPASM(_unit)) then {"PRESENT"} else {"NONE"}],
    ["Pneumothorax", if (_pneumothorax > 0) then {format ["GRADE %1", _pneumothorax]} else {"NONE"}],
    ["Tension pneumothorax", if (_tensionPneumothorax) then {"PRESENT"} else {"NONE"}],
    ["Hemothorax", if (_hemothoraxState isEqualTo true || {_hemothoraxState isEqualType 0 && {_hemothoraxState > 0}}) then {"PRESENT"} else {"NONE"}],
    ["CBRN exposure", if (IS_EXPOSED(_unit)) then {"YES"} else {"NO"}],
    ["External CBRN exposure", if (IS_EXPOSED_EXT(_unit)) then {"YES"} else {"NO"}],
    ["CBRN contamination", if (IS_CONTAMINATED(_unit)) then {"YES"} else {"NO"}],
    ["Blindness", if (IS_BLINDED(_unit)) then {"PRESENT"} else {"NONE"}],
    ["CS exposure", if (IS_EXPOSEDTO(_unit,CS)) then {"YES"} else {"NO"}],
    ["Chlorine exposure", if (IS_EXPOSEDTO(_unit,Chlorine)) then {"YES"} else {"NO"}],
    ["Sarin exposure", if (IS_EXPOSEDTO(_unit,Sarin)) then {"YES"} else {"NO"}],
    ["Lewisite exposure", if (IS_EXPOSEDTO(_unit,Lewisite)) then {"YES"} else {"NO"}]
];

_states

#include "..\script_component.hpp"
/*
 * Author: Zakant
 * Clots a fixed number of wounds, prioritizing internal wounds.
 *
 * Arguments:
 * 0: Patient <OBJECT>
 * 1: Body Part the drug was injected into <STRING>
 *
 * Return Value:
 * Flag indicating if this Phoenix tick should stop after this treatment <BOOLEAN>
 *
 * Example:
 * [player, "RightArm"] call ACM_phoenix_fnc_clotWounds;
 *
 * Public: No
 */

params ["_patient", "_initialBodyPart"];

#define CLOTTING_CAPACITY 2 // TODO: Tune this!

private _clottingCapacity = CLOTTING_CAPACITY;

#ifdef DEBUG_MODE_FULL
	systemChat "Start wound clotting"; 
#endif

// Get current wound states
private _internalWounds = GET_INTERNAL_WOUNDS(_patient);
private _openWounds = GET_OPEN_WOUNDS(_patient);
private _clottedWounds = GET_CLOTTED_WOUNDS(_patient);

// Create body part priority order, starting with injection location
private _bodyPartOrder = +ALL_BODY_PARTS_PRIORITY;

private _initialPartIndex = _bodyPartOrder findIf {
    (toLower _x) isEqualTo (toLower _initialBodyPart)
};

if (_initialPartIndex > 0) then {
    _bodyPartOrder =
        (_bodyPartOrder select [_initialPartIndex])
        + (_bodyPartOrder select [0, _initialPartIndex]);
};

// Clot internal wounds
{
    private _bodyPart = _x;
    private _internalWoundsOnPart = _internalWounds getOrDefault [_bodyPart, []];

    private _remainingInternalWounds = [];

    {
        _x params ["_woundType", "_woundCount", "_woundBleeding"];

        if (_woundCount > 0 && {_clottingCapacity > 0}) then {

            // Determine amount of wounds to clot
            private _amountClotted = _woundCount min _clottingCapacity;

            private _newWoundCount = _woundCount - _amountClotted;

            // Update remaining clotting capacity
            _clottingCapacity = _clottingCapacity - _amountClotted;

            // Keep remaining wounds
            if (_newWoundCount > 0) then {

                private _newWoundBleeding =
                    (_woundBleeding / _woundCount) * _newWoundCount;

                _remainingInternalWounds pushBack [
                    _woundType,
                    _newWoundCount,
                    _newWoundBleeding
                ];
            };

        } else {
            // Keep untreated wounds
            _remainingInternalWounds pushBack _x;
        };

    } forEach _internalWoundsOnPart;

    _internalWounds set [_bodyPart, _remainingInternalWounds];

} forEach _bodyPartOrder;

// Clot external wounds with remaining capacity
{
    private _bodyPart = _x;

    private _openWoundsOnPart = _openWounds getOrDefault [_bodyPart, []];
    private _clottedWoundsOnPart = _clottedWounds getOrDefault [_bodyPart, []];

    private _remainingOpenWounds = [];

    {
        _x params ["_woundID", "_woundCount", "_woundBleeding", "_woundDamage"];

        if (
            _woundCount > 0 &&
            {_woundBleeding > 0} &&
            {_clottingCapacity > 0}
        ) then {

            // Determine amount of wounds to clot
            private _amountClotted = _woundCount min _clottingCapacity;

            // Find existing clotted wound entry
            private _clottedIndex = _clottedWoundsOnPart findIf {
                (_x select 0) isEqualTo _woundID
            };

            if (_clottedIndex isEqualTo -1) then {

                // Create new clotted wound entry
                _clottedWoundsOnPart pushBack [
                    _woundID,
                    _amountClotted,
                    _woundBleeding,
                    _woundDamage
                ];

            } else {

                // Increment existing clotted wound entry
                private _clottedWound = _clottedWoundsOnPart select _clottedIndex;

                _clottedWound params ["", "_amountOf", "_bleeding", "_damage"];

                _clottedWoundsOnPart set [
                    _clottedIndex,
                    [
                        _woundID,
                        (_amountOf + _amountClotted),
                        _bleeding,
                        _damage
                    ]
                ];
            };

            // Update open wound entry
            private _newWoundCount = _woundCount - _amountClotted;

            private _openWound = +_x;
            _openWound set [1, _newWoundCount];

            _remainingOpenWounds pushBack _openWound;

            // Update remaining clotting capacity
            _clottingCapacity = _clottingCapacity - _amountClotted;

        } else {
            // Keep untreated wounds
            _remainingOpenWounds pushBack _x;
        };

    } forEach _openWoundsOnPart;

    // Update wound maps
    _openWounds set [_bodyPart, _remainingOpenWounds];
    _clottedWounds set [_bodyPart, _clottedWoundsOnPart];

} forEach _bodyPartOrder;

// Update patient state
private _treatmentPerformed = _clottingCapacity < CLOTTING_CAPACITY;

if (_treatmentPerformed) then {

    _patient setVariable [VAR_INTERNAL_WOUNDS, _internalWounds, true];
    _patient setVariable [VAR_OPEN_WOUNDS, _openWounds, true];
    _patient setVariable [VAR_CLOTTED_WOUNDS, _clottedWounds, true];

    // Update medical effects
    [_patient] call ACEFUNC(medical_status,updateWoundBloodLoss);
    [_patient] call ACEFUNC(medical_engine,updateDamageEffects);
};

_treatmentPerformed

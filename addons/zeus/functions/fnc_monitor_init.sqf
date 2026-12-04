#include "..\script_component.hpp"
/*
    Initialize the zeus medical monitor for a unit.
	This sets up event handlers to detect placed modules and assigned curator shifts.
*/

private _registerCurator = {
	params ["_curator", "_assignedPlayer"];

	if (
		isNull _curator ||
		{(_assignedPlayer isNotEqualTo player)}
	) exitWith {};

	// Avoid duplicate event handler registration.
	if (
		(_curator getVariable [QGVAR(monitor_curatorPlacedEH), -1]) >= 0
	) exitWith {};

	private _ehId = _curator addEventHandler [
		"CuratorObjectPlaced",
		{
			params ["_curator", "_placedObject"];

			if (
				isNull _placedObject ||
				{!(_placedObject isKindOf QGVAR(medicalMonitor))}
			) exitWith {};

			// Resolve Zeus module attachment.
			private _linkedObjects =
				(synchronizedObjects _placedObject) +
				(attachedObjects _placedObject);

			private _targets = _linkedObjects select {
				!isNull _x && {_x isKindOf "CAManBase"}
			};

			// Fallback: module physically attached to a unit.
			if (_targets isEqualTo []) then {
				private _attachedTo = attachedTo _placedObject;

				if (
					!isNull _attachedTo &&
					{_attachedTo isKindOf "CAManBase"}
				) then {
					_targets pushBack _attachedTo;
				};
			};

			private _target = _targets param [0, objNull];

			// Remove the disposable module.
			deleteVehicle _placedObject;

			if (isNull _target) exitWith {
				hintSilent "ACM Medical Monitor: No infantry unit linked to module.";
			};

			// Start the monitor on this Zeus client.
			[_target] call FUNC(monitor_start);
		}
	];

	_curator setVariable [
		QGVAR(monitor_curatorPlacedEH),
		_ehId
	];
};

// Register for future ACE Zeus assignments.
[
	"ace_zeus_zeusUnitAssigned",
	_registerCurator
] call CBA_fnc_addEventHandler;

// Handle an already assigned curator.
private _curator = getAssignedCuratorLogic player;

if (!isNull _curator) then {
	[_curator, player] call _registerCurator;
};

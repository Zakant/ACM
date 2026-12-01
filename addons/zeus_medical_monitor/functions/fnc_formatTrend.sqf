#include "..\script_component.hpp"

/*
    Arguments:
    [
        history,
        sampleIndex,
        deadBand,
        unitLabel
    ]

    Returns:
    Structured Text

    History retains the latest 10 seconds,
    sampled once per second.
*/

params [
    "_history",
    "_sampleIndex",
    "_deadBand",
    "_unitLabel"
];

private _mutedColor = "#A0A8B5";
private _trendColor = "#9CDCFE";

if (count _history < 2) exitWith {
    (text "collecting baseline") setAttributes [
        "color", _mutedColor,
        "size", "0.78"
    ];
};

private _oldest = _history select 0;
private _newest = _history select ((count _history) - 1);

private _elapsed = (_newest select 0) - (_oldest select 0);

if (_elapsed < 1) exitWith {
    (text "collecting baseline") setAttributes [
        "color", _mutedColor,
        "size", "0.78"
    ];
};

// Validate sample indices.
if (
    count _oldest <= _sampleIndex ||
    {count _newest <= _sampleIndex}
) exitWith {
    (text "N/A") setAttributes [
        "color", _mutedColor,
        "size", "0.78"
    ];
};

private _oldValue = _oldest select _sampleIndex;
private _newValue = _newest select _sampleIndex;

// Validate values.
if !(
    _oldValue isEqualType 0 &&
    {_newValue isEqualType 0} &&
    {_oldValue >= 0} &&
    {_newValue >= 0}
) exitWith {
    (text "N/A") setAttributes [
        "color", _mutedColor,
        "size", "0.78"
    ];
};

// Calculate trend.
private _delta = _newValue - _oldValue;

private _arrow = "→";

if (_delta > _deadBand) then {
    _arrow = "↑";
};

if (_delta < (0 - _deadBand)) then {
    _arrow = "↓";
};

private _roundedDelta = round (_delta * 100) / 100;

private _sign = if (_roundedDelta > 0) then {
    "+"
} else {
    ""
};

private _deltaText = format [
    "%1%2 %3 / %4s",
    _sign,
    _roundedDelta,
    _unitLabel,
    round _elapsed
];

// Non-breaking spaces prevent Structured Text from collapsing
// the gap between the arrow and its numeric value.
private _spacing = text (toString [160, 160, 160]);

composeText [
    (text _arrow) setAttributes [
        "color", _trendColor,
        "size", "0.85",
        "font", "RobotoCondensed"
    ],
    _spacing,
    (text _deltaText) setAttributes [
        "color", _trendColor,
        "size", "0.78",
        "font", "RobotoCondensed"
    ]
]
